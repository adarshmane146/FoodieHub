<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:if test="${empty cartLoaded}">
    <c:redirect url="/cart"/>
</c:if>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Your Cart — FoodieHub</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="${pageContext.request.contextPath}/css/style.css" rel="stylesheet">
</head>
<body>
    <jsp:include page="/WEB-INF/includes/navbar.jsp"/>

    <main class="container py-4">
        <div class="d-flex justify-content-between align-items-center mb-4">
            <div>
                <h1 class="fw-bold mb-1">Your Shopping Cart</h1>
                <c:if test="${not empty cart.restaurantName}">
                    <p class="text-muted mb-0">Ordering from <strong class="text-foodie"><c:out value="${cart.restaurantName}"/></strong></p>
                </c:if>
            </div>
            <a href="${pageContext.request.contextPath}/restaurants" class="btn btn-outline-dark">Continue Browsing</a>
        </div>

        <c:if test="${param.msg == 'updated'}">
            <div class="alert alert-success alert-dismissible fade show auto-hide">Cart quantity updated.<button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
        </c:if>
        <c:if test="${param.msg == 'removed'}">
            <div class="alert alert-info alert-dismissible fade show auto-hide">Item removed from cart.<button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
        </c:if>
        <c:if test="${param.msg == 'cleared'}">
            <div class="alert alert-info alert-dismissible fade show auto-hide">Your cart has been cleared.<button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
        </c:if>
        <c:if test="${not empty errorMessage}">
            <div class="alert alert-danger"><c:out value="${errorMessage}"/></div>
        </c:if>

        <c:choose>
            <c:when test="${empty cart.items}">
                <div class="card card-foodie p-5 text-center">
                    <h4 class="fw-bold">Your cart is empty</h4>
                    <p class="text-muted mb-4">Add delicious dishes from your favorite restaurant to get started.</p>
                    <div>
                        <a href="${pageContext.request.contextPath}/restaurants" class="btn btn-foodie btn-lg px-4">Explore Restaurants</a>
                    </div>
                </div>
            </c:when>
            <c:otherwise>
                <div class="row g-4">
                    <div class="col-lg-8">
                        <div class="card card-foodie p-3">
                            <c:forEach var="item" items="${cart.items}">
                                <div class="d-flex flex-column flex-sm-row align-items-sm-center justify-content-between gap-3 py-3 border-bottom">
                                    <div class="d-flex align-items-center gap-3">
                                        <img src="<c:out value='${item.imageUrl}'/>" alt=""
                                             style="width: 72px; height: 56px; object-fit: cover; border-radius: 10px;">
                                        <div>
                                            <div class="fw-bold">
                                                <c:out value="${item.foodName}"/>
                                                <span class="badge ms-1 ${item.veg ? 'badge-veg' : 'badge-nonveg'}" style="font-size: 0.65rem;">
                                                    ${item.veg ? 'VEG' : 'NON-VEG'}
                                                </span>
                                            </div>
                                            <div class="text-muted small">
                                                &#8377;<fmt:formatNumber value="${item.unitPrice}" minFractionDigits="2"/> each
                                            </div>
                                            <c:if test="${!item.available}">
                                                <span class="badge bg-danger mt-1">Currently Unavailable — Please Remove</span>
                                            </c:if>
                                        </div>
                                    </div>

                                    <div class="d-flex align-items-center gap-3">
                                        <!-- Quantity Controls -->
                                        <div class="d-flex align-items-center gap-1">
                                            <form action="${pageContext.request.contextPath}/cart" method="post" class="m-0">
                                                <input type="hidden" name="action" value="update">
                                                <input type="hidden" name="cartItemId" value="${item.cartItemId}">
                                                <input type="hidden" name="quantity" value="${item.quantity - 1}">
                                                <button type="submit" class="btn btn-sm btn-outline-dark px-2">&minus;</button>
                                            </form>
                                            <span class="px-2 fw-bold">${item.quantity}</span>
                                            <form action="${pageContext.request.contextPath}/cart" method="post" class="m-0">
                                                <input type="hidden" name="action" value="update">
                                                <input type="hidden" name="cartItemId" value="${item.cartItemId}">
                                                <input type="hidden" name="quantity" value="${item.quantity + 1}">
                                                <button type="submit" class="btn btn-sm btn-outline-dark px-2">+</button>
                                            </form>
                                        </div>

                                        <div class="fw-bold text-end" style="min-width: 85px;">
                                            &#8377;<fmt:formatNumber value="${item.lineTotal}" minFractionDigits="2"/>
                                        </div>

                                        <form action="${pageContext.request.contextPath}/cart" method="post" class="m-0">
                                            <input type="hidden" name="action" value="remove">
                                            <input type="hidden" name="cartItemId" value="${item.cartItemId}">
                                            <button type="submit" class="btn btn-sm btn-outline-danger">Remove</button>
                                        </form>
                                    </div>
                                </div>
                            </c:forEach>

                            <div class="d-flex justify-content-end pt-3">
                                <form action="${pageContext.request.contextPath}/cart" method="post"
                                      onsubmit="return confirmAction('Clear all items from your cart?');">
                                    <input type="hidden" name="action" value="clear">
                                    <button type="submit" class="btn btn-sm btn-outline-secondary">Clear Cart</button>
                                </form>
                            </div>
                        </div>
                    </div>

                    <div class="col-lg-4">
                        <div class="card card-foodie p-4">
                            <h5 class="fw-bold mb-3">Bill Summary</h5>
                            <div class="d-flex justify-content-between mb-2">
                                <span class="text-muted">Subtotal (${cart.totalItems} items)</span>
                                <span class="fw-semibold">&#8377;<fmt:formatNumber value="${subtotal}" minFractionDigits="2"/></span>
                            </div>
                            <div class="d-flex justify-content-between mb-3">
                                <span class="text-muted">Delivery Fee</span>
                                <span class="fw-semibold">&#8377;<fmt:formatNumber value="${deliveryFee}" minFractionDigits="2"/></span>
                            </div>
                            <hr>
                            <div class="d-flex justify-content-between fs-5 fw-bold mb-4">
                                <span>Total</span>
                                <span class="text-foodie">&#8377;<fmt:formatNumber value="${totalAmount}" minFractionDigits="2"/></span>
                            </div>
                            <a href="${pageContext.request.contextPath}/checkout" class="btn btn-foodie btn-lg w-100">
                                Proceed to Checkout
                            </a>
                            <div class="text-muted small text-center mt-2">
                                Final prices are re-verified on our server before ordering.
                            </div>
                        </div>
                    </div>
                </div>
            </c:otherwise>
        </c:choose>
    </main>

    <jsp:include page="/WEB-INF/includes/footer.jsp"/>
</body>
</html>
