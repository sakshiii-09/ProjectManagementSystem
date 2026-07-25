package com.adda.pts.controller;

import com.adda.pts.model.ProjectTeam;
import com.adda.pts.service.ProjectTeamService;
import com.adda.pts.service.impl.ProjectTeamServiceImpl;
import com.adda.pts.service.ActivityLogService;
import com.adda.pts.service.impl.ActivityLogServiceImpl;
import jakarta.servlet.http.HttpSession;

import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.io.PrintWriter;
import java.sql.SQLException;
import java.util.List;

/**
 * URL: /ProjectTeam
 *
 * GET  ?action=list&projectId=n  → JSON array of team members
 * POST ?action=add               → add member  (projectId, empId, role)
 * POST ?action=remove            → remove member (teamId)
 */
public class ProjectTeamController extends HttpServlet {

    private static final long serialVersionUID = 1L;
    private ProjectTeamService service;
    private ActivityLogService logService;

    @Override public void init() throws ServletException {
        service    = new ProjectTeamServiceImpl();
        logService = new ActivityLogServiceImpl();
    }

    private void log(HttpServletRequest req, String action, String desc, String status) {
        HttpSession s = req.getSession(false);
        String user = s != null && s.getAttribute("username") != null ? (String)s.getAttribute("username") : "system";
        String name = s != null && s.getAttribute("fullName")  != null ? (String)s.getAttribute("fullName")  : "System";
        logService.log(user, name, "Project Team", action, desc, req.getRemoteAddr(), status);
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        resp.setContentType("application/json");
        resp.setCharacterEncoding("UTF-8");
        PrintWriter out = resp.getWriter();

        try {
            if ("list".equals(req.getParameter("action"))) {
                int pid = parse(req.getParameter("projectId"));
                List<ProjectTeam> members = service.getMembersByProject(pid);
                out.print(toJson(members));
            } else {
                out.print("{\"error\":\"Unknown action\"}");
            }
        } catch (Exception e) {
            out.print("{\"error\":\"" + esc(e.getMessage()) + "\"}");
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        resp.setContentType("application/json");
        resp.setCharacterEncoding("UTF-8");
        PrintWriter out = resp.getWriter();

        String action = req.getParameter("action");
        try {
            if ("add".equals(action)) {
                int pid  = parse(req.getParameter("projectId"));
                int eid  = parse(req.getParameter("empId"));
                String r = req.getParameter("role");
                int id   = service.addMember(pid, eid, r);
                log(req, "Added", "Added team member empId=" + eid + " to projectId=" + pid + " as " + r, id > 0 ? "Success" : "Failed");
                out.print(id > 0
                    ? "{\"success\":true,\"teamId\":" + id + ",\"message\":\"Member added.\"}"
                    : "{\"success\":false,\"message\":\"Failed to add member.\"}");
            } else if ("remove".equals(action)) {
                int tid = parse(req.getParameter("teamId"));
                boolean ok = service.removeMember(tid);
                log(req, "Deleted", "Removed team member teamId=" + tid, ok ? "Success" : "Failed");
                out.print(ok
                    ? "{\"success\":true,\"message\":\"Member removed.\"}"
                    : "{\"success\":false,\"message\":\"Member not found.\"}");
            } else {
                out.print("{\"error\":\"Unknown action\"}");
            }
        } catch (IllegalArgumentException e) {
            resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            out.print("{\"success\":false,\"message\":\"" + esc(e.getMessage()) + "\"}");
        } catch (SQLException e) {
            resp.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            out.print("{\"success\":false,\"message\":\"DB error: " + esc(e.getMessage()) + "\"}");
        }
    }

    private String toJson(List<ProjectTeam> list) {
        StringBuilder sb = new StringBuilder("[");
        for (int i = 0; i < list.size(); i++) {
            if (i > 0) sb.append(",");
            ProjectTeam m = list.get(i);
            sb.append("{")
              .append("\"teamId\":"      ).append(m.getTeamId()).append(",")
              .append("\"projectId\":"   ).append(m.getProjectId()).append(",")
              .append("\"empId\":"       ).append(m.getEmpId()).append(",")
              .append("\"empCode\":\""   ).append(esc(m.getEmpCode())).append("\",")
              .append("\"empName\":\""   ).append(esc(m.getEmpName())).append("\",")
              .append("\"department\":\"").append(esc(m.getDepartment())).append("\",")
              .append("\"designation\":\"").append(esc(m.getDesignation())).append("\",")
              .append("\"role\":\""      ).append(esc(m.getRoleInProject())).append("\",")
              .append("\"status\":\""    ).append(esc(m.getStatus())).append("\"")
              .append("}");
        }
        return sb.append("]").toString();
    }

    private int parse(String v) {
        try { return Integer.parseInt(v); }
        catch (Exception e) { throw new IllegalArgumentException("Invalid ID: " + v); }
    }

    private String esc(String s) {
        if (s == null) return "";
        return s.replace("\\","\\\\").replace("\"","\\\"").replace("\n","\\n");
    }
}
