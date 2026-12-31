
<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>${module} | SkillBridge</title>
<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
<link href="${pageContext.request.contextPath}/css/app.css" rel="stylesheet">
</head>

<body>

<nav class="navbar navbar-expand-lg px-3">
    <a class="navbar-brand brand"
       href="${pageContext.request.contextPath}/app/dashboard">
       <img class="brand-logo" src="${pageContext.request.contextPath}/assets/logo.png" alt="SkillBridge">
    </a>

    <div class="ms-auto">
        <span class="me-3 text-muted">
            <c:out value="${sessionScope.userName}"/>
        </span>

        <form class="d-inline" method="post"
              action="${pageContext.request.contextPath}/logout">
            <input type="hidden" name="csrf" value="${sessionScope.csrf}">
            <button class="btn btn-outline-secondary btn-sm">Log out</button>
        </form>
    </div>
</nav>

<div class="container-fluid">
<div class="row">

<aside class="col-lg-2 sidebar p-3">
    <a href="${pageContext.request.contextPath}/app/dashboard">Overview</a>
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
</aside>

<main class="col-lg-10 p-4">

<div class="d-flex flex-wrap justify-content-between align-items-center mb-4">
    <div>
        <div class="eyebrow">SKILLBRIDGE WORKSPACE</div>
        <h1 class="h2 text-capitalize">
            <c:out value="${module}"/>
        </h1>
    </div>

    <a class="btn btn-light"
       href="${pageContext.request.contextPath}/app/dashboard">
       Back to Dashboard
    </a>
</div>

<c:if test="${not empty sessionScope.flash}">
    <div class="alert alert-success">
        <c:out value="${sessionScope.flash}"/>
    </div>
    <c:remove var="flash" scope="session"/>
</c:if>

<c:if test="${not empty sessionScope.flashError}">
    <div class="alert alert-danger">
        <c:out value="${sessionScope.flashError}"/>
    </div>
    <c:remove var="flashError" scope="session"/>
</c:if>

<c:choose>

<%-- PROFILE --%>

<c:when test="${module eq 'profile'}">

    <form class="panel p-4" method="post">
        <input type="hidden" name="csrf" value="${sessionScope.csrf}">

        <div class="row g-3">

            <div class="col-md-6">
                <label class="form-label">Full name</label>
                <input class="form-control" name="name"
                       value="<c:out value='${rows[0].c1}'/>" required>
            </div>

            <div class="col-md-6">
                <label class="form-label">Email (read only)</label>
                <input class="form-control"
                       value="<c:out value='${rows[0].c2}'/>" disabled>
            </div>

            <div class="col-md-6">
                <label class="form-label">Mobile</label>
                <input class="form-control" name="mobile"
                       value="<c:out value='${rows[0].c3}'/>" required>
            </div>

            <div class="col-md-6">
                <label class="form-label">College</label>
                <input class="form-control" name="college"
                       value="<c:out value='${rows[0].c4}'/>" required>
            </div>

            <div class="col-md-6">
                <label class="form-label">Course</label>
                <input class="form-control" name="course"
                       value="<c:out value='${rows[0].c5}'/>">
            </div>

            <div class="col-md-6">
                <label class="form-label">Academic year</label>
                <input class="form-control" name="year"
                       value="<c:out value='${rows[0].c6}'/>">
            </div>

            <div class="col-12">
                <label class="form-label">About me</label>
                <textarea class="form-control" name="about" rows="4"><c:out value="${rows[0].c7}"/></textarea>
            </div>

        </div>

        <button class="btn btn-primary mt-3">Save profile</button>
    </form>

</c:when>

<%-- SKILLS --%>

<c:when test="${module eq 'skills'}">

    <form class="panel p-3 mb-4" method="post">
        <input type="hidden" name="csrf" value="${sessionScope.csrf}">

        <h2 class="h5">Add a skill</h2>

        <div class="row g-2">

            <div class="col-md-4">
                <input class="form-control" name="name"
                       placeholder="Skill name" required>
            </div>

            <div class="col-md-3">
                <select class="form-select" name="type">
                    <option value="teach">I can teach</option>
                    <option value="learn">I want to learn</option>
                </select>
            </div>

            <div class="col-md-5">
                <input class="form-control" name="description"
                       placeholder="Short description">
            </div>

        </div>

        <button class="btn btn-primary mt-3">Save skill</button>
    </form>

    <div class="row g-3">

        <c:forEach items="${rows}" var="r">

            <div class="col-md-4">
                <div class="panel p-3 h-100">

                    <h3 class="h5">
                        <c:out value="${r.c2}"/>
                    </h3>

                    <span class="badge text-bg-info">
                        <c:out value="${r.c3}"/>
                    </span>

                    <p class="text-muted mt-2">
                        <c:out value="${r.c5}"/>
                    </p>

                    <form method="post">
                        <input type="hidden" name="csrf" value="${sessionScope.csrf}">
                        <input type="hidden" name="action" value="delete">
                        <input type="hidden" name="id" value="${r.c1}">

                        <button class="btn btn-sm btn-outline-danger">
                            Remove
                        </button>
                    </form>

                </div>
            </div>

        </c:forEach>

        <c:if test="${empty rows}">
            <div class="col-12">
                <div class="panel p-4 text-center">
                    No skills added yet.
                </div>
            </div>
        </c:if>

    </div>

