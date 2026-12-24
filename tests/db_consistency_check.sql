-- ============================================================================
-- db_consistency_check.sql
-- 用法：先 pwsh -File .\db\run_init.ps1 生成 db/init_db，再运行
--       pwsh -File .\tests\run_db_consistency.ps1
-- 目的：用 SQL 复核 seed_demo.sql 初始化后的数据与固定期望一致，
--       并与页面（/teacher/dashboard）显示数字对照：
--       学生 16、平均分 75.578125（显示 75.6）、及格率 91.40625%（117/128）、
--       优秀率 10.15625%（13/128）、128 条成绩、不及格 11 人次。
-- 每条结果：check_item | status(OK/FAIL) | actual | expected
-- ============================================================================

-- C01：当前 schema 里没有 student_score 表（教师反馈第 3 题的复核）
SELECT 'C01_student_score_absent' AS check_item,
       CASE WHEN COUNT(*) = 0 THEN 'OK' ELSE 'FAIL' END AS status,
       COUNT(*) AS actual, 0 AS expected
FROM INFORMATION_SCHEMA.TABLES
WHERE UPPER(TABLE_NAME) = 'STUDENT_SCORE';

-- C02-C07：5 张表的行数 + app_user 角色数 + score 总数
SELECT 'C02_teacher_rows' AS check_item,
       CASE WHEN COUNT(*) = 2 THEN 'OK' ELSE 'FAIL' END AS status,
       COUNT(*) AS actual, 2 AS expected
FROM teacher
UNION ALL
SELECT 'C03_course_rows', CASE WHEN COUNT(*) = 4 THEN 'OK' ELSE 'FAIL' END, COUNT(*), 4 FROM course
UNION ALL
SELECT 'C04_student_rows', CASE WHEN COUNT(*) = 16 THEN 'OK' ELSE 'FAIL' END, COUNT(*), 16 FROM student
UNION ALL
SELECT 'C05_app_user_rows', CASE WHEN COUNT(*) = 18 THEN 'OK' ELSE 'FAIL' END, COUNT(*), 18 FROM app_user
UNION ALL
SELECT 'C07_score_rows', CASE WHEN COUNT(*) = 128 THEN 'OK' ELSE 'FAIL' END, COUNT(*), 128 FROM score;

-- C06：角色分布 teacher=2, student=16
SELECT 'C06_role_counts' AS check_item,
       CASE WHEN SUM(CASE WHEN role = 'teacher' THEN 1 ELSE 0 END) = 2
              AND SUM(CASE WHEN role = 'student' THEN 1 ELSE 0 END) = 16
            THEN 'OK' ELSE 'FAIL' END AS status,
       CAST(SUM(CASE WHEN role = 'teacher' THEN 1 ELSE 0 END) AS VARCHAR)
         || '|' || CAST(SUM(CASE WHEN role = 'student' THEN 1 ELSE 0 END) AS VARCHAR) AS actual,
       '2|16' AS expected
FROM app_user;

-- C08：五段分布 11 | 28 | 40 | 36 | 13，合计 128
SELECT 'C08_distribution' AS check_item,
       CASE WHEN SUM(CASE WHEN score < 60 THEN 1 ELSE 0 END) = 11
              AND SUM(CASE WHEN score >= 60 AND score < 70 THEN 1 ELSE 0 END) = 28
              AND SUM(CASE WHEN score >= 70 AND score < 80 THEN 1 ELSE 0 END) = 40
              AND SUM(CASE WHEN score >= 80 AND score < 90 THEN 1 ELSE 0 END) = 36
              AND SUM(CASE WHEN score >= 90 THEN 1 ELSE 0 END) = 13
              AND COUNT(*) = 128
            THEN 'OK' ELSE 'FAIL' END AS status,
       CAST(SUM(CASE WHEN score < 60 THEN 1 ELSE 0 END) AS VARCHAR) || '|'
         || CAST(SUM(CASE WHEN score >= 60 AND score < 70 THEN 1 ELSE 0 END) AS VARCHAR) || '|'
         || CAST(SUM(CASE WHEN score >= 70 AND score < 80 THEN 1 ELSE 0 END) AS VARCHAR) || '|'
         || CAST(SUM(CASE WHEN score >= 80 AND score < 90 THEN 1 ELSE 0 END) AS VARCHAR) || '|'
         || CAST(SUM(CASE WHEN score >= 90 THEN 1 ELSE 0 END) AS VARCHAR) AS actual,
       '11|28|40|36|13' AS expected
