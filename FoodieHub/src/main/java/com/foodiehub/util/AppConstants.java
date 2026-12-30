package com.foodiehub.util;

import java.math.BigDecimal;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/**
 * Central place for all shared constants used across FoodieHub.
 * Keeping roles, statuses, limits, and defaults here avoids hardcoding
 * the same strings and numbers in multiple Servlets, DAOs, and JSPs.
 */
public final class AppConstants {

    private AppConstants() {
    }

    // ---- User Roles ----
    public static final String ROLE_CUSTOMER = "CUSTOMER";
    public static final String ROLE_RESTAURANT_ADMIN = "RESTAURANT_ADMIN";
    public static final String ROLE_SYSTEM_ADMIN = "SYSTEM_ADMIN";

    // ---- Session Attribute Keys ----
    public static final String SESSION_USER = "user";
    public static final String SESSION_USER_ID = "userId";
    public static final String SESSION_USER_ROLE = "userRole";
    public static final String SESSION_RESTAURANT_ID = "restaurantId";
    public static final String SESSION_RESTAURANT_NAME = "restaurantName";
    public static final String SESSION_CART_COUNT = "cartCount";
    public static final int SESSION_TIMEOUT_SECONDS = 30 * 60;

    // ---- Order Statuses ----
    public static final String STATUS_PENDING = "PENDING";
    public static final String STATUS_CONFIRMED = "CONFIRMED";
    public static final String STATUS_PREPARING = "PREPARING";
    public static final String STATUS_READY_FOR_PICKUP = "READY_FOR_PICKUP";
    public static final String STATUS_OUT_FOR_DELIVERY = "OUT_FOR_DELIVERY";
    public static final String STATUS_DELIVERED = "DELIVERED";
    public static final String STATUS_CANCELLED = "CANCELLED";

    // Ordered status labels for dropdowns and badges
    public static final Map<String, String> ORDER_STATUS_LABELS = createOrderStatusLabels();

    // Steps shown on the customer order tracking bar
    public static final List<String> TRACKING_STEPS = List.of(
        "Pending",
        "Confirmed",
        "Preparing",
        "Ready",
        "On the Way",
        "Delivered"
    );

    // ---- Payment Methods & Statuses ----
    public static final String PAY_COD = "COD";
    public static final String PAY_UPI = "UPI";
    public static final String PAY_CARD = "CARD";
    public static final List<String> ALLOWED_PAYMENT_METHODS = List.of(PAY_COD, PAY_UPI, PAY_CARD);

    public static final String PAY_STATUS_PENDING = "PENDING";
    public static final String PAY_STATUS_PAID = "PAID";

    // ---- Business Rules & Defaults ----
    public static final BigDecimal DELIVERY_FEE = new BigDecimal("40.00");
    public static final BigDecimal DEFAULT_RATING = new BigDecimal("4.0");
    public static final BigDecimal MAX_RATING = new BigDecimal("5.0");
    public static final String DEFAULT_OPENING_HOURS = "09:00 AM - 11:00 PM";
    public static final int MIN_CART_QTY = 1;
    public static final int MAX_CART_QTY = 50;
    public static final int MIN_ADDRESS_LENGTH = 8;

    // ---- Demo / Default Image Helpers ----
    private static final String PLACEHOLDER_BASE = "https://placehold.co/";

    public static final String DEMO_PASSWORD_PLACEHOLDER = "BCRYPT_HASH_PENDING_SEED";

    public static String getFoodPlaceholderImage(String name) {
        String text = URLEncoder.encode(name == null ? "Food" : name, StandardCharsets.UTF_8);
        return PLACEHOLDER_BASE + "600x400/EA580C/FFFFFF?text=" + text;
    }

    public static String getRestaurantPlaceholderImage(String name) {
        String text = URLEncoder.encode(name == null ? "Restaurant" : name, StandardCharsets.UTF_8);
        return PLACEHOLDER_BASE + "800x450/EA580C/FFFFFF?text=" + text;
    }

    public static String getStatusLabel(String status) {
        if (status == null) {
            return "";
        }
        return ORDER_STATUS_LABELS.getOrDefault(status, status);
    }

    public static int getStatusStep(String status) {
        if (status == null) {
            return 0;
        }
        switch (status) {
            case STATUS_PENDING:          return 1;
            case STATUS_CONFIRMED:        return 2;
            case STATUS_PREPARING:        return 3;
            case STATUS_READY_FOR_PICKUP: return 4;
            case STATUS_OUT_FOR_DELIVERY: return 5;
            case STATUS_DELIVERED:        return 6;
            default:                      return 0; // CANCELLED or unknown
        }
    }

    public static boolean isValidOrderStatus(String status) {
        return status != null && ORDER_STATUS_LABELS.containsKey(status);
    }

    private static Map<String, String> createOrderStatusLabels() {
        Map<String, String> map = new LinkedHashMap<>();
        map.put(STATUS_PENDING, "Pending");
        map.put(STATUS_CONFIRMED, "Confirmed");
        map.put(STATUS_PREPARING, "Preparing");
        map.put(STATUS_READY_FOR_PICKUP, "Ready for Pickup");
        map.put(STATUS_OUT_FOR_DELIVERY, "Out for Delivery");
        map.put(STATUS_DELIVERED, "Delivered");
        map.put(STATUS_CANCELLED, "Cancelled");
        return map;
    }
}
