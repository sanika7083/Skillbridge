
<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>

<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">

<title><c:out value="${module}"/> | SkillBridge</title>

<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
<link href="${pageContext.request.contextPath}/css/app.css" rel="stylesheet">

<style>
.module-content {
    max-width: 1200px;
    margin: auto;
}
.profile-photo {
    width: 104px;
    height: 104px;
    object-fit: cover;
    border-radius: 50%;
    border: 3px solid #c59b55;
}
.profile-placeholder {
    width: 104px;
    height: 104px;
    border-radius: 50%;
    background: #10243a;
    color: white;
    display: grid;
    place-items: center;
    font-size: 34px;
    font-weight: 700;
}
.achievement-card {
    border: 1px solid rgba(16,36,58,.09);
    transition: transform .2s ease, box-shadow .2s ease;
}
.achievement-card:hover {
    transform: translateY(-3px);
    box-shadow: 0 12px 30px rgba(16,36,58,.09);
}
.achievement-icon {
    width: 58px;
    height: 58px;
    border-radius: 16px;
    background: #f7f8f5;
    display: grid;
    place-items: center;
    font-size: 30px;
}
.resource-row {
    display: flex;
    justify-content: space-between;
    align-items: center;
    gap: 15px;
    padding: 14px 0;
    border-bottom: 1px solid rgba(16,36,58,.08);
}
.resource-row:last-child {
    border-bottom: 0;
}
</style>
</head>

<body>

<nav class="navbar navbar-expand-lg px-3">
    <a class="navbar-brand brand"
       href="${pageContext.request.contextPath}/app/dashboard">
        <img class="brand-logo"
             src="${pageContext.request.contextPath}/assets/logo.png"
             alt="SkillBridge">
    </a>

    <div class="ms-auto d-flex align-items-center gap-2">
        <span class="me-2 text-muted">
            <c:out value="${sessionScope.userName}"/>
        </span>

        <form class="d-inline"
              method="post"
              action="${pageContext.request.contextPath}/logout">

            <input type="hidden"
                   name="csrf"
                   value="${sessionScope.csrf}">

            <button class="btn btn-outline-secondary btn-sm">
                Log out
            </button>
        </form>
    </div>
</nav>

<div class="container-fluid">
<div class="row">

<aside class="col-lg-2 sidebar p-3">

    <a href="${pageContext.request.contextPath}/app/dashboard">
        Overview
    </a>

    <a href="${pageContext.request.contextPath}/app/profile">
        My profile
    </a>

    <a href="${pageContext.request.contextPath}/app/skills">
        My skills
    </a>

    <a href="${pageContext.request.contextPath}/app/partners">
        Find partners
    </a>

    <a href="${pageContext.request.contextPath}/app/requests">
        Learning requests
    </a>

    <a href="${pageContext.request.contextPath}/app/sessions">
        Sessions
    </a>

    <a href="${pageContext.request.contextPath}/app/community">
        Community
    </a>

    <a href="${pageContext.request.contextPath}/app/resources">
        Resources
    </a>

    <a href="${pageContext.request.contextPath}/app/notifications">
        Notifications
    </a>

    <a href="${pageContext.request.contextPath}/app/wallet">
        Wallet
    </a>

    <a href="${pageContext.request.contextPath}/app/achievements">
        Achievements
    </a>

    <a href="${pageContext.request.contextPath}/app/certificates">
        Certificates
    </a>

</aside>

<main class="col-lg-10 p-4">
<div class="module-content">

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

<!-- PROFILE -->

<c:when test="${module eq 'profile'}">

    <div class="panel p-4 mb-4">

        <div class="eyebrow">YOUR PERSONAL SPACE</div>

        <h2 class="h4 mb-1">My Profile</h2>

        <p class="text-muted mb-0">
            Keep your information updated so other learners
            can connect with you.
        </p>

    </div>

    <form class="panel p-4"
          method="post"
          enctype="multipart/form-data">

        <input type="hidden"
               name="csrf"
               value="${sessionScope.csrf}">

        <div class="row g-3">

            <div class="col-12">

                <label class="form-label fw-semibold">
                    Profile Photo
                </label>

                <div class="d-flex align-items-center gap-3 mb-3">

                    <c:choose>

                        <c:when test="${not empty rows[0].c8}">
                            <img class="profile-photo"
                                 src="<c:out value='${rows[0].c8}'/>"
                                 alt="Profile photo">
                        </c:when>

                        <c:otherwise>
                            <div class="profile-placeholder">
                                <c:choose>
    <c:when test="${not empty sessionScope.userName}">
        <c:out value="${fn:substring(sessionScope.userName,0,1)}"/>
    </c:when>
    <c:otherwise>S</c:otherwise>
