
package com.skillbridge.web;

import com.skillbridge.dao.UserDao;
import com.skillbridge.service.AuthService;
import com.skillbridge.util.Db;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.sql.*;

@WebServlet({
    "/login",
    "/register",
    "/logout",
    "/app/dashboard"
})
public class AuthServlet extends HttpServlet {

    private final AuthService auth = new AuthService();

    @Override
    protected void doGet(
            HttpServletRequest q,
            HttpServletResponse s
    ) throws ServletException, IOException {

        String path = q.getServletPath();

        switch (path) {

            case "/app/dashboard" -> {

                Integer userId = (Integer)
                    q.getSession().getAttribute("userId");

                if (userId == null) {
                    s.sendRedirect(q.getContextPath() + "/login");
                    return;
                }

                try {
                    q.setAttribute(
                        "stats",
                        getDashboardStats(userId)
                    );

                    view(q, s, "dashboard");

                } catch (SQLException e) {
                    throw new ServletException(
                        "Dashboard loading failed.", e
                    );
                }
            }

            case "/register" -> view(q, s, "register");

            case "/login" -> view(q, s, "login");

            default -> s.sendError(
                HttpServletResponse.SC_NOT_FOUND
            );
        }
    }

    @Override
    protected void doPost(
            HttpServletRequest q,
            HttpServletResponse s
    ) throws ServletException, IOException {

        String base = q.getContextPath();
        String path = q.getServletPath();

        try {

            switch (path) {

                case "/register" -> {

                    String error = auth.register(
                        q.getParameter("name"),
                        q.getParameter("email"),
                        q.getParameter("mobile"),
                        q.getParameter("college"),
                        q.getParameter("password")
                    );

                    if (error == null) {
                        s.sendRedirect(
                            base + "/login?registered=1"
                        );
                    } else {
                        q.setAttribute("error", error);
                        view(q, s, "register");
                    }
                }

                case "/login" -> {

                    UserDao.User user = auth.login(
                        q.getParameter("email"),
                        q.getParameter("password")
                    );

                    if (user == null) {
                        q.setAttribute(
                            "error",
                            "Email or password is incorrect."
                        );

                        view(q, s, "login");
                        return;
                    }

                    HttpSession oldSession = q.getSession(false);

                    if (oldSession != null) {
                        oldSession.invalidate();
                    }

                    HttpSession session = q.getSession(true);

                    session.setAttribute("userId", user.id());
                    session.setAttribute("userName", user.name());
                    session.setAttribute("userRole", user.role());

                    s.sendRedirect(base + "/app/dashboard");
                }

                case "/logout" -> {

                    HttpSession session = q.getSession(false);

                    if (session != null) {
                        session.invalidate();
                    }

                    s.sendRedirect(base + "/login");
                }

                default -> s.sendError(
                    HttpServletResponse.SC_NOT_FOUND
                );
            }

        } catch (SQLException e) {
            throw new ServletException(
                "Authentication database operation failed.", e
            );
        }
    }

    private int[] getDashboardStats(int userId)
            throws SQLException {

        String sql = """
            SELECT
                (SELECT COUNT(*)
                 FROM skills
                 WHERE user_id = ?
                 AND LOWER(skill_type) = 'teach'),

                (SELECT COUNT(*)
                 FROM skills
                 WHERE user_id = ?
                 AND LOWER(skill_type) = 'learn'),

                COALESCE(
                    (SELECT coins
                     FROM wallet
                     WHERE user_id = ?),
                    0
                ),

                (SELECT COUNT(*)
                 FROM sessions x
                 JOIN skill_requests r
                   ON r.id = x.request_id
                 WHERE (r.requester_id = ?
                     OR r.receiver_id = ?)
                 AND LOWER(x.status) = 'completed'),

                (SELECT COUNT(*)
                 FROM sessions x
                 JOIN skill_requests r
                   ON r.id = x.request_id
                 WHERE (r.requester_id = ?
                     OR r.receiver_id = ?)
                 AND LOWER(x.status) = 'scheduled'
                 AND (x.session_date + x.session_time)
                     >= CURRENT_TIMESTAMP)
            """;

        try (Connection c = Db.get();
             PreparedStatement p = c.prepareStatement(sql)) {

            for (int i = 1; i <= 7; i++) {
                p.setInt(i, userId);
            }

            try (ResultSet r = p.executeQuery()) {

                if (r.next()) {
                    return new int[] {
                        r.getInt(1),
                        r.getInt(2),
                        r.getInt(3),
                        r.getInt(4),
                        r.getInt(5)
                    };
                }
            }
        }

        return new int[] {0, 0, 0, 0, 0};
    }

    private void view(
            HttpServletRequest q,
            HttpServletResponse s,
            String name
    ) throws ServletException, IOException {

        q.getRequestDispatcher(
            "/WEB-INF/views/" + name + ".jsp"
        ).forward(q, s);
    }
}
