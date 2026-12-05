package com.healthcare.util;

import com.zaxxer.hikari.HikariConfig;
import com.zaxxer.hikari.HikariDataSource;
import java.io.IOException;
import java.io.InputStream;
import java.sql.Connection;
import java.sql.SQLException;
import java.util.Properties;

/**
 * Central database connection manager using HikariCP connection pooling.
 * Configuration comes from db.properties on the classpath.
 */
public final class DBConnection {

    private static final Properties PROPS = new Properties();
    private static final HikariDataSource DATA_SOURCE;

    static {
        try {
            InputStream in = DBConnection.class
                    .getClassLoader()
                    .getResourceAsStream("db.properties");

            if (in == null) {
                throw new IllegalStateException("db.properties not found on classpath.");
            }

            try (InputStream stream = in) {
                PROPS.load(stream);
            }

            HikariConfig config = new HikariConfig();
            config.setPoolName("HealthPlatformHikariPool");

            String driver = PROPS.getProperty("driver");
            if (driver != null && !driver.isBlank()) {
                config.setDriverClassName(driver.trim());
            }

            config.setJdbcUrl(requireProperty("url"));
            config.setUsername(requireProperty("username"));

            String password = PROPS.getProperty("password");
            config.setPassword(password != null ? password : "");

            config.setMaximumPoolSize(intProp("pool.maxSize", 10));
            config.setMinimumIdle(intProp("pool.minIdle", 2));
            config.setConnectionTimeout(longProp("pool.connectionTimeoutMs", 10000L));
            config.setIdleTimeout(longProp("pool.idleTimeoutMs", 600000L));
            config.setMaxLifetime(longProp("pool.maxLifetimeMs", 1800000L));

            DATA_SOURCE = new HikariDataSource(config);
        } catch (IOException | RuntimeException e) {
            throw new ExceptionInInitializerError(
                    "Cannot initialize database connection pool: " + e.getMessage()
            );
        }
    }

    private DBConnection() {
    }

    private static String requireProperty(String key) {
        String value = PROPS.getProperty(key);
        if (value == null || value.isBlank()) {
            throw new IllegalStateException("Missing required property in db.properties: " + key);
        }
        return value.trim();
    }

    private static int intProp(String key, int fallback) {
        String raw = PROPS.getProperty(key);
        if (raw == null || raw.isBlank()) {
            return fallback;
        }
        try {
            return Integer.parseInt(raw.trim());
        } catch (NumberFormatException e) {
            return fallback;
        }
    }

    private static long longProp(String key, long fallback) {
        String raw = PROPS.getProperty(key);
        if (raw == null || raw.isBlank()) {
            return fallback;
        }
        try {
            return Long.parseLong(raw.trim());
        } catch (NumberFormatException e) {
            return fallback;
        }
    }

    /**
     * Gets a connection from the HikariCP connection pool.
     */
    public static Connection get() throws SQLException {
        return DATA_SOURCE.getConnection();
    }

    /**
     * Closes the HikariCP connection pool on application shutdown.
     */
    public static void close() {
        if (DATA_SOURCE != null && !DATA_SOURCE.isClosed()) {
            DATA_SOURCE.close();
        }
    }
}