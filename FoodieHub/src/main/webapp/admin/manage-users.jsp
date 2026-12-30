<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:if test="${empty adminLoaded}">
    <c:redirect url="/admin?section=users"/>
</c:if>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Manage Users — FoodieHub Admin</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="${pageContext.request.contextPath}/css/style.css" rel="stylesheet">
</head>
<body>
    <jsp:include page="/WEB-INF/includes/navbar.jsp"/>

    <main class="container py-4">
        <div class="d-flex justify-content-between align-items-center mb-4">
            <div>
                <h1 class="fw-bold mb-1">Manage Users</h1>
                <p class="text-muted mb-0">View customers, manage account access, and add restaurant admins</p>
            </div>
            <a href="${pageContext.request.contextPath}/admin?section=dashboard" class="btn btn-outline-dark">Back to Dashboard</a>
        </div>

        <c:if test="${param.msg == 'updated'}">
            <div class="alert alert-success alert-dismissible fade show auto-hide">User status updated.<button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
        </c:if>
        <c:if test="${param.msg == 'admin_created'}">
            <div class="alert alert-success alert-dismissible fade show auto-hide">Restaurant Admin account created! You can now assign them to a restaurant.<button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
        </c:if>
        <c:if test="${param.error == 'self'}">
            <div class="alert alert-warning">You cannot deactivate your own System Admin account.</div>
        </c:if>
        <c:if test="${param.error == 'exists'}">
            <div class="alert alert-danger">An account with that email already exists.</div>
        </c:if>
        <c:if test="${param.error == 'validation'}">
            <div class="alert alert-danger">Please enter valid name, email, and a password of at least 6 characters.</div>
        </c:if>

        <!-- Create Restaurant Admin Form -->
        <div class="card card-foodie p-4 mb-4">
            <h5 class="fw-bold mb-3">Create New Restaurant Admin Account</h5>
            <form action="${pageContext.request.contextPath}/admin" method="post" class="row g-2 align-items-end">
                <input type="hidden" name="action" value="createRestaurantAdmin">
                <div class="col-md-3">
                    <label class="form-label small fw-semibold">Full Name *</label>
                    <input type="text" name="fullName" class="form-control" required placeholder="Owner name">
                </div>
                <div class="col-md-3">
                    <label class="form-label small fw-semibold">Email *</label>
                    <input type="email" name="email" class="form-control" required placeholder="owner@restaurant.com">
                </div>
                <div class="col-md-2">
                    <label class="form-label small fw-semibold">Phone</label>
                    <input type="tel" name="phone" class="form-control" placeholder="9876543210">
                </div>
                <div class="col-md-2">
                    <label class="form-label small fw-semibold">Password *</label>
                    <input type="password" name="password" class="form-control" required minlength="6" placeholder="Min 6 chars">
                </div>
                <div class="col-md-2">
                    <button type="submit" class="btn btn-foodie w-100">Create Admin</button>
                </div>
            </form>
        </div>

        <!-- Users Table -->
        <div class="card card-foodie p-3">
            <div class="table-responsive">
                <table class="table align-middle mb-0">
                    <thead class="table-light">
                        <tr>
                            <th>ID</th>
                            <th>Name</th>
                            <th>Email</th>
                            <th>Phone</th>
                            <th>Role</th>
                            <th>Joined</th>
                            <th>Status</th>
                            <th class="text-end">Action</th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:forEach var="u" items="${users}">
                            <tr>
                                <td>#${u.userId}</td>
                                <td class="fw-semibold"><c:out value="${u.fullName}"/></td>
                                <td><c:out value="${u.email}"/></td>
                                <td class="small text-muted"><c:out value="${empty u.phone ? '-' : u.phone}"/></td>
                                <td>
                                    <span class="badge ${u.role == 'SYSTEM_ADMIN' ? 'bg-dark' : (u.role == 'RESTAURANT_ADMIN' ? 'bg-warning text-dark' : 'bg-secondary')}">
                                        <c:out value="${u.role}"/>
                                    </span>
                                </td>
                                <td class="small text-muted">
                                    <fmt:formatDate value="${u.createdAt}" pattern="dd MMM yyyy"/>
                                </td>
                                <td>
                                    <span class="badge ${u.active ? 'bg-success' : 'bg-danger'}">
                                        ${u.active ? 'Active' : 'Inactive'}
                                    </span>
                                </td>
                                <td class="text-end">
                                    <c:if test="${u.userId != sessionScope.userId}">
                                        <form action="${pageContext.request.contextPath}/admin" method="post" class="m-0">
                                            <input type="hidden" name="action" value="toggleUser">
                                            <input type="hidden" name="userId" value="${u.userId}">
                                            <input type="hidden" name="active" value="${!u.active}">
                                            <button type="submit" class="btn btn-sm ${u.active ? 'btn-outline-danger' : 'btn-outline-success'}">
                                                ${u.active ? 'Deactivate' : 'Activate'}
                                            </button>
                                        </form>
                                    </c:if>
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
