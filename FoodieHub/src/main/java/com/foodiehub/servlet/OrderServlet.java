package com.foodiehub.servlet;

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
import java.sql.SQLException;

/**
 * Handles customer order tracking and restaurant admin order status updates.
 */
@WebServlet("/orders")
public class OrderServlet extends HttpServlet {

    private final OrderDAO orderDAO = new OrderDAO();
    private final RestaurantDAO restaurantDAO = new RestaurantDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        int userId = SessionUtil.getUserId(req);
        String role = SessionUtil.getUserRole(req);
        String view = ValidationUtil.trimToEmpty(req.getParameter("view"));
        int orderId = ValidationUtil.parseIntOrDefault(req.getParameter("id"), -1);

        try {
            if (orderId > 0) {
                showOrderDetails(req, resp, userId, role, orderId);
                return;
            }
            if ("restaurant".equals(view)) {
                showRestaurantOrders(req, resp, userId, role);
                return;
            }
            if (!AppConstants.ROLE_CUSTOMER.equals(role)) {
                String target = AppConstants.ROLE_SYSTEM_ADMIN.equals(role)
                    ? "/admin?section=orders"
                    : "/orders?view=restaurant";
                resp.sendRedirect(req.getContextPath() + target);
                return;
            }

            req.setAttribute("ordersLoaded", Boolean.TRUE);
            req.setAttribute("orders", orderDAO.findOrdersByUser(userId));
            req.getRequestDispatcher("/customer/orders.jsp").forward(req, resp);
        } catch (SQLException e) {
            getServletContext().log("OrderServlet GET error", e);
            req.setAttribute("errorMessage", "Could not load orders.");
            req.getRequestDispatcher("/customer/orders.jsp").forward(req, resp);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");

        if (!SessionUtil.hasRole(req, AppConstants.ROLE_RESTAURANT_ADMIN)) {
            resp.sendRedirect(req.getContextPath() + "/login?error=unauthorized");
            return;
        }

        int orderId = ValidationUtil.parseIntOrDefault(req.getParameter("orderId"), -1);
        String newStatus = ValidationUtil.trimToEmpty(req.getParameter("status")).toUpperCase();

        if (!AppConstants.isValidOrderStatus(newStatus)) {
            resp.sendRedirect(req.getContextPath() + "/orders?view=restaurant&error=status");
            return;
        }

        try {
            Restaurant restaurant = restaurantDAO.findByOwnerId(SessionUtil.getUserId(req));
            if (restaurant == null) {
                resp.sendRedirect(req.getContextPath() + "/restaurants?view=owner-dashboard");
                return;
            }

            boolean updated = orderDAO.updateOrderStatus(orderId, restaurant.getRestaurantId(), newStatus);
            resp.sendRedirect(req.getContextPath() + "/orders?view=restaurant&" + (updated ? "msg=updated" : "error=forbidden"));
        } catch (SQLException e) {
            getServletContext().log("OrderServlet POST error", e);
            resp.sendRedirect(req.getContextPath() + "/orders?view=restaurant&error=db");
        }
    }

    private void showRestaurantOrders(HttpServletRequest req, HttpServletResponse resp, int userId, String role)
            throws ServletException, IOException, SQLException {

        if (!AppConstants.ROLE_RESTAURANT_ADMIN.equals(role)) {
            resp.sendRedirect(req.getContextPath() + "/login?error=unauthorized");
            return;
        }

        Restaurant restaurant = restaurantDAO.findByOwnerId(userId);
        req.setAttribute("ordersLoaded", Boolean.TRUE);
        req.setAttribute("restaurant", restaurant);
        req.setAttribute("statusLabels", AppConstants.ORDER_STATUS_LABELS);
        if (restaurant != null) {
            req.setAttribute("orders", orderDAO.findOrdersByRestaurant(restaurant.getRestaurantId()));
        }
        req.getRequestDispatcher("/restaurant/manage-orders.jsp").forward(req, resp);
    }

    private void showOrderDetails(HttpServletRequest req, HttpServletResponse resp, int userId, String role, int orderId)
            throws ServletException, IOException, SQLException {

        Order order = orderDAO.findOrderById(orderId);
        if (order == null) {
            resp.sendRedirect(req.getContextPath() + "/orders?error=notfound");
            return;
        }

        boolean allowed = AppConstants.ROLE_SYSTEM_ADMIN.equals(role)
            || (AppConstants.ROLE_CUSTOMER.equals(role) && order.getUserId() == userId);

        if (!allowed && AppConstants.ROLE_RESTAURANT_ADMIN.equals(role)) {
            Restaurant restaurant = restaurantDAO.findByOwnerId(userId);
            allowed = restaurant != null && order.getRestaurantId() == restaurant.getRestaurantId();
        }

        if (!allowed) {
            resp.sendRedirect(req.getContextPath() + "/login?error=unauthorized");
            return;
        }

        req.setAttribute("orderDetailsLoaded", Boolean.TRUE);
        req.setAttribute("order", order);
        req.setAttribute("trackingSteps", AppConstants.TRACKING_STEPS);
        req.getRequestDispatcher("/customer/order-details.jsp").forward(req, resp);
    }
}
