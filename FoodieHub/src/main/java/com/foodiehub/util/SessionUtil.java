package com.foodiehub.util;

import com.foodiehub.model.User;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpSession;

/**
 * Simple helper methods for reading the logged-in user details from HttpSession.
 * Keeps Servlets clean and easy to read for beginners.
 */
public final class SessionUtil {

    private SessionUtil() {
    }

    public static User getLoggedInUser(HttpServletRequest req) {
        HttpSession session = req.getSession(false);
        if (session == null) {
            return null;
        }
        Object obj = session.getAttribute(AppConstants.SESSION_USER);
        return (obj instanceof User) ? (User) obj : null;
    }

    public static Integer getUserId(HttpServletRequest req) {
        HttpSession session = req.getSession(false);
        if (session == null) {
            return null;
        }
        Object obj = session.getAttribute(AppConstants.SESSION_USER_ID);
        return (obj instanceof Integer) ? (Integer) obj : null;
    }

    public static String getUserRole(HttpServletRequest req) {
        HttpSession session = req.getSession(false);
        if (session == null) {
            return null;
        }
        Object obj = session.getAttribute(AppConstants.SESSION_USER_ROLE);
        return obj == null ? null : obj.toString();
    }

    public static boolean isLoggedIn(HttpServletRequest req) {
        return getLoggedInUser(req) != null;
    }

    public static boolean hasRole(HttpServletRequest req, String role) {
        return role != null && role.equals(getUserRole(req));
    }

    public static void setCartCount(HttpServletRequest req, int count) {
        HttpSession session = req.getSession(false);
        if (session != null) {
            session.setAttribute(AppConstants.SESSION_CART_COUNT, count);
        }
    }

    public static void setRestaurantInfo(HttpServletRequest req, int restaurantId, String restaurantName) {
        HttpSession session = req.getSession(false);
        if (session != null) {
            session.setAttribute(AppConstants.SESSION_RESTAURANT_ID, restaurantId);
            session.setAttribute(AppConstants.SESSION_RESTAURANT_NAME, restaurantName);
        }
    }

    public static String getDashboardPath(String role) {
        if (AppConstants.ROLE_SYSTEM_ADMIN.equals(role)) {
            return "/admin?section=dashboard";
        }
        if (AppConstants.ROLE_RESTAURANT_ADMIN.equals(role)) {
            return "/restaurants?view=owner-dashboard";
        }
        return "/restaurants?view=dashboard";
    }
}
