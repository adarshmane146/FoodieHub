<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:if test="${empty menuManageLoaded}">
    <c:redirect url="/foods?action=manage"/>
</c:if>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Manage Menu — FoodieHub</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="${pageContext.request.contextPath}/css/style.css" rel="stylesheet">
</head>
<body>
    <jsp:include page="/WEB-INF/includes/navbar.jsp"/>

    <main class="container py-4">
        <div class="d-flex flex-column flex-md-row justify-content-between align-items-md-center gap-3 mb-4">
            <div>
                <h1 class="fw-bold mb-1">Manage Menu</h1>
                <p class="text-muted mb-0"><c:out value="${restaurant.name}"/></p>
            </div>
            <div class="d-flex gap-2">
                <a href="${pageContext.request.contextPath}/foods?action=new" class="btn btn-foodie">+ Add Food Item</a>
                <a href="${pageContext.request.contextPath}/restaurants?view=owner-dashboard" class="btn btn-outline-dark">Back to Dashboard</a>
            </div>
        </div>

        <c:if test="${param.msg == 'added'}">
            <div class="alert alert-success alert-dismissible fade show auto-hide">Food item added successfully!<button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
        </c:if>
        <c:if test="${param.msg == 'updated'}">
            <div class="alert alert-success alert-dismissible fade show auto-hide">Food item updated successfully!<button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
        </c:if>
        <c:if test="${param.msg == 'toggled'}">
            <div class="alert alert-info alert-dismissible fade show auto-hide">Availability status updated.<button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
        </c:if>
        <c:if test="${param.msg == 'deleted'}">
            <div class="alert alert-success alert-dismissible fade show auto-hide">Food item deleted.<button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
        </c:if>
        <c:if test="${param.error == 'forbidden'}">
            <div class="alert alert-danger">You can only manage food items belonging to your own restaurant.</div>
        </c:if>
        <c:if test="${param.error == 'db'}">
            <div class="alert alert-danger">A database error occurred. Please try again.</div>
        </c:if>

        <div class="card card-foodie p-3">
            <c:choose>
                <c:when test="${empty foodItems}">
                    <div class="text-center py-5">
                        <h5 class="fw-bold">No menu items yet</h5>
                        <p class="text-muted mb-3">Start adding dishes so customers can order from your restaurant.</p>
                        <a href="${pageContext.request.contextPath}/foods?action=new" class="btn btn-foodie">+ Add First Dish</a>
                    </div>
                </c:when>
                <c:otherwise>
                    <div class="table-responsive">
                        <table class="table align-middle mb-0">
                            <thead class="table-light">
                                <tr>
                                    <th>Dish</th>
                                    <th>Category</th>
                                    <th>Type</th>
                                    <th>Price</th>
                                    <th>Availability</th>
                                    <th class="text-end">Actions</th>
                                </tr>
                            </thead>
                            <tbody>
                                <c:forEach var="item" items="${foodItems}">
                                    <tr>
                                        <td>
                                            <div class="d-flex align-items-center gap-3">
                                                <img src="<c:out value='${item.imageUrl}'/>" alt=""
                                                     style="width: 56px; height: 42px; object-fit: cover; border-radius: 8px;">
                                                <div>
                                                    <div class="fw-semibold"><c:out value="${item.name}"/></div>
                                                    <div class="small text-muted text-truncate" style="max-width: 240px;">
                                                        <c:out value="${item.description}"/>
                                                    </div>
                                                </div>
                                            </div>
                                        </td>
                                        <td><c:out value="${item.categoryName}"/></td>
                                        <td>
                                            <span class="badge ${item.veg ? 'badge-veg' : 'badge-nonveg'}">
                                                ${item.veg ? 'VEG' : 'NON-VEG'}
                                            </span>
                                        </td>
                                        <td class="fw-semibold">&#8377;<fmt:formatNumber value="${item.price}" minFractionDigits="2"/></td>
                                        <td>
                                            <form action="${pageContext.request.contextPath}/foods" method="post" class="m-0">
                                                <input type="hidden" name="action" value="toggle">
                                                <input type="hidden" name="foodId" value="${item.foodId}">
                                                <input type="hidden" name="available" value="${!item.available}">
                                                <button type="submit" class="btn btn-sm ${item.available ? 'btn-success' : 'btn-outline-secondary'}">
                                                    ${item.available ? 'Available' : 'Unavailable'}
                                                </button>
                                            </form>
                                        </td>
                                        <td class="text-end">
                                            <div class="d-inline-flex gap-2">
                                                <a href="${pageContext.request.contextPath}/foods?action=edit&id=${item.foodId}"
                                                   class="btn btn-sm btn-outline-primary">Edit</a>
                                                <form action="${pageContext.request.contextPath}/foods" method="post" class="m-0"
                                                      onsubmit="return confirmAction('Delete this food item?');">
                                                    <input type="hidden" name="action" value="delete">
                                                    <input type="hidden" name="foodId" value="${item.foodId}">
                                                    <button type="submit" class="btn btn-sm btn-outline-danger">Delete</button>
                                                </form>
                                            </div>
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
