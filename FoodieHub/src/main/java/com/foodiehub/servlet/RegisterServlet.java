package com.foodiehub.servlet;

import com.foodiehub.dao.UserDAO;
import com.foodiehub.model.User;
import com.foodiehub.util.AppConstants;
import com.foodiehub.util.PasswordUtil;
import com.foodiehub.util.ValidationUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.sql.SQLException;

/**
 * Handles customer account registration.
 * Always saves passwords as BCrypt hashes and sets role to CUSTOMER on the server.
 */
@WebServlet("/register")
public class RegisterServlet extends HttpServlet {

    private final UserDAO userDAO = new UserDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.getRequestDispatcher("/register.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");

        String fullName = ValidationUtil.trimToEmpty(req.getParameter("fullName"));
        String email = ValidationUtil.trimToEmpty(req.getParameter("email")).toLowerCase();
        String phone = ValidationUtil.trimToEmpty(req.getParameter("phone"));
        String address = ValidationUtil.trimToEmpty(req.getParameter("address"));
        String password = req.getParameter("password");
        String confirmPassword = req.getParameter("confirmPassword");

        // Keep form values so user does not need to retype on validation error
        req.setAttribute("fullName", fullName);
        req.setAttribute("email", email);
        req.setAttribute("phone", phone);
        req.setAttribute("address", address);

        String error = validateForm(fullName, email, phone, password, confirmPassword);
        if (error != null) {
            req.setAttribute("errorMessage", error);
            req.getRequestDispatcher("/register.jsp").forward(req, resp);
            return;
        }

        try {
            if (userDAO.emailExists(email)) {
                req.setAttribute("errorMessage", "An account with this email already exists. Please log in.");
                req.getRequestDispatcher("/register.jsp").forward(req, resp);
                return;
            }

            User user = new User();
            user.setFullName(fullName);
            user.setEmail(email);
            user.setPasswordHash(PasswordUtil.hashPassword(password));
            user.setPhone(phone.isEmpty() ? null : phone);
            user.setAddress(address.isEmpty() ? null : address);
            user.setRole(AppConstants.ROLE_CUSTOMER);
            user.setActive(true);

            int userId = userDAO.registerUser(user);
            if (userId > 0) {
                resp.sendRedirect(req.getContextPath() + "/login?registered=true");
            } else {
                req.setAttribute("errorMessage", "Could not create your account right now. Please try again.");
                req.getRequestDispatcher("/register.jsp").forward(req, resp);
            }
        } catch (SQLException e) {
            getServletContext().log("RegisterServlet error", e);
            req.setAttribute("errorMessage", "Database error during registration. Please try again.");
            req.getRequestDispatcher("/register.jsp").forward(req, resp);
        }
    }

    private String validateForm(String fullName, String email, String phone, String password, String confirmPassword) {
        if (ValidationUtil.isBlank(fullName) || fullName.length() < 2) {
            return "Please enter your full name (at least 2 characters).";
        }
        if (!ValidationUtil.isValidEmail(email)) {
            return "Please enter a valid email address.";
        }
        if (!ValidationUtil.isValidPhone(phone)) {
            return "Please enter a valid phone number.";
        }
        if (!ValidationUtil.isValidPassword(password)) {
            return "Password must be at least 6 characters long.";
        }
        if (!password.equals(confirmPassword)) {
            return "Password and Confirm Password do not match.";
        }
        return null;
    }
}
