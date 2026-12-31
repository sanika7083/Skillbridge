
package com.skillbridge.web;

import com.skillbridge.util.Db;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.net.URI;
import java.sql.*;
import java.time.LocalDate;
import java.time.LocalTime;
import java.util.*;

@WebServlet("/app/sessions/*")
public class SessionServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {

        Integer userId = (Integer) req.getSession().getAttribute("userId");
        if (userId == null) {
            res.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        List<Map<String, Object>> sessions = new ArrayList<>();
        List<Map<String, Object>> acceptedRequests = new ArrayList<>();

        String sessionSql = """
            SELECT s.id, s.request_id, s.session_date, s.session_time,
                   s.status, s.duration_minutes, s.meeting_link, s.notes,
                   s.scheduled_by, s.completed_at,
                   sk.skill_name,
                   requester.id AS requester_id,
                   requester.full_name AS requester_name,
                   receiver.id AS receiver_id,
                   receiver.full_name AS receiver_name,
                   CASE WHEN s.scheduled_by = ? THEN 'Scheduled by you'
                        ELSE 'Scheduled by partner' END AS schedule_direction,
                   (SELECT COUNT(*) FROM session_completions sc
                    WHERE sc.session_id = s.id) AS completion_count,
                   (SELECT COUNT(*) FROM session_feedback sf
                    WHERE sf.session_id = s.id) AS feedback_count
            FROM sessions s
            JOIN skill_requests r ON r.id = s.request_id
            LEFT JOIN skills sk ON sk.id = r.skill_id
            LEFT JOIN users requester ON requester.id = r.requester_id
            LEFT JOIN users receiver ON receiver.id = r.receiver_id
            WHERE r.requester_id = ? OR r.receiver_id = ?
            ORDER BY s.session_date DESC, s.session_time DESC
            LIMIT 100
            """;

        String requestSql = """
            SELECT r.id, sk.skill_name,
                   requester.full_name AS requester_name,
                   receiver.full_name AS receiver_name,
                   CASE WHEN r.requester_id = ? THEN 'You requested'
                        ELSE 'They requested' END AS direction
            FROM skill_requests r
            LEFT JOIN skills sk ON sk.id = r.skill_id
            LEFT JOIN users requester ON requester.id = r.requester_id
            LEFT JOIN users receiver ON receiver.id = r.receiver_id
            WHERE (r.requester_id = ? OR r.receiver_id = ?)
              AND LOWER(r.status) = 'accepted'
              AND NOT EXISTS (
                  SELECT 1 FROM sessions s WHERE s.request_id = r.id
              )
            ORDER BY r.created_at DESC
            LIMIT 100
            """;

        try (Connection con = Db.get()) {

            try (PreparedStatement ps = con.prepareStatement(sessionSql)) {
                ps.setInt(1, userId);
                ps.setInt(2, userId);
                ps.setInt(3, userId);

                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        Map<String, Object> row = new HashMap<>();
                        row.put("id", rs.getInt("id"));
                        row.put("requestId", rs.getInt("request_id"));
                        row.put("date", rs.getDate("session_date"));
                        row.put("time", rs.getTime("session_time"));
                        row.put("status", rs.getString("status"));
                        row.put("duration", rs.getInt("duration_minutes"));
                        row.put("meetingLink", rs.getString("meeting_link"));
                        row.put("notes", rs.getString("notes"));
                        row.put("skillName", rs.getString("skill_name"));
                        row.put("requesterId", rs.getInt("requester_id"));
                        row.put("requesterName", rs.getString("requester_name"));
                        row.put("receiverId", rs.getInt("receiver_id"));
                        row.put("receiverName", rs.getString("receiver_name"));
                        row.put("direction", rs.getString("schedule_direction"));
                        row.put("completionCount", rs.getInt("completion_count"));
                        row.put("feedbackCount", rs.getInt("feedback_count"));
                        sessions.add(row);
                    }
                }
            }

