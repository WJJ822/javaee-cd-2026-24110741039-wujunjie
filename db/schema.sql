-- =====================================================================
-- ClassScoreManager 数据库建表脚本（H2 2.2.224，MODE=MySQL）
-- 与 src/com/classscore/util/Database.java 的 createSchema() 一一对应。
-- 说明：脚本先 DROP 再 CREATE，仅用于「空库 / 演示库」初始化。
--       实际运行时应用会在首次启动时自动建表（无需手工执行本脚本）。
--       执行方式：java -cp h2-2.2.224.jar org.h2.tools.RunScript -url
--                 "jdbc:h2:file:../data/classscore;MODE=MySQL;DATABASE_TO_LOWER=TRUE" -user sa -script schema.sql
-- =====================================================================
-- 表清单：teacher / course / student / score / app_user，共 5 张。
-- 注意：本系统**没有 student_score 表**；成绩表名就是 score（student_id / course_id / exam_name / score ...）。

DROP TABLE IF EXISTS score;
DROP TABLE IF EXISTS app_user;
DROP TABLE IF EXISTS student;
DROP TABLE IF EXISTS course;
DROP TABLE IF EXISTS teacher;

CREATE TABLE teacher (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(50) NOT NULL,
    title VARCHAR(40) DEFAULT '任课教师'
);

CREATE TABLE course (
    id INT AUTO_INCREMENT PRIMARY KEY,
    code VARCHAR(20) NOT NULL UNIQUE,
    name VARCHAR(60) NOT NULL,
    credit DECIMAL(3,1) NOT NULL DEFAULT 3.0
);

CREATE TABLE student (
    id INT AUTO_INCREMENT PRIMARY KEY,
    student_no VARCHAR(30) NOT NULL UNIQUE,
    name VARCHAR(50) NOT NULL,
    class_name VARCHAR(60) NOT NULL,
    gender VARCHAR(10) DEFAULT '未填写',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE score (
    id INT AUTO_INCREMENT PRIMARY KEY,
    student_id INT NOT NULL,
    course_id INT NOT NULL,
    exam_name VARCHAR(30) NOT NULL,
    score DECIMAL(5,2) NOT NULL,
    teacher_id INT,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uk_score_student_course_exam UNIQUE (student_id, course_id, exam_name),
    CONSTRAINT fk_score_student FOREIGN KEY (student_id) REFERENCES student(id) ON DELETE CASCADE,
    CONSTRAINT fk_score_course FOREIGN KEY (course_id) REFERENCES course(id) ON DELETE CASCADE,
    CONSTRAINT fk_score_teacher FOREIGN KEY (teacher_id) REFERENCES teacher(id) ON DELETE SET NULL
);

CREATE TABLE app_user (
    id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    role VARCHAR(20) NOT NULL,
    ref_id INT NOT NULL,
    display_name VARCHAR(50) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_student_class ON student(class_name);
CREATE INDEX idx_score_student ON score(student_id);
CREATE INDEX idx_score_course ON score(course_id);
