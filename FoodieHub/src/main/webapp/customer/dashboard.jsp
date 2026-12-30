<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:if test="${empty dashboardLoaded}">
    <c:redirect url="/restaurants?view=dashboard"/>
</c:if>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Customer Dashboard — FoodieHub</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="${pageContext.request.contextPath}/css/style.css" rel="stylesheet">
</head>
<body>
    <jsp:include page="/WEB-INF/includes/navbar.jsp"/>

    <main class="container py-4">
        <div class="d-flex flex-column flex-md-row justify-content-between align-items-md-center gap-3 mb-4">
            <div>
                <h1 class="fw-bold mb-1">Welcome, <c:out value="${sessionScope.user.fullName}"/>!</h1>
                <p class="text-muted mb-0">Ready for your next delicious meal?</p>
            </div>
            <div class="d-flex gap-2">
                <a href="${pageContext.request.contextPath}/restaurants" class="btn btn-foodie">Browse Restaurants</a>
                <a href="${pageContext.request.contextPath}/cart" class="btn btn-outline-dark">
                    View Cart (${empty cartCount ? 0 : cartCount})
                </a>
            </div>
        </div>

        <!-- Quick Stats -->
        <div class="row g-3 mb-4">
            <div class="col-md-4">
                <div class="card card-foodie stat-card p-3">
                    <div class="text-muted small">Active Restaurants</div>
                    <div class="fs-3 fw-bold">${restaurants.size()}</div>
                </div>
            </div>
            <div class="col-md-4">
                <div class="card card-foodie stat-card p-3">
                    <div class="text-muted small">Items in Cart</div>
                    <div class="fs-3 fw-bold">${empty cartCount ? 0 : cartCount}</div>
                </div>
            </div>
            <div class="col-md-4">
                <div class="card card-foodie stat-card p-3">
                    <div class="text-muted small">Total Orders Placed</div>
                    <div class="fs-3 fw-bold">${empty totalOrders ? 0 : totalOrders}</div>
                </div>
            </div>
        </div>

        <!-- Search Food Bar -->
        <div class="card card-foodie p-3 mb-4">
            <form action="${pageContext.request.contextPath}/foods" method="get" class="row g-2 align-items-center">
                <div class="col-md-6">
                    <input type="text" name="q" class="form-control" placeholder="Search for biryani, pizza, burgers...">
                </div>
                <div class="col-md-4">
                    <select name="categoryId" class="form-select">
                        <option value="">All Categories</option>
                        <c:forEach var="cat" items="${categories}">
                            <option value="${cat.categoryId}"><c:out value="${cat.name}"/></option>
                        </c:forEach>
                    </select>
                </div>
                <div class="col-md-2">
                    <button type="submit" class="btn btn-foodie w-100">Find Food</button>
                </div>
            </form>
        </div>

        <!-- Featured Restaurants -->
        <div class="d-flex justify-content-between align-items-center mb-3">
            <h4 class="fw-bold mb-0">Featured Restaurants</h4>
            <a href="${pageContext.request.contextPath}/restaurants" class="text-decoration-none fw-semibold text-foodie">
                See All &rarr;
            </a>
        </div>
        <div class="row g-4 mb-5">
            <c:forEach var="r" items="${restaurants}" end="2">
                <div class="col-md-6 col-lg-4">
                    <div class="card card-foodie card-foodie-hover h-100">
                        <img src="<c:out value='${r.imageUrl}'/>" class="card-img-food w-100" alt="<c:out value='${r.name}'/>">
                        <div class="card-body d-flex flex-column">
                            <div class="d-flex justify-content-between align-items-start mb-1">
                                <h5 class="fw-bold mb-0"><c:out value="${r.name}"/></h5>
                                <span class="badge bg-success">&#9733; ${r.rating}</span>
                            </div>
                            <p class="small fw-semibold mb-2 text-foodie"><c:out value="${r.cuisineType}"/></p>
                            <p class="text-muted small flex-grow-1"><c:out value="${r.description}"/></p>
                            <a href="${pageContext.request.contextPath}/foods?restaurantId=${r.restaurantId}" class="btn btn-foodie w-100">
                                Order Now
                            </a>
                        </div>
                    </div>
                </div>
            </c:forEach>
        </div>

        <!-- Recent Orders -->
        <div class="d-flex justify-content-between align-items-center mb-3">
            <h4 class="fw-bold mb-0">Recent Orders</h4>
            <a href="${pageContext.request.contextPath}/orders" class="text-decoration-none fw-semibold text-foodie">
                View All Orders &rarr;
            </a>
        </div>
        <div class="card card-foodie p-3">
            <c:choose>
                <c:when test="${empty recentOrders}">
                    <p class="text-muted text-center my-3 mb-0">No orders yet. Pick a restaurant above to place your first order!</p>
                </c:when>
                <c:otherwise>
                    <div class="table-responsive">
                        <table class="table align-middle mb-0">
                            <thead class="table-light">
                                <tr>
                                    <th>Order #</th>
                                    <th>Restaurant</th>
                                    <th>Total</th>
                                    <th>Status</th>
                                    <th>Placed At</th>
                                    <th></th>
                                </tr>
                            </thead>
                            <tbody>
                                <c:forEach var="o" items="${recentOrders}">
                                    <tr>
                                        <td class="fw-semibold">#${o.orderId}</td>
                                        <td><c:out value="${o.restaurantName}"/></td>
                                        <td class="fw-semibold">&#8377;<fmt:formatNumber value="${o.totalAmount}" minFractionDigits="2"/></td>
                                        <td>
                                            <span class="badge rounded-pill px-3 py-2 status-badge-${o.status}">
                                                <c:out value="${o.displayStatus}"/>
                                            </span>
                                        </td>
                                        <td class="small text-muted">
                                            <fmt:formatDate value="${o.orderedAt}" pattern="dd MMM yyyy, hh:mm a"/>
                                        </td>
                                        <td class="text-end">
                                            <a href="${pageContext.request.contextPath}/orders?id=${o.orderId}"
                                               class="btn btn-sm btn-outline-foodie">Track</a>
                                        </td>
                                    </tr>
                                </c:forEach>
                            </tbody>
                        </table>
                    </div>
                </c:otherwise>
            </c:choose>
        </div>
    </main>

    <jsp:include page="/WEB-INF/includes/footer.jsp"/>
</body>
</html>
