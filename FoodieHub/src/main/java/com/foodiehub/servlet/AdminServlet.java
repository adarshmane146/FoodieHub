package com.foodiehub.servlet;

import com.foodiehub.dao.OrderDAO;
import com.foodiehub.dao.RestaurantDAO;
import com.foodiehub.dao.UserDAO;
import com.foodiehub.model.Order;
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

import java.io.IOException;
import java.math.BigDecimal;
import java.sql.SQLException;
import java.util.List;

/**
 * Controller for the System Admin panel.
 * Protected by AuthFilter and RoleFilter (SYSTEM_ADMIN only).
 */
@WebServlet("/admin")
public class AdminServlet extends HttpServlet {

    private final UserDAO userDAO = new UserDAO();
    private final RestaurantDAO restaurantDAO = new RestaurantDAO();
    private final OrderDAO orderDAO = new OrderDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String section = ValidationUtil.trimToEmpty(req.getParameter("section"));
        if (section.isEmpty()) {
            section = "dashboard";
        }

        try {
            req.setAttribute("adminLoaded", Boolean.TRUE);

            switch (section) {
                case "users":
                    req.setAttribute("users", userDAO.findAllUsers());
                    req.getRequestDispatcher("/admin/manage-users.jsp").forward(req, resp);
                    break;
                case "restaurants":
                    showRestaurantsPage(req, resp);
                    break;
                case "orders":
                    req.setAttribute("orders", orderDAO.findAllOrders());
                    req.getRequestDispatcher("/admin/manage-orders.jsp").forward(req, resp);
                    break;
                default:
                    showDashboard(req, resp);
            }
        } catch (SQLException e) {
            getServletContext().log("AdminServlet GET error", e);
            req.setAttribute("errorMessage", "Database error loading admin panel.");
            req.getRequestDispatcher("/admin/dashboard.jsp").forward(req, resp);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        String action = ValidationUtil.trimToEmpty(req.getParameter("action"));

        try {
            switch (action) {
                case "toggleUser":
                    toggleUser(req, resp);
                    break;
                case "createRestaurantAdmin":
                    createRestaurantAdmin(req, resp);
                    break;
                case "addRestaurant":
                    saveRestaurant(req, resp, false);
                    break;
                case "updateRestaurant":
                    saveRestaurant(req, resp, true);
                    break;
                case "toggleRestaurant":
                    toggleRestaurant(req, resp);
                    break;
                default:
                    resp.sendRedirect(req.getContextPath() + "/admin?section=dashboard");
            }
        } catch (SQLException e) {
            getServletContext().log("AdminServlet POST error", e);
            resp.sendRedirect(req.getContextPath() + "/admin?section=dashboard&error=db");
        }
    }

