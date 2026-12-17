package com.startline.api.filter;

import jakarta.servlet.Filter;
import jakarta.servlet.FilterChain;
import jakarta.servlet.FilterConfig;
import jakarta.servlet.ServletException;
import jakarta.servlet.ServletRequest;
import jakarta.servlet.ServletResponse;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpServletRequest;

import java.io.IOException;

/**
 * 统一编码过滤器：请求统一使用 UTF-8；动态接口响应统一使用 UTF-8。
 * 静态资源（html/css/js/图片）不设置响应字符集，避免 Tomcat DefaultServlet 二次编码导致中文乱码。
 */
@WebFilter("/*")
public class EncodingFilter implements Filter {

    private String encoding = "UTF-8";

    @Override
    public void init(FilterConfig filterConfig) {
        String configured = filterConfig.getInitParameter("encoding");
        if (configured != null && !configured.isBlank()) {
            encoding = configured.trim();
        }
    }

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        request.setCharacterEncoding(encoding);
        if (request instanceof HttpServletRequest httpRequest) {
            String uri = httpRequest.getRequestURI();
            String lower = uri == null ? "" : uri.toLowerCase();
            boolean isStatic = lower.endsWith("/") || lower.endsWith(".html") || lower.endsWith(".css") || lower.endsWith(".js")
                    || lower.endsWith(".png") || lower.endsWith(".jpg") || lower.endsWith(".jpeg")
                    || lower.endsWith(".gif") || lower.endsWith(".ico") || lower.endsWith(".svg")
                    || lower.endsWith(".woff") || lower.endsWith(".woff2");
            if (!isStatic) {
                response.setCharacterEncoding(encoding);
            }
        } else {
            response.setCharacterEncoding(encoding);
        }
        chain.doFilter(request, response);
    }
}
