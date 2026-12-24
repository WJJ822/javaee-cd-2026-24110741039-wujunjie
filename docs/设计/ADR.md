# 架构决策记录（ADR）

> 本文件按《考核内容及评分要点》“技术选型与决策依据：每个关键技术选择都有书面依据，写明放弃的备选方案及原因”整理。
> 状态：Accepted（已采用） / 日期：2026-12-24 / 决策人：项目作者。

## 索引

| ADR | 决策 | 状态 |
|---|---|---|
| ADR-001 | 采用“Servlet + JSP + Service + DAO”分层，不引 Spring 等框架 | Accepted |
| ADR-002 | 数据库选用 H2 文件模式（MODE=MySQL） | Accepted |
| ADR-003 | 登录会话用 HttpSession + PBKDF2 密码哈希，不用 JWT | Accepted |
| ADR-004 | 成绩保存用“唯一键 + MERGE upsert”，不先查后插 | Accepted |
| ADR-005 | 统计指标全部下推 SQL（StatsDao），不在 Java 遍历成绩 | Accepted |
| ADR-006 | 学生端三菜单用同页锚点 + JS 同步高亮，不拆三张 JSP | Accepted |
| ADR-007 | 前端零框架、原生 CSS/JS；View Transitions 渐进增强 | Accepted |
| ADR-008 | CSV 导出：服务端流式输出 + UTF-8 BOM，不引 POI | Accepted |
| ADR-009 | 新增 StudentService，Servlet 不直接访问 DAO | Accepted |

---

## ADR-001 分层架构与“无框架”Servlet/JSP 技术栈

**背景**：课程为 Java EE 课程设计，要求能演示 Servlet / JSP / Filter / Listener / JDBC 等 Java EE 基础能力；小组只有一人，没有 Maven 环境，要求“开箱可运行”。

**备选方案**

| 方案 | 优点 | 缺点 |
|---|---|---|
| A. Spring Boot + MyBatis + Thymeleaf | 开发快、生态好 | 引入大量外部依赖与构建工具；掩盖 Java EE 基础；离线环境难装 |
| B. Servlet + JSP + JSTL + JDBC + 手写 Service/DAO（**采纳**） | 只用容器自带 API 与两个 jar；层次清晰、可读可讲；不依赖 Maven/CDN | 需要手写参数解析、分页等样板代码；无 AOP/声明式事务 |
| C. 只用 JSP 脚本片段（scriptlet） | 最快 | 页面与 SQL 混合，无法维护，教学上没有分层价值 |

**决策**：采用 B。控制层 `com.classscore.servlet`，业务层 `service`，持久层 `dao`，实体 `model`，横切 `filter/listener/util`。事务由 DAO 内显式 `setAutoCommit(false)` 控制。

**后果**：多了样板代码；换来零额外依赖、全链路可解释，答辩可以逐层讲清每个类的职责。安全（过滤、Session、密码哈希）也由自己实现，便于展示对原理的理解。

---

## ADR-002 数据库：H2 文件模式（MODE=MySQL）

**背景**：需要“在他机按 README 可复现”，且不得要求评审老师先装 MySQL、建库、导数据。部署为一台 Windows 机上的 Tomcat。

**备选方案**

| 方案 | 优点 | 缺点 |
|---|---|---|
| MySQL 8 | 生产常用、并发好 | 需安装、建库、账号密码；评测环境不可控 |
| H2 内存模式 | 零配置、跑得快 | 重启数据丢失，无法做“保存后再刷新仍在”的演示 |
| **H2 文件模式（采纳）** | 单个 jar、零安装、重启后数据仍在；`MODE=MySQL` 兼容 SQL 语法 | 单进程文件锁，不能多实例；并发弱 |
| SQLite | 单文件 | Java 驱动需额外下载；SQL 方言与课上 MySQL 差异 |

**决策**：H2 2.2.224 文件库放在 `data/classscore.mv.db`，启动自动建表+seed；SQL 采用 MySQL 兼容模式，便于以后迁移。`-Dclassscore.home` / `CLASSSCORE_HOME` 可指定数据目录。

