package com.foodiehub.servlet;

import com.foodiehub.dao.CartDAO;
import com.foodiehub.dao.CategoryDAO;
import com.foodiehub.dao.FoodItemDAO;
import com.foodiehub.dao.OrderDAO;
import com.foodiehub.dao.RestaurantDAO;
import com.foodiehub.model.Order;
import com.foodiehub.model.Restaurant;
import com.foodiehub.util.AppConstants;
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
 * Loads restaurant listings, Customer dashboard, and Restaurant Admin dashboard.
 */
@WebServlet("/restaurants")
public class RestaurantServlet extends HttpServlet {

    private final RestaurantDAO restaurantDAO = new RestaurantDAO();
    private final CategoryDAO categoryDAO = new CategoryDAO();
    private final FoodItemDAO foodItemDAO = new FoodItemDAO();
    private final OrderDAO orderDAO = new OrderDAO();
    private final CartDAO cartDAO = new CartDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String view = ValidationUtil.trimToEmpty(req.getParameter("view"));
        int restaurantId = ValidationUtil.parseIntOrDefault(req.getParameter("id"), -1);

        try {
            if ("dashboard".equals(view)) {
                showCustomerDashboard(req, resp);
                return;
            }
            if ("owner-dashboard".equals(view)) {
                showRestaurantDashboard(req, resp);
                return;
            }
            if (restaurantId > 0) {
                resp.sendRedirect(req.getContextPath() + "/foods?restaurantId=" + restaurantId);
                return;
            }

            String query = ValidationUtil.trimToEmpty(req.getParameter("q"));
            List<Restaurant> restaurants = query.isEmpty()
                ? restaurantDAO.findActiveRestaurants()
                : restaurantDAO.searchActiveRestaurants(query);

            req.setAttribute("restaurants", restaurants);
            req.setAttribute("searchQuery", query);
            req.setAttribute("categories", categoryDAO.findAllCategories());
            req.getRequestDispatcher("/customer/restaurants.jsp").forward(req, resp);
        } catch (SQLException e) {
            getServletContext().log("RestaurantServlet error", e);
            req.setAttribute("errorMessage", "Could not load restaurants right now.");
            req.getRequestDispatcher("/customer/restaurants.jsp").forward(req, resp);
        }
    }

    private void showCustomerDashboard(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException, SQLException {

        if (!SessionUtil.hasRole(req, AppConstants.ROLE_CUSTOMER)) {
            resp.sendRedirect(req.getContextPath() + "/login?error=unauthorized");
            return;
        }

        int userId = SessionUtil.getUserId(req);
        int cartCount = cartDAO.getCartItemCount(userId);
        SessionUtil.setCartCount(req, cartCount);

        List<Order> allOrders = orderDAO.findOrdersByUser(userId);
        List<Order> recentOrders = allOrders.size() > 5 ? allOrders.subList(0, 5) : allOrders;

        req.setAttribute("dashboardLoaded", Boolean.TRUE);
        req.setAttribute("restaurants", restaurantDAO.findActiveRestaurants());
        req.setAttribute("categories", categoryDAO.findAllCategories());
        req.setAttribute("recentOrders", recentOrders);
        req.setAttribute("cartCount", cartCount);
        req.setAttribute("totalOrders", allOrders.size());
        req.getRequestDispatcher("/customer/dashboard.jsp").forward(req, resp);
    }

    private void showRestaurantDashboard(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException, SQLException {

        if (!SessionUtil.hasRole(req, AppConstants.ROLE_RESTAURANT_ADMIN)) {
            resp.sendRedirect(req.getContextPath() + "/login?error=unauthorized");
            return;
        }

        int ownerId = SessionUtil.getUserId(req);
        Restaurant restaurant = restaurantDAO.findByOwnerId(ownerId);

        req.setAttribute("dashboardLoaded", Boolean.TRUE);
        req.setAttribute("restaurant", restaurant);

        if (restaurant != null) {
            int restaurantId = restaurant.getRestaurantId();
            SessionUtil.setRestaurantInfo(req, restaurantId, restaurant.getName());

            List<Order> allOrders = orderDAO.findOrdersByRestaurant(restaurantId);
            List<Order> recentOrders = allOrders.size() > 6 ? allOrders.subList(0, 6) : allOrders;

            req.setAttribute("menuCount", foodItemDAO.countByRestaurant(restaurantId));
            req.setAttribute("totalOrders", allOrders.size());
            req.setAttribute("activeOrders", orderDAO.countPendingOrdersByRestaurant(restaurantId));
            req.setAttribute("revenue", orderDAO.calculateRestaurantRevenue(restaurantId));
            req.setAttribute("recentOrders", recentOrders);
        } else {
            req.setAttribute("menuCount", 0);
            req.setAttribute("totalOrders", 0);
            req.setAttribute("activeOrders", 0);
            req.setAttribute("revenue", BigDecimal.ZERO);
        }

        req.getRequestDispatcher("/restaurant/dashboard.jsp").forward(req, resp);
    }
}
