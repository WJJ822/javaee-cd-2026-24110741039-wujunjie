# ============================================================================
# 运行 tests/db_consistency_check.sql（H2 Shell），断言 14 条全部 OK。
# 用法：pwsh -File .\tests\run_db_consistency.ps1
# 若 db\init_db 不存在，先自动调用 db\run_init.ps1。
# ============================================================================
$ErrorActionPreference = "Continue"
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

$root = Split-Path -Parent $PSScriptRoot
$jar = Join-Path $root "web\WEB-INF\lib\h2-2.2.224.jar"
$dbFile = Join-Path $root "db\init_db\classscore.mv.db"
if (-not (Test-Path $dbFile)) {
    Write-Output "db\init_db 不存在，先运行 db\run_init.ps1 ..."
    & powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $root "db\run_init.ps1") | Out-Host
}
$url = "jdbc:h2:file:" + ((Join-Path $root "db\init_db\classscore").Replace("\", "/")) + ";MODE=MySQL;DATABASE_TO_LOWER=TRUE"
$sql = Get-Content (Join-Path $PSScriptRoot "db_consistency_check.sql") -Raw -Encoding UTF8
$java = "D:\java\bin\java.exe"
$out = & $java "-Dfile.encoding=UTF-8" -cp $jar org.h2.tools.Shell -url $url -user sa -sql $sql 2>&1
$out | ForEach-Object { Write-Output $_ }
$ok = (@($out | Where-Object { $_ -match "\|\s*OK\s*\|" })).Count
$bad = (@($out | Where-Object { $_ -match "\|\s*FAIL\s*\|" })).Count
$total = 14
Write-Output ""
Write-Output ("DB CONSISTENCY RESULT pass=$ok fail=$bad total=$total")
if ($bad -eq 0 -and $ok -eq $total) { exit 0 } else { exit 1 }
