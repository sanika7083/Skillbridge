
package com.skillbridge.web;

import com.skillbridge.service.PasswordResetService;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;

@WebServlet({
    "/forgot-password",
    "/verify-otp",
    "/reset-password"
})
public class PasswordResetServlet extends HttpServlet {

    private final PasswordResetService service =
        new PasswordResetService();

    @Override
    protected void doGet(HttpServletRequest q,
                         HttpServletResponse s)
            throws ServletException, IOException {

        String path = q.getServletPath();

        if ("/forgot-password".equals(path)) {
            view(q, s, "forgot-password");
            return;
        }

        if ("/verify-otp".equals(path)) {
            if (q.getSession().getAttribute("otpEmail") == null) {
                s.sendRedirect(q.getContextPath() + "/forgot-password");
                return;
            }
            view(q, s, "verify-otp");
            return;
        }

        if ("/reset-password".equals(path)) {
            if (q.getSession().getAttribute("resetUserId") == null) {
                s.sendRedirect(q.getContextPath() + "/forgot-password");
                return;
            }
            view(q, s, "reset-password");
        }
    }

    @Override
    protected void doPost(HttpServletRequest q,
                          HttpServletResponse s)
            throws ServletException, IOException {

        String base = q.getContextPath();
        String path = q.getServletPath();
        HttpSession session = q.getSession();

        try {

            if ("/forgot-password".equals(path)) {

                String email = q.getParameter("email");

                if (email == null || email.isBlank() ||
                        email.length() > 150) {
                    q.setAttribute("error", "Enter a valid email address.");
                    view(q, s, "forgot-password");
                    return;
                }

                service.requestOtp(email.trim());

                session.setAttribute("otpEmail", email.trim());

                s.sendRedirect(base + "/verify-otp");
                return;
            }

            if ("/verify-otp".equals(path)) {

                String email = (String) session.getAttribute("otpEmail");
                String otp = q.getParameter("otp");

                if (email == null) {
                    s.sendRedirect(base + "/forgot-password");
                    return;
                }

                int userId = service.verifyOtp(email, otp);

                if (userId == 0) {
                    q.setAttribute(
                        "error",
                        "Invalid or expired OTP. Please try again."
                    );
                    view(q, s, "verify-otp");
                    return;
                }

                session.removeAttribute("otpEmail");
                session.setAttribute("resetUserId", userId);

                s.sendRedirect(base + "/reset-password");
                return;
            }

            if ("/reset-password".equals(path)) {

                Integer userId =
                    (Integer) session.getAttribute("resetUserId");

                if (userId == null) {
                    s.sendRedirect(base + "/forgot-password");
                    return;
                }

                String password = q.getParameter("password");
                String confirm = q.getParameter("confirmPassword");

                if (password == null || !password.equals(confirm)) {
                    q.setAttribute("error", "Passwords do not match.");
                    view(q, s, "reset-password");
                    return;
                }

                service.resetPassword(userId, password);

                session.removeAttribute("resetUserId");

                s.sendRedirect(base + "/login?reset=1");
            }

        } catch (IllegalArgumentException e) {

            q.setAttribute("error", e.getMessage());
            view(q, s, "reset-password");

        } catch (Exception e) {

            getServletContext().log("Password reset failed.", e);

            q.setAttribute(
                "error",
                "Email delivery or password reset failed. Please try again."
            );

            view(q, s,
                "/forgot-password".equals(path)
                    ? "forgot-password"
                    : "/verify-otp".equals(path)
                        ? "verify-otp"
                        : "reset-password"
            );
        }
    }

    private void view(HttpServletRequest q,
                      HttpServletResponse s,
                      String name)
            throws ServletException, IOException {

        q.getRequestDispatcher(
            "/WEB-INF/views/" + name + ".jsp"
        ).forward(q, s);
    }
}
