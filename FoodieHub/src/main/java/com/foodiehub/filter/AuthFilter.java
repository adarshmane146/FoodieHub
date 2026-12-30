package com.foodiehub.filter;

import com.foodiehub.util.SessionUtil;
import jakarta.servlet.Filter;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.ServletRequest;
import jakarta.servlet.ServletResponse;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;

/**
 * Checks if the user is logged in before allowing access to protected URLs.
 * Also disables browser caching so pressing Back after Logout cannot show private pages.
 */
@WebFilter(urlPatterns = {
    "/customer/*",
    "/restaurant/*",
    "/admin",
    "/admin/*",
    "/cart",
    "/cart/*",
    "/checkout",
    "/checkout/*",
    "/orders",
    "/orders/*"
})
public class AuthFilter implements Filter {

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {

        HttpServletRequest req = (HttpServletRequest) request;
        HttpServletResponse resp = (HttpServletResponse) response;

        resp.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
        resp.setHeader("Pragma", "no-cache");
        resp.setDateHeader("Expires", 0);

        if (!SessionUtil.isLoggedIn(req)) {
            resp.sendRedirect(req.getContextPath() + "/login?auth=required");
            return;
        }

        chain.doFilter(request, response);
    }
}
