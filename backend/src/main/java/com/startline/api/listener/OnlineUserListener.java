package com.startline.api.listener;

import jakarta.servlet.annotation.WebListener;
import jakarta.servlet.http.HttpSessionEvent;
import jakarta.servlet.http.HttpSessionListener;

import java.util.concurrent.atomic.AtomicInteger;

/**
 * 在线人数监听器：统计当前 Session 数量，写入 ServletContext。
 */
@WebListener
public class OnlineUserListener implements HttpSessionListener {

    private static final AtomicInteger ONLINE = new AtomicInteger(0);

    @Override
    public void sessionCreated(HttpSessionEvent se) {
        int count = ONLINE.incrementAndGet();
        se.getSession().getServletContext().setAttribute("onlineUsers", count);
    }

    @Override
    public void sessionDestroyed(HttpSessionEvent se) {
        int count = Math.max(0, ONLINE.decrementAndGet());
        se.getSession().getServletContext().setAttribute("onlineUsers", count);
    }
}
