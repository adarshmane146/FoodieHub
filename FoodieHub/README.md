# 🍔 FoodieHub – Food Ordering & Restaurant Management System

A Java Full Stack web application inspired by Swiggy and Zomato, designed to simplify online food ordering and restaurant operations. FoodieHub provides a centralized platform for customers, restaurant administrators, and system administrators with secure authentication, menu management, cart functionality, order processing, and role-based access control.

## 🚀 Project Overview

FoodieHub is built using Java 17, Jakarta EE 10, Servlets, JSP, JDBC, and MySQL. It follows the MVC architecture and DAO design pattern to maintain clean separation between application logic, database operations, and presentation.

The application supports three types of users:

- **Customer:** Browse restaurants, explore menus, manage cart, and place orders.
- **Restaurant Admin:** Manage restaurant menus and process incoming customer orders.
- **System Admin:** Manage users, restaurants, and platform-wide orders.

## ✨ Key Features

### 👤 Customer Module
- Customer registration and secure login.
- Browse available restaurants.
- Search food items and filter by category.
- View restaurant menus and food details.
- Add, update, and remove cart items.
- Cross-restaurant cart conflict handling.
- Secure checkout and order placement.
- Multiple payment options: COD, UPI, and CARD.
- View order history and order details.
- Track order status.

### 🏪 Restaurant Admin Module
- Dedicated restaurant dashboard.
- Add, edit, and delete food items.
- Enable or disable menu availability.
- Manage incoming customer orders.
- Update order status across seven order states.
- Restaurant-specific data access and ownership validation.

### 🛡️ System Admin Module
- Platform administration dashboard.
- View key performance indicators and revenue statistics.
- Manage customer and administrator accounts.
- Create restaurant administrator accounts.
- Add, edit, and deactivate restaurants.
- Monitor and manage all platform orders.

### 🔐 Security Features
- BCrypt password hashing using jBCrypt.
- Session-based authentication.
- Role-based access control using Servlet Filters.
- Session regeneration to prevent session fixation.
- SQL injection prevention using JDBC PreparedStatements.
- Server-side price and ownership validation.
- Transaction-based order processing.
- No-cache security filters.

## 🛠️ Technology Stack

| Category | Technologies |
|---|---|
| Programming Language | Java 17 |
| Backend | Jakarta Servlets 6.0 |
| Web Technologies | JSP 3.1, JSTL 3.0 |
| Frontend | HTML5, CSS3, JavaScript |
| UI Framework | Bootstrap 5.3 |
| Database | MySQL 8 |
| Database Connectivity | JDBC |
| Security | BCrypt, Session Authentication |
| Architecture | MVC + DAO Pattern |
| Application Server | Apache Tomcat 10.1 |
| Build Tool | Apache Maven |
| Database Engine | InnoDB |
| Character Encoding | UTF8MB4 |

## 🏗️ Application Architecture

FoodieHub follows the MVC (Model-View-Controller) architecture with the DAO design pattern.

- **Model:** Represents application entities such as User, Restaurant, FoodItem, Cart, and Order.
- **View:** JSP pages provide the user interface.
- **Controller:** Servlets handle incoming requests and application workflows.
- **DAO:** Handles database operations using JDBC.
- **Filter:** Implements authentication and role-based authorization.
- **Utility:** Provides database connectivity, password hashing, and validation.

### Project Structure

```text
FoodieHub/
│
├── database/
│   ├── schema.sql
│   └── sample_data.sql
│
├── src/
│   └── main/
│       ├── java/
│       │   └── com/foodiehub/
│       │       ├── model/
│       │       ├── dao/
│       │       ├── servlet/
│       │       ├── filter/
│       │       └── util/
│       │
│       ├── resources/
│       │   └── db.properties
│       │
│       └── webapp/
│           ├── css/
│           ├── js/
│           ├── WEB-INF/
│           │   ├── web.xml
│           │   └── includes/
│           ├── customer/
│           ├── restaurant/
│           ├── admin/
│           ├── index.jsp
│           ├── login.jsp
│           └── register.jsp
│
└── pom.xml
```

## ⚙️ Installation & Setup

### Prerequisites

Make sure you have installed:

- JDK 17
- Eclipse IDE for Enterprise Java and Web Developers
- Apache Tomcat 10.1
- MySQL Server 8
- MySQL Workbench
- Apache Maven

### Step 1: Clone the Repository

