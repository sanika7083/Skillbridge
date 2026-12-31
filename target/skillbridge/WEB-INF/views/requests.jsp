
<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!doctype html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Learning Requests | SkillBridge</title>
<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
<link href="${pageContext.request.contextPath}/css/app.css" rel="stylesheet">
<style>
.request-wrap{max-width:1180px;margin:auto}
.request-hero{padding:30px;border-radius:22px;background:linear-gradient(120deg,#102d46,#176b72);color:#fff;margin-bottom:25px}
.request-card{border:1px solid #e5edf0;border-radius:18px;background:#fff;padding:20px;height:100%;box-shadow:0 8px 24px rgba(16,45,70,.05)}
.request-card:hover{transform:translateY(-2px);box-shadow:0 12px 28px rgba(16,45,70,.09);transition:.2s}
.status{display:inline-block;padding:6px 11px;border-radius:30px;font-size:12px;font-weight:700;text-transform:capitalize}
.status-pending{background:#fff4d6;color:#946200}
.status-accepted{background:#dff6e9;color:#137342}
.status-cancelled{background:#fce7e7;color:#a52b2b}
.muted{color:#6b7b87}
</style>
</head>
<body>
<nav class="navbar navbar-expand-lg px-3 bg-white border-bottom">
 <a class="navbar-brand brand" href="${pageContext.request.contextPath}/app/dashboard">
  <img class="brand-logo" src="${pageContext.request.contextPath}/assets/logo.png" alt="SkillBridge">
 </a>
 <div class="ms-auto d-flex align-items-center gap-3">
  <span class="muted"><c:out value="${sessionScope.userName}"/></span>
  <form method="post" action="${pageContext.request.contextPath}/logout">
   <input type="hidden" name="csrf" value="${sessionScope.csrf}">
   <button class="btn btn-outline-secondary btn-sm">Log out</button>
  </form>
 </div>
</nav>

<div class="container-fluid py-4">
<div class="request-wrap">

 <div class="request-hero">
  <div class="small text-uppercase opacity-75 fw-bold">SkillBridge • Connect & Grow</div>
  <h1 class="display-6 fw-bold mt-2">Learning Requests</h1>
  <p class="mb-0 opacity-75">Discover skills, connect with learners and build knowledge together.</p>
 </div>

 <c:if test="${not empty sessionScope.flash}">
  <div class="alert alert-success"><c:out value="${sessionScope.flash}"/></div>
  <c:remove var="flash" scope="session"/>
 </c:if>
 <c:if test="${not empty sessionScope.flashError}">
  <div class="alert alert-danger"><c:out value="${sessionScope.flashError}"/></div>
  <c:remove var="flashError" scope="session"/>
 </c:if>

 <div class="d-flex flex-wrap justify-content-between align-items-center mb-3 gap-2">
  <div>
   <h2 class="h4 fw-bold mb-1">Explore skills to learn</h2>
   <div class="muted">Send a request to a student offering a skill.</div>
  </div>
  <a class="btn btn-outline-secondary" href="${pageContext.request.contextPath}/app/dashboard">Back to Dashboard</a>
 </div>

 <form method="get" action="${pageContext.request.contextPath}/app/requests" class="row g-2 mb-4">
  <div class="col-md-9">
   <input class="form-control form-control-lg" name="q" value="<c:out value='${search}'/>"
          placeholder="Search skill, student or description...">
  </div>
  <div class="col-md-3 d-grid">
   <button class="btn btn-primary btn-lg">Search skills</button>
  </div>
 </form>

 <div class="row g-3 mb-5">
  <c:choose>
   <c:when test="${empty skills}">
    <div class="col-12"><div class="request-card text-center py-5">
     <h3 class="h5">No matching skills found</h3>
     <p class="muted mb-0">Try another search, or check again later.</p>
    </div></div>
   </c:when>
   <c:otherwise>
    <c:forEach items="${skills}" var="skill">
     <div class="col-md-6 col-xl-4">
      <div class="request-card">
       <div class="d-flex justify-content-between align-items-start gap-2">
        <span class="badge text-bg-light">Skill offered</span>
        <span class="small muted">#<c:out value="${skill.id}"/></span>
       </div>
       <h3 class="h5 fw-bold mt-3"><c:out value="${skill.skillName}"/></h3>
       <div class="fw-semibold"><c:out value="${skill.ownerName}"/></div>
       <div class="small muted"><c:out value="${skill.college}"/></div>
       <p class="muted mt-3 mb-3"><c:out value="${skill.description}"/></p>
       <form method="post" action="${pageContext.request.contextPath}/app/requests">
        <input type="hidden" name="csrf" value="${sessionScope.csrf}">
        <input type="hidden" name="action" value="send">
        <input type="hidden" name="skillId" value="${skill.id}">
        <button class="btn btn-primary w-100">Send learning request</button>
       </form>
      </div>
     </div>
    </c:forEach>
   </c:otherwise>
  </c:choose>
 </div>

 <div class="mb-3">
  <h2 class="h4 fw-bold mb-1">Your request activity</h2>
  <p class="muted">Track sent and received learning requests.</p>
 </div>

 <div class="row g-3">
  <c:choose>
   <c:when test="${empty requests}">
    <div class="col-12"><div class="request-card text-center py-4">
     <h3 class="h6">No requests yet</h3>
     <p class="muted mb-0">Your sent and received requests will appear here.</p>
    </div></div>
   </c:when>
   <c:otherwise>
    <c:forEach items="${requests}" var="r">
     <div class="col-lg-6">
      <div class="request-card">
       <div class="d-flex justify-content-between align-items-start gap-2">
        <div>
         <div class="small muted"><c:out value="${r.direction}"/></div>
         <h3 class="h6 fw-bold mt-1 mb-1"><c:out value="${r.skillName}"/></h3>
         <div class="muted small">With <c:out value="${r.otherName}"/></div>
        </div>
        <span class="status
          ${r.status eq 'accepted' ? 'status-accepted' : ''}
          ${r.status eq 'pending' ? 'status-pending' : ''}
          ${r.status eq 'cancelled' ? 'status-cancelled' : ''}">
         <c:out value="${r.status eq 'cancelled' ? 'Declined / Cancelled' : r.status}"/>
        </span>
       </div>

       <div class="small muted mt-3">
        Request #<c:out value="${r.id}"/> •
        <c:out value="${r.createdAt}"/>
       </div>

       <c:if test="${r.direction eq 'Received by you' and r.status eq 'pending'}">
        <div class="d-flex gap-2 mt-3">
         <form method="post" action="${pageContext.request.contextPath}/app/requests">
          <input type="hidden" name="csrf" value="${sessionScope.csrf}">
          <input type="hidden" name="action" value="accept">
          <input type="hidden" name="requestId" value="${r.id}">
          <button class="btn btn-success btn-sm">Accept</button>
         </form>
         <form method="post" action="${pageContext.request.contextPath}/app/requests">
          <input type="hidden" name="csrf" value="${sessionScope.csrf}">
          <input type="hidden" name="action" value="decline">
          <input type="hidden" name="requestId" value="${r.id}">
          <button class="btn btn-outline-danger btn-sm">Decline</button>
         </form>
        </div>
       </c:if>
      </div>
     </div>
    </c:forEach>
   </c:otherwise>
  </c:choose>
 </div>

</div>
</div>
</body>
</html>

