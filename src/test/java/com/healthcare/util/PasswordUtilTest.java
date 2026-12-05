package com.healthcare.util;

import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertNotEquals;
import static org.junit.jupiter.api.Assertions.assertNotNull;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertTrue;

import org.junit.jupiter.api.Test;

class PasswordUtilTest {

    @Test
    void hashAndVerify_succeedsForMatchingPassword() {
        String hash1 = PasswordUtil.hash("StrongPass!123");
        String hash2 = PasswordUtil.hash("StrongPass!123");

        assertNotNull(hash1);
        assertTrue(hash1.contains(":"));
        assertNotEquals(hash1, hash2, "Each hash should use a fresh random salt");
        assertTrue(PasswordUtil.verify("StrongPass!123", hash1));
        assertFalse(PasswordUtil.verify("WrongPass!123", hash1));
    }

    @Test
    void verify_returnsFalseForMalformedOrNullInputs() {
        assertFalse(PasswordUtil.verify("secret", null));
        assertFalse(PasswordUtil.verify(null, "salt:hash"));
        assertFalse(PasswordUtil.verify("secret", "not-a-valid-format"));
        assertFalse(PasswordUtil.verify("secret", "%%%:%%%"));
    }

    @Test
    void hash_rejectsNullOrEmptyPassword() {
        assertThrows(IllegalArgumentException.class, () -> PasswordUtil.hash(null));
        assertThrows(IllegalArgumentException.class, () -> PasswordUtil.hash(""));
    }
}