</c:when>

<%-- COMMUNITY --%>

<c:when test="${module eq 'community'}">

    <form class="panel p-3 mb-4" method="post">
        <input type="hidden" name="csrf" value="${sessionScope.csrf}">

        <label class="form-label">Share with the community</label>

        <input class="form-control mb-2"
               name="category" placeholder="Category">

        <textarea class="form-control" name="content"
                  rows="3" maxlength="2000" required
                  placeholder="Ask a question, share a tip or celebrate progress..."></textarea>

        <button class="btn btn-primary mt-2">Publish post</button>
    </form>

    <c:forEach items="${rows}" var="r">

        <article class="panel p-3 mb-3">

            <div class="fw-semibold">
                <c:out value="${r.c2}"/>
                <span class="badge text-bg-light">
                    <c:out value="${r.c3}"/>
                </span>
            </div>

            <p class="mt-2 mb-2">
                <c:out value="${r.c4}"/>
            </p>

            <small class="text-muted">
                <c:out value="${r.c5}"/> •
                <c:out value="${r.c6}"/> likes
            </small>

        </article>

    </c:forEach>

</c:when>

<%-- RESOURCES --%>

<c:when test="${module eq 'resources'}">

    <form class="panel p-3 mb-4" method="post">
        <input type="hidden" name="csrf" value="${sessionScope.csrf}">

        <div class="row g-2">

            <div class="col-md-4">
                <input class="form-control" name="title"
                       placeholder="Resource title" required>
            </div>

            <div class="col-md-6">
                <input class="form-control" name="url"
                       type="url" placeholder="https://..." required>
            </div>

            <div class="col-md-2">
                <input class="form-control" name="category"
                       placeholder="Category">
            </div>

        </div>

        <button class="btn btn-primary mt-3">Share resource</button>
    </form>

    <div class="panel p-3">

        <c:forEach items="${rows}" var="r">

            <div class="resource-row">

                <div>
                    <strong><c:out value="${r.c2}"/></strong>
                    <div class="text-muted small">
                        <c:out value="${r.c4}"/>
                    </div>
                </div>

                <a href="<c:out value='${r.c3}'/>"
                   target="_blank" rel="noopener noreferrer">
                    Open resource →
                </a>

            </div>

        </c:forEach>

    </div>

</c:when>

<%-- NOTIFICATIONS --%>

<c:when test="${module eq 'notifications'}">

    <form method="post" class="mb-3">
        <input type="hidden" name="csrf" value="${sessionScope.csrf}">
        <input type="hidden" name="action" value="all">
        <button class="btn btn-outline-primary">
            Mark all as read
        </button>
    </form>

    <c:forEach items="${rows}" var="r">

        <div class="panel p-3 mb-2 d-flex justify-content-between">

            <div>
                <c:out value="${r.c2}"/>
                <div class="small text-muted">
                    <c:out value="${r.c5}"/>
                </div>
            </div>

            <c:if test="${not r.c4}">
                <form method="post">
                    <input type="hidden" name="csrf" value="${sessionScope.csrf}">
                    <input type="hidden" name="action" value="${r.c1}">

                    <button class="btn btn-sm btn-outline-secondary">
                        Mark read
                    </button>
                </form>
            </c:if>

        </div>

    </c:forEach>

</c:when>

<%-- REQUESTS --%>

