<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>PTS - User Management</title>
    <link rel="stylesheet" href="assets/css/common.css">
    <link rel="stylesheet" href="assets/css/pages.css">
    <link rel="stylesheet" href="assets/css/modals.css">
</head>
<body>
<%@ include file="includes/sidebar.jsp" %>
<%@ include file="includes/topbar.jsp" %>
<main class="main-content" id="mainContent">

    <div class="page-header">
        <div class="page-header-left"><h1>User Management</h1></div>
        <div class="breadcrumb"><a href="dashboard.jsp">Home</a><span>/</span> Users</div>
    </div>

    <div class="card">
        <div class="toolbar">
            <button class="btn-primary" onclick="PTS.User.openAdd()">&#43; Add New User</button>
            <div class="spacer"></div>
            <div class="search-box">
                <span class="search-icon">&#128269;</span>
                <input type="text" id="tableSearch" placeholder="Search by username, name or email...">
            </div>
            <button class="btn-outline">&#9874; Filters</button>
        </div>

        <div class="table-wrap">
            <table class="data-table">
                <thead>
                    <tr>
                        <th>#</th><th>Username</th><th>Full Name</th><th>Email</th>
                        <th>Role</th><th>Employee</th><th>Status</th><th>Actions</th>
                    </tr>
                </thead>
                <tbody id="userTableBody">
                    <tr><td colspan="8" style="text-align:center;padding:32px;color:#6b7280;">Loading users...</td></tr>
                </tbody>
            </table>
        </div>

        <div class="table-footer">
            <span id="userCountLabel">Loading...</span>
            <div class="pagination" id="userPagination"></div>
        </div>
    </div>

    <div class="note-box">
        <span class="note-icon">&#9432;</span>
        <div>
            <div class="note-title">Note</div>
            <div class="note-text">You can create, edit, activate, deactivate or delete users. Deactivated users cannot login.</div>
        </div>
    </div>

