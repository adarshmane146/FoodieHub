<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:if test="${empty adminLoaded}">
    <c:redirect url="/admin?section=orders"/>
</c:if>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>All Orders — FoodieHub Admin</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="${pageContext.request.contextPath}/css/style.css" rel="stylesheet">
</head>
<body>
    <jsp:include page="/WEB-INF/includes/navbar.jsp"/>

    <main class="container py-4">
        <div class="d-flex justify-content-between align-items-center mb-4">
            <div>
                <h1 class="fw-bold mb-1">All Platform Orders</h1>
                <p class="text-muted mb-0">Complete order log across every restaurant on FoodieHub</p>
            </div>
            <a href="${pageContext.request.contextPath}/admin?section=dashboard" class="btn btn-outline-dark">Back to Dashboard</a>
        </div>

        <div class="card card-foodie p-3">
            <c:choose>
                <c:when test="${empty orders}">
                    <p class="text-muted text-center my-4 mb-0">No orders have been placed yet.</p>
                </c:when>
                <c:otherwise>
                    <div class="table-responsive">
                        <table class="table align-middle mb-0">
                            <thead class="table-light">
                                <tr>
                                    <th>Order #</th>
                                    <th>Customer</th>
                                    <th>Restaurant</th>
                                    <th>Payment</th>
                                    <th>Total</th>
                                    <th>Status</th>
                                    <th>Placed At</th>
                                    <th></th>
                                </tr>
                            </thead>
                            <tbody>
                                <c:forEach var="o" items="${orders}">
                                    <tr>
                                        <td class="fw-semibold">#${o.orderId}</td>
                                        <td>
                                            <div><c:out value="${o.customerName}"/></div>
                                            <div class="small text-muted"><c:out value="${o.customerEmail}"/></div>
                                        </td>
                                        <td><c:out value="${o.restaurantName}"/></td>
                                        <td class="small"><c:out value="${o.paymentMethod}"/> (${o.paymentStatus})</td>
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
                                               class="btn btn-sm btn-outline-foodie">View</a>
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
