<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:if test="${empty menuLoaded}">
    <c:redirect url="/foods"/>
</c:if>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><c:out value="${empty restaurant ? 'All Food Menu' : restaurant.name}"/> — FoodieHub</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="${pageContext.request.contextPath}/css/style.css" rel="stylesheet">
</head>
<body>
    <jsp:include page="/WEB-INF/includes/navbar.jsp"/>

    <main class="container py-4">
        <!-- Restaurant Banner (when viewing a specific restaurant) -->
        <c:if test="${not empty restaurant}">
            <div class="card card-foodie mb-4 overflow-hidden">
                <div class="row g-0 align-items-center">
                    <div class="col-md-4">
                        <img src="<c:out value='${restaurant.imageUrl}'/>"
                             class="w-100 h-100" style="min-height: 200px; object-fit: cover;"
                             alt="<c:out value='${restaurant.name}'/>">
                    </div>
                    <div class="col-md-8 p-4">
                        <div class="d-flex justify-content-between align-items-start gap-2">
                            <h1 class="fw-bold mb-1"><c:out value="${restaurant.name}"/></h1>
                            <span class="badge bg-success fs-6">&#9733; ${restaurant.rating}</span>
                        </div>
                        <p class="fw-semibold mb-2 text-foodie"><c:out value="${restaurant.cuisineType}"/></p>
                        <p class="text-muted mb-2"><c:out value="${restaurant.description}"/></p>
                        <div class="small text-secondary">
                            <strong>Hours:</strong> <c:out value="${restaurant.openingHours}"/> &nbsp;|&nbsp;
                            <strong>Address:</strong> <c:out value="${restaurant.address}"/> &nbsp;|&nbsp;
                            <strong>Phone:</strong> <c:out value="${restaurant.phone}"/>
                        </div>
                    </div>
                </div>
            </div>
        </c:if>

        <c:if test="${empty restaurant}">
            <div class="mb-4">
                <h1 class="fw-bold mb-1">Explore Food Menu</h1>
                <p class="text-muted mb-0">Search dishes or filter by category across all active restaurants</p>
            </div>
        </c:if>

        <!-- Feedback Alerts -->
        <c:if test="${param.cart == 'added'}">
            <div class="alert alert-success alert-dismissible fade show auto-hide" role="alert">
                Item added to your cart!
                <a href="${pageContext.request.contextPath}/cart" class="alert-link ms-2">View Cart</a>
                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
            </div>
        </c:if>
        <c:if test="${param.cart == 'conflict'}">
            <div class="alert alert-warning d-flex flex-column flex-md-row justify-content-between align-items-md-center gap-2" role="alert">
                <div>
                    Your cart currently contains items from another restaurant. Replace your cart to add this item?
                </div>
                <form action="${pageContext.request.contextPath}/cart" method="post" class="d-flex gap-2">
                    <input type="hidden" name="action" value="add">
                    <input type="hidden" name="foodId" value="${param.foodId}">
                    <input type="hidden" name="quantity" value="1">
                    <input type="hidden" name="replace" value="true">
                    <input type="hidden" name="redirect" value="/foods?restaurantId=${selectedRestaurantId}&categoryId=${selectedCategoryId}">
                    <button type="submit" class="btn btn-sm btn-foodie">Clear &amp; Add Item</button>
                    <a href="${pageContext.request.contextPath}/cart" class="btn btn-sm btn-outline-dark">Keep Current Cart</a>
                </form>
            </div>
        </c:if>
        <c:if test="${param.cart == 'unavailable'}">
            <div class="alert alert-danger">Sorry, that item is currently unavailable.</div>
        </c:if>
        <c:if test="${not empty errorMessage}">
            <div class="alert alert-danger"><c:out value="${errorMessage}"/></div>
        </c:if>

        <!-- Search & Category Filter Form -->
        <div class="card card-foodie p-3 mb-4">
            <form action="${pageContext.request.contextPath}/foods" method="get" class="row g-2 align-items-center">
                <c:if test="${selectedRestaurantId > 0}">
                    <input type="hidden" name="restaurantId" value="${selectedRestaurantId}">
                </c:if>
                <div class="col-md-5">
                    <input type="text" name="q" class="form-control" placeholder="Search food item..."
                           value="<c:out value='${searchQuery}'/>">
                </div>
                <div class="col-md-4">
                    <select name="categoryId" class="form-select">
                        <option value="0">All Categories</option>
                        <c:forEach var="cat" items="${categories}">
                            <option value="${cat.categoryId}" ${selectedCategoryId == cat.categoryId ? 'selected' : ''}>
                                <c:out value="${cat.name}"/>
                            </option>
                        </c:forEach>
                    </select>
                </div>
                <div class="col-md-3 d-flex gap-2">
                    <button type="submit" class="btn btn-foodie flex-grow-1">Filter</button>
                    <a href="${pageContext.request.contextPath}/foods${selectedRestaurantId > 0 ? '?restaurantId=' : ''}${selectedRestaurantId > 0 ? selectedRestaurantId : ''}"
                       class="btn btn-outline-secondary">Reset</a>
                </div>
            </form>
        </div>

        <!-- Food Items Grid -->
        <c:choose>
            <c:when test="${empty foodItems}">
                <div class="card card-foodie p-5 text-center">
                    <h4 class="fw-bold">No dishes matched your filter</h4>
                    <p class="text-muted mb-3">Try clearing your search or choosing another category.</p>
                    <div>
                        <a href="${pageContext.request.contextPath}/restaurants" class="btn btn-foodie">Browse Restaurants</a>
                    </div>
                </div>
            </c:when>
            <c:otherwise>
                <div class="row g-4">
                    <c:forEach var="item" items="${foodItems}">
                        <div class="col-md-6 col-lg-4">
                            <div class="card card-foodie card-foodie-hover h-100">
                                <img src="<c:out value='${item.imageUrl}'/>" class="card-img-food w-100" alt="<c:out value='${item.name}'/>">
                                <div class="card-body d-flex flex-column">
                                    <div class="d-flex justify-content-between align-items-center mb-2">
                                        <span class="badge ${item.veg ? 'badge-veg' : 'badge-nonveg'}">
                                            ${item.veg ? 'VEG' : 'NON-VEG'}
                                        </span>
                                        <span class="badge bg-light text-dark border">
                                            <c:out value="${item.categoryName}"/>
                                        </span>
                                    </div>
                                    <h5 class="fw-bold mb-1"><c:out value="${item.name}"/></h5>
                                    <c:if test="${empty restaurant}">
                                        <div class="small fw-semibold mb-1 text-foodie">
                                            <c:out value="${item.restaurantName}"/>
                                        </div>
                                    </c:if>
                                    <p class="text-muted small flex-grow-1"><c:out value="${item.description}"/></p>

                                    <div class="d-flex justify-content-between align-items-center mt-2">
                                        <span class="fs-5 fw-bold text-dark">
                                            &#8377;<fmt:formatNumber value="${item.price}" minFractionDigits="2"/>
                                        </span>

                                        <c:choose>
                                            <c:when test="${sessionScope.userRole == 'CUSTOMER'}">
                                                <form action="${pageContext.request.contextPath}/cart" method="post" class="m-0">
                                                    <input type="hidden" name="action" value="add">
                                                    <input type="hidden" name="foodId" value="${item.foodId}">
                                                    <input type="hidden" name="quantity" value="1">
                                                    <input type="hidden" name="redirect" value="/foods?restaurantId=${selectedRestaurantId}&categoryId=${selectedCategoryId}">
                                                    <button type="submit" class="btn btn-foodie btn-sm px-3">+ Add to Cart</button>
                                                </form>
                                            </c:when>
                                            <c:when test="${empty sessionScope.user}">
                                                <a href="${pageContext.request.contextPath}/login?auth=required"
                                                   class="btn btn-outline-foodie btn-sm px-3">Login to Order</a>
                                            </c:when>
                                        </c:choose>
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
