package com.adda.pts.filter;

import com.adda.pts.model.User;

import jakarta.servlet.Filter;
import jakarta.servlet.FilterChain;
import jakarta.servlet.FilterConfig;
import jakarta.servlet.ServletException;
import jakarta.servlet.ServletRequest;
import jakarta.servlet.ServletResponse;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.util.Arrays;
import java.util.HashMap;
import java.util.HashSet;
import java.util.Map;
import java.util.Set;

/**
 * AuthFilter — session check + role-based access control.
 *
 * Role hierarchy:
 *   ROLE_ADMIN    — full access
 *   ROLE_MANAGER  — access to projects, tasks, team, reports, employees, clients
 *   ROLE_EMPLOYEE — access to tasks, own profile / change password only
 */
public class AuthFilter implements Filter {

    // ── Always public ────────────────────────────────────────────────────────
    private static final Set<String> PUBLIC = new HashSet<>(Arrays.asList(
        "/login.jsp", "/forgotpassword.jsp", "/Login", "/ForgotPassword",
        "/assets/css/login.css", "/assets/js/login.js",
        "/assets/js/forgotpassword.js", "/assets/css/forgotpassword.css"
    ));

    // ── Pages restricted to ADMIN only ───────────────────────────────────────
    private static final Set<String> ADMIN_ONLY = new HashSet<>(Arrays.asList(
        "/users.jsp", "/User"
    ));

    // ── Pages accessible by ADMIN + MANAGER ─────────────────────────────────
    private static final Set<String> MANAGER_AND_ABOVE = new HashSet<>(Arrays.asList(
        "/employees.jsp", "/Employee",
        "/clients.jsp",   "/Client",
        "/projects.jsp",  "/Project",
        "/projectteam.jsp", "/ProjectTeam",
        "/reports.jsp",   "/Dashboard"
    ));

    // ── Pages accessible by all logged-in users ──────────────────────────────
    private static final Set<String> ALL_USERS = new HashSet<>(Arrays.asList(
        "/dashboard.jsp", "/tasks.jsp", "/Task",
        "/changepassword.jsp", "/ChangePassword",
        "/activitylogs.jsp", "/ActivityLog",
        "/profile.jsp",
        "/logout.jsp"
    ));

    @Override public void init(FilterConfig cfg) throws ServletException {}
    @Override public void destroy() {}

    @Override
    public void doFilter(ServletRequest request, ServletResponse response,
                         FilterChain chain) throws IOException, ServletException {

        HttpServletRequest  req  = (HttpServletRequest)  request;
        HttpServletResponse resp = (HttpServletResponse) response;

        String ctx  = req.getContextPath();
        String uri  = req.getRequestURI();
        String path = uri.substring(ctx.length());

        // ── Static assets — always pass ──────────────────────────────────────
        if (path.startsWith("/assets/")) { chain.doFilter(request, response); return; }

        // ── Public paths — always pass ───────────────────────────────────────
        if (PUBLIC.contains(path))       { chain.doFilter(request, response); return; }

        // ── Check session ────────────────────────────────────────────────────
        HttpSession session = req.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("loggedInUser") : null;

        if (user == null) {
            resp.sendRedirect(ctx + "/login.jsp");
            return;
        }

        String role = user.getRole();

        // ── Role-based access ────────────────────────────────────────────────
        if (ADMIN_ONLY.contains(path)) {
            if (!"ROLE_ADMIN".equals(role)) {
                resp.sendRedirect(ctx + "/dashboard.jsp?error=access_denied");
                return;
            }
        } else if (MANAGER_AND_ABOVE.contains(path)) {
            if ("ROLE_EMPLOYEE".equals(role)) {
                resp.sendRedirect(ctx + "/dashboard.jsp?error=access_denied");
                return;
            }
        }
        // ALL_USERS paths and anything else that passed auth — allow through

        chain.doFilter(request, response);
    }
}
