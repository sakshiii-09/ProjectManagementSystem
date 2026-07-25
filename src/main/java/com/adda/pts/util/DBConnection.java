package com.adda.pts.util;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

/**
 * Utility class — returns a JDBC connection to the PTS database.
 * Update the constants below to match your MySQL setup.
 */
public class DBConnection {

    private static final String DRIVER = "com.mysql.cj.jdbc.Driver";
    private static final String URL    = "jdbc:mysql://localhost:3306/pts_db?useSSL=false&serverTimezone=UTC";
    private static final String USER   = "root";
    private static final String PASS   = "Root";

    // Prevent instantiation
    private DBConnection() {}

    /**
     * Returns a new JDBC connection.
     * Caller is responsible for closing it.
     */
    public static Connection getConnection() throws SQLException {
        try {
            Class.forName(DRIVER);
        } catch (ClassNotFoundException e) {
            throw new SQLException("MySQL JDBC Driver not found: " + e.getMessage(), e);
        }
        return DriverManager.getConnection(URL, USER, PASS);
    }
}
