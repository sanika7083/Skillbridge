package com.skillbridge.web;

import com.skillbridge.util.Db;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.sql.*;
import java.util.*;

@WebServlet("/app/admin/*")
public class AdminServlet extends HttpServlet {

    private boolean isAdmin(HttpServletRequest req) {
        Object role = req.getSession().getAttribute("userRole");
        return role != null &&
               "admin".equalsIgnoreCase(role.toString().trim());
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {

        if (!isAdmin(req)) {
            res.sendError(HttpServletResponse.SC_FORBIDDEN,
                    "Administrator access required.");
            return;
        }

        String section = req.getPathInfo();
        section = (section == null || section.equals("/"))
                ? "overview" : section.substring(1);

        Set<String> allowed = Set.of(
                "overview", "users", "skills", "requests",
                "sessions", "community", "resources",
                "certificates"
        );

        if (!allowed.contains(section)) {
            res.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }

        try (Connection c = Db.get()) {
            req.setAttribute("section", section);
            req.setAttribute("stats", getStats(c));

            if (!section.equals("overview")) {
                req.setAttribute("rows", loadSection(c, section));
            }

            req.getRequestDispatcher(
                    "/WEB-INF/views/admin.jsp"
            ).forward(req, res);

        } catch (SQLException e) {
            throw new ServletException("Admin data loading failed.", e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {

        if (!isAdmin(req)) {
            res.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        String action = value(req, "action");

        try (Connection c = Db.get()) {
            c.setAutoCommit(false);

            try {
                switch (action) {
                    case "cancel-request" -> cancelRequest(c, req);
                    case "cancel-session" -> cancelSession(c, req);
                    case "broadcast" -> broadcast(c, req);
                    default -> throw new IllegalArgumentException(
                            "Unsupported admin action.");
                }

                c.commit();
                req.getSession().setAttribute(
                        "flash", "Admin action completed successfully.");

            } catch (Exception e) {
                c.rollback();
                req.getSession().setAttribute(
                        "flashError",
                        e.getMessage() == null
                                ? "Unable to complete this action."
                                : e.getMessage()
                );
            }

        } catch (SQLException e) {
            throw new ServletException("Admin operation failed.", e);
        }

        res.sendRedirect(req.getContextPath() + "/app/admin/overview");
    }

    private Map<String, Integer> getStats(Connection c)
            throws SQLException {

        String sql = """
            SELECT
              (SELECT COUNT(*) FROM users),
              (SELECT COUNT(*) FROM skills),
              (SELECT COUNT(*) FROM skill_requests),
              (SELECT COUNT(*) FROM sessions),
              (SELECT COUNT(*) FROM community_posts),
              (SELECT COUNT(*) FROM resources),
              (SELECT COUNT(*) FROM certificates),
              (SELECT COUNT(*) FROM users
                 WHERE LOWER(role) = 'admin')
            """;

        Map<String, Integer> stats = new LinkedHashMap<>();

        try (PreparedStatement p = c.prepareStatement(sql);
             ResultSet r = p.executeQuery()) {

            if (r.next()) {
                stats.put("users", r.getInt(1));
                stats.put("skills", r.getInt(2));
                stats.put("requests", r.getInt(3));
                stats.put("sessions", r.getInt(4));
                stats.put("posts", r.getInt(5));
                stats.put("resources", r.getInt(6));
                stats.put("certificates", r.getInt(7));
                stats.put("admins", r.getInt(8));
            }
        }

        return stats;
    }

    private List<Map<String, Object>> loadSection(
            Connection c, String section) throws SQLException {

        String sql = switch (section) {

            case "users" -> """
                SELECT id, full_name, email, mobile, college,
                       role, created_at
                FROM users
                ORDER BY created_at DESC
                LIMIT 200
                """;

            case "skills" -> """
                SELECT s.id, s.skill_name, s.skill_type,
                       u.full_name, u.email, s.created_at
                FROM skills s
                JOIN users u ON u.id = s.user_id
                ORDER BY s.created_at DESC
                LIMIT 200
                """;

            case "requests" -> """
                SELECT r.id,
                       a.full_name AS requester,
                       b.full_name AS receiver,
                       COALESCE(sk.skill_name, 'Skill request') AS skill,
                       r.status, r.created_at
                FROM skill_requests r
                JOIN users a ON a.id = r.requester_id
                JOIN users b ON b.id = r.receiver_id
                LEFT JOIN skills sk ON sk.id = r.skill_id
                ORDER BY r.created_at DESC
                LIMIT 200
                """;

            case "sessions" -> """
                SELECT x.id,
                       COALESCE(sk.skill_name, 'Skill session') AS skill,
                       a.full_name AS requester,
                       b.full_name AS receiver,
                       x.session_date, x.session_time,
                       x.duration_minutes, x.status
                FROM sessions x
                JOIN skill_requests r ON r.id = x.request_id
                JOIN users a ON a.id = r.requester_id
                JOIN users b ON b.id = r.receiver_id
                LEFT JOIN skills sk ON sk.id = r.skill_id
                ORDER BY x.session_date DESC NULLS LAST
                LIMIT 200
                """;

            case "community" -> """
                SELECT p.id, u.full_name, p.category,
                       p.content, p.created_at,
                       (SELECT COUNT(*)
                        FROM community_post_likes l
                        WHERE l.post_id = p.id) AS likes
                FROM community_posts p
                JOIN users u ON u.id = p.user_id
                ORDER BY p.created_at DESC
                LIMIT 200
                """;

            case "resources" -> """
                SELECT r.id, r.title, r.category,
                       r.resource_url, u.full_name, r.created_at
                FROM resources r
                JOIN users u ON u.id = r.user_id
                ORDER BY r.created_at DESC
                LIMIT 200
                """;

            case "certificates" -> """
                SELECT c.id, c.certificate_code, c.skill_name,
                       c.completion_date, c.issued_at,
                       u.full_name, u.email
                FROM certificates c
                JOIN users u ON u.id = c.user_id
                ORDER BY c.issued_at DESC
                LIMIT 200
                """;

            default -> throw new IllegalArgumentException(
                    "Unknown admin section.");
        };

        List<Map<String, Object>> rows = new ArrayList<>();

        try (PreparedStatement p = c.prepareStatement(sql);
             ResultSet r = p.executeQuery()) {

            ResultSetMetaData md = r.getMetaData();
            int columns = md.getColumnCount();

            while (r.next()) {
                Map<String, Object> row = new LinkedHashMap<>();

                for (int i = 1; i <= columns; i++) {
                    row.put(
                            md.getColumnLabel(i),
                            r.getObject(i)
                    );
                }

                rows.add(row);
            }
        }

        return rows;
    }

    private void cancelRequest(Connection c, HttpServletRequest req)
            throws SQLException {

        int id = Integer.parseInt(required(req, "id"));

        String sql = """
            UPDATE skill_requests
            SET status = 'cancelled'
            WHERE id = ?
              AND LOWER(status) IN ('pending', 'accepted')
            """;

        try (PreparedStatement p = c.prepareStatement(sql)) {
            p.setInt(1, id);

            if (p.executeUpdate() == 0) {
                throw new IllegalArgumentException(
                        "Request not found or already closed.");
            }
        }
    }

    private void cancelSession(Connection c, HttpServletRequest req)
            throws SQLException {

        int id = Integer.parseInt(required(req, "id"));

        String sql = """
            UPDATE sessions
            SET status = 'cancelled',
                updated_at = CURRENT_TIMESTAMP
            WHERE id = ?
              AND LOWER(status) = 'scheduled'
            """;

        try (PreparedStatement p = c.prepareStatement(sql)) {
            p.setInt(1, id);

            if (p.executeUpdate() == 0) {
                throw new IllegalArgumentException(
                        "Session not found or cannot be cancelled.");
            }
        }
    }

    private void broadcast(Connection c, HttpServletRequest req)
            throws SQLException {

        String title = required(req, "title");
        String message = required(req, "message");

        if (title.length() > 150 || message.length() > 2000) {
            throw new IllegalArgumentException(
                    "Announcement is too long.");
        }

        String sql = """
            INSERT INTO notifications
                (user_id, title, message, type, is_read, created_at)
            SELECT id, ?, ?, 'announcement', FALSE, CURRENT_TIMESTAMP
            FROM users
            """;

        try (PreparedStatement p = c.prepareStatement(sql)) {
            p.setString(1, title);
            p.setString(2, message);
            p.executeUpdate();
        }
    }

    private String value(HttpServletRequest req, String key) {
        String v = req.getParameter(key);
        return v == null ? "" : v.trim();
    }

    private String required(HttpServletRequest req, String key) {
        String v = value(req, key);

        if (v.isBlank()) {
            throw new IllegalArgumentException(
                    "Please fill in all required fields.");
        }

        return v;
    }
}