</c:choose>
                            </div>
                        </c:otherwise>

                    </c:choose>

                    <div>
                        <div class="fw-semibold">
                            Update your profile picture
                        </div>

                        <small class="text-muted">
                            JPG or PNG. Maximum 2 MB.
                        </small>
                    </div>

                </div>

                <input class="form-control"
                       type="file"
                       name="photo"
                       accept=".jpg,.jpeg,.png,image/jpeg,image/png">

            </div>

            <div class="col-md-6">

                <label class="form-label">Full Name</label>

                <input class="form-control"
                       name="name"
                       maxlength="100"
                       value="<c:out value='${rows[0].c1}'/>"
                       required>

            </div>

            <div class="col-md-6">

                <label class="form-label">Email Address</label>

                <input class="form-control"
                       value="<c:out value='${rows[0].c2}'/>"
                       disabled>

            </div>

            <div class="col-md-6">

                <label class="form-label">Mobile Number</label>

                <input class="form-control"
                       name="mobile"
                       maxlength="15"
                       value="<c:out value='${rows[0].c3}'/>"
                       required>

            </div>

            <div class="col-md-6">

                <label class="form-label">College</label>

                <input class="form-control"
                       name="college"
                       maxlength="150"
                       value="<c:out value='${rows[0].c4}'/>"
                       required>

            </div>

            <div class="col-md-6">

                <label class="form-label">Course</label>

                <input class="form-control"
                       name="course"
                       value="<c:out value='${rows[0].c5}'/>">

            </div>

            <div class="col-md-6">

                <label class="form-label">Academic Year</label>

                <input class="form-control"
                       name="year"
                       value="<c:out value='${rows[0].c6}'/>">

            </div>

            <div class="col-12">

                <label class="form-label">About Me</label>

                <textarea class="form-control"
                          name="about"
                          rows="4"
                          maxlength="2000"><c:out value="${rows[0].c7}"/></textarea>

            </div>

        </div>

        <button class="btn btn-primary mt-4">
            Save Profile
        </button>

    </form>

</c:when>


<!-- SKILLS -->

<c:when test="${module eq 'skills'}">

    <form class="panel p-3 mb-4" method="post">

        <input type="hidden"
               name="csrf"
               value="${sessionScope.csrf}">

        <h2 class="h5">Add a Skill</h2>

        <div class="row g-2">

            <div class="col-md-4">
                <input class="form-control"
                       name="name"
                       placeholder="Skill name"
                       required>
            </div>

            <div class="col-md-3">
                <select class="form-select" name="type">
                    <option value="teach">I can teach</option>
                    <option value="learn">I want to learn</option>
                </select>
            </div>

            <div class="col-md-5">
                <input class="form-control"
                       name="description"
                       placeholder="Short description">
            </div>

        </div>

        <button class="btn btn-primary mt-3">
            Save Skill
        </button>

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

                        <input type="hidden"
                               name="csrf"
                               value="${sessionScope.csrf}">

                        <input type="hidden"
                               name="action"
                               value="delete">

                        <input type="hidden"
                               name="id"
                               value="${r.c1}">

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


<!-- COMMUNITY -->

<c:when test="${module eq 'community'}">

    <form class="panel p-3 mb-4" method="post">

        <input type="hidden"
               name="csrf"
               value="${sessionScope.csrf}">

        <label class="form-label">
            Share with the community
        </label>

        <input class="form-control mb-2"
               name="category"
               placeholder="Category">

        <textarea class="form-control"
                  name="content"
                  rows="3"
                  maxlength="2000"
                  required
                  placeholder="Ask a question, share a tip or celebrate progress..."></textarea>

        <button class="btn btn-primary mt-2">
            Publish Post
        </button>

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
                <c:out value="${r.c5}"/>
                •
                <c:out value="${r.c6}"/> likes
            </small>

        </article>

    </c:forEach>

    <c:if test="${empty rows}">
        <div class="panel p-4 text-center">
            No community posts available yet.
        </div>
    </c:if>

</c:when>


<!-- RESOURCES -->

<c:when test="${module eq 'resources'}">

    <form class="panel p-3 mb-4" method="post">

        <input type="hidden"
               name="csrf"
               value="${sessionScope.csrf}">

        <div class="row g-2">

            <div class="col-md-4">
                <input class="form-control"
                       name="title"
                       placeholder="Resource title"
                       required>
            </div>

            <div class="col-md-6">
                <input class="form-control"
                       name="url"
                       type="url"
                       placeholder="https://..."
                       required>
            </div>

            <div class="col-md-2">
                <input class="form-control"
                       name="category"
                       placeholder="Category">
            </div>

        </div>

        <button class="btn btn-primary mt-3">
            Share Resource
        </button>

    </form>

    <div class="panel p-3">

        <c:forEach items="${rows}" var="r">

            <div class="resource-row">

                <div>
                    <strong>
                        <c:out value="${r.c2}"/>
                    </strong>

                    <div class="text-muted small">
                        <c:out value="${r.c4}"/>
                    </div>
                </div>

                <a href="<c:out value='${r.c3}'/>"
                   target="_blank"
                   rel="noopener noreferrer">
                    Open Resource →
                </a>

            </div>

        </c:forEach>

        <c:if test="${empty rows}">
            <p class="text-muted mb-0">
                No resources shared yet.
            </p>
        </c:if>

    </div>

