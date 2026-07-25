package com.adda.pts.controller;

import com.adda.pts.model.ActivityLog;
import com.adda.pts.service.ActivityLogService;
import com.adda.pts.service.impl.ActivityLogServiceImpl;

import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.io.PrintWriter;
import java.sql.SQLException;
import java.util.List;
import java.util.Map;

/**
 * URL: /ActivityLog
 * GET ?action=list&module=&action2=&status=&search=&page=1&pageSize=20
 */
public class ActivityLogController extends HttpServlet {

    private static final long serialVersionUID = 1L;
    private ActivityLogService logService;

    @Override public void init() throws ServletException {
        logService = new ActivityLogServiceImpl();
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        resp.setContentType("application/json");
        resp.setCharacterEncoding("UTF-8");
        PrintWriter out = resp.getWriter();

        try {
            String module   = req.getParameter("module");
            String action   = req.getParameter("filterAction");
            String status   = req.getParameter("status");
            String search   = req.getParameter("search");
            int page        = parseInt(req.getParameter("page"),     1);
            int pageSize    = parseInt(req.getParameter("pageSize"), 20);

            @SuppressWarnings("unchecked")
            Map<String, Object> result = logService.getLogsPage(module, action, status, search, page, pageSize);

            @SuppressWarnings("unchecked")
            List<ActivityLog> logs = (List<ActivityLog>) result.get("logs");

            StringBuilder sb = new StringBuilder("{");
            sb.append("\"total\":"     ).append(result.get("total")).append(",");
            sb.append("\"page\":"      ).append(result.get("page")).append(",");
            sb.append("\"pageSize\":") .append(result.get("pageSize")).append(",");
            sb.append("\"totalPages\":").append(result.get("totalPages")).append(",");
            sb.append("\"logs\":[");
            for (int i = 0; i < logs.size(); i++) {
                if (i > 0) sb.append(",");
                ActivityLog l = logs.get(i);
                sb.append("{")
                  .append("\"logId\":"        ).append(l.getLogId()).append(",")
                  .append("\"username\":\""   ).append(esc(l.getUsername())).append("\",")
                  .append("\"fullName\":\""   ).append(esc(l.getFullName())).append("\",")
                  .append("\"module\":\""     ).append(esc(l.getModule())).append("\",")
                  .append("\"action\":\""     ).append(esc(l.getAction())).append("\",")
                  .append("\"description\":\"").append(esc(l.getDescription())).append("\",")
                  .append("\"ipAddress\":\""  ).append(esc(l.getIpAddress())).append("\",")
                  .append("\"status\":\""     ).append(esc(l.getStatus())).append("\",")
                  .append("\"createdAt\":\""  ).append(esc(l.getCreatedAt())).append("\"")
                  .append("}");
            }
            sb.append("]}");
            out.print(sb.toString());

        } catch (SQLException e) {
            resp.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            out.print("{\"error\":\"" + esc(e.getMessage()) + "\"}");
        }
    }

    @Override protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException { doGet(req, resp); }

    private int parseInt(String v, int def) {
        try { return v != null ? Integer.parseInt(v) : def; } catch (Exception e) { return def; }
    }

    private String esc(String s) {
        if (s == null) return "";
        return s.replace("\\","\\\\").replace("\"","\\\"").replace("\n","\\n").replace("\r","");
    }
}
