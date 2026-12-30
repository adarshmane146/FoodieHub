<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:if test="${empty ordersLoaded}">
    <c:redirect url="/orders?view=restaurant"/>
</c:if>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Manage Orders — FoodieHub</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="${pageContext.request.contextPath}/css/style.css" rel="stylesheet">
</head>
<body>
    <jsp:include page="/WEB-INF/includes/navbar.jsp"/>

    <main class="container py-4">
        <div class="d-flex justify-content-between align-items-center mb-4">
            <div>
                <h1 class="fw-bold mb-1">Incoming Orders</h1>
                <p class="text-muted mb-0"><c:out value="${restaurant.name}"/></p>
            </div>
            <a href="${pageContext.request.contextPath}/restaurants?view=owner-dashboard" class="btn btn-outline-dark">Back to Dashboard</a>
        </div>

        <c:if test="${param.msg == 'updated'}">
            <div class="alert alert-success alert-dismissible fade show auto-hide">Order status updated successfully.<button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
        </c:if>
        <c:if test="${param.error == 'forbidden'}">
            <div class="alert alert-danger">You can only update orders belonging to your own restaurant.</div>
        </c:if>
        <c:if test="${param.error == 'status'}">
            <div class="alert alert-danger">Invalid order status selected.</div>
        </c:if>

        <c:choose>
            <c:when test="${empty orders}">
                <div class="card card-foodie p-5 text-center">
                    <h4 class="fw-bold">No orders yet</h4>
                    <p class="text-muted mb-0">Customer orders placed for your restaurant will appear here.</p>
                </div>
            </c:when>
            <c:otherwise>
                <div class="d-flex flex-column gap-3">
                    <c:forEach var="o" items="${orders}">
                        <div class="card card-foodie p-4">
                            <div class="row g-3 align-items-center">
                                <div class="col-lg-5">
                                    <div class="d-flex align-items-center gap-2 mb-1">
                                        <span class="fw-bold fs-5">#${o.orderId}</span>
                                        <span class="badge rounded-pill px-3 py-2 status-badge-${o.status}">
                                            <c:out value="${o.displayStatus}"/>
                                        </span>
                                    </div>
                                    <div class="small"><strong>Customer:</strong> <c:out value="${o.customerName}"/> (<c:out value="${o.customerPhone}"/>)</div>
                                    <div class="small text-muted"><strong>Address:</strong> <c:out value="${o.deliveryAddress}"/></div>
                                    <div class="small text-muted">
                                        <fmt:formatDate value="${o.orderedAt}" pattern="dd MMM yyyy, hh:mm a"/>
                                    </div>
                                </div>

                                <div class="col-lg-3">
                                    <div class="small fw-semibold mb-1">Items:</div>
                                    <div class="small text-muted">
                                        <c:forEach var="item" items="${o.items}" varStatus="loop">
                                            <c:out value="${item.itemName}"/> &times; ${item.quantity}<c:if test="${!loop.last}">, </c:if>
                                        </c:forEach>
                                    </div>
                                    <div class="fw-bold mt-1 text-foodie">
                                        &#8377;<fmt:formatNumber value="${o.totalAmount}" minFractionDigits="2"/>
                                        <span class="text-muted small fw-normal">(${o.paymentMethod})</span>
                                    </div>
                                </div>

                                <div class="col-lg-4">
                                    <form action="${pageContext.request.contextPath}/orders" method="post" class="d-flex gap-2 mb-2">
                                        <input type="hidden" name="orderId" value="${o.orderId}">
                                        <select name="status" class="form-select form-select-sm">
                                            <c:forEach var="entry" items="${statusLabels}">
                                                <option value="${entry.key}" ${o.status == entry.key ? 'selected' : ''}>
                                                    <c:out value="${entry.value}"/>
                                                </option>
                                            </c:forEach>
                                        </select>
                                        <button type="submit" class="btn btn-sm btn-foodie px-3">Update</button>
                                    </form>
                                    <div class="text-end">
                                        <a href="${pageContext.request.contextPath}/orders?id=${o.orderId}" class="small text-decoration-none">
                                            View Receipt &rarr;
                                        </a>
                                    </div>
                                </div>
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
