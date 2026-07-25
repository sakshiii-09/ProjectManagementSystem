<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>PTS - Dashboard</title>
    <link rel="stylesheet" href="assets/css/common.css">
    <link rel="stylesheet" href="assets/css/dashboard.css">
</head>
<body>

<%@ include file="includes/sidebar.jsp" %>
<%@ include file="includes/topbar.jsp" %>

<main class="main-content" id="mainContent">

    <!-- Page Header -->
    <div class="page-header">
        <div class="page-header-left">
            <h1 id="dashGreeting">Dashboard</h1>
            <p>Welcome back, <strong id="dashUserName"><%=
                session.getAttribute("fullName") != null ? session.getAttribute("fullName") : "User"
            %></strong> &mdash; here's what's happening today.</p>
        </div>
    </div>

    <!-- ===== STAT CARDS ===== -->
    <div class="stat-grid">
        <div class="stat-card">
            <div class="stat-card-top">
                <div class="stat-icon blue">&#128101;</div>
                <div>
                    <div class="stat-number" id="statEmployees">-</div>
                    <div class="stat-label">Total Employees</div>
                </div>
            </div>
            <a href="employees.jsp" class="stat-link">&#8594; View Details</a>
        </div>
        <div class="stat-card">
            <div class="stat-card-top">
                <div class="stat-icon green">&#128193;</div>
                <div>
                    <div class="stat-number" id="statProjects">-</div>
                    <div class="stat-label">Total Projects</div>
                </div>
            </div>
            <a href="projects.jsp" class="stat-link">&#8594; View Details</a>
        </div>
        <div class="stat-card">
            <div class="stat-card-top">
                <div class="stat-icon purple">&#128203;</div>
                <div>
                    <div class="stat-number" id="statTasks">-</div>
                    <div class="stat-label">Total Tasks</div>
                </div>
            </div>
            <a href="tasks.jsp" class="stat-link">&#8594; View Details</a>
        </div>
        <div class="stat-card">
            <div class="stat-card-top">
                <div class="stat-icon orange">&#9989;</div>
                <div>
                    <div class="stat-number" id="statTasksDone">-</div>
                    <div class="stat-label">Tasks Completed</div>
                </div>
            </div>
            <a href="tasks.jsp" class="stat-link">&#8594; View Details</a>
        </div>
    </div>

    <!-- ===== CHARTS ROW ===== -->
    <div class="chart-row">

        <!-- Project Status Pie Chart -->
        <div class="card">
            <div class="card-title">Project Status</div>
            <div class="pie-wrapper">
                <svg id="pieChartSvg" class="pie-chart" viewBox="0 0 150 150"></svg>
                <div class="pie-legend">
                    <div class="legend-row">
                        <div class="legend-left">
                            <div class="legend-dot" style="background:#22c55e;"></div>
                            <span>Completed</span>
                        </div>
                        <span class="legend-count">6 (40%)</span>
                    </div>
                    <div class="legend-row">
                        <div class="legend-left">
                            <div class="legend-dot" style="background:#1a56db;"></div>
                            <span>In Progress</span>
                        </div>
                        <span class="legend-count">5 (30%)</span>
                    </div>
                    <div class="legend-row">
                        <div class="legend-left">
                            <div class="legend-dot" style="background:#f59e0b;"></div>
                            <span>On Hold</span>
                        </div>
                        <span class="legend-count">2 (15%)</span>
                    </div>
                    <div class="legend-row">
                        <div class="legend-left">
                            <div class="legend-dot" style="background:#ef4444;"></div>
                            <span>Not Started</span>
                        </div>
                        <span class="legend-count">2 (15%)</span>
                    </div>
                </div>
            </div>
        </div>

        <!-- Tasks Overview Bar Chart -->
        <div class="card">
            <div class="bar-chart-header">
                <div class="card-title" style="margin-bottom:0;">Tasks Overview</div>
                <div class="bar-legend">
                    <div class="bar-legend-item">
                        <div class="bar-legend-dot" style="background:#1a56db;"></div> Total
                    </div>
                    <div class="bar-legend-item">
                        <div class="bar-legend-dot" style="background:#22c55e;"></div> Completed
                    </div>
                    <div class="bar-legend-item">
                        <div class="bar-legend-dot" style="background:#f59e0b;"></div> Pending
                    </div>
                </div>
            </div>
            <div class="bar-chart-area">
                <!-- Will be loaded dynamically -->
                <div style="text-align:center;color:#6b7280;padding:24px 0;width:100%;">Loading...</div>
            </div>
        </div>

    </div>

    <!-- ===== TABLES ROW ===== -->
    <div class="table-row">

        <!-- Recent Projects -->
        <div class="card">
            <div class="card-header">
                <div class="card-title" style="margin-bottom:0;">Recent Projects</div>
                <a href="projects.jsp" class="view-all">View All</a>
            </div>
            <table class="data-table">
                <thead>
                    <tr>
                        <th>Project Name</th>
                        <th>Client</th>
                        <th>Manager</th>
                        <th>Status</th>
                        <th>End Date</th>
                    </tr>
                </thead>
                <tbody id="recentProjBody">
                    <tr><td colspan="5" style="text-align:center;color:#6b7280;padding:16px;">Loading...</td></tr>
                </tbody>
            </table>
        </div>

        <!-- My Tasks -->
        <div class="card">
            <div class="card-header">
                <div class="card-title" style="margin-bottom:0;">My Tasks (Pending)</div>
                <a href="tasks.jsp" class="view-all">View All</a>
            </div>
            <table class="data-table">
                <thead>
                    <tr>
                        <th>Task Name</th>
                        <th>Project</th>
                        <th>Deadline</th>
                        <th>Priority</th>
                        <th>Status</th>
                    </tr>
                </thead>
                <tbody id="myTasksBody">
                    <tr><td colspan="5" style="text-align:center;color:#6b7280;padding:16px;">Loading...</td></tr>
                </tbody>
            </table>
        </div>

    </div>

    <!-- ===== RECENT ACTIVITY ===== -->
    <div class="card">
        <div class="card-title">Recent Activity</div>
        <div class="activity-grid" id="recentActivityBody">
            <div style="text-align:center;color:#6b7280;padding:16px;grid-column:1/-1;">Loading...</div>
        </div>
    </div>

</main>

<script src="assets/js/dashboard.js"></script>
<script src="assets/js/common.js"></script>


</body>
</html>
