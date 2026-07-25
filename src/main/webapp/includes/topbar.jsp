<%-- Shared Topbar Include --%>
<script>
(function() {
    var theme = localStorage.getItem('pts-theme') || 'light';
    document.documentElement.setAttribute('data-theme', theme);
    
    window.PTS_ICONS = {
        edit: '<svg class="btn-icon-svg" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M11 4H4a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2v-7"></path><path d="M18.5 2.5a2.121 2.121 0 1 1 3 3L12 15l-4 1 1-4 9.5-9.5z"></path></svg>',
        delete: '<svg class="btn-icon-svg" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><polyline points="3 6 5 6 21 6"></polyline><path d="M19 6v14a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2V6m3 0V4a2 2 0 0 1 2-2h4a2 2 0 0 1 2 2v2"></path><line x1="10" y1="11" x2="10" y2="17"></line><line x1="14" y1="11" x2="14" y2="17"></line></svg>'
    };
})();
</script>
<%
    String sessionFullName = (String) session.getAttribute("fullName");
    String sessionRole     = (String) session.getAttribute("role");
    String sessionEmail    = "";
    com.adda.pts.model.User sessionUser =
        (com.adda.pts.model.User) session.getAttribute("loggedInUser");
    if (sessionUser != null) { sessionEmail = sessionUser.getEmail(); }
    if (sessionFullName == null) { sessionFullName = "User"; }

    String topbarDisplayRole = "User";
    if ("ROLE_ADMIN".equals(sessionRole))         { topbarDisplayRole = "Administrator"; }
    else if ("ROLE_MANAGER".equals(sessionRole))  { topbarDisplayRole = "Manager"; }
    else if ("ROLE_EMPLOYEE".equals(sessionRole)) { topbarDisplayRole = "Employee"; }
%>
<header class="topbar" id="topbar">
    <div class="topbar-left">
        <button class="menu-toggle" id="menuToggle" aria-label="Toggle sidebar">&#9776;</button>
        <span class="topbar-title">Project Tracking System</span>
    </div>
    <div class="topbar-right">
        <button class="theme-toggle-btn" id="themeToggleBtn" aria-label="Toggle theme" title="Toggle dark/light mode">
            <svg class="theme-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" style="width:18px;height:18px;display:block;"></svg>
        </button>
        <button class="notif-btn" id="notifBtn" aria-label="Notifications" title="Notifications">
            &#128276;
            <span class="notif-badge">3</span>
        </button>
        <div class="topbar-user" id="topbarUser"
             style="display:flex;align-items:center;gap:8px;cursor:pointer;
                    padding:4px 8px;border-radius:8px;transition:background 0.2s;
                    position:relative;" title="Account menu">
            <div class="user-avatar">&#128100;</div>
            <div class="user-info">
                <div class="user-name"><%= sessionFullName %></div>
                <div class="user-role"><%= topbarDisplayRole %></div>
            </div>
            <span style="color:#9ca3af;font-size:11px;margin-left:2px;">&#9660;</span>

            <!-- User Dropdown -->
            <div id="userDropdown" style="
                display:none; position:absolute; top:calc(100% + 8px); right:0;
                border:1px solid var(--border); border-radius:10px;
                box-shadow:var(--shadow-lg); min-width:190px;
                z-index:200; overflow:hidden;">
                <div style="padding:12px 16px;border-bottom:1px solid var(--border-light); background:var(--surface);">
                    <div style="font-size:13px;font-weight:700;color:var(--text-primary);"><%= sessionFullName %></div>
                    <div style="font-size:11px;color:var(--text-secondary);margin-top:1px;"><%= sessionEmail %></div>
                </div>
                <div style="background:var(--surface);">
                    <a href="changepassword.jsp"
                       class="dropdown-link"
                       style="display:flex;align-items:center;gap:10px;padding:10px 16px;
                              font-size:13px;color:var(--text-primary);text-decoration:none;transition:background 0.2s;">
                        &#128274; Change Password
                    </a>
                    <a href="profile.jsp"
                       class="dropdown-link"
                       style="display:flex;align-items:center;gap:10px;padding:10px 16px;
                              font-size:13px;color:var(--text-primary);text-decoration:none;transition:background 0.2s;">
                        &#128100; My Profile
                    </a>
                    <a href="logout.jsp"
                       class="dropdown-link-danger"
                       style="display:flex;align-items:center;gap:10px;padding:10px 16px;
                              font-size:13px;color:#dc2626;text-decoration:none;
                              border-top:1px solid var(--border-light);transition:background 0.2s;">
                        &#128682; Logout
                    </a>
                </div>
            </div>
        </div>
    </div>
</header>

<script>
(function(){
    var user     = document.getElementById('topbarUser');
    var dropdown = document.getElementById('userDropdown');
    if (user && dropdown) {
        user.addEventListener('click', function(e){
            e.stopPropagation();
            var open = dropdown.style.display === 'block';
            dropdown.style.display = open ? 'none' : 'block';
            user.style.background  = open ? '' : 'var(--border-light)';
        });
        document.addEventListener('click', function(){
            dropdown.style.display = 'none';
            user.style.background  = '';
        });
    }

    var toggleBtn = document.getElementById('themeToggleBtn');
    if (toggleBtn) {
        var svg = toggleBtn.querySelector('.theme-icon');
        function updateToggleIcon(theme) {
            if (theme === 'dark') {
                svg.innerHTML = '<circle cx="12" cy="12" r="5"/><line x1="12" y1="1" x2="12" y2="3"/><line x1="12" y1="21" x2="12" y2="23"/><line x1="4.22" y1="4.22" x2="5.64" y2="5.64"/><line x1="18.36" y1="18.36" x2="19.78" y2="19.78"/><line x1="1" y1="12" x2="3" y2="12"/><line x1="21" y1="12" x2="23" y2="12"/><line x1="4.22" y1="19.78" x2="5.64" y2="18.36"/><line x1="18.36" y1="5.64" x2="19.78" y2="4.22">';
            } else {
                svg.innerHTML = '<path d="M21 12.79A9 9 0 1 1 11.21 3 7 7 0 0 0 21 12.79z"/>';
            }
        }
        var currentTheme = document.documentElement.getAttribute('data-theme') || 'light';
        updateToggleIcon(currentTheme);

        toggleBtn.addEventListener('click', function() {
            var newTheme = document.documentElement.getAttribute('data-theme') === 'dark' ? 'light' : 'dark';
            document.documentElement.setAttribute('data-theme', newTheme);
            localStorage.setItem('pts-theme', newTheme);
            updateToggleIcon(newTheme);
        });
    }
}());
</script>
