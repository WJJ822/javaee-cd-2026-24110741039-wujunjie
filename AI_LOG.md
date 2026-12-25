# AI_LOG — AI 协作记录

> 依据《Java EE 及高级开发课程设计——设计方案》《考核内容及评分要点》对 AI 使用留痕的要求：逐条记录时间、工具、目的、提示要点、产出摘要、采纳与修改情况。
>
> **如实声明**：本项目为 AI 友好型课程设计，允许并鼓励使用 AI。项目初版及后续完善中使用了 AI 编程助手（DeepSeek Harness / DeepSeek V4.1 模型）。本文件从 2026-12-21 起逐条记录；更早的初版（2026-11-03 Initial commit）AI 使用没有逐条留痕，属“记录不完整”，在此如实说明，不伪造补记。

## 使用工具声明（与 README 一致）

| 工具 | 用途 | 使用方式 |
|---|---|---|
| DeepSeek Harness（AI 编程 Agent，DeepSeek V4.1） | 代码阅读/修改、测试脚本、文档编写、答辩材料整理 | 由本人提出任务与验收要求，AI 给出方案与改动，本人运行验证、审阅后采纳 |
| Chrome + 无头 Chrome + CDP | 页面级回归验证（非代码生成） | 用于复现/回归学生端导航高亮问题 |

## 初版阶段（2026-11-03 之前）的 AI 使用范围（2026-12-24 补记）

> 如实说明：当时没有逐条对话记录，**以下为基于现有证据的范围说明，不是补造的逐条记录**。

- **可追溯的本人记录**（实验四报告，2026-11-29，表 1）：当时使用的 AI 助手是“DeepSeek 对话（网页版）+ IDEA 内置 AI 补全”，用途为“生成 Servlet/DAO/JSP 片段与报错解释”。
- **仓库证据**：初版 `bba80ac`（2026-11-03）一次性提交 50 个源文件（36 个 `.java` + 9 个 `.jsp` + 3 个 `.jspf` + `app.css` + `app.js`）。无更早提交可拆分，无法确认每个文件的具体生成比例。
- **该阶段可能涉及 AI 的文件范围（供抽查，不代表全部为 AI 生成）**：
  - Servlet 骨架：`src/com/classscore/servlet/BaseServlet.java`、`LoginServlet.java`、`LogoutServlet.java`、`StudentHomeServlet.java`、`servlet/teacher/*.java`（初版 10 个 Servlet）；
  - DAO / Service 初版：`src/com/classscore/dao/*.java`（5）、`service/AuthService · ScoreService · StatsService · ServiceException`（4）；
  - JSP 模板与片段：`web/WEB-INF/views/**/*.jsp`（9）、`web/WEB-INF/jspf/{header,footer,sprite}.jspf`（3）；
  - 前端：`web/assets/css/app.css`、`web/assets/js/app.js`；
  - 其他：`model/`（11）、`util/`（3）、`filter/`（2）、`listener/`（1）。
- 引用时请以“实验四报告记录 + 初版 commit 文件范围”为准；**不存在**当时 AI 对话原文，不能逐条断言。

## 逐条记录

### AI-20261221-01 修复学生端左侧导航高亮（BUG-001）

| 项 | 内容 |
|---|---|
| 时间 | 2026-12-21 |
| 工具 | DeepSeek Harness（AI Agent，V4.1） |
| 目的 | 学生端点“成绩单”“学习分析”后右侧内容正确，但左侧高亮一直停在“我的成绩” |
| 提示要点 | “学生端左列表选中光标不随选中变化，别的部分禁止修改，直接在我 IDE 项目里改” |
| AI 产出摘要 | 定位原因：两个菜单是同页锚点（`#score-cards`/`#analysis`），JSP 的 `activeNav` 固定使第一项一直 `is-active`；在 `web/assets/js/app.js` 增加 `initStudentAnchorNav()`，按点击/`hashchange`/初始 hash 同步 `is-active` 与 `aria-current`；仅对学生角色且存在 # 链接时生效。 |
| 采纳与修改 | 采纳；本人在无头 Chrome 登录实测点击三菜单、刷新带 hash、后退等均正确；只改动了 app.js。 |
| 对应 commit | `f857cfa`（fix(student-nav)：app.js 的 initStudentAnchorNav） |

### AI-20261221-02 解决修复后仍显示旧高亮（BUG-002）