</main>
<script src="assets/js/common.js"></script>
<script src="assets/js/modals.js"></script>
<script>
(function () {
    var _all = [];
    var _page = 1;
    var _pageSize = 10;
    var _filtered = [];

    function esc(s) {
        if (!s) return '';
        return String(s).replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;').replace(/"/g,'&quot;');
    }

    function roleBadge(r) {
        var map = {
            'ROLE_ADMIN'   : '<span class="badge badge-admin">ADMIN</span>',
            'ROLE_MANAGER' : '<span class="badge badge-manager">MANAGER</span>',
            'ROLE_EMPLOYEE': '<span class="badge badge-employee">EMPLOYEE</span>'
        };
        return map[r] || '<span class="badge">' + esc(r) + '</span>';
    }

    function statusBadge(s) {
        return s === 'Active'
            ? '<span class="badge badge-active">Active</span>'
            : '<span class="badge badge-inactive">Inactive</span>';
    }

    function buildRow(u, i) {
        var d = esc(JSON.stringify({
            userId: u.userId, username: u.username, name: u.fullName,
            email: u.email, role: u.role, empName: u.empName || '',
            empCode: u.empCode || '', status: u.status
        }));
        return '<tr>' +
            '<td>' + (i+1) + '</td>' +
            '<td>' + esc(u.username) + '</td>' +
            '<td>' + esc(u.fullName) + '</td>' +
            '<td>' + esc(u.email) + '</td>' +
            '<td>' + roleBadge(u.role) + '</td>' +
            '<td><span class="emp-avatar">\uD83D\uDC64</span>' + esc(u.empName || '-') +
                (u.empCode ? '<br><small style="color:#9ca3af;">' + esc(u.empCode) + '</small>' : '') + '</td>' +
            '<td>' + statusBadge(u.status) + '</td>' +
            '<td>' +
                '<button class="btn-edit" onclick=\'PTS.User.openEdit('+d+')\'>' + window.PTS_ICONS.edit + '</button> ' +
                '<button class="btn-danger" onclick="PTS.Delete.open(\'User\',\''+esc(u.username)+'\','+u.userId+',UserTable.load)">' + window.PTS_ICONS.delete + '</button>' +
            '</td></tr>';
    }

    function render(rows) {
        _filtered = rows || [];
        var totalPages = Math.ceil(_filtered.length / _pageSize);
        if (_page > totalPages) { _page = Math.max(1, totalPages); }

        var tb = document.getElementById('userTableBody');
        if (_filtered.length === 0) {
            tb.innerHTML = '<tr><td colspan="8" style="text-align:center;padding:32px;color:#6b7280;">No users found.</td></tr>';
            document.getElementById('userCountLabel').textContent = 'No entries';
            renderPagination();
            return;
        }

        var startIdx = (_page - 1) * _pageSize;
        var endIdx = Math.min(startIdx + _pageSize, _filtered.length);
        var pageRows = _filtered.slice(startIdx, endIdx);

        var html = '';
        pageRows.forEach(function (u, i) { html += buildRow(u, startIdx + i); });
        tb.innerHTML = html;

        document.getElementById('userCountLabel').textContent =
            'Showing ' + (startIdx + 1) + ' to ' + endIdx + ' of ' + _filtered.length + ' entries';
        renderPagination();
    }

    function goPage(page) {
        _page = page;
        render(_filtered);
    }

    function renderPagination() {
        var pg = document.getElementById('userPagination');
        if (!pg) return;
        var totalPages = Math.ceil(_filtered.length / _pageSize);
        if (totalPages <= 1) {
            pg.innerHTML = '';
            return;
        }
        var html = '';
        html += '<button class="page-btn' + (_page <= 1 ? ' disabled' : '') + '" onclick="UserTable.goPage(' + (_page - 1) + ')">Previous</button>';
        
        var start = Math.max(1, _page - 2), end = Math.min(totalPages, _page + 2);
        if (start > 1) {
            html += '<button class="page-btn" onclick="UserTable.goPage(1)">1</button>';
            if (start > 2) html += '<button class="page-btn dots">...</button>';
        }
        for (var p = start; p <= end; p++) {
            html += '<button class="page-btn' + (p === _page ? ' active' : '') + '" onclick="UserTable.goPage(' + p + ')">' + p + '</button>';
        }
        if (end < totalPages) {
            if (end < totalPages - 1) html += '<button class="page-btn dots">...</button>';
            html += '<button class="page-btn" onclick="UserTable.goPage(' + totalPages + ')">' + totalPages + '</button>';
        }
        
        html += '<button class="page-btn' + (_page >= totalPages ? ' disabled' : '') + '" onclick="UserTable.goPage(' + (_page + 1) + ')">Next</button>';
        pg.innerHTML = html;
    }

    function load() {
        _page = 1;
        document.getElementById('userTableBody').innerHTML =
            '<tr><td colspan="8" style="text-align:center;padding:32px;color:#6b7280;">Loading...</td></tr>';
        fetch(PTS._ctx + '/User?action=list')
            .then(function(r){ return r.json(); })
            .then(function(data){ _all = Array.isArray(data) ? data : []; render(_all); })
            .catch(function(e){ console.error(e);
                document.getElementById('userTableBody').innerHTML =
                    '<tr><td colspan="8" style="text-align:center;color:#ef4444;padding:24px;">Failed to load users.</td></tr>'; });
    }

    window.UserTable = { load: load, goPage: goPage };

    document.addEventListener('DOMContentLoaded', function () {
        PTS.User.save = function () {
            var isEdit = !!PTS.User.editData;
            if (!PTS.Validate.form('formUser')) { return; }
            var extra = { action: isEdit ? 'edit' : 'add' };
            if (isEdit && PTS.User.editData.userId) { extra.userId = PTS.User.editData.userId; }
            PTS.ajax('User', 'formUser', extra)
                .then(function(res){
                    if (res.success) { PTS.showToast(isEdit ? 'User updated!' : 'User added!', 'success'); PTS.Modal.close('modalUser'); load(); }
                    else { PTS.showToast(res.message || 'Operation failed.', 'danger'); }
                }).catch(function(e){ PTS.showToast('Error: '+e.message,'danger'); });
        };

        var si = document.getElementById('tableSearch');
        if (si) { si.addEventListener('input', function(){
            var q = this.value.toLowerCase().trim();
            _page = 1;
            render(q ? _all.filter(function(u){ return (u.username+' '+u.fullName+' '+u.email+' '+u.role).toLowerCase().indexOf(q)!==-1; }) : _all);
        }); }

        load();
    });
}());
</script>
<%@ include file="includes/modals.jsp" %>
</body>
</html>