            try (PreparedStatement ps = con.prepareStatement(requestSql)) {
                ps.setInt(1, userId);
                ps.setInt(2, userId);
                ps.setInt(3, userId);

                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        Map<String, Object> row = new HashMap<>();
                        row.put("id", rs.getInt("id"));
                        row.put("skillName", rs.getString("skill_name"));
                        row.put("requesterName", rs.getString("requester_name"));
                        row.put("receiverName", rs.getString("receiver_name"));
                        row.put("direction", rs.getString("direction"));
                        acceptedRequests.add(row);
                    }
                }
            }

            req.setAttribute("sessions", sessions);
            req.setAttribute("acceptedRequests", acceptedRequests);

            req.getRequestDispatcher("/WEB-INF/views/sessions.jsp")
                    .forward(req, res);

        } catch (SQLException ex) {
            throw new ServletException("Unable to load sessions.", ex);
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
                    case "schedule" -> schedule(con, userId, req);
                    case "link" -> updateLink(con, userId, req);
                    case "cancel" -> cancel(con, userId, req);
                    case "complete" -> complete(con, userId, req);
                    case "feedback" -> feedback(con, userId, req);
                    default -> throw new IllegalArgumentException("Invalid session action.");
                }

                con.commit();
                req.getSession().setAttribute("sessionFlash",
                        "Session updated successfully.");

            } catch (Exception ex) {
                con.rollback();
                req.getSession().setAttribute("sessionFlashError",
                        ex.getMessage() == null
                                ? "Unable to update session."
                                : ex.getMessage());
            }

        } catch (SQLException ex) {
            throw new ServletException("Session operation failed.", ex);
        }

        res.sendRedirect(req.getContextPath() + "/app/sessions");
    }

    private void schedule(Connection con, int userId, HttpServletRequest req)
            throws Exception {

        int requestId = number(req, "requestId");
        LocalDate date = LocalDate.parse(value(req, "sessionDate"));
        LocalTime time = LocalTime.parse(value(req, "sessionTime"));
        int duration = number(req, "duration");
        String notes = value(req, "notes");

        if (!date.isAfter(LocalDate.now())
                && !(date.equals(LocalDate.now()) && time.isAfter(LocalTime.now()))) {
            throw new IllegalArgumentException("Please select a future date and time.");
        }

        if (duration < 15 || duration > 240) {
            throw new IllegalArgumentException("Duration must be between 15 and 240 minutes.");
        }

        int otherUser;

        String check = """
            SELECT requester_id, receiver_id
            FROM skill_requests
            WHERE id = ? AND LOWER(status) = 'accepted'
              AND (requester_id = ? OR receiver_id = ?)
            FOR UPDATE
            """;

        try (PreparedStatement ps = con.prepareStatement(check)) {
            ps.setInt(1, requestId);
            ps.setInt(2, userId);
            ps.setInt(3, userId);

            try (ResultSet rs = ps.executeQuery()) {
                if (!rs.next()) {
                    throw new IllegalArgumentException(
                            "Only participants of an accepted request can schedule a session.");
                }

                int requester = rs.getInt("requester_id");
                int receiver = rs.getInt("receiver_id");
                otherUser = requester == userId ? receiver : requester;
            }
        }

        String insert = """
            INSERT INTO sessions
                (request_id, session_date, session_time, status,
                 duration_minutes, notes, scheduled_by)
            VALUES (?, ?, ?, 'scheduled', ?, ?, ?)
            """;

        try (PreparedStatement ps = con.prepareStatement(insert)) {
            ps.setInt(1, requestId);
            ps.setDate(2, java.sql.Date.valueOf(date));
            ps.setTime(3, Time.valueOf(time));
            ps.setInt(4, duration);
            ps.setString(5, notes.isBlank() ? null : notes);
            ps.setInt(6, userId);
            ps.executeUpdate();
        }

        notifyUser(con, otherUser, "New session scheduled",
                "A learning session has been scheduled. Open Sessions to view details.");
    }

    private void updateLink(Connection con, int userId, HttpServletRequest req)
            throws Exception {

        int sessionId = number(req, "sessionId");
        String link = value(req, "meetingLink");

        URI uri;
        try {
            uri = URI.create(link);
        } catch (Exception ex) {
            throw new IllegalArgumentException("Enter a valid meeting URL.");
        }

        if (!("https".equalsIgnoreCase(uri.getScheme())
                || "http".equalsIgnoreCase(uri.getScheme()))
                || uri.getHost() == null) {
            throw new IllegalArgumentException("Meeting link must be a valid HTTP or HTTPS URL.");
        }

        String sql = """
            UPDATE sessions s
            SET meeting_link = ?, updated_at = CURRENT_TIMESTAMP
            FROM skill_requests r
            WHERE s.request_id = r.id
              AND s.id = ?
              AND LOWER(s.status) = 'scheduled'
              AND (r.requester_id = ? OR r.receiver_id = ?)
            """;

        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, link);
            ps.setInt(2, sessionId);
            ps.setInt(3, userId);
            ps.setInt(4, userId);

            if (ps.executeUpdate() != 1) {
                throw new IllegalArgumentException("Session not found or no longer editable.");
            }
        }

        notifyPartner(con, sessionId, userId,
                "Meeting link updated", "The meeting link for your session was updated.");
    }

    private void cancel(Connection con, int userId, HttpServletRequest req)
            throws Exception {

        int sessionId = number(req, "sessionId");

        String sql = """
            UPDATE sessions s
            SET status = 'cancelled', updated_at = CURRENT_TIMESTAMP
            FROM skill_requests r
            WHERE s.request_id = r.id
              AND s.id = ?
              AND LOWER(s.status) = 'scheduled'
              AND (r.requester_id = ? OR r.receiver_id = ?)
            """;

        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, sessionId);
            ps.setInt(2, userId);
            ps.setInt(3, userId);

            if (ps.executeUpdate() != 1) {
                throw new IllegalArgumentException("Session cannot be cancelled.");
            }
        }

        notifyPartner(con, sessionId, userId,
                "Session cancelled", "Your learning session has been cancelled.");
    }
