# =============================================================================
# CoreTests 运行脚本：编译 src 与 tests，使用临时 H2 数据目录跑核心逻辑集成测试。
# 用法： powershell -ExecutionPolicy Bypass -File .\tests\run_tests.ps1
# 不会改动项目真实的 data\classscore.mv.db。
# =============================================================================
$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot

$jdk = "C:\Program Files\Microsoft\jdk-17.0.12.7-hotspot"
if (-not (Test-Path (Join-Path $jdk "bin\javac.exe"))) { $jdk = "D:\java" }
$tomcat = "D:\apache-tomcat-9.0.122-windows-x64\apache-tomcat-9.0.122"

$lib = Join-Path $root "web\WEB-INF\lib"
$cp = @(
    (Join-Path $tomcat "lib\servlet-api.jar"),
    (Join-Path $tomcat "lib\jsp-api.jar"),
    (Join-Path $lib "h2-2.2.224.jar"),
    (Join-Path $lib "jstl-1.2.jar")
) -join ";"

$build = Join-Path $root "tests\.build"
$tmp = Join-Path $root "tests\.tmp"
if (Test-Path $build) { Remove-Item $build -Recurse -Force }
if (Test-Path $tmp) { Remove-Item $tmp -Recurse -Force }
New-Item -ItemType Directory -Force -Path $build | Out-Null
New-Item -ItemType Directory -Force -Path $tmp | Out-Null

$sources = @(Get-ChildItem (Join-Path $root "src") -Recurse -Filter *.java | ForEach-Object FullName)
$sources += (Join-Path $PSScriptRoot "com\classscore\CoreTests.java")

Write-Output "[1/2] 编译 src + tests ..."
& (Join-Path $jdk "bin\javac.exe") --release 17 -encoding UTF-8 -cp $cp -d $build @sources
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

Write-Output "[2/2] 运行 CoreTests（临时数据目录）..."
$outFile = Join-Path $tmp "tests.out.txt"
$errFile = Join-Path $tmp "tests.err.txt"
$jargs = @("-Dclassscore.home=$tmp", "-Dfile.encoding=UTF-8", "-cp", "$build;$lib\h2-2.2.224.jar", "com.classscore.CoreTests")
$proc = Start-Process -FilePath (Join-Path $jdk "bin\java.exe") -ArgumentList $jargs -Wait -PassThru -NoNewWindow -RedirectStandardOutput $outFile -RedirectStandardError $errFile
Get-Content $outFile -Encoding UTF8 | ForEach-Object { Write-Output $_ }
$errText = Get-Content $errFile -Encoding UTF8 -ErrorAction SilentlyContinue
if ($errText) { Write-Output "[stderr] $errText" }
$code = $proc.ExitCode
if ($code -eq 0) { Write-Output "ALL TESTS PASSED" } else { Write-Output "TESTS FAILED ($code)" }
exit $code