<c:when test="${module eq 'requests'}">

    <c:forEach items="${rows}" var="r">

        <div class="panel p-3 mb-2">

            <strong><c:out value="${r.c2}"/></strong>
            • <c:out value="${r.c3}"/>

            <span class="badge text-bg-light ms-2">
                <c:out value="${r.c4}"/>
            </span>

            <c:if test="${r.c4 eq 'PENDING'}">

                <div class="d-flex gap-2 mt-2">

                    <form method="post">
                        <input type="hidden" name="csrf" value="${sessionScope.csrf}">
                        <input type="hidden" name="id" value="${r.c1}">
                        <input type="hidden" name="action" value="ACCEPTED">

                        <button class="btn btn-sm btn-outline-success">
                            Accept
                        </button>
                    </form>

                    <form method="post">
                        <input type="hidden" name="csrf" value="${sessionScope.csrf}">
                        <input type="hidden" name="id" value="${r.c1}">
                        <input type="hidden" name="action" value="REJECTED">

                        <button class="btn btn-sm btn-outline-danger">
                            Reject
                        </button>
                    </form>

                </div>

            </c:if>

        </div>

    </c:forEach>

</c:when>

<%-- SESSIONS --%>

<c:when test="${module eq 'sessions'}">

    <c:forEach items="${rows}" var="r">

        <div class="panel p-3 mb-2">

            <strong><c:out value="${r.c2}"/></strong>

            <div class="text-muted">
                <c:out value="${r.c3}"/> •
                <c:out value="${r.c4}"/> minutes •
                <c:out value="${r.c5}"/>
            </div>

            <c:if test="${not empty r.c6}">
                <a class="btn btn-sm btn-success mt-2"
                   href="<c:out value='${r.c6}'/>"
                   target="_blank" rel="noopener noreferrer">
                    Join meeting
                </a>
            </c:if>

            <c:if test="${r.c5 eq 'SCHEDULED'}">

                <form method="post" class="mt-2">
                    <input type="hidden" name="csrf" value="${sessionScope.csrf}">
                    <input type="hidden" name="id" value="${r.c1}">
                    <input type="hidden" name="action" value="cancel">

                    <button class="btn btn-sm btn-outline-danger">
                        Cancel session
                    </button>
                </form>

                <form method="post" class="mt-2">
                    <input type="hidden" name="csrf" value="${sessionScope.csrf}">
                    <input type="hidden" name="id" value="${r.c1}">

                    <input class="form-control form-control-sm d-inline-block w-auto"
                           name="meetingLink" type="url"
                           placeholder="Google Meet URL">

                    <button class="btn btn-sm btn-outline-primary">
                        Save meeting link
                    </button>
                </form>

            </c:if>

        </div>

    </c:forEach>

</c:when>

<%-- PARTNERS --%>

<c:when test="${module eq 'partners'}">

    <form class="mb-3" method="get">
        <input class="form-control" name="q"
               value="<c:out value='${param.q}'/>"
               placeholder="Search students by name or profile">

        <button class="btn btn-primary mt-2">Search</button>
    </form>

    <c:forEach items="${rows}" var="r">

        <div class="panel p-3 mb-2">

            <strong><c:out value="${r.c2}"/></strong>

            <div class="text-muted">
                <c:out value="${r.c3}"/>
            </div>

            <p><c:out value="${r.c4}"/></p>

        </div>

    </c:forEach>

</c:when>

<%-- WALLET --%>

<c:when test="${module eq 'wallet'}">

    <c:choose>

        <c:when test="${not empty rows}">
            <c:forEach items="${rows}" var="r">

                <div class="panel p-4">
                    <div class="eyebrow">CURRENT SKILL COINS</div>

                    <div class="display-4">
                        <c:out value="${r.c1}"/>
                    </div>

                    <p class="text-muted">
                        Your current Skill Coins balance.
                    </p>
                </div>

            </c:forEach>
        </c:when>

        <c:otherwise>
            <div class="panel p-4">
                Your wallet balance is currently 0 coins.
            </div>
        </c:otherwise>

    </c:choose>

</c:when>



<c:when test="${module eq 'achievements'}">

    <div class="panel p-3">

        <h2 class="h5 mb-3">My Certificates</h2>

        <c:forEach items="${rows}" var="r">

            <div class="resource-row">

                <div>
                    <strong>
                        <c:out value="${r.c2}"/>
                    </strong>

                    <div class="small text-muted">
                        Certificate:
                        <c:out value="${r.c1}"/>
                    </div>
                </div>

                <span class="text-muted">
                    <c:out value="${r.c3}"/>
                </span>

            </div>

        </c:forEach>

        <c:if test="${empty rows}">
            <p class="text-muted">
                No certificates available yet.
            </p>
        </c:if>

    </div>

</c:when>

</c:choose>

</main>
</div>
</div>

</body>
</html>

