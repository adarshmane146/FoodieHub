<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:if test="${empty adminLoaded}">
    <c:redirect url="/admin?section=dashboard"/>
</c:if>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>System Admin Dashboard — FoodieHub</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="${pageContext.request.contextPath}/css/style.css" rel="stylesheet">
</head>
<body>
    <jsp:include page="/WEB-INF/includes/navbar.jsp"/>

    <main class="container py-4">
        <div class="d-flex flex-column flex-md-row justify-content-between align-items-md-center gap-3 mb-4">
            <div>
                <span class="badge bg-dark mb-2">System Admin Portal</span>
                <h1 class="fw-bold mb-1">Platform Overview</h1>
                <p class="text-muted mb-0">Monitor customers, restaurants, orders, and revenue</p>
            </div>
            <div class="d-flex flex-wrap gap-2">
                <a href="${pageContext.request.contextPath}/admin?section=users" class="btn btn-outline-dark">Manage Users</a>
                <a href="${pageContext.request.contextPath}/admin?section=restaurants" class="btn btn-foodie">Manage Restaurants</a>
                <a href="${pageContext.request.contextPath}/admin?section=orders" class="btn btn-outline-foodie">All Orders</a>
            </div>
        </div>

        <c:if test="${not empty errorMessage}">
            <div class="alert alert-danger"><c:out value="${errorMessage}"/></div>
        </c:if>

        <!-- Platform KPI Cards -->
        <div class="row g-3 mb-4">
            <div class="col-sm-6 col-lg-3">
                <div class="card card-foodie stat-card p-3">
                    <div class="text-muted small">Registered Customers</div>
                    <div class="fs-3 fw-bold">${totalCustomers}</div>
                </div>
            </div>
            <div class="col-sm-6 col-lg-3">
                <div class="card card-foodie stat-card p-3">
                    <div class="text-muted small">Restaurants (Active / Total)</div>
                    <div class="fs-3 fw-bold">${activeRestaurants} / ${totalRestaurants}</div>
                </div>
            </div>
            <div class="col-sm-6 col-lg-3">
                <div class="card card-foodie stat-card p-3">
                    <div class="text-muted small">Total Orders</div>
                    <div class="fs-3 fw-bold">${totalOrders}</div>
                </div>
            </div>
            <div class="col-sm-6 col-lg-3">
                <div class="card card-foodie stat-card p-3">
                    <div class="text-muted small">Platform Revenue</div>
                    <div class="fs-3 fw-bold">&#8377;<fmt:formatNumber value="${totalRevenue}" minFractionDigits="2"/></div>
                </div>
            </div>
        </div>

        <!-- Recent Platform Orders -->
        <div class="card card-foodie p-4">
            <div class="d-flex justify-content-between align-items-center mb-3">
                <h4 class="fw-bold mb-0">Recent Platform Activity</h4>
                <a href="${pageContext.request.contextPath}/admin?section=orders" class="text-decoration-none fw-semibold text-foodie">
                    View All Orders &rarr;
                </a>
            </div>
            <c:choose>
                <c:when test="${empty recentOrders}">
                    <p class="text-muted text-center my-3 mb-0">No orders placed yet.</p>
                </c:when>
                <c:otherwise>
                    <div class="table-responsive">
                        <table class="table align-middle mb-0">
                            <thead class="table-light">
                                <tr>
                                    <th>Order #</th>
                                    <th>Customer</th>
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
                                        <td><c:out value="${o.customerName}"/></td>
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
                                            <a href="${pageContext.request.contextPath}/orders?id=${o.orderId}" class="btn btn-sm btn-outline-foodie">Details</a>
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
