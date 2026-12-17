package com.startline.api.controller;

import com.startline.api.util.DBUtil;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;

/**
 * 健康检查接口：验证 Web 容器、HikariCP 连接池与数据库连接状态。
 */
@WebServlet("/health")
public class HealthServlet extends HttpServlet {

    private static final DateTimeFormatter TIME_FORMAT = DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm:ss");

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        resp.setContentType("application/json;charset=UTF-8");
        boolean dbOk = DBUtil.isHealthy();
        Object online = getServletContext().getAttribute("onlineUsers");
        int onlineUsers = online instanceof Integer ? (Integer) online : 0;
        String dbStatus = dbOk ? "UP" : "DOWN";
        String json = "{"
                + "\"code\":0,"
                + "\"msg\":\"ok\","
                + "\"data\":{"
                + "\"service\":\"startline-api\","
                + "\"version\":\"0.2.0\","
                + "\"time\":\"" + LocalDateTime.now().format(TIME_FORMAT) + "\","
                + "\"db\":\"" + dbStatus + "\","
                + "\"onlineUsers\":" + onlineUsers
                + "}}";
        resp.getWriter().write(json);
    }
}
