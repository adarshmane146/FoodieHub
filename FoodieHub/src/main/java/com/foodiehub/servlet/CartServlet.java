package com.foodiehub.servlet;

import com.foodiehub.dao.CartDAO;
import com.foodiehub.model.Cart;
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

/**
 * Handles shopping cart actions. Prices are always read from the database.
 */
@WebServlet("/cart")
public class CartServlet extends HttpServlet {

    private final CartDAO cartDAO = new CartDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        int userId = SessionUtil.getUserId(req);

        try {
            Cart cart = cartDAO.getCartByUserId(userId);
            boolean empty = cart.getItems().isEmpty();
            BigDecimal subtotal = cart.getSubtotal();
            BigDecimal deliveryFee = empty ? BigDecimal.ZERO : AppConstants.DELIVERY_FEE;

            SessionUtil.setCartCount(req, cart.getTotalItems());
            req.setAttribute("cartLoaded", Boolean.TRUE);
            req.setAttribute("cart", cart);
            req.setAttribute("subtotal", subtotal);
            req.setAttribute("deliveryFee", deliveryFee);
            req.setAttribute("totalAmount", subtotal.add(deliveryFee));
            req.getRequestDispatcher("/customer/cart.jsp").forward(req, resp);
        } catch (SQLException e) {
            getServletContext().log("CartServlet GET error", e);
            req.setAttribute("errorMessage", "Could not load your cart.");
            req.getRequestDispatcher("/customer/cart.jsp").forward(req, resp);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        int userId = SessionUtil.getUserId(req);
        String action = ValidationUtil.trimToEmpty(req.getParameter("action"));

        try {
            switch (action) {
                case "add":
                    addToCart(req, resp, userId);
                    break;
                case "update": {
                    int cartItemId = ValidationUtil.parseIntOrDefault(req.getParameter("cartItemId"), -1);
                    int qty = ValidationUtil.parseIntOrDefault(req.getParameter("quantity"), AppConstants.MIN_CART_QTY);
                    cartDAO.updateItemQuantity(userId, cartItemId, qty);
                    SessionUtil.setCartCount(req, cartDAO.getCartItemCount(userId));
                    resp.sendRedirect(req.getContextPath() + "/cart?msg=updated");
                    break;
                }
                case "remove": {
                    int cartItemId = ValidationUtil.parseIntOrDefault(req.getParameter("cartItemId"), -1);
                    cartDAO.removeItem(userId, cartItemId);
                    SessionUtil.setCartCount(req, cartDAO.getCartItemCount(userId));
                    resp.sendRedirect(req.getContextPath() + "/cart?msg=removed");
                    break;
                }
                case "clear":
                    cartDAO.clearCart(userId);
                    SessionUtil.setCartCount(req, 0);
                    resp.sendRedirect(req.getContextPath() + "/cart?msg=cleared");
                    break;
                default:
                    resp.sendRedirect(req.getContextPath() + "/cart");
            }
        } catch (SQLException e) {
            getServletContext().log("CartServlet POST error", e);
            resp.sendRedirect(req.getContextPath() + "/cart?error=db");
        }
    }

    private void addToCart(HttpServletRequest req, HttpServletResponse resp, int userId)
            throws IOException, SQLException {

        int foodId = ValidationUtil.parseIntOrDefault(req.getParameter("foodId"), -1);
        int qty = ValidationUtil.parseIntOrDefault(req.getParameter("quantity"), AppConstants.MIN_CART_QTY);
        boolean replace = "true".equals(req.getParameter("replace"));

        String result = cartDAO.addItem(userId, foodId, qty, replace);
        SessionUtil.setCartCount(req, cartDAO.getCartItemCount(userId));

        String backPath = safeRedirectPath(req.getParameter("redirect"), "/cart");
        String sep = backPath.contains("?") ? "&" : "?";

        if ("ADDED".equals(result)) {
            resp.sendRedirect(req.getContextPath() + backPath + sep + "cart=added");
        } else if ("DIFFERENT_RESTAURANT".equals(result)) {
            resp.sendRedirect(req.getContextPath() + backPath + sep + "cart=conflict&foodId=" + foodId);
        } else {
            resp.sendRedirect(req.getContextPath() + backPath + sep + "cart=unavailable");
        }
    }

    private String safeRedirectPath(String path, String fallback) {
        if (ValidationUtil.isBlank(path)) {
            return fallback;
        }
        String trimmed = path.trim();
        if (!trimmed.startsWith("/") || trimmed.startsWith("//") || trimmed.contains("\n") || trimmed.contains("\r")) {
            return fallback;
        }
        return trimmed;
    }
}
