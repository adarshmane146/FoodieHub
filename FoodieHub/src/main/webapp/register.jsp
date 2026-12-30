<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Register — FoodieHub</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="${pageContext.request.contextPath}/css/style.css" rel="stylesheet">
</head>
<body>
    <jsp:include page="/WEB-INF/includes/navbar.jsp"/>

    <main class="container">
        <div class="auth-wrapper" style="max-width: 540px;">
            <div class="card card-foodie p-4 p-md-5">
                <div class="text-center mb-4">
                    <h2 class="fw-bold">Create Account</h2>
                    <p class="text-muted mb-0">Join FoodieHub and start ordering in seconds</p>
                </div>

                <c:if test="${not empty errorMessage}">
                    <div class="alert alert-danger" role="alert">
                        <c:out value="${errorMessage}"/>
                    </div>
                </c:if>

                <form id="registerForm" action="${pageContext.request.contextPath}/register" method="post">
                    <div class="mb-3">
                        <label for="fullName" class="form-label fw-semibold">Full Name *</label>
                        <input type="text" class="form-control" id="fullName" name="fullName"
                               value="<c:out value='${fullName}'/>" placeholder="e.g., Aarav Patel" required minlength="2" maxlength="100">
                    </div>

                    <div class="row g-3 mb-3">
                        <div class="col-md-7">
                            <label for="email" class="form-label fw-semibold">Email Address *</label>
                            <input type="email" class="form-control" id="email" name="email"
                                   value="<c:out value='${email}'/>" placeholder="you@example.com" required>
                        </div>
                        <div class="col-md-5">
                            <label for="phone" class="form-label fw-semibold">Phone</label>
                            <input type="tel" class="form-control" id="phone" name="phone"
                                   value="<c:out value='${phone}'/>" placeholder="9876543210">
                        </div>
                    </div>

                    <div class="mb-3">
                        <label for="address" class="form-label fw-semibold">Default Delivery Address</label>
                        <textarea class="form-control" id="address" name="address" rows="2"
                                  placeholder="House/Flat, Street, Landmark, City"><c:out value='${address}'/></textarea>
                    </div>

                    <div class="row g-3 mb-4">
                        <div class="col-md-6">
                            <label for="password" class="form-label fw-semibold">Password *</label>
                            <input type="password" class="form-control" id="password" name="password"
                                   placeholder="Min. 6 characters" required minlength="6">
                        </div>
                        <div class="col-md-6">
                            <label for="confirmPassword" class="form-label fw-semibold">Confirm Password *</label>
                            <input type="password" class="form-control" id="confirmPassword" name="confirmPassword"
                                   placeholder="Repeat password" required minlength="6">
                            <div class="invalid-feedback">Passwords do not match.</div>
                        </div>
                    </div>

                    <button type="submit" class="btn btn-foodie btn-lg w-100">Sign Up</button>
                </form>

                <p class="text-center text-muted mt-4 mb-0">
                    Already have an account?
                    <a href="${pageContext.request.contextPath}/login" class="text-decoration-none fw-semibold text-foodie">
                        Login here
                    </a>
                </p>
            </div>
        </div>
    </main>

    <jsp:include page="/WEB-INF/includes/footer.jsp"/>
</body>
</html>
