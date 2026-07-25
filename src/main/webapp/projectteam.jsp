<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>PTS - Project Team</title>
    <link rel="stylesheet" href="assets/css/common.css">
    <link rel="stylesheet" href="assets/css/pages.css">
</head>
<body>
<%@ include file="includes/sidebar.jsp" %>
<%@ include file="includes/topbar.jsp" %>
<main class="main-content" id="mainContent">

    <div class="page-header">
        <div class="page-header-left">
            <h1>Project Team</h1>
            <p>Manage team members assigned to projects.</p>
        </div>
        <div class="breadcrumb">
            <a href="dashboard.jsp">Home</a><span>/</span>
            <a href="projects.jsp">Projects</a><span>/</span> Project Team
        </div>
    </div>

    <!-- Project selector -->
    <div class="card" style="margin-bottom:18px;">
        <div style="display:flex;align-items:center;gap:14px;flex-wrap:wrap;">
            <label style="font-size:13px;font-weight:600;color:#374151;">Select Project:</label>
            <select id="projectSelect" class="filter-select" style="min-width:260px;"
                    onchange="TeamManager.loadProject(this.value)">
                <option value="">-- Select a Project --</option>
            </select>
            <div id="projInfoBadge" style="display:none;">
                <span id="projStatusBadge" class="badge"></span>
            </div>
        </div>
    </div>

    <!-- Project Info + Stats -->
    <div id="projInfoCard" class="card" style="display:none;margin-bottom:18px;">
        <div style="display:flex;align-items:center;gap:24px;flex-wrap:wrap;">
            <div style="width:70px;height:60px;background:#e8f0fe;border-radius:10px;
                 display:flex;align-items:center;justify-content:center;font-size:28px;flex-shrink:0;">&#128196;</div>
            <div style="flex:1;min-width:180px;">
                <div style="display:flex;align-items:center;gap:10px;margin-bottom:6px;">
                    <h2 id="projInfoName" style="font-size:17px;font-weight:700;color:#1e293b;"></h2>
                    <span id="projInfoStatus" class="badge"></span>
                </div>
                <div style="font-size:13px;color:#374151;line-height:1.8;">
                    <span style="color:#6b7280;">Client:</span> <span id="projInfoClient"></span> &nbsp;|&nbsp;
                    <span style="color:#6b7280;">Manager:</span> <span id="projInfoManager"></span>
                </div>
            </div>
            <div style="display:flex;gap:12px;flex-wrap:wrap;">
                <div style="text-align:center;background:#f0f4ff;border-radius:10px;padding:12px 18px;">
                    <div id="statMembers" style="font-size:22px;font-weight:700;color:#1a56db;">0</div>
                    <div style="font-size:11px;color:#6b7280;margin-top:2px;">&#128101; Members</div>
                </div>
                <div style="text-align:center;background:#f0fdf4;border-radius:10px;padding:12px 18px;">
                    <div id="statActive" style="font-size:22px;font-weight:700;color:#16a34a;">0</div>
                    <div style="font-size:11px;color:#6b7280;margin-top:2px;">&#10003; Active</div>
                </div>
            </div>
        </div>
    </div>

    <div id="teamContent" class="team-layout" style="display:none;">

        <!-- Members Table -->
        <div class="card">
            <div style="display:flex;align-items:center;justify-content:space-between;margin-bottom:16px;">
                <div style="font-size:15px;font-weight:700;color:#1e293b;">
                    Team Members (<span id="memberCount">0</span>)
                </div>
                <div class="search-box" style="max-width:200px;">
                    <span class="search-icon">&#128269;</span>
                    <input type="text" id="memberSearch" placeholder="Search member...">
                </div>
            </div>

            <div class="table-wrap">
                <table class="data-table">
                    <thead>
                        <tr>
                            <th>#</th><th>Employee</th><th>Designation</th>
                            <th>Department</th><th>Role in Project</th><th>Status</th><th>Action</th>
                        </tr>
                    </thead>
                    <tbody id="memberTableBody">
                        <tr><td colspan="7" style="text-align:center;padding:28px;color:#6b7280;">
                            Select a project to view team members.</td></tr>
                    </tbody>
                </table>
            </div>
        </div>

        <!-- Add Member Panel -->
        <div style="display:flex;flex-direction:column;gap:16px;">
            <div class="card">
                <div style="font-size:15px;font-weight:700;color:#1e293b;margin-bottom:16px;">Add Team Member</div>

                <div id="addMemberAlert" style="display:none;padding:10px 14px;border-radius:8px;
                     font-size:13px;margin-bottom:14px;border:1px solid transparent;"></div>

                <div style="margin-bottom:14px;">
                    <label style="font-size:13px;font-weight:600;color:#374151;display:block;margin-bottom:6px;">
                        Select Employee <span style="color:#ef4444;">*</span>
                    </label>
                    <select id="addEmpSelect" class="filter-select" style="width:100%;padding:10px 12px;">
                        <option value="">-- Select Employee --</option>
                    </select>
                </div>
                <div style="margin-bottom:18px;">
                    <label style="font-size:13px;font-weight:600;color:#374151;display:block;margin-bottom:6px;">
                        Role in Project <span style="color:#ef4444;">*</span>
                    </label>
                    <select id="addRoleSelect" class="filter-select" style="width:100%;padding:10px 12px;">
                        <option value="">-- Select Role --</option>
                        <option>Project Manager</option>
                        <option>Team Lead</option>
                        <option>Developer</option>
                        <option>Designer</option>
                        <option>Tester</option>
                        <option>DevOps</option>
                        <option>Analyst</option>
                    </select>
                </div>
                <button class="btn-primary" style="width:100%;justify-content:center;"
                        onclick="TeamManager.addMember()">&#43; Add to Project</button>
            </div>

            <div class="card">
                <div style="font-size:14px;font-weight:700;color:#1e293b;margin-bottom:12px;">Project Roles</div>
                <ul style="font-size:12.5px;color:#374151;line-height:2.2;padding-left:16px;">
                    <li><strong>Project Manager</strong> — Overall delivery</li>
                    <li><strong>Team Lead</strong>      — Module planning</li>
                    <li><strong>Developer</strong>      — Development & coding</li>
                    <li><strong>Designer</strong>       — UI/UX design</li>
                    <li><strong>Tester</strong>         — QA & testing</li>
                    <li><strong>DevOps</strong>         — Deployment & infra</li>
                    <li><strong>Analyst</strong>        — Requirements & analysis</li>
                </ul>
            </div>
        </div>

    </div>

    <div class="note-box">
        <span class="note-icon">&#9432;</span>
        <div>
            <div class="note-title">Note</div>
            <div class="note-text">Select a project to manage its team. You can add or remove members at any time.</div>
        </div>
    </div>

