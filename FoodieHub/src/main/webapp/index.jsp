<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>FoodieHub — Order Great Food Online</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="${pageContext.request.contextPath}/css/style.css" rel="stylesheet">
</head>
<body>
    <jsp:include page="/WEB-INF/includes/navbar.jsp"/>

    <main>
        <section class="hero-section">
            <div class="container">
                <div class="row align-items-center g-4">
                    <div class="col-lg-7">
                        <span class="badge rounded-pill mb-3 px-3 py-2 bg-foodie">
                            Fast &bull; Fresh &bull; Local
                        </span>
                        <h1 class="display-4 fw-bold mb-3">
                            Craving something delicious? Order from <span class="brand-accent">FoodieHub</span>.
                        </h1>
                        <p class="lead text-light opacity-75 mb-4">
                            Discover top local restaurants, browse curated menus, customize your cart,
                            and track every order live from kitchen to doorstep.
                        </p>
                        <div class="d-flex flex-wrap gap-3">
                            <a href="${pageContext.request.contextPath}/restaurants" class="btn btn-foodie btn-lg px-4">
                                Explore Restaurants
                            </a>
                            <c:if test="${empty sessionScope.user}">
                                <a href="${pageContext.request.contextPath}/register" class="btn btn-outline-light btn-lg px-4">
                                    Create Account
                                </a>
                            </c:if>
                        </div>
                    </div>
                    <div class="col-lg-5 text-center">
                        <div class="card card-foodie bg-dark text-white p-4 border border-secondary">
                            <h5 class="fw-bold mb-3 brand-accent">Three Dedicated Portals</h5>
                            <div class="text-start small d-flex flex-column gap-3">
                                <div>
                                    <div class="fw-semibold text-white">Customers</div>
                                    <div class="text-secondary">Search food, filter by category, manage cart, and track live order status.</div>
                                </div>
                                <div>
                                    <div class="fw-semibold text-white">Restaurant Admins</div>
                                    <div class="text-secondary">Manage your own menu, toggle item availability, and update customer orders.</div>
                                </div>
                                <div>
                                    <div class="fw-semibold text-white">System Admins</div>
                                    <div class="text-secondary">Monitor platform revenue, manage users, add or toggle restaurants.</div>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </section>

        <section class="container py-5">
            <h2 class="fw-bold text-center mb-4">How It Works</h2>
            <div class="row g-4">
                <div class="col-md-4">
                    <div class="card card-foodie h-100 p-4 text-center">
                        <div class="fs-2 fw-bold brand-accent mb-2">01</div>
                        <h5 class="fw-bold">Pick a Restaurant</h5>
                        <p class="text-muted mb-0">Browse active restaurants by cuisine or search directly for your favorite dish.</p>
                    </div>
                </div>
                <div class="col-md-4">
                    <div class="card card-foodie h-100 p-4 text-center">
                        <div class="fs-2 fw-bold brand-accent mb-2">02</div>
                        <h5 class="fw-bold">Build Your Cart</h5>
                        <p class="text-muted mb-0">Add items, adjust quantities, and review server-verified prices before checkout.</p>
                    </div>
                </div>
                <div class="col-md-4">
                    <div class="card card-foodie h-100 p-4 text-center">
                        <div class="fs-2 fw-bold brand-accent mb-2">03</div>
                        <h5 class="fw-bold">Track Live Status</h5>
                        <p class="text-muted mb-0">Follow your order from Pending to Confirmed, Preparing, Out for Delivery, and Delivered.</p>
                    </div>
                </div>
            </div>
        </section>
    </main>

    <jsp:include page="/WEB-INF/includes/footer.jsp"/>
</body>
</html>
