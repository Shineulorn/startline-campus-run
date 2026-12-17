package com.startline.api.dao.impl;

import com.startline.api.dao.UserDao;
import com.startline.api.entity.User;
import com.startline.api.util.DBUtil;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

/**
 * 用户 DAO 实现，统一使用 PreparedStatement 防止 SQL 注入。
 */
public class UserDaoImpl implements UserDao {

    private static final String SQL_FIND_BY_USERNAME =
            "SELECT id, username, real_name, student_no, role, status FROM t_user WHERE username = ? LIMIT 1";

    @Override
    public User findByUsername(String username) {
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(SQL_FIND_BY_USERNAME)) {
            ps.setString(1, username);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    User user = new User();
                    user.setId(rs.getLong("id"));
                    user.setUsername(rs.getString("username"));
                    user.setRealName(rs.getString("real_name"));
                    user.setStudentNo(rs.getString("student_no"));
                    user.setRole(rs.getInt("role"));
                    user.setStatus(rs.getInt("status"));
                    return user;
                }
            }
            return null;
        } catch (SQLException e) {
            throw new RuntimeException("按用户名查询用户失败", e);
        }
    }
}