</main>
<script src="assets/js/common.js"></script>
<script>
(function () {
    var ctx         = window.location.pathname.split('/').slice(0,-1).join('/');
    var _projects   = [];
    var _employees  = [];
    var _members    = [];
    var _projectId  = null;

    function esc(s){ return s ? String(s).replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;') : ''; }

    var ROLE_BADGE = {
        'Project Manager':'badge-pm','Team Lead':'badge-teamlead',
        'Developer':'badge-developer','Designer':'badge-designer',
        'Tester':'badge-tester','DevOps':'badge-devops','Analyst':'badge-analyst'
    };
    var STATUS_BADGE = { 'Active':'badge-active','Inactive':'badge-inactive','On Leave':'badge-onleave' };

    /* ── Load project dropdown ────────────────── */
    function loadProjects() {
        fetch(ctx + '/Project?action=list')
            .then(function(r){ return r.json(); })
            .then(function(data){
                _projects = Array.isArray(data) ? data : [];
                var sel = document.getElementById('projectSelect');
                _projects.forEach(function(p){
                    var opt = document.createElement('option');
                    opt.value       = p.projectId;
                    opt.textContent = p.projectName;
                    sel.appendChild(opt);
                });
            });
    }

    /* ── Load employees for add-member dropdown ─ */
    function loadEmployees() {
        fetch(ctx + '/Employee?action=list')
            .then(function(r){ return r.json(); })
            .then(function(data){
                _employees = Array.isArray(data) ? data : [];
                var sel = document.getElementById('addEmpSelect');
                sel.innerHTML = '<option value="">-- Select Employee --</option>';
                _employees.forEach(function(e){
                    var opt = document.createElement('option');
                    opt.value       = e.empId;
                    opt.textContent = e.empName + ' (' + e.empCode + ')';
                    sel.appendChild(opt);
                });
            });
    }

    /* ── Load project info card ──────────────── */
    function showProjectInfo(pid) {
        var p = _projects.find(function(x){ return String(x.projectId) === String(pid); });
        if (!p) return;
        var statusMap = {'In Progress':'badge-inprogress','On Hold':'badge-onhold',
                         'Completed':'badge-completed','Not Started':'badge-notstarted'};
        document.getElementById('projInfoName').textContent    = p.projectName;
        document.getElementById('projInfoClient').textContent  = p.clientName;
        document.getElementById('projInfoManager').textContent = p.managerName;
        var sb = document.getElementById('projInfoStatus');
        sb.textContent = p.status;
        sb.className   = 'badge ' + (statusMap[p.status] || '');
        document.getElementById('projInfoCard').style.display = '';
        document.getElementById('teamContent').style.display  = '';
    }

    /* ── Render members table ─────────────────── */
    function renderMembers(members) {
        _members = members;
        var active = members.filter(function(m){ return m.status === 'Active'; }).length;
        document.getElementById('statMembers').textContent = members.length;
        document.getElementById('statActive').textContent  = active;
        document.getElementById('memberCount').textContent = members.length;

        var tbody = document.getElementById('memberTableBody');
        if (!members.length) {
            tbody.innerHTML = '<tr><td colspan="7" style="text-align:center;padding:28px;color:#6b7280;">No members in this project yet.</td></tr>';
            return;
        }
        tbody.innerHTML = members.map(function(m, i){
            return '<tr>' +
                '<td>'+(i+1)+'</td>'+
                '<td><span class="emp-avatar">\uD83D\uDC64</span>'+esc(m.empName)+'</td>'+
                '<td>'+esc(m.designation)+'</td>'+
                '<td>'+esc(m.department)+'</td>'+
                '<td><span class="badge '+(ROLE_BADGE[m.role]||'')+'">'+esc(m.role)+'</span></td>'+
                '<td><span class="badge '+(STATUS_BADGE[m.status]||'')+'">'+esc(m.status)+'</span></td>'+
                '<td><button class="btn-danger" onclick="TeamManager.removeMember('+m.teamId+')">' + window.PTS_ICONS.delete + '</button></td>'+
            '</tr>';
        }).join('');
    }

    /* ── Load team for selected project ───────── */
    function loadProject(pid) {
        _projectId = pid;
        if (!pid) return;
        showProjectInfo(pid);
        document.getElementById('memberTableBody').innerHTML =
            '<tr><td colspan="7" style="text-align:center;padding:24px;color:#6b7280;">Loading...</td></tr>';

        fetch(ctx + '/ProjectTeam?action=list&projectId=' + pid)
            .then(function(r){ return r.json(); })
            .then(function(data){ renderMembers(Array.isArray(data) ? data : []); })
            .catch(function(){ renderMembers([]); });
    }

    /* ── Add member ───────────────────────────── */
    function addMember() {
        var empId = document.getElementById('addEmpSelect').value;
        var role  = document.getElementById('addRoleSelect').value;
        var alert = document.getElementById('addMemberAlert');

        if (!_projectId) { showAddAlert('Please select a project first.', 'error'); return; }
        if (!empId)       { showAddAlert('Please select an employee.', 'error'); return; }
        if (!role)        { showAddAlert('Please select a role.', 'error'); return; }

        var params = 'action=add&projectId='+_projectId+'&empId='+empId+'&role='+encodeURIComponent(role);
        fetch(ctx + '/ProjectTeam', {
            method:'POST', headers:{'Content-Type':'application/x-www-form-urlencoded'}, body:params
        })
        .then(function(r){ return r.json(); })
        .then(function(res){
            if (res.success) {
                showAddAlert('Member added successfully!', 'success');
                document.getElementById('addEmpSelect').value = '';
                document.getElementById('addRoleSelect').value = '';
                loadProject(_projectId);
            } else {
                showAddAlert(res.message || 'Failed to add member.', 'error');
            }
        })
        .catch(function(){ showAddAlert('Network error.', 'error'); });
    }

    /* ── Remove member ────────────────────────── */
    function removeMember(teamId) {
        if (!confirm('Remove this member from the project?')) return;
        var params = 'action=remove&teamId=' + teamId;
        fetch(ctx + '/ProjectTeam', {
            method:'POST', headers:{'Content-Type':'application/x-www-form-urlencoded'}, body:params
        })
        .then(function(r){ return r.json(); })
        .then(function(res){
            if (res.success) { loadProject(_projectId); }
            else { alert(res.message || 'Remove failed.'); }
        });
    }

    function showAddAlert(msg, type) {
        var el = document.getElementById('addMemberAlert');
        el.style.display = 'block';
        if (type === 'success') {
            el.style.background='#f0fdf4';el.style.borderColor='#86efac';el.style.color='#166534';
        } else {
            el.style.background='#fef2f2';el.style.borderColor='#fca5a5';el.style.color='#991b1b';
        }
        el.textContent = msg;
        setTimeout(function(){ el.style.display='none'; }, 3000);
    }

    /* ── Member search ────────────────────────── */
    document.getElementById('memberSearch').addEventListener('input', function(){
        var q = this.value.toLowerCase().trim();
        if (!q) { renderMembers(_members); return; }
        renderMembers(_members.filter(function(m){
            return (m.empName+' '+m.department+' '+m.role).toLowerCase().indexOf(q) !== -1;
        }));
    });

    /* ── Expose globally ──────────────────────── */
    window.TeamManager = { loadProject: loadProject, addMember: addMember, removeMember: removeMember };

    /* ── Init ────────────────────────────────── */
    document.addEventListener('DOMContentLoaded', function(){
        loadProjects();
        loadEmployees();
    });
}());
</script>
</body>
</html>
