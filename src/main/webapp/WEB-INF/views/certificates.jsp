
<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">

    <title>My Certificates | SkillBridge</title>

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css"
          rel="stylesheet">

    <style>
        body {
            background: #f4f6fb;
            font-family: 'Segoe UI', sans-serif;
            color: #26334d;
        }

        .navbar {
            background: #fff;
            box-shadow: 0 3px 15px rgba(0,0,0,.06);
        }

        .brand-logo {
            height: 45px;
            max-width: 210px;
            object-fit: contain;
        }

        .hero {
            background: linear-gradient(120deg, #182d52, #315b91);
            color: white;
            border-radius: 22px;
            padding: 34px;
            margin-top: 28px;
            box-shadow: 0 12px 30px rgba(25,45,80,.16);
        }

        .panel {
            background: white;
            border-radius: 18px;
            padding: 25px;
            box-shadow: 0 5px 22px rgba(0,0,0,.05);
            margin-top: 25px;
        }

        .certificate-card {
            border: 1px solid #e8eaf0;
            border-radius: 15px;
            padding: 20px;
            height: 100%;
            transition: .2s;
        }

        .certificate-card:hover {
            transform: translateY(-4px);
            box-shadow: 0 10px 25px rgba(0,0,0,.08);
        }

        .gold {
            color: #b58a36;
        }

        .btn-gold {
            background: #bd923e;
            color: white;
            border: none;
        }

        .btn-gold:hover {
            background: #a77c2c;
            color: white;
        }

        .status {
            background: #eaf7ef;
            color: #25834c;
            border-radius: 20px;
            padding: 5px 12px;
            font-size: 12px;
            font-weight: 700;
        }
    </style>
<link href="${pageContext.request.contextPath}/css/app.css" rel="stylesheet">
</head>

<body>

<nav class="navbar navbar-expand-lg">
    <div class="container">
        <a class="navbar-brand"
           href="${pageContext.request.contextPath}/app/dashboard">
            <img class="brand-logo"
                 src="${pageContext.request.contextPath}/assets/logo.png"
                 alt="SkillBridge">
        </a>

        <a class="btn btn-outline-primary"
           href="${pageContext.request.contextPath}/app/dashboard">
            Dashboard
        </a>
    </div>
</nav>

<div class="container pb-5">

    <section class="hero">
        <h2 class="fw-bold">My Certificates</h2>
        <p class="mb-0">
            Celebrate your learning journey with verified SkillBridge certificates.
        </p>
    </section>

    <c:if test="${param.issued == '1'}">
        <div class="alert alert-success mt-3">
            Your certificate has been issued successfully!
        </div>
    </c:if>

    <c:if test="${param.alreadyIssued == '1'}">
        <div class="alert alert-info mt-3">
            A certificate has already been issued for this session.
        </div>
    </c:if>

    <section class="panel">
        <h4 class="fw-bold mb-3">Eligible Completed Sessions</h4>
        <p class="text-secondary">
            Certificates can be issued after both participants confirm session completion.
        </p>

        <div class="row g-3">

            <c:forEach var="item" items="${eligibleSessions}">
                <div class="col-md-6 col-lg-4">
                    <div class="certificate-card">
                        <div class="gold fw-bold mb-2">
                            <i class="bi bi-award"></i> COMPLETED
                        </div>

                        <h5 class="fw-bold">
                            <c:out value="${item.skillName}"/>
                        </h5>

                        <p class="text-secondary small">
                            Session #${item.sessionId}
                        </p>

                        <p class="small">
                            Completion:
                            <c:out value="${item.completionDate}"/>
                        </p>

                        <form method="post"
                              action="${pageContext.request.contextPath}/app/certificates">

                            <input type="hidden" name="csrf"
                                   value="${sessionScope.csrf}">

                            <input type="hidden" name="action" value="issue">

                            <input type="hidden" name="sessionId"
                                   value="${item.sessionId}">

                            <button class="btn btn-gold w-100"
                                    type="submit">
                                Issue Certificate
                            </button>
                        </form>
                    </div>
                </div>
            </c:forEach>

            <c:if test="${empty eligibleSessions}">
                <div class="col-12">
                    <div class="text-center text-secondary py-4">
                        <h5>No eligible completed sessions yet.</h5>
                        <p>Complete a session with both participants' confirmation to earn a certificate.</p>
                    </div>
                </div>
            </c:if>

        </div>
    </section>

    <section class="panel">
        <h4 class="fw-bold mb-4">Issued Certificates</h4>

        <div class="row g-3">

            <c:forEach var="cert" items="${issuedCertificates}">
                <div class="col-md-6 col-lg-4">
                    <div class="certificate-card">

                        <span class="status">VERIFIED RECORD</span>

                        <h5 class="fw-bold mt-3">
                            <c:out value="${cert.skill}"/>
                        </h5>

                        <p class="small text-secondary mb-1">
                            Certificate ID
                        </p>

                        <p class="fw-bold gold">
                            <c:out value="${cert.code}"/>
                        </p>

                        <p class="small text-secondary">
                            Completed:
                            <c:out value="${cert.completionDate}"/>
                        </p>

                        <a class="btn btn-primary w-100"
                           href="${pageContext.request.contextPath}/app/certificates/download?id=${cert.id}">
                            Download PDF
                        </a>
                    </div>
                </div>
            </c:forEach>

            <c:if test="${empty issuedCertificates}">
                <div class="col-12 text-center text-secondary py-3">
                    No certificates issued yet.
                </div>
            </c:if>

        </div>
    </section>

</div>

</body>
</html>