private void complete(Connection con, int userId, HttpServletRequest req)
        throws Exception {

    int sessionId = number(req, "sessionId");

    String check = """
        SELECT s.status,
               s.session_date,
               s.session_time,
               s.duration_minutes,
               r.requester_id,
               r.receiver_id
        FROM sessions s
        JOIN skill_requests r ON r.id = s.request_id
        WHERE s.id = ?
        FOR UPDATE OF s
        """;

    int otherUser;

    try (PreparedStatement ps = con.prepareStatement(check)) {
        ps.setInt(1, sessionId);

        try (ResultSet rs = ps.executeQuery()) {
            if (!rs.next()) {
                throw new IllegalArgumentException("Session not found.");
            }

            if (!"scheduled".equalsIgnoreCase(rs.getString("status"))) {
                throw new IllegalArgumentException("This session is not active.");
            }

            int requester = rs.getInt("requester_id");
            int receiver = rs.getInt("receiver_id");

            if (requester != userId && receiver != userId) {
                throw new IllegalArgumentException(
                    "You are not a participant of this session."
                );
            }

            otherUser = requester == userId ? receiver : requester;

            java.time.LocalDate date =
                rs.getDate("session_date").toLocalDate();

            java.time.LocalTime time =
                rs.getTime("session_time").toLocalTime();

            int duration = rs.getInt("duration_minutes");

            java.time.LocalDateTime end =
                java.time.LocalDateTime.of(date, time)
                    .plusMinutes(duration);

            if (java.time.LocalDateTime.now().isBefore(end)) {
                throw new IllegalArgumentException(
                    "You can confirm completion only after the scheduled session duration ends."
                );
            }
        }
    }

    String insert = """
        INSERT INTO session_completions (session_id, user_id)
        VALUES (?, ?)
        ON CONFLICT (session_id, user_id) DO NOTHING
        """;

    try (PreparedStatement ps = con.prepareStatement(insert)) {
        ps.setInt(1, sessionId);
        ps.setInt(2, userId);
        ps.executeUpdate();
    }

    int confirmations;

    try (PreparedStatement ps = con.prepareStatement(
            "SELECT COUNT(*) FROM session_completions WHERE session_id = ?")) {

        ps.setInt(1, sessionId);

        try (ResultSet rs = ps.executeQuery()) {
            rs.next();
            confirmations = rs.getInt(1);
        }
    }

    if (confirmations >= 2) {
        try (PreparedStatement ps = con.prepareStatement("""
            UPDATE sessions
            SET status = 'completed',
                completed_at = CURRENT_TIMESTAMP,
                updated_at = CURRENT_TIMESTAMP
            WHERE id = ? AND LOWER(status) = 'scheduled'
            """)) {

            ps.setInt(1, sessionId);
            ps.executeUpdate();
        }
    }

    notifyUser(
        con,
        otherUser,
        "Session completion confirmation",
        confirmations >= 2
            ? "Both participants confirmed completion."
            : "Your partner confirmed the session. Please confirm it too."
    );
}
    
    private void feedback(Connection con, int userId, HttpServletRequest req)
            throws Exception {

        int sessionId = number(req, "sessionId");
        int rating = number(req, "rating");
        String comment = value(req, "feedback");

        if (rating < 1 || rating > 5) {
            throw new IllegalArgumentException("Rating must be between 1 and 5.");
        }

        if (comment.length() > 1000) {
            throw new IllegalArgumentException("Feedback must be under 1000 characters.");
        }

        String check = """
            SELECT r.requester_id, r.receiver_id, s.status
            FROM sessions s
            JOIN skill_requests r ON r.id = s.request_id
            WHERE s.id = ?
            """;

        try (PreparedStatement ps = con.prepareStatement(check)) {
            ps.setInt(1, sessionId);

            try (ResultSet rs = ps.executeQuery()) {
                if (!rs.next()) throw new IllegalArgumentException("Session not found.");

                int requester = rs.getInt("requester_id");
                int receiver = rs.getInt("receiver_id");

                if (requester != userId && receiver != userId) {
                    throw new IllegalArgumentException("You are not a participant of this session.");
                }

                if (!"completed".equalsIgnoreCase(rs.getString("status"))) {
                    throw new IllegalArgumentException(
                            "Both participants must confirm completion before feedback.");
                }
            }
        }

        String insert = """
            INSERT INTO session_feedback (session_id, reviewer_id, rating, feedback)
            VALUES (?, ?, ?, ?)
            ON CONFLICT (session_id, reviewer_id) DO UPDATE
            SET rating = EXCLUDED.rating,
                feedback = EXCLUDED.feedback
            """;

        try (PreparedStatement ps = con.prepareStatement(insert)) {
            ps.setInt(1, sessionId);
            ps.setInt(2, userId);
            ps.setInt(3, rating);
            ps.setString(4, comment.isBlank() ? null : comment);
            ps.executeUpdate();
        }
    }

    private void notifyPartner(Connection con, int sessionId, int userId,
                               String title, String message) throws SQLException {

        String sql = """
            SELECT CASE WHEN r.requester_id = ? THEN r.receiver_id
                        ELSE r.requester_id END
            FROM sessions s
            JOIN skill_requests r ON r.id = s.request_id
            WHERE s.id = ?
              AND (r.requester_id = ? OR r.receiver_id = ?)
            """;

        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.setInt(2, sessionId);
            ps.setInt(3, userId);
            ps.setInt(4, userId);

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    notifyUser(con, rs.getInt(1), title, message);
                }
            }
        }
    }

    private void notifyUser(Connection con, int userId,
                            String title, String message) throws SQLException {

        String sql = """
            INSERT INTO notifications (user_id, title, message, type, action_url)
            VALUES (?, ?, ?, 'session', '/app/sessions')
            """;

        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.setString(2, title);
            ps.setString(3, message);
            ps.executeUpdate();
        }
    }

    private static int number(HttpServletRequest req, String key) {
        try {
            return Integer.parseInt(value(req, key));
        } catch (NumberFormatException ex) {
            throw new IllegalArgumentException("Invalid session details.");
        }
    }

    private static String value(HttpServletRequest req, String key) {
        String v = req.getParameter(key);
        return v == null ? "" : v.trim();
    }
}
