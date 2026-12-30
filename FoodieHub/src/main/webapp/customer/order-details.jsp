<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:if test="${empty orderDetailsLoaded}">
    <c:redirect url="/orders"/>
</c:if>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Order #${order.orderId} — FoodieHub</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="${pageContext.request.contextPath}/css/style.css" rel="stylesheet">
</head>
<body>
    <jsp:include page="/WEB-INF/includes/navbar.jsp"/>

    <main class="container py-4">
        <c:if test="${param.placed == 'true'}">
            <div class="alert alert-success p-3 mb-4">
                <h5 class="fw-bold mb-1">Order Confirmed! Thank you for ordering with FoodieHub.</h5>
                <div class="small">Your order <strong>#${order.orderId}</strong> has been sent to <strong><c:out value="${order.restaurantName}"/></strong>.</div>
            </div>
        </c:if>

        <div class="d-flex flex-column flex-md-row justify-content-between align-items-md-center gap-2 mb-4">
            <div>
                <h1 class="fw-bold mb-1">Order #${order.orderId}</h1>
                <p class="text-muted mb-0">
                    <c:out value="${order.restaurantName}"/> &bull;
                    <fmt:formatDate value="${order.orderedAt}" pattern="dd MMM yyyy, hh:mm a"/>
                </p>
            </div>
            <div class="d-flex align-items-center gap-2">
                <span class="badge rounded-pill px-3 py-2 fs-6 status-badge-${order.status}">
                    <c:out value="${order.displayStatus}"/>
                </span>
                <c:choose>
                    <c:when test="${sessionScope.userRole == 'RESTAURANT_ADMIN'}">
                        <a href="${pageContext.request.contextPath}/orders?view=restaurant" class="btn btn-outline-dark btn-sm">Back to Orders</a>
                    </c:when>
                    <c:when test="${sessionScope.userRole == 'SYSTEM_ADMIN'}">
                        <a href="${pageContext.request.contextPath}/admin?section=orders" class="btn btn-outline-dark btn-sm">Back to All Orders</a>
                    </c:when>
                    <c:otherwise>
                        <a href="${pageContext.request.contextPath}/orders" class="btn btn-outline-dark btn-sm">Back to My Orders</a>
                    </c:otherwise>
                </c:choose>
            </div>
        </div>

        <!-- Live Order Tracking Progress -->
        <div class="card card-foodie p-4 mb-4">
            <h5 class="fw-bold mb-3">Order Status Tracker</h5>
            <c:choose>
                <c:when test="${order.status == 'CANCELLED'}">
                    <div class="alert alert-danger mb-0">This order was cancelled.</div>
                </c:when>
                <c:otherwise>
                    <div class="row g-2 text-center small">
                        <c:forEach var="stepLabel" items="${trackingSteps}" varStatus="loop">
                            <div class="col-4 col-md-2">
                                <c:set var="active" value="${order.statusStep >= loop.count}"/>
                                <c:set var="isLastDone" value="${order.statusStep == 6 and loop.count == 6}"/>
                                <div class="p-2 rounded ${isLastDone ? 'bg-success text-white fw-semibold' : (active ? 'bg-foodie fw-semibold' : 'bg-light text-muted')}">
                                    <c:out value="${stepLabel}"/>
                                </div>
                            </div>
                        </c:forEach>
                    </div>
                </c:otherwise>
            </c:choose>
        </div>

        <div class="row g-4">
            <div class="col-lg-8">
                <div class="card card-foodie p-4">
                    <h5 class="fw-bold mb-3">Ordered Items</h5>
                    <div class="table-responsive">
                        <table class="table align-middle mb-0">
                            <thead class="table-light">
                                <tr>
                                    <th>Item</th>
                                    <th class="text-center">Qty</th>
                                    <th class="text-end">Unit Price</th>
                                    <th class="text-end">Line Total</th>
                                </tr>
                            </thead>
                            <tbody>
                                <c:forEach var="item" items="${order.items}">
                                    <tr>
                                        <td class="fw-semibold"><c:out value="${item.itemName}"/></td>
                                        <td class="text-center">${item.quantity}</td>
                                        <td class="text-end">&#8377;<fmt:formatNumber value="${item.unitPrice}" minFractionDigits="2"/></td>
                                        <td class="text-end fw-semibold">&#8377;<fmt:formatNumber value="${item.lineTotal}" minFractionDigits="2"/></td>
                                    </tr>
                                </c:forEach>
                            </tbody>
                        </table>
                    </div>
                </div>
            </div>

            <div class="col-lg-4">
                <div class="card card-foodie p-4 mb-3">
                    <h5 class="fw-bold mb-3">Payment Summary</h5>
                    <div class="d-flex justify-content-between mb-2">
                        <span class="text-muted">Subtotal</span>
                        <span>&#8377;<fmt:formatNumber value="${order.subtotal}" minFractionDigits="2"/></span>
                    </div>
                    <div class="d-flex justify-content-between mb-2">
                        <span class="text-muted">Delivery Fee</span>
                        <span>&#8377;<fmt:formatNumber value="${order.deliveryFee}" minFractionDigits="2"/></span>
                    </div>
                    <hr>
                    <div class="d-flex justify-content-between fs-5 fw-bold mb-3">
                        <span>Total</span>
                        <span class="text-foodie">&#8377;<fmt:formatNumber value="${order.totalAmount}" minFractionDigits="2"/></span>
                    </div>
                    <div class="small text-muted">
                        <strong>Method:</strong> <c:out value="${order.paymentMethod}"/> &nbsp;|&nbsp;
                        <strong>Status:</strong> <c:out value="${order.paymentStatus}"/>
                    </div>
                </div>

                <div class="card card-foodie p-4">
                    <h5 class="fw-bold mb-2">Delivery Info</h5>
                    <div class="small mb-2"><strong>Customer:</strong> <c:out value="${order.customerName}"/></div>
                    <div class="small mb-2"><strong>Address:</strong> <c:out value="${order.deliveryAddress}"/></div>
                    <c:if test="${not empty order.specialInstructions}">
                        <div class="small"><strong>Instructions:</strong> <c:out value="${order.specialInstructions}"/></div>
                    </c:if>
                </div>
            </div>
        </div>
    </main>

    <jsp:include page="/WEB-INF/includes/footer.jsp"/>
</body>
</html>
