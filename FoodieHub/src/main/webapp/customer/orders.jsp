<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:if test="${empty ordersLoaded}">
    <c:redirect url="/orders"/>
</c:if>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>My Orders — FoodieHub</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="${pageContext.request.contextPath}/css/style.css" rel="stylesheet">
</head>
<body>
    <jsp:include page="/WEB-INF/includes/navbar.jsp"/>

    <main class="container py-4">
        <div class="d-flex justify-content-between align-items-center mb-4">
            <div>
                <h1 class="fw-bold mb-1">My Orders</h1>
                <p class="text-muted mb-0">Track active deliveries and review past receipts</p>
            </div>
            <a href="${pageContext.request.contextPath}/restaurants" class="btn btn-foodie">Order Again</a>
        </div>

        <c:if test="${param.error == 'notfound'}">
            <div class="alert alert-warning">The requested order could not be found.</div>
        </c:if>

        <c:choose>
            <c:when test="${empty orders}">
                <div class="card card-foodie p-5 text-center">
                    <h4 class="fw-bold">You haven't placed any orders yet</h4>
                    <p class="text-muted mb-4">Browse our restaurants and enjoy your first meal!</p>
                    <div>
                        <a href="${pageContext.request.contextPath}/restaurants" class="btn btn-foodie px-4">Browse Restaurants</a>
                    </div>
                </div>
            </c:when>
            <c:otherwise>
                <div class="d-flex flex-column gap-3">
                    <c:forEach var="o" items="${orders}">
                        <div class="card card-foodie p-4">
                            <div class="d-flex flex-column flex-md-row justify-content-between align-items-md-center gap-2 mb-3">
                                <div>
                                    <span class="fw-bold fs-5">Order #${o.orderId}</span>
                                    <span class="text-muted mx-2">&bull;</span>
                                    <span class="fw-semibold text-foodie"><c:out value="${o.restaurantName}"/></span>
                                    <div class="small text-muted">
                                        Placed on <fmt:formatDate value="${o.orderedAt}" pattern="dd MMM yyyy, hh:mm a"/>
                                    </div>
                                </div>
                                <div class="d-flex align-items-center gap-3">
                                    <span class="badge rounded-pill px-3 py-2 status-badge-${o.status}">
                                        <c:out value="${o.displayStatus}"/>
                                    </span>
                                    <span class="fs-5 fw-bold">&#8377;<fmt:formatNumber value="${o.totalAmount}" minFractionDigits="2"/></span>
                                </div>
                            </div>

                            <div class="small text-muted mb-3">
                                <c:forEach var="item" items="${o.items}" varStatus="loop">
                                    <c:out value="${item.itemName}"/> &times; ${item.quantity}<c:if test="${!loop.last}">, </c:if>
                                </c:forEach>
                            </div>

                            <div class="d-flex justify-content-between align-items-center">
                                <span class="small text-secondary">
                                    Payment: <strong><c:out value="${o.paymentMethod}"/></strong> (${o.paymentStatus})
                                </span>
                                <a href="${pageContext.request.contextPath}/orders?id=${o.orderId}"
                                   class="btn btn-sm btn-outline-foodie px-3">View &amp; Track Order</a>
                            </div>
                        </div>
                    </c:forEach>
                </div>
            </c:otherwise>
        </c:choose>
    </main>

    <jsp:include page="/WEB-INF/includes/footer.jsp"/>
</body>
</html>
