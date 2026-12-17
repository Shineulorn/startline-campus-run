package com.startline.api.util;

import com.zaxxer.hikari.HikariConfig;
import com.zaxxer.hikari.HikariDataSource;

import java.io.InputStream;
import java.sql.Connection;
import java.sql.SQLException;
import java.util.Properties;
import java.util.logging.Level;
import java.util.logging.Logger;

/**
 * HikariCP 数据库连接池工具类。
 * 配置文件为 classpath 下的 db.properties（不提交到 Git）。
 */
public final class DBUtil {

    private static final Logger LOG = Logger.getLogger(DBUtil.class.getName());
    private static volatile HikariDataSource dataSource;
    private static volatile String initError = "未初始化";

    private DBUtil() {
    }

    public static synchronized void init() {
        if (dataSource != null) {
            return;
        }
        try (InputStream in = DBUtil.class.getClassLoader().getResourceAsStream("db.properties")) {
            if (in == null) {
                initError = "classpath 下未找到 db.properties，请先复制 db.properties.example 并填写账号密码";
                LOG.warning(initError);
                return;
            }
            Properties props = new Properties();
            props.load(in);

            HikariConfig config = new HikariConfig();
            config.setJdbcUrl(required(props, "jdbc.url"));
            config.setUsername(required(props, "jdbc.username"));
            config.setPassword(required(props, "jdbc.password"));
            String driver = props.getProperty("jdbc.driver");
            if (driver != null && !driver.isBlank()) {
                config.setDriverClassName(driver.trim());
            }
            config.setPoolName("StartLineHikariPool");
            config.setMaximumPoolSize(10);
            config.setMinimumIdle(2);
            config.setConnectionTimeout(10_000);
            config.setIdleTimeout(600_000);
            config.setMaxLifetime(1_800_000);
            config.setConnectionTestQuery("SELECT 1");

            dataSource = new HikariDataSource(config);
            initError = "";
            LOG.info("HikariCP 连接池初始化完成：" + config.getJdbcUrl());
        } catch (Exception e) {
            initError = e.getMessage() == null ? e.getClass().getSimpleName() : e.getMessage();
            LOG.log(Level.SEVERE, "HikariCP 初始化失败：" + initError, e);
        }
    }

    private static String required(Properties props, String key) {
        String value = props.getProperty(key);
        if (value == null || value.isBlank()) {
            throw new IllegalStateException("db.properties 缺少配置项：" + key);
        }
        return value.trim();
    }

    public static Connection getConnection() throws SQLException {
        HikariDataSource ds = dataSource;
        if (ds == null) {
            throw new SQLException("数据库连接池未初始化：" + initError);
        }
        return ds.getConnection();
    }

    public static boolean isHealthy() {
        HikariDataSource ds = dataSource;
        if (ds == null) {
            return false;
        }
        try (Connection conn = ds.getConnection()) {
            return conn.isValid(2);
        } catch (SQLException e) {
            return false;
        }
    }

    public static String getInitError() {
        return initError;
    }

    public static synchronized void close() {
        if (dataSource != null) {
            dataSource.close();
            dataSource = null;
            LOG.info("HikariCP 连接池已关闭");
        }
    }
}
