package com.foodiehub.filter;

import com.foodiehub.util.AppConstants;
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
 * Makes sure each user can only open pages allowed for their role.
 */
@WebFilter(urlPatterns = {
    "/customer/*",
    "/restaurant/*",
    "/admin",
    "/admin/*",
    "/cart",
    "/cart/*",
    "/checkout",
    "/checkout/*"
})
public class RoleFilter implements Filter {

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {

        HttpServletRequest req = (HttpServletRequest) request;
        HttpServletResponse resp = (HttpServletResponse) response;

        if (!SessionUtil.isLoggedIn(req)) {
            resp.sendRedirect(req.getContextPath() + "/login?auth=required");
            return;
        }

        String role = SessionUtil.getUserRole(req);
        String path = req.getServletPath();

        if ((path.equals("/admin") || path.startsWith("/admin/")) && !AppConstants.ROLE_SYSTEM_ADMIN.equals(role)) {
            resp.sendRedirect(req.getContextPath() + "/login?error=unauthorized");
            return;
        }

        if (path.startsWith("/restaurant/") && !AppConstants.ROLE_RESTAURANT_ADMIN.equals(role)) {
            resp.sendRedirect(req.getContextPath() + "/login?error=unauthorized");
            return;
        }

        boolean customerOnly = path.startsWith("/customer/")
            || path.equals("/cart") || path.startsWith("/cart/")
            || path.equals("/checkout") || path.startsWith("/checkout/");

        if (customerOnly && !AppConstants.ROLE_CUSTOMER.equals(role)) {
            resp.sendRedirect(req.getContextPath() + "/login?error=unauthorized");
            return;
        }

        chain.doFilter(request, response);
    }
}
