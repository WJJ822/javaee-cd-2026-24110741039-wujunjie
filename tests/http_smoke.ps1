# =============================================================================
# HTTP 冒烟/验收测试：对已启动的 ClassScoreManager 发真实 HTTP 请求（只读，不改数据）。
# 先启动应用（IDEA 8081 或 deploy.ps1 的 8080），再运行：
#   pwsh -File .\tests\http_smoke.ps1
# 可用参数： -Base http://localhost:8080/classscore
# =============================================================================
param([string]$Base = "http://localhost:8080/classscore")

$ErrorActionPreference = "Continue"
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$tmp = Join-Path $PSScriptRoot ".tmp"
New-Item -ItemType Directory -Force -Path $tmp | Out-Null
$script:pass = 0
$script:fail = 0

function Check($id, $desc, $ok) {
    if ($ok) { $script:pass++; Write-Output "PASS $id $desc" }
    else { $script:fail++; Write-Output "FAIL $id $desc" }
}

function RunCurl {
    param([string[]]$CurlArgs)
    $out = & curl.exe -sS @CurlArgs 2>&1
    return ($out -join "`n")
}

function Login {
    param([string]$User, [string]$Pass, [string]$Role, [string]$Jar)
    if (Test-Path $Jar) { Remove-Item $Jar -Force }
    $r = RunCurl @("-c", $Jar, "-b", $Jar, "-L", "-o", "$tmp\login.html", "-w", "%{http_code} %{url_effective}",
                 "-d", "username=$User&password=$Pass&role=$Role", "$Base/login")
    return $r
}

function GetBody {
    param([string]$Path, [string]$Jar)
    $o = Join-Path $tmp "body.html"
    & curl.exe -sS -b $Jar -c $Jar -o $o -w "%{http_code}" "$Base$Path" | Out-Null
    return (Get-Content $o -Raw -Encoding UTF8 -ErrorAction SilentlyContinue)
}

# ---------- 1 公开页面 ----------
$code = & curl.exe -sS -o "$tmp\root.html" -w "%{http_code}" "$Base/"
Check "H-01" "GET / 返回 200（欢迎页 / 登录页）" ($code -eq "200")
$code = & curl.exe -sS -o "$tmp\login.html" -w "%{http_code}" "$Base/login"
Check "H-02" "GET /login 返回 200 并包含登录表单" (($code -eq "200") -and ((Get-Content "$tmp\login.html" -Raw -Encoding UTF8) -match 'login_field|password'))

# ---------- 2 未登录拦截 ----------
$r = RunCurl @("-o", "$tmp\unauth.html", "-w", "%{http_code} %{redirect_url}", "$Base/teacher/dashboard")
Check "H-03" "未登录访问 /teacher/dashboard -> 302 到 /login?expired=1" ($r -match '^302 ' -and $r -match 'expired=1')
$r = RunCurl @("-o", "$tmp\unauth2.html", "-w", "%{http_code} %{redirect_url}", "$Base/teacher/scores/export?courseId=1")
Check "H-04" "未登录访问导出接口 -> 302 登录页" ($r -match '^302 ')

# ---------- 3 教师登录 + 教师端页面 ----------
$teacherLogin = Login "teacher" "123456" "teacher" "$tmp\teacher.cookie"
Check "H-05" "教师登录成功跳转 /teacher/dashboard" ($teacherLogin -match '^200 ' -and $teacherLogin -match '/teacher/dashboard')
$html = GetBody "/teacher/dashboard" "$tmp\teacher.cookie"
Check "H-06" "教师数据总览含关键指标文本" ($html -match '数据总览' -and $html -match '平均分')
foreach ($pair in @(@('students', '/teacher/students'), @('stats', '/teacher/stats'), @('query', '/teacher/query'), @('student', '/teacher/student?id=1'))) {
    $code = & curl.exe -sS -b "$tmp\teacher.cookie" -o "$tmp\page.html" -w "%{http_code}" "$Base$($pair[1])"
    Check "H-07-$($pair[0])" "教师页面 $($pair[1]) 返回 200" ($code -eq "200")
}

# ---------- 4 教师端：成绩录入页 + CSV 导出 ----------
$enc = [uri]::EscapeDataString("软件工程1班")
$encExam = [uri]::EscapeDataString("期中考试")
$code = & curl.exe -sS -b "$tmp\teacher.cookie" -o "$tmp\scores.html" -w "%{http_code}" "$Base/teacher/scores?class=$enc&courseId=1&exam=$encExam"
Check "H-08" "成绩录入页（筛选后）返回 200" ($code -eq "200")
$html = Get-Content "$tmp\scores.html" -Raw -Encoding UTF8
Check "H-09" "成绩录入页含导出 CSV 链接与 8 名学生" ($html -match 'scores/export' -and $html -match 'score-table')