| 项 | 内容 |
|---|---|
| 时间 | 2026-12-21 |
| 工具 | DeepSeek Harness |
| 目的 | 部署后普通刷新依旧不生效 |
| 提示要点 | “我刚刚试过了，高亮依旧还是停留在我的成绩” |
| AI 产出摘要 | 排查为普通刷新命中旧 app.js 缓存；在 `footer.jspf` 与 `login.jsp` 的 script 引用加 `?v=20261221` 并硬刷新验证生效。 |
| 采纳与修改 | 采纳；用 `Ctrl+Shift+R` 验证后普通刷新也能取到新 JS。 |
| 对应 commit | `f857cfa`（同一提交：app.js 静态资源版本参数 `?v=20261221`） |

### AI-20261221-03 编写《ClassScoreManager 项目说明书》

| 项 | 内容 |
|---|---|
| 时间 | 2026-12-21 |
| 工具 | DeepSeek Harness |
| 目的 | 依据源码与 README 生成项目说明书 |
| 提示要点 | “根据我的这个项目，写一个项目说明书” |
| 产出摘要 | 25 页 Word 文档：项目概述、功能、架构图、E-R 图、表结构、业务流程、安全、部署、FAQ、术语表；另导出 PDF。 |
| 采纳与修改 | 采纳；存储于 `docs/ClassScoreManager 项目说明书.docx/pdf`；本机生成架构图/ER图（`docs/images/arch.png`、`er.png`）。 |
| 对应 commit | `4ea5723`（docs：项目说明书 docx/pdf 与 docs 一起入库） |

### AI-20261223-01 GitHub 仓库改名

| 项 | 内容 |
|---|---|
| 时间 | 2026-12-23 |
| 工具 | DeepSeek Harness（浏览器自动化） |
| 目的 | 将 GitHub 仓库 ClassScoreManager 改名为 ScoreClassManager |
| 提示要点 | “进入 github.com，登录界面交给我来登录，登录成功之后进入我的项目，将仓库名称改为 ScoreClassManager” |
| 产出摘要 | 用户本人在 Chrome 完成登录；AI 在仓库 Settings → General → Repository name 填 `ScoreClassManager` → Rename 保存；GitHub 返回新地址 `https://github.com/WJJ822/ScoreClassManager`，旧地址 301。 |
| 采纳与修改 | 用户登录由本人完成；AI 只做后续页面操作。 |
| 对应 commit | —（GitHub 网页操作，无仓库 commit） |

### AI-20261224-01 对照三份课程文件差距分析

| 项 | 内容 |
|---|---|
| 时间 | 2026-12-24 |
| 工具 | DeepSeek Harness |
| 目的 | 读三份课程设计文件，找出项目差距并优化 |
| 提示要点 | “根据这三个文档的里面对项目的要求，对我的项目进行相应的优化或者修改，然后给我用于后续考核的相关资料” |
| 产出 | 差距：缺 docs/需求、docs/设计（ADR/接口清单）、docs/测试、db/、AI_LOG、测试；分层有 5 个 Servlet 直接调 StudentDao；无扩展功能。据此新增 docs/测试/db/AI_LOG、StudentService 重构、CSV 导出扩展、自动化测试与答辩材料。 |
| 采纳 | 全部工作均为本人验收后保留。 |
| 对应 commit | `4ea5723`（文档）、`88f3822`（StudentService）、`4f6456b`（CSV 导出） |

### AI-20261224-02 新增教师端 CSV 导出（扩展功能）

| 项 | 内容 |
|---|---|
| 时间 | 2026-12-24 |
| 工具 | DeepSeek Harness |
| 目的 | 满足“扩展功能 ≥1 项”的评分点 |
| 提示要点 | 按评分要点补一个带业务价值、可现场演示的扩展功能 |
| 产出摘要 | 新增 `src/com/classscore/servlet/teacher/ScoreExportServlet.java`（`/teacher/scores/export`，GET，参数 class/courseId/exam，UTF-8 BOM、RFC4180 转义、400 参数校验、复用 AuthFilter 角色保护）；`scores.jsp` 增加“导出 CSV”链接（c:url 传参）。 |
| 采纳与修改 | 采纳；`build.ps1` 编译后 HTTP 测试 H-08~H-14、H-20 验证 200/内容/BOM/非法参数 400/学生 403。 |
| 对应 commit | `4f6456b`（feat(scores)：ScoreExportServlet + scores.jsp 入口） |

### AI-20261224-03 新增 StudentService，消除 Servlet 跨层调用

