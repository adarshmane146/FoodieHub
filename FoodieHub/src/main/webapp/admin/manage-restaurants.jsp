<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:if test="${empty adminLoaded}">
    <c:redirect url="/admin?section=restaurants"/>
</c:if>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Manage Restaurants — FoodieHub Admin</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="${pageContext.request.contextPath}/css/style.css" rel="stylesheet">
</head>
<body>
    <jsp:include page="/WEB-INF/includes/navbar.jsp"/>

    <main class="container py-4">
        <div class="d-flex justify-content-between align-items-center mb-4">
            <div>
                <h1 class="fw-bold mb-1">Manage Restaurants</h1>
                <p class="text-muted mb-0">Add new restaurants, update details, or activate/deactivate listings</p>
            </div>
            <a href="${pageContext.request.contextPath}/admin?section=dashboard" class="btn btn-outline-dark">Back to Dashboard</a>
        </div>

        <c:if test="${param.msg == 'added'}">
            <div class="alert alert-success alert-dismissible fade show auto-hide">Restaurant added successfully!<button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
        </c:if>
        <c:if test="${param.msg == 'updated'}">
            <div class="alert alert-success alert-dismissible fade show auto-hide">Restaurant updated successfully!<button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
        </c:if>
        <c:if test="${param.msg == 'toggled'}">
            <div class="alert alert-info alert-dismissible fade show auto-hide">Restaurant status updated.<button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
        </c:if>
        <c:if test="${param.error == 'validation'}">
            <div class="alert alert-danger">Please select an owner and fill in both restaurant name and address.</div>
        </c:if>

        <!-- Add / Edit Restaurant Form -->
        <div class="card card-foodie p-4 mb-4">
            <div class="d-flex justify-content-between align-items-center mb-3">
                <h5 class="fw-bold mb-0">${not empty editRestaurant ? 'Edit Restaurant' : 'Add New Restaurant'}</h5>
                <c:if test="${not empty editRestaurant}">
                    <a href="${pageContext.request.contextPath}/admin?section=restaurants" class="btn btn-sm btn-outline-secondary">Cancel Edit</a>
                </c:if>
            </div>

            <form action="${pageContext.request.contextPath}/admin" method="post" class="row g-3">
                <input type="hidden" name="action" value="${not empty editRestaurant ? 'updateRestaurant' : 'addRestaurant'}">
                <c:if test="${not empty editRestaurant}">
                    <input type="hidden" name="restaurantId" value="${editRestaurant.restaurantId}">
                </c:if>

                <div class="col-md-4">
                    <label class="form-label small fw-semibold">Restaurant Name *</label>
                    <input type="text" name="name" class="form-control" required
                           value="<c:out value='${editRestaurant.name}'/>" placeholder="e.g., Curry Express">
                </div>
                <div class="col-md-4">
                    <label class="form-label small fw-semibold">Owner (Restaurant Admin) *</label>
                    <select name="ownerId" class="form-select" required>
                        <option value="">Select owner</option>
                        <c:forEach var="owner" items="${restaurantAdmins}">
                            <option value="${owner.userId}" ${editRestaurant.ownerId == owner.userId ? 'selected' : ''}>
                                <c:out value="${owner.fullName}"/> (<c:out value="${owner.email}"/>)
                            </option>
                        </c:forEach>
                    </select>
                </div>
                <div class="col-md-4">
                    <label class="form-label small fw-semibold">Cuisine Type</label>
                    <input type="text" name="cuisineType" class="form-control"
                           value="<c:out value='${editRestaurant.cuisineType}'/>" placeholder="e.g., South Indian, Dosa">
                </div>

                <div class="col-md-6">
                    <label class="form-label small fw-semibold">Address *</label>
                    <input type="text" name="address" class="form-control" required
                           value="<c:out value='${editRestaurant.address}'/>" placeholder="Street, Area, City">
                </div>
                <div class="col-md-2">
                    <label class="form-label small fw-semibold">Phone</label>
                    <input type="text" name="phone" class="form-control"
                           value="<c:out value='${editRestaurant.phone}'/>" placeholder="080-12345678">
                </div>
                <div class="col-md-2">
                    <label class="form-label small fw-semibold">Hours</label>
                    <input type="text" name="openingHours" class="form-control"
                           value="<c:out value='${empty editRestaurant ? defaultHours : editRestaurant.openingHours}'/>">
                </div>
                <div class="col-md-2">
                    <label class="form-label small fw-semibold">Rating (0–5)</label>
                    <input type="number" step="0.1" min="0" max="5" name="rating" class="form-control"
                           value="${empty editRestaurant ? defaultRating : editRestaurant.rating}">
                </div>

                <div class="col-md-6">
                    <label class="form-label small fw-semibold">Description</label>
                    <input type="text" name="description" class="form-control"
                           value="<c:out value='${editRestaurant.description}'/>" placeholder="Short restaurant tagline">
                </div>
                <div class="col-md-4">
                    <label class="form-label small fw-semibold">Image URL (optional)</label>
                    <input type="url" name="imageUrl" class="form-control"
                           value="<c:out value='${editRestaurant.imageUrl}'/>" placeholder="https://...">
                </div>
                <div class="col-md-2 d-flex align-items-end">
                    <div class="form-check form-switch mb-2">
                        <input class="form-check-input" type="checkbox" id="isActive" name="isActive" value="true"
                               ${empty editRestaurant or editRestaurant.active ? 'checked' : ''}>
                        <label class="form-check-label small fw-semibold" for="isActive">Active</label>
                    </div>
                </div>

                <div class="col-12">
                    <button type="submit" class="btn btn-foodie px-4">
                        ${not empty editRestaurant ? 'Update Restaurant' : 'Add Restaurant'}
                    </button>
                </div>
            </form>
        </div>

        <!-- Restaurant List -->
        <div class="card card-foodie p-3">
            <div class="table-responsive">
                <table class="table align-middle mb-0">
                    <thead class="table-light">
                        <tr>
                            <th>Restaurant</th>
                            <th>Owner</th>
                            <th>Cuisine</th>
                            <th>Rating</th>
                            <th>Status</th>
                            <th class="text-end">Actions</th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:forEach var="r" items="${restaurants}">
                            <tr>
                                <td>
                                    <div class="fw-semibold"><c:out value="${r.name}"/></div>
                                    <div class="small text-muted"><c:out value="${r.address}"/></div>
                                </td>
                                <td><c:out value="${r.ownerName}"/></td>
                                <td class="small"><c:out value="${r.cuisineType}"/></td>
                                <td><span class="badge bg-success">&#9733; ${r.rating}</span></td>
                                <td>
                                    <span class="badge ${r.active ? 'bg-success' : 'bg-danger'}">
                                        ${r.active ? 'Active' : 'Inactive'}
                                    </span>
                                </td>
                                <td class="text-end">
                                    <div class="d-inline-flex gap-2">
                                        <a href="${pageContext.request.contextPath}/admin?section=restaurants&editId=${r.restaurantId}"
                                           class="btn btn-sm btn-outline-primary">Edit</a>
                                        <form action="${pageContext.request.contextPath}/admin" method="post" class="m-0">
                                            <input type="hidden" name="action" value="toggleRestaurant">
                                            <input type="hidden" name="restaurantId" value="${r.restaurantId}">
                                            <input type="hidden" name="active" value="${!r.active}">
                                            <button type="submit" class="btn btn-sm ${r.active ? 'btn-outline-danger' : 'btn-outline-success'}">
                                                ${r.active ? 'Deactivate' : 'Activate'}
                                            </button>
                                        </form>
                                    </div>
                                </td>
                            </tr>
                        </c:forEach>
                    </tbody>
                </table>
            </div>
        </div>
    </main>

    <jsp:include page="/WEB-INF/includes/footer.jsp"/>
</body>
</html>