    private void showDashboard(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException, SQLException {

        List<Order> allOrders = orderDAO.findAllOrders();
        List<Order> recentOrders = allOrders.size() > 8 ? allOrders.subList(0, 8) : allOrders;

        req.setAttribute("totalCustomers", userDAO.countByRole(AppConstants.ROLE_CUSTOMER));
        req.setAttribute("totalRestaurants", restaurantDAO.countAllRestaurants());
        req.setAttribute("activeRestaurants", restaurantDAO.countActiveRestaurants());
        req.setAttribute("totalOrders", orderDAO.countAllOrders());
        req.setAttribute("totalRevenue", orderDAO.calculateTotalRevenue());
        req.setAttribute("recentOrders", recentOrders);
        req.getRequestDispatcher("/admin/dashboard.jsp").forward(req, resp);
    }

    private void showRestaurantsPage(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException, SQLException {

        req.setAttribute("restaurants", restaurantDAO.findAllRestaurants());
        req.setAttribute("restaurantAdmins", userDAO.findAllByRole(AppConstants.ROLE_RESTAURANT_ADMIN));
        req.setAttribute("defaultHours", AppConstants.DEFAULT_OPENING_HOURS);
        req.setAttribute("defaultRating", AppConstants.DEFAULT_RATING);

        int editId = ValidationUtil.parseIntOrDefault(req.getParameter("editId"), -1);
        if (editId > 0) {
            req.setAttribute("editRestaurant", restaurantDAO.findById(editId));
        }
        req.getRequestDispatcher("/admin/manage-restaurants.jsp").forward(req, resp);
    }

    private void toggleUser(HttpServletRequest req, HttpServletResponse resp) throws IOException, SQLException {
        int currentAdminId = SessionUtil.getUserId(req);
        int targetUserId = ValidationUtil.parseIntOrDefault(req.getParameter("userId"), -1);
        boolean active = "true".equals(req.getParameter("active"));

        if (targetUserId == currentAdminId) {
            resp.sendRedirect(req.getContextPath() + "/admin?section=users&error=self");
            return;
        }
        userDAO.updateActiveStatus(targetUserId, active);
        resp.sendRedirect(req.getContextPath() + "/admin?section=users&msg=updated");
    }

    private void createRestaurantAdmin(HttpServletRequest req, HttpServletResponse resp) throws IOException, SQLException {
        String fullName = ValidationUtil.trimToEmpty(req.getParameter("fullName"));
        String email = ValidationUtil.trimToEmpty(req.getParameter("email")).toLowerCase();
        String phone = ValidationUtil.trimToEmpty(req.getParameter("phone"));
        String password = req.getParameter("password");

        if (ValidationUtil.isBlank(fullName) || !ValidationUtil.isValidEmail(email) || !ValidationUtil.isValidPassword(password)) {
            resp.sendRedirect(req.getContextPath() + "/admin?section=users&error=validation");
            return;
        }
        if (userDAO.emailExists(email)) {
            resp.sendRedirect(req.getContextPath() + "/admin?section=users&error=exists");
            return;
        }

        User user = new User();
        user.setFullName(fullName);
        user.setEmail(email);
        user.setPhone(phone.isEmpty() ? null : phone);
        user.setPasswordHash(PasswordUtil.hashPassword(password));
        user.setRole(AppConstants.ROLE_RESTAURANT_ADMIN);
        user.setActive(true);
        userDAO.registerUser(user);

        resp.sendRedirect(req.getContextPath() + "/admin?section=users&msg=admin_created");
    }

    private void toggleRestaurant(HttpServletRequest req, HttpServletResponse resp) throws IOException, SQLException {
        int restaurantId = ValidationUtil.parseIntOrDefault(req.getParameter("restaurantId"), -1);
        boolean active = "true".equals(req.getParameter("active"));
        restaurantDAO.updateActiveStatus(restaurantId, active);
        resp.sendRedirect(req.getContextPath() + "/admin?section=restaurants&msg=toggled");
    }

    private void saveRestaurant(HttpServletRequest req, HttpServletResponse resp, boolean isUpdate)
            throws IOException, SQLException {

        int restaurantId = ValidationUtil.parseIntOrDefault(req.getParameter("restaurantId"), -1);
        int ownerId = ValidationUtil.parseIntOrDefault(req.getParameter("ownerId"), -1);
        String name = ValidationUtil.trimToEmpty(req.getParameter("name"));
        String address = ValidationUtil.trimToEmpty(req.getParameter("address"));

        if (ownerId <= 0 || ValidationUtil.isBlank(name) || ValidationUtil.isBlank(address)) {
            resp.sendRedirect(req.getContextPath() + "/admin?section=restaurants&error=validation");
            return;
        }

        BigDecimal rating = ValidationUtil.parseNonNegativeDecimal(req.getParameter("rating"));
        if (rating == null || rating.compareTo(AppConstants.MAX_RATING) > 0) {
            rating = AppConstants.DEFAULT_RATING;
        }

        String openingHours = ValidationUtil.trimToEmpty(req.getParameter("openingHours"));
        String imageUrl = ValidationUtil.trimToEmpty(req.getParameter("imageUrl"));

        Restaurant r = new Restaurant();
        r.setRestaurantId(restaurantId);
        r.setOwnerId(ownerId);
        r.setName(name);
        r.setCuisineType(ValidationUtil.trimToEmpty(req.getParameter("cuisineType")));
        r.setDescription(ValidationUtil.trimToEmpty(req.getParameter("description")));
        r.setAddress(address);
        r.setPhone(ValidationUtil.trimToEmpty(req.getParameter("phone")));
        r.setOpeningHours(openingHours.isEmpty() ? AppConstants.DEFAULT_OPENING_HOURS : openingHours);
        r.setImageUrl(imageUrl.isEmpty() ? AppConstants.getRestaurantPlaceholderImage(name) : imageUrl);
        r.setRating(rating);
        r.setActive(req.getParameter("isActive") != null);

        if (isUpdate && restaurantId > 0) {
            restaurantDAO.updateRestaurant(r);
            resp.sendRedirect(req.getContextPath() + "/admin?section=restaurants&msg=updated");
        } else {
            restaurantDAO.addRestaurant(r);
            resp.sendRedirect(req.getContextPath() + "/admin?section=restaurants&msg=added");
        }
    }
}
