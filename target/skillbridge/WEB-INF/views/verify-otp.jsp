
<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!doctype html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>Verify OTP | SkillBridge</title>
<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
<link href="${pageContext.request.contextPath}/css/app.css" rel="stylesheet">
</head>
<body>
<main class="auth card p-4">
<img class="brand-logo auth-brand-logo" src="${pageContext.request.contextPath}/assets/logo.png" alt="SkillBridge">
<p class="eyebrow mt-3">SECURE VERIFICATION</p>
<h2 class="h4 fw-bold">Verify your email</h2>
<p class="text-secondary">Enter the 6-digit code sent to your registered email. It expires in 5 minutes.</p>

<c:if test="${not empty error}">
<div class="alert alert-danger"><c:out value="${error}"/></div>
</c:if>

<form method="post" action="${pageContext.request.contextPath}/verify-otp">
<input type="hidden" name="csrf" value="${sessionScope.csrf}">
<label class="form-label" for="otp">Verification code</label>
<input class="form-control mb-3 text-center fs-4" type="text" id="otp" name="otp" inputmode="numeric" pattern="[0-9]{6}" maxlength="6" placeholder="000000" required>
<button class="btn btn-primary w-100">Verify OTP</button>
</form>

<a class="mt-3 text-center" href="${pageContext.request.contextPath}/forgot-password">Request another code</a>
</main>
</body>
</html>

