
<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">

    <title>Certificate Verification | SkillBridge</title>

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css"
          rel="stylesheet">

    <style>
        body {
            background: linear-gradient(135deg, #edf2fa, #f9f7f0);
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
            font-family: 'Segoe UI', sans-serif;
            padding: 20px;
        }

        .verify-card {
            background: white;
            border-radius: 22px;
            padding: 35px;
            max-width: 620px;
            width: 100%;
            box-shadow: 0 15px 45px rgba(0,0,0,.09);
        }

        .brand-logo {
            height: 55px;
            max-width: 220px;
            object-fit: contain;
        }

        .valid {
            color: #198754;
        }

        .invalid {
            color: #dc3545;
        }

        .detail {
            background: #f6f8fc;
            border-radius: 12px;
            padding: 13px 16px;
            margin-top: 12px;
        }

        .detail small {
            color: #758097;
            display: block;
        }
    </style>
<link href="${pageContext.request.contextPath}/css/app.css" rel="stylesheet">
</head>

<body>

<div class="verify-card">

    <div class="text-center mb-4">
        <img class="brand-logo"
             src="${pageContext.request.contextPath}/assets/logo.png"
             alt="SkillBridge">
        <h3 class="fw-bold mt-3">Certificate Verification</h3>
    </div>

    <c:choose>
        <c:when test="${valid}">
            <div class="text-center valid mb-4">
                <h2 class="fw-bold">Certificate Verified</h2>
                <p>This certificate is an authentic SkillBridge record.</p>
            </div>

            <div class="detail">
                <small>Learner Name</small>
                <strong><c:out value="${certificate.learner}"/></strong>
            </div>

            <div class="detail">
                <small>Completed Skill</small>
                <strong><c:out value="${certificate.skill}"/></strong>
            </div>

            <div class="detail">
                <small>Certificate ID</small>
                <strong><c:out value="${certificate.code}"/></strong>
            </div>

            <div class="detail">
                <small>Completion Date</small>
                <strong><c:out value="${certificate.completionDate}"/></strong>
            </div>

            <div class="detail">
                <small>Issued At</small>
                <strong><c:out value="${certificate.issuedAt}"/></strong>
            </div>
        </c:when>

        <c:otherwise>
            <div class="text-center invalid">
                <h2 class="fw-bold">Certificate Not Verified</h2>
                <p>
                    The certificate token is invalid or no matching certificate exists.
                </p>
            </div>
        </c:otherwise>
    </c:choose>

    <div class="text-center mt-4">
        <a href="${pageContext.request.contextPath}/"
           class="btn btn-outline-primary">
            Back to SkillBridge
        </a>
    </div>

</div>

</body>
</html>