FROM score;

-- C09：整体指标 = 页面 /teacher/dashboard 显示的值（data-count 原值）
--     avg 75.578125；及格 117/128 = 91.40625%；优秀 13/128 = 10.15625%；不及格 11
SELECT 'C09_overall_stats' AS check_item,
       CASE WHEN ROUND(AVG(score), 6) = 75.578125
              AND SUM(CASE WHEN score >= 60 THEN 1 ELSE 0 END) = 117
              AND SUM(CASE WHEN score >= 90 THEN 1 ELSE 0 END) = 13
              AND SUM(CASE WHEN score < 60 THEN 1 ELSE 0 END) = 11
            THEN 'OK' ELSE 'FAIL' END AS status,
       CAST(ROUND(AVG(score), 6) AS VARCHAR) || '|'
         || CAST(SUM(CASE WHEN score >= 60 THEN 1 ELSE 0 END) AS VARCHAR) || '|'
         || CAST(SUM(CASE WHEN score >= 90 THEN 1 ELSE 0 END) AS VARCHAR) || '|'
         || CAST(SUM(CASE WHEN score < 60 THEN 1 ELSE 0 END) AS VARCHAR) AS actual,
       '75.578125|117|13|11' AS expected
FROM score;

-- C10：唯一键 (student_id, course_id, exam_name) 下没有重复
SELECT 'C10_duplicate_score_keys' AS check_item,
       CASE WHEN COUNT(*) = 0 THEN 'OK' ELSE 'FAIL' END AS status,
       COUNT(*) AS actual, 0 AS expected
FROM (SELECT student_id, course_id, exam_name FROM score
      GROUP BY student_id, course_id, exam_name HAVING COUNT(*) > 1) d;

-- C11：没有孤儿成绩（外键 CASCADE 的完整性）
SELECT 'C11_orphan_scores' AS check_item,
       CASE WHEN COUNT(*) = 0 THEN 'OK' ELSE 'FAIL' END AS status,
       COUNT(*) AS actual, 0 AS expected
FROM score sc
LEFT JOIN student s ON s.id = sc.student_id
LEFT JOIN course c ON c.id = sc.course_id
WHERE s.id IS NULL OR c.id IS NULL;

-- C12：没有孤儿账号（app_user.ref_id 必须指向 student / teacher）
SELECT 'C12_orphan_accounts' AS check_item,
       CASE WHEN COUNT(*) = 0 THEN 'OK' ELSE 'FAIL' END AS status,
       COUNT(*) AS actual, 0 AS expected
FROM app_user u
LEFT JOIN student s ON u.role = 'student' AND s.id = u.ref_id
LEFT JOIN teacher t ON u.role = 'teacher' AND t.id = u.ref_id
WHERE (u.role = 'student' AND s.id IS NULL)
   OR (u.role = 'teacher' AND t.id IS NULL)
   OR u.role NOT IN ('student', 'teacher');

-- C13：种子数据样例 —— 张梓涵（student_id=1）高等数学（course_id=1）期中 = 57
SELECT 'C13_sample_score_57' AS check_item,
       CASE WHEN COUNT(*) = 1 THEN 'OK' ELSE 'FAIL' END AS status,
       COUNT(*) AS actual, 1 AS expected
FROM score
WHERE student_id = 1 AND course_id = 1 AND exam_name = '期中考试' AND score = 57;

-- C14：teacher_id 外键有效（无指向不存在教师的成绩）
SELECT 'C14_valid_teacher_fk' AS check_item,
       CASE WHEN COUNT(*) = 0 THEN 'OK' ELSE 'FAIL' END AS status,
       COUNT(*) AS actual, 0 AS expected
FROM score sc
WHERE sc.teacher_id IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM teacher t WHERE t.id = sc.teacher_id);
