# FoodieHub — Food Ordering & Restaurant Management System

A complete Java Full Stack web application inspired by Swiggy and Zomato, built with **Core Java 17, Servlets (Jakarta EE 10), JSP, JSTL, JDBC, MySQL 8, Bootstrap 5, JavaScript, and Maven** on **Apache Tomcat 10.1**.

---

## Tech Stack
- **Language:** Java 17
- **Architecture:** MVC + DAO Pattern
- **Web Tier:** Jakarta Servlet 6.0, JSP 3.1, JSTL 3.0
- **Frontend:** HTML5, CSS3, Bootstrap 5.3, Vanilla JavaScript
- **Database:** MySQL 8 (`InnoDB`, `utf8mb4`) + JDBC (`PreparedStatement` + Transactions)
- **Security:** BCrypt password hashing (`jBCrypt`), session-based auth, role-based Servlet Filters, server-side price & ownership validation
- **Server & Build:** Apache Tomcat 10.1, Maven (WAR packaging)

---

## Project Structure
```text
FoodieHub/
├── database/
│   ├── schema.sql                  # 8-table MySQL 8 schema with FKs, checks, indexes
│   └── sample_data.sql             # Sample users, restaurants, categories, items, orders
├── src/main/resources/
│   └── db.properties               # Externalized DB credentials (update before running)
├── src/main/java/com/foodiehub/
│   ├── model/                      # User, Restaurant, FoodCategory, FoodItem, Cart, CartItem, Order, OrderItem
│   ├── dao/                        # UserDAO, RestaurantDAO, CategoryDAO, FoodItemDAO, CartDAO, OrderDAO
│   ├── servlet/                    # Register, Login, Logout, Restaurant, Food, Cart, Checkout, Order, Admin
│   ├── filter/                     # AuthFilter, RoleFilter
│   └── util/                       # DBConnection, PasswordUtil, ValidationUtil, SeedDemoPasswords
├── src/main/webapp/
│   ├── css/style.css               # Orange / White / Dark FoodieHub theme
│   ├── js/app.js                   # Alert auto-hide, password check, confirm dialogs
│   ├── WEB-INF/
│   │   ├── web.xml                 # Jakarta EE 10 (Servlet 6.0) descriptor
│   │   └── includes/               # Reusable navbar.jsp & footer.jsp
│   ├── index.jsp, login.jsp, register.jsp
│   ├── customer/                   # dashboard, restaurants, menu, cart, checkout, orders, order-details
│   ├── restaurant/                 # dashboard, manage-menu, add-food, edit-food, manage-orders
│   └── admin/                      # dashboard, manage-users, manage-restaurants, manage-orders
└── pom.xml
```

---

## Setup & Deployment (Eclipse + Tomcat 10.1 + MySQL 8)

### 1. Database Setup
1. Open **MySQL Workbench** and connect to your MySQL 8 server.
2. Execute `database/schema.sql`.
3. Execute `database/sample_data.sql` once.

### 2. Import into Eclipse
1. **File → Import... → Maven → Existing Maven Projects** → choose `D:\java_project\FoodieHub` → **Finish**.
2. Right-click **FoodieHub → Properties → Targeted Runtimes** → check **Apache Tomcat v10.1** → **Apply and Close**.
3. If needed, run **Maven → Update Project...** so all dependencies download cleanly.

### 3. Configure DB Credentials & Seed BCrypt Passwords
1. Open `src/main/resources/db.properties` and set your `db.username` and `db.password`.
2. Right-click `DBConnection.java` → **Run As → Java Application** (verify `SUCCESS! Connected to database: foodiehub_db`).
3. Right-click `SeedDemoPasswords.java` → **Run As → Java Application** (replaces placeholder strings with real BCrypt hashes).

### 4. Run on Tomcat 10.1
Right-click **FoodieHub → Run As → Run on Server** → select **Tomcat v10.1** → open `http://localhost:8080/FoodieHub/`.

---

## Demo Accounts (after running `SeedDemoPasswords`)
| Role | Email | Password |
|------|-------|----------|
| **System Admin** | `admin@foodiehub.com` | `Admin@123` |
| **Restaurant Admin (Spice Garden)** | `spice@foodiehub.com` | `Spice@123` |
| **Restaurant Admin (Slice & Crust)** | `slice@foodiehub.com` | `Slice@123` |
| **Customer** | `customer@foodiehub.com` | `Customer@123` |

---

## End-to-End Testing Checklist
- **Auth & Security:** Register a new customer, verify duplicate email is rejected, log in/out, try visiting `/admin?section=dashboard` as a customer (should redirect to unauthorized), press Back after logout (should not show cached page).
- **Customer Flow:** Browse restaurants, search food, filter by category, add items to cart, test cross-restaurant cart conflict prompt, increase/decrease quantity, remove item, place order via COD/UPI/CARD, verify order confirmation & step-by-step tracker.
- **Restaurant Admin Flow:** Log in as `spice@foodiehub.com`, add/edit/toggle/delete a menu item, verify you cannot edit Slice & Crust's items by changing URL `?id=`, update incoming order statuses across all 7 states.
- **System Admin Flow:** Log in as `admin@foodiehub.com`, verify KPI revenue/counts, create a new Restaurant Admin, add/edit/deactivate a restaurant, inspect all platform orders.

---

## Resume Summary & Bullet Points
**FoodieHub — Food Ordering & Restaurant Management System** *(Java 17, Servlets, JSP, JSTL, JDBC, MySQL 8, Bootstrap 5, Maven)*
- Architected a 3-role MVC web application (Customer, Restaurant Admin, System Admin) using Jakarta Servlet 6.0, JSP/JSTL, and the DAO pattern on Apache Tomcat 10.1.
- Designed an 8-table normalized MySQL 8 schema (`InnoDB`) with foreign keys, `CHECK` constraints, indexes, and order-item price snapshots to preserve historical receipt integrity.
- Secured authentication and authorization using BCrypt password hashing (`jBCrypt`), session regeneration against session fixation, no-cache servlet filters, and strict server-side role and ownership checks.
- Implemented atomic order placement with JDBC transactions (`setAutoCommit(false)` / `commit()` / `rollback()`), computing all subtotals and totals exclusively from live database prices.

---

## Key Interview Questions Based on FoodieHub
1. Why did you migrate from `javax.servlet` to `jakarta.servlet` for Tomcat 10.1?
2. How does your project prevent SQL Injection and XSS attacks?
3. Why did you omit a `price` column from `cart_items` and store `unit_price` in `order_items`?
4. Walk through what happens inside `OrderDAO.placeOrderFromCart()` if inserting an `order_items` row fails midway.
5. How do `AuthFilter` and `RoleFilter` work together, and how do you stop a Restaurant Admin from editing another restaurant's food item by guessing its URL ID?
6. Why do you invalidate the old `HttpSession` and create a fresh one during login?
7. Why are `jakarta.servlet-api` and `jakarta.servlet.jsp-api` marked `<scope>provided</scope>` in `pom.xml`, while `jbcrypt` and `mysql-connector-j` are not?
