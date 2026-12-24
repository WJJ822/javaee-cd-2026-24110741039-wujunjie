-- =====================================================================
-- ClassScoreManager 演示数据脚本（与 Database.java 的 seed() 一致）
-- 2 名教师 · 4 门课程 · 16 名学生 · 2 次考试 · 128 条成绩 · 18 个登录账号
-- 先执行 schema.sql，再执行本脚本（H2 2.2.224）
-- 所有演示账号初始密码均为 123456（PBKDF2-HMAC-SHA256 加盐哈希）
-- =====================================================================

-- 教师
INSERT INTO teacher (id, name, title) VALUES (1, '王思远', '副教授 · 软件工程系');
INSERT INTO teacher (id, name, title) VALUES (2, '李明悦', '讲师 · 计算机科学系');

-- 课程
INSERT INTO course (id, code, name, credit) VALUES (1, 'MATH101', '高等数学', 4.0);
INSERT INTO course (id, code, name, credit) VALUES (2, 'ENG101', '大学英语', 3.0);
INSERT INTO course (id, code, name, credit) VALUES (3, 'CS101', 'Java 程序设计', 3.5);
INSERT INTO course (id, code, name, credit) VALUES (4, 'CS102', '数据结构', 4.0);

-- 学生
INSERT INTO student (id, student_no, name, class_name, gender) VALUES (1, '20240101', '张梓涵', '软件工程1班', '女');
INSERT INTO student (id, student_no, name, class_name, gender) VALUES (2, '20240102', '李昊然', '软件工程1班', '男');
INSERT INTO student (id, student_no, name, class_name, gender) VALUES (3, '20240103', '王雨桐', '软件工程1班', '女');
INSERT INTO student (id, student_no, name, class_name, gender) VALUES (4, '20240104', '陈子墨', '软件工程1班', '男');
INSERT INTO student (id, student_no, name, class_name, gender) VALUES (5, '20240105', '刘思远', '软件工程1班', '男');
INSERT INTO student (id, student_no, name, class_name, gender) VALUES (6, '20240106', '赵一诺', '软件工程1班', '女');
INSERT INTO student (id, student_no, name, class_name, gender) VALUES (7, '20240107', '孙嘉懿', '软件工程1班', '男');
INSERT INTO student (id, student_no, name, class_name, gender) VALUES (8, '20240108', '周若曦', '软件工程1班', '女');
INSERT INTO student (id, student_no, name, class_name, gender) VALUES (9, '20240201', '吴俊熙', '计算机科学2班', '男');
INSERT INTO student (id, student_no, name, class_name, gender) VALUES (10, '20240202', '郑欣怡', '计算机科学2班', '女');
INSERT INTO student (id, student_no, name, class_name, gender) VALUES (11, '20240203', '冯亦辰', '计算机科学2班', '男');
INSERT INTO student (id, student_no, name, class_name, gender) VALUES (12, '20240204', '蒋语彤', '计算机科学2班', '女');
INSERT INTO student (id, student_no, name, class_name, gender) VALUES (13, '20240205', '韩沐阳', '计算机科学2班', '男');
INSERT INTO student (id, student_no, name, class_name, gender) VALUES (14, '20240206', '沈书瑶', '计算机科学2班', '女');
INSERT INTO student (id, student_no, name, class_name, gender) VALUES (15, '20240207', '许景铄', '计算机科学2班', '男');
INSERT INTO student (id, student_no, name, class_name, gender) VALUES (16, '20240208', '何清越', '计算机科学2班', '女');

