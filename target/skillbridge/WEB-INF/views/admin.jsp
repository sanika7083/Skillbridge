<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<!doctype html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Admin Console | SkillBridge</title>
<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
<link href="${pageContext.request.contextPath}/css/app.css?v=20261231-admin1" rel="stylesheet">
</head>

<body class="admin-body">

<nav class="navbar admin-navbar px-3 px-lg-4">
    <a class="navbar-brand" href="${pageContext.request.contextPath}/app/admin/overview">
        <img class="brand-logo" src="${pageContext.request.contextPath}/assets/logo.png" alt="SkillBridge">
    </a>

    <div class="ms-auto d-flex align-items-center gap-3">
        <span class="admin-role-label">ADMIN CONSOLE</span>
        <span class="text-muted small">
            <c:out value="${sessionScope.userName}"/>
        </span>
        <form method="post" action="${pageContext.request.contextPath}/logout">
            <input type="hidden" name="csrf" value="${sessionScope.csrf}">
            <button class="btn btn-outline-secondary btn-sm">Log out</button>
        </form>
    </div>
</nav>

<div class="container-fluid">
<div class="row">

<aside class="col-lg-2 admin-sidebar">
    <div class="admin-sidebar-label">MANAGEMENT</div>

    <a class="${section eq 'overview' ? 'active' : ''}"
       href="${pageContext.request.contextPath}/app/admin/overview">
       <span>◫</span> Overview
    </a>

    <a class="${section eq 'users' ? 'active' : ''}"
       href="${pageContext.request.contextPath}/app/admin/users">
       <span>♙</span> Users
    </a>

    <a class="${section eq 'skills' ? 'active' : ''}"
       href="${pageContext.request.contextPath}/app/admin/skills">
       <span>◇</span> Skills
    </a>

    <a class="${section eq 'requests' ? 'active' : ''}"
       href="${pageContext.request.contextPath}/app/admin/requests">
       <span>⇄</span> Requests
    </a>

    <a class="${section eq 'sessions' ? 'active' : ''}"
       href="${pageContext.request.contextPath}/app/admin/sessions">
       <span>◷</span> Sessions
    </a>

    <a class="${section eq 'community' ? 'active' : ''}"
       href="${pageContext.request.contextPath}/app/admin/community">
       <span>◎</span> Community
    </a>

    <a class="${section eq 'resources' ? 'active' : ''}"
       href="${pageContext.request.contextPath}/app/admin/resources">
       <span>▤</span> Resources
    </a>

    <a class="${section eq 'certificates' ? 'active' : ''}"
       href="${pageContext.request.contextPath}/app/admin/certificates">
       <span>✧</span> Certificates
    </a>

    <div class="admin-sidebar-bottom">
        <a href="${pageContext.request.contextPath}/app/dashboard">
            ← Student workspace
        </a>
    </div>
</aside>

