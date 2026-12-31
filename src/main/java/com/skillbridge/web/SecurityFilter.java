package com.skillbridge.web;

import jakarta.servlet.*;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.util.UUID;

@WebFilter("/*")
public class SecurityFilter extends HttpFilter {

    @Override
    protected void doFilter(
            HttpServletRequest req,
            HttpServletResponse res,
            FilterChain chain
    ) throws IOException, ServletException {

        req.setCharacterEncoding("UTF-8");

        res.setHeader("X-Content-Type-Options", "nosniff");
        res.setHeader("Referrer-Policy", "strict-origin-when-cross-origin");
        res.setHeader("X-Frame-Options", "DENY");
        res.setHeader("Permissions-Policy",
                "camera=(), microphone=(), geolocation=()");
        res.setHeader("Cache-Control", "no-store");

        HttpSession session = req.getSession();

        if (session.getAttribute("csrf") == null) {
            session.setAttribute("csrf", UUID.randomUUID().toString());
        }

        if ("POST".equalsIgnoreCase(req.getMethod())) {
            String expected = (String) session.getAttribute("csrf");
            String actual = req.getParameter("csrf");

            if (expected == null || !expected.equals(actual)) {
                res.sendError(HttpServletResponse.SC_FORBIDDEN,
                        "Invalid security token.");
                return;
            }
        }

        String path = req.getServletPath();

        if (path.startsWith("/app/")) {

            Object userId = session.getAttribute("userId");

            if (userId == null) {
                res.sendRedirect(req.getContextPath() + "/login");
                return;
            }

            if (path.startsWith("/app/admin")) {

                Object role = session.getAttribute("userRole");

                if (role == null ||
                        !"admin".equalsIgnoreCase(role.toString().trim())) {

                    res.sendError(HttpServletResponse.SC_FORBIDDEN,
                            "Administrator access required.");
                    return;
                }
            }
        }

        chain.doFilter(req, res);
    }
}