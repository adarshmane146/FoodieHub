<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:if test="${empty foodItem}">
    <c:redirect url="/foods?action=manage"/>
</c:if>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Edit Food Item — FoodieHub</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="${pageContext.request.contextPath}/css/style.css" rel="stylesheet">
</head>
<body>
    <jsp:include page="/WEB-INF/includes/navbar.jsp"/>

    <main class="container py-4">
        <div class="mx-auto" style="max-width: 680px;">
            <div class="d-flex justify-content-between align-items-center mb-3">
                <h2 class="fw-bold mb-0">Edit Food Item</h2>
                <a href="${pageContext.request.contextPath}/foods?action=manage" class="btn btn-outline-secondary btn-sm">Back to Menu</a>
            </div>

            <div class="card card-foodie p-4">
                <c:if test="${not empty errorMessage}">
                    <div class="alert alert-danger"><c:out value="${errorMessage}"/></div>
                </c:if>

                <form action="${pageContext.request.contextPath}/foods" method="post">
                    <input type="hidden" name="action" value="update">
                    <input type="hidden" name="foodId" value="${foodItem.foodId}">

                    <div class="mb-3">
                        <label for="name" class="form-label fw-semibold">Dish Name *</label>
                        <input type="text" class="form-control" id="name" name="name" required maxlength="150"
                               value="<c:out value='${foodItem.name}'/>">
                    </div>

                    <div class="row g-3 mb-3">
                        <div class="col-md-6">
                            <label for="categoryId" class="form-label fw-semibold">Category *</label>
                            <select class="form-select" id="categoryId" name="categoryId" required>
                                <c:forEach var="cat" items="${categories}">
                                    <option value="${cat.categoryId}" ${foodItem.categoryId == cat.categoryId ? 'selected' : ''}>
                                        <c:out value="${cat.name}"/>
                                    </option>
                                </c:forEach>
                            </select>
                        </div>
                        <div class="col-md-6">
                            <label for="price" class="form-label fw-semibold">Price (&#8377;) *</label>
                            <input type="number" step="0.01" min="1" class="form-control" id="price" name="price"
                                   required value="${foodItem.price}">
                        </div>
                    </div>

                    <div class="mb-3">
                        <label for="description" class="form-label fw-semibold">Description</label>
                        <textarea class="form-control" id="description" name="description" rows="3"><c:out value="${foodItem.description}"/></textarea>
                    </div>

                    <div class="mb-3">
                        <label for="imageUrl" class="form-label fw-semibold">Image URL</label>
                        <input type="url" class="form-control" id="imageUrl" name="imageUrl"
                               value="<c:out value='${foodItem.imageUrl}'/>">
                    </div>

                    <div class="d-flex flex-wrap gap-4 mb-4">
                        <div class="form-check form-switch">
                            <input class="form-check-input" type="checkbox" id="isVeg" name="isVeg" value="true"
                                   ${foodItem.veg ? 'checked' : ''}>
                            <label class="form-check-label fw-semibold" for="isVeg">Vegetarian</label>
                        </div>
                        <div class="form-check form-switch">
                            <input class="form-check-input" type="checkbox" id="isAvailable" name="isAvailable" value="true"
                                   ${foodItem.available ? 'checked' : ''}>
                            <label class="form-check-label fw-semibold" for="isAvailable">Available for Order</label>
                        </div>
                    </div>

                    <div class="d-flex gap-2">
                        <button type="submit" class="btn btn-foodie px-4">Update Food Item</button>
                        <a href="${pageContext.request.contextPath}/foods?action=manage" class="btn btn-outline-secondary">Cancel</a>
                    </div>
                </form>
            </div>
        </div>
    </main>

    <jsp:include page="/WEB-INF/includes/footer.jsp"/>
</body>
</html>
