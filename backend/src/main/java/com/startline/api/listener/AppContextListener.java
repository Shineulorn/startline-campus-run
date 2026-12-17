package com.startline.api.listener;

import com.startline.api.util.DBUtil;
import jakarta.servlet.ServletContextEvent;
import jakarta.servlet.ServletContextListener;
import jakarta.servlet.annotation.WebListener;

import java.time.LocalDateTime;
import java.util.logging.Logger;

/**
 * 应用生命周期监听器：启动时初始化 HikariCP，关闭时释放连接池。
 */
@WebListener
public class AppContextListener implements ServletContextListener {

    private static final Logger LOG = Logger.getLogger(AppContextListener.class.getName());

    @Override
    public void contextInitialized(ServletContextEvent sce) {
        DBUtil.init();
        sce.getServletContext().setAttribute("appStartTime", LocalDateTime.now().toString());
        LOG.info("StartLine 后端应用启动，contextPath=" + sce.getServletContext().getContextPath());
    }

    @Override
    public void contextDestroyed(ServletContextEvent sce) {
        DBUtil.close();
        LOG.info("StartLine 后端应用已停止");
    }
}