-- 登录账号：教师 teacher / teacher2；学生用户名为学号（app_user.id 1 开始自增）
INSERT INTO app_user (username, password_hash, role, ref_id, display_name) VALUES ('teacher', 'pbkdf2$100000$Egg1pFin4ITKIbDdwHIqOg==$nEx9MSRROAcUI0peN2flSgcZbXIbS0OWv75msRKVtNQ=', 'teacher', 1, '王思远');
INSERT INTO app_user (username, password_hash, role, ref_id, display_name) VALUES ('teacher2', 'pbkdf2$100000$P5ar+2WQ9X5A25Uex+gIjw==$PdRlOcs01Oi7EoEVXUCitdC/aCULgq4Wu7yJQ91JvbQ=', 'teacher', 2, '李明悦');
INSERT INTO app_user (username, password_hash, role, ref_id, display_name) VALUES ('20240101', 'pbkdf2$100000$/gaFu7mgXSjjm6Kw/9hw8g==$OI4JHXrwk5v7RnjECtreKSAIf4djl4R/9dWCioVHFmQ=', 'student', 1, '张梓涵');
INSERT INTO app_user (username, password_hash, role, ref_id, display_name) VALUES ('20240102', 'pbkdf2$100000$NogCh6zliNBx2YqbTffnZA==$JEzNdrGReBDq4bv6buX/IZJIA11GwXNh5XJ5vsYw1rM=', 'student', 2, '李昊然');
INSERT INTO app_user (username, password_hash, role, ref_id, display_name) VALUES ('20240103', 'pbkdf2$100000$bOURmstWMnMsIOGm2iurWA==$ySAbHamktvbSNLbbibYQWIJFLKyLJJ4fZxvgHJ7HdWU=', 'student', 3, '王雨桐');
INSERT INTO app_user (username, password_hash, role, ref_id, display_name) VALUES ('20240104', 'pbkdf2$100000$HUgwx6mXmdroUA9q3PrlyQ==$adLKOl+w2/qvxKpmGHOiewtZv+aOV8EOJmkKtBL2I3g=', 'student', 4, '陈子墨');
INSERT INTO app_user (username, password_hash, role, ref_id, display_name) VALUES ('20240105', 'pbkdf2$100000$KMRTSaTjt0VJULrLTId5tw==$JfZNrhUkKc4APqcocsWDcAcJiOk970GLhWNPfcQA//U=', 'student', 5, '刘思远');
INSERT INTO app_user (username, password_hash, role, ref_id, display_name) VALUES ('20240106', 'pbkdf2$100000$8iBi4BZFCSFKp6xMNlEeKQ==$7tHJSsE3MF95yTdeLu8kiEoytjHQqyQRbngVF71AuO8=', 'student', 6, '赵一诺');
INSERT INTO app_user (username, password_hash, role, ref_id, display_name) VALUES ('20240107', 'pbkdf2$100000$1I2KzHeX0K/yXSHSNg30fA==$O+Djsn2nhJzfEvFbon3u2DuRwSruSErSsL1FIUUP9Vs=', 'student', 7, '孙嘉懿');
INSERT INTO app_user (username, password_hash, role, ref_id, display_name) VALUES ('20240108', 'pbkdf2$100000$Ldyi5iUj+RhOgOfx3UXOyQ==$88Xn6tVINUeKaBPtSBXQG+CvlpfI7HCsH1W+AP9/asQ=', 'student', 8, '周若曦');
INSERT INTO app_user (username, password_hash, role, ref_id, display_name) VALUES ('20240201', 'pbkdf2$100000$fDaVDu7OpktpjH1L+zc/ow==$z9oXDovV/w66ASWYRyeo3tBkkCL5F1fay++QKHGU2UM=', 'student', 9, '吴俊熙');
INSERT INTO app_user (username, password_hash, role, ref_id, display_name) VALUES ('20240202', 'pbkdf2$100000$87U6s+xZFEp+Yap3sqqpMg==$hr2KEOzza8rbCt5uHEgA0Ob27RZn8P0fj87X3q3nVOw=', 'student', 10, '郑欣怡');
INSERT INTO app_user (username, password_hash, role, ref_id, display_name) VALUES ('20240203', 'pbkdf2$100000$jjm38a6y2pCsk2WYoBBAxA==$mohmRWq1FjcYHGfSyK8jGsROKcVxBTy8aOFdHb6Bc1k=', 'student', 11, '冯亦辰');
INSERT INTO app_user (username, password_hash, role, ref_id, display_name) VALUES ('20240204', 'pbkdf2$100000$MQ/d/ERH9XxGzpceuQUKXQ==$1xGHVaNmuz96/ZoBbDnIGlN7Zs6kwa5fg8/mu66ZNXE=', 'student', 12, '蒋语彤');
INSERT INTO app_user (username, password_hash, role, ref_id, display_name) VALUES ('20240205', 'pbkdf2$100000$U76trIsDaxf4h5EZk2rvCg==$qThJXajGgB70OVnxqXchQtp/rE0FulAXY2rdkzq4gZk=', 'student', 13, '韩沐阳');
INSERT INTO app_user (username, password_hash, role, ref_id, display_name) VALUES ('20240206', 'pbkdf2$100000$vooO0lb1Gu4wbAp5V+ApPw==$vWtZ0dCyhdUzMboXm/WuwyYEXoX5+OQpJkTerpCDmAw=', 'student', 14, '沈书瑶');
INSERT INTO app_user (username, password_hash, role, ref_id, display_name) VALUES ('20240207', 'pbkdf2$100000$LLEvHoYMdz/uxAU3YiElhQ==$NdNYs2gaHLDsLUB4dVdVfghmEex+7OyHM8+Y+RSdrt4=', 'student', 15, '许景铄');
INSERT INTO app_user (username, password_hash, role, ref_id, display_name) VALUES ('20240208', 'pbkdf2$100000$hpPapGNNgLdxKuq5zJZKAQ==$NUlyI/WmJuaaOV6bo1MCQBnAvN3NudzC+HYkGiStMhE=', 'student', 16, '何清越');

