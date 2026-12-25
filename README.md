# GradeFlow · 班级学生成绩管理系统

一个可直接运行的 JavaEE 课程设计项目：Servlet + JSP + JSTL + H2 文件数据库，部署在 Tomcat 9。包含教师成绩录入、学生成绩查询、平均分 / 及格率 / 优秀率统计、成绩分布、班级排行，以及完整的登录鉴权与页面动画。

> 项目位置：`D:\javaproject\ClassScoreManager`  
> 访问地址：**http://localhost:8080/classscore/**  
> 教师账号：`teacher / 123456`  
> 学生账号：`20240101 / 123456`（其余学生用学号登录，密码同为 `123456`）

> **名称约定**：系统正式名称统一为 **GradeFlow 班级学生成绩管理系统**；`ClassScoreManager` 是工程/项目目录名，`classscore` 是 Web Context 与 Java 根包前缀。本文档中的 GradeFlow 均指本系统。

![登录页](docs/screenshots/01-login.png)

---

## 课程设计考核材料导航（按《设计方案》《考核大纲》《考核内容及评分要点》补齐）

> **选题信息**：题目编号：自选题目（未单独编号）｜学号：24110741039｜姓名：吴俊杰｜班级：24软件工程1班  
> **GitHub 仓库**：https://github.com/WJJ822/javaee-cd-2026-24110741039-wujunjie

| 材料 | 文档 |
|---|---|
| 需求规格说明书（边界、角色、用例图/用例描述、FR/NFR/BR、验收标准、追踪矩阵） | [docs/需求/需求规格说明书.md](docs/需求/需求规格说明书.md) |
| 架构设计说明书（分层图、模块职责、关键流程、扩展性、非功能） | [docs/设计/架构设计说明书.md](docs/设计/架构设计说明书.md) |
| 数据库设计说明书（E-R 图、5 张表字典、约束索引、事务） | [docs/设计/数据库设计说明书.md](docs/设计/数据库设计说明书.md) |
| 接口清单（14 个“方法+路径”HTTP 接口 / 10 个 Servlet URL + 23 个内部 Service 方法，含参数、返回、错误码、同步核对） | [docs/设计/接口清单.md](docs/设计/接口清单.md) |
| 架构决策记录 ADR（9 篇，含备选方案与代价） | [docs/设计/ADR.md](docs/设计/ADR.md) |
| 测试用例集 / 测试报告 / 缺陷登记与回归记录 | [测试用例集](docs/测试/测试用例集.md) · [测试报告](docs/测试/测试报告.md) · [缺陷登记](docs/测试/缺陷登记与回归记录.md) |
| 建库脚本与演示数据（H2 一键） | [db/schema.sql](db/schema.sql) · [db/seed_demo.sql](db/seed_demo.sql) · [db/README.md](db/README.md) |
| AI 协作记录 | [AI_LOG.md](AI_LOG.md) |
| 部署说明 | [docs/部署说明.md](docs/部署说明.md) |
| 工程总结报告 / 自评对照表 / 答辩答问 / 演示脚本 / 资料清单 | [docs/考核/](docs/考核/) |
| 教师反馈复核记录（第二轮，逐条证据） | [docs/考核/教师反馈复核记录-第二轮.md](docs/考核/教师反馈复核记录-第二轮.md) |
| 答辩 PPT | `docs/考核/答辩PPT.pptx`（16 页深色版）· `docs/考核/答辩PPT_简版.pptx`（13 页白底简版，含 pdf） |
| 项目说明书（25 页） | `docs/ClassScoreManager 项目说明书.docx` / `.pdf` |

**AI 工具使用声明**：本项目使用 DeepSeek Harness（DeepSeek V4.1）AI 编程助手辅助代码阅读/修改、测试脚本与文档编写；所有内容经本人审阅并在本机运行验证后采纳。逐条记录与未采纳建议见 [AI_LOG.md](AI_LOG.md)（含早期缺失的如实说明）。

**数据库初始化说明**：无需手工建库——启动时 `Database.initialize()` 自动建表并 seed；重置＝停止 Tomcat → 删除 `data/` → 重启。想看纯 SQL：`pwsh -File .\db\run_init.ps1` 生成独立演示库（详见 [db/README.md](db/README.md)）。

**测试**：`pwsh -File .\tests\run_tests.ps1`（33 条核心断言）、`pwsh -File .\tests\http_smoke.ps1`（30 条 HTTP 冒烟，含 H2 控制台权限 4 条，需已启动 Tomcat）。本次结果：**Core 33/33、HTTP 30/30 全部 PASS**，另有 `tests/consistency_check.py`（14 条接口/分层一致性静态检查）与 `tests/run_db_consistency.ps1`（14 条 DB 一致性 SQL，对照页面数字：16 学生 / 128 成绩 / 均分 75.578125）。原始日志在 `docs/测试/`。

