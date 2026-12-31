
package com.skillbridge.dao;

import com.skillbridge.util.Db;
import java.sql.*;

public class UserDao {

    public record User(int id, String name, String hash, String role) {}

    // Find user by email for login
    public User findByEmail(String email) throws SQLException {

        String sql = """
            SELECT id, full_name, password_hash, role
            FROM users
            WHERE LOWER(email) = LOWER(?)
            """;

        try (Connection c = Db.get();
             PreparedStatement p = c.prepareStatement(sql)) {

            p.setString(1, email);

            try (ResultSet r = p.executeQuery()) {

                if (r.next()) {
                    return new User(
                        r.getInt("id"),
                        r.getString("full_name"),
                        r.getString("password_hash"),
                        r.getString("role")
                    );
                }
            }
        }

        return null;
    }

    // Create user and wallet in one transaction
    public void create(
            String name,
            String email,
            String mobile,
            String college,
            String hash
    ) throws SQLException {

        try (Connection c = Db.get()) {

            c.setAutoCommit(false);

            try {
                int userId;

                String userSql = """
                    INSERT INTO users
                    (full_name, email, mobile, college, password_hash)
                    VALUES (?, ?, ?, ?, ?)
                    RETURNING id
                    """;

                try (PreparedStatement p =
                        c.prepareStatement(userSql)) {

                    p.setString(1, name);
                    p.setString(2, email);
                    p.setString(3, mobile);
                    p.setString(4, college);
                    p.setString(5, hash);

                    try (ResultSet r = p.executeQuery()) {

                        if (!r.next()) {
                            throw new SQLException(
                                "User registration failed."
                            );
                        }

                        userId = r.getInt("id");
                    }
                }

                // Actual database table is wallet (singular)
                // coins has default value 0
                String walletSql =
                    "INSERT INTO wallet (user_id) VALUES (?)";

                try (PreparedStatement p =
                        c.prepareStatement(walletSql)) {

                    p.setInt(1, userId);
                    p.executeUpdate();
                }

                c.commit();

            } catch (SQLException e) {

                try {
                    c.rollback();
                } catch (SQLException rollbackError) {
                    e.addSuppressed(rollbackError);
                }

                throw e;
            }
        }
    }

    // Dashboard statistics
    public int[] dashboard(int userId) throws SQLException {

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
                )
            """;

        try (Connection c = Db.get();
             PreparedStatement p = c.prepareStatement(sql)) {

            p.setInt(1, userId);
            p.setInt(2, userId);
            p.setInt(3, userId);

            try (ResultSet r = p.executeQuery()) {

                if (r.next()) {
                    return new int[] {
                        r.getInt(1),
                        r.getInt(2),
                        r.getInt(3)
                    };
                }
            }
        }

        return new int[] {0, 0, 0};
    }
}