-- 成绩：16 学生 × 4 课程 × 2 次考试 = 128 条（与 demoScore 公式完全一致）
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (1, 1, '期中考试', 57, 1);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (1, 1, '期末考试', 64, 1);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (1, 2, '期中考试', 79, 2);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (1, 2, '期末考试', 86, 2);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (1, 3, '期中考试', 71, 1);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (1, 3, '期末考试', 65, 1);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (1, 4, '期中考试', 80, 2);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (1, 4, '期末考试', 87, 2);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (2, 1, '期中考试', 73, 2);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (2, 1, '期末考试', 80, 2);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (2, 2, '期中考试', 65, 1);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (2, 2, '期末考试', 59, 1);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (2, 3, '期中考试', 74, 2);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (2, 3, '期末考试', 81, 2);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (2, 4, '期中考试', 66, 1);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (2, 4, '期末考试', 73, 1);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (3, 1, '期中考试', 89, 1);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (3, 1, '期末考试', 83, 1);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (3, 2, '期中考试', 81, 2);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (3, 2, '期末考试', 75, 2);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (3, 3, '期中考试', 60, 1);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (3, 3, '期末考试', 67, 1);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (3, 4, '期中考试', 97, 2);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (3, 4, '期末考试', 97, 2);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (4, 1, '期中考试', 75, 2);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (4, 1, '期末考试', 69, 2);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (4, 2, '期中考试', 84, 1);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (4, 2, '期末考试', 91, 1);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (4, 3, '期中考试', 76, 2);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (4, 3, '期末考试', 70, 2);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (4, 4, '期中考试', 68, 1);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (4, 4, '期末考试', 62, 1);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (5, 1, '期中考试', 91, 1);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (5, 1, '期末考试', 85, 1);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (5, 2, '期中考试', 52, 2);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (5, 2, '期末考试', 52, 2);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (5, 3, '期中考试', 92, 1);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (5, 3, '期末考试', 86, 1);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (5, 4, '期中考试', 71, 2);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (5, 4, '期末考试', 78, 2);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (6, 1, '期中考试', 64, 2);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (6, 1, '期末考试', 71, 2);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (6, 2, '期中考试', 86, 1);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (6, 2, '期末考试', 80, 1);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (6, 3, '期中考试', 78, 2);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (6, 3, '期末考试', 72, 2);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (6, 4, '期中考试', 87, 1);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (6, 4, '期末考试', 94, 1);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (7, 1, '期中考试', 80, 1);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (7, 1, '期末考试', 87, 1);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (7, 2, '期中考试', 72, 2);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (7, 2, '期末考试', 66, 2);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (7, 3, '期中考试', 81, 1);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (7, 3, '期末考试', 88, 1);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (7, 4, '期中考试', 73, 2);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (7, 4, '期末考试', 67, 2);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (8, 1, '期中考试', 59, 2);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (8, 1, '期末考试', 59, 2);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (8, 2, '期中考试', 75, 1);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (8, 2, '期末考试', 82, 1);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (8, 3, '期中考试', 67, 2);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (8, 3, '期末考试', 74, 2);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (8, 4, '期中考试', 89, 1);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (8, 4, '期末考试', 83, 1);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (9, 1, '期中考试', 82, 1);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (9, 1, '期末考试', 76, 1);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (9, 2, '期中考试', 61, 2);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (9, 2, '期末考试', 68, 2);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (9, 3, '期中考试', 83, 1);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (9, 3, '期末考试', 77, 1);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (9, 4, '期中考试', 62, 2);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (9, 4, '期末考试', 69, 2);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (10, 1, '期中考试', 85, 2);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (10, 1, '期末考试', 92, 2);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (10, 2, '期中考试', 77, 1);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (10, 2, '期末考试', 71, 1);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (10, 3, '期中考试', 69, 2);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (10, 3, '期末考试', 63, 2);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (10, 4, '期中考试', 78, 1);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (10, 4, '期末考试', 85, 1);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (11, 1, '期中考试', 71, 1);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (11, 1, '期末考试', 78, 1);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (11, 2, '期中考试', 93, 2);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (11, 2, '期末考试', 87, 2);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (11, 3, '期中考试', 56, 1);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (11, 3, '期末考试', 56, 1);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (11, 4, '期中考试', 64, 2);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (11, 4, '期末考试', 58, 2);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (12, 1, '期中考试', 87, 2);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (12, 1, '期末考试', 81, 2);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (12, 2, '期中考试', 79, 1);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (12, 2, '期末考试', 73, 1);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (12, 3, '期中考试', 95, 2);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (12, 3, '期末考试', 95, 2);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (12, 4, '期中考试', 80, 1);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (12, 4, '期末考试', 74, 1);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (13, 1, '期中考试', 73, 1);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (13, 1, '期末考试', 67, 1);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (13, 2, '期中考试', 82, 2);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (13, 2, '期末考试', 89, 2);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (13, 3, '期中考试', 74, 1);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (13, 3, '期末考试', 68, 1);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (13, 4, '期中考试', 96, 2);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (13, 4, '期末考试', 90, 2);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (14, 1, '期中考试', 65, 2);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (14, 1, '期末考试', 83, 2);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (14, 2, '期中考试', 57, 1);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (14, 2, '期末考试', 75, 1);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (14, 3, '期中考试', 79, 2);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (14, 3, '期末考试', 84, 2);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (14, 4, '期中考试', 58, 1);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (14, 4, '期末考试', 76, 1);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (15, 1, '期中考试', 62, 1);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (15, 1, '期末考试', 69, 1);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (15, 2, '期中考试', 84, 2);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (15, 2, '期末考试', 78, 2);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (15, 3, '期中考试', 63, 1);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (15, 3, '期末考试', 70, 1);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (15, 4, '期中考试', 85, 2);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (15, 4, '期末考试', 92, 2);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (16, 1, '期中考试', 78, 2);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (16, 1, '期末考试', 72, 2);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (16, 2, '期中考试', 70, 1);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (16, 2, '期末考试', 64, 1);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (16, 3, '期中考试', 79, 2);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (16, 3, '期末考试', 86, 2);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (16, 4, '期中考试', 71, 1);
INSERT INTO score (student_id, course_id, exam_name, score, teacher_id) VALUES (16, 4, '期末考试', 65, 1);

-- 校验：SELECT COUNT(*) FROM score;  -- 应为 128