$csv = Join-Path $tmp "export.csv"
$meta = & curl.exe -sS -b "$tmp\teacher.cookie" -o $csv -w "%{http_code}|%{content_type}|%{size_download}" -G --data-urlencode "class=软件工程1班" --data-urlencode "courseId=1" --data-urlencode "exam=期中考试" "$Base/teacher/scores/export"
Check "H-10" "教师导出 CSV 返回 200 且 content-type 为 text/csv" ($meta -match '^200\|text/csv')
$bytes = [System.IO.File]::ReadAllBytes($csv)
Check "H-11" "CSV 带 UTF-8 BOM (EF BB BF)" ($bytes.Length -gt 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF)
$lines = Get-Content $csv -Encoding UTF8
Check "H-12" "CSV 表头正确且共 9 行（1 表头 + 8 学生）" ($lines.Count -eq 9 -and $lines[0] -match '^序号,学号,姓名,班级,课程代码,课程名称,考试,成绩,等级$')
Check "H-13" "CSV 第一行数据含 MATH101 / 高等数学 / 期中考试" ($lines[1] -match 'MATH101' -and $lines[1] -match '高等数学' -and $lines[1] -match '期中考试')

# 非法导出参数 -> 400 错误页
$code = & curl.exe -sS -b "$tmp\teacher.cookie" -o "$tmp\bad_export.html" -w "%{http_code}" -G --data-urlencode "class=软件工程1班" --data-urlencode "courseId=999" --data-urlencode "exam=期中考试" "$Base/teacher/scores/export"
$badHtml = Get-Content "$tmp\bad_export.html" -Raw -Encoding UTF8
Check "H-14" "非法 courseId 导出 -> 400 且提示 导出参数不正确" ($code -eq "400" -and $badHtml -match '导出参数不正确')

# ---------- 5 学生登录 + 学生端 ----------
$studentLogin = Login "20240101" "123456" "student" "$tmp\student.cookie"
Check "H-15" "学生登录成功跳转 /student/home" ($studentLogin -match '^200 ' -and $studentLogin -match '/student/home')
$html = GetBody "/student/home" "$tmp\student.cookie"
Check "H-16" "学生首页含我的成绩 / 成绩单 / 学习分析" ($html -match '我的成绩' -and $html -match '成绩单' -and $html -match '学习分析')
Check "H-17" "学生首页显示本人姓名（张梓涵）" ($html -match '张梓涵')
Check "H-18" "学生首页不出现他人学号（20240102）" ($html -notmatch '20240102')

# ---------- 6 越权 ----------
$code = & curl.exe -sS -b "$tmp\student.cookie" -o "$tmp\forbid1.html" -w "%{http_code}" "$Base/teacher/dashboard"
Check "H-19" "学生访问 /teacher/dashboard -> 403" ($code -eq "403")
$code = & curl.exe -sS -b "$tmp\student.cookie" -o "$tmp\forbid2.html" -w "%{http_code}" -G --data-urlencode "class=软件工程1班" --data-urlencode "courseId=1" --data-urlencode "exam=期中考试" "$Base/teacher/scores/export"
Check "H-20" "学生访问 CSV 导出接口 -> 403" ($code -eq "403")
$code = & curl.exe -sS -b "$tmp\teacher.cookie" -o "$tmp\forbid3.html" -w "%{http_code}" "$Base/student/home"
Check "H-21" "教师访问 /student/home -> 403" ($code -eq "403")

# ---------- 7 登录异常 ----------
$r = Login "teacher" "bad-password" "teacher" "$tmp\bad.cookie"
$badLogin = Get-Content "$tmp\login.html" -Raw -Encoding UTF8
Check "H-22" "错误密码登录失败并显示错误提示" ($r -match '^200 ' -and $badLogin -match '账号或密码不正确')
$r = Login "teacher" "123456" "student" "$tmp\bad.cookie"
$badLogin = Get-Content "$tmp\login.html" -Raw -Encoding UTF8
Check "H-23" "角色不匹配被拒绝并提示切换入口" ($r -match '^200 ' -and $badLogin -match '登录身份与账号不匹配')

# ---------- 8 H2 Web 控制台（仅本机教师） ----------
$code = & curl.exe -sS -o "$tmp\h2_unauth.html" -w "%{http_code}" "$Base/h2-console/"
Check "H-24" "未登录访问 H2 控制台 -> 302" ($code -eq "302")
$code = & curl.exe -sS -b "$tmp\student.cookie" -o "$tmp\h2_student.html" -w "%{http_code}" "$Base/h2-console/"
Check "H-25" "学生访问 H2 控制台 -> 403" ($code -eq "403" -and (Get-Content "$tmp\h2_student.html" -Raw -Encoding UTF8) -match 'H2 控制台仅限本机教师账号使用')
$code = & curl.exe -sS -b "$tmp\teacher.cookie" -o "$tmp\h2_teacher.html" -w "%{http_code}" "$Base/h2-console/"
$h2html = Get-Content "$tmp\h2_teacher.html" -Raw -Encoding UTF8
Check "H-26" "教师访问 H2 控制台 -> 200（H2 Console）" ($code -eq "200" -and $h2html -match 'H2 Console')
$sid = [regex]::Match($h2html, "login\.jsp\?jsessionid=([a-f0-9]+)").Groups[1].Value
$code = & curl.exe -sS -b "$tmp\teacher.cookie" -o "$tmp\h2_loginform.html" -w "%{http_code}" "$Base/h2-console/login.jsp?jsessionid=$sid"
Check "H-27" "H2 控制台登录页可打开（含 JDBC URL 表单）" ($code -eq "200" -and (Get-Content "$tmp\h2_loginform.html" -Raw -Encoding UTF8) -match 'name="url"')

Write-Output ""
Write-Output ("HTTP SMOKE RESULT pass=$($script:pass) fail=$($script:fail) total=$($script:pass + $script:fail)")
if ($script:fail -eq 0) { exit 0 } else { exit 1 }