</c:when>


<!-- NOTIFICATIONS -->

<c:when test="${module eq 'notifications'}">

    <form method="post" class="mb-3">

        <input type="hidden"
               name="csrf"
               value="${sessionScope.csrf}">

        <input type="hidden"
               name="action"
               value="all">

        <button class="btn btn-outline-primary">
            Mark All as Read
        </button>

    </form>

    <c:forEach items="${rows}" var="r">

        <div class="panel p-3 mb-2 d-flex justify-content-between align-items-center">

            <div>

                <c:out value="${r.c2}"/>

                <div class="small text-muted">
                    <c:out value="${r.c5}"/>
                </div>

            </div>

            <c:if test="${not r.c4}">

                <form method="post">

                    <input type="hidden"
                           name="csrf"
                           value="${sessionScope.csrf}">

                    <input type="hidden"
                           name="action"
                           value="${r.c1}">

                    <button class="btn btn-sm btn-outline-secondary">
                        Mark Read
                    </button>

                </form>

            </c:if>

        </div>

    </c:forEach>

    <c:if test="${empty rows}">
        <div class="panel p-4 text-center">
            You have no notifications.
        </div>
    </c:if>

</c:when>


<!-- REQUESTS -->

<c:when test="${module eq 'requests'}">

    <c:forEach items="${rows}" var="r">

        <div class="panel p-3 mb-2">

            <strong>
                <c:out value="${r.c2}"/>
            </strong>

            •
            <c:out value="${r.c3}"/>

            <span class="badge text-bg-light ms-2">
                <c:out value="${r.c4}"/>
            </span>

            <c:if test="${r.c4 eq 'PENDING'}">

                <div class="d-flex gap-2 mt-3">

                    <form method="post">

                        <input type="hidden"
                               name="csrf"
                               value="${sessionScope.csrf}">

                        <input type="hidden"
                               name="id"
                               value="${r.c1}">

                        <input type="hidden"
                               name="action"
                               value="ACCEPTED">

                        <button class="btn btn-sm btn-outline-success">
                            Accept
                        </button>

                    </form>

                    <form method="post">

                        <input type="hidden"
                               name="csrf"
                               value="${sessionScope.csrf}">

                        <input type="hidden"
                               name="id"
                               value="${r.c1}">

                        <input type="hidden"
                               name="action"
                               value="REJECTED">

                        <button class="btn btn-sm btn-outline-danger">
                            Reject
                        </button>

                    </form>

                </div>

            </c:if>

        </div>

    </c:forEach>

    <c:if test="${empty rows}">
        <div class="panel p-4 text-center">
            No learning requests available.
        </div>
    </c:if>

</c:when>


<!-- SESSIONS -->

<c:when test="${module eq 'sessions'}">

    <c:forEach items="${rows}" var="r">

        <div class="panel p-3 mb-2">

            <strong>
                <c:out value="${r.c2}"/>
            </strong>

            <div class="text-muted">
                <c:out value="${r.c3}"/>
                •
                <c:out value="${r.c4}"/> minutes
                •
                <c:out value="${r.c5}"/>
            </div>

            <c:if test="${not empty r.c6}">

                <a class="btn btn-sm btn-success mt-2"
                   href="<c:out value='${r.c6}'/>"
                   target="_blank"
                   rel="noopener noreferrer">
                    Join Meeting
                </a>

            </c:if>

            <c:if test="${r.c5 eq 'SCHEDULED'}">

                <form method="post" class="mt-2">

                    <input type="hidden"
                           name="csrf"
                           value="${sessionScope.csrf}">

                    <input type="hidden"
                           name="id"
                           value="${r.c1}">

                    <input type="hidden"
                           name="action"
                           value="cancel">

                    <button class="btn btn-sm btn-outline-danger">
                        Cancel Session
                    </button>

                </form>

                <form method="post" class="mt-2">

                    <input type="hidden"
                           name="csrf"
                           value="${sessionScope.csrf}">

                    <input type="hidden"
                           name="id"
                           value="${r.c1}">

                    <input class="form-control form-control-sm d-inline-block w-auto"
                           name="meetingLink"
                           type="url"
                           placeholder="Google Meet URL">

                    <button class="btn btn-sm btn-outline-primary">
                        Save Meeting Link
                    </button>

                </form>

            </c:if>

        </div>

    </c:forEach>

    <c:if test="${empty rows}">
        <div class="panel p-4 text-center">
            No sessions available yet.
        </div>
    </c:if>

