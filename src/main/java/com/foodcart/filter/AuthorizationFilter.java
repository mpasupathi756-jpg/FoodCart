package com.foodcart.filter;

import jakarta.servlet.Filter;
import jakarta.servlet.FilterChain;
import jakarta.servlet.FilterConfig;
import jakarta.servlet.ServletException;
import jakarta.servlet.ServletRequest;
import jakarta.servlet.ServletResponse;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;

@WebFilter(urlPatterns = {"/customer/*", "/restaurant/*", "/admin/*"})
public class AuthorizationFilter implements Filter {

    @Override
    public void init(FilterConfig filterConfig) throws ServletException {}

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        
        HttpServletRequest req = (HttpServletRequest) request;
        HttpServletResponse res = (HttpServletResponse) response;
        HttpSession session = req.getSession(false);
        
        // This filter assumes AuthenticationFilter already guaranteed a session & role
        if (session != null && session.getAttribute("role") != null) {
            String role = (String) session.getAttribute("role");
            String path = req.getRequestURI().substring(req.getContextPath().length());
            
            if (path.startsWith("/customer") && !"CUSTOMER".equals(role)) {
                res.sendRedirect(req.getContextPath() + "/error/403.jsp");
                return;
            } else if (path.startsWith("/restaurant") && !"RESTAURANT".equals(role)) {
                res.sendRedirect(req.getContextPath() + "/error/403.jsp");
                return;
            } else if (path.startsWith("/admin") && !"ADMIN".equals(role)) {
                res.sendRedirect(req.getContextPath() + "/error/403.jsp");
                return;
            }
            
            chain.doFilter(request, response);
        } else {
            // Should not happen if AuthenticationFilter runs first, but just in case
            res.sendRedirect(req.getContextPath() + "/login.jsp?error=Please log in to access this page.");
        }
    }

    @Override
    public void destroy() {}
}
