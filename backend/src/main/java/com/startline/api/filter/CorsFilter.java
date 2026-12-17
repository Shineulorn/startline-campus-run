package com.startline.api.filter;

import jakarta.servlet.Filter;
import jakarta.servlet.FilterChain;
import jakarta.servlet.FilterConfig;
import jakarta.servlet.ServletException;
import jakarta.servlet.ServletRequest;
import jakarta.servlet.ServletResponse;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;

/**
 * 跨域过滤器：仅允许配置的前端来源（默认 Vite 开发地址），不使用通配符 + 凭证。
 */
@WebFilter("/*")
public class CorsFilter implements Filter {

    private static final String DEFAULT_ORIGIN = "http://localhost:5173";
    private String allowedOrigin = DEFAULT_ORIGIN;

    @Override
    public void init(FilterConfig filterConfig) {
        String configured = filterConfig.getInitParameter("allowOrigin");
        if (configured == null || configured.isBlank()) {
            configured = filterConfig.getServletContext().getInitParameter("cors.allowOrigin");
        }
        if (configured != null && !configured.isBlank()) {
            allowedOrigin = configured.trim();
        }
    }

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        HttpServletRequest req = (HttpServletRequest) request;
        HttpServletResponse resp = (HttpServletResponse) response;

        String origin = req.getHeader("Origin");
        boolean originAllowed = allowedOrigin.equals(origin);
        if (originAllowed) {
            resp.setHeader("Access-Control-Allow-Origin", origin);
            resp.setHeader("Access-Control-Allow-Credentials", "true");
            resp.setHeader("Access-Control-Allow-Methods", "GET,POST,PUT,DELETE,OPTIONS");
            resp.setHeader("Access-Control-Allow-Headers", "Content-Type,Authorization");
            resp.setHeader("Access-Control-Max-Age", "3600");
        }

        if ("OPTIONS".equalsIgnoreCase(req.getMethod())) {
            resp.setStatus(originAllowed ? HttpServletResponse.SC_NO_CONTENT : HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        chain.doFilter(request, response);
    }
}
