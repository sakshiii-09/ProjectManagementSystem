package com.adda.pts.controller;

import com.adda.pts.model.Project;
import com.adda.pts.service.ProjectService;
import com.adda.pts.service.impl.ProjectServiceImpl;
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
 * Servlet controller for Project CRUD operations.
 *
 * URL mapping : /Project
 *
 * GET  ?action=list                  → JSON array of all projects
 * GET  ?action=get&projectId=n       → JSON of single project
 * POST ?action=add                   → add new project
 * POST ?action=edit                  → update existing project
 * POST ?action=delete                → delete project
 */
public class ProjectController extends HttpServlet {

    private static final long serialVersionUID = 1L;
    private ProjectService projectService;
    private ActivityLogService logService;

    @Override
    public void init() throws ServletException {
        projectService = new ProjectServiceImpl();
        logService     = new ActivityLogServiceImpl();
    }

    private void log(HttpServletRequest req, String action, String desc, String status) {
        HttpSession s = req.getSession(false);
        String user = s != null && s.getAttribute("username") != null ? (String)s.getAttribute("username") : "system";
        String name = s != null && s.getAttribute("fullName") != null ? (String)s.getAttribute("fullName") : "System";
        logService.log(user, name, "Project", action, desc, req.getRemoteAddr(), status);
    }

    // ─── GET (delegates to POST for action-based requests) ───────────────────

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String action = req.getParameter("action");
        resp.setContentType("application/json");
        resp.setCharacterEncoding("UTF-8");
        PrintWriter out = resp.getWriter();

        try {
            if ("list".equals(action)) {
                List<Project> projects = projectService.getAllProjects();
                out.print(projectsToJson(projects));
            } else if ("get".equals(action)) {
                int projectId   = parseId(req.getParameter("projectId"));
                Project project = projectService.getProjectById(projectId);
                out.print(project != null ? projectToJson(project) : "{\"error\":\"Project not found\"}");
            } else {
                doPost(req, resp);
            }
        } catch (SQLException e) {
            resp.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            out.print("{\"error\":\"Database error: " + escape(e.getMessage()) + "\"}");
        }
    }

    // ─── POST ────────────────────────────────────────────────────────────────

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        req.setCharacterEncoding("UTF-8");
        resp.setContentType("application/json");
        resp.setCharacterEncoding("UTF-8");

        String action = req.getParameter("action");
        PrintWriter out = resp.getWriter();

        try {
            switch (action == null ? "" : action) {

                case "add": {
                    Project p = buildProjectFromRequest(req);
                    int newId = projectService.addProject(p);
                    if (newId > 0) {
                        log(req, "Created", "Added project: " + p.getProjectName(), "Success");
                        out.print("{\"success\":true,\"projectId\":" + newId + ",\"message\":\"Project added successfully.\"}");
                    } else {
                        log(req, "Created", "Failed to add project: " + p.getProjectName(), "Failed");
                        resp.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
                        out.print("{\"success\":false,\"message\":\"Failed to add project.\"}");
                    }
                    break;
                }
                case "edit": {
                    Project p       = buildProjectFromRequest(req);
                    p.setProjectId(parseId(req.getParameter("projectId")));
                    boolean updated = projectService.updateProject(p);
                    log(req, "Updated", "Updated project: " + p.getProjectName(), updated ? "Success" : "Failed");
                    out.print(updated
                        ? "{\"success\":true,\"message\":\"Project updated successfully.\"}"
                        : "{\"success\":false,\"message\":\"Update failed — project not found.\"}");
                    break;
                }
                case "delete": {
                    int projectId = parseId(req.getParameter("projectId"));
                    boolean del   = projectService.deleteProject(projectId);
                    log(req, "Deleted", "Deleted project ID: " + projectId, del ? "Success" : "Failed");
                    out.print(del
                        ? "{\"success\":true,\"message\":\"Project deleted successfully.\"}"
                        : "{\"success\":false,\"message\":\"Delete failed — project not found.\"}");
                    break;
                }

                default:
                    out.print("{\"error\":\"Unknown action\"}");
            }

        } catch (IllegalArgumentException e) {
            resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            out.print("{\"success\":false,\"message\":\"" + escape(e.getMessage()) + "\"}");

        } catch (SQLException e) {
            resp.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            out.print("{\"success\":false,\"message\":\"Database error: " + escape(e.getMessage()) + "\"}");
        }
    }

    // ─── Helpers ─────────────────────────────────────────────────────────────

    private Project buildProjectFromRequest(HttpServletRequest req) {
        Project p = new Project();
        p.setProjectName(req.getParameter("projName"));
        p.setDescription(req.getParameter("projDesc"));
        p.setClientName (req.getParameter("projClient"));
        p.setManagerName(req.getParameter("projManager"));
        p.setStartDate  (req.getParameter("projStartDate"));
        p.setEndDate    (req.getParameter("projEndDate"));
        p.setStatus     (req.getParameter("projStatus"));
        p.setPriority   (req.getParameter("projPriority"));
        try {
            String budget = req.getParameter("projBudget");
            p.setBudget(budget != null && !budget.isBlank() ? Double.parseDouble(budget) : 0.0);
        } catch (NumberFormatException e) {
            p.setBudget(0.0);
        }
        return p;
    }

    private int parseId(String value) {
        try {
            return Integer.parseInt(value);
        } catch (NumberFormatException e) {
            throw new IllegalArgumentException("Invalid ID: " + value);
        }
    }

    private String escape(String s) {
        if (s == null) return "";
        return s.replace("\\", "\\\\")
                .replace("\"", "\\\"")
                .replace("\n", "\\n")
                .replace("\r", "\\r");
    }

    private String projectToJson(Project p) {
        return "{" +
            "\"projectId\":"    + p.getProjectId()               + "," +
            "\"projectName\":\"" + escape(p.getProjectName())    + "\"," +
            "\"description\":\"" + escape(p.getDescription())    + "\"," +
            "\"clientName\":\""  + escape(p.getClientName())     + "\"," +
            "\"managerName\":\"" + escape(p.getManagerName())    + "\"," +
            "\"startDate\":\""   + escape(p.getStartDate())      + "\"," +
            "\"endDate\":\""     + escape(p.getEndDate())        + "\"," +
            "\"budget\":"        + p.getBudget()                 + "," +
            "\"status\":\""      + escape(p.getStatus())         + "\"," +
            "\"priority\":\""    + escape(p.getPriority())       + "\"" +
        "}";
    }

    private String projectsToJson(List<Project> list) {
        StringBuilder sb = new StringBuilder("[");
        for (int i = 0; i < list.size(); i++) {
            if (i > 0) sb.append(",");
            sb.append(projectToJson(list.get(i)));
        }
        sb.append("]");
        return sb.toString();
    }
}
