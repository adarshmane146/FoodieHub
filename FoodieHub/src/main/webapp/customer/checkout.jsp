<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:if test="${empty checkoutLoaded}">
    <c:redirect url="/checkout"/>
</c:if>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Checkout — FoodieHub</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="${pageContext.request.contextPath}/css/style.css" rel="stylesheet">
</head>
<body>
    <jsp:include page="/WEB-INF/includes/navbar.jsp"/>

    <main class="container py-4">
        <div class="d-flex justify-content-between align-items-center mb-4">
            <h1 class="fw-bold mb-0">Checkout</h1>
            <a href="${pageContext.request.contextPath}/cart" class="btn btn-outline-secondary">Back to Cart</a>
        </div>

        <c:if test="${not empty errorMessage}">
            <div class="alert alert-danger"><c:out value="${errorMessage}"/></div>
        </c:if>

        <div class="row g-4">
            <div class="col-lg-7">
                <div class="card card-foodie p-4">
                    <h4 class="fw-bold mb-3">Delivery Details</h4>
                    <form action="${pageContext.request.contextPath}/checkout" method="post">
                        <div class="mb-3">
                            <label for="deliveryAddress" class="form-label fw-semibold">Delivery Address *</label>
                            <textarea class="form-control" id="deliveryAddress" name="deliveryAddress" rows="3"
                                      required minlength="8"
                                      placeholder="Flat/House No., Street, Landmark, City, PIN"><c:out value="${defaultAddress}"/></textarea>
                        </div>

                        <div class="mb-3">
                            <label class="form-label fw-semibold">Payment Method *</label>
                            <div class="d-flex flex-column gap-2">
                                <div class="form-check border rounded p-3">
                                    <input class="form-check-input" type="radio" name="paymentMethod" id="payCOD" value="COD" checked>
                                    <label class="form-check-label fw-semibold" for="payCOD">Cash on Delivery (COD)</label>
                                    <div class="small text-muted">Pay when your food arrives.</div>
                                </div>
                                <div class="form-check border rounded p-3">
                                    <input class="form-check-input" type="radio" name="paymentMethod" id="payUPI" value="UPI">
                                    <label class="form-check-label fw-semibold" for="payUPI">UPI (Demo Payment)</label>
                                    <div class="small text-muted">Instant simulated confirmation for project demo.</div>
                                </div>
                                <div class="form-check border rounded p-3">
                                    <input class="form-check-input" type="radio" name="paymentMethod" id="payCard" value="CARD">
                                    <label class="form-check-label fw-semibold" for="payCard">Credit / Debit Card (Demo Payment)</label>
                                    <div class="small text-muted">Simulated payment status marked Paid on order placement.</div>
                                </div>
                            </div>
                        </div>

                        <div class="mb-4">
                            <label for="specialInstructions" class="form-label fw-semibold">Special Instructions (optional)</label>
                            <textarea class="form-control" id="specialInstructions" name="specialInstructions" rows="2"
                                      placeholder="e.g., Less spicy, call on arrival, leave at gate"></textarea>
                        </div>

                        <button type="submit" class="btn btn-foodie btn-lg w-100">
                            Place Order &bull; &#8377;<fmt:formatNumber value="${totalAmount}" minFractionDigits="2"/>
                        </button>
                    </form>
                </div>
            </div>

            <div class="col-lg-5">
                <div class="card card-foodie p-4">
                    <h5 class="fw-bold mb-1">Order Summary</h5>
                    <p class="small fw-semibold mb-3 text-foodie"><c:out value="${cart.restaurantName}"/></p>

                    <div class="mb-3">
                        <c:forEach var="item" items="${cart.items}">
                            <div class="d-flex justify-content-between small py-2 border-bottom">
                                <span><c:out value="${item.foodName}"/> &times; ${item.quantity}</span>
                                <span class="fw-semibold">&#8377;<fmt:formatNumber value="${item.lineTotal}" minFractionDigits="2"/></span>
                            </div>
                        </c:forEach>
                    </div>

                    <div class="d-flex justify-content-between mb-2">
                        <span class="text-muted">Subtotal</span>
                        <span>&#8377;<fmt:formatNumber value="${subtotal}" minFractionDigits="2"/></span>
                    </div>
                    <div class="d-flex justify-content-between mb-3">
                        <span class="text-muted">Delivery Fee</span>
                        <span>&#8377;<fmt:formatNumber value="${deliveryFee}" minFractionDigits="2"/></span>
                    </div>
                    <hr>
                    <div class="d-flex justify-content-between fs-5 fw-bold">
                        <span>Total Payable</span>
                        <span class="text-foodie">&#8377;<fmt:formatNumber value="${totalAmount}" minFractionDigits="2"/></span>
                    </div>
                </div>
            </div>
        </div>
    </main>

    <jsp:include page="/WEB-INF/includes/footer.jsp"/>
</body>
</html>
