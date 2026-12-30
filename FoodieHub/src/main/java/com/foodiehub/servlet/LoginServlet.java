package com.foodiehub.servlet;

import com.foodiehub.dao.CartDAO;
import com.foodiehub.dao.RestaurantDAO;
import com.foodiehub.dao.UserDAO;
import com.foodiehub.model.Restaurant;
import com.foodiehub.model.User;
import com.foodiehub.util.AppConstants;
import com.foodiehub.util.PasswordUtil;
import com.foodiehub.util.SessionUtil;
import com.foodiehub.util.ValidationUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.sql.SQLException;

/**
 * Handles login for Customer, Restaurant Admin, and System Admin.
 */
@WebServlet("/login")
public class LoginServlet extends HttpServlet {

    private final UserDAO userDAO = new UserDAO();
    private final RestaurantDAO restaurantDAO = new RestaurantDAO();
    private final CartDAO cartDAO = new CartDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        User currentUser = SessionUtil.getLoggedInUser(req);
        if (currentUser != null) {
            resp.sendRedirect(req.getContextPath() + SessionUtil.getDashboardPath(currentUser.getRole()));
            return;
        }
        req.getRequestDispatcher("/login.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");

        String email = ValidationUtil.trimToEmpty(req.getParameter("email")).toLowerCase();
        String password = req.getParameter("password");
        req.setAttribute("email", email);

        if (!ValidationUtil.isValidEmail(email) || ValidationUtil.isBlank(password)) {
            req.setAttribute("errorMessage", "Please enter a valid email and password.");
            req.getRequestDispatcher("/login.jsp").forward(req, resp);
            return;
        }

        try {
            User user = userDAO.findByEmail(email);

            if (user == null || !PasswordUtil.verifyPassword(password, user.getPasswordHash())) {
                req.setAttribute("errorMessage", "Invalid email or password.");
                req.getRequestDispatcher("/login.jsp").forward(req, resp);
                return;
            }

            if (!user.isActive()) {
                req.setAttribute("errorMessage", "Your account has been deactivated. Please contact the admin.");
                req.getRequestDispatcher("/login.jsp").forward(req, resp);
                return;
            }

            startFreshSession(req, user);
            resp.sendRedirect(req.getContextPath() + SessionUtil.getDashboardPath(user.getRole()));
        } catch (SQLException e) {
            getServletContext().log("LoginServlet error", e);
            req.setAttribute("errorMessage", "Database error during login. Please try again.");
            req.getRequestDispatcher("/login.jsp").forward(req, resp);
        }
    }

    private void startFreshSession(HttpServletRequest req, User user) throws SQLException {
        // Recreate session to prevent session fixation attacks
        HttpSession oldSession = req.getSession(false);
        if (oldSession != null) {
            oldSession.invalidate();
        }

        user.setPasswordHash(null); // Never keep password hash in session

        HttpSession session = req.getSession(true);
        session.setMaxInactiveInterval(AppConstants.SESSION_TIMEOUT_SECONDS);
        session.setAttribute(AppConstants.SESSION_USER, user);
        session.setAttribute(AppConstants.SESSION_USER_ID, user.getUserId());
        session.setAttribute(AppConstants.SESSION_USER_ROLE, user.getRole());

        if (AppConstants.ROLE_RESTAURANT_ADMIN.equals(user.getRole())) {
            Restaurant restaurant = restaurantDAO.findByOwnerId(user.getUserId());
            if (restaurant != null) {
                SessionUtil.setRestaurantInfo(req, restaurant.getRestaurantId(), restaurant.getName());
            }
        } else if (AppConstants.ROLE_CUSTOMER.equals(user.getRole())) {
            SessionUtil.setCartCount(req, cartDAO.getCartItemCount(user.getUserId()));
        }
    }
}
