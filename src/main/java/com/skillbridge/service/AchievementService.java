
package com.skillbridge.service;

import java.sql.*;

public final class AchievementService {

    private AchievementService() {}

    public static void refresh(Connection c, int userId)
            throws SQLException {

        String sql = """
            SELECT id, criteria_type, criteria_target
            FROM achievements
            WHERE is_active = TRUE
            """;

        try (PreparedStatement p = c.prepareStatement(sql);
             ResultSet r = p.executeQuery()) {

            while (r.next()) {
                long achievementId = r.getLong("id");
                String type = r.getString("criteria_type");
                int target = r.getInt("criteria_target");

                int progress = getProgress(c, userId, type);

                String save = """
                    INSERT INTO user_achievements
                        (user_id, achievement_id, progress,
                         is_unlocked, earned_at)
                    VALUES (?, ?, ?, ?, CASE WHEN ? >= ?
                        THEN CURRENT_TIMESTAMP ELSE NULL END)
                    ON CONFLICT (user_id, achievement_id)
                    DO UPDATE SET
                        progress = EXCLUDED.progress,
                        is_unlocked =
                            user_achievements.is_unlocked
                            OR EXCLUDED.is_unlocked,
                        earned_at = CASE
                            WHEN user_achievements.is_unlocked
                                THEN user_achievements.earned_at
                            WHEN EXCLUDED.is_unlocked
                                THEN CURRENT_TIMESTAMP
                            ELSE NULL
                        END
                    """;

                try (PreparedStatement s = c.prepareStatement(save)) {
                    s.setInt(1, userId);
                    s.setLong(2, achievementId);
                    s.setInt(3, progress);
                    s.setBoolean(4, progress >= target);
                    s.setInt(5, progress);
                    s.setInt(6, target);
                    s.executeUpdate();
                }
            }
        }
    }

    private static int getProgress(
            Connection c, int userId, String type)
            throws SQLException {

        String sql = switch (type.toLowerCase()) {
            case "skills" ->
                "SELECT COUNT(*) FROM skills WHERE user_id = ?";
            case "posts" ->
                "SELECT COUNT(*) FROM community_posts WHERE user_id = ?";
            case "sessions" -> """
                SELECT COUNT(*)
                FROM sessions s
                JOIN skill_requests r ON r.id = s.request_id
                WHERE (r.requester_id = ? OR r.receiver_id = ?)
                  AND LOWER(s.status) = 'completed'
                """;
            case "certificates" ->
                "SELECT COUNT(*) FROM certificates WHERE user_id = ?";
            default -> null;
        };

        if (sql == null) return 0;

        try (PreparedStatement p = c.prepareStatement(sql)) {
            p.setInt(1, userId);
            if (type.equalsIgnoreCase("sessions")) {
                p.setInt(2, userId);
            }

            try (ResultSet r = p.executeQuery()) {
                return r.next() ? r.getInt(1) : 0;
            }
        }
    }
}
