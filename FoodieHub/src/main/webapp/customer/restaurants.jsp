<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:if test="${empty restaurants and empty searchQuery and empty errorMessage}">
    <c:redirect url="/restaurants"/>
</c:if>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Restaurants — FoodieHub</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="${pageContext.request.contextPath}/css/style.css" rel="stylesheet">
</head>
<body>
    <jsp:include page="/WEB-INF/includes/navbar.jsp"/>

    <main class="container py-4">
        <div class="d-flex flex-column flex-md-row justify-content-between align-items-md-center gap-3 mb-4">
            <div>
                <h1 class="fw-bold mb-1">Explore Restaurants</h1>
                <p class="text-muted mb-0">Order fresh food from top-rated kitchens near you</p>
            </div>

            <form action="${pageContext.request.contextPath}/restaurants" method="get" class="d-flex gap-2" style="min-width: 300px;">
                <input type="text" name="q" class="form-control" placeholder="Search restaurant or cuisine..."
                       value="<c:out value='${searchQuery}'/>">
                <button type="submit" class="btn btn-foodie px-4">Search</button>
                <c:if test="${not empty searchQuery}">
                    <a href="${pageContext.request.contextPath}/restaurants" class="btn btn-outline-secondary">Clear</a>
                </c:if>
            </form>
        </div>

        <!-- Quick Category Browse -->
        <c:if test="${not empty categories}">
            <div class="d-flex flex-wrap gap-2 mb-4">
                <a href="${pageContext.request.contextPath}/foods" class="btn btn-sm btn-outline-dark rounded-pill px-3">
                    All Dishes
                </a>
                <c:forEach var="cat" items="${categories}">
                    <a href="${pageContext.request.contextPath}/foods?categoryId=${cat.categoryId}"
                       class="btn btn-sm btn-outline-foodie rounded-pill px-3">
                        <c:out value="${cat.name}"/>
                    </a>
                </c:forEach>
            </div>
        </c:if>

        <c:if test="${not empty errorMessage}">
            <div class="alert alert-danger"><c:out value="${errorMessage}"/></div>
        </c:if>

        <c:choose>
            <c:when test="${empty restaurants}">
                <div class="card card-foodie p-5 text-center">
                    <h4 class="fw-bold">No restaurants found</h4>
                    <p class="text-muted mb-3">Try a different search keyword or browse all available dishes.</p>
                    <div>
                        <a href="${pageContext.request.contextPath}/restaurants" class="btn btn-foodie">View All Restaurants</a>
                    </div>
                </div>
            </c:when>
            <c:otherwise>
                <div class="row g-4">
                    <c:forEach var="r" items="${restaurants}">
                        <div class="col-md-6 col-lg-4">
                            <div class="card card-foodie card-foodie-hover h-100">
                                <img src="<c:out value='${r.imageUrl}'/>"
                                     class="card-img-food w-100"
                                     alt="<c:out value='${r.name}'/>">
                                <div class="card-body d-flex flex-column">
                                    <div class="d-flex justify-content-between align-items-start mb-1">
                                        <h5 class="card-title fw-bold mb-0"><c:out value="${r.name}"/></h5>
                                        <span class="badge bg-success ms-2">&#9733; ${r.rating}</span>
                                    </div>
                                    <p class="small fw-semibold mb-2 text-foodie">
                                        <c:out value="${r.cuisineType}"/>
                                    </p>
                                    <p class="card-text text-muted small flex-grow-1">
                                        <c:out value="${r.description}"/>
                                    </p>
                                    <div class="small text-secondary mb-3">
                                        <div><strong>Hours:</strong> <c:out value="${r.openingHours}"/></div>
                                        <div><strong>Address:</strong> <c:out value="${r.address}"/></div>
                                    </div>
                                    <a href="${pageContext.request.contextPath}/foods?restaurantId=${r.restaurantId}"
                                       class="btn btn-foodie w-100">
                                        View Menu
                                    </a>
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
