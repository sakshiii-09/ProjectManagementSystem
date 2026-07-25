package com.adda.pts.controller;

import com.adda.pts.dao.UserDao;
import com.adda.pts.dao.impl.UserDaoImpl;
import com.adda.pts.model.User;
import com.adda.pts.service.UserService;
import com.adda.pts.service.impl.UserServiceImpl;
import com.adda.pts.service.ActivityLogService;
import com.adda.pts.service.impl.ActivityLogServiceImpl;

import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.io.PrintWriter;
import java.sql.SQLException;
import java.util.HashMap;
import java.util.Map;
import java.util.Random;

/**
 * Handles the 3-step forgot password flow via AJAX.
 * URL mapping: /ForgotPassword
 *
 * POST ?action=verifyEmail    → checks email exists, stores OTP in session
 * POST ?action=verifyOtp      → validates OTP from session
 * POST ?action=resetPassword  → updates password in DB, clears session OTP
 *
 * Note: In production replace the in-memory OTP with JavaMail + DB token.
 */
public class ForgotPasswordController extends HttpServlet {

    private static final long serialVersionUID = 1L;
    private UserService      userService;
    private ActivityLogService logService;

    @Override
    public void init() throws ServletException {
        userService = new UserServiceImpl();
        logService  = new ActivityLogServiceImpl();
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
            switch (action == null ? "" : action) {

                // ── Step 1: verify email exists ───────────────────────────────
                case "verifyEmail": {
                    String email = req.getParameter("email");
                    if (isBlank(email)) {
                        out.print("{\"success\":false,\"message\":\"Email is required.\"}");
                        return;
                    }

                    UserDao dao  = new UserDaoImpl();
                    boolean exists = dao.isEmailExists(email.trim());
                    if (!exists) {
                        out.print("{\"success\":false,\"message\":\"No account found with this email address.\"}");
                        return;
                    }

                    // Generate 6-digit OTP, store in session
                    String otp = String.format("%06d", new Random().nextInt(999999));
                    HttpSession session = req.getSession(true);
                    session.setAttribute("fp_email", email.trim());
                    session.setAttribute("fp_otp",   otp);
                    session.setAttribute("fp_otp_ts", System.currentTimeMillis());

                    // In production: send email via JavaMail
                    // For demo: log OTP to server console
                    System.out.println("[ForgotPassword] OTP for " + email + " : " + otp);

                    out.print("{\"success\":true,\"message\":\"OTP sent to your email.\",\"demo_otp\":\"" + otp + "\"}");
                    break;
                }

                // ── Step 2: verify OTP ────────────────────────────────────────
                case "verifyOtp": {
                    String enteredOtp = req.getParameter("otp");
                    HttpSession session = req.getSession(false);

                    if (session == null || session.getAttribute("fp_otp") == null) {
                        out.print("{\"success\":false,\"message\":\"Session expired. Please restart.\"}");
                        return;
                    }

                    // OTP expires after 3 minutes
                    long ts      = (long) session.getAttribute("fp_otp_ts");
                    boolean expired = (System.currentTimeMillis() - ts) > 3 * 60 * 1000L;
                    if (expired) {
                        out.print("{\"success\":false,\"message\":\"OTP has expired. Please request a new one.\"}");
                        return;
                    }

                    String storedOtp = (String) session.getAttribute("fp_otp");
                    if (!storedOtp.equals(enteredOtp)) {
                        out.print("{\"success\":false,\"message\":\"Invalid OTP. Please try again.\"}");
                        return;
                    }

                    // Mark OTP as verified
                    session.setAttribute("fp_verified", true);
                    out.print("{\"success\":true,\"message\":\"OTP verified.\"}");
                    break;
                }

                // ── Step 3: reset password ────────────────────────────────────
                case "resetPassword": {
                    String newPw   = req.getParameter("newPassword");
                    String confPw  = req.getParameter("confirmPassword");
                    HttpSession session = req.getSession(false);

                    if (session == null || !Boolean.TRUE.equals(session.getAttribute("fp_verified"))) {
                        out.print("{\"success\":false,\"message\":\"OTP not verified. Please restart.\"}");
                        return;
                    }
                    if (isBlank(newPw)) {
                        out.print("{\"success\":false,\"message\":\"New password is required.\"}");
                        return;
                    }
                    if (!newPw.equals(confPw)) {
                        out.print("{\"success\":false,\"message\":\"Passwords do not match.\"}");
                        return;
                    }
                    if (newPw.length() < 8) {
                        out.print("{\"success\":false,\"message\":\"Password must be at least 8 characters.\"}");
                        return;
                    }

                    String email = (String) session.getAttribute("fp_email");
                    UserDao dao  = new UserDaoImpl();
                    User user    = null;

                    // Find user by email
                    for (User u : userService.getAllUsers()) {
                        if (email.equalsIgnoreCase(u.getEmail())) { user = u; break; }
                    }

                    if (user == null) {
                        out.print("{\"success\":false,\"message\":\"Account not found.\"}");
                        return;
                    }

                    // Build update object
                    User updUser = new User();
                    updUser.setUserId  (user.getUserId());
                    updUser.setFullName(user.getFullName());
                    updUser.setEmail   (user.getEmail());
                    updUser.setRole    (user.getRole());
                    updUser.setEmpName (user.getEmpName());
                    updUser.setEmpCode (user.getEmpCode());
                    updUser.setStatus  (user.getStatus());
                    updUser.setPassword(newPw); // service will hash

                    boolean ok = userService.updateUser(updUser);
                    if (ok) {
                        // Clear forgot-password session attributes
                        session.removeAttribute("fp_email");
                        session.removeAttribute("fp_otp");
                        session.removeAttribute("fp_otp_ts");
                        session.removeAttribute("fp_verified");

                        logService.logSuccess("system", user.getFullName(),
                            "System", "Updated", "Password reset via forgot-password for: " + email,
                            req.getRemoteAddr());

                        out.print("{\"success\":true,\"message\":\"Password reset successfully. Please login.\"}");
                    } else {
                        out.print("{\"success\":false,\"message\":\"Failed to reset password. Try again.\"}");
                    }
                    break;
                }

                default:
                    out.print("{\"error\":\"Unknown action\"}");
            }

        } catch (SQLException e) {
            resp.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            out.print("{\"success\":false,\"message\":\"Database error: " + esc(e.getMessage()) + "\"}");
        }
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        resp.sendRedirect(req.getContextPath() + "/forgotpassword.jsp");
    }

    private boolean isBlank(String s) { return s == null || s.trim().isEmpty(); }
    private String esc(String s) {
        if (s == null) return "";
        return s.replace("\\","\\\\").replace("\"","\\\"").replace("\n","\\n");
    }
}