**后果**：IDEA 8081 与独立 Tomcat 8080 不能同时启动（文件锁）；已写入 README 与错误提示（“数据库正被另一个 Tomcat 占用……”）。高并发/多实例场景需换 MySQL —— 属于已知限制。

---

## ADR-003 登录会话：HttpSession + PBKDF2，而非 JWT

**背景**：系统是服务端渲染的 JSP 页面，不是前后端分离 API；需要防止越权、密码泄漏与固定会话攻击。

**备选方案**

| 方案 | 评价 |
|---|---|
| 自写 JWT（存 localStorage/Cookie） | 无状态，但注销/吊销困难，JS 读 Token 有 XSS 风险，对纯 JSP 无收益 |
| 明文/MD5 密码 | 不可接受 |
| **HttpSession + PBKDF2（采纳）** | 容器 Session 天然配合 JSP/Filter；登录后 `invalidate` 旧 Session 防会话固定；Cookie HttpOnly；密码换用 PBKDF2 |

**决策**：
- `PasswordUtil`：PBKDF2WithHmacSHA256，ITERATIONS=100000，16 字节随机盐，256 位输出，`MessageDigest.isEqual` 常量时间比较；
- 登录成功：`invalidate()` → 新 Session → `authUser` → 30 分钟超时（`web.xml` `session-timeout=30`）；
- 学生端只信 Session 的 `refId`，不接收前端 `studentId`。

**后果**：多实例部署需要 sticky session（但当前 H2 文件库本身就限单实例）；跨域 API 不适用。未来做移动端 API 时再考虑换 Token。

---

## ADR-004 成绩 upsert：唯一键 + H2 MERGE，而不是“先查后插”

**背景**：整班录入需要“同一学生、同一课程、同一考试只保留一条”；网络重试/重复提交不能产生重复行。

**备选方案**

| 方案 | 问题 |
|---|---|
| 先 SELECT 再 UPDATE/INSERT | 两个并发请求可能同时查不到然后都 insert，产生重复（除非唯一约束兜底） |
| 直接 INSERT（每次都新行） | 会产生重复记录，统计错误 |
| **唯一约束 (student_id,course_id,exam_name) + MERGE INTO … KEY(...)（采纳）** | 数据库原子地插入或更新；即使并发也安全（唯一键） |

**决策**：`ScoreDao.saveBatch` 在单连接单事务内循环：
- 有值 → `MERGE INTO score (...) KEY (student_id,course_id,exam_name) VALUES (…)`（同时写 teacher_id、updated_at=CURRENT_TIMESTAMP）；
- 空串 → `DELETE FROM score WHERE student_id=? AND course_id=? AND exam_name=?`。

**后果**：依赖 H2 的 MERGE 语法；换 MySQL 需改 `INSERT … ON DUPLICATE KEY UPDATE`。业务层先完成全部校验再写库，避免部分成功。

---

## ADR-005 统计全部下推 SQL（StatsDao 聚合）

**背景**：总览、分布、课程对比、班级对比、Top 排行、学生个人排名、学生端课程均分…口径多；若在 Java 里循环计算，既慢又可能与页面口径不一致。

**备选方案**：① 在 Java 中遍历全部 score 记录计算；② 在 JSP 用脚本片段算；③ **SQL 聚合在 StatsDao 一次查出（采纳）**。

**决策**：`StatsDao` 用 `COUNT / AVG / SUM(CASE WHEN …)` 与 `GROUP BY` 计算指标；只有“同分同名次”的排名逻辑在 Java 中做纯数据后处理（`assignRanks`，不读库）。

**后果**：SQL 集中，便于在文档里统一口径；换数据库时需重新测试 SQL 方言。数据量小（128 条）也照样按 SQL 聚合组织，便于日后数据增长。

---

## ADR-006 学生端三菜单：同页锚点 + JS 高亮同步，不拆三张 JSP

**背景**：“我的成绩 / 成绩单 / 学习分析”是同一学生页的三个区块，左侧导航项需要显示当前选中。服务端渲染时 `activeNav` 永远是 `student-home`。

**备选方案**

