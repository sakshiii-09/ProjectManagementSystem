package com.adda.pts.service;

import com.adda.pts.model.User;
import java.sql.SQLException;
import java.util.List;

/**
 * Service interface for User business logic.
 */
public interface UserService {

    /**
     * Add a new user.
     * Validates uniqueness and hashes the password before persisting.
     * Returns the generated userId, or -1 on failure.
     */
    int addUser(User user) throws SQLException;

    /**
     * Update an existing user.
     * If password is blank it is left unchanged.
     * Returns true on success.
     */
    boolean updateUser(User user) throws SQLException;

    /**
     * Delete a user by ID.
     * Returns true on success.
     */
    boolean deleteUser(int userId) throws SQLException;

    /** Fetch a user by primary key. */
    User getUserById(int userId) throws SQLException;

    /** Fetch all users. */
    List<User> getAllUsers() throws SQLException;

    /**
     * Validate login credentials.
     * Returns the User if credentials match, null otherwise.
     */
    User validateLogin(String username, String password) throws SQLException;
}
