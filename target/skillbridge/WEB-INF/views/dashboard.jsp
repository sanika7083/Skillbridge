<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>SkillBridge | Dashboard</title>
<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
<link href="${pageContext.request.contextPath}/css/app.css?v=20261231-admin1" rel="stylesheet">
</head>

<body>

<nav class="navbar px-4">
    <a class="navbar-brand brand" href="${pageContext.request.contextPath}/app/dashboard">
        <img class="brand-logo" src="${pageContext.request.contextPath}/assets/logo.png" alt="SkillBridge">
    </a>

    <div class="ms-auto d-flex align-items-center gap-3">
        <span class="text-muted">
            Welcome, <c:out value="${sessionScope.userName}"/>
        </span>

        <c:if test="${sessionScope.userRole eq 'admin'}">
            <a class="btn btn-primary btn-sm"
               href="${pageContext.request.contextPath}/app/admin/overview">
                Admin Console
            </a>
        </c:if>

        <form method="post" action="${pageContext.request.contextPath}/logout">
            <input type="hidden" name="csrf" value="${sessionScope.csrf}">
            <button class="btn btn-outline-secondary btn-sm">Log out</button>
        </form>
    </div>
</nav>

<div class="container-fluid">
<div class="row">

<aside class="col-lg-2 sidebar p-3">
    <div class="eyebrow mb-3">WORKSPACE</div>

    <a class="active" href="${pageContext.request.contextPath}/app/dashboard">Overview</a>
    <a href="${pageContext.request.contextPath}/app/profile">My profile</a>
    <a href="${pageContext.request.contextPath}/app/skills">My skills</a>
    <a href="${pageContext.request.contextPath}/app/partners">Find partners</a>
    <a href="${pageContext.request.contextPath}/app/requests">Learning requests</a>
    <a href="${pageContext.request.contextPath}/app/sessions">Sessions</a>
    <a href="${pageContext.request.contextPath}/app/community">Community</a>
    <a href="${pageContext.request.contextPath}/app/resources">Resources</a>
    <a href="${pageContext.request.contextPath}/app/notifications">Notifications</a>
    <a href="${pageContext.request.contextPath}/app/wallet">Wallet</a>
    <a href="${pageContext.request.contextPath}/app/achievements">Achievements</a>

    <c:if test="${sessionScope.userRole eq 'admin'}">
        <hr>
        <div class="eyebrow mb-2">ADMINISTRATION</div>
        <a href="${pageContext.request.contextPath}/app/admin/overview">
            Admin Console
        </a>
    </c:if>
</aside>

<main class="col-lg-10 p-4 p-xl-5">

    <div class="hero-panel mb-4">
        <div class="eyebrow">YOUR LEARNING JOURNEY</div>
        <h1>Grow skills. <span>Share knowledge.</span></h1>
        <p>Connect with people, exchange expertise and build something meaningful.</p>
        <a href="${pageContext.request.contextPath}/app/skills"
           class="btn btn-light">Manage my skills →</a>
    </div>

    <div class="row g-3 mb-4">

        <div class="col-sm-6 col-xl">
            <div class="stat-card">
                <div class="stat-label">Skills teaching</div>
                <div class="stat-value">${stats[0]}</div>
                <div class="stat-note">Ready to share</div>
            </div>
        </div>

        <div class="col-sm-6 col-xl">
            <div class="stat-card">
                <div class="stat-label">Skills learning</div>
                <div class="stat-value">${stats[1]}</div>
                <div class="stat-note">Your learning goals</div>
            </div>
        </div>

        <div class="col-sm-6 col-xl">
            <div class="stat-card">
                <div class="stat-label">Skill Coins</div>
                <div class="stat-value">${stats[2]}</div>
                <div class="stat-note">Wallet balance</div>
            </div>
        </div>

        <div class="col-sm-6 col-xl">
            <div class="stat-card">
                <div class="stat-label">Sessions done</div>
                <div class="stat-value">${stats[3]}</div>
                <div class="stat-note">Completed sessions</div>
            </div>
        </div>

        <div class="col-sm-6 col-xl">
            <div class="stat-card">
                <div class="stat-label">Upcoming</div>
                <div class="stat-value">${stats[4]}</div>
                <div class="stat-note">Scheduled sessions</div>
            </div>
        </div>

    </div>

    <div class="row g-3">

        <div class="col-lg-7">
            <div class="panel p-4 h-100">
                <div class="d-flex justify-content-between">
                    <h2 class="h5">Your SkillBridge space</h2>
                    <span class="badge text-bg-success">Live data</span>
                </div>

                <p class="text-muted">
                    Build your profile and add the skills you can teach or want
                    to learn. Your skills become the foundation for finding
                    suitable learning partners.
                </p>

                <div class="d-flex flex-wrap gap-2">
                    <a class="btn btn-primary"
                       href="${pageContext.request.contextPath}/app/skills">
                        Add a skill
                    </a>

                    <a class="btn btn-outline-primary"
                       href="${pageContext.request.contextPath}/app/partners">
                        Explore partners
                    </a>

                    <a class="btn btn-outline-secondary"
                       href="${pageContext.request.contextPath}/app/profile">
                        Complete profile
                    </a>
                </div>
            </div>
        </div>

        <div class="col-lg-5">
            <div class="panel p-4 h-100">
                <h2 class="h5">Quick access</h2>

                <div class="quick-links">
                    <a href="${pageContext.request.contextPath}/app/sessions">
                        Manage learning sessions <span>→</span>
                    </a>

                    <a href="${pageContext.request.contextPath}/app/community">
                        Visit community <span>→</span>
                    </a>

                    <a href="${pageContext.request.contextPath}/app/resources">
                        Browse resources <span>→</span>
                    </a>

                    <a href="${pageContext.request.contextPath}/app/notifications">
                        View notifications <span>→</span>
                    </a>
                </div>
            </div>
        </div>

    </div>

</main>
</div>
</div>

</body>
</html>