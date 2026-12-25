# db/ — 建库脚本与初始化数据

本目录满足课程设计对「`db/`：建库脚本与初始化数据脚本，能否一键建库并跑通」的要求。

> **表名说明**：`schema.sql` 只创建 5 张表 `teacher / course / student / score / app_user`，**没有 `student_score` 表**；成绩表是 `score`。`tests/db_consistency_check.sql` 的 C01 会验证这一点。

| 文件 | 作用 |
|---|---|
| `schema.sql` | 5 张表 `teacher / course / student / score / app_user` 的 DDL 与 3 个索引（H2 2.2.224，`MODE=MySQL`）；**先 DROP 再 CREATE**，只用于空库/演示库初始化 |
| `seed_demo.sql` | 演示数据：2 名教师、4 门课程、16 名学生、18 个登录账号、2 次考试共 128 条成绩；与 `Database.java` 的 `seed()` / `demoScore()` 完全一致 |
| `run_init.ps1` | 一键：建表 → 写入演示数据 → 校验行数（生成 `db/init_db/classscore.mv.db`） |

## 两种初始化方式

### 方式 A（默认，运行时自动）

应用启动时 `AppContextListener` 调用 `Database.initialize()`：

1. 在 `data/` 下创建 H2 文件数据库 `classscore.mv.db`；
2. 执行 `CREATE TABLE IF NOT EXISTS ...`（与 `schema.sql` 等价）；
3. 若 `app_user` 表为空，则在事务内写入与 `seed_demo.sql` 等价的演示数据。

因此正常启动**不需要手工执行本目录的 SQL**。重置数据：停止 Tomcat → 删除 `data/` → 重启。

### 方式 B（一键独立演示库，评审时可用）

```powershell
pwsh -File .\db\run_init.ps1
```

脚本使用 `h2-2.2.224.jar` 的 `org.h2.tools.RunScript`，在 `db/init_db/classscore.mv.db` 生成一个与运行时数据一致的独立数据库，并输出校验：

```
students | courses | teachers | users | scores
16       | 4       | 2        | 18    | 128
```

也可手工执行（在项目根目录）：

```powershell
$jar = "web\WEB-INF\lib\h2-2.2.224.jar"
$url = "jdbc:h2:file:db/init_db/classscore;MODE=MySQL;DATABASE_TO_LOWER=TRUE"
java -cp $jar org.h2.tools.RunScript -url $url -user sa -script db/schema.sql
java -cp $jar org.h2.tools.RunScript -url $url -user sa -script db/seed_demo.sql
```

## 说明

- 演示账号初始密码均为 `123456`，`password_hash` 为 PBKDF2-HMAC-SHA256（100,000 次迭代、16 字节随机盐、256 位密钥）。
  `seed_demo.sql` 里的哈希由同样的算法生成，可直接用 `PasswordUtil.verify("123456", hash)` 校验通过。
- `score` 的 `UNIQUE (student_id, course_id, exam_name)`、`ON DELETE CASCADE` 等约束与运行时自动建表完全一致。
- `schema.sql` 含 `DROP TABLE`，**请勿对含有真实数据的 `data/` 数据库执行**；它只面向 `db/init_db/` 或一个全新的库。
- `db/init_db/` 属于本地初始化产物，不纳入版本库（见 `.gitignore`）。