| 项 | 内容 |
|---|---|
| 时间 | 2026-12-24 |
| 工具 | DeepSeek Harness |
| 目的 | 按“分层与模块划分：无跨层调用”的要求补齐架构 |
| 提示要点 | 直接依赖 StudentDao 的 Servlet 有 5 个，需统一经 Service |
| 产出摘要 | 新增 `com.classscore.service.StudentService`（6 个方法，SQLException→ServiceException）；`StudentHomeServlet`、`StudentManageServlet`、`StudentDetailServlet`、`QueryServlet`、`StatsServlet` 改为只调用 StudentService，删除 dao import/SQLException catch。 |
| 采纳与修改 | 采纳；重新 build 38 class；CoreTests 33/33 + HTTP 30/30 回归通过。 |
| 对应 commit | `88f3822`（refactor(service)：新增 StudentService，消除 Servlet→DAO） |

### AI-20261224-04 补齐课程设计文档与测试

| 项 | 内容 |
|---|---|
| 时间 | 2026-12-24 |
| 工具 | DeepSeek Harness |
| 目的 | 补齐 docs/需求、docs/设计、docs/测试、db/、tests/ 与 README 索引 |
| 产出摘要 | 需求规格说明书（用例图/用例描述/FR/NFR/BR/验收/追踪矩阵）；架构设计说明书；数据库设计说明书；接口清单；ADR×9；测试用例集、测试报告、缺陷登记；db/schema.sql、seed_demo.sql、run_init.ps1；tests/CoreTests.java、run_tests.ps1、http_smoke.ps1。 |
| 采纳与修改 | 采纳；所有测试结果均有运行日志，未伪造；文档中的自查迭代版明确标注非平台评语。 |
| 对应 commit | `4ea5723`（docs）、`e01bc69`（test）、`3b49dd8`（db）、`6f34dd3`/`4b91a14`（修订） |

### AI-20261224-05 生成答辩/考核材料

| 项 | 内容 |
|---|---|
| 时间 | 2026-12-24 |
| 工具 | DeepSeek Harness |
| 目的 | 生成后续考核用 PPT、演示脚本、问答准备、自评等 |
| 产出摘要 | 答辩 PPT（pptx）、答辩演示脚本、答辩问答手册、考核自评与差距对照、工程总结报告、考核资料清单等（见桌面 `JavaEE课程设计考核资料` 与 `docs/考核/`）。 |
| 采纳与修改 | 由本人答辩前再核对个人信息（学号/姓名/题目编号）与口头表达。 |
| 对应 commit | `55e4af7`、`6f34dd3`、`4b91a14`（docs/考核 与答辩 PPT） |

### AI-20261224-06 按教师评审反馈做文档/代码一致性整改

| 项 | 内容 |
|---|---|
| 时间 | 2026-12-24（下午） |
| 工具 | DeepSeek Harness |
| 目的 | 按教师反馈整改：需求 3.1 未列全、架构表缺类/包名、数据库缺 `student_score` 表说明、README 占位与旧 URL、AI_LOG 缺 commit、接口清单未与代码同步、无 H2 控制台 |
| 提示要点 | “这是老师给的建议，根据建议再改一下我的项目” |
| 产出摘要 | ① 需求 3.1 细化为 教师端 T-1~T-6 + 学生端 S-1~S-3，需求追踪矩阵扩为 26 条 FR × Servlet × Service；② 架构补 38 个类全限定名、分层依赖核对、重画架构图（含 ScoreExportServlet/StudentService/AuthFilter/H2 控制台）；③ 数据库复核：schema 只有 5 表，**没有 `student_score` 表**（已在 §3 注明误报），补 seed_demo.sql 逐表对照；④ README 填吴俊杰 / 24110741039、新仓库 URL、快速开始与 H2 控制台；⑤ 接口清单补 `POST /logout`（13→14 条）并附 10 URL 的 doGet/doPost 对照；⑥ AI_LOG 9 条各加对应 commit，补初版阶段范围说明；⑦ 新增 `AuthFilter` 保护的 H2 Web 控制台（本机教师）；⑧ 新增 `tests/consistency_check.py` 与 `tests/db_consistency_check.sql`（各 14 项），HTTP 冒烟 26→30。 |
| 逐条核实 | `Select-String`：Servlet 层 `com.classscore.dao` 引用 0（BUG-003 已在 `88f3822` 修复）；项目中没有 `com.example.*` 包，真实包名 `com.classscore.servlet`；`StudentService` 已存在且无 `TeacherDao`，不造不必要的 `TeacherService`。 |
| 采纳与修改 | 采纳；build 38 class，Core 33/33，HTTP 30/30，consistency 14/14，DB 一致性 SQL 14/14 全部通过。 |
| 对应 commit | `5b00713`（需求）、`0476015`（架构）、`19afa53`（数据库）、`9f4afe7`（接口）、`47666db`（README）、`8897cd0`（AI_LOG）、`fd64f59`（H2 控制台）、`1164a04`（测试脚本）、`14f81a6`（测试文档）、`f141494`（考核材料）、`6f1508e`（其余文档计数） |

