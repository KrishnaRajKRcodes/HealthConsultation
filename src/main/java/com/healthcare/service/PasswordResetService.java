package com.healthcare.service;

import com.healthcare.util.DBConnection;
import com.healthcare.util.PasswordUtil;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.security.SecureRandom;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.Base64;
import java.util.HexFormat;

public class PasswordResetService {

    private static final SecureRandom SECURE_RANDOM = new SecureRandom();
    private static final int TOKEN_BYTES = 32;
    private static final int EXPIRY_MINUTES = 20;

    /**
     * Creates a single-use reset token for an active user matching {@code email}.
     * Returns the raw token if an active user exists, or {@code null} otherwise
     * (callers should still show a generic confirmation message to prevent enumeration).
     */
    public String createResetToken(String email) {
        if (email == null || email.isBlank()) {
            return null;
        }
        String normalizedEmail = email.trim();
        String findUserSql = "SELECT id FROM users WHERE LOWER(TRIM(email)) = LOWER(?) AND active = 1";
        String insertTokenSql =
                "INSERT INTO password_reset_tokens (user_id, token_hash, expires_at, used) " +
                "VALUES (?, ?, DATE_ADD(NOW(), INTERVAL ? MINUTE), 0)";

        try (Connection conn = DBConnection.get();
             PreparedStatement findPs = conn.prepareStatement(findUserSql)) {

            findPs.setString(1, normalizedEmail);
            try (ResultSet rs = findPs.executeQuery()) {
                if (!rs.next()) {
                    return null;
                }
                int userId = rs.getInt("id");
                String rawToken = generateRawToken();
                String tokenHash = sha256Hex(rawToken);

                try (PreparedStatement insertPs = conn.prepareStatement(insertTokenSql)) {
                    insertPs.setInt(1, userId);
                    insertPs.setString(2, tokenHash);
                    insertPs.setInt(3, EXPIRY_MINUTES);
                    insertPs.executeUpdate();
                }
                return rawToken;
            }
        } catch (SQLException e) {
            throw new IllegalStateException("Failed to create password reset token", e);
        }
    }

    /**
     * Validates a reset token and updates the user's password hash if valid and unexpired.
     */
    public boolean resetPassword(String rawToken, String newPassword) {
        if (rawToken == null || rawToken.isBlank() || newPassword == null || newPassword.isEmpty()) {
            return false;
        }

        String tokenHash = sha256Hex(rawToken.trim());
        String lookupSql =
                "SELECT prt.id, prt.user_id " +
                "FROM password_reset_tokens prt " +
                "JOIN users u ON u.id = prt.user_id " +
                "WHERE prt.token_hash = ? AND prt.used = 0 AND prt.expires_at > NOW() AND u.active = 1";
        String updateUserSql = "UPDATE users SET password_hash = ? WHERE id = ? AND active = 1";
        String markUsedSql = "UPDATE password_reset_tokens SET used = 1 WHERE id = ? AND used = 0";

        try (Connection conn = DBConnection.get()) {
            conn.setAutoCommit(false);
            try {
                long tokenId;
                int userId;

                try (PreparedStatement lookupPs = conn.prepareStatement(lookupSql)) {
                    lookupPs.setString(1, tokenHash);
                    try (ResultSet rs = lookupPs.executeQuery()) {
                        if (!rs.next()) {
                            conn.rollback();
                            return false;
                        }
                        tokenId = rs.getLong("id");
                        userId = rs.getInt("user_id");
                    }
                }

                String newHash = PasswordUtil.hash(newPassword);

                try (PreparedStatement updateUserPs = conn.prepareStatement(updateUserSql)) {
                    updateUserPs.setString(1, newHash);
                    updateUserPs.setInt(2, userId);
                    if (updateUserPs.executeUpdate() != 1) {
                        conn.rollback();
                        return false;
                    }
                }

                try (PreparedStatement markUsedPs = conn.prepareStatement(markUsedSql)) {
                    markUsedPs.setLong(1, tokenId);
                    if (markUsedPs.executeUpdate() != 1) {
                        conn.rollback();
                        return false;
                    }
                }

                conn.commit();
                return true;
            } catch (SQLException ex) {
                conn.rollback();
                throw ex;
            } finally {
                conn.setAutoCommit(true);
            }
        } catch (SQLException e) {
            throw new IllegalStateException("Failed to reset password", e);
        }
    }

    private String generateRawToken() {
        byte[] bytes = new byte[TOKEN_BYTES];
        SECURE_RANDOM.nextBytes(bytes);
        return Base64.getUrlEncoder().withoutPadding().encodeToString(bytes);
    }

    private String sha256Hex(String value) {
        try {
            MessageDigest digest = MessageDigest.getInstance("SHA-256");
            byte[] hashed = digest.digest(value.getBytes(StandardCharsets.UTF_8));
            return HexFormat.of().formatHex(hashed);
        } catch (NoSuchAlgorithmException e) {
            throw new IllegalStateException("SHA-256 not available", e);
        }
    }
}