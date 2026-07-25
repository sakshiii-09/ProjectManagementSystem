<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    com.adda.pts.model.User profileUser =
        (com.adda.pts.model.User) session.getAttribute("loggedInUser");
    if (profileUser == null) {
        response.sendRedirect("login.jsp"); return;
    }
    String profileDisplayRole = "User";
    if ("ROLE_ADMIN".equals(profileUser.getRole()))         profileDisplayRole = "Administrator";
    else if ("ROLE_MANAGER".equals(profileUser.getRole()))  profileDisplayRole = "Manager";
    else if ("ROLE_EMPLOYEE".equals(profileUser.getRole())) profileDisplayRole = "Employee";
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>PTS - My Profile</title>
    <link rel="stylesheet" href="assets/css/common.css">
    <link rel="stylesheet" href="assets/css/pages.css">
</head>
<body>
<%@ include file="includes/sidebar.jsp" %>
<%@ include file="includes/topbar.jsp" %>
<main class="main-content" id="mainContent">

    <div class="page-header">
        <div class="page-header-left">
            <h1>My Profile</h1>
            <p>View and manage your account information.</p>
        </div>
        <div class="breadcrumb">
            <a href="dashboard.jsp">Home</a><span>/</span> Profile
        </div>
    </div>

    <div class="profile-layout">

        <!-- Profile Card -->
        <div class="card" style="text-align:center;">
            <div style="width:90px;height:90px;background:linear-gradient(135deg,#1a56db,#7c3aed);
                 border-radius:50%;display:flex;align-items:center;justify-content:center;
                 font-size:36px;margin:0 auto 16px;color:#fff;">
                &#128100;
            </div>
            <div style="font-size:18px;font-weight:700;color:#1e293b;margin-bottom:4px;">
                <%= profileUser.getFullName() %>
            </div>
            <div style="font-size:13px;color:#6b7280;margin-bottom:10px;">
                @<%= profileUser.getUsername() %>
            </div>
            <%
                String roleBadge = "badge-employee";
                if ("ROLE_ADMIN".equals(profileUser.getRole()))   roleBadge = "badge-admin";
                else if ("ROLE_MANAGER".equals(profileUser.getRole())) roleBadge = "badge-manager";
            %>
            <span class="badge <%= roleBadge %>" style="font-size:12px;padding:5px 14px;">
                <%= profileDisplayRole %>
            </span>

            <div style="margin-top:20px;padding-top:18px;border-top:1px solid #f0f0f0;
                 font-size:13px;color:#374151;text-align:left;line-height:2.2;">
                <div><span style="color:#6b7280;">&#128231; Email:</span>
                    <strong><%= profileUser.getEmail() != null ? profileUser.getEmail() : "-" %></strong></div>
                <div><span style="color:#6b7280;">&#128101; Employee:</span>
                    <strong><%= profileUser.getEmpName() != null ? profileUser.getEmpName() : "-" %></strong></div>
                <div><span style="color:#6b7280;">&#128196; Emp Code:</span>
                    <strong><%= profileUser.getEmpCode() != null ? profileUser.getEmpCode() : "-" %></strong></div>
                <div><span style="color:#6b7280;">&#9989; Status:</span>
                    <span class="badge <%= "Active".equals(profileUser.getStatus()) ? "badge-active" : "badge-inactive" %>">
                        <%= profileUser.getStatus() %>
                    </span>
                </div>
            </div>

            <div style="margin-top:18px;display:flex;flex-direction:column;gap:10px;">
                <a href="changepassword.jsp">
                    <button class="btn-primary" style="width:100%;justify-content:center;">
                        &#128274; Change Password
                    </button>
                </a>
                <a href="logout.jsp">
                    <button class="btn-outline" style="width:100%;justify-content:center;color:#dc2626;border-color:#dc2626;">
                        &#128682; Logout
                    </button>
                </a>
            </div>
        </div>

        <!-- Right column -->
        <div style="display:flex;flex-direction:column;gap:18px;">

            <!-- Account Info -->
            <div class="card">
                <div style="font-size:15px;font-weight:700;color:#1e293b;margin-bottom:18px;">
                    Account Information
                </div>

                <div id="profileAlert" style="display:none;padding:12px 16px;border-radius:8px;
                     font-size:13px;margin-bottom:16px;border:1px solid transparent;"></div>

                <form id="profileForm" onsubmit="saveProfile(event)">
                    <div class="form-grid">
                        <div>
                            <label style="font-size:13px;font-weight:600;color:#374151;display:block;margin-bottom:6px;">
                                Username
                            </label>
                            <input type="text" value="<%= profileUser.getUsername() %>"
                                   class="form-input" readonly
                                   style="background:#f3f4f6;color:#6b7280;cursor:not-allowed;">
                        </div>
                        <div>
                            <label style="font-size:13px;font-weight:600;color:#374151;display:block;margin-bottom:6px;">
                                Full Name <span style="color:#ef4444;">*</span>
                            </label>
                            <input type="text" id="profileFullName" name="fullName"
                                   value="<%= profileUser.getFullName() %>" class="form-input"
                                   placeholder="Your full name" required>
                        </div>
                        <div>
                            <label style="font-size:13px;font-weight:600;color:#374151;display:block;margin-bottom:6px;">
                                Email Address <span style="color:#ef4444;">*</span>
                            </label>
                            <input type="email" id="profileEmail" name="email"
                                   value="<%= profileUser.getEmail() != null ? profileUser.getEmail() : "" %>"
                                   class="form-input" placeholder="email@example.com" required>
                        </div>
                        <div>
                            <label style="font-size:13px;font-weight:600;color:#374151;display:block;margin-bottom:6px;">
                                Role
                            </label>
                            <input type="text" value="<%= profileDisplayRole %>"
                                   class="form-input" readonly
                                   style="background:#f3f4f6;color:#6b7280;cursor:not-allowed;">
                        </div>
                        <div>
                            <label style="font-size:13px;font-weight:600;color:#374151;display:block;margin-bottom:6px;">
                                Linked Employee
                            </label>
                            <input type="text" value="<%= profileUser.getEmpName() != null ? profileUser.getEmpName() : "-" %>"
                                   class="form-input" readonly
                                   style="background:#f3f4f6;color:#6b7280;cursor:not-allowed;">
                        </div>
                        <div>
                            <label style="font-size:13px;font-weight:600;color:#374151;display:block;margin-bottom:6px;">
                                Employee Code
                            </label>
                            <input type="text" value="<%= profileUser.getEmpCode() != null ? profileUser.getEmpCode() : "-" %>"
                                   class="form-input" readonly
                                   style="background:#f3f4f6;color:#6b7280;cursor:not-allowed;">
                        </div>
                    </div>
                    <div style="margin-top:20px;display:flex;gap:12px;">
                        <button type="submit" id="profileSaveBtn" class="btn-primary" style="padding:10px 26px;">
                            &#128190; Save Changes
                        </button>
                        <button type="reset" class="btn-outline" style="padding:10px 26px;">
                            Cancel
                        </button>
                    </div>
                </form>
            </div>

            <!-- Recent activity for this user -->
            <div class="card">
                <div style="font-size:15px;font-weight:700;color:#1e293b;margin-bottom:14px;">
                    My Recent Activity
                </div>
                <div class="table-wrap">
                    <table class="data-table">
                        <thead>
                            <tr>
                                <th>Date &amp; Time</th><th>Module</th>
                                <th>Action</th><th>Description</th><th>Status</th>
                            </tr>
                        </thead>
                        <tbody id="myActivityBody">
                            <tr><td colspan="5" style="text-align:center;padding:20px;color:#6b7280;">
                                Loading...</td></tr>
                        </tbody>
                    </table>
                </div>
            </div>

        </div>
    </div>

    <div class="note-box">
        <span class="note-icon">&#9432;</span>
        <div>
            <div class="note-title">Note</div>
            <div class="note-text">Username, role and employee details can only be changed by an Administrator.</div>
        </div>
    </div>

