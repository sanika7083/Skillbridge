<%@ page contentType="text/html;charset=UTF-8" %><%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>SkillBridge</title>
<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet"><link href="${pageContext.request.contextPath}/css/app.css" rel="stylesheet"></head><body>
<main class="auth card p-4"><img class="brand-logo auth-brand-logo" src="${pageContext.request.contextPath}/assets/logo.png" alt="SkillBridge">
<c:if test="${not empty error}"><div class="alert alert-danger" role="alert"><c:out value="${error}"/></div></c:if>
<form method="post" action="${pageContext.request.contextPath}/register"><input type="hidden" name="csrf" value="${sessionScope.csrf}">
<label class="form-label" for="name">Full name</label><input class="form-control mb-3" id="name" name="name" type="text" maxlength="100" required>
<label class="form-label" for="mobile">Mobile number</label><input class="form-control mb-3" id="mobile" name="mobile" type="tel" pattern="[6-9][0-9]{9}" required>
<label class="form-label" for="college">College</label><input class="form-control mb-3" id="college" name="college" type="text" maxlength="150" required>
<label class="form-label" for="email">Email</label><input class="form-control mb-3" id="email" name="email" type="email" maxlength="150" required>
<label class="form-label" for="password">Password</label><input class="form-control mb-3" id="password" name="password" type="password" minlength="8" maxlength="72" required>
<button class="btn btn-primary w-100">Create account</button></form><a class="mt-3" href="login">I already have an account</a>
</main></body></html>

