package com.adda.pts.dao;

import com.adda.pts.model.User;
import java.sql.SQLException;
import java.util.List;

/**
 * DAO interface for User CRUD operations.
 */
public interface UserDao {

    /** Insert a new user. Returns generated userId, or -1 on failure. */
    int addUser(User user) throws SQLException;

    /** Update an existing user. Password updated only when non-blank. */
    boolean updateUser(User user) throws SQLException;

    /** Soft-delete or hard-delete a user by ID. */
    boolean deleteUser(int userId) throws SQLException;

    /** Fetch a single user by primary key. */
    User getUserById(int userId) throws SQLException;

    /** Fetch a single user by username (used for login). */
    User getUserByUsername(String username) throws SQLException;

    /** Fetch all users ordered by userId. */
    List<User> getAllUsers() throws SQLException;

    /** Check whether a username already exists (for validation). */
    boolean isUsernameExists(String username) throws SQLException;

    /** Check whether an email already exists (for validation). */
    boolean isEmailExists(String email) throws SQLException;
}
