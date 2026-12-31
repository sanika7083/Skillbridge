
package com.skillbridge.service;

import com.skillbridge.util.Db;
import org.mindrot.jbcrypt.BCrypt;

import java.security.SecureRandom;
import java.nio.charset.StandardCharsets;
import java.sql.*;

public class PasswordResetService {

    private static final SecureRandom RANDOM = new SecureRandom();
    private final EmailService emailService = new EmailService();

    public void requestOtp(String email) throws Exception {

        int userId;
        String recipient;

        try (Connection c = Db.get();
             PreparedStatement p = c.prepareStatement(
                 "SELECT id, email FROM users WHERE LOWER(email)=LOWER(?)"
             )) {

            p.setString(1, email.trim());

            try (ResultSet r = p.executeQuery()) {
                if (!r.next()) return;
                userId = r.getInt("id");
                recipient = r.getString("email");
            }
        }

        long otpId;
        String otp = String.format("%06d", RANDOM.nextInt(1000000));
        String hash = BCrypt.hashpw(otp, BCrypt.gensalt(10));

        try (Connection c = Db.get()) {

            try (PreparedStatement p = c.prepareStatement("""
                SELECT COUNT(*)
                FROM password_reset_otps
                WHERE user_id = ?
                AND created_at > CURRENT_TIMESTAMP - INTERVAL '60 seconds'
                AND consumed_at IS NULL
                """)) {

                p.setInt(1, userId);

                try (ResultSet r = p.executeQuery()) {
                    if (r.next() && r.getInt(1) > 0) return;
                }
            }

            String sql = """
                INSERT INTO password_reset_otps
                (user_id, channel, otp_hash, expires_at)
                VALUES (?, 'email', ?, CURRENT_TIMESTAMP + INTERVAL '5 minutes')
                RETURNING id
                """;

            try (PreparedStatement p = c.prepareStatement(sql)) {
                p.setInt(1, userId);
                p.setString(2, hash);

                try (ResultSet r = p.executeQuery()) {
                    r.next();
                    otpId = r.getLong(1);
                }
            }
        }

        try {
            emailService.sendOtp(recipient, otp);
        } catch (Exception e) {
            try (Connection c = Db.get();
                 PreparedStatement p = c.prepareStatement(
                     "DELETE FROM password_reset_otps WHERE id = ?"
                 )) {
                p.setLong(1, otpId);
                p.executeUpdate();
            }
            throw e;
        }
    }

    public int verifyOtp(String email, String otp)
            throws SQLException {

        try (Connection c = Db.get()) {

            c.setAutoCommit(false);

            try {
                int userId;
                long otpId;
                String storedHash;
                Timestamp expiry;
                int attempts;

                String sql = """
                    SELECT o.id, o.user_id, o.otp_hash,
                           o.expires_at, o.attempts
                    FROM password_reset_otps o
                    JOIN users u ON u.id = o.user_id
                    WHERE LOWER(u.email) = LOWER(?)
                    AND o.channel = 'email'
                    AND o.consumed_at IS NULL
                    ORDER BY o.created_at DESC
                    LIMIT 1
                    FOR UPDATE OF o
                    """;

                try (PreparedStatement p = c.prepareStatement(sql)) {
                    p.setString(1, email);

                    try (ResultSet r = p.executeQuery()) {
                        if (!r.next()) {
                            c.rollback();
                            return 0;
                        }

                        otpId = r.getLong("id");
                        userId = r.getInt("user_id");
                        storedHash = r.getString("otp_hash");
                        expiry = r.getTimestamp("expires_at");
                        attempts = r.getInt("attempts");
                    }
                }

                if (attempts >= 5 ||
                        expiry.before(new Timestamp(System.currentTimeMillis()))) {
                    c.rollback();
                    return 0;
                }

                if (otp == null ||
                        !BCrypt.checkpw(otp, storedHash)) {

                    try (PreparedStatement p = c.prepareStatement("""
                        UPDATE password_reset_otps
                        SET attempts = attempts + 1
                        WHERE id = ?
                        """)) {
                        p.setLong(1, otpId);
                        p.executeUpdate();
                    }

                    c.commit();
                    return 0;
                }

                try (PreparedStatement p = c.prepareStatement("""
                    UPDATE password_reset_otps
                    SET consumed_at = CURRENT_TIMESTAMP
                    WHERE id = ?
                    """)) {
                    p.setLong(1, otpId);
                    p.executeUpdate();
                }

                c.commit();
                return userId;

            } catch (SQLException | RuntimeException e) {
                c.rollback();
                throw e;
            }
        }
    }

    public void resetPassword(int userId, String password)
            throws SQLException {

        if (password == null ||
                password.length() < 8 ||
                password.getBytes(StandardCharsets.UTF_8).length > 72) {
            throw new IllegalArgumentException(
                "Password must be 8 to 72 characters."
            );
        }

        String hash = BCrypt.hashpw(password, BCrypt.gensalt(10));

        try (Connection c = Db.get();
             PreparedStatement p = c.prepareStatement(
                 "UPDATE users SET password_hash = ? WHERE id = ?"
             )) {

            p.setString(1, hash);
            p.setInt(2, userId);
            p.executeUpdate();
        }
    }
}
