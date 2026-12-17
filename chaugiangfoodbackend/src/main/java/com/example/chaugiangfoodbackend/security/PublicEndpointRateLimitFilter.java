package com.example.chaugiangfoodbackend.security;

import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.core.Ordered;
import org.springframework.core.annotation.Order;
import org.springframework.http.HttpHeaders;
import org.springframework.stereotype.Component;
import org.springframework.util.AntPathMatcher;
import org.springframework.web.filter.OncePerRequestFilter;

import java.io.IOException;
import java.util.List;

/**
 * Giới hạn số request theo IP cho các endpoint công khai dễ bị lạm dụng:
 * đăng nhập (chống dò mật khẩu), gửi liên hệ và gửi hồ sơ ứng tuyển (chống spam).
 */
@Component
@Order(Ordered.HIGHEST_PRECEDENCE + 10)
public class PublicEndpointRateLimitFilter extends OncePerRequestFilter {
    private static final AntPathMatcher PATH_MATCHER = new AntPathMatcher();

    private final FixedWindowRateLimiter limiter = new FixedWindowRateLimiter(20_000);
    private final List<Rule> rules;

    public PublicEndpointRateLimitFilter(
            @Value("${app.rate-limit.login.max-requests:10}") int loginMax,
            @Value("${app.rate-limit.login.window-seconds:900}") long loginWindow,
            @Value("${app.rate-limit.contact.max-requests:5}") int contactMax,
            @Value("${app.rate-limit.contact.window-seconds:600}") long contactWindow,
            @Value("${app.rate-limit.application.max-requests:5}") int applicationMax,
            @Value("${app.rate-limit.application.window-seconds:600}") long applicationWindow) {
        this.rules = List.of(
                new Rule("login", "/api/auth/login", loginMax, loginWindow * 1000),
                new Rule("contact", "/api/contacts", contactMax, contactWindow * 1000),
                new Rule("application", "/api/recruitments/*/applications", applicationMax, applicationWindow * 1000));
    }

    @Override
    protected boolean shouldNotFilter(HttpServletRequest request) {
        return !"POST".equalsIgnoreCase(request.getMethod());
    }

    @Override
    protected void doFilterInternal(HttpServletRequest request, HttpServletResponse response, FilterChain chain)
            throws ServletException, IOException {
        String path = request.getRequestURI().substring(request.getContextPath().length());
        for (Rule rule : rules) {
            if (PATH_MATCHER.match(rule.pattern(), path)) {
                String client = request.getRemoteAddr() == null ? "unknown" : request.getRemoteAddr();
                long retryAfter = limiter.tryAcquire(rule.name() + ":" + client,
                        rule.maxRequests(), rule.windowMillis(), System.currentTimeMillis());
                if (retryAfter > 0) {
                    response.setStatus(429);
                    response.setHeader(HttpHeaders.RETRY_AFTER, String.valueOf(retryAfter));
                    response.setContentType("application/json");
                    response.setCharacterEncoding("UTF-8");
                    response.getWriter().write("{\"status\":429,\"error\":\"Too many requests, please try again later\"}");
                    return;
                }
                break;
            }
        }
        chain.doFilter(request, response);
    }

    private record Rule(String name, String pattern, int maxRequests, long windowMillis) {
    }
}
