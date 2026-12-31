
<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!doctype html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>Forgot Password | SkillBridge</title>
<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
<link href="${pageContext.request.contextPath}/css/app.css" rel="stylesheet">
</head>
<body>
<main class="auth card p-4">
<img class="brand-logo auth-brand-logo" src="${pageContext.request.contextPath}/assets/logo.png" alt="SkillBridge">
<p class="eyebrow mt-3">ACCOUNT RECOVERY</p>
<h2 class="h4 fw-bold">Forgot your password?</h2>
<p class="text-secondary">Enter your registered email address. We'll send you a verification code.</p>

<c:if test="${not empty error}">
<div class="alert alert-danger"><c:out value="${error}"/></div>
</c:if>

<form method="post" action="${pageContext.request.contextPath}/forgot-password">
<input type="hidden" name="csrf" value="${sessionScope.csrf}">
<label class="form-label" for="email">Registered email</label>
<input class="form-control mb-3" type="email" id="email" name="email" maxlength="150" required>
<button class="btn btn-primary w-100">Send verification code</button>
</form>

<a class="mt-3 text-center" href="${pageContext.request.contextPath}/login">Back to Login</a>
<p class="text-secondary small text-center mt-4 mb-0">Connect Skills. Exchange Knowledge. Grow Together.</p>
</main>
</body>
</html>

