package com.adda.pts.controller;

import com.adda.pts.model.Task;
import com.adda.pts.service.TaskService;
import com.adda.pts.service.impl.TaskServiceImpl;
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
 * Servlet controller for Task CRUD operations.
 *
 * URL mapping : /Task
 *
 * GET  ?action=list                      → JSON array of all tasks
 * GET  ?action=get&taskId=n              → JSON of single task
 * GET  ?action=byProject&project=name    → JSON array of tasks for a project
 * GET  ?action=byAssignee&assignee=name  → JSON array of tasks for an assignee
 * POST ?action=add                       → add new task
 * POST ?action=edit                      → update existing task
 * POST ?action=delete                    → delete task
 */
public class TaskController extends HttpServlet {

    private static final long serialVersionUID = 1L;
    private TaskService taskService;
    private ActivityLogService logService;

    @Override
    public void init() throws ServletException {
        taskService = new TaskServiceImpl();
        logService  = new ActivityLogServiceImpl();
    }

    private void log(HttpServletRequest req, String action, String desc, String status) {
        HttpSession s = req.getSession(false);
        String user = s != null && s.getAttribute("username") != null ? (String)s.getAttribute("username") : "system";
        String name = s != null && s.getAttribute("fullName") != null ? (String)s.getAttribute("fullName") : "System";
        logService.log(user, name, "Task", action, desc, req.getRemoteAddr(), status);
    }

    // ─── GET (delegates to POST for add/edit/delete action-based requests) ──

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String action = req.getParameter("action");
        resp.setContentType("application/json");
        resp.setCharacterEncoding("UTF-8");
        PrintWriter out = resp.getWriter();

        try {
            switch (action == null ? "" : action) {
                case "list": {
                    out.print(tasksToJson(taskService.getAllTasks()));
                    break;
                }
                case "get": {
                    int taskId = parseId(req.getParameter("taskId"));
                    Task task  = taskService.getTaskById(taskId);
                    out.print(task != null ? taskToJson(task) : "{\"error\":\"Task not found\"}");
                    break;
                }
                case "byProject": {
                    out.print(tasksToJson(taskService.getTasksByProject(req.getParameter("project"))));
                    break;
                }
                case "byAssignee": {
                    out.print(tasksToJson(taskService.getTasksByAssignee(req.getParameter("assignee"))));
                    break;
                }
                default:
                    doPost(req, resp);
            }
        } catch (IllegalArgumentException e) {
            resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            out.print("{\"error\":\"" + escape(e.getMessage()) + "\"}");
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
                    Task t  = buildTaskFromRequest(req);
                    int newId = taskService.addTask(t);
                    if (newId > 0) {
                        log(req, "Created", "Added task: " + t.getTaskName(), "Success");
                        out.print("{\"success\":true,\"taskId\":" + newId + ",\"message\":\"Task added successfully.\"}");
                    } else {
                        log(req, "Created", "Failed to add task: " + t.getTaskName(), "Failed");
                        resp.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
                        out.print("{\"success\":false,\"message\":\"Failed to add task.\"}");
                    }
                    break;
                }
                case "edit": {
                    Task t          = buildTaskFromRequest(req);
                    t.setTaskId(parseId(req.getParameter("taskId")));
                    boolean updated = taskService.updateTask(t);
                    log(req, "Updated", "Updated task: " + t.getTaskName(), updated ? "Success" : "Failed");
                    out.print(updated
                        ? "{\"success\":true,\"message\":\"Task updated successfully.\"}"
                        : "{\"success\":false,\"message\":\"Update failed — task not found.\"}");
                    break;
                }
                case "delete": {
                    int taskId  = parseId(req.getParameter("taskId"));
                    boolean del = taskService.deleteTask(taskId);
                    log(req, "Deleted", "Deleted task ID: " + taskId, del ? "Success" : "Failed");
                    out.print(del
                        ? "{\"success\":true,\"message\":\"Task deleted successfully.\"}"
                        : "{\"success\":false,\"message\":\"Delete failed — task not found.\"}");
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

    private Task buildTaskFromRequest(HttpServletRequest req) {
        Task t = new Task();
        t.setTaskName    (req.getParameter("taskName"));
        t.setDescription (req.getParameter("taskDesc"));
        t.setProjectName (req.getParameter("taskProject"));
        t.setAssigneeName(req.getParameter("taskAssignee"));
        t.setPriority    (req.getParameter("taskPriority"));
        t.setStatus      (req.getParameter("taskStatus"));
        t.setStartDate   (req.getParameter("taskStartDate"));
        t.setDueDate     (req.getParameter("taskDueDate"));
        try {
            String prog = req.getParameter("taskProgress");
            t.setProgress(prog != null && !prog.isBlank() ? Integer.parseInt(prog) : 0);
        } catch (NumberFormatException e) {
            t.setProgress(0);
        }
        return t;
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

    private String taskToJson(Task t) {
        return "{" +
            "\"taskId\":"        + t.getTaskId()                    + "," +
            "\"taskName\":\""    + escape(t.getTaskName())          + "\"," +
            "\"description\":\"" + escape(t.getDescription())       + "\"," +
            "\"projectName\":\"" + escape(t.getProjectName())       + "\"," +
            "\"assigneeName\":\"" + escape(t.getAssigneeName())     + "\"," +
            "\"priority\":\""    + escape(t.getPriority())          + "\"," +
            "\"status\":\""      + escape(t.getStatus())            + "\"," +
            "\"startDate\":\""   + escape(t.getStartDate())         + "\"," +
            "\"dueDate\":\""     + escape(t.getDueDate())           + "\"," +
            "\"progress\":"      + t.getProgress()                  +
        "}";
    }

    private String tasksToJson(List<Task> list) {
        StringBuilder sb = new StringBuilder("[");
        for (int i = 0; i < list.size(); i++) {
            if (i > 0) sb.append(",");
            sb.append(taskToJson(list.get(i)));
        }
        sb.append("]");
        return sb.toString();
    }
}
