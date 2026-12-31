
package com.skillbridge.web;

import com.skillbridge.util.Db;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.sql.*;
import java.util.*;

@WebServlet("/app/requests/*")
public class RequestServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {

        Integer userId = (Integer) req.getSession().getAttribute("userId");

        if (userId == null) {
            res.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        try (Connection con = Db.get()) {

            List<Map<String, Object>> skills = new ArrayList<>();
            List<Map<String, Object>> requests = new ArrayList<>();

            String search = req.getParameter("q");
            String term = "%" + (search == null ? "" : search.trim()) + "%";

            String skillSql = """
                SELECT s.id, s.skill_name, s.description,
                       u.id AS owner_id, u.full_name, u.college
                FROM skills s
                JOIN users u ON u.id = s.user_id
                WHERE s.user_id <> ?
                  AND LOWER(s.skill_type) = 'teach'
                  AND (
                    LOWER(s.skill_name) LIKE LOWER(?)
                    OR LOWER(u.full_name) LIKE LOWER(?)
                    OR LOWER(COALESCE(s.description, '')) LIKE LOWER(?)
                  )
                ORDER BY s.created_at DESC
                LIMIT 100
                """;

            try (PreparedStatement ps = con.prepareStatement(skillSql)) {
                ps.setInt(1, userId);
                ps.setString(2, term);
                ps.setString(3, term);
                ps.setString(4, term);

                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        Map<String, Object> row = new HashMap<>();
                        row.put("id", rs.getInt("id"));
                        row.put("skillName", rs.getString("skill_name"));
                        row.put("description", rs.getString("description"));
                        row.put("ownerId", rs.getInt("owner_id"));
                        row.put("ownerName", rs.getString("full_name"));
                        row.put("college", rs.getString("college"));
                        skills.add(row);
                    }
                }
            }

            String requestSql = """
                SELECT r.id,
                       CASE WHEN r.requester_id = ?
                            THEN receiver.full_name
                            ELSE requester.full_name
                       END AS other_name,
                       sk.skill_name,
                       r.status,
                       r.created_at,
                       CASE WHEN r.requester_id = ?
                            THEN 'Sent by you'
                            ELSE 'Received by you'
                       END AS direction
                FROM skill_requests r
                LEFT JOIN users requester ON requester.id = r.requester_id
                LEFT JOIN users receiver ON receiver.id = r.receiver_id
                LEFT JOIN skills sk ON sk.id = r.skill_id
                WHERE r.requester_id = ? OR r.receiver_id = ?
                ORDER BY r.created_at DESC
                LIMIT 100
                """;