**本次（2026-12-24）代码优化**：① 新增教师端 CSV 导出 `/teacher/scores/export`（`ScoreExportServlet` + 录入页“导出 CSV”）；② 新增 `StudentService`，5 个 Servlet 不再直接访问 DAO（消除跨层调用）。

**2026-12-25 复评补强**：新增 `ScoreValidationException`（成绩输入校验异常）；需求新增 Servlet→FR 功能编号反查表；接口清单补 23 个内部 Service 方法（含 StudentService）；统一系统名称（GradeFlow）；数据库复核仍只有 `score`、没有 `student_score`。

---

## 快速开始（Quick Start）

1. **启动**：项目根目录执行 `powershell -ExecutionPolicy Bypass -File .\deploy.ps1`（或 IDEA 运行 Tomcat 配置，8081）→ 打开 <http://localhost:8080/classscore/>。
2. **登录**：教师 `teacher / 123456`；学生 `20240101 / 123456`（其余学生用学号，密码相同）。
3. **H2 Web 控制台（开发/验收用，仅本机教师）**：
   - 先用教师账号登录应用，再访问 <http://localhost:8080/classscore/h2-console/>。
   - Driver 保持 `org.h2.Driver`；JDBC URL 填
     `jdbc:h2:file:D:/javaproject/ClassScoreManager/data/classscore;MODE=MySQL;DATABASE_TO_LOWER=TRUE;DB_CLOSE_DELAY=-1;DB_CLOSE_ON_EXIT=FALSE`；
     User Name 填 `sa`，Password 留空，点 Connect。
   - 权限：未登录 → 302 回登录页；学生 → 403；非本机来源 → 403（`AuthFilter` 校验）。生产环境请删除 `web.xml` 中的 H2Console 映射。
   - 命令行替代（先停 Tomcat 释放文件锁）：`java -cp web\WEB-INF\lib\h2-2.2.224.jar org.h2.tools.Shell -url "<上述 JDBC URL>" -user sa`。

## 一、功能清单

> 与 `docs/需求/需求规格说明书.md` §3.1 一一对应：**教师端 6 项（T-1~T-6）+ 学生端 3 项（S-1~S-3）**，另有公共/扩展/体验项。

| 编号 | 模块 | 功能 |
| --- | --- | --- |
| T-1 | 教师总览 | 学生数、平均分、及格率、优秀率、成绩分布、班级对比、课程表现、排行榜、最近录入 |
| T-2 | 成绩录入 | 按班级 + 课程 + 考试整班批量录入；实时计算本次均分、及格/待提升人数；留空保存即删除该条成绩 |
| T-3 | 学生管理 | 学生名册、姓名/学号搜索、按班级筛选、新增学生（自动创建登录账号）、删除学生 |
| T-4 | 统计分析 | 平均分、及格率、优秀率、分数段分布、课程对比、班级对比、Top 8 排行、教学建议 |
| T-5 | 成绩查询 | 教师按姓名/学号/班级查询成绩记录 |
| T-6 | 学生成绩详情 | 单个学生的完整成绩单（每门课、每次考试）与班级均分对比 |
| S-1 | 学生端 · 我的成绩 | 本人平均分、及格率、优秀率、班级排名 |
| S-2 | 学生端 · 成绩单 | 每门课成绩卡、等级、与班级均分对比 |
| S-3 | 学生端 · 学习分析 | 个人与班级对比、学习建议 |
| X-1 | 扩展：CSV 导出 | 教师按 班级+课程+考试 导出整班成绩 CSV（UTF-8 BOM，Excel 直接打开；学生访问 403） |
| P-1 | 登录鉴权 | 教师 / 学生双入口，PBKDF2 加盐密码，Session 登录，角色越权拦截 |
| P-2 | 视觉交互 | 登录页极光/轨道动画、数字滚动、卡片入场、柱状图生长、Toast、模态框、跨页面平滑过渡、响应式布局 |

## 二、技术栈与环境

| 项目 | 版本 / 说明 |
| --- | --- |
| 运行 JDK | `D:\java`（OpenJDK 24.0.2，IntelliJ 已注册为 `24`） |
| 编译 JDK | `C:\Program Files\Microsoft\jdk-17.0.12.7-hotspot`（`--release 17`） |
| Web 容器 | Apache Tomcat `9.0.122`，`D:\apache-tomcat-9.0.122-windows-x64\apache-tomcat-9.0.122` |
| Servlet / JSP | Servlet 4.0 / JSP 2.3（`javax.servlet`） |
| 数据库 | H2 2.2.224 文件模式，启动自动建表并写入演示数据 |
| 前端 | 原生 HTML / CSS / JavaScript，无 CDN、无构建工具依赖 |
| IDE | IntelliJ IDEA 2026.2.3，已配置 Web Facet、Exploded WAR 工件、Tomcat 9 运行配置 |

