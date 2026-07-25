package com.adda.pts.dao.impl;

import com.adda.pts.dao.UserDao;
import com.adda.pts.model.User;
import com.adda.pts.util.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 * JDBC implementation of UserDao.
 *
 * Table DDL (run once in MySQL):
 * ─────────────────────────────────────────────────────────────
 * CREATE TABLE tbl_users (
 *     user_id    INT          AUTO_INCREMENT PRIMARY KEY,
 *     username   VARCHAR(50)  NOT NULL UNIQUE,
 *     full_name  VARCHAR(100) NOT NULL,
 *     email      VARCHAR(100) NOT NULL UNIQUE,
 *     password   VARCHAR(255) NOT NULL,          -- store hashed value
 *     role       VARCHAR(30)  NOT NULL,          -- ROLE_ADMIN | ROLE_MANAGER | ROLE_EMPLOYEE
 *     emp_name   VARCHAR(100),
 *     emp_code   VARCHAR(20),
 *     status     VARCHAR(10)  NOT NULL DEFAULT 'Active',
 *     last_login DATETIME
 * );
 * ─────────────────────────────────────────────────────────────
 */
public class UserDaoImpl implements UserDao {

    // ─── SQL constants ───────────────────────────────────────────────────────

    private static final String INSERT_USER =
        "INSERT INTO tbl_users (username, full_name, email, password, role, emp_name, emp_code, status) " +
        "VALUES (?, ?, ?, ?, ?, ?, ?, ?)";

    private static final String UPDATE_USER =
        "UPDATE tbl_users SET full_name=?, email=?, role=?, emp_name=?, emp_code=?, status=? " +
        "WHERE user_id=?";

    private static final String UPDATE_USER_WITH_PASSWORD =
        "UPDATE tbl_users SET full_name=?, email=?, password=?, role=?, emp_name=?, emp_code=?, status=? " +
        "WHERE user_id=?";

    private static final String DELETE_USER =
        "DELETE FROM tbl_users WHERE user_id=?";

    private static final String SELECT_BY_ID =
        "SELECT * FROM tbl_users WHERE user_id=?";

    private static final String SELECT_BY_USERNAME =
        "SELECT * FROM tbl_users WHERE username=?";

    private static final String SELECT_ALL =
        "SELECT * FROM tbl_users ORDER BY user_id";

    private static final String CHECK_USERNAME =
        "SELECT COUNT(*) FROM tbl_users WHERE username=?";

    private static final String CHECK_EMAIL =
        "SELECT COUNT(*) FROM tbl_users WHERE email=?";

    // ─── Helpers ─────────────────────────────────────────────────────────────

    /** Maps a ResultSet row to a User object. */
    private User mapRow(ResultSet rs) throws SQLException {
        User u = new User();
        u.setUserId(rs.getInt("user_id"));
        u.setUsername(rs.getString("username"));
        u.setFullName(rs.getString("full_name"));
        u.setEmail(rs.getString("email"));
        u.setPassword(rs.getString("password"));
        u.setRole(rs.getString("role"));
        u.setEmpName(rs.getString("emp_name"));
        u.setEmpCode(rs.getString("emp_code"));
        u.setStatus(rs.getString("status"));
        Timestamp ts = rs.getTimestamp("last_login");
        if (ts != null) u.setLastLogin(ts.toString());
        return u;
    }

    // ─── DAO methods ─────────────────────────────────────────────────────────

    @Override
    public int addUser(User user) throws SQLException {
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(INSERT_USER, Statement.RETURN_GENERATED_KEYS)) {

            ps.setString(1, user.getUsername());
            ps.setString(2, user.getFullName());
            ps.setString(3, user.getEmail());
            ps.setString(4, user.getPassword());   // already hashed by service layer
            ps.setString(5, user.getRole());
            ps.setString(6, user.getEmpName());
            ps.setString(7, user.getEmpCode());
            ps.setString(8, user.getStatus() != null ? user.getStatus() : "Active");

            int rows = ps.executeUpdate();
            if (rows > 0) {
                try (ResultSet keys = ps.getGeneratedKeys()) {
                    if (keys.next()) return keys.getInt(1);
                }
            }
            return -1;
        }
    }

    @Override
    public boolean updateUser(User user) throws SQLException {
        boolean hasPassword = user.getPassword() != null && !user.getPassword().isBlank();
        String sql = hasPassword ? UPDATE_USER_WITH_PASSWORD : UPDATE_USER;

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            if (hasPassword) {
                ps.setString(1, user.getFullName());
                ps.setString(2, user.getEmail());
                ps.setString(3, user.getPassword());  // already hashed
                ps.setString(4, user.getRole());
                ps.setString(5, user.getEmpName());
                ps.setString(6, user.getEmpCode());
                ps.setString(7, user.getStatus());
                ps.setInt   (8, user.getUserId());
            } else {
                ps.setString(1, user.getFullName());
                ps.setString(2, user.getEmail());
                ps.setString(3, user.getRole());
                ps.setString(4, user.getEmpName());
                ps.setString(5, user.getEmpCode());
                ps.setString(6, user.getStatus());
                ps.setInt   (7, user.getUserId());
            }

            return ps.executeUpdate() > 0;
        }
    }

    @Override
    public boolean deleteUser(int userId) throws SQLException {
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(DELETE_USER)) {
            ps.setInt(1, userId);
            return ps.executeUpdate() > 0;
        }
    }

    @Override
    public User getUserById(int userId) throws SQLException {
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(SELECT_BY_ID)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? mapRow(rs) : null;
            }
        }
    }

    @Override
    public User getUserByUsername(String username) throws SQLException {
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(SELECT_BY_USERNAME)) {
            ps.setString(1, username);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? mapRow(rs) : null;
            }
        }
    }

    @Override
    public List<User> getAllUsers() throws SQLException {
        List<User> list = new ArrayList<>();
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(SELECT_ALL);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) list.add(mapRow(rs));
        }
        return list;
    }

    @Override
    public boolean isUsernameExists(String username) throws SQLException {
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(CHECK_USERNAME)) {
            ps.setString(1, username);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() && rs.getInt(1) > 0;
            }
        }
    }

    @Override
    public boolean isEmailExists(String email) throws SQLException {
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(CHECK_EMAIL)) {
            ps.setString(1, email);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() && rs.getInt(1) > 0;
            }
        }
    }
}
