<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<nav class="navbar navbar-expand-lg navbar-dark navbar-foodie sticky-top">
    <div class="container">
        <a class="navbar-brand brand-text fs-4" href="${pageContext.request.contextPath}/">
            Foodie<span class="brand-accent">Hub</span>
        </a>

        <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#foodieNavbar">
            <span class="navbar-toggler-icon"></span>
        </button>

        <div class="collapse navbar-collapse" id="foodieNavbar">
            <ul class="navbar-nav me-auto mb-2 mb-lg-0">
                <c:choose>
                    <c:when test="${sessionScope.userRole == 'CUSTOMER'}">
                        <li class="nav-item">
                            <a class="nav-link" href="${pageContext.request.contextPath}/restaurants?view=dashboard">Dashboard</a>
                        </li>
                        <li class="nav-item">
                            <a class="nav-link" href="${pageContext.request.contextPath}/restaurants">Restaurants</a>
                        </li>
                        <li class="nav-item">
                            <a class="nav-link" href="${pageContext.request.contextPath}/orders">My Orders</a>
                        </li>
                    </c:when>
                    <c:when test="${sessionScope.userRole == 'RESTAURANT_ADMIN'}">
                        <li class="nav-item">
                            <a class="nav-link" href="${pageContext.request.contextPath}/restaurants?view=owner-dashboard">Dashboard</a>
                        </li>
                        <li class="nav-item">
                            <a class="nav-link" href="${pageContext.request.contextPath}/foods?action=manage">Manage Menu</a>
                        </li>
                        <li class="nav-item">
                            <a class="nav-link" href="${pageContext.request.contextPath}/orders?view=restaurant">Incoming Orders</a>
                        </li>
                    </c:when>
                    <c:when test="${sessionScope.userRole == 'SYSTEM_ADMIN'}">
                        <li class="nav-item">
                            <a class="nav-link" href="${pageContext.request.contextPath}/admin?section=dashboard">Dashboard</a>
                        </li>
                        <li class="nav-item">
                            <a class="nav-link" href="${pageContext.request.contextPath}/admin?section=users">Users</a>
                        </li>
                        <li class="nav-item">
                            <a class="nav-link" href="${pageContext.request.contextPath}/admin?section=restaurants">Restaurants</a>
                        </li>
                        <li class="nav-item">
                            <a class="nav-link" href="${pageContext.request.contextPath}/admin?section=orders">All Orders</a>
                        </li>
                    </c:when>
                    <c:otherwise>
                        <li class="nav-item">
                            <a class="nav-link" href="${pageContext.request.contextPath}/restaurants">Browse Restaurants</a>
                        </li>
                    </c:otherwise>
                </c:choose>
            </ul>

            <ul class="navbar-nav ms-auto align-items-lg-center gap-lg-2">
                <c:choose>
                    <c:when test="${not empty sessionScope.user}">
                        <c:if test="${sessionScope.userRole == 'CUSTOMER'}">
                            <li class="nav-item">
                                <a class="nav-link" href="${pageContext.request.contextPath}/cart">
                                    Cart
                                    <span class="cart-badge ms-1">${empty sessionScope.cartCount ? 0 : sessionScope.cartCount}</span>
                                </a>
                            </li>
                        </c:if>
                        <li class="nav-item">
                            <span class="nav-link text-light small">
                                Hi, <strong><c:out value="${sessionScope.user.fullName}"/></strong>
                            </span>
                        </li>
                        <li class="nav-item">
                            <a class="btn btn-outline-light btn-sm" href="${pageContext.request.contextPath}/logout">Logout</a>
                        </li>
                    </c:when>
                    <c:otherwise>
                        <li class="nav-item">
                            <a class="nav-link" href="${pageContext.request.contextPath}/login">Login</a>
                        </li>
                        <li class="nav-item">
                            <a class="btn btn-foodie btn-sm px-3" href="${pageContext.request.contextPath}/register">Sign Up</a>
                        </li>
                    </c:otherwise>
                </c:choose>
            </ul>
        </div>
    </div>
</nav>