            try (PreparedStatement ps = con.prepareStatement(requestSql)) {
                ps.setInt(1, userId);
                ps.setInt(2, userId);
                ps.setInt(3, userId);
                ps.setInt(4, userId);

                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        Map<String, Object> row = new HashMap<>();
                        row.put("id", rs.getInt("id"));
                        row.put("otherName", rs.getString("other_name"));
                        row.put("skillName", rs.getString("skill_name"));
                        row.put("status", rs.getString("status"));
                        row.put("createdAt", rs.getTimestamp("created_at"));
                        row.put("direction", rs.getString("direction"));
                        requests.add(row);
                    }
                }
            }

            req.setAttribute("skills", skills);
            req.setAttribute("requests", requests);
            req.setAttribute("search", search == null ? "" : search);
            req.getRequestDispatcher("/WEB-INF/views/requests.jsp")
                    .forward(req, res);

        } catch (SQLException ex) {
            throw new ServletException("Unable to load learning requests.", ex);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {

        Integer userId = (Integer) req.getSession().getAttribute("userId");

        if (userId == null) {
            res.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        String action = value(req, "action");

        try (Connection con = Db.get()) {
            con.setAutoCommit(false);

            try {
                switch (action) {
                    case "send" -> sendRequest(con, userId, req);
                    case "accept" -> updateRequest(con, userId, req, "accepted");
                    case "decline" -> updateRequest(con, userId, req, "cancelled");
                    default -> throw new IllegalArgumentException("Invalid request action.");
                }

                con.commit();
                req.getSession().setAttribute("flash", "Request updated successfully.");

            } catch (Exception ex) {
                con.rollback();
                req.getSession().setAttribute(
                        "flashError",
                        ex.getMessage() == null ? "Unable to update request." : ex.getMessage()
                );
            }

        } catch (SQLException ex) {
            throw new ServletException("Request operation failed.", ex);
        }

        res.sendRedirect(req.getContextPath() + "/app/requests");
    }

    private void sendRequest(Connection con, int userId, HttpServletRequest req)
            throws SQLException {

        int skillId = integer(req, "skillId");

        String checkSql = """
            SELECT user_id, skill_name
            FROM skills
            WHERE id = ? AND LOWER(skill_type) = 'teach'
            """;

        int receiverId;
        String skillName;

        try (PreparedStatement ps = con.prepareStatement(checkSql)) {
            ps.setInt(1, skillId);

            try (ResultSet rs = ps.executeQuery()) {
                if (!rs.next()) {
                    throw new IllegalArgumentException("This skill is no longer available.");
                }
                receiverId = rs.getInt("user_id");
                skillName = rs.getString("skill_name");
            }
        }

        if (receiverId == userId) {
            throw new IllegalArgumentException("You cannot send a request to yourself.");
        }

        String duplicateSql = """
            SELECT COUNT(*)
            FROM skill_requests
            WHERE requester_id = ?
              AND receiver_id = ?
              AND skill_id = ?
              AND LOWER(status) = 'pending'
            """;

        try (PreparedStatement ps = con.prepareStatement(duplicateSql)) {
            ps.setInt(1, userId);
            ps.setInt(2, receiverId);
            ps.setInt(3, skillId);

            try (ResultSet rs = ps.executeQuery()) {
                rs.next();
                if (rs.getInt(1) > 0) {
                    throw new IllegalArgumentException("You already have a pending request for this skill.");
                }
            }
        }

        String insertSql = """
            INSERT INTO skill_requests (requester_id, receiver_id, skill_id, status)
            VALUES (?, ?, ?, 'pending')
            """;

        try (PreparedStatement ps = con.prepareStatement(insertSql)) {
            ps.setInt(1, userId);
            ps.setInt(2, receiverId);
            ps.setInt(3, skillId);
            ps.executeUpdate();
        }

        notifyUser(con, receiverId,
                "New learning request",
                "Someone has requested to learn: " + skillName,
                "/app/requests");
    }

    private void updateRequest(Connection con, int userId,
                               HttpServletRequest req, String newStatus)
            throws SQLException {

        int requestId = integer(req, "requestId");

        String sql = """
            UPDATE skill_requests
            SET status = ?
            WHERE id = ?
              AND receiver_id = ?
              AND LOWER(status) = 'pending'
            RETURNING requester_id, skill_id
            """;

        int requesterId;
        int skillId;

        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, newStatus);
            ps.setInt(2, requestId);
            ps.setInt(3, userId);

            try (ResultSet rs = ps.executeQuery()) {
                if (!rs.next()) {
                    throw new IllegalArgumentException(
                            "This request is no longer pending or does not belong to you.");
                }
                requesterId = rs.getInt("requester_id");
                skillId = rs.getInt("skill_id");
            }
        }

        String skillName = "your requested skill";

        try (PreparedStatement ps = con.prepareStatement(
                "SELECT skill_name FROM skills WHERE id = ?")) {
            ps.setInt(1, skillId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) skillName = rs.getString(1);
            }
        }

        String title = newStatus.equals("accepted")
                ? "Learning request accepted"
                : "Learning request declined";

        String message = newStatus.equals("accepted")
                ? "Your request for " + skillName + " was accepted."
                : "Your request for " + skillName + " was declined.";

        notifyUser(con, requesterId, title, message, "/app/requests");
    }

    private void notifyUser(Connection con, int userId,
                            String title, String message, String url)
            throws SQLException {

        String sql = """
            INSERT INTO notifications
                (user_id, title, message, type, action_url)
            VALUES (?, ?, ?, 'request', ?)
            """;

        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.setString(2, title);
            ps.setString(3, message);
            ps.setString(4, url);
            ps.executeUpdate();
        }
    }

    private static int integer(HttpServletRequest req, String key) {
        try {
            return Integer.parseInt(value(req, key));
        } catch (NumberFormatException ex) {
            throw new IllegalArgumentException("Invalid request details.");
        }
    }

    private static String value(HttpServletRequest req, String key) {
        String value = req.getParameter(key);
        return value == null ? "" : value.trim();
    }
}
