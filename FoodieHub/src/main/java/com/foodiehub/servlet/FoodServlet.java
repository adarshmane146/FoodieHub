package com.foodiehub.servlet;

import com.foodiehub.dao.CategoryDAO;
import com.foodiehub.dao.FoodItemDAO;
import com.foodiehub.dao.RestaurantDAO;
import com.foodiehub.model.FoodItem;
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
 * Handles public menu browsing/filtering and Restaurant Admin menu management.
 */
@WebServlet("/foods")
public class FoodServlet extends HttpServlet {

    private final FoodItemDAO foodItemDAO = new FoodItemDAO();
    private final RestaurantDAO restaurantDAO = new RestaurantDAO();
    private final CategoryDAO categoryDAO = new CategoryDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String action = ValidationUtil.trimToEmpty(req.getParameter("action"));

        try {
            switch (action) {
                case "manage":
                    showManageMenu(req, resp);
                    break;
                case "new":
                    showAddForm(req, resp);
                    break;
                case "edit":
                    showEditForm(req, resp);
                    break;
                default:
                    showCustomerMenu(req, resp);
            }
        } catch (SQLException e) {
            getServletContext().log("FoodServlet GET error", e);
            req.setAttribute("errorMessage", "Could not load menu items.");
            req.getRequestDispatcher("/customer/menu.jsp").forward(req, resp);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");

        Integer restaurantId = getOwnedRestaurantId(req, resp);
        if (restaurantId == null) {
            return;
        }

        String action = ValidationUtil.trimToEmpty(req.getParameter("action"));
        try {
            switch (action) {
                case "add":
                    saveFood(req, resp, restaurantId, false);
                    break;
                case "update":
                    saveFood(req, resp, restaurantId, true);
                    break;
                case "toggle":
                    toggleAvailability(req, resp, restaurantId);
                    break;
                case "delete":
                    deleteFood(req, resp, restaurantId);
                    break;
                default:
                    resp.sendRedirect(req.getContextPath() + "/foods?action=manage");
            }
        } catch (SQLException e) {
            getServletContext().log("FoodServlet POST error", e);
            resp.sendRedirect(req.getContextPath() + "/foods?action=manage&error=db");
        }
    }

