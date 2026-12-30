package com.foodiehub.util;

import org.mindrot.jbcrypt.BCrypt;

/**
 * Utility class for secure BCrypt password hashing and verification.
 */
public final class PasswordUtil {

    // Cost factor 10 is a strong, standard balance of security and speed.
    private static final int BCRYPT_WORKLOAD = 10;

    private PasswordUtil() {
    }

    /**
     * Converts a plain-text password into a salted BCrypt hash.
     */
    public static String hashPassword(String plainPassword) {
        if (plainPassword == null || plainPassword.isBlank()) {
            throw new IllegalArgumentException("Password cannot be empty.");
        }
        return BCrypt.hashpw(plainPassword, BCrypt.gensalt(BCRYPT_WORKLOAD));
    }

    /**
     * Checks whether a plain-text password matches a stored BCrypt hash.
     */
    public static boolean verifyPassword(String plainPassword, String storedHash) {
        if (plainPassword == null || plainPassword.isEmpty() || storedHash == null || storedHash.isEmpty()) {
            return false;
        }
        // Guard against placeholder or non-BCrypt strings
        if (!storedHash.startsWith("$2a$") && !storedHash.startsWith("$2b$") && !storedHash.startsWith("$2y$")) {
            return false;
        }
        try {
            return BCrypt.checkpw(plainPassword, storedHash);
        } catch (IllegalArgumentException e) {
            return false;
        }
    }
}
