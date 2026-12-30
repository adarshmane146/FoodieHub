<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Login — FoodieHub</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="${pageContext.request.contextPath}/css/style.css" rel="stylesheet">
</head>
<body>
    <jsp:include page="/WEB-INF/includes/navbar.jsp"/>

    <main class="container">
        <div class="auth-wrapper">
            <div class="card card-foodie p-4 p-md-5">
                <div class="text-center mb-4">
                    <h2 class="fw-bold">Welcome Back</h2>
                    <p class="text-muted mb-0">Log in to continue to FoodieHub</p>
                </div>

                <c:if test="${param.registered == 'true'}">
                    <div class="alert alert-success alert-dismissible fade show auto-hide" role="alert">
                        Account created successfully! Please log in.
                        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                    </div>
                </c:if>

                <c:if test="${param.logout == 'true'}">
                    <div class="alert alert-info alert-dismissible fade show auto-hide" role="alert">
                        You have been logged out safely.
                        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                    </div>
                </c:if>

                <c:if test="${param.auth == 'required'}">
                    <div class="alert alert-warning" role="alert">
                        Please log in to access that page.
                    </div>
                </c:if>

                <c:if test="${param.error == 'unauthorized'}">
                    <div class="alert alert-danger" role="alert">
                        You do not have permission to access that section.
                    </div>
                </c:if>

                <c:if test="${not empty errorMessage}">
                    <div class="alert alert-danger" role="alert">
                        <c:out value="${errorMessage}"/>
                    </div>
                </c:if>

                <form action="${pageContext.request.contextPath}/login" method="post" novalidate>
                    <div class="mb-3">
                        <label for="email" class="form-label fw-semibold">Email Address</label>
                        <input type="email" class="form-control form-control-lg" id="email" name="email"
                               value="<c:out value='${email}'/>" placeholder="you@example.com" required>
                    </div>

                    <div class="mb-4">
                        <label for="password" class="form-label fw-semibold">Password</label>
                        <input type="password" class="form-control form-control-lg" id="password" name="password"
                               placeholder="Enter your password" required>
                    </div>

                    <button type="submit" class="btn btn-foodie btn-lg w-100">Login</button>
                </form>

                <p class="text-center text-muted mt-4 mb-0">
                    New to FoodieHub?
                    <a href="${pageContext.request.contextPath}/register" class="text-decoration-none fw-semibold text-foodie">
                        Create a Customer Account
                    </a>
                </p>
            </div>

            <div class="card card-foodie mt-3 p-3 bg-white">
                <div class="small fw-bold text-dark mb-2">Seeded Demo Accounts (after running SeedDemoPasswords)</div>
                <div class="small text-muted">
                    <div><strong>Customer:</strong> <code>customer@foodiehub.com</code> / <code>Customer@123</code></div>
                    <div><strong>Spice Garden Admin:</strong> <code>spice@foodiehub.com</code> / <code>Spice@123</code></div>
                    <div><strong>Slice &amp; Crust Admin:</strong> <code>slice@foodiehub.com</code> / <code>Slice@123</code></div>
                    <div><strong>System Admin:</strong> <code>admin@foodiehub.com</code> / <code>Admin@123</code></div>
                </div>
            </div>
        </div>
    </main>

    <jsp:include page="/WEB-INF/includes/footer.jsp"/>
</body>
</html>
