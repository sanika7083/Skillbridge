
package com.skillbridge.web;

import com.skillbridge.util.Db;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.io.ByteArrayInputStream;
import java.sql.*;
import java.util.*;
import java.awt.image.BufferedImage;
import javax.imageio.ImageIO;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;

@MultipartConfig(
    fileSizeThreshold = 1024 * 1024,
    maxFileSize = 2 * 1024 * 1024,
    maxRequestSize = 3 * 1024 * 1024
)
@WebServlet("/app/*")
public class ModuleServlet extends HttpServlet {

    private static final Set<String> MODULES = Set.of(
        "profile", "skills", "partners", "requests",
        "sessions", "community", "resources",
        "notifications", "wallet", "achievements"
    );

    @Override
    protected void doGet(HttpServletRequest q, HttpServletResponse s)
            throws ServletException, IOException {

        String path = q.getPathInfo();
        String module = path == null ? "/dashboard" : path;

        if (module.equals("/dashboard")) {
            dashboard(q, s);
            return;
        }

        String key = module.substring(1);

        if (!MODULES.contains(key)) {
            s.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }

        Integer uid = (Integer) q.getSession().getAttribute("userId");

        if (uid == null) {
            s.sendRedirect(q.getContextPath() + "/login");
            return;
        }

        try (Connection c = Db.get()) {

            q.setAttribute("module", key);
            q.setAttribute(
                "rows",
                load(c, uid, key, q.getParameter("q"))
            );

            q.getRequestDispatcher(
                "/WEB-INF/views/module.jsp"
            ).forward(q, s);

        } catch (SQLException e) {
            throw new ServletException(
                "Unable to load module: " + key, e
            );
        }
    }

    @Override
    protected void doPost(HttpServletRequest q, HttpServletResponse s)
            throws ServletException, IOException {

        String path = q.getPathInfo();
        String key = path == null ? "" : path.substring(1);

        Integer uid = (Integer) q.getSession().getAttribute("userId");

        if (uid == null) {
            s.sendRedirect(q.getContextPath() + "/login");
            return;
        }

        if (!MODULES.contains(key)) {
            s.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }

        try (Connection c = Db.get()) {

            c.setAutoCommit(false);

            try {
                String action = value(q, "action");

                switch (key) {

                    case "profile" ->
                        profile(c, uid, q);

                    case "skills" ->
                        skill(c, uid, q, action);

                    case "community" ->
                        post(c, uid, q, action);

                    case "resources" ->
                        resource(c, uid, q);

                    case "notifications" ->
                        notification(c, uid, action);

                    case "requests" ->
                        request(c, uid, q, action);

                    case "sessions" ->
                        updateSession(c, uid, q, action);

                    default ->
                        throw new IllegalArgumentException(
                            "This action is not available."
                        );
                }

                c.commit();

                q.getSession().setAttribute(
                    "flash",
                    "Changes saved successfully."
                );

            } catch (Exception e) {

                try {
                    c.rollback();
                } catch (SQLException rollbackError) {
                    e.addSuppressed(rollbackError);
                }

                q.getSession().setAttribute(
                    "flashError",
                    e.getMessage() == null
                        ? "Unable to save changes."
                        : e.getMessage()
                );
            }

        } catch (SQLException e) {
            throw new ServletException(
                "Database operation failed.", e
            );
        }

        s.sendRedirect(q.getContextPath() + "/app/" + key);
    }

    // -------------------------------------------------
    // DASHBOARD
    // -------------------------------------------------

    private void dashboard(HttpServletRequest q, HttpServletResponse s)
            throws ServletException, IOException {

        Integer id = (Integer) q.getSession().getAttribute("userId");

        if (id == null) {
            s.sendRedirect(q.getContextPath() + "/login");
            return;
        }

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
                    (SELECT coins FROM wallet WHERE user_id = ?),
                    0
                ),

                (SELECT COUNT(*)
                 FROM sessions x
                 JOIN skill_requests r ON r.id = x.request_id
                 WHERE (r.requester_id = ? OR r.receiver_id = ?)
                 AND LOWER(x.status) = 'completed'),

