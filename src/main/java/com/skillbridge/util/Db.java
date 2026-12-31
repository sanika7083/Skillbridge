
package com.skillbridge.util;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

public final class Db {

    private Db() {}

    public static Connection get() throws SQLException {

        try {
            Class.forName("org.postgresql.Driver");
        } catch (ClassNotFoundException e) {
            throw new SQLException(
                "PostgreSQL JDBC Driver not found.", e
            );
        }

        String url = env(
            "DB_URL",
            "jdbc:postgresql://localhost:5432/skillbridge"
        );

        String user = env("DB_USER", "postgres");
        String password = System.getenv("DB_PASSWORD");

        if (password == null || password.isBlank()) {
            throw new SQLException(
                "DB_PASSWORD environment variable is not configured."
            );
        }

        return DriverManager.getConnection(url, user, password);
    }

    private static String env(String key, String fallback) {
        String value = System.getenv(key);
        return value == null || value.isBlank()
            ? fallback
            : value;
    }
}
