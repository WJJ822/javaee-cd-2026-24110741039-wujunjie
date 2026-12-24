package com.classscore;

import com.classscore.dao.StudentDao;
import com.classscore.dao.StatsDao;
import com.classscore.model.ClassStat;
import com.classscore.model.Course;
import com.classscore.model.CourseStat;
import com.classscore.model.Distribution;
import com.classscore.model.Overview;
import com.classscore.model.RankItem;
import com.classscore.model.ScoreEntryRow;
import com.classscore.model.Student;
import com.classscore.model.StudentSummary;
import com.classscore.model.User;
import com.classscore.service.AuthService;
import com.classscore.service.ScoreService;
import com.classscore.service.ServiceException;
import com.classscore.service.StatsService;
import com.classscore.util.Database;
import com.classscore.util.PasswordUtil;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/**
 * 无第三方测试框架的核心逻辑集成测试。
 *
 * <p>运行方式见 tests/run_tests.ps1：会使用临时 data 目录（-Dclassscore.home），
 * 不影响项目真实的 data/classscore.mv.db。</p>
 */
public class CoreTests {

    private static int pass = 0;
    private static int fail = 0;

    private static void check(String id, String desc, boolean ok) {
        if (ok) {
            pass++;
            System.out.println("PASS " + id + " " + desc);
        } else {
            fail++;
            System.out.println("FAIL " + id + " " + desc);
        }
    }

    private static void checkEq(String id, String desc, Object expected, Object actual) {
        boolean ok = expected == null ? actual == null : expected.equals(actual);
        check(id, desc + " (expected=" + expected + ", actual=" + actual + ")", ok);
    }

