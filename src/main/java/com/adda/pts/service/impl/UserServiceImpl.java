package com.adda.pts.service.impl;

import com.adda.pts.dao.UserDao;
import com.adda.pts.dao.impl.UserDaoImpl;
import com.adda.pts.model.User;
import com.adda.pts.service.UserService;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.sql.SQLException;
import java.util.List;

/**
 * Business-logic implementation of UserService.
 *
 * Responsibilities:
 *  - Input validation (blank fields, duplicate username/email)
 *  - SHA-256 password hashing
 *  - Delegating persistence to UserDao
 */
public class UserServiceImpl implements UserService {

    private final UserDao userDao;

    public UserServiceImpl() {
        this.userDao = new UserDaoImpl();
    }

    // ─── Password hashing ────────────────────────────────────────────────────

    /**
     * Returns a hex-encoded SHA-256 hash of the plain-text password.
     * Replace with BCrypt in a production system.
     */
    private String hashPassword(String plain) {
        try {
            MessageDigest md = MessageDigest.getInstance("SHA-256");
            byte[] bytes = md.digest(plain.getBytes(StandardCharsets.UTF_8));
            StringBuilder sb = new StringBuilder();
            for (byte b : bytes) sb.append(String.format("%02x", b));
            return sb.toString();
        } catch (NoSuchAlgorithmException e) {
            throw new RuntimeException("SHA-256 algorithm not available", e);
        }
    }

    // ─── Service methods ─────────────────────────────────────────────────────

    @Override
    public int addUser(User user) throws SQLException {
        // Validate required fields
        if (isBlank(user.getUsername())) throw new IllegalArgumentException("Username is required.");
        if (isBlank(user.getFullName()))  throw new IllegalArgumentException("Full name is required.");
        if (isBlank(user.getEmail()))     throw new IllegalArgumentException("Email is required.");
        if (isBlank(user.getPassword()))  throw new IllegalArgumentException("Password is required.");
        if (isBlank(user.getRole()))      throw new IllegalArgumentException("Role is required.");

        // Validate role value
        validateRole(user.getRole());

        // Uniqueness checks
        if (userDao.isUsernameExists(user.getUsername()))
            throw new IllegalArgumentException("Username '" + user.getUsername() + "' is already taken.");
        if (userDao.isEmailExists(user.getEmail()))
            throw new IllegalArgumentException("Email '" + user.getEmail() + "' is already registered.");

        // Hash password before saving
        user.setPassword(hashPassword(user.getPassword()));

        // Default status
        if (isBlank(user.getStatus())) user.setStatus("Active");

        return userDao.addUser(user);
    }

    @Override
    public boolean updateUser(User user) throws SQLException {
        if (user.getUserId() <= 0)       throw new IllegalArgumentException("Invalid user ID.");
        if (isBlank(user.getFullName())) throw new IllegalArgumentException("Full name is required.");
        if (isBlank(user.getEmail()))    throw new IllegalArgumentException("Email is required.");
        if (isBlank(user.getRole()))     throw new IllegalArgumentException("Role is required.");

        validateRole(user.getRole());

        // Hash password only when a new one is provided
        if (!isBlank(user.getPassword())) {
            user.setPassword(hashPassword(user.getPassword()));
        } else {
            user.setPassword(null);  // signal DAO to skip password column
        }

        return userDao.updateUser(user);
    }

    @Override
    public boolean deleteUser(int userId) throws SQLException {
        if (userId <= 0) throw new IllegalArgumentException("Invalid user ID.");
        return userDao.deleteUser(userId);
    }

    @Override
    public User getUserById(int userId) throws SQLException {
        return userDao.getUserById(userId);
    }

    @Override
    public List<User> getAllUsers() throws SQLException {
        return userDao.getAllUsers();
    }

    @Override
    public User validateLogin(String username, String password) throws SQLException {
        if (isBlank(username) || isBlank(password)) return null;
        User user = userDao.getUserByUsername(username);
        if (user == null) return null;
        if (!"Active".equalsIgnoreCase(user.getStatus())) return null;
        return hashPassword(password).equals(user.getPassword()) ? user : null;
    }

    // ─── Private helpers ─────────────────────────────────────────────────────

    private boolean isBlank(String s) {
        return s == null || s.isBlank();
    }

    private void validateRole(String role) {
        if (!role.equals("ROLE_ADMIN") && !role.equals("ROLE_MANAGER") && !role.equals("ROLE_EMPLOYEE")) {
            throw new IllegalArgumentException("Invalid role: " + role +
                ". Must be ROLE_ADMIN, ROLE_MANAGER, or ROLE_EMPLOYEE.");
        }
    }
}
