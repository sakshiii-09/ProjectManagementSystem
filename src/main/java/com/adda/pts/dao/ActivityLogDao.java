package com.adda.pts.dao;

import com.adda.pts.model.ActivityLog;
import java.sql.SQLException;
import java.util.List;

/**
 * DAO interface for Activity Log operations.
 */
public interface ActivityLogDao {

    /** Insert a new log entry. Never throws — errors are silently swallowed. */
    void log(ActivityLog entry);

    /**
     * Fetch paginated logs with optional filters.
     * @param module   null = all modules
     * @param action   null = all actions
     * @param status   null = all statuses
     * @param search   null = no search
     * @param page     1-based page number
     * @param pageSize rows per page
     */
    List<ActivityLog> getLogs(String module, String action, String status,
                              String search, int page, int pageSize) throws SQLException;

    /** Total count matching the same filters (for pagination). */
    int countLogs(String module, String action, String status, String search) throws SQLException;
}
