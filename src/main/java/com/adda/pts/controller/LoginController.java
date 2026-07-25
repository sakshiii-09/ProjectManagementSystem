package com.adda.pts.controller;

import com.adda.pts.model.User;
import com.adda.pts.service.UserService;
import com.adda.pts.service.impl.UserServiceImpl;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.sql.SQLException;

import com.adda.pts.service.ActivityLogService;
import com.adda.pts.service.impl.ActivityLogServiceImpl;

/**
 * Handles login (POST) and logout (GET ?action=logout).
 * URL mapping: /Login
 */

 // @WebServlet("/Login")
public class LoginController extends HttpServlet {

    private static final long serialVersionUID = 1L;
    private UserService userService;
    private ActivityLogService logService;

    
   // Creates service objects once when the servlet starts
    @Override
    public void init() throws ServletException {  
        userService = new UserServiceImpl();
        logService  = new ActivityLogServiceImpl();
    }

    // ─── GET: logout ─────────────────────────────────────────────────────────
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        if ("logout".equals(req.getParameter("action"))) {
            HttpSession session = req.getSession(false);
            if (session != null) { session.invalidate(); }
            resp.sendRedirect(req.getContextPath() + "/login.jsp");
        } else {
            resp.sendRedirect(req.getContextPath() + "/login.jsp");
        }
    }

    // ─── POST: authenticate ───────────────────────────────────────────────────
    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        req.setCharacterEncoding("UTF-8");

        String username = req.getParameter("username");
        String password = req.getParameter("password");

        // Basic blank-field check , Checks for empty or whitespace-only input
        if (isBlank(username) || isBlank(password)) {
            req.setAttribute("error", "Username and password are required.");
            req.getRequestDispatcher("/login.jsp").forward(req, resp);
            return;
        }

        try {
            User user = userService.validateLogin(username.trim(), password);

            if (user == null) {
                req.setAttribute("error", "Invalid username or password.");
                req.setAttribute("username", username);
                req.getRequestDispatcher("/login.jsp").forward(req, resp);
                return;
            }

            // ── Create session ────────────────────────────────────────────────
            HttpSession session = req.getSession(true); // Creates or retrieves the user's session
            session.setAttribute("loggedInUser", user);
            session.setAttribute("userId",       user.getUserId());
            session.setAttribute("username",     user.getUsername());
            session.setAttribute("fullName",     user.getFullName());
            session.setAttribute("role",         user.getRole());
            session.setAttribute("empName",      user.getEmpName() != null ? user.getEmpName() : user.getFullName());
            session.setMaxInactiveInterval(60 * 30);  // 30 minutes

            // Log successful login
            logService.logSuccess(user.getUsername(), user.getFullName(),
                "Login", "Login", "User logged in successfully.", req.getRemoteAddr());

            // ── Role-based redirect ───────────────────────────────────────────
            String ctx = req.getContextPath();
            switch (user.getRole()) {
                case "ROLE_ADMIN":
                    resp.sendRedirect(ctx + "/dashboard.jsp");
                    break;
                case "ROLE_MANAGER":
                    resp.sendRedirect(ctx + "/dashboard.jsp");
                    break;
                case "ROLE_EMPLOYEE":
                    resp.sendRedirect(ctx + "/dashboard.jsp");
                    break;
                default:
                    resp.sendRedirect(ctx + "/dashboard.jsp");
            }

        } catch (SQLException e) {
        	
//        	 e.printStackTrace();
//        	    throw new ServletException(e); 
            req.setAttribute("error", "A server error occurred. Please try again later.");
            req.getRequestDispatcher("/login.jsp").forward(req, resp);
        }
    }

    private boolean isBlank(String s) {
        return s == null || s.trim().isEmpty();
    }
}
