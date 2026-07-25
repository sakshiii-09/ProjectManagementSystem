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
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.io.PrintWriter;
import java.sql.SQLException;

/**
 * Handles Change Password for logged-in users.
 * URL mapping: /ChangePassword
 *
 * POST params: currentPassword, newPassword, confirmPassword
 * Returns JSON: {success, message}
 */
public class ChangePasswordController extends HttpServlet {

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
        logService.log(user, name, "System", action, desc, req.getRemoteAddr(), status);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        req.setCharacterEncoding("UTF-8");
        resp.setContentType("application/json");
        resp.setCharacterEncoding("UTF-8");
        PrintWriter out = resp.getWriter();

        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("loggedInUser") == null) {
            resp.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
            out.print("{\"success\":false,\"message\":\"Session expired. Please login again.\"}");
            return;
        }

        User loggedIn = (User) session.getAttribute("loggedInUser");

        String currentPassword = req.getParameter("currentPassword");
        String newPassword     = req.getParameter("newPassword");
        String confirmPassword = req.getParameter("confirmPassword");

        // ── Validation ────────────────────────────────────────────────────────
        if (isBlank(currentPassword) || isBlank(newPassword) || isBlank(confirmPassword)) {
            out.print("{\"success\":false,\"message\":\"All fields are required.\"}");
            return;
        }

        if (!newPassword.equals(confirmPassword)) {
            out.print("{\"success\":false,\"message\":\"New password and confirm password do not match.\"}");
            return;
        }

        if (newPassword.length() < 8) {
            out.print("{\"success\":false,\"message\":\"Password must be at least 8 characters long.\"}");
            return;
        }

        try {
            // Verify current password by re-validating login
            User verified = userService.validateLogin(loggedIn.getUsername(), currentPassword);
            if (verified == null) {
                out.print("{\"success\":false,\"message\":\"Current password is incorrect.\"}");
                return;
            }

            // Update password — build a User with only required fields set
            User updUser = new User();
            updUser.setUserId  (loggedIn.getUserId());
            updUser.setFullName(loggedIn.getFullName());
            updUser.setEmail   (loggedIn.getEmail());
            updUser.setRole    (loggedIn.getRole());
            updUser.setEmpName (loggedIn.getEmpName());
            updUser.setEmpCode (loggedIn.getEmpCode());
            updUser.setStatus  (loggedIn.getStatus());
            updUser.setPassword(newPassword);   // service will hash it

            boolean updated = userService.updateUser(updUser);
            if (updated) {
                session.invalidate();
                log(req, "Updated", "Password changed successfully for user: " + loggedIn.getUsername(), "Success");
                out.print("{\"success\":true,\"message\":\"Password changed successfully. Please login again.\",\"redirect\":\"login.jsp\"}");
            } else {
                log(req, "Updated", "Password change failed for user: " + loggedIn.getUsername(), "Failed");
                out.print("{\"success\":false,\"message\":\"Failed to update password. Please try again.\"}");
            }

        } catch (IllegalArgumentException e) {
            out.print("{\"success\":false,\"message\":\"" + esc(e.getMessage()) + "\"}");
        } catch (SQLException e) {
            resp.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            out.print("{\"success\":false,\"message\":\"Database error: " + esc(e.getMessage()) + "\"}");
        }
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        resp.sendRedirect(req.getContextPath() + "/changepassword.jsp");
    }

    private boolean isBlank(String s) { return s == null || s.trim().isEmpty(); }

    private String esc(String s) {
        if (s == null) return "";
        return s.replace("\\","\\\\").replace("\"","\\\"").replace("\n","\\n");
    }
}
