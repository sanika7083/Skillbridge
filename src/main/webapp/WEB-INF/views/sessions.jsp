
<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!doctype html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Learning Sessions | SkillBridge</title>
<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
<link href="${pageContext.request.contextPath}/css/app.css" rel="stylesheet">
<style>
.session-wrap{max-width:1180px;margin:auto}
.session-hero{padding:32px;border-radius:22px;background:linear-gradient(120deg,#102d46,#176b72);color:white;margin-bottom:26px}
.session-card{border:1px solid #e5edf0;border-radius:19px;background:#fff;padding:22px;height:100%;box-shadow:0 8px 24px rgba(16,45,70,.05)}
.session-card:hover{box-shadow:0 12px 28px rgba(16,45,70,.1);transition:.2s}
.muted{color:#6b7b87}
.session-status{display:inline-block;padding:6px 12px;border-radius:30px;font-size:12px;font-weight:700;text-transform:capitalize}
.scheduled{background:#e1efff;color:#18589a}
.completed{background:#dff6e9;color:#137342}
.cancelled{background:#fce7e7;color:#a52b2b}
.section-title{font-weight:800;color:#17344a}
</style>
</head>
<body>

<nav class="navbar navbar-expand-lg px-3 bg-white border-bottom">
 <a class="navbar-brand brand" href="${pageContext.request.contextPath}/app/dashboard">
  <img class="brand-logo" src="${pageContext.request.contextPath}/assets/logo.png" alt="SkillBridge">
 </a>
 <div class="ms-auto">
  <a class="btn btn-outline-secondary btn-sm" href="${pageContext.request.contextPath}/app/dashboard">Dashboard</a>
 </div>
</nav>

<div class="container-fluid py-4">
<div class="session-wrap">

 <div class="session-hero">
  <div class="small text-uppercase fw-bold opacity-75">SkillBridge • Learn Together</div>
  <h1 class="display-6 fw-bold mt-2">Learning Sessions</h1>
  <p class="mb-0 opacity-75">Plan your learning meetings, connect with partners and track your progress.</p>
 </div>

 <c:if test="${not empty sessionScope.sessionFlash}">
  <div class="alert alert-success"><c:out value="${sessionScope.sessionFlash}"/></div>
  <c:remove var="sessionFlash" scope="session"/>
 </c:if>
 <c:if test="${not empty sessionScope.sessionFlashError}">
  <div class="alert alert-danger"><c:out value="${sessionScope.sessionFlashError}"/></div>
  <c:remove var="sessionFlashError" scope="session"/>
 </c:if>

 <section class="mb-5">
  <h2 class="h4 section-title mb-1">Schedule a new session</h2>
  <p class="muted mb-3">Only accepted learning requests can be scheduled.</p>

  <div class="row g-3">
   <c:choose>
    <c:when test="${empty acceptedRequests}">
     <div class="col-12">
      <div class="session-card text-center py-4">
       <h3 class="h6 fw-bold">No accepted requests available</h3>
       <p class="muted mb-0">Once a learning request is accepted, you can schedule a session here.</p>
      </div>
     </div>
    </c:when>
    <c:otherwise>
     <c:forEach items="${acceptedRequests}" var="r">
      <div class="col-lg-6">
       <div class="session-card">
        <span class="badge text-bg-light">Accepted request #<c:out value="${r.id}"/></span>
        <h3 class="h5 fw-bold mt-3"><c:out value="${r.skillName}"/></h3>
        <p class="muted small mb-3">
         <c:out value="${r.requesterName}"/> • <c:out value="${r.receiverName}"/>
        </p>

        <form method="post" action="${pageContext.request.contextPath}/app/sessions" class="row g-2">
         <input type="hidden" name="csrf" value="${sessionScope.csrf}">
         <input type="hidden" name="action" value="schedule">
         <input type="hidden" name="requestId" value="${r.id}">

         <div class="col-md-6">
          <label class="form-label small fw-semibold">Session date</label>
          <input type="date" name="sessionDate" class="form-control" required>
         </div>
         <div class="col-md-6">
          <label class="form-label small fw-semibold">Start time</label>
          <input type="time" name="sessionTime" class="form-control" required>
         </div>
         <div class="col-12">
          <label class="form-label small fw-semibold">Duration</label>
          <select name="duration" class="form-select" required>
           <option value="30">30 minutes</option>
           <option value="45">45 minutes</option>
           <option value="60" selected>60 minutes</option>
           <option value="90">90 minutes</option>
           <option value="120">2 hours</option>
           <option value="180">3 hours</option>
          </select>
         </div>
         <div class="col-12">
          <label class="form-label small fw-semibold">Session agenda / notes</label>
          <textarea name="notes" class="form-control" rows="2" maxlength="1000"
                    placeholder="What would you like to learn in this session?"></textarea>
         </div>
         <div class="col-12 d-grid mt-2">
          <button class="btn btn-primary">Schedule session</button>
         </div>
        </form>
       </div>
      </div>
     </c:forEach>
    </c:otherwise>
   </c:choose>
  </div>
 </section>

 <section>
  <h2 class="h4 section-title mb-1">Your sessions</h2>
  <p class="muted mb-3">Manage meetings, confirm completion and share feedback.</p>

  <div class="row g-3">
   <c:choose>
    <c:when test="${empty sessions}">
     <div class="col-12">
      <div class="session-card text-center py-5">
       <h3 class="h5 fw-bold">No sessions yet</h3>
       <p class="muted mb-0">Your scheduled learning sessions will appear here.</p>
      </div>
     </div>
    </c:when>
    <c:otherwise>
     <c:forEach items="${sessions}" var="s">
      <div class="col-lg-6">
       <div class="session-card">

        <div class="d-flex justify-content-between align-items-start gap-2">
         <div>
          <span class="badge text-bg-light">Session #<c:out value="${s.id}"/></span>
          <h3 class="h5 fw-bold mt-2 mb-1"><c:out value="${s.skillName}"/></h3>
         </div>
         <span class="session-status ${s.status eq 'scheduled' ? 'scheduled' : ''}
           ${s.status eq 'completed' ? 'completed' : ''}
           ${s.status eq 'cancelled' ? 'cancelled' : ''}">
          <c:out value="${s.status}"/>
         </span>
        </div>

        <div class="small muted mt-2">
         <div><strong>Participants:</strong>
          <c:out value="${s.requesterName}"/> and <c:out value="${s.receiverName}"/>
         </div>
         <div><strong>Date:</strong> <c:out value="${s.date}"/></div>
         <div><strong>Time:</strong> <c:out value="${s.time}"/></div>
         <div><strong>Duration:</strong> <c:out value="${s.duration}"/> minutes</div>
         <div><strong>Schedule:</strong> <c:out value="${s.direction}"/></div>
        </div>

        <c:if test="${not empty s.notes}">
         <div class="mt-3 p-3 rounded-3 bg-light small">
          <strong>Agenda:</strong> <c:out value="${s.notes}"/>
         </div>
        </c:if>

        <c:if test="${not empty s.meetingLink}">
         <div class="mt-3">
          <a class="btn btn-outline-primary btn-sm" href="<c:out value='${s.meetingLink}'/>"
             target="_blank" rel="noopener noreferrer">Open meeting link</a>
         </div>
        </c:if>

        <c:if test="${s.status eq 'scheduled'}">
         <hr>
         <form method="post" action="${pageContext.request.contextPath}/app/sessions" class="mb-3">
          <input type="hidden" name="csrf" value="${sessionScope.csrf}">
          <input type="hidden" name="action" value="link">
          <input type="hidden" name="sessionId" value="${s.id}">
          <label class="form-label small fw-semibold">Meeting link (HTTP / HTTPS)</label>
          <div class="input-group">
           <input class="form-control" type="url" name="meetingLink"
                  placeholder="https://meet.google.com/..." required>
           <button class="btn btn-outline-primary">Save link</button>
          </div>
         </form>

         <div class="d-flex flex-wrap gap-2">
          <form method="post" action="${pageContext.request.contextPath}/app/sessions">
           <input type="hidden" name="csrf" value="${sessionScope.csrf}">
           <input type="hidden" name="action" value="complete">
           <input type="hidden" name="sessionId" value="${s.id}">
           <button class="btn btn-success btn-sm">Confirm completion</button>
          </form>
          <form method="post" action="${pageContext.request.contextPath}/app/sessions"
                onsubmit="return confirm('Are you sure you want to cancel this session?');">
           <input type="hidden" name="csrf" value="${sessionScope.csrf}">
           <input type="hidden" name="action" value="cancel">
           <input type="hidden" name="sessionId" value="${s.id}">
           <button class="btn btn-outline-danger btn-sm">Cancel session</button>
          </form>
         </div>

         <div class="small muted mt-2">
          Completion confirmations: <c:out value="${s.completionCount}"/> / 2
         </div>
        </c:if>

        <c:if test="${s.status eq 'completed'}">
         <hr>
         <div class="small text-success fw-semibold mb-2">
          Session completed successfully.
         </div>
         <form method="post" action="${pageContext.request.contextPath}/app/sessions">
          <input type="hidden" name="csrf" value="${sessionScope.csrf}">
          <input type="hidden" name="action" value="feedback">
          <input type="hidden" name="sessionId" value="${s.id}">
          <label class="form-label small fw-semibold">Your rating</label>
          <select name="rating" class="form-select mb-2" required>
           <option value="">Choose rating</option>
           <option value="5">★★★★★ - Excellent</option>
           <option value="4">★★★★ - Very good</option>
           <option value="3">★★★ - Good</option>
           <option value="2">★★ - Fair</option>
           <option value="1">★ - Needs improvement</option>
          </select>
          <label class="form-label small fw-semibold">Feedback</label>
          <textarea name="feedback" class="form-control mb-2" rows="2"
                    maxlength="1000" placeholder="Share your learning experience..."></textarea>
          <button class="btn btn-outline-primary btn-sm">Submit / Update feedback</button>
         </form>
         <div class="small muted mt-2">
          Feedback submitted: <c:out value="${s.feedbackCount}"/> / 2
         </div>
        </c:if>

       </div>
      </div>
     </c:forEach>
    </c:otherwise>
   </c:choose>
  </div>
 </section>

</div>
</div>
</body>
</html>

