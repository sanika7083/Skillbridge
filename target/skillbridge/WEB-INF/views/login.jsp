
<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>SkillBridge | Login</title>
<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
<link href="${pageContext.request.contextPath}/css/app.css" rel="stylesheet">
</head>
<body>

<main class="auth card p-4">
<img class="brand-logo auth-brand-logo" src="${pageContext.request.contextPath}/assets/logo.png" alt="SkillBridge">
<p class="text-secondary">Connect Skills. Exchange Knowledge. Grow Together.</p>

<c:if test="${not empty error}">
<div class="alert alert-danger" role="alert"><c:out value="${error}"/></div>
</c:if>

<c:if test="${param.registered == 1}">
<div class="alert alert-success">Account created. Log in to continue.</div>
</c:if>

<c:if test="${param.reset == 1}">
<div class="alert alert-success">Password updated successfully. Please log in.</div>
</c:if>

<form method="post" action="${pageContext.request.contextPath}/login">
<input type="hidden" name="csrf" value="${sessionScope.csrf}">

<label class="form-label" for="email">Email</label>
<input class="form-control mb-3" id="email" name="email" type="email" maxlength="150" required>

<label class="form-label" for="password">Password</label>
<input class="form-control mb-2" id="password" name="password" type="password" required>

<div class="text-end mb-3">
<a href="${pageContext.request.contextPath}/forgot-password" class="small fw-semibold">Forgot Password?</a>
</div>

<button class="btn btn-primary w-100">Log in</button>
</form>

<a class="mt-3 text-center" href="${pageContext.request.contextPath}/register">Create an account</a>
</main>

</body>
</html>

