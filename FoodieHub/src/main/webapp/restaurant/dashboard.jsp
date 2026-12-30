<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:if test="${empty dashboardLoaded}">
    <c:redirect url="/restaurants?view=owner-dashboard"/>
</c:if>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Restaurant Dashboard — FoodieHub</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="${pageContext.request.contextPath}/css/style.css" rel="stylesheet">
</head>
<body>
    <jsp:include page="/WEB-INF/includes/navbar.jsp"/>

    <main class="container py-4">
        <c:choose>
            <c:when test="${empty restaurant}">
                <div class="card card-foodie p-5 text-center">
                    <h3 class="fw-bold">No Restaurant Assigned Yet</h3>
                    <p class="text-muted mb-0">
                        Please contact the System Administrator to assign your restaurant account.
                    </p>
                </div>
            </c:when>
            <c:otherwise>
                <div class="d-flex flex-column flex-md-row justify-content-between align-items-md-center gap-3 mb-4">
                    <div>
                        <span class="badge bg-dark mb-2">Restaurant Admin Portal</span>
                        <h1 class="fw-bold mb-1"><c:out value="${restaurant.name}"/></h1>
                        <p class="text-muted mb-0">
                            <c:out value="${restaurant.cuisineType}"/> &bull; <c:out value="${restaurant.openingHours}"/>
                            <c:choose>
                                <c:when test="${restaurant.active}">
                                    <span class="badge bg-success ms-2">Active</span>
                                </c:when>
                                <c:otherwise>
                                    <span class="badge bg-danger ms-2">Deactivated</span>
                                </c:otherwise>
                            </c:choose>
                        </p>
                    </div>
                    <div class="d-flex flex-wrap gap-2">
                        <a href="${pageContext.request.contextPath}/foods?action=new" class="btn btn-foodie">+ Add Food Item</a>
                        <a href="${pageContext.request.contextPath}/foods?action=manage" class="btn btn-outline-dark">Manage Menu</a>
                        <a href="${pageContext.request.contextPath}/orders?view=restaurant" class="btn btn-outline-foodie">Incoming Orders</a>
                    </div>
                </div>

                <!-- KPI Cards -->
                <div class="row g-3 mb-4">
                    <div class="col-sm-6 col-lg-3">
                        <div class="card card-foodie stat-card p-3">
                            <div class="text-muted small">Menu Items</div>
                            <div class="fs-3 fw-bold">${menuCount}</div>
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
                            <div class="text-muted small">Active Orders</div>
                            <div class="fs-3 fw-bold">${activeOrders}</div>
                        </div>
                    </div>
                    <div class="col-sm-6 col-lg-3">
                        <div class="card card-foodie stat-card p-3">
                            <div class="text-muted small">Total Revenue</div>
                            <div class="fs-3 fw-bold">&#8377;<fmt:formatNumber value="${revenue}" minFractionDigits="2"/></div>
                        </div>
                    </div>
                </div>

                <!-- Recent Incoming Orders -->
                <div class="card card-foodie p-4">
                    <div class="d-flex justify-content-between align-items-center mb-3">
                        <h4 class="fw-bold mb-0">Recent Orders</h4>
                        <a href="${pageContext.request.contextPath}/orders?view=restaurant" class="text-decoration-none fw-semibold text-foodie">
                            Manage All Orders &rarr;
                        </a>
                    </div>
                    <c:choose>
                        <c:when test="${empty recentOrders}">
                            <p class="text-muted text-center my-3 mb-0">No orders received yet.</p>
                        </c:when>
                        <c:otherwise>
                            <div class="table-responsive">
                                <table class="table align-middle mb-0">
                                    <thead class="table-light">
                                        <tr>
                                            <th>Order #</th>
                                            <th>Customer</th>
                                            <th>Amount</th>
                                            <th>Status</th>
                                            <th>Time</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <c:forEach var="o" items="${recentOrders}">
                                            <tr>
                                                <td class="fw-semibold">#${o.orderId}</td>
                                                <td><c:out value="${o.customerName}"/></td>
                                                <td class="fw-semibold">&#8377;<fmt:formatNumber value="${o.totalAmount}" minFractionDigits="2"/></td>
                                                <td>
                                                    <span class="badge rounded-pill px-3 py-2 status-badge-${o.status}">
                                                        <c:out value="${o.displayStatus}"/>
                                                    </span>
                                                </td>
                                                <td class="small text-muted">
                                                    <fmt:formatDate value="${o.orderedAt}" pattern="dd MMM yyyy, hh:mm a"/>
                                                </td>
                                            </tr>
                                        </c:forEach>
                                    </tbody>
                                </table>
                            </div>
                        </c:otherwise>
                    </c:choose>
                </div>
            </c:otherwise>
        </c:choose>
    </main>

    <jsp:include page="/WEB-INF/includes/footer.jsp"/>
</body>
</html>
