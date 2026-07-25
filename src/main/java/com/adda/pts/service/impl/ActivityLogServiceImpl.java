package com.adda.pts.service.impl;

import com.adda.pts.dao.ActivityLogDao;
import com.adda.pts.dao.impl.ActivityLogDaoImpl;
import com.adda.pts.model.ActivityLog;
import com.adda.pts.service.ActivityLogService;

import java.sql.SQLException;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class ActivityLogServiceImpl implements ActivityLogService {

    private final ActivityLogDao dao = new ActivityLogDaoImpl();

    @Override
    public void log(String username, String fullName, String module,
                    String action, String description, String ip, String status) {
        try {
            ActivityLog e = new ActivityLog();
            e.setUsername   (username);
            e.setFullName   (fullName);
            e.setModule     (module);
            e.setAction     (action);
            e.setDescription(description);
            e.setIpAddress  (ip);
            e.setStatus     (status);
            dao.log(e);
        } catch (Exception ex) {
            // Fire-and-forget — never let logging break the main flow
            System.err.println("[ActivityLogService] Logging failed: " + ex.getMessage());
        }
    }

    @Override
    public void logSuccess(String username, String fullName, String module,
                           String action, String description, String ip) {
        log(username, fullName, module, action, description, ip, "Success");
    }

    @Override
    public Map<String, Object> getLogsPage(String module, String action,
                                           String status, String search,
                                           int page, int pageSize) throws SQLException {
        if (page < 1)     page     = 1;
        if (pageSize < 1) pageSize = 20;

        List<ActivityLog> logs = dao.getLogs(module, action, status, search, page, pageSize);
        int total              = dao.countLogs(module, action, status, search);
        int totalPages         = (int) Math.ceil((double) total / pageSize);

        Map<String, Object> result = new HashMap<>();
        result.put("logs",       logs);
        result.put("total",      total);
        result.put("page",       page);
        result.put("pageSize",   pageSize);
        result.put("totalPages", totalPages);
        return result;
    }
}
