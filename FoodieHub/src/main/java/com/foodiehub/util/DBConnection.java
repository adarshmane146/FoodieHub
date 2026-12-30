package com.foodiehub.util;

import java.io.IOException;
import java.io.InputStream;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;
import java.util.Properties;

/**
 * Reusable JDBC connection utility for FoodieHub.
 * Loads database credentials from src/main/resources/db.properties
 * so passwords are never hardcoded in Java or JSP files.
 */
public final class DBConnection {

    private static final String PROPERTIES_FILE = "db.properties";
    private static final String DRIVER_CLASS = "com.mysql.cj.jdbc.Driver";

    private static String dbUrl;
    private static String dbUsername;
    private static String dbPassword;

    static {
        // 1. Load MySQL Connector/J driver class
        try {
            Class.forName(DRIVER_CLASS);
        } catch (ClassNotFoundException e) {
            throw new ExceptionInInitializerError(
                "MySQL JDBC Driver not found. Check mysql-connector-j in pom.xml: " + e.getMessage()
            );
        }

        // 2. Load database properties from classpath
        Properties props = new Properties();
        try (InputStream input = DBConnection.class.getClassLoader().getResourceAsStream(PROPERTIES_FILE)) {
            if (input == null) {
                throw new ExceptionInInitializerError(
                    "Could not find " + PROPERTIES_FILE + " in src/main/resources."
                );
            }
            props.load(input);
        } catch (IOException e) {
            throw new ExceptionInInitializerError(
                "Failed to read " + PROPERTIES_FILE + ": " + e.getMessage()
            );
        }

        dbUrl = props.getProperty("db.url");
        dbUsername = props.getProperty("db.username");
        dbPassword = props.getProperty("db.password");

        if (dbUrl == null || dbUrl.isBlank() || dbUsername == null || dbUsername.isBlank()) {
            throw new ExceptionInInitializerError(
                "db.url and db.username must be set in " + PROPERTIES_FILE
            );
        }
    }

    // Private constructor prevents creating objects of this utility class
    private DBConnection() {
    }

    /**
     * Opens and returns a new MySQL database connection.
     * Always close it using try-with-resources in DAO methods.
     */
    public static Connection getConnection() throws SQLException {
        return DriverManager.getConnection(dbUrl, dbUsername, dbPassword);
    }

    /**
     * Quick standalone test: right-click this file in Eclipse -> Run As -> Java Application.
     */
    public static void main(String[] args) {
        try (Connection conn = getConnection()) {
            System.out.println("SUCCESS! Connected to database: " + conn.getCatalog());
        } catch (SQLException e) {
            System.err.println("CONNECTION FAILED: " + e.getMessage());
            System.err.println("Check that MySQL 8 is running and db.properties has the right password.");
        }
    }
}
