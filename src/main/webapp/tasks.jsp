<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>PTS - Task Management</title>
    <link rel="stylesheet" href="assets/css/common.css">
    <link rel="stylesheet" href="assets/css/pages.css">
    <link rel="stylesheet" href="assets/css/modals.css">
</head>
<body>
<%@ include file="includes/sidebar.jsp" %>
<%@ include file="includes/topbar.jsp" %>
<main class="main-content" id="mainContent">

    <div class="page-header">
        <div class="page-header-left"><h1>Task Management</h1></div>
        <div class="breadcrumb"><a href="dashboard.jsp">Home</a><span>/</span> Tasks</div>
    </div>

    <!-- Stat mini cards (live) -->
    <div class="stat-mini-grid" style="grid-template-columns:repeat(5,1fr);margin-bottom:22px;">
        <div class="stat-mini-card">
            <div class="stat-mini-icon" style="color:#1a56db;">&#128203;</div>
            <div class="stat-mini-number" id="tStatTotal">-</div>
            <div class="stat-mini-label">Total Tasks</div>
        </div>
        <div class="stat-mini-card">
            <div class="stat-mini-icon" style="color:#22c55e;">&#9654;</div>
            <div class="stat-mini-number" id="tStatInProgress">-</div>
            <div class="stat-mini-label">In Progress</div>
        </div>
        <div class="stat-mini-card">
            <div class="stat-mini-icon" style="color:#f59e0b;">&#9646;&#9646;</div>
            <div class="stat-mini-number" id="tStatOnHold">-</div>
            <div class="stat-mini-label">On Hold</div>
        </div>
        <div class="stat-mini-card">
            <div class="stat-mini-icon" style="color:#ef4444;">&#9888;</div>
            <div class="stat-mini-number" id="tStatOverdue">-</div>
            <div class="stat-mini-label">Overdue</div>
        </div>
        <div class="stat-mini-card">
            <div class="stat-mini-icon" style="color:#22c55e;">&#10004;</div>
            <div class="stat-mini-number" id="tStatCompleted">-</div>
            <div class="stat-mini-label">Completed</div>
        </div>
    </div>

    <div class="card">
        <div class="toolbar">
            <div class="spacer"></div>
            <div class="search-box">
                <span class="search-icon">&#128269;</span>
                <input type="text" id="tableSearch" placeholder="Search tasks...">
            </div>
            <button class="btn-outline">&#9874; Filters</button>
            <button class="btn-primary" onclick="PTS.Task.openAdd()">&#43; Add New Task</button>
        </div>

        <div class="table-wrap">
            <table class="data-table">
                <thead>
                    <tr>
                        <th>#</th><th>Task Name</th><th>Project</th><th>Assigned To</th>
                        <th>Priority</th><th>Status</th><th>Start Date</th>
                        <th>Due Date</th><th>Progress</th><th>Actions</th>
                    </tr>
                </thead>
                <tbody id="taskTableBody">
                    <tr><td colspan="10" style="text-align:center;padding:32px;color:#6b7280;">Loading tasks...</td></tr>
                </tbody>
            </table>
        </div>

        <div class="table-footer">
            <span id="taskCountLabel">Loading...</span>
            <div class="pagination" id="taskPagination"></div>
        </div>
    </div>

    <div class="note-box">
        <span class="note-icon">&#9432;</span>
        <div>
            <div class="note-title">Note</div>
            <div class="note-text">You can add new tasks, edit tasks, update status and track progress.</div>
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

    function fmtDate(d) {
        if (!d) return '';
        var m = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
        var p = d.split('-');
        return p.length === 3 ? p[2]+' '+m[parseInt(p[1],10)-1]+' '+p[0] : d;
    }

    function statusBadge(s) {
        var map = {
            'In Progress':'badge-inprogress','On Hold':'badge-onhold',
            'Completed':'badge-completed','Not Started':'badge-notstarted','Overdue':'badge-overdue'
        };
        return '<span class="badge '+(map[s]||'')+'">'+esc(s)+'</span>';
    }

    function priorityBadge(p) {
        var map = { 'High':'badge-high','Medium':'badge-medium','Low':'badge-low' };
        return '<span class="badge '+(map[p]||'')+'">'+esc(p)+'</span>';
    }

    function progressBar(pct) {
        var color = pct >= 100 ? '#22c55e' : pct <= 30 ? '#ef4444' : '#1a56db';
        return '<div style="font-size:11px;color:#374151;margin-bottom:3px;">'+pct+'%</div>' +
               '<div class="progress-wrap"><div class="progress-bar" style="width:'+pct+'%;background:'+color+';"></div></div>';
    }

    function buildRow(t, i) {
        var d = esc(JSON.stringify({
            taskId: t.taskId, name: t.taskName, desc: t.description||'',
            project: t.projectName, assignee: t.assigneeName,
            priority: t.priority, status: t.status,
            startDate: t.startDate, dueDate: t.dueDate, progress: t.progress
        }));
        var dueCls = t.status === 'Overdue' ? ' style="color:#ef4444;font-weight:600;"' : '';
        return '<tr>' +
            '<td>' + (i+1) + '</td>' +
            '<td><strong>' + esc(t.taskName) + '</strong>' +
                (t.description ? '<br><small style="color:#9ca3af;">'+esc(t.description)+'</small>' : '') + '</td>' +
            '<td><a href="#" style="color:#1a56db;font-size:12px;">'+esc(t.projectName)+'</a></td>' +
            '<td><span class="emp-avatar">\uD83D\uDC64</span>'+esc(t.assigneeName)+'</td>' +
            '<td>' + priorityBadge(t.priority) + '</td>' +
            '<td>' + statusBadge(t.status) + '</td>' +
            '<td>' + fmtDate(t.startDate) + '</td>' +
            '<td'+dueCls+'>' + fmtDate(t.dueDate) + '</td>' +
            '<td>' + progressBar(t.progress || 0) + '</td>' +
            '<td>' +
                '<button class="btn-edit" onclick=\'PTS.Task.openEdit('+d+')\'>' + window.PTS_ICONS.edit + '</button> ' +
                '<button class="btn-danger" onclick="PTS.Delete.open(\'Task\',\''+esc(t.taskName)+'\','+t.taskId+',TaskTable.load)">' + window.PTS_ICONS.delete + '</button>' +
            '</td></tr>';
    }

    function updateStats(rows) {
        document.getElementById('tStatTotal').textContent      = rows.length;
        document.getElementById('tStatInProgress').textContent = rows.filter(function(r){ return r.status==='In Progress'; }).length;
        document.getElementById('tStatOnHold').textContent     = rows.filter(function(r){ return r.status==='On Hold'; }).length;
        document.getElementById('tStatOverdue').textContent    = rows.filter(function(r){ return r.status==='Overdue'; }).length;
        document.getElementById('tStatCompleted').textContent  = rows.filter(function(r){ return r.status==='Completed'; }).length;
    }

    function render(rows) {
        _filtered = rows || [];
        var totalPages = Math.ceil(_filtered.length / _pageSize);
        if (_page > totalPages) { _page = Math.max(1, totalPages); }

        var tb = document.getElementById('taskTableBody');
        if (_filtered.length === 0) {
            tb.innerHTML = '<tr><td colspan="10" style="text-align:center;padding:32px;color:#6b7280;">No tasks found.</td></tr>';
            document.getElementById('taskCountLabel').textContent = 'No entries';
            renderPagination();
            return;
        }

        var startIdx = (_page - 1) * _pageSize;
        var endIdx = Math.min(startIdx + _pageSize, _filtered.length);
        var pageRows = _filtered.slice(startIdx, endIdx);

        var html = '';
        pageRows.forEach(function (t, i) { html += buildRow(t, startIdx + i); });
        tb.innerHTML = html;

        document.getElementById('taskCountLabel').textContent =
            'Showing ' + (startIdx + 1) + ' to ' + endIdx + ' of ' + _filtered.length + ' entries';
        renderPagination();
    }

    function goPage(page) {
        _page = page;
        render(_filtered);
    }

    function renderPagination() {
        var pg = document.getElementById('taskPagination');
        if (!pg) return;
        var totalPages = Math.ceil(_filtered.length / _pageSize);
        if (totalPages <= 1) {
            pg.innerHTML = '';
            return;
        }
        var html = '';
        html += '<button class="page-btn' + (_page <= 1 ? ' disabled' : '') + '" onclick="TaskTable.goPage(' + (_page - 1) + ')">Previous</button>';
        
        var start = Math.max(1, _page - 2), end = Math.min(totalPages, _page + 2);
        if (start > 1) {
            html += '<button class="page-btn" onclick="TaskTable.goPage(1)">1</button>';
            if (start > 2) html += '<button class="page-btn dots">...</button>';
        }
        for (var p = start; p <= end; p++) {
            html += '<button class="page-btn' + (p === _page ? ' active' : '') + '" onclick="TaskTable.goPage(' + p + ')">' + p + '</button>';
        }
        if (end < totalPages) {
            if (end < totalPages - 1) html += '<button class="page-btn dots">...</button>';
            html += '<button class="page-btn" onclick="TaskTable.goPage(' + totalPages + ')">' + totalPages + '</button>';
        }
        
        html += '<button class="page-btn' + (_page >= totalPages ? ' disabled' : '') + '" onclick="TaskTable.goPage(' + (_page + 1) + ')">Next</button>';
        pg.innerHTML = html;
    }

    function load() {
        _page = 1;
        document.getElementById('taskTableBody').innerHTML =
            '<tr><td colspan="10" style="text-align:center;padding:32px;color:#6b7280;">Loading...</td></tr>';
        fetch(PTS._ctx + '/Task?action=list')
            .then(function(r){ return r.json(); })
            .then(function(data){
                _all = Array.isArray(data) ? data : [];
                updateStats(_all);
                render(_all);
            })
            .catch(function(e){ console.error(e);
                document.getElementById('taskTableBody').innerHTML =
                    '<tr><td colspan="10" style="text-align:center;color:#ef4444;padding:24px;">Failed to load tasks.</td></tr>'; });
    }

    window.TaskTable = { load: load, goPage: goPage };

    document.addEventListener('DOMContentLoaded', function () {
        PTS.Task.save = function () {
            var isEdit = !!PTS.Task.editData;
            if (!PTS.Validate.form('formTask')) { return; }
            var extra = { action: isEdit ? 'edit' : 'add' };
            if (isEdit && PTS.Task.editData.taskId) { extra.taskId = PTS.Task.editData.taskId; }
            PTS.ajax('Task', 'formTask', extra)
                .then(function(res){
                    if (res.success) { PTS.showToast(isEdit ? 'Task updated!' : 'Task added!', 'success'); PTS.Modal.close('modalTask'); load(); }
                    else { PTS.showToast(res.message || 'Operation failed.', 'danger'); }
                }).catch(function(e){ PTS.showToast('Error: '+e.message,'danger'); });
        };

        var si = document.getElementById('tableSearch');
        if (si) { si.addEventListener('input', function(){
            var q = this.value.toLowerCase().trim();
            _page = 1;
            render(q ? _all.filter(function(t){ return (t.taskName+' '+t.projectName+' '+t.assigneeName+' '+t.status).toLowerCase().indexOf(q)!==-1; }) : _all);
        }); }

        load();
    });
}());
</script>
<%@ include file="includes/modals.jsp" %>
</body>
</html>
