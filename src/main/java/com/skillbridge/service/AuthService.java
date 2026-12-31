
package com.skillbridge.service;

import com.skillbridge.dao.UserDao;
import org.mindrot.jbcrypt.BCrypt;

import java.sql.SQLException;
import java.nio.charset.StandardCharsets;
import java.util.Locale;

public class AuthService {

    private final UserDao users = new UserDao();

    // Registration
    // Returns null on success, otherwise an error message
    public String register(
            String name,
            String email,
            String mobile,
            String college,
            String password
    ) throws SQLException {

        name = clean(name);
        email = clean(email).toLowerCase(Locale.ROOT);
        mobile = clean(mobile);
        college = clean(college);

        if (name.length() < 2 || name.length() > 100) {
            return "Enter your full name (2 to 100 characters).";
        }

        if (email.length() > 150 ||
                !email.matches("[^\\s@]+@[^\\s@]+\\.[^\\s@]+")) {
            return "Enter a valid email address.";
        }

        if (!mobile.matches("[6-9]\\d{9}")) {
            return "Enter a valid 10-digit mobile number.";
        }

        if (college.length() < 2 || college.length() > 150) {
            return "Enter your college name.";
        }

        if (password == null ||
                password.length() < 8 ||
                password.getBytes(StandardCharsets.UTF_8).length > 72) {

            return "Password must be 8 to 72 characters.";
        }

        String hashedPassword =
                BCrypt.hashpw(password, BCrypt.gensalt(10));

        try {

            users.create(
                name,
                email,
                mobile,
                college,
                hashedPassword
            );

        } catch (SQLException e) {

            // PostgreSQL unique constraint violation
            if ("23505".equals(e.getSQLState())) {
                return "This email is already registered.";
            }

            throw e;
        }

        return null;
    }

    // Login
    public UserDao.User login(
            String email,
            String password
    ) throws SQLException {

        if (password == null || password.isEmpty()) {
            return null;
        }

        UserDao.User user =
                users.findByEmail(clean(email));

        if (user == null || user.hash() == null) {
            return null;
        }

        // Support hashes created with Node bcrypt ($2b$)
        String hash = user.hash().replaceFirst(
            "^\\$2b\\$",
            "\\$2a\\$"
        );

        if (BCrypt.checkpw(password, hash)) {
            return user;
        }

        return null;
    }

    private static String clean(String value) {
        return value == null ? "" : value.trim();
    }
}