    private void showCustomerMenu(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException, SQLException {

        int restaurantId = ValidationUtil.parseIntOrDefault(req.getParameter("restaurantId"), 0);
        int categoryId = ValidationUtil.parseIntOrDefault(req.getParameter("categoryId"), 0);
        String query = ValidationUtil.trimToEmpty(req.getParameter("q"));

        Restaurant restaurant = null;
        if (restaurantId > 0) {
            restaurant = restaurantDAO.findById(restaurantId);
            if (restaurant == null || !restaurant.isActive()) {
                req.setAttribute("errorMessage", "The selected restaurant is currently unavailable.");
                restaurantId = 0;
            }
        }

        List<FoodItem> items = foodItemDAO.searchAndFilter(
            restaurantId > 0 ? restaurantId : null,
            categoryId > 0 ? categoryId : null,
            query,
            true
        );

        req.setAttribute("menuLoaded", Boolean.TRUE);
        req.setAttribute("restaurant", restaurant);
        req.setAttribute("categories", categoryDAO.findAllCategories());
        req.setAttribute("foodItems", items);
        req.setAttribute("selectedRestaurantId", restaurantId);
        req.setAttribute("selectedCategoryId", categoryId);
        req.setAttribute("searchQuery", query);
        req.getRequestDispatcher("/customer/menu.jsp").forward(req, resp);
    }

    private void showManageMenu(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException, SQLException {

        Integer restaurantId = getOwnedRestaurantId(req, resp);
        if (restaurantId == null) {
            return;
        }

        req.setAttribute("menuManageLoaded", Boolean.TRUE);
        req.setAttribute("restaurant", restaurantDAO.findById(restaurantId));
        req.setAttribute("foodItems", foodItemDAO.findByRestaurant(restaurantId, false));
        req.getRequestDispatcher("/restaurant/manage-menu.jsp").forward(req, resp);
    }

    private void showAddForm(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException, SQLException {

        if (getOwnedRestaurantId(req, resp) == null) {
            return;
        }
        req.setAttribute("categories", categoryDAO.findAllCategories());
        req.getRequestDispatcher("/restaurant/add-food.jsp").forward(req, resp);
    }

    private void showEditForm(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException, SQLException {

        Integer restaurantId = getOwnedRestaurantId(req, resp);
        if (restaurantId == null) {
            return;
        }

        int foodId = ValidationUtil.parseIntOrDefault(req.getParameter("id"), -1);
        FoodItem item = foodItemDAO.findById(foodId);

        if (item == null || item.getRestaurantId() != restaurantId) {
            resp.sendRedirect(req.getContextPath() + "/foods?action=manage&error=forbidden");
            return;
        }

        req.setAttribute("foodItem", item);
        req.setAttribute("categories", categoryDAO.findAllCategories());
        req.getRequestDispatcher("/restaurant/edit-food.jsp").forward(req, resp);
    }

    private void saveFood(HttpServletRequest req, HttpServletResponse resp, int restaurantId, boolean isUpdate)
            throws ServletException, IOException, SQLException {

        int foodId = ValidationUtil.parseIntOrDefault(req.getParameter("foodId"), -1);
        if (isUpdate) {
            FoodItem existing = foodItemDAO.findById(foodId);
            if (existing == null || existing.getRestaurantId() != restaurantId) {
                resp.sendRedirect(req.getContextPath() + "/foods?action=manage&error=forbidden");
                return;
            }
        }

        FoodItem item = readFoodForm(req, restaurantId);
        if (item == null) {
            req.setAttribute("categories", categoryDAO.findAllCategories());
            if (isUpdate) {
                req.setAttribute("foodItem", foodItemDAO.findById(foodId));
                req.getRequestDispatcher("/restaurant/edit-food.jsp").forward(req, resp);
            } else {
                req.getRequestDispatcher("/restaurant/add-food.jsp").forward(req, resp);
            }
            return;
        }

        if (isUpdate) {
            item.setFoodId(foodId);
            foodItemDAO.updateFoodItem(item, restaurantId);
            resp.sendRedirect(req.getContextPath() + "/foods?action=manage&msg=updated");
        } else {
            foodItemDAO.addFoodItem(item);
            resp.sendRedirect(req.getContextPath() + "/foods?action=manage&msg=added");
        }
    }

    private void toggleAvailability(HttpServletRequest req, HttpServletResponse resp, int restaurantId)
            throws IOException, SQLException {

        int foodId = ValidationUtil.parseIntOrDefault(req.getParameter("foodId"), -1);
        boolean available = "true".equals(req.getParameter("available"));
        boolean ok = foodItemDAO.updateAvailability(foodId, restaurantId, available);
        resp.sendRedirect(req.getContextPath() + "/foods?action=manage&" + (ok ? "msg=toggled" : "error=forbidden"));
    }

    private void deleteFood(HttpServletRequest req, HttpServletResponse resp, int restaurantId)
            throws IOException, SQLException {

        int foodId = ValidationUtil.parseIntOrDefault(req.getParameter("foodId"), -1);
        boolean ok = foodItemDAO.deleteFoodItem(foodId, restaurantId);
        resp.sendRedirect(req.getContextPath() + "/foods?action=manage&" + (ok ? "msg=deleted" : "error=forbidden"));
    }

    private FoodItem readFoodForm(HttpServletRequest req, int restaurantId) {
        String name = ValidationUtil.trimToEmpty(req.getParameter("name"));
        String description = ValidationUtil.trimToEmpty(req.getParameter("description"));
        int categoryId = ValidationUtil.parseIntOrDefault(req.getParameter("categoryId"), -1);
        BigDecimal price = ValidationUtil.parseNonNegativeDecimal(req.getParameter("price"));
        String imageUrl = ValidationUtil.trimToEmpty(req.getParameter("imageUrl"));
        boolean veg = req.getParameter("isVeg") != null;
        boolean available = req.getParameter("isAvailable") != null;

        if (ValidationUtil.isBlank(name) || categoryId <= 0 || price == null || price.compareTo(BigDecimal.ZERO) <= 0) {
            req.setAttribute("errorMessage", "Please enter a valid name, category, and price greater than 0.");
            return null;
        }
        if (imageUrl.isEmpty()) {
            imageUrl = AppConstants.getFoodPlaceholderImage(name);
        } else if (!imageUrl.startsWith("http://") && !imageUrl.startsWith("https://") && !imageUrl.startsWith("/")) {
            req.setAttribute("errorMessage", "Image URL must start with http://, https://, or /.");
            return null;
        }

        FoodItem item = new FoodItem();
        item.setRestaurantId(restaurantId);
        item.setCategoryId(categoryId);
        item.setName(name);
        item.setDescription(description);
        item.setPrice(price);
        item.setImageUrl(imageUrl);
        item.setVeg(veg);
        item.setAvailable(available);
        return item;
    }

    private Integer getOwnedRestaurantId(HttpServletRequest req, HttpServletResponse resp)
            throws IOException, SQLException {

        if (!SessionUtil.hasRole(req, AppConstants.ROLE_RESTAURANT_ADMIN)) {
            resp.sendRedirect(req.getContextPath() + "/login?error=unauthorized");
            return null;
        }
        int ownerId = SessionUtil.getUserId(req);
        Restaurant restaurant = restaurantDAO.findByOwnerId(ownerId);
        if (restaurant == null) {
            resp.sendRedirect(req.getContextPath() + "/restaurants?view=owner-dashboard");
            return null;
        }
        SessionUtil.setRestaurantInfo(req, restaurant.getRestaurantId(), restaurant.getName());
        return restaurant.getRestaurantId();
    }
}
