
<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!doctype html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>New Password | SkillBridge</title>
<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
<link href="${pageContext.request.contextPath}/css/app.css" rel="stylesheet">
</head>
<body>
<main class="auth card p-4">
<img class="brand-logo auth-brand-logo" src="${pageContext.request.contextPath}/assets/logo.png" alt="SkillBridge">
<p class="eyebrow mt-3">NEW PASSWORD</p>
<h2 class="h4 fw-bold">Create a new password</h2>
<p class="text-secondary">Choose a new password for your SkillBridge account.</p>

<c:if test="${not empty error}">
<div class="alert alert-danger"><c:out value="${error}"/></div>
</c:if>

<form method="post" action="${pageContext.request.contextPath}/reset-password">
<input type="hidden" name="csrf" value="${sessionScope.csrf}">
<label class="form-label" for="password">New password</label>
<input class="form-control mb-3" type="password" id="password" name="password" minlength="8" maxlength="72" required>

<label class="form-label" for="confirmPassword">Confirm new password</label>
<input class="form-control mb-3" type="password" id="confirmPassword" name="confirmPassword" minlength="8" maxlength="72" required>

<button class="btn btn-primary w-100">Update password</button>
</form>
</main>
</body>
</html>

