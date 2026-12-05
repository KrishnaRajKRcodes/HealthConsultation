package com.healthcare;

import com.healthcare.util.DBConnection;
import org.junit.jupiter.api.Test;

import java.sql.Connection;
import java.sql.ResultSet;
import java.sql.Statement;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertNotNull;
import static org.junit.jupiter.api.Assertions.assertTrue;

public class DatabaseIntegrationTest {

    @Test
    public void testRealDatabaseConnection() throws Exception {
        try (Connection connection = DBConnection.get()) {
            assertNotNull(connection);
            assertFalse(connection.isClosed());

            try (Statement statement = connection.createStatement();
                 ResultSet resultSet = statement.executeQuery("SELECT 1")) {
                assertTrue(resultSet.next());
                assertEquals(1, resultSet.getInt(1));
            }
        }
    }

    @Test
    public void testAppointmentsTableExists() throws Exception {
        try (Connection connection = DBConnection.get();
             Statement statement = connection.createStatement();
             ResultSet resultSet = statement.executeQuery("SHOW TABLES LIKE 'appointments'")) {
            assertTrue(resultSet.next(), "appointments table should exist");
        }
    }

    @Test
    public void testBookingLockTableExists() throws Exception {
        try (Connection connection = DBConnection.get();
             Statement statement = connection.createStatement();
             ResultSet resultSet = statement.executeQuery("SHOW TABLES LIKE 'doctor_booking_locks'")) {
            assertTrue(resultSet.next(), "doctor_booking_locks table should exist");
        }
    }

    @Test
    public void testTransactionAutoCommitToggleAndRollback() throws Exception {
        try (Connection connection = DBConnection.get()) {
            boolean originalAutoCommit = connection.getAutoCommit();
            connection.setAutoCommit(false);
            assertFalse(connection.getAutoCommit());
            connection.rollback();
            connection.setAutoCommit(originalAutoCommit);
            assertEquals(originalAutoCommit, connection.getAutoCommit());
        }
    }
}