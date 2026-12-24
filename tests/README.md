# tests/ — 自动化验证入口

| 文件 | 作用 | 断言数 | 运行前提 |
|---|---|---:|---|
| `CoreTests.java` + `run_tests.ps1` | 临时 H2 库：初始化、统计口径、PBKDF2、排名、upsert、留空删除、学生管理 | 33 | 无（脚本自己编译运行，临时目录 `tests/.tmp`，不动 `data/`） |
| `http_smoke.ps1` | 对已部署 Tomcat 发真实 HTTP：登录/302/403、CSV、H2 控制台权限（H-24~H-27） | 30 | 先启动应用（`deploy.ps1` 8080 或 IDEA 8081）；`-Base` 可改地址 |
| `consistency_check.py` | 静态一致性：`@WebServlet` ↔ 接口清单、Servlet 层无 DAO 引用、README 学号/URL 等 | 14 | 无第三方依赖；`python tests/consistency_check.py` |
| `db_consistency_check.sql` + `run_db_consistency.ps1` | 独立演示库 SQL 核对：行数 2/4/16/18/128、五段分布 11/28/40/36/13、均分 75.578125、无 `student_score` 表等 | 14 | 先有 `db/init_db`（没有会自动调用 `db/run_init.ps1`） |

## 一键顺序（在项目根目录）

```powershell
powershell -ExecutionPolicy Bypass -File .\build.ps1       # BUILD SUCCESS：38 class
powershell -ExecutionPolicy Bypass -File .\tests\run_tests.ps1      # 33/33 PASS
powershell -ExecutionPolicy Bypass -File .\deploy.ps1       # 8080 部署就绪
powershell -ExecutionPolicy Bypass -File .\tests\http_smoke.ps1     # 30/30 PASS
python .\tests\consistency_check.py                          # 14/14 PASS
powershell -ExecutionPolicy Bypass -File .\tests\run_db_consistency.ps1   # 14/14 OK
```

## 最近一次结果（2026-12-24，教师反馈整改后）

- `build.ps1`：BUILD SUCCESS，38 个 class
- `CoreTests`：`RESULT pass=33 fail=0 total=33`
- `http_smoke.ps1`：`HTTP SMOKE RESULT pass=30 fail=0 total=30`（新增 H-24~H-27 H2 控制台权限）
- `consistency_check.py`：`CONSISTENCY RESULT pass=14 fail=0 total=14`
- `run_db_consistency.ps1`：`DB CONSISTENCY RESULT pass=14 fail=0 total=14`

原始输出存档在 `docs/测试/`：`CoreTests-运行日志.txt`、`HTTP冒烟-运行日志.txt`、`一致性检查-运行日志.txt`、`DB一致性-运行日志.txt`。

> Windows PowerShell 5.1 读中文 `.ps1` 需要 UTF-8 BOM；本目录下的 `.ps1` 均已带 BOM（编辑时勿丢）。