<main class="col-lg-10 admin-main">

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

    <header class="admin-heading">
        <div>
            <div class="eyebrow">SKILLBRIDGE / ADMINISTRATION</div>
            <h1>
                <c:choose>
                    <c:when test="${section eq 'overview'}">Platform overview</c:when>
                    <c:otherwise>
                        <c:out value="${section}"/>
                    </c:otherwise>
                </c:choose>
            </h1>
            <p>Monitor platform activity and manage the learning community.</p>
        </div>
        <span class="admin-live"><span></span> Admin access active</span>
    </header>

    <c:if test="${section eq 'overview'}">

        <div class="admin-welcome">
            <div>
                <div class="eyebrow">CONTROL CENTRE</div>
                <h2>Build a better learning community.</h2>
                <p>Review platform activity, support learners and keep SkillBridge organised.</p>
            </div>
            <div class="admin-welcome-mark">SB</div>
        </div>

        <div class="row g-3 admin-stat-grid">

            <div class="col-sm-6 col-xl-3">
                <div class="admin-stat-card">
                    <div class="admin-stat-top"><span>Total users</span><span>♙</span></div>
                    <div class="admin-stat-number">${stats.users}</div>
                    <div class="admin-stat-foot">Registered members</div>
                </div>
            </div>

            <div class="col-sm-6 col-xl-3">
                <div class="admin-stat-card">
                    <div class="admin-stat-top"><span>Skills</span><span>◇</span></div>
                    <div class="admin-stat-number">${stats.skills}</div>
                    <div class="admin-stat-foot">Shared learning skills</div>
                </div>
            </div>

            <div class="col-sm-6 col-xl-3">
                <div class="admin-stat-card">
                    <div class="admin-stat-top"><span>Requests</span><span>⇄</span></div>
                    <div class="admin-stat-number">${stats.requests}</div>
                    <div class="admin-stat-foot">Learning connections</div>
                </div>
            </div>

            <div class="col-sm-6 col-xl-3">
                <div class="admin-stat-card">
                    <div class="admin-stat-top"><span>Sessions</span><span>◷</span></div>
                    <div class="admin-stat-number">${stats.sessions}</div>
                    <div class="admin-stat-foot">Learning sessions</div>
                </div>
            </div>

            <div class="col-sm-6 col-xl-3">
                <div class="admin-stat-card">
                    <div class="admin-stat-top"><span>Community posts</span><span>◎</span></div>
                    <div class="admin-stat-number">${stats.posts}</div>
                    <div class="admin-stat-foot">Published discussions</div>
                </div>
            </div>

            <div class="col-sm-6 col-xl-3">
                <div class="admin-stat-card">
                    <div class="admin-stat-top"><span>Resources</span><span>▤</span></div>
                    <div class="admin-stat-number">${stats.resources}</div>
                    <div class="admin-stat-foot">Shared resources</div>
                </div>
            </div>

            <div class="col-sm-6 col-xl-3">
                <div class="admin-stat-card">
                    <div class="admin-stat-top"><span>Certificates</span><span>✧</span></div>
                    <div class="admin-stat-number">${stats.certificates}</div>
                    <div class="admin-stat-foot">Issued certificates</div>
                </div>
            </div>

            <div class="col-sm-6 col-xl-3">
                <div class="admin-stat-card">
                    <div class="admin-stat-top"><span>Administrators</span><span>♜</span></div>
                    <div class="admin-stat-number">${stats.admins}</div>
                    <div class="admin-stat-foot">Admin accounts</div>
                </div>
            </div>

        </div>

        <div class="row g-3 mt-1">

            <div class="col-xl-7">
                <div class="admin-panel h-100">
                    <div class="admin-panel-heading">
                        <div>
                            <h2>Platform management</h2>
                            <p>Open a section to review its records.</p>
                        </div>
                    </div>

                    <div class="admin-management-grid">
                        <a href="${pageContext.request.contextPath}/app/admin/users">
                            <strong>Users</strong><span>Review member accounts →</span>
                        </a>
                        <a href="${pageContext.request.contextPath}/app/admin/skills">
                            <strong>Skills</strong><span>Explore skill listings →</span>
                        </a>
                        <a href="${pageContext.request.contextPath}/app/admin/requests">
                            <strong>Requests</strong><span>Review learning requests →</span>
                        </a>
                        <a href="${pageContext.request.contextPath}/app/admin/sessions">
                            <strong>Sessions</strong><span>Monitor scheduled sessions →</span>
                        </a>
                        <a href="${pageContext.request.contextPath}/app/admin/community">
                            <strong>Community</strong><span>Review discussions →</span>
                        </a>
                        <a href="${pageContext.request.contextPath}/app/admin/resources">
                            <strong>Resources</strong><span>Review shared resources →</span>
                        </a>
                        <a href="${pageContext.request.contextPath}/app/admin/certificates">
                            <strong>Certificates</strong><span>Review issued certificates →</span>
                        </a>
                    </div>
                </div>
            </div>

            <div class="col-xl-5">
                <div class="admin-panel h-100">
                    <div class="admin-panel-heading">
                        <div>
                            <h2>Platform announcement</h2>
                            <p>Send an update to all registered users.</p>
                        </div>
                    </div>

                    <form method="post"
                          action="${pageContext.request.contextPath}/app/admin/overview"
                          class="admin-announcement-form">

                        <input type="hidden" name="csrf" value="${sessionScope.csrf}">
                        <input type="hidden" name="action" value="broadcast">

                        <label class="form-label" for="announcementTitle">Announcement title</label>
                        <input class="form-control" id="announcementTitle"
                               name="title" maxlength="150" required
                               placeholder="Important platform update">

                        <label class="form-label mt-3" for="announcementMessage">Message</label>
                        <textarea class="form-control" id="announcementMessage"
                                  name="message" rows="5" maxlength="2000"
                                  required placeholder="Write your announcement..."></textarea>

                        <button class="btn btn-primary mt-3 w-100">
                            Send announcement
                        </button>
                    </form>
                </div>
            </div>

        </div>
    </c:if>

    <c:if test="${section eq 'users'}">
        <div class="admin-panel">
            <div class="admin-panel-heading">
                <div><h2>Registered users</h2><p>Latest 200 member records.</p></div>
                <span class="admin-count">${rows.size()} records</span>
            </div>
            <div class="table-responsive">
                <table class="table admin-table">
                    <thead><tr>
                        <th>ID</th><th>Name</th><th>Email</th>
                        <th>Mobile</th><th>College</th><th>Role</th><th>Joined</th>
                    </tr></thead>
                    <tbody>
                    <c:forEach items="${rows}" var="r">
                        <tr>
                            <td><c:out value="${r.id}"/></td>
                            <td><strong><c:out value="${r.full_name}"/></strong></td>
                            <td><c:out value="${r.email}"/></td>
                            <td><c:out value="${r.mobile}"/></td>
                            <td><c:out value="${r.college}"/></td>
                            <td><span class="admin-pill"><c:out value="${r.role}"/></span></td>
                            <td><c:out value="${r.created_at}"/></td>
                        </tr>
                    </c:forEach>
                    </tbody>
                </table>
            </div>
            <c:if test="${empty rows}"><p class="admin-empty">No users found.</p></c:if>
        </div>
    </c:if>

    <c:if test="${section eq 'skills'}">
        <div class="admin-panel">
            <div class="admin-panel-heading">
                <div><h2>Skill directory</h2><p>Skills shared by registered members.</p></div>
                <span class="admin-count">${rows.size()} records</span>
            </div>
            <div class="table-responsive">
                <table class="table admin-table">
                    <thead><tr><th>ID</th><th>Skill</th><th>Type</th><th>Member</th><th>Email</th><th>Created</th></tr></thead>
                    <tbody>
                    <c:forEach items="${rows}" var="r">
                        <tr>
                            <td><c:out value="${r.id}"/></td>
                            <td><strong><c:out value="${r.skill_name}"/></strong></td>
                            <td><span class="admin-pill"><c:out value="${r.skill_type}"/></span></td>
                            <td><c:out value="${r.full_name}"/></td>
                            <td><c:out value="${r.email}"/></td>
                            <td><c:out value="${r.created_at}"/></td>
                        </tr>
                    </c:forEach>
                    </tbody>
                </table>
            </div>
            <c:if test="${empty rows}"><p class="admin-empty">No skills found.</p></c:if>
        </div>
    </c:if>

    <c:if test="${section eq 'requests'}">
        <div class="admin-panel">
            <div class="admin-panel-heading">
                <div><h2>Learning requests</h2><p>Monitor peer-to-peer learning connections.</p></div>
                <span class="admin-count">${rows.size()} records</span>
            </div>
            <div class="table-responsive">
                <table class="table admin-table">
                    <thead><tr><th>ID</th><th>Requester</th><th>Receiver</th><th>Skill</th><th>Status</th><th>Action</th></tr></thead>
                    <tbody>
                    <c:forEach items="${rows}" var="r">
                        <tr>
                            <td><c:out value="${r.id}"/></td>
                            <td><c:out value="${r.requester}"/></td>
                            <td><c:out value="${r.receiver}"/></td>
                            <td><c:out value="${r.skill}"/></td>
                            <td><span class="admin-pill"><c:out value="${r.status}"/></span></td>
                            <td>
                                <c:if test="${r.status eq 'pending' or r.status eq 'accepted'}">
                                    <form method="post" action="${pageContext.request.contextPath}/app/admin/requests">
                                        <input type="hidden" name="csrf" value="${sessionScope.csrf}">
                                        <input type="hidden" name="action" value="cancel-request">
                                        <input type="hidden" name="id" value="${r.id}">
                                        <button class="btn btn-sm btn-outline-danger"
                                                onclick="return confirm('Cancel this request?')">
                                            Cancel
                                        </button>
                                    </form>
                                </c:if>
                            </td>
                        </tr>
                    </c:forEach>
                    </tbody>
                </table>
            </div>
            <c:if test="${empty rows}"><p class="admin-empty">No requests found.</p></c:if>
        </div>
    </c:if>

    <c:if test="${section eq 'sessions'}">
        <div class="admin-panel">
            <div class="admin-panel-heading">
                <div><h2>Learning sessions</h2><p>Scheduled and completed peer-learning sessions.</p></div>
                <span class="admin-count">${rows.size()} records</span>
            </div>
            <div class="table-responsive">
                <table class="table admin-table">
                    <thead><tr><th>ID</th><th>Skill</th><th>Requester</th><th>Receiver</th><th>Date</th><th>Time</th><th>Duration</th><th>Status</th><th>Action</th></tr></thead>
                    <tbody>
                    <c:forEach items="${rows}" var="r">
                        <tr>
                            <td><c:out value="${r.id}"/></td>
                            <td><c:out value="${r.skill}"/></td>
                            <td><c:out value="${r.requester}"/></td>
                            <td><c:out value="${r.receiver}"/></td>
                            <td><c:out value="${r.session_date}"/></td>
                            <td><c:out value="${r.session_time}"/></td>
                            <td><c:out value="${r.duration_minutes}"/> min</td>
                            <td><span class="admin-pill"><c:out value="${r.status}"/></span></td>
                            <td>
                                <c:if test="${r.status eq 'scheduled'}">
                                    <form method="post" action="${pageContext.request.contextPath}/app/admin/sessions">
                                        <input type="hidden" name="csrf" value="${sessionScope.csrf}">
                                        <input type="hidden" name="action" value="cancel-session">
                                        <input type="hidden" name="id" value="${r.id}">
                                        <button class="btn btn-sm btn-outline-danger"
                                                onclick="return confirm('Cancel this session?')">
                                            Cancel
                                        </button>
                                    </form>
                                </c:if>
                            </td>
                        </tr>
                    </c:forEach>
                    </tbody>
                </table>
            </div>
            <c:if test="${empty rows}"><p class="admin-empty">No sessions found.</p></c:if>
        </div>
    </c:if>

    <c:if test="${section eq 'community'}">
        <div class="admin-panel">
            <div class="admin-panel-heading">
                <div><h2>Community activity</h2><p>Published posts and engagement.</p></div>
                <span class="admin-count">${rows.size()} records</span>
            </div>
            <div class="table-responsive">
                <table class="table admin-table">
                    <thead><tr><th>ID</th><th>Member</th><th>Category</th><th>Post</th><th>Likes</th><th>Created</th></tr></thead>
                    <tbody>
                    <c:forEach items="${rows}" var="r">
                        <tr>
                            <td><c:out value="${r.id}"/></td>
                            <td><c:out value="${r.full_name}"/></td>
                            <td><c:out value="${r.category}"/></td>
                            <td class="admin-content-cell"><c:out value="${r.content}"/></td>
                            <td><c:out value="${r.likes}"/></td>
                            <td><c:out value="${r.created_at}"/></td>
                        </tr>
                    </c:forEach>
                    </tbody>
                </table>
            </div>
            <c:if test="${empty rows}"><p class="admin-empty">No community posts found.</p></c:if>
        </div>
    </c:if>

    <c:if test="${section eq 'resources'}">
        <div class="admin-panel">
            <div class="admin-panel-heading">
                <div><h2>Learning resources</h2><p>Resources shared by members.</p></div>
                <span class="admin-count">${rows.size()} records</span>
            </div>
            <div class="table-responsive">
                <table class="table admin-table">
                    <thead><tr><th>ID</th><th>Title</th><th>Category</th><th>Shared by</th><th>Resource</th><th>Created</th></tr></thead>
                    <tbody>
                    <c:forEach items="${rows}" var="r">
                        <tr>
                            <td><c:out value="${r.id}"/></td>
                            <td><strong><c:out value="${r.title}"/></strong></td>
                            <td><c:out value="${r.category}"/></td>
                            <td><c:out value="${r.full_name}"/></td>
                            <td><a href="<c:out value='${r.resource_url}'/>" target="_blank" rel="noopener noreferrer">Open resource ↗</a></td>
                            <td><c:out value="${r.created_at}"/></td>
                        </tr>
                    </c:forEach>
                    </tbody>
                </table>
            </div>
            <c:if test="${empty rows}"><p class="admin-empty">No resources found.</p></c:if>
        </div>
    </c:if>

    <c:if test="${section eq 'certificates'}">
        <div class="admin-panel">
            <div class="admin-panel-heading">
                <div><h2>Issued certificates</h2><p>Certificate issuance records.</p></div>
                <span class="admin-count">${rows.size()} records</span>
            </div>
            <div class="table-responsive">
                <table class="table admin-table">
                    <thead><tr><th>ID</th><th>Certificate code</th><th>Skill</th><th>Student</th><th>Email</th><th>Completion</th><th>Issued</th></tr></thead>
                    <tbody>
                    <c:forEach items="${rows}" var="r">
                        <tr>
                            <td><c:out value="${r.id}"/></td>
                            <td><strong><c:out value="${r.certificate_code}"/></strong></td>
                            <td><c:out value="${r.skill_name}"/></td>
                            <td><c:out value="${r.full_name}"/></td>
                            <td><c:out value="${r.email}"/></td>
                            <td><c:out value="${r.completion_date}"/></td>
                            <td><c:out value="${r.issued_at}"/></td>
                        </tr>
                    </c:forEach>
                    </tbody>
                </table>
            </div>
            <c:if test="${empty rows}"><p class="admin-empty">No certificates found.</p></c:if>
        </div>
    </c:if>

    <footer class="admin-footer">
        SkillBridge Administration · Connect Skills. Exchange Knowledge. Grow Together.
    </footer>

</main>
</div>
</div>

</body>
</html>