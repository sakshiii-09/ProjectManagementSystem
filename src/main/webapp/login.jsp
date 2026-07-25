<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>PTS - Project Tracking System | Login</title>
    <link rel="stylesheet" href="assets/css/login.css">
</head>
<body>

<div class="main-wrapper">
    <div class="login-container">

        <!-- ===== LEFT PANEL ===== -->
        <div class="left-panel">
            <div class="logo-area">
                <div class="logo-icon">📈</div>
                <div class="logo-text">
                    <h1>PTS</h1>
                    <p>Project Tracking System</p>
                </div>
            </div>

            <div class="tagline">
                <h2>Plan. Track. Deliver.</h2>
                <h2 class="highlight">Always Ahead!</h2>
                <div class="tagline-divider"></div>
                <p>Project Tracking System helps teams collaborate, manage tasks, track progress and deliver projects successfully.</p>
            </div>

            <!-- Dashboard Mockup -->
            <div class="dashboard-mockup" aria-hidden="true">
                <div class="mockup-topbar">
                    <span class="brand">📈 PTS</span>
                </div>
                <div class="mockup-body">
                    <div class="mockup-sidebar">
                        <div class="nav-item active">&#9632; Dashboard</div>
                        <div class="nav-item">&#9632; Projects</div>
                        <div class="nav-item">&#9632; Tasks</div>
                        <div class="nav-item">&#9632; Reports</div>
                        <div class="nav-item">&#9632; Activity</div>
                        <div class="nav-item">&#9632; Settings</div>
                    </div>
                    <div class="mockup-content">
                        <h4>Dashboard</h4>
                        <div class="stat-cards">
                            <div class="stat-card">
                                <div class="label">Total Projects</div>
                                <div class="value" style="color:#3b82f6;">24</div>
                            </div>
                            <div class="stat-card">
                                <div class="label">Total Tasks</div>
                                <div class="value" style="color:#22c55e;">128</div>
                            </div>
                            <div class="stat-card">
                                <div class="label">Total Clients</div>
                                <div class="value" style="color:#8b5cf6;">18</div>
                            </div>
                            <div class="stat-card">
                                <div class="label">Total Employees</div>
                                <div class="value" style="color:#f59e0b;">52</div>
                            </div>
                        </div>
                        <div class="mockup-charts">
                            <div class="chart-box">
                                <div class="chart-title">Project Status</div>
                                <div class="donut-placeholder"></div>
                                <div class="legend">
                                    <div class="legend-item"><div class="legend-dot" style="background:#3b82f6;"></div>In Progress</div>
                                    <div class="legend-item"><div class="legend-dot" style="background:#22c55e;"></div>Completed</div>
                                    <div class="legend-item"><div class="legend-dot" style="background:#f59e0b;"></div>On Hold</div>
                                    <div class="legend-item"><div class="legend-dot" style="background:#ef4444;"></div>Cancelled</div>
                                </div>
                            </div>
                            <div class="chart-box">
                                <div class="chart-title">Task Overview</div>
                                <svg class="line-chart-svg" viewBox="0 0 100 40" preserveAspectRatio="none">
                                    <defs>
                                        <linearGradient id="areaGrad" x1="0" y1="0" x2="0" y2="1">
                                            <stop offset="0%" stop-color="#3b82f6" stop-opacity="0.2"/>
                                            <stop offset="100%" stop-color="#3b82f6" stop-opacity="0"/>
                                        </linearGradient>
                                    </defs>
                                    <polyline points="0,35 17,28 33,30 50,18 67,22 83,10 100,14"
                                        fill="url(#areaGrad)" stroke="none"/>
                                    <polyline points="0,35 17,28 33,30 50,18 67,22 83,10 100,14"
                                        fill="none" stroke="#3b82f6" stroke-width="2" stroke-linejoin="round"/>
                                </svg>
                                <div style="display:flex;justify-content:space-between;font-size:5px;color:#9ca3af;margin-top:2px;">
                                    <span>Jan</span><span>Feb</span><span>Mar</span><span>Apr</span><span>May</span><span>Jun</span>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div><!-- /left-panel -->

        <!-- ===== RIGHT PANEL ===== -->
        <div class="right-panel">
            <div class="lock-icon-wrapper">
                <svg viewBox="0 0 24 24" fill="none" stroke="#3b82f6" stroke-width="2"
                     stroke-linecap="round" stroke-linejoin="round">
                    <rect x="3" y="11" width="18" height="11" rx="2" ry="2"></rect>
                    <path d="M7 11V7a5 5 0 0 1 10 0v4"></path>
                    <circle cx="12" cy="16" r="1" fill="#3b82f6" stroke="none"></circle>
                </svg>
            </div>

            <h2>Welcome Back!</h2>
            <p class="subtitle">Sign in to continue to your account</p>

            <!-- Server-side error from LoginServlet -->
            <div class="alert-error" id="errorAlert">
                <%
                    String errorMsg = (String) request.getAttribute("error");
                    if (errorMsg != null) {
                        out.print(errorMsg);
                    } else {
                        out.print("Invalid username or password. Please try again.");
                    }
                %>
            </div>

            <form class="login-form" action="Login" method="post" onsubmit="return validateForm()">

                <!-- Username -->
                <div class="form-group">
                    <label for="username">Username</label>
                    <div class="input-wrapper">
                        <span class="input-icon">
                            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor"
                                 stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                                <path d="M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2"></path>
                                <circle cx="12" cy="7" r="4"></circle>
                            </svg>
                        </span>
                        <input type="text" id="username" name="username" class="form-control"
                               placeholder="Enter your username"
                               autocomplete="username"
                               value="<%= request.getParameter("username") != null ? request.getParameter("username") : "" %>"
                               required>
                    </div>
                </div>

                <!-- Password -->
                <div class="form-group">
                    <label for="password">Password</label>
                    <div class="input-wrapper">
                        <span class="input-icon">
                            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor"
                                 stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                                <rect x="3" y="11" width="18" height="11" rx="2" ry="2"></rect>
                                <path d="M7 11V7a5 5 0 0 1 10 0v4"></path>
                            </svg>
                        </span>
                        <input type="password" id="password" name="password" class="form-control"
                               placeholder="Enter your password"
                               autocomplete="current-password"
                               required>
                        <button type="button" class="toggle-password"
                                onclick="togglePassword()"
                                aria-label="Toggle password visibility">
                            <svg id="eyeIcon" viewBox="0 0 24 24" fill="none" stroke="currentColor"
                                 stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                                <path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"></path>
                                <circle cx="12" cy="12" r="3"></circle>
                            </svg>
                        </button>
                    </div>
                </div>

                <!-- Remember Me + Forgot Password -->
                <div class="form-options">
                    <label class="remember-me">
                        <input type="checkbox" name="rememberMe" id="rememberMe" checked>
                        <span>Remember me</span>
                    </label>
                    <a href="forgotpassword.jsp" class="forgot-link">Forgot Password?</a>
                </div>

                <!-- Login Button -->
                <button type="submit" class="btn-login">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor"
                         stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round">
                        <path d="M15 3h4a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2h-4"></path>
                        <polyline points="10 17 15 12 10 7"></polyline>
                        <line x1="15" y1="12" x2="3" y2="12"></line>
                    </svg>
                    Login
                </button>

                <div class="divider">OR</div>

                <p class="register-text">Don't have an account? Contact your administrator.</p>

            </form>
        </div><!-- /right-panel -->

    </div><!-- /login-container -->
</div><!-- /main-wrapper -->

<!-- Footer -->
<footer>
    &copy; 2025 Project Tracking System. All rights reserved.
</footer>

<!-- Show error alert if server returned an error -->
<% if (request.getAttribute("error") != null) { %>
<script>
    document.getElementById('errorAlert').style.display = 'block';
</script>
<% } %>

<script src="assets/js/login.js"></script>

</body>
</html>
