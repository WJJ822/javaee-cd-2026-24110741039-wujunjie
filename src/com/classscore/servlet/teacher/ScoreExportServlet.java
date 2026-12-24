package com.classscore.servlet.teacher;

import com.classscore.model.Course;
import com.classscore.model.ScoreEntryRow;
import com.classscore.model.Student;
import com.classscore.service.ScoreService;
import com.classscore.service.ServiceException;
import com.classscore.servlet.BaseServlet;
import com.classscore.util.WebUtil;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.io.PrintWriter;
import java.util.Arrays;
import java.util.List;

/**
 * 教师端扩展功能：按“班级 + 课程 + 考试”导出整班成绩为 CSV。
 *
 * <p>输出带 UTF-8 BOM，Excel 可直接打开；分数为空的学生在“成绩”列留空。
 * 只允许教师访问（路径位于 /teacher/*，由 AuthFilter 统一校验角色）。</p>
 */
@WebServlet(name = "teacherScoreExportServlet", urlPatterns = "/teacher/scores/export")
public class ScoreExportServlet extends BaseServlet {

    private static final long serialVersionUID = 1L;

    private final ScoreService scoreService = new ScoreService();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String className = request.getParameter("class");
        int courseId = WebUtil.intOrDefault(request.getParameter("courseId"), 0);
        String exam = request.getParameter("exam");

        try {
            if (className == null || !scoreService.listClassNames().contains(className)) {
                forwardError(request, response, 400, "导出参数不正确", "请选择有效的班级");
                return;
            }
            Course course = null;
            for (Course item : scoreService.listCourses()) {
                if (item.getId() == courseId) {
                    course = item;
                    break;
                }
            }
            if (course == null) {
                forwardError(request, response, 400, "导出参数不正确", "请选择有效的课程");
                return;
            }
            if (exam == null || !Arrays.asList(ScoreService.EXAMS).contains(exam)) {
                forwardError(request, response, 400, "导出参数不正确", "请选择有效的考试");
                return;
            }

            List<ScoreEntryRow> rows = scoreService.loadEntryRows(className, courseId, exam);
            int examIndex = Arrays.asList(ScoreService.EXAMS).indexOf(exam);
            String fileName = "scores_" + courseId + (examIndex == 0 ? "_midterm" : "_final") + ".csv";

            response.setCharacterEncoding("UTF-8");
            response.setContentType("text/csv;charset=UTF-8");
            response.setHeader("Content-Disposition", "attachment; filename=\"" + fileName + "\"");
            response.setHeader("Cache-Control", "no-store, no-cache, must-revalidate");

            PrintWriter out = response.getWriter();
            out.write('\uFEFF');
            out.println("序号,学号,姓名,班级,课程代码,课程名称,考试,成绩,等级");
            int index = 1;
            for (ScoreEntryRow row : rows) {
                Student student = row.getStudent();
                out.println(String.join(",",
                        String.valueOf(index++),
                        csv(student.getStudentNo()),
                        csv(student.getName()),
                        csv(student.getClassName()),
                        csv(course.getCode()),
                        csv(course.getName()),
                        csv(exam),
                        csv(row.getScoreText()),
                        csv(gradeLabel(row.getGradeClass()))));
            }
            out.flush();
        } catch (ServiceException ex) {
            forwardError(request, response, 500, "成绩导出失败", ex.getMessage());
        }
    }

    private static String csv(String value) {
        if (value == null) {
            return "";
        }
        if (value.indexOf(',') >= 0 || value.indexOf('"') >= 0
                || value.indexOf('\n') >= 0 || value.indexOf('\r') >= 0) {
            return "\"" + value.replace("\"", "\"\"") + "\"";
        }
        return value;
    }

    private static String gradeLabel(String gradeClass) {
        switch (gradeClass) {
            case "great":
                return "优秀";
            case "good":
                return "良好";
            case "mid":
                return "中等";
            case "pass":
                return "及格";
            case "fail":
                return "不及格";
            default:
                return "";
        }
    }
}
