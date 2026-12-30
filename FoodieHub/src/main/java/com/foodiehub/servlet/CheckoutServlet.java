package com.foodiehub.servlet;

import com.foodiehub.dao.CartDAO;
import com.foodiehub.dao.OrderDAO;
import com.foodiehub.model.Cart;
import com.foodiehub.model.User;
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
 * Handles checkout page and transactional order placement.
 */
@WebServlet("/checkout")
public class CheckoutServlet extends HttpServlet {

    private final CartDAO cartDAO = new CartDAO();
    private final OrderDAO orderDAO = new OrderDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        int userId = SessionUtil.getUserId(req);
        User user = SessionUtil.getLoggedInUser(req);

        try {
            Cart cart = cartDAO.getCartByUserId(userId);
            if (cart.getItems().isEmpty()) {
                resp.sendRedirect(req.getContextPath() + "/cart");
                return;
            }

            BigDecimal subtotal = cart.getSubtotal();
            req.setAttribute("checkoutLoaded", Boolean.TRUE);
            req.setAttribute("cart", cart);
            req.setAttribute("subtotal", subtotal);
            req.setAttribute("deliveryFee", AppConstants.DELIVERY_FEE);
            req.setAttribute("totalAmount", subtotal.add(AppConstants.DELIVERY_FEE));
            req.setAttribute("paymentMethods", AppConstants.ALLOWED_PAYMENT_METHODS);

            if (req.getAttribute("defaultAddress") == null) {
                req.setAttribute("defaultAddress", user.getAddress() != null ? user.getAddress() : "");
            }
            req.getRequestDispatcher("/customer/checkout.jsp").forward(req, resp);
        } catch (SQLException e) {
            getServletContext().log("CheckoutServlet GET error", e);
            resp.sendRedirect(req.getContextPath() + "/cart?error=db");
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        int userId = SessionUtil.getUserId(req);

        String address = ValidationUtil.trimToEmpty(req.getParameter("deliveryAddress"));
        String paymentMethod = ValidationUtil.trimToEmpty(req.getParameter("paymentMethod")).toUpperCase();
        String instructions = ValidationUtil.trimToEmpty(req.getParameter("specialInstructions"));

        if (!AppConstants.ALLOWED_PAYMENT_METHODS.contains(paymentMethod)) {
            paymentMethod = AppConstants.PAY_COD;
        }

        if (address.length() < AppConstants.MIN_ADDRESS_LENGTH) {
            req.setAttribute("errorMessage", "Please enter a complete delivery address.");
            req.setAttribute("defaultAddress", address);
            doGet(req, resp);
            return;
        }

        try {
            int orderId = orderDAO.placeOrderFromCart(
                userId,
                address,
                paymentMethod,
                instructions.isEmpty() ? null : instructions,
                AppConstants.DELIVERY_FEE
            );

            if (orderId > 0) {
                SessionUtil.setCartCount(req, 0);
                resp.sendRedirect(req.getContextPath() + "/orders?id=" + orderId + "&placed=true");
            } else if (orderId == -2) {
                req.setAttribute("errorMessage", "Sorry, this restaurant is currently inactive.");
                doGet(req, resp);
            } else if (orderId == -3) {
                req.setAttribute("errorMessage", "One or more items became unavailable. Please update your cart.");
                doGet(req, resp);
            } else {
                resp.sendRedirect(req.getContextPath() + "/cart");
            }
        } catch (SQLException e) {
            getServletContext().log("CheckoutServlet POST error", e);
            req.setAttribute("errorMessage", "Could not place order due to a database error.");
            doGet(req, resp);
        }
    }
}