| 方案 | 问题 |
|---|---|
| A. 拆成 `/student/home/scores` 等三个 URL / JSP | 需要三次查询与三份视图；学生端数据本来就是同一次查询结果 |
| B. 服务端按 query 参数区分高亮 | 锚点 `#score-cards` 不会发送到服务器，无法区分 |
| C. **同页锚点 + JS 按点击/hash 同步 `is-active`（采纳）** | 前端小逻辑：click 时 setActive；hashchange 与初始加载时按 hash 还原 |

**决策**：`app.js` 增加 `initStudentAnchorNav()`：
- 只在 `body[data-role=student]` 且存在带 `#` 的侧栏链接时生效，不影响教师端；
- 点击立即切换、`hashchange` 同步、刷新带 hash 时保持正确高亮（含 `aria-current="page"`）；
- 无 hash 时回到“我的成绩”。

**后果**：依赖 JS（`app.js` 原已必需）；若禁用 JS 则锚点仍能跳转但高亮不会变化。

**相关缺陷**：见 `docs/测试/缺陷登记与回归记录.md` BUG-001（修复）、BUG-002（缓存）。

---

## ADR-007 前端零框架 + View Transitions 渐进增强

**背景**：页面动效是加分项，但不能为了动效引入构建链。

**决策**：原生 CSS（app.css 单文件）与原生 JS（app.js IIFE）；跨文档 View Transitions（`@view-transition { navigation: auto; }`）仅 Chromium 生效，不支持者由 `app.js` 用遮罩层降级；`prefers-reduced-motion` 时全部 disabled；数字滚动用 IntersectionObserver + rAF；没有第三方库、没有 CDN。

**理由**：离线可用、加载快、可读性高；对一个课程设计体量而言，框架带来的收益小于引入的复杂度。

**代价**：没有组件化、没有模板复用（靠 JSP include 与 CSS 类）；样式集中在单 CSS 文件，后续拆分需小心。

---

## ADR-008 CSV 导出：服务端流式输出 + UTF-8 BOM，不引入 POI

**背景**：评分标准“扩展功能 ≥1 项”；老师现场可能要求导出成绩。需要 Excel 直接打开中文不乱码。

**备选方案**：Apache POI 生成 .xlsx（需下载 ~10MB 依赖，较重）；前端 JS 拼接（数据只在前端，且不便带会话权限）；**服务端 `PrintWriter` 输出 CSV + UTF-8 BOM（采纳）**。

**决策**：`ScoreExportServlet`（`/teacher/scores/export`）：
- 复用 `ScoreService.loadEntryRows`，保证导出与页面同源；
- `text/csv;charset=UTF-8`，`Content-Disposition: attachment; filename="scores_<courseId>_midterm|final.csv"`，先写 `\uFEFF`；
- 字段做 RFC4180 CSV 转义（逗号/引号/换行 → 加引号，双引号双写）；
- 参数校验（班级/课程/考试有效性）→ 400；路径在 `/teacher/*` 下受 `AuthFilter` 保护（学生 403）。

**后果**：`scores.jsp` 的筛选表单旁新增“导出 CSV”链接；无额外依赖。`filename` 用 ASCII（避免 Content-Disposition 中文编码兼容问题）。

---

## ADR-009 新增 StudentService：让 Servlet 不再直连 DAO

**背景**：自评《考核内容及评分要点》时发现：`StudentHomeServlet`、`StudentManageServlet`、`StudentDetailServlet`、`QueryServlet`、`StatsServlet` 直接 `new StudentDao()`，与“控制层不跨层”要求不符（属“偶有跨层调用”）。

**决策**：新增 `com.classscore.service.StudentService`，封装 `listByClass / findById / listClasses / existsByNo / insert / delete`，把 `SQLException` 转 `ServiceException`；5 个 Servlet 改为只依赖 `StudentService` / 其他 Service。

**后果**：Service 层多了一个类；但控制层→业务层→持久层依赖变为单向。`StudentService` 的 6 个方法与 DAO 一一对应，没有改变业务行为（Core 33 条、HTTP 30 条回归全部通过）。

**验收**：`grep 'com.classscore.dao' web servlet 目录` 无结果；见测试报告。