```bash
git clone https://github.com/adarshmane146/FoodieHub.git
```

Navigate to the project directory:

```bash
cd FoodieHub
```

### Step 2: Create the Database

1. Open MySQL Workbench.
2. Connect to your MySQL 8 server.
3. Execute `database/schema.sql`.
4. Execute `database/sample_data.sql` once.

### Step 3: Configure Database Credentials

Open:

```text
src/main/resources/db.properties
```

Configure your local MySQL credentials:

```properties
db.username=YOUR_MYSQL_USERNAME
db.password=YOUR_MYSQL_PASSWORD
```

Use your local credentials. Never commit real database passwords to GitHub.

### Step 4: Import into Eclipse

1. Open Eclipse IDE.
2. Select **File → Import**.
3. Choose **Maven → Existing Maven Projects**.
4. Select the cloned FoodieHub directory.
5. Click Finish.
6. Configure Apache Tomcat 10.1 under Project Properties → Targeted Runtimes.
7. Right-click the project and select **Maven → Update Project**.

### Step 5: Verify Database Connectivity

Run:

```text
DBConnection.java
```

Select:

```text
Run As → Java Application
```

Verify that the database connection succeeds.

### Step 6: Initialize Demo Passwords

Run:

```text
SeedDemoPasswords.java
```

Select:

```text
Run As → Java Application
```

This initializes the BCrypt password hashes for the demo accounts.

### Step 7: Run the Application

1. Right-click FoodieHub.
2. Select **Run As → Run on Server**.
3. Choose Apache Tomcat 10.1.
4. Start the application.

Open your browser:

```text
http://localhost:8080/FoodieHub/
```

## 🔑 Demo Login Credentials

After running `SeedDemoPasswords.java`, use the following test accounts:

| Role | Email | Password |
|---|---|---|
| System Admin | admin@foodiehub.com | Admin@123 |
| Restaurant Admin | spice@foodiehub.com | Spice@123 |
| Restaurant Admin | slice@foodiehub.com | Slice@123 |
| Customer | customer@foodiehub.com | Customer@123 |

**Note:** These are demonstration credentials. Use only test data and change or disable demo accounts before any production deployment.

## 🧪 Testing

The following end-to-end scenarios are included in the project testing checklist.

### Authentication & Security
- Customer registration and login.
- Duplicate email validation.
- Login and logout functionality.
- Unauthorized access prevention.
- Session security and cache prevention.

### Customer Workflow
- Browse restaurants and search food.
- Filter menu items by category.
- Add and remove cart items.
- Update item quantities.
- Handle cross-restaurant cart conflicts.
- Place orders using available payment options.
- View order history and track order status.

### Restaurant Admin Workflow
- Add, edit, and delete food items.
- Manage menu availability.
- View incoming orders.
- Update order statuses.
- Verify restaurant ownership restrictions.

### System Admin Workflow
- View dashboard statistics.
- Manage users and restaurant administrators.
- Add, update, and deactivate restaurants.
- Monitor platform orders.

## 💡 Important Technical Implementations

**1. MVC + DAO Architecture**

Separates application responsibilities into models, views, controllers, and database access objects.

**2. Secure Authentication**

Uses BCrypt password hashing and session-based authentication with role-based Servlet Filters.

**3. SQL Injection Prevention**

Uses JDBC PreparedStatements for database queries.

**4. Transaction Management**

Order placement uses JDBC transactions with commit and rollback to maintain database consistency.

**5. Server-Side Validation**

Calculates order prices using database values rather than trusting client-submitted prices.

**6. Ownership Validation**

Ensures restaurant administrators can manage only their own restaurant's menu items and orders.

**7. Order Price Snapshots**

Stores unit prices in order items to preserve historical order pricing.

## 📌 Future Enhancements

- Online payment gateway integration.
- Restaurant reviews and ratings.
- Food delivery tracking with live location.
- Email and SMS order notifications.
- REST API integration.
- Cloud deployment.
- Responsive mobile-first improvements.

## 👨‍💻 Developer

**Adarsh Mane**

B.Tech – Computer Science and Engineering

GitHub: [@adarshmane146](https://github.com/adarshmane146)

Project Repository: [FoodieHub](https://github.com/adarshmane146/FoodieHub)

---

⭐ If you find this project interesting, feel free to explore the repository!

**FoodieHub – Bringing Restaurants and Customers Together.** 🍔
