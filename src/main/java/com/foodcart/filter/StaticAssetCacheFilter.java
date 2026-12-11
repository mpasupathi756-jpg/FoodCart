package com.foodcart.filter;

import jakarta.servlet.Filter;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.ServletRequest;
import jakarta.servlet.ServletResponse;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;

/** Adds safe long-lived caching for versioned/static assets without caching JSP or API responses. */
@WebFilter("/*")
public class StaticAssetCacheFilter implements Filter {
    private static final long ONE_DAY = 86_400L;

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        if (request instanceof HttpServletRequest httpRequest && response instanceof HttpServletResponse httpResponse) {
            httpResponse.setHeader("X-Content-Type-Options", "nosniff");
            httpResponse.setHeader("X-Frame-Options", "SAMEORIGIN");
            httpResponse.setHeader("Referrer-Policy", "strict-origin-when-cross-origin");
            httpResponse.setHeader("Permissions-Policy", "camera=(), microphone=(), geolocation=()");
            String path = httpRequest.getRequestURI().substring(httpRequest.getContextPath().length());
            if (path.startsWith("/css/") || path.startsWith("/js/") || path.startsWith("/images/")
                    || path.equals("/manifest.json") || path.equals("/favicon.ico")) {
                httpResponse.setHeader("Cache-Control", "public, max-age=" + ONE_DAY + ", stale-while-revalidate=3600");
            }
        }
        chain.doFilter(request, response);
    }
}