### AI-20261225-01 第二轮教师反馈复核与 v1.2 补强

| 项 | 内容 |
|---|---|
| 时间 | 2026-12-25 |
| 工具 | DeepSeek Harness |
| 目的 | 按第二轮反馈再核对并补强：需求 3.1/追踪矩阵、接口清单与 Service 内部接口、数据库 student_score 疑点、README 名称与占位、AI_LOG hash、Servlet→DAO、异常处理、提交粒度、DB 一致性 |
| 提示要点 | “把我的项目按照这个建议来改”（第二轮反馈与第一轮部分重复） |
| 产出摘要 | ① 需求增 §10.1 **Servlet→FR 功能编号反查表**（覆盖 10 个 Servlet + Filter/Listener/JS）；② 接口清单增 §10 **内部 Service 方法清单**：4 个 Service / 23 个 public 方法（StudentService 6 个）与调用方 Servlet；③ 新增 `ScoreValidationException extends ServiceException`，`ScoreService.saveBatch` 7 处输入校验改抛；④ 架构全量类清单 38→39、异常分层说明；⑤ 全库移除 7 处 `（ClassScoreManager）`，README 加“名称约定”（GradeFlow=系统名、ClassScoreManager=工程名）；⑥ `db/schema.sql`、db/README 再次写明只有 5 张表、**没有 student_score**；⑦ 新增 `docs/考核/教师反馈复核记录-第二轮.md`；⑧ 重跑 build 39 class、Core 33/33、HTTP 30/30、consistency 14/14、DB 14/14。 |
| 逐条核实 | 3.1 与 README 在 v1.1 已对齐；`student_score` 在 schema/seed/Database 三处 0 命中；Servlet import `com.classscore.dao` = 0、`SQLException` = 0；`TeacherService` 不新增（无 TeacherDao、无调用方，避免死代码）。 |
| 采纳与修改 | 采纳并如实记录；与现状不符的反馈证据写入复核记录，不造假表、不造假历史。 |
| 对应 commit | `7b4553e`（需求）、`b42cd12`（接口）、`b26cc40`（架构）、`d6d0122`（数据库）、`43be7dd`（README）、`7aa389f`（异常类）、`f7cb525`（测试）、`1b6db26`（考核复核记录） |

## 未采纳的 AI 建议 / 本人修改（如实记录）

| 建议 | 处理 | 原因 |
|---|---|---|
| 通过 AI 写自动脚本批量生成 12 周提交历史、伪造分期 commit | **未采纳** | 属伪造提交时序，违反学术诚信；如实保留 2026-11-03 初始提交与 2026-12-01 两次真实提交记录 |
| 编造“平台三轮评语/教师反馈”并写入文档 | **未采纳** | 无真实评语；改为“自查重写记录”并注明以平台反馈为准 |
| 用 AI 直接生成并声称通过测试 | **未采纳** | 实际运行 CoreTests/HTTP smoke 得到 33/33、30/30，并保存原始日志 |
| 内置 CSRF Token / 改 HTTPS / 加连接池 | **未采纳（本期）** | 超出课程设计范围、改动面较大；写入已知限制，答辩主动说明 |
| 把 `class_name` 拆成独立班级表 | **未采纳** | 当前字符串班级维度无需新增表；现有模型已满足“新增班级无需改表” |
| 在 web/WEB-INF/lib 放入 POI 生成 xlsx | **未采纳** | 引入 10MB 级依赖；改为轻量 CSV（带 BOM）满足导出 |

## 备查：与提交时间的对应

| 日期 | 相关提交 / 文件 |
|---|---|
| 2026-11-03 | `bba80ac` Initial commit: GradeFlow 班级学生成绩管理系统 |
| 2026-12-01 | `b9a757363` chore: 添加部署工件 DEPLOY.md / Dockerfile / docker-compose.yml；`444a3195f` docs: 添加 JavaEE 实验一至实验八报告（8 份） |
| 2026-12-21 | 学生端高亮修复（app.js）、缓存版本参数、项目说明书 |
| 2026-12-24 | 本次：docs 补齐、tests、db、CSV 导出、StudentService、答辩材料 |
| 2026-12-24 下午 | 教师反馈整改：11 个主题提交在 `docs-fix` 分支，随后合并 main；哈希见 AI-20261224-06 |
