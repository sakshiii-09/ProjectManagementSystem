package com.adda.pts.controller;

import com.adda.pts.model.User;
import com.adda.pts.service.UserService;
import com.adda.pts.service.impl.UserServiceImpl;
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
 * Servlet controller for User CRUD operations.
 *
 * URL mapping: /User
 *
 * Action parameter determines the operation:
 *   GET  ?action=list            → JSON array of all users
 *   GET  ?action=get&userId=n    → JSON of single user
 *   POST ?action=add             → add new user
 *   POST ?action=edit            → update existing user
 *   POST ?action=delete          → delete user
 */
public class UserController extends HttpServlet {

    private static final long serialVersionUID = 1L;
    private UserService userService;
    private ActivityLogService logService;

    @Override
    public void init() throws ServletException {
        userService = new UserServiceImpl();
        logService  = new ActivityLogServiceImpl();
    }

    private void log(HttpServletRequest req, String action, String desc, String status) {
        HttpSession s = req.getSession(false);
        String user = s != null && s.getAttribute("username") != null ? (String)s.getAttribute("username") : "system";
        String name = s != null && s.getAttribute("fullName")  != null ? (String)s.getAttribute("fullName")  : "System";
        logService.log(user, name, "User", action, desc, req.getRemoteAddr(), status);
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
                List<User> users = userService.getAllUsers();
                out.print(usersToJson(users));
            } else if ("get".equals(action)) {
                int userId = parseId(req.getParameter("userId"));
                User user  = userService.getUserById(userId);
                out.print(user != null ? userToJson(user) : "{\"error\":\"User not found\"}");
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
                    User user = buildUserFromRequest(req);
                    int newId = userService.addUser(user);
                    if (newId > 0) {
                        log(req, "Created", "Added user: " + user.getUsername(), "Success");
                        out.print("{\"success\":true,\"userId\":" + newId + ",\"message\":\"User added successfully.\"}");
                    } else {
                        log(req, "Created", "Failed to add user: " + user.getUsername(), "Failed");
                        resp.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
                        out.print("{\"success\":false,\"message\":\"Failed to add user.\"}");
                    }
                    break;
                }
                case "edit": {
                    User user    = buildUserFromRequest(req);
                    user.setUserId(parseId(req.getParameter("userId")));
                    boolean updated = userService.updateUser(user);
                    log(req, "Updated", "Updated user: " + user.getUsername(), updated ? "Success" : "Failed");
                    out.print(updated
                        ? "{\"success\":true,\"message\":\"User updated successfully.\"}"
                        : "{\"success\":false,\"message\":\"Update failed — user not found.\"}");
                    break;
                }
                case "delete": {
                    int userId  = parseId(req.getParameter("userId"));
                    boolean del = userService.deleteUser(userId);
                    log(req, "Deleted", "Deleted user ID: " + userId, del ? "Success" : "Failed");
                    out.print(del
                        ? "{\"success\":true,\"message\":\"User deleted successfully.\"}"
                        : "{\"success\":false,\"message\":\"Delete failed — user not found.\"}");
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

    /** Reads form parameters and builds a User object. */
    private User buildUserFromRequest(HttpServletRequest req) {
        User user = new User();
        user.setUsername  (req.getParameter("username"));
        user.setFullName  (req.getParameter("fullName"));
        user.setEmail     (req.getParameter("email"));
        user.setPassword  (req.getParameter("password"));   // plain-text; service will hash
        user.setRole      (req.getParameter("role"));       // ROLE_ADMIN | ROLE_MANAGER | ROLE_EMPLOYEE
        user.setEmpName   (req.getParameter("empName"));
        user.setEmpCode   (req.getParameter("empCode"));
        // status checkbox: present = Active, absent = Inactive
        String statusParam = req.getParameter("status");
        user.setStatus("Active".equalsIgnoreCase(statusParam) ? "Active" : "Inactive");
        return user;
    }

    /** Safely parse an integer ID; throws IllegalArgumentException on bad input. */
    private int parseId(String value) {
        try {
            return Integer.parseInt(value);
        } catch (NumberFormatException e) {
            throw new IllegalArgumentException("Invalid ID: " + value);
        }
    }

    /** Escapes characters unsafe in a JSON string. */
    private String escape(String s) {
        if (s == null) return "";
        return s.replace("\\", "\\\\")
                .replace("\"", "\\\"")
                .replace("\n", "\\n")
                .replace("\r", "\\r");
    }

    /** Converts a single User to a JSON object string. */
    private String userToJson(User u) {
        return "{" +
            "\"userId\":"    + u.getUserId()              + "," +
            "\"username\":\"" + escape(u.getUsername())  + "\"," +
            "\"fullName\":\"" + escape(u.getFullName())  + "\"," +
            "\"email\":\""    + escape(u.getEmail())     + "\"," +
            "\"role\":\""     + escape(u.getRole())      + "\"," +
            "\"empName\":\""  + escape(u.getEmpName())   + "\"," +
            "\"empCode\":\""  + escape(u.getEmpCode())   + "\"," +
            "\"status\":\""   + escape(u.getStatus())    + "\"," +
            "\"lastLogin\":\"" + escape(u.getLastLogin()) + "\"" +
        "}";
    }

    /** Converts a list of Users to a JSON array string. */
    private String usersToJson(List<User> users) {
        StringBuilder sb = new StringBuilder("[");
        for (int i = 0; i < users.size(); i++) {
            if (i > 0) sb.append(",");
            sb.append(userToJson(users.get(i)));
        }
        sb.append("]");
        return sb.toString();
    }
}
