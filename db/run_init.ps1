# =============================================================================
# 使用 H2 的 RunScript 工具，从零创建一个「独立演示库」：
#   db/init_db/classscore.mv.db
# 用途：评审/答辩时可现场演示“一键建库并跑通”的数据库脚本，
#       不影响项目运行时 data/classscore.mv.db 的真实数据。
# 用法： pwsh -File .\db\run_init.ps1   （或 PowerShell 5.1 亦可）
# =============================================================================
$ErrorActionPreference = "Stop"
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$root = Split-Path -Parent $here

$jdk = "C:\Program Files\Microsoft\jdk-17.0.12.7-hotspot"
if (-not (Test-Path (Join-Path $jdk "bin\java.exe"))) { $jdk = "D:\java" }
$jar = Join-Path $root "web\WEB-INF\lib\h2-2.2.224.jar"
$dbDir = Join-Path $here "init_db"
New-Item -ItemType Directory -Force -Path $dbDir | Out-Null
$url = "jdbc:h2:file:" + ($dbDir -replace '\\', '/') + "/classscore;MODE=MySQL;DATABASE_TO_LOWER=TRUE"

$java = Join-Path $jdk "bin\java.exe"
Write-Host "[1/3] 建表 schema.sql ..."
& $java "-Dfile.encoding=UTF-8" -cp $jar org.h2.tools.RunScript -url $url -user sa -script (Join-Path $here "schema.sql")
if ($LASTEXITCODE -ne 0) { throw "schema.sql failed" }

Write-Host "[2/3] 写入演示数据 seed_demo.sql ..."
& $java "-Dfile.encoding=UTF-8" -cp $jar org.h2.tools.RunScript -url $url -user sa -script (Join-Path $here "seed_demo.sql")
if ($LASTEXITCODE -ne 0) { throw "seed_demo.sql failed" }

Write-Host "[3/3] 校验行数 ..."
& $java "-Dfile.encoding=UTF-8" -cp $jar org.h2.tools.Shell -url $url -user sa -sql "SELECT (SELECT COUNT(*) FROM student) AS students, (SELECT COUNT(*) FROM course) AS courses, (SELECT COUNT(*) FROM teacher) AS teachers, (SELECT COUNT(*) FROM app_user) AS users, (SELECT COUNT(*) FROM score) AS scores"

Write-Host ""
Write-Host "OK: $dbDir\classscore.mv.db"
Write-Host "连接串: $url"
Write-Host "可把连接串配置给支持 JDBC 的工具（如 IntelliJ Database / DBeaver，驱动 h2-2.2.224.jar），用户 sa 空密码。"