</main>
<script src="assets/js/common.js"></script>
<script>
(function () {
    var ctx = window.location.pathname.split('/').slice(0,-1).join('/');

    /* ── Save profile (only fullName + email editable) ── */
    window.saveProfile = function(e) {
        e.preventDefault();
        var fullName = document.getElementById('profileFullName').value.trim();
        var email    = document.getElementById('profileEmail').value.trim();
        if (!fullName || !email) { showAlert('Full name and email are required.', 'error'); return; }

        var btn = document.getElementById('profileSaveBtn');
        btn.disabled = true; btn.textContent = 'Saving...';

        var params = 'action=edit'
            + '&userId=<%= profileUser.getUserId() %>'
            + '&username=<%= profileUser.getUsername() %>'
            + '&fullName='  + encodeURIComponent(fullName)
            + '&email='     + encodeURIComponent(email)
            + '&role=<%= profileUser.getRole() %>'
            + '&empName=<%= profileUser.getEmpName() != null ? profileUser.getEmpName() : "" %>'
            + '&empCode=<%= profileUser.getEmpCode() != null ? profileUser.getEmpCode() : "" %>'
            + '&status=<%= profileUser.getStatus() %>'
            + '&password=';

        fetch(ctx + '/User', {
            method:'POST',
            headers:{'Content-Type':'application/x-www-form-urlencoded'},
            body: params
        })
        .then(function(r){ return r.json(); })
        .then(function(res){
            if (res.success) {
                showAlert('Profile updated successfully!', 'success');
            } else {
                showAlert(res.message || 'Update failed.', 'error');
            }
            btn.disabled = false; btn.textContent = '\uD83D\uDCBE Save Changes';
        })
        .catch(function(){
            showAlert('Network error. Please try again.', 'error');
            btn.disabled = false; btn.textContent = '\uD83D\uDCBE Save Changes';
        });
    };

    /* ── Load recent activity ── */
    function loadMyActivity() {
        var user = '<%= profileUser.getUsername() %>';
        fetch(ctx + '/ActivityLog?action=list&search=' + encodeURIComponent(user) + '&pageSize=8')
            .then(function(r){ return r.json(); })
            .then(function(d){
                var logs = d.logs || [];
                var tb   = document.getElementById('myActivityBody');
                if (!logs.length) {
                    tb.innerHTML='<tr><td colspan="5" style="text-align:center;padding:20px;color:#6b7280;">No activity yet.</td></tr>';
                    return;
                }
                var MOD={'Employee':'badge-mod-emp','Client':'badge-mod-user','Project':'badge-mod-proj',
                         'Task':'badge-mod-task','User':'badge-mod-user','Login':'badge-mod-login'};
                tb.innerHTML = logs.map(function(l){
                    var dt = l.createdAt ? l.createdAt.split(' ')[0] : '-';
                    var tm = l.createdAt && l.createdAt.split(' ')[1] ? l.createdAt.split(' ')[1].substring(0,8) : '';
                    return '<tr>'+
                        '<td>'+dt+'<br><small style="color:#9ca3af;">'+tm+'</small></td>'+
                        '<td><span class="badge '+(MOD[l.module]||'')+'">'+l.module+'</span></td>'+
                        '<td>'+l.action+'</td>'+
                        '<td>'+l.description+'</td>'+
                        '<td><span class="badge '+(l.status==='Success'?'badge-success':'badge-failed')+'">'+l.status+'</span></td>'+
                    '</tr>';
                }).join('');
            })
            .catch(function(){ /* silent */ });
    }

    function showAlert(msg, type) {
        var el = document.getElementById('profileAlert');
        el.style.display = 'block';
        if (type==='success') {
            el.style.background='#f0fdf4';el.style.borderColor='#86efac';el.style.color='#166534';
        } else {
            el.style.background='#fef2f2';el.style.borderColor='#fca5a5';el.style.color='#991b1b';
        }
        el.textContent = msg;
    }

    document.addEventListener('DOMContentLoaded', loadMyActivity);
}());
</script>
</body>
</html>