## 三、目录结构

```text
ClassScoreManager/
├─ src/com/classscore/
│  ├─ dao/             JDBC 数据访问（User / Student / Course / Score / Stats）
│  ├─ filter/          UTF-8 编码过滤器、登录与角色权限过滤器
│  ├─ listener/        应用启动时初始化 H2 数据库
│  ├─ model/           实体与统计 DTO
│  ├─ service/         登录、成绩、统计业务
│  ├─ servlet/         登录 / 退出 / 学生端
│  ├─ servlet/teacher/ 教师端 5 个 Servlet
│  └─ util/            H2 初始化与种子数据、密码哈希、Web 工具
├─ web/
│  ├─ assets/css/app.css   全部视觉、动画、响应式样式
│  ├─ assets/js/app.js     页面过渡、数字滚动、成绩实时统计、弹窗等
│  ├─ WEB-INF/views/       JSP 页面（登录 / 教师 / 学生 / 错误页）
│  ├─ WEB-INF/jspf/        公共头部、底部、SVG 图标库
│  ├─ WEB-INF/lib/         h2-2.2.224.jar、jstl-1.2.jar
│  └─ WEB-INF/web.xml
├─ data/               H2 数据文件（运行后生成，可删除重置）
├─ dist/               ClassScoreManager.war
├─ out/artifacts/      IntelliJ exploded-war 工件输出
├─ docs/screenshots/   页面验收截图
├─ .idea/              IntelliJ 项目、工件、Tomcat 运行配置
├─ build.ps1           编译 + 复制 Web 资源 + 打包 WAR
├─ deploy.ps1          停止旧实例 + 部署 + 启动 + 健康检查
├─ run-tomcat.bat      前台运行 Tomcat（供隐藏启动器调用）
├─ launch-tomcat.vbs   无窗口启动器
├─ Start-Tomcat.lnk    双击隐藏启动 Tomcat（推荐）
├─ start.bat           一键启动 Tomcat 并打开浏览器（可见窗口）
└─ stop.bat            停止 Tomcat
```

## 四、运行方式

### 方式 1：IntelliJ IDEA（当前推荐，8081）

1. 用 IntelliJ IDEA 打开 `D:\javaproject\ClassScoreManager`，等待索引完成。
2. 项目 SDK 使用已注册的 `24`，语言级别 17；Tomcat 服务器为 `Tomcat -9.0.122`。
3. 右上角运行配置选择 **Tomcat 9 · ClassScoreManager (8081)**；IDEA 自动生成的 `Tomcat -9.0.122` 也已修正为同样的部署路径。
4. 点击绿色运行按钮，访问 <http://localhost:8081/classscore/>。
5. 工件：`ClassScoreManager:war exploded`，Context：`/classscore`，输出在 `out\artifacts\ClassScoreManager_war_exploded`。
6. 如果运行配置下拉框里还没有新配置，重启一次 IDEA 即可加载 `.idea/runConfigurations/Tomcat_9_ClassScoreManager.xml`。

### 方式 2：独立 Tomcat 服务（8080）

`classscore.war` 已部署到 Tomcat 9，但当前已停止，以避免与 IDEA 抢 8080 端口和 H2 数据文件。

- **启动**：双击 `Start-Tomcat.lnk`（隐藏窗口），访问 <http://localhost:8080/classscore/>。
- **启动并打开浏览器**：双击 `start.bat`。
- **停止**：双击 `stop.bat`，或在 IDEA 的 Tomcat 运行窗口点击停止。

> **重要：IDEA 的 8081 与独立服务的 8080 只能同时运行一个。**  
> H2 是文件数据库，两个 Tomcat 同时启动会报“数据库正被另一个 Tomcat 占用”或“地址 8080 已在使用中”。遇到时先停止其中一个再启动另一个。

### 方式 3：重新构建并部署

```powershell
cd D:\javaproject\ClassScoreManager
powershell -ExecutionPolicy Bypass -File .\build.ps1
powershell -ExecutionPolicy Bypass -File .\deploy.ps1
```

`build.ps1` 会自动使用本机 JDK 17 编译、复制 Web 资源并打包 `dist\ClassScoreManager.war`；`deploy.ps1` 会停止旧 Tomcat、复制 WAR、启动并等待首页返回 200。

## 五、数据库说明