    public static void main(String[] args) throws Exception {
        Database.initialize();

        StatsService statsService = new StatsService();
        StatsDao statsDao = new StatsDao();
        ScoreService scoreService = new ScoreService();
        StudentDao studentDao = new StudentDao();
        AuthService authService = new AuthService();

        /* ---------- T-01 初始化 / 概览 ---------- */
        Overview ov = statsDao.overview("all");
        checkEq("T-01", "学生总数 16", 16, ov.getStudentCount());
        checkEq("T-02", "课程总数 4", 4, ov.getCourseCount());
        checkEq("T-03", "班级总数 2", 2, ov.getClassCount());
        checkEq("T-04", "成绩总数 128", 128, ov.getScoreCount());

        /* ---------- T-02 统计算术一致性 ---------- */
        double expectedPass = (ov.getScoreCount() - ov.getFailCount()) * 100.0 / ov.getScoreCount();
        check("T-05", "及格率 = (总记录-不及格)/总记录", Math.abs(expectedPass - ov.getPassRate()) < 1e-6);
        check("T-06", "平均分在 0..100", ov.getAverage() >= 0 && ov.getAverage() <= 100);
        check("T-07", "优秀率在 0..100", ov.getExcellentRate() >= 0 && ov.getExcellentRate() <= 100);

        List<Distribution> dist = statsDao.distribution("all");
        int sumDist = 0;
        for (Distribution d : dist) {
            sumDist += d.getCount();
        }
        checkEq("T-08", "五段分布人数之和 = 成绩总数", ov.getScoreCount(), sumDist);

        /* ---------- T-03 密码哈希 ---------- */
        String hash = PasswordUtil.hash("123456");
        check("T-09", "PBKDF2 哈希格式带迭代次数与盐", hash.startsWith("pbkdf2$100000$") && hash.split("\\$").length == 4);
        check("T-10", "正确密码校验通过", PasswordUtil.verify("123456", hash));
        check("T-11", "错误密码校验失败", !PasswordUtil.verify("1234567", hash));

        /* ---------- T-04 登录与角色 ---------- */
        User teacher = authService.login("teacher", "123456", "teacher");
        checkEq("T-12", "教师登录成功并返回角色 teacher", "teacher", teacher.getRole());
        check("T-13", "登录首页路径：教师 dashboard", "/teacher/dashboard".equals(authService.homePath(teacher)));

        boolean wrongPwdRejected = false;
        try {
            authService.login("teacher", "wrong", "teacher");
        } catch (ServiceException ex) {
            wrongPwdRejected = true;
        }
        check("T-14", "错误密码被拒绝", wrongPwdRejected);

        boolean roleMismatchRejected = false;
        try {
            authService.login("teacher", "123456", "student");
        } catch (ServiceException ex) {
            roleMismatchRejected = true;
        }
        check("T-15", "角色不匹配被拒绝", roleMismatchRejected);

        /* ---------- T-05 学生汇总与排名 ---------- */
        List<StudentSummary> summaries = statsService.summaries(null, null);
        checkEq("T-16", "学生汇总 16 条", 16, summaries.size());

        Map<String, Integer> rankByAvg = new HashMap<>();
        boolean rankOk = true;
        boolean sortedOk = true;
        for (int i = 0; i < summaries.size(); i++) {
            StudentSummary s = summaries.get(i);
            if (s.getScoreCount() > 0 && s.getRank() <= 0) {
                rankOk = false;
            }
            String key = s.getClassName() + "|" + s.getAverage();
            if (rankByAvg.containsKey(key) && rankByAvg.get(key) != s.getRank()) {
                rankOk = false;   // 同分应同名次
            }
            rankByAvg.put(key, s.getRank());
            if (i > 0 && summaries.get(i - 1).getClassName().equals(s.getClassName())
                    && summaries.get(i - 1).getAverage() < s.getAverage()) {
                sortedOk = false;
            }
        }
        check("T-17", "有成绩的学生排名均 ≥1，同分同名次", rankOk);
        check("T-18", "学生汇总按班级、平均分降序", sortedOk);

        /* ---------- T-06 成绩 upsert ---------- */
        String className = "软件工程1班";
        int courseId = 1;
        String exam = "期中考试";
        List<ScoreEntryRow> rows = scoreService.loadEntryRows(className, courseId, exam);
        checkEq("T-19", "整班录入行数 = 该班人数 8", 8, rows.size());
        ScoreEntryRow first = rows.get(0);
        int studentId = first.getStudent().getId();
        String originalText = first.getScoreText();

        Map<String, String> raw = new LinkedHashMap<>();
        raw.put(String.valueOf(studentId), "88");
        scoreService.saveBatch(1, className, courseId, exam, raw);
        List<ScoreEntryRow> after = scoreService.loadEntryRows(className, courseId, exam);
        double saved = -1;
        for (ScoreEntryRow r : after) {
            if (r.getStudent().getId() == studentId) {
                saved = r.getScore() == null ? -1 : r.getScore();
            }
        }
        check("T-20", "upsert 后该学生分数为 88", Math.abs(saved - 88.0) < 1e-6);

        /* ---------- T-07 留空即删除 ---------- */
        raw.put(String.valueOf(studentId), "   ");
        scoreService.saveBatch(1, className, courseId, exam, raw);
        Double deleted = null;
        boolean found = false;
        for (ScoreEntryRow r : scoreService.loadEntryRows(className, courseId, exam)) {
            if (r.getStudent().getId() == studentId) {
                found = true;
                deleted = r.getScore();
            }
        }
        check("T-21", "留空保存后该成绩被删除（不再记录）", !found || deleted == null);

        /* ---------- T-08 非法分数与原子性 ---------- */
        Map<String, String> invalid = new LinkedHashMap<>();
        invalid.put(String.valueOf(studentId), "101");
        boolean invalidRejected = false;
        try {
            scoreService.saveBatch(1, className, courseId, exam, invalid);
        } catch (ServiceException ex) {
            invalidRejected = true;
        }
        check("T-22", "分数 101 被校验拒绝", invalidRejected);

        Map<String, String> notNumber = new LinkedHashMap<>();
        notNumber.put(String.valueOf(studentId), "abc");
        boolean notNumberRejected = false;
        try {
            scoreService.saveBatch(1, className, courseId, exam, notNumber);
        } catch (ServiceException ex) {
            notNumberRejected = true;
        }
        check("T-23", "非数字分数被校验拒绝", notNumberRejected);

        // 恢复原始分数
        raw.put(String.valueOf(studentId), originalText);
        scoreService.saveBatch(1, className, courseId, exam, raw);
        String restored = "";
        for (ScoreEntryRow r : scoreService.loadEntryRows(className, courseId, exam)) {
            if (r.getStudent().getId() == studentId) {
                restored = r.getScoreText();
            }
        }
        checkEq("T-24", "恢复原始分数成功", originalText, restored);

        /* ---------- T-09 新增 / 删除学生（含登录账号） ---------- */
        String testNo = "T" + (System.currentTimeMillis() % 1000000);
        Student ns = new Student();
        ns.setStudentNo(testNo);
        ns.setName("测试学生");
        ns.setClassName("软件工程1班");
        ns.setGender("未填写");
        studentDao.insert(ns, testNo, PasswordUtil.hash("123456"));
        check("T-25", "新增学生后可查到该学号", studentDao.existsByNo(testNo));
        Student inserted = null;
        for (Student s : studentDao.listByClass("软件工程1班")) {
            if (testNo.equals(s.getStudentNo())) {
                inserted = s;
            }
        }
        check("T-26", "新增学生能按班级查到", inserted != null);
        if (inserted != null) {
            boolean canLogin = false;
            try {
                User su = authService.login(testNo, "123456", "student");
                canLogin = su != null && su.isStudent();
            } catch (ServiceException ex) {
                canLogin = false;
            }
            check("T-27", "新增学生自动创建的账号可登录", canLogin);
            studentDao.delete(inserted.getId());
            check("T-28", "删除学生后学号不存在", !studentDao.existsByNo(testNo));
        }

        /* ---------- T-10 统计分析 ---------- */
        List<ClassStat> cs = statsDao.classStats();
        checkEq("T-29", "班级统计返回 2 个班级", 2, cs.size());
        List<CourseStat> cors = statsDao.courseStats("all");
        checkEq("T-30", "课程统计返回 4 门课程", 4, cors.size());
        List<RankItem> top = statsDao.topStudents("all", 5);
        checkEq("T-31", "Top5 排行返回 5 条", 5, top.size());
        Map<Integer, Double> avgs = statsService.courseAverages(className);
        checkEq("T-32", "本班课程均分覆盖 4 门课程", 4, avgs.size());
        double ca = statsService.classAverage(className);
        check("T-33", "班级平均分在 0..100", ca >= 0 && ca <= 100);

        Database.shutdown();
        System.out.println("RESULT pass=" + pass + " fail=" + fail + " total=" + (pass + fail));
        System.exit(fail == 0 ? 0 : 1);
    }
}