                (SELECT COUNT(*)
                 FROM sessions x
                 JOIN skill_requests r ON r.id = x.request_id
                 WHERE (r.requester_id = ? OR r.receiver_id = ?)
                 AND LOWER(x.status) = 'scheduled'
                 AND (x.session_date + x.session_time)
                     >= CURRENT_TIMESTAMP)
            """;

        try (Connection c = Db.get();
             PreparedStatement p = c.prepareStatement(sql)) {

            for (int i = 1; i <= 7; i++) {
                p.setInt(i, id);
            }

            try (ResultSet r = p.executeQuery()) {

                if (r.next()) {
                    q.setAttribute("stats", new int[] {
                        r.getInt(1),
                        r.getInt(2),
                        r.getInt(3),
                        r.getInt(4),
                        r.getInt(5)
                    });
                }
            }

            q.getRequestDispatcher(
                "/WEB-INF/views/dashboard.jsp"
            ).forward(q, s);

        } catch (SQLException e) {
            throw new ServletException(
                "Dashboard loading failed.", e
            );
        }
    }

    // -------------------------------------------------
    // LOAD MODULE DATA
    // -------------------------------------------------

    private List<Map<String, Object>> load(
            Connection c,
            int id,
            String module,
            String search
    ) throws SQLException {

        String sql = switch (module) {

            case "profile" -> """
                SELECT
                    full_name,
                    email,
                    mobile,
                    college,
                    COALESCE(course, ''),
                    COALESCE(academic_year, ''),
                    COALESCE(about, ''),
                    COALESCE(profile_photo, '')
                FROM users
                WHERE id = ?
                """;

            case "skills" -> """
                SELECT
                    id,
                    skill_name,
                    skill_type,
                    '' AS level,
                    COALESCE(description, '')
                FROM skills
                WHERE user_id = ?
                ORDER BY id DESC
                """;

            case "partners" -> """
                SELECT
                    u.id,
                    u.full_name,
                    u.college,
                    COALESCE(u.about, '')
                FROM users u
                WHERE u.id <> ?
                AND (
                    LOWER(u.full_name) LIKE LOWER(?)
                    OR LOWER(COALESCE(u.about, '')) LIKE LOWER(?)
                    OR LOWER(COALESCE(u.college, '')) LIKE LOWER(?)
                )
                AND COALESCE(u.is_active, TRUE) = TRUE
                ORDER BY u.full_name
                LIMIT 50
                """;

            case "requests" -> """
                SELECT
                    r.id,
                    u.full_name,
                    sk.skill_name,
                    UPPER(r.status),
                    r.created_at
                FROM skill_requests r
                JOIN users u
                  ON u.id = CASE
                    WHEN r.requester_id = ? THEN r.receiver_id
                    ELSE r.requester_id
                  END
                LEFT JOIN skills sk
                  ON sk.id = r.skill_id
                WHERE r.requester_id = ?
                   OR r.receiver_id = ?
                ORDER BY r.created_at DESC
                """;

            case "sessions" -> """
                SELECT
                    x.id,
                    COALESCE(sk.skill_name, 'Skill Session'),
                    COALESCE(
                        x.session_date::text || ' ' ||
                        x.session_time::text,
                        ''
                    ),
                    x.duration_minutes,
                    UPPER(x.status),
                    COALESCE(x.meeting_link, '')
                FROM sessions x
                JOIN skill_requests r ON r.id = x.request_id
                LEFT JOIN skills sk ON sk.id = r.skill_id
                WHERE r.requester_id = ?
                   OR r.receiver_id = ?
                ORDER BY x.session_date DESC NULLS LAST
                """;

            case "community" -> """
                SELECT
                    p.id,
                    COALESCE(u.full_name, 'Student'),
                    p.category,
                    p.content,
                    p.created_at,
                    (
                        SELECT COUNT(*)
                        FROM community_post_likes l
                        WHERE l.post_id = p.id
                    )
                FROM community_posts p
                LEFT JOIN users u ON u.id = p.user_id
                ORDER BY p.created_at DESC
                LIMIT 100
                """;

            case "resources" -> """
                SELECT
                    id,
                    title,
                    COALESCE(resource_url, ''),
                    COALESCE(category, 'Other')
                FROM resources
                ORDER BY created_at DESC
                LIMIT 100
                """;

            case "notifications" -> """
                SELECT
                    id,
                    message,
                    COALESCE(action_url, ''),
                    is_read,
                    created_at
                FROM notifications
                WHERE user_id = ?
                ORDER BY created_at DESC
                LIMIT 100
                """;

            case "wallet" -> """
                SELECT COALESCE(coins, 0)
                FROM wallet
                WHERE user_id = ?
                """;

            case "achievements" -> """
                SELECT
                    a.icon,
                    a.name,
                    a.description,
                    a.points,
                    COALESCE(ua.progress, 0) AS progress,
                    a.criteria_target,
                    COALESCE(ua.is_unlocked, FALSE) AS is_unlocked,
                    ua.earned_at
                FROM achievements a
                LEFT JOIN user_achievements ua
                    ON ua.achievement_id = a.id
                   AND ua.user_id = ?
                WHERE a.is_active = TRUE
                ORDER BY
                    COALESCE(ua.is_unlocked, FALSE) DESC,
                    a.points DESC,
                    a.id
                """;

            default -> throw new IllegalArgumentException(
                "Unknown module: " + module
            );
        };

        List<Map<String, Object>> rows = new ArrayList<>();

        try (PreparedStatement p = c.prepareStatement(sql)) {

            if (module.equals("partners")) {

                String term = "%" +
                    (search == null ? "" : search.trim()) + "%";

                p.setInt(1, id);
                p.setString(2, term);
                p.setString(3, term);
                p.setString(4, term);

            } else if (module.equals("requests")) {

                p.setInt(1, id);
                p.setInt(2, id);
                p.setInt(3, id);

            } else if (module.equals("sessions")) {

                p.setInt(1, id);
                p.setInt(2, id);

            } else if (!module.equals("community")
                    && !module.equals("resources")) {

                p.setInt(1, id);
            }

            try (ResultSet r = p.executeQuery()) {

                ResultSetMetaData metadata = r.getMetaData();
                int count = metadata.getColumnCount();

                while (r.next()) {

                    Map<String, Object> row = new LinkedHashMap<>();

                    for (int i = 1; i <= count; i++) {
                        row.put("c" + i, r.getObject(i));
                    }

                    rows.add(row);
                }
            }
        }

        return rows;
    }

    // -------------------------------------------------
    // PROFILE AND PHOTO UPLOAD
    // -------------------------------------------------

    private void profile(
            Connection c,
            int id,
            HttpServletRequest q
    ) throws Exception {

        String name = need(q, "name");
        String mobile = need(q, "mobile");
        String college = need(q, "college");

        if (name.length() > 100
                || mobile.length() > 15
                || college.length() > 150) {
            throw new IllegalArgumentException(
                "Please check the length of your profile details."
            );
        }

        String photoPath = null;
        Part photo = q.getPart("photo");

        if (photo != null && photo.getSize() > 0) {

            if (photo.getSize() > 2 * 1024 * 1024) {
                throw new IllegalArgumentException(
                    "Profile photo must be 2 MB or smaller."
                );
            }

            byte[] bytes;

            try (var input = photo.getInputStream()) {
                bytes = input.readAllBytes();
            }

            BufferedImage image = ImageIO.read(
                new ByteArrayInputStream(bytes)
            );

            if (image == null) {
                throw new IllegalArgumentException(
                    "Upload a valid JPG or PNG image."
                );
            }

            boolean png =
                bytes.length >= 8
                && bytes[0] == (byte) 0x89
                && bytes[1] == 0x50
                && bytes[2] == 0x4E
                && bytes[3] == 0x47;

            boolean jpg =
                bytes.length >= 3
                && bytes[0] == (byte) 0xFF
                && bytes[1] == (byte) 0xD8
                && bytes[2] == (byte) 0xFF;

            if (!png && !jpg) {
                throw new IllegalArgumentException(
                    "Only JPG and PNG photos are supported."
                );
            }

            String extension = png ? ".png" : ".jpg";
            String filename = UUID.randomUUID() + extension;

            String uploadDirectory = q.getServletContext()
                .getRealPath("/assets/uploads/profiles");

            if (uploadDirectory == null) {
                throw new ServletException(
                    "Profile upload directory is unavailable."
                );
            }

            Path directory = Paths.get(uploadDirectory);
            Files.createDirectories(directory);

            Path destination = directory.resolve(filename);
            Files.write(destination, bytes);

            photoPath = q.getContextPath()
                + "/assets/uploads/profiles/" + filename;
        }

        String sql = """
            UPDATE users
            SET
                full_name = ?,
                mobile = ?,
                college = ?,
                course = ?,
                academic_year = ?,
                about = ?,
                profile_photo = COALESCE(?, profile_photo)
            WHERE id = ?
            """;

        try (PreparedStatement p = c.prepareStatement(sql)) {

            p.setString(1, name);
            p.setString(2, mobile);
            p.setString(3, college);
            p.setString(4, value(q, "course"));
            p.setString(5, value(q, "year"));
            p.setString(6, value(q, "about"));
            p.setString(7, photoPath);
            p.setInt(8, id);

            if (p.executeUpdate() == 0) {
                throw new IllegalArgumentException(
                    "Profile not found."
                );
            }
        }

        q.getSession().setAttribute("userName", name);

        if (photoPath != null) {
            q.getSession().setAttribute(
                "profilePhoto", photoPath
            );
        }
    }

    // -------------------------------------------------
    // SKILLS
    // -------------------------------------------------

    private void skill(
            Connection c,
            int id,
            HttpServletRequest q,
            String action
    ) throws SQLException {

        if (action.equalsIgnoreCase("delete")) {

            String sql = """
                DELETE FROM skills
                WHERE id = ? AND user_id = ?
                """;

            try (PreparedStatement p = c.prepareStatement(sql)) {

                p.setInt(1, Integer.parseInt(need(q, "id")));
                p.setInt(2, id);

                if (p.executeUpdate() == 0) {
                    throw new IllegalArgumentException(
                        "Skill not found or you cannot delete it."
                    );
                }
            }

            return;
        }

        String type = need(q, "type").toLowerCase(Locale.ROOT);

        if (!Set.of("teach", "learn").contains(type)) {
            throw new IllegalArgumentException(
                "Choose Teach or Learn."
            );
        }

        String sql = """
            INSERT INTO skills
                (user_id, skill_name, skill_type, description)
            VALUES (?, ?, ?, ?)
            """;

        try (PreparedStatement p = c.prepareStatement(sql)) {

            p.setInt(1, id);
            p.setString(2, need(q, "name"));
            p.setString(3, type);
            p.setString(4, value(q, "description"));

            p.executeUpdate();
        }
    }

    // -------------------------------------------------
    // COMMUNITY
    // -------------------------------------------------

    private void post(
            Connection c,
            int id,
            HttpServletRequest q,
            String action
    ) throws SQLException {

        if (action.equalsIgnoreCase("delete")) {

            String sql = """
                DELETE FROM community_posts
                WHERE id = ? AND user_id = ?
                """;

            try (PreparedStatement p = c.prepareStatement(sql)) {

                p.setInt(1, Integer.parseInt(need(q, "id")));
                p.setInt(2, id);

                if (p.executeUpdate() == 0) {
                    throw new IllegalArgumentException(
                        "Post not found or you cannot delete it."
                    );
                }
            }

            return;
        }

        String category = value(q, "category");

        if (category.isBlank()) {
            category = "Discussion";
        }

        String sql = """
            INSERT INTO community_posts
                (user_id, category, content)
            VALUES (?, ?, ?)
            """;

        try (PreparedStatement p = c.prepareStatement(sql)) {

            p.setInt(1, id);
            p.setString(2, category);
            p.setString(3, need(q, "content"));

            p.executeUpdate();
        }
    }

    // -------------------------------------------------
    // RESOURCES
    // -------------------------------------------------

    private void resource(
            Connection c,
            int id,
            HttpServletRequest q
    ) throws SQLException {

        String url = need(q, "url");

        if (!url.matches("https?://[^\\s]+")) {
            throw new IllegalArgumentException(
                "Enter a valid HTTP or HTTPS resource URL."
            );
        }

        String sql = """
            INSERT INTO resources
                (user_id, title, resource_url, category)
            VALUES (?, ?, ?, ?)
            """;

        try (PreparedStatement p = c.prepareStatement(sql)) {

            p.setInt(1, id);
            p.setString(2, need(q, "title"));
            p.setString(3, url);

            String category = value(q, "category");

            p.setString(
                4,
                category.isBlank() ? "Other" : category
            );

            p.executeUpdate();
        }
    }

    // -------------------------------------------------
    // NOTIFICATIONS
    // -------------------------------------------------

    private void notification(
            Connection c,
            int id,
            String action
    ) throws SQLException {

        if (action.equalsIgnoreCase("all")) {

            String sql = """
                UPDATE notifications
                SET is_read = TRUE,
                    read_at = CURRENT_TIMESTAMP
                WHERE user_id = ?
                """;

            try (PreparedStatement p = c.prepareStatement(sql)) {
                p.setInt(1, id);
                p.executeUpdate();
            }

        } else {

            String sql = """
                UPDATE notifications
                SET is_read = TRUE,
                    read_at = CURRENT_TIMESTAMP
                WHERE user_id = ? AND id = ?
                """;

            try (PreparedStatement p = c.prepareStatement(sql)) {

                p.setInt(1, id);
                p.setInt(2, Integer.parseInt(action));
                p.executeUpdate();
            }
        }
    }

    // -------------------------------------------------
    // REQUESTS
    // -------------------------------------------------

    private void request(
            Connection c,
            int id,
            HttpServletRequest q,
            String action
    ) throws SQLException {

        String status;

        if (action.equalsIgnoreCase("ACCEPTED")) {
            status = "accepted";

        } else if (action.equalsIgnoreCase("REJECTED")) {
            status = "cancelled";

        } else {
            throw new IllegalArgumentException(
                "Invalid request action."
            );
        }

        String sql = """
            UPDATE skill_requests
            SET status = ?
            WHERE id = ?
              AND receiver_id = ?
              AND LOWER(status) = 'pending'
            """;

        try (PreparedStatement p = c.prepareStatement(sql)) {

            p.setString(1, status);
            p.setInt(2, Integer.parseInt(need(q, "id")));
            p.setInt(3, id);

            if (p.executeUpdate() == 0) {
                throw new IllegalArgumentException(
                    "Request is no longer pending or does not belong to you."
                );
            }
        }
    }

    // -------------------------------------------------
    // SESSIONS
    // -------------------------------------------------

    private void updateSession(
            Connection c,
            int id,
            HttpServletRequest q,
            String action
    ) throws SQLException {

        int sessionId = Integer.parseInt(need(q, "id"));

        if (action.equalsIgnoreCase("cancel")) {

            String sql = """
                UPDATE sessions
                SET status = 'cancelled',
                    updated_at = CURRENT_TIMESTAMP
                WHERE id = ?
                  AND LOWER(status) = 'scheduled'
                  AND request_id IN (
                      SELECT id
                      FROM skill_requests
                      WHERE requester_id = ?
                         OR receiver_id = ?
                  )
                """;

            try (PreparedStatement p = c.prepareStatement(sql)) {

                p.setInt(1, sessionId);
                p.setInt(2, id);
                p.setInt(3, id);

                if (p.executeUpdate() == 0) {
                    throw new IllegalArgumentException(
                        "Session cannot be cancelled."
                    );
                }
            }

            return;
        }

        String link = value(q, "meetingLink");

        if (!link.isBlank()
                && !link.matches(
                    "https://meet\\.google\\.com/[a-zA-Z0-9-]+/?"
                )) {

            throw new IllegalArgumentException(
                "Enter a valid Google Meet URL."
            );
        }

        String sql = """
            UPDATE sessions
            SET meeting_link = ?,
                updated_at = CURRENT_TIMESTAMP
            WHERE id = ?
              AND request_id IN (
                  SELECT id
                  FROM skill_requests
                  WHERE receiver_id = ?
              )
            """;

        try (PreparedStatement p = c.prepareStatement(sql)) {

            p.setString(1, link.isBlank() ? null : link);
            p.setInt(2, sessionId);
            p.setInt(3, id);

            if (p.executeUpdate() == 0) {
                throw new IllegalArgumentException(
                    "Session not found or you cannot update its meeting link."
                );
            }
        }
    }

    // -------------------------------------------------
    // HELPERS
    // -------------------------------------------------

    private static String value(
            HttpServletRequest q,
            String key
    ) {

        String result = q.getParameter(key);

        return result == null ? "" : result.trim();
    }

    private static String need(
            HttpServletRequest q,
            String key
    ) {

        String result = value(q, key);

        if (result.isBlank()) {
            throw new IllegalArgumentException(
                "Please complete all required fields."
            );
        }

        return result;
    }
}
