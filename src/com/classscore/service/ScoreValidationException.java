package com.classscore.service;

/**
 * 成绩输入校验失败（必填、数字格式、0–100 范围、无成绩可保存等）。
 *
 * <p>继承 {@link ServiceException}，Servlet 仍按统一业务异常处理；
 * 数据库 {@code SQLException} 由 {@link ScoreService} 包装为 {@code ServiceException}。
 */
public class ScoreValidationException extends ServiceException {

    private static final long serialVersionUID = 1L;

    public ScoreValidationException(String message) {
        super(message);
    }
}
