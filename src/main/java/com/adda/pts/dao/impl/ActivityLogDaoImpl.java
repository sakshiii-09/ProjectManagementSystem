package com.adda.pts.dao.impl;

import com.adda.pts.dao.ActivityLogDao;
import com.adda.pts.model.ActivityLog;
import com.adda.pts.util.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 * JDBC implementation of ActivityLogDao.
 *
 * Table DDL:
 * ─────────────────────────────────────────────────────────────────────────────
 * CREATE TABLE tbl_activity_logs (
 *     log_id      INT           NOT NULL AUTO_INCREMENT,
 *     username    VARCHAR(50)   NOT NULL,
 *     full_name   VARCHAR(100)  NOT NULL,
 *     module      VARCHAR(50)   NOT NULL,
 *     action      VARCHAR(30)   NOT NULL,
 *     description TEXT          NOT NULL,
 *     ip_address  VARCHAR(45)   DEFAULT NULL,
 *     status      VARCHAR(10)   NOT NULL DEFAULT 'Success',
 *     created_at  DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
 *     CONSTRAINT pk_log PRIMARY KEY (log_id)
 * ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
 * ─────────────────────────────────────────────────────────────────────────────
 */
public class ActivityLogDaoImpl implements ActivityLogDao {

    private static final String INSERT =
        "INSERT INTO tbl_activity_logs " +
        "(username, full_name, module, action, description, ip_address, status) " +
        "VALUES (?,?,?,?,?,?,?)";

    @Override
    public void log(ActivityLog e) {
        // Fire-and-forget — never throw, so callers are not disrupted
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(INSERT)) {
            ps.setString(1, e.getUsername()    != null ? e.getUsername()    : "system");
            ps.setString(2, e.getFullName()    != null ? e.getFullName()    : "System");
            ps.setString(3, e.getModule()      != null ? e.getModule()      : "System");
            ps.setString(4, e.getAction()      != null ? e.getAction()      : "Action");
            ps.setString(5, e.getDescription() != null ? e.getDescription() : "");
            ps.setString(6, e.getIpAddress());
            ps.setString(7, e.getStatus()      != null ? e.getStatus()      : "Success");
            ps.executeUpdate();
        } catch (SQLException ex) {
            System.err.println("[ActivityLog] Failed to log: " + ex.getMessage());
        }
    }

    @Override
    public List<ActivityLog> getLogs(String module, String action, String status,
                                     String search, int page, int pageSize) throws SQLException {
        String sql = buildQuery(false, module, action, status, search)
                   + " ORDER BY log_id DESC LIMIT ? OFFSET ?";

        List<ActivityLog> list = new ArrayList<>();
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            int idx = setParams(ps, module, action, status, search, 1);
            ps.setInt(idx++, pageSize);
            ps.setInt(idx,   (page - 1) * pageSize);

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(mapRow(rs));
            }
        }
        return list;
    }

    @Override
    public int countLogs(String module, String action, String status, String search)
            throws SQLException {
        String sql = buildQuery(true, module, action, status, search);
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            setParams(ps, module, action, status, search, 1);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? rs.getInt(1) : 0;
            }
        }
    }

    // ─── Helpers ─────────────────────────────────────────────────────────────

    private String buildQuery(boolean count, String module, String action,
                              String status, String search) {
        StringBuilder sb = new StringBuilder(
            count ? "SELECT COUNT(*) FROM tbl_activity_logs WHERE 1=1"
                  : "SELECT * FROM tbl_activity_logs WHERE 1=1"
        );
        if (!isBlank(module)) sb.append(" AND module=?");
        if (!isBlank(action)) sb.append(" AND action=?");
        if (!isBlank(status)) sb.append(" AND status=?");
        if (!isBlank(search)) sb.append(" AND (full_name LIKE ? OR description LIKE ? OR username LIKE ?)");
        return sb.toString();
    }

    private int setParams(PreparedStatement ps, String module, String action,
                          String status, String search, int startIdx) throws SQLException {
        int i = startIdx;
        if (!isBlank(module)) ps.setString(i++, module);
        if (!isBlank(action)) ps.setString(i++, action);
        if (!isBlank(status)) ps.setString(i++, status);
        if (!isBlank(search)) {
            String like = "%" + search + "%";
            ps.setString(i++, like);
            ps.setString(i++, like);
            ps.setString(i++, like);
        }
        return i;
    }

    private ActivityLog mapRow(ResultSet rs) throws SQLException {
        ActivityLog log = new ActivityLog();
        log.setLogId      (rs.getInt   ("log_id"));
        log.setUsername   (rs.getString("username"));
        log.setFullName   (rs.getString("full_name"));
        log.setModule     (rs.getString("module"));
        log.setAction     (rs.getString("action"));
        log.setDescription(rs.getString("description"));
        log.setIpAddress  (rs.getString("ip_address"));
        log.setStatus     (rs.getString("status"));
        Timestamp ts = rs.getTimestamp("created_at");
        log.setCreatedAt(ts != null ? ts.toString() : "");
        return log;
    }

    private boolean isBlank(String s) { return s == null || s.trim().isEmpty(); }
}