- 数据库：H2 文件模式，路径 `D:\javaproject\ClassScoreManager\data\classscore.mv.db`。
- 首次启动自动建表：`teacher`、`course`、`student`、`score`、`app_user`。
- 演示数据：2 个班级、16 名学生、4 门课程、2 次考试、128 条成绩；其中包含少量不及格记录，便于查看及格率与预警效果。
- 表结构要点：
  - `score` 对 `(student_id, course_id, exam_name)` 建唯一键，批量录入使用 H2 `MERGE` 做 upsert。
  - 删除学生时级联删除成绩，并同步删除其登录账号。
  - 密码只保存 `pbkdf2$迭代次数$盐$哈希`，不保存明文。
- 重置数据：停止 Tomcat → 删除 `data` 目录 → 重新启动，系统会重新生成演示数据。

## 六、统计口径

- 平均分：`AVG(score)`，保留 1 位小数显示。
- 及格率：`score >= 60` 的记录数 / 总记录数 × 100%。
- 优秀率：`score >= 90` 的记录数 / 总记录数 × 100%。
- 班级排名：同一班级内按全部成绩平均分降序，分数相同共享名次；无成绩不参与排名。
- 成绩分布：0–59、60–69、70–79、80–89、90–100 五段。

## 七、动画与页面切换

- 跨文档 **View Transitions**（Chromium：`@view-transition { navigation: auto; }`）实现页面淡入淡出与轻微位移动画。
- 不支持 View Transitions 的浏览器自动降级为遮罩式页面过渡。
- 数字滚动（IntersectionObserver + requestAnimationFrame）。
- 卡片入场错峰、柱状图生长、进度条缩放、Toast 进出、模态框弹性打开。
- 支持 `prefers-reduced-motion`，系统开启“减少动态效果”时自动降级。

## 八、安全与边界

- 密码 PBKDF2-HMAC-SHA256，10 万次迭代、随机盐。
- 登录成功后销毁旧 Session，防止会话固定。
- `AuthFilter` 对 `/teacher/*`、`/student/*` 做角色校验；学生端只使用 Session 中的 `refId` 查询本人数据，不接受前端传入的 `studentId`。
- 全部 SQL 使用 `PreparedStatement`；JSP 输出使用 `<c:out>` 转义。
- 响应头包含 `X-Content-Type-Options`、`X-Frame-Options`、`Referrer-Policy`。
- 本项目为课程设计/本机演示用途，未接入 HTTPS、CSRF Token 与生产级连接池；正式部署时应补充。

## 九、常见问题

**Q：IDEA 运行时报“地址 localhost:8080 已在使用中”？**  
A：说明独立 Tomcat 正在跑 8080。先双击 `stop.bat`，再在 IDEA 里运行；IDEA 默认使用 **8081**，访问 <http://localhost:8081/classscore/>。

**Q：IDEA 报 “Database may be already in use / The file is locked”？**  
A：同一个 H2 数据文件被两个 Tomcat 同时打开了。IDEA 的 Tomcat 和独立 Tomcat 只能开一个；在 IDEA 里停止 Tomcat，或双击 `stop.bat`，然后重新运行。

**Q：IDEA 日志提示找不到 `META-INF/context.xml`？**  
A：已通过 `web/META-INF/context.xml` 修复。若仍提示，执行一次 `Build → Build Artifacts → Rebuild`，或运行 `build.ps1` 后重启 IDEA。

**Q：页面 404 / 访问不到？**  
A：确认 Tomcat 9 已启动、`webapps\classscore.war` 存在；独立服务访问 `/classscore/`，IDEA 运行访问 `http://localhost:8081/classscore/`，不要漏掉上下文路径。

**Q：启动脚本提示 JAVA_HOME？**  
A：`start.bat` 和 `deploy.ps1` 内已设置 `JAVA_HOME=D:\java`，不依赖系统环境变量。IntelliJ 运行配置中也已设置。

**Q：想换成 MySQL？**  
A：当前实现刻意使用 H2 做到“零配置运行”。若课程要求 MySQL，可将 `Database` 的连接 URL / 驱动替换为 MySQL，并把建表语句迁移到 MySQL 8；DAO 层使用标准 JDBC，改动集中在 `com.classscore.util.Database`。

## 十、验收截图

| 页面 | 截图 |
| --- | --- |
| 登录 | ![登录](docs/screenshots/01-login.png) |
| 教师总览 | ![总览](docs/screenshots/02-dashboard.png) |
| 成绩录入 | ![录入](docs/screenshots/03-scores.png) |
| 学生管理 | ![学生管理](docs/screenshots/04-students.png) |
| 统计分析 | ![统计](docs/screenshots/05-stats.png) |
| 成绩查询 | ![查询](docs/screenshots/06-query.png) |
| 学生详情 | ![详情](docs/screenshots/07-student-detail.png) |
| 学生端 | ![学生端](docs/screenshots/08-student-home.png) |
