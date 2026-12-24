package com.classscore.service;

import com.classscore.dao.StudentDao;
import com.classscore.model.Student;

import java.sql.SQLException;
import java.util.List;

/**
 * 学生管理业务入口。
 *
 * <p>Servlet 只依赖本类，不再直接访问 DAO，保证“控制层 → 业务层 → 持久层”的分层约束；
 * 所有 SQLException 统一转换为 ServiceException，错误提示由上层统一展示。</p>
 */
public class StudentService {

    private final StudentDao studentDao = new StudentDao();

    public List<Student> listByClass(String className) {
        try {
            return studentDao.listByClass(className);
        } catch (SQLException ex) {
            throw new ServiceException("读取班级学生失败", ex);
        }
    }

    public Student findById(int id) {
        try {
            return studentDao.findById(id);
        } catch (SQLException ex) {
            throw new ServiceException("读取学生信息失败", ex);
        }
    }

    public List<String> listClasses() {
        try {
            return studentDao.listClasses();
        } catch (SQLException ex) {
            throw new ServiceException("读取班级列表失败", ex);
        }
    }

    public boolean existsByNo(String studentNo) {
        try {
            return studentDao.existsByNo(studentNo);
        } catch (SQLException ex) {
            throw new ServiceException("校验学号失败", ex);
        }
    }

    public void insert(Student student, String username, String passwordHash) {
        try {
            studentDao.insert(student, username, passwordHash);
        } catch (SQLException ex) {
            throw new ServiceException("新增学生失败", ex);
        }
    }

    public boolean delete(int studentId) {
        try {
            return studentDao.delete(studentId);
        } catch (SQLException ex) {
            throw new ServiceException("删除学生失败", ex);
        }
    }
}
