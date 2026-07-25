package com.adda.pts.controller;

import com.adda.pts.service.EmployeeService;
import com.adda.pts.service.ProjectService;
import com.adda.pts.service.TaskService;
import com.adda.pts.service.ClientService;
import com.adda.pts.service.ActivityLogService;
import com.adda.pts.service.impl.EmployeeServiceImpl;
import com.adda.pts.service.impl.ProjectServiceImpl;
import com.adda.pts.service.impl.TaskServiceImpl;
import com.adda.pts.service.impl.ClientServiceImpl;
import com.adda.pts.service.impl.ActivityLogServiceImpl;
import com.adda.pts.model.Project;
import com.adda.pts.model.Task;
import com.adda.pts.model.ActivityLog;

import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.io.PrintWriter;
import java.sql.SQLException;
import java.util.List;
import java.util.Map;

/**
 * Returns live dashboard stats as JSON.
 * URL mapping: /Dashboard
 *
 * GET ?action=stats  → all counts + project/task breakdowns
 */
public class DashboardController extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private EmployeeService employeeService;
    private ProjectService  projectService;
    private TaskService     taskService;
    private ClientService   clientService;
    private ActivityLogService logService;

    @Override
    public void init() throws ServletException {
        employeeService = new EmployeeServiceImpl();
        projectService  = new ProjectServiceImpl();
        taskService     = new TaskServiceImpl();
        clientService   = new ClientServiceImpl();
        logService      = new ActivityLogServiceImpl();
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        resp.setContentType("application/json");
        resp.setCharacterEncoding("UTF-8");
        PrintWriter out = resp.getWriter();

        try {
            // Fetch all lists
            List<Project> projects  = projectService.getAllProjects();
            List<Task>    tasks     = taskService.getAllTasks();
            int           empCount  = employeeService.getAllEmployees().size();
            int           clientCnt = clientService.getAllClients().size();

            // Project status counts
            int pTotal     = projects.size();
            int pInProgress = 0, pOnHold = 0, pCompleted = 0, pNotStarted = 0;
            for (Project p : projects) {
                switch (p.getStatus() == null ? "" : p.getStatus()) {
                    case "In Progress" : pInProgress++;  break;
                    case "On Hold"     : pOnHold++;      break;
                    case "Completed"   : pCompleted++;   break;
                    case "Not Started" : pNotStarted++;  break;
                }
            }

            // Task status counts
            int tTotal     = tasks.size();
            int tInProgress = 0, tOnHold = 0, tCompleted = 0, tOverdue = 0, tNotStarted = 0;
            for (Task t : tasks) {
                switch (t.getStatus() == null ? "" : t.getStatus()) {
                    case "In Progress" : tInProgress++;  break;
                    case "On Hold"     : tOnHold++;      break;
                    case "Completed"   : tCompleted++;   break;
                    case "Overdue"     : tOverdue++;     break;
                    case "Not Started" : tNotStarted++;  break;
                }
            }

            // Build recent projects (latest 5)
            StringBuilder recentProj = new StringBuilder("[");
            int rpCount = Math.min(5, projects.size());
            for (int i = projects.size() - rpCount; i < projects.size(); i++) {
                Project p = projects.get(i);
                if (i > projects.size() - rpCount) { recentProj.append(","); }
                recentProj.append("{")
                    .append("\"name\":\""    ).append(esc(p.getProjectName())).append("\",")
                    .append("\"client\":\"" ).append(esc(p.getClientName())).append("\",")
                    .append("\"manager\":\"").append(esc(p.getManagerName())).append("\",")
                    .append("\"status\":\"" ).append(esc(p.getStatus())).append("\",")
                    .append("\"endDate\":\"").append(esc(p.getEndDate())).append("\"")
                    .append("}");
            }
            recentProj.append("]");

            // ─── Query Logged In User's Tasks ─────────────────────────────────
            HttpSession session = req.getSession(false);
            String empName = (session != null) ? (String) session.getAttribute("empName") : null;
            List<Task> myTasks = new java.util.ArrayList<>();
            if (empName != null) {
                for (Task t : taskService.getTasksByAssignee(empName)) {
                    if (!"Completed".equalsIgnoreCase(t.getStatus())) {
                        myTasks.add(t);
                    }
                }
            }

            // Build myTasks JSON (latest 5)
            StringBuilder myTasksJson = new StringBuilder("[");
            int mtCount = Math.min(5, myTasks.size());
            for (int i = myTasks.size() - mtCount; i < myTasks.size(); i++) {
                Task t = myTasks.get(i);
                if (i > myTasks.size() - mtCount) { myTasksJson.append(","); }
                myTasksJson.append("{")
                    .append("\"name\":\""       ).append(esc(t.getTaskName())).append("\",")
                    .append("\"projectName\":\"").append(esc(t.getProjectName())).append("\",")
                    .append("\"dueDate\":\""    ).append(esc(t.getDueDate())).append("\",")
                    .append("\"priority\":\""   ).append(esc(t.getPriority())).append("\",")
                    .append("\"status\":\""     ).append(esc(t.getStatus())).append("\"")
                    .append("}");
            }
            myTasksJson.append("]");

            // ─── Query Recent Activity Logs ───────────────────────────────────
            List<ActivityLog> logs = null;
            try {
                Map<String, Object> logPage = logService.getLogsPage(null, null, null, null, 1, 5);
                logs = (List<ActivityLog>) logPage.get("logs");
            } catch (Exception e) {
                logs = new java.util.ArrayList<>();
            }

            StringBuilder logsJson = new StringBuilder("[");
            if (logs != null) {
                for (int i = 0; i < logs.size(); i++) {
                    ActivityLog l = logs.get(i);
                    if (i > 0) { logsJson.append(","); }
                    logsJson.append("{")
                        .append("\"username\":\""   ).append(esc(l.getUsername())).append("\",")
                        .append("\"fullName\":\""   ).append(esc(l.getFullName())).append("\",")
                        .append("\"module\":\""     ).append(esc(l.getModule())).append("\",")
                        .append("\"action\":\""     ).append(esc(l.getAction())).append("\",")
                        .append("\"description\":\"").append(esc(l.getDescription())).append("\",")
                        .append("\"createdAt\":\""  ).append(esc(l.getCreatedAt())).append("\",")
                        .append("\"status\":\""     ).append(esc(l.getStatus())).append("\"")
                        .append("}");
                }
            }
            logsJson.append("]");

            // Build JSON response
            out.print("{" +
                "\"employees\":"   + empCount    + "," +
                "\"clients\":"     + clientCnt   + "," +
                "\"projects\":"    + pTotal      + "," +
                "\"tasks\":"       + tTotal      + "," +
                "\"tasksCompleted\":" + tCompleted + "," +
                "\"projectStats\":{" +
                    "\"inProgress\":"  + pInProgress  + "," +
                    "\"onHold\":"      + pOnHold       + "," +
                    "\"completed\":"   + pCompleted    + "," +
                    "\"notStarted\":"  + pNotStarted   +
                "}," +
                "\"taskStats\":{" +
                    "\"inProgress\":"  + tInProgress  + "," +
                    "\"onHold\":"      + tOnHold       + "," +
                    "\"completed\":"   + tCompleted    + "," +
                    "\"overdue\":"     + tOverdue      + "," +
                    "\"notStarted\":"  + tNotStarted   +
                "}," +
                "\"recentProjects\":" + recentProj.toString() + "," +
                "\"myTasks\":"        + myTasksJson.toString() + "," +
                "\"recentActivities\":" + logsJson.toString() +
            "}");

        } catch (SQLException e) {
            resp.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            out.print("{\"error\":\"" + esc(e.getMessage()) + "\"}");
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        doGet(req, resp);
    }

    private String esc(String s) {
        if (s == null) { return ""; }
        return s.replace("\\", "\\\\").replace("\"", "\\\"")
                .replace("\n", "\\n").replace("\r", "\\r");
    }
}