</c:when>


<!-- PARTNERS -->

<c:when test="${module eq 'partners'}">

    <form class="mb-3" method="get">

        <input class="form-control"
               name="q"
               value="<c:out value='${param.q}'/>"
               placeholder="Search students by name or profile">

        <button class="btn btn-primary mt-2">
            Search
        </button>

    </form>

    <c:forEach items="${rows}" var="r">

        <div class="panel p-3 mb-2">

            <strong>
                <c:out value="${r.c2}"/>
            </strong>

            <div class="text-muted">
                <c:out value="${r.c3}"/>
            </div>

            <p class="mb-0">
                <c:out value="${r.c4}"/>
            </p>

        </div>

    </c:forEach>

    <c:if test="${empty rows}">
        <div class="panel p-4 text-center">
            No matching learning partners found.
        </div>
    </c:if>

</c:when>


<!-- WALLET -->

<c:when test="${module eq 'wallet'}">

    <div class="panel p-4">

        <div class="eyebrow">
            CURRENT SKILL COINS
        </div>

        <c:choose>

            <c:when test="${not empty rows}">

                <div class="display-4 fw-bold">
                    <c:out value="${rows[0].c1}"/>
                </div>

            </c:when>

            <c:otherwise>

                <div class="display-4 fw-bold">
                    0
                </div>

            </c:otherwise>

        </c:choose>

        <p class="text-muted mb-0">
            Your current Skill Coins balance.
            Keep sharing knowledge and growing together.
        </p>

    </div>

</c:when>


<!-- ACHIEVEMENTS -->

<c:when test="${module eq 'achievements'}">

    <div class="panel p-4 mb-4">

        <div class="eyebrow">
            YOUR LEARNING JOURNEY
        </div>

        <h2 class="h4 mb-2">
            Achievements & Badges
        </h2>

        <p class="text-muted mb-0">
            Every step forward deserves recognition.
            Complete activities to unlock achievements
            and earn Skill Coins.
        </p>

    </div>

    <div class="row g-3">

        <c:forEach items="${rows}" var="r">

            <div class="col-md-6 col-xl-4">

                <div class="panel achievement-card p-4 h-100">

                    <div class="d-flex justify-content-between align-items-start">

                        <div class="achievement-icon">
                            <c:out value="${r.c1}"/>
                        </div>

                        <c:choose>

                            <c:when test="${r.c7}">
                                <span class="badge text-bg-success">
                                    UNLOCKED
                                </span>
                            </c:when>

                            <c:otherwise>
                                <span class="badge text-bg-light">
                                    IN PROGRESS
                                </span>
                            </c:otherwise>

                        </c:choose>

                    </div>

                    <h3 class="h5 mt-3">
                        <c:out value="${r.c2}"/>
                    </h3>

                    <p class="text-muted small">
                        <c:out value="${r.c3}"/>
                    </p>

                    

                    <div class="d-flex justify-content-between small mb-2">

                        <span>Progress</span>

                        <strong>
                            <c:out value="${progress}"/>
                            /
                            <c:out value="${target}"/>
                        </strong>

                    </div>
                <c:set var="progress" value="${r.c5}"/>
<c:set var="target" value="${r.c6}"/>
<c:set var="percentage" value="${target gt 0 ? (progress * 100.0 / target) : 0}"/>
<c:set var="percentage" value="${percentage gt 100 ? 100 : percentage}"/>

                    <div class="progress" style="height:8px;">

                        <div class="progress-bar"
                             role="progressbar"
                             style="width:${percentage}%;"
                             aria-valuenow="${progress}"
                             aria-valuemin="0"
                             aria-valuemax="${target}">
                        </div>

                    </div>

                    <div class="mt-3 fw-semibold">

                        <span class="text-muted">
                            Reward:
                        </span>

                        <c:out value="${r.c4}"/>
                        Skill Coins

                    </div>

                    <c:if test="${r.c7 and not empty r.c8}">

                        <div class="small text-success mt-2">
                            Unlocked:
                            <c:out value="${r.c8}"/>
                        </div>

                    </c:if>

                </div>

            </div>

        </c:forEach>

        <c:if test="${empty rows}">

            <div class="col-12">

                <div class="panel p-4 text-center">

                    <h3 class="h5">
                        Your journey starts here!
                    </h3>

                    <p class="text-muted mb-0">
                        Complete learning activities to earn
                        your first achievement.
                    </p>

                </div>

            </div>

        </c:if>

    </div>

</c:when>

</c:choose>

</div>
</main>

</div>
</div>

</body>
</html>
