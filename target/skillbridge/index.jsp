
<%@ page contentType="text/html;charset=UTF-8" %>
<%
    String ctx = request.getContextPath();

    // Logged-in users go directly to dashboard
    if (session.getAttribute("userId") != null) {
        response.sendRedirect(ctx + "/app/dashboard");
        return;
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <meta name="theme-color" content="#10243a">

    <meta name="description"
          content="SkillBridge connects learners and mentors to share skills, exchange knowledge and grow together.">

    <title>SkillBridge | Connect Skills. Grow Together.</title>

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css"
          rel="stylesheet">

    <link href="<%=ctx%>/css/app.css?v=20261231-home2" rel="stylesheet">

    <style>
        :root {
            --navy: #10243a;
            --navy-light: #193b50;
            --emerald: #087f70;
            --gold: #c59b55;
            --ivory: #f7f8f5;
        }

        * {
            box-sizing: border-box;
        }

        html {
            scroll-behavior: smooth;
        }

        body {
            background: var(--ivory);
            overflow-x: hidden;
        }

        .home-nav {
            max-width: 1320px;
            margin: auto;
            min-height: 82px;
            padding: 14px 30px;
            display: flex;
            justify-content: space-between;
            align-items: center;
            gap: 20px;
        }

        .home-logo {
            height: 53px;
            max-width: 235px;
            object-fit: contain;
        }

        .home-links {
            display: flex;
            align-items: center;
            gap: 12px;
        }

        .home-links a {
            font-weight: 750;
            text-decoration: none;
        }

        .home-links .login-link {
            color: var(--navy);
            padding: 11px 20px;
        }

        .home-links .register-link {
            background: var(--emerald);
            color: white;
            padding: 12px 23px;
            border-radius: 12px;
            box-shadow: 0 8px 20px #087f702b;
        }

        .home-links .register-link:hover {
            background: #06675d;
            transform: translateY(-2px);
        }

        .home-hero {
            max-width: 1320px;
            margin: 22px auto 85px;
            padding: clamp(35px, 7vw, 90px);
            min-height: 520px;
            border-radius: 32px;
            display: grid;
            grid-template-columns: 1.2fr .8fr;
            align-items: center;
            gap: 40px;
            color: white;
            position: relative;
            overflow: hidden;
            background:
                radial-gradient(circle at 85% 15%, #c59b5540, transparent 28%),
                linear-gradient(120deg, #10243a, #193b50 60%, #087f70);
            box-shadow: 0 28px 65px #10243a24;
        }

        .hero-content {
            position: relative;
            z-index: 2;
        }

        .hero-label {
            color: #e1c58f;
            font-size: .75rem;
            font-weight: 850;
            letter-spacing: .18em;
        }

        .home-hero h1 {
            color: white;
            font-size: clamp(2.7rem, 5.5vw, 5.2rem);
            line-height: 1.07;
            font-weight: 900;
            margin: 20px 0;
            letter-spacing: -.055em;
        }

        .home-hero h1 span {
            color: #d9c18f;
        }

        .hero-description {
            max-width: 590px;
            color: #ffffffc9;
            font-size: 1.08rem;
            line-height: 1.85;
        }

        .hero-buttons {
            display: flex;
            flex-wrap: wrap;
            gap: 13px;
            margin-top: 30px;
        }

        .hero-buttons a {
            text-decoration: none;
            padding: 15px 23px;
            border-radius: 12px;
            font-weight: 800;
            transition: .25s;
        }

        .hero-primary {
            background: white;
            color: var(--navy);
        }

        .hero-secondary {
            color: white;
            border: 1px solid #ffffff70;
        }

        .hero-buttons a:hover {
            transform: translateY(-3px);
        }

        .hero-art {
            min-height: 340px;
            display: flex;
            align-items: center;
            justify-content: center;
            position: relative;
        }

        .art-circle {
            width: 275px;
            height: 275px;
            border-radius: 50%;
            border: 1px solid #ffffff55;
            background: #ffffff0d;
            display: grid;
            place-items: center;
            box-shadow: 0 0 0 30px #ffffff08,
                        0 0 0 65px #ffffff05;
        }

        .art-center {
            width: 175px;
            height: 175px;
            border-radius: 38px;
            background: linear-gradient(145deg, #ffffff, #e9f3ed);
            display: grid;
            place-items: center;
            color: var(--navy);
            text-align: center;
            box-shadow: 0 20px 45px #00000025;
            transform: rotate(-5deg);
        }

        .art-center .symbol {
            font-size: 3.7rem;
            color: var(--emerald);
            line-height: 1;
        }

        .art-center strong {
            font-size: 1rem;
        }

        .floating-card {
            position: absolute;
            background: white;
            color: var(--navy);
            padding: 13px 17px;
            border-radius: 14px;
            box-shadow: 0 15px 35px #00000025;
            font-size: .85rem;
            font-weight: 800;
        }

        .floating-one {
            top: 35px;
            right: 0;
        }

        .floating-two {
            bottom: 35px;
            left: 0;
        }

        .home-section {
            max-width: 1240px;
            margin: 0 auto 85px;
            padding: 0 25px;
        }

        .section-heading {
            max-width: 700px;
            margin: 0 auto 36px;
            text-align: center;
        }

        .section-heading .eyebrow {
            color: var(--gold);
            font-size: .72rem;
            letter-spacing: .16em;
            font-weight: 850;
        }

        .section-heading h2 {
            font-size: clamp(2rem, 4vw, 3rem);
            margin: 12px 0;
            font-weight: 900;
        }

        .section-heading p {
            color: #718096;
        }

        .home-feature {
            height: 100%;
            padding: 29px;
            background: white;
            border: 1px solid #e6e9e4;
            border-radius: 21px;
            box-shadow: 0 9px 28px #10243a0c;
            transition: .25s;
        }

        .home-feature:hover {
            transform: translateY(-7px);
            box-shadow: 0 20px 38px #10243a15;
            border-color: #c7dfd3;
        }

        .feature-symbol {
            width: 54px;
            height: 54px;
            display: grid;
            place-items: center;
            border-radius: 16px;
            background: #e7f4f0;
            color: var(--emerald);
            font-size: 1.7rem;
            margin-bottom: 20px;
        }

        .home-feature h3 {
            font-size: 1.15rem;
            font-weight: 850;
        }

        .home-feature p {
            color: #718096;
            margin-bottom: 0;
        }

        .steps-section {
            background: white;
            padding: 65px 25px;
            margin-bottom: 85px;
            border-top: 1px solid #e9ece8;
            border-bottom: 1px solid #e9ece8;
        }

        .steps-inner {
            max-width: 1200px;
            margin: auto;
        }

        .step-number {
            width: 43px;
            height: 43px;
            border-radius: 50%;
            display: grid;
            place-items: center;
            background: var(--navy);
            color: white;
            font-weight: 850;
            margin: 0 auto 17px;
        }

        .step-card {
            text-align: center;
            padding: 20px;
        }

        .step-card h3 {
            font-size: 1.08rem;
            font-weight: 850;
        }

        .step-card p {
            color: #718096;
            font-size: .91rem;
        }

        .home-cta {
            max-width: 1180px;
            margin: 0 auto 85px;
            padding: 60px 25px;
            border-radius: 27px;
            text-align: center;
            color: white;
            background:
                radial-gradient(circle at 90% 0%, #c59b5540, transparent 28%),
                linear-gradient(120deg, var(--navy), var(--emerald));
        }

        .home-cta h2 {
            color: white;
            font-size: clamp(2rem, 4vw, 3rem);
            font-weight: 900;
        }

        .home-cta p {
            color: #ffffffc9;
        }

        .home-cta a {
            display: inline-block;
            margin-top: 15px;
            padding: 14px 25px;
            background: white;
            color: var(--navy);
            border-radius: 12px;
            font-weight: 850;
            text-decoration: none;
        }

        .home-footer {
            background: var(--navy);
            color: #ffffffb5;
            text-align: center;
            padding: 36px 20px;
        }

        .home-footer strong {
            color: white;
            font-size: 1.2rem;
        }

        .home-footer .tagline {
            color: #d9c18f;
            font-size: .9rem;
            margin-top: 6px;
        }

        @media(max-width:850px) {
            .home-hero {
                grid-template-columns: 1fr;
                text-align: center;
                margin: 15px 14px 60px;
            }

            .hero-description {
                margin: auto;
            }

            .hero-buttons {
                justify-content: center;
            }

            .hero-art {
                min-height: 290px;
            }

            .floating-one {
                right: 5%;
            }

            .floating-two {
                left: 5%;
            }
        }

        @media(max-width:520px) {
            .home-nav {
                padding: 13px 14px;
            }

            .home-logo {
                height: 40px;
                max-width: 145px;
            }

            .home-links {
                gap: 3px;
            }

            .home-links .login-link {
                padding: 9px;
                font-size: .85rem;
            }

            .home-links .register-link {
                padding: 10px 12px;
                font-size: .82rem;
            }

            .home-hero {
                padding: 37px 22px;
                border-radius: 23px;
            }

            .home-hero h1 {
                font-size: 2.7rem;
            }

            .hero-art {
                min-height: 250px;
            }

            .art-circle {
                width: 210px;
                height: 210px;
            }

            .art-center {
                width: 140px;
                height: 140px;
            }

            .art-center .symbol {
                font-size: 2.8rem;
            }

            .floating-card {
                font-size: .72rem;
                padding: 10px;
            }

            .home-section {
                padding: 0 17px;
                margin-bottom: 58px;
            }

            .home-cta {
                margin: 0 14px 60px;
                padding: 45px 20px;
            }
        }

        @media(prefers-reduced-motion:reduce) {
            *,*::before,*::after {
                scroll-behavior: auto !important;
                transition: none !important;
            }
        }
    </style>
</head>

<body>

<!-- NAVIGATION -->
<header class="home-nav">
    <a href="<%=ctx%>/" aria-label="SkillBridge home">
        <img class="home-logo"
             src="<%=ctx%>/assets/logo.png"
             alt="SkillBridge official logo">
    </a>

    <nav class="home-links">
        <a class="login-link" href="<%=ctx%>/login">Log In</a>
        <a class="register-link" href="<%=ctx%>/register">
            Get Started →
        </a>
    </nav>
</header>

<main>

    <!-- HERO -->
    <section class="home-hero">

        <div class="hero-content">

            <div class="hero-label">
                LEARN TOGETHER • GROW TOGETHER
            </div>

            <h1>
                Great skills grow
                <span>when shared.</span>
            </h1>

            <p class="hero-description">
                Discover new skills, connect with talented learners
                and mentors, exchange knowledge and turn your
                learning goals into achievements.
            </p>

            <div class="hero-buttons">
                <a class="hero-primary"
                   href="<%=ctx%>/register">
                    Start Your Journey →
                </a>

                <a class="hero-secondary"
                   href="#how-it-works">
                    Explore Platform
                </a>
            </div>

            <p class="small mt-4 mb-0"
               style="color:#ffffffb5;">
                Connect Skills. Exchange Knowledge. Grow Together.
            </p>

        </div>

        <!-- CSS ILLUSTRATION - NO EXTRA IMAGE REQUIRED -->
        <div class="hero-art">

            <div class="art-circle">
                <div class="art-center">
                    <div>
                        <div class="symbol">✦</div>
                        <strong>SkillBridge</strong>
                    </div>
                </div>
            </div>

            <div class="floating-card floating-one">
                ✨ Share Your Skills
            </div>

            <div class="floating-card floating-two">
                🎓 Learn • Connect • Grow
            </div>

        </div>

    </section>

    <!-- FEATURES -->
    <section class="home-section" id="features">

        <div class="section-heading">
            <div class="eyebrow">WHAT MAKES US DIFFERENT</div>

            <h2>One platform. Endless possibilities.</h2>

            <p>
                Everything you need to learn, teach, connect
                and grow with a collaborative learning community.
            </p>
        </div>

        <div class="row g-4">

            <div class="col-md-4">
                <article class="home-feature">
                    <div class="feature-symbol">✦</div>
                    <h3>Share Your Skills</h3>
                    <p>
                        Showcase the skills you know and help
                        others learn something valuable.
                    </p>
                </article>
            </div>

            <div class="col-md-4">
                <article class="home-feature">
                    <div class="feature-symbol">◎</div>
                    <h3>Find Learning Partners</h3>
                    <p>
                        Connect with people who can teach you
                        and people who want to learn from you.
                    </p>
                </article>
            </div>

            <div class="col-md-4">
                <article class="home-feature">
                    <div class="feature-symbol">◇</div>
                    <h3>Learning Sessions</h3>
                    <p>
                        Organize learning sessions and
                        collaborate with your learning partners.
                    </p>
                </article>
            </div>

            <div class="col-md-4">
                <article class="home-feature">
                    <div class="feature-symbol">☷</div>
                    <h3>Learning Resources</h3>
                    <p>
                        Discover and share useful resources
                        that support your learning journey.
                    </p>
                </article>
            </div>

            <div class="col-md-4">
                <article class="home-feature">
                    <div class="feature-symbol">🏆</div>
                    <h3>Achievements</h3>
                    <p>
                        Track your learning progress and
                        celebrate your milestones.
                    </p>
                </article>
            </div>

            <div class="col-md-4">
                <article class="home-feature">
                    <div class="feature-symbol">📜</div>
                    <h3>Certificates</h3>
                    <p>
                        Access certificates for eligible
                        completed learning sessions.
                    </p>
                </article>
            </div>

        </div>

    </section>

    <!-- HOW IT WORKS -->
    <section class="steps-section" id="how-it-works">

        <div class="steps-inner">

            <div class="section-heading">
                <div class="eyebrow">SIMPLE STEPS</div>
                <h2>How SkillBridge works</h2>
                <p>
                    Start learning and sharing knowledge
                    in just a few simple steps.
                </p>
            </div>

            <div class="row g-4">

                <div class="col-md-3">
                    <div class="step-card">
                        <div class="step-number">01</div>
                        <h3>Create Your Profile</h3>
                        <p>
                            Register and showcase your
                            interests and skills.
                        </p>
                    </div>
                </div>

                <div class="col-md-3">
                    <div class="step-card">
                        <div class="step-number">02</div>
                        <h3>Discover Partners</h3>
                        <p>
                            Find learners and mentors
                            with shared interests.
                        </p>
                    </div>
                </div>

                <div class="col-md-3">
                    <div class="step-card">
                        <div class="step-number">03</div>
                        <h3>Exchange Knowledge</h3>
                        <p>
                            Send requests and arrange
                            learning sessions.
                        </p>
                    </div>
                </div>

                <div class="col-md-3">
                    <div class="step-card">
                        <div class="step-number">04</div>
                        <h3>Grow Together</h3>
                        <p>
                            Build skills and celebrate
                            your learning progress.
                        </p>
                    </div>
                </div>

            </div>

        </div>

    </section>

    <!-- CALL TO ACTION -->
    <section class="home-cta">

        <div class="hero-label">YOUR LEARNING JOURNEY STARTS HERE</div>

        <h2 class="mt-3">
            Learn something. Teach something. Grow.
        </h2>

        <p class="mt-3">
            Join a community where every skill has value
            and every connection creates an opportunity.
        </p>

        <a href="<%=ctx%>/register">
            Join SkillBridge →
        </a>

    </section>

</main>

<!-- FOOTER -->
<footer class="home-footer">

    <strong>SkillBridge</strong>

    <div class="tagline">
        Connect Skills. Exchange Knowledge. Grow Together.
    </div>

    <div class="small mt-3">
        © 2026 SkillBridge. All rights reserved.
    </div>

</footer>

</body>
</html>
