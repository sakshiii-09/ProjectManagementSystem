package com.adda.pts.service;

import com.adda.pts.model.ActivityLog;
import java.sql.SQLException;
import java.util.List;
import java.util.Map;

public interface ActivityLogService {

    /** Record an activity — never throws, errors are swallowed. */
    void log(String username, String fullName, String module,
             String action, String description, String ip, String status);

    /** Convenience: log a SUCCESS action. */
    void logSuccess(String username, String fullName, String module,
                    String action, String description, String ip);

    /** Paginated list + total count as Map{logs, total, page, pageSize, totalPages}. */
    Map<String, Object> getLogsPage(String module, String action,
                                    String status, String search,
                                    int page, int pageSize) throws SQLException;
}
