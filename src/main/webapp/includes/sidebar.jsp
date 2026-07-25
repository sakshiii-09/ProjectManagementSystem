<%-- Shared Sidebar Include --%>
<aside class="sidebar" id="sidebar">
    <div class="sidebar-logo">
        <div class="logo-box">&#128200;</div>
        <div class="logo-text">
            <h2>PTS</h2>
            <p>Project Tracking System</p>
        </div>
    </div>
    <nav class="sidebar-nav">
        <a href="dashboard.jsp">
            <div class="nav-item" data-page="dashboard">
                <span class="nav-icon">&#127968;</span> Dashboard
            </div>
        </a>
        <div class="nav-section-title">Management</div>
        <a href="employees.jsp">
            <div class="nav-item" data-page="employees">
                <span class="nav-icon">&#128101;</span> Employees
            </div>
        </a>
        <a href="users.jsp">
            <div class="nav-item" data-page="users">
                <span class="nav-icon">&#128100;</span> Users
            </div>
        </a>
        <a href="clients.jsp">
            <div class="nav-item" data-page="clients">
                <span class="nav-icon">&#129309;</span> Clients
            </div>
        </a>
        <a href="projects.jsp">
            <div class="nav-item" data-page="projects">
                <span class="nav-icon">&#128193;</span> Projects
            </div>
        </a>
        <a href="tasks.jsp">
            <div class="nav-item" data-page="tasks">
                <span class="nav-icon">&#9989;</span> Tasks
            </div>
        </a>
        <a href="projectteam.jsp">
            <div class="nav-item" data-page="projectteam">
                <span class="nav-icon">&#128104;</span> Project Team
            </div>
        </a>
        <div class="nav-section-title">Reports</div>
        <a href="reports.jsp">
            <div class="nav-item" data-page="reports">
                <span class="nav-icon">&#128202;</span> Reports
            </div>
        </a>
        <a href="activitylogs.jsp">
            <div class="nav-item" data-page="activitylogs">
                <span class="nav-icon">&#128336;</span> Activity Logs
            </div>
        </a>
        <div class="nav-section-title">Account</div>
        <a href="changepassword.jsp">
            <div class="nav-item" data-page="changepassword">
                <span class="nav-icon">&#128274;</span> Change Password
            </div>
        </a>
        <a href="profile.jsp">
            <div class="nav-item" data-page="profile">
                <span class="nav-icon">&#128100;</span> My Profile
            </div>
        </a>
        <a href="logout.jsp">
            <div class="nav-item" data-page="logout">
                <span class="nav-icon">&#128682;</span> Logout
            </div>
        </a>
    </nav>
</aside>

<script>
(function() {
    var page = window.location.pathname.split('/').pop().replace('.jsp','');
    var item = document.querySelector('.nav-item[data-page="' + page + '"]');
    if (item) item.classList.add('active');
})();
</script>
