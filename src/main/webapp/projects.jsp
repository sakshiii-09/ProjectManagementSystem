<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>PTS - Project Management</title>
    <link rel="stylesheet" href="assets/css/common.css">
    <link rel="stylesheet" href="assets/css/pages.css">
    <link rel="stylesheet" href="assets/css/modals.css">
</head>
<body>
<%@ include file="includes/sidebar.jsp" %>
<%@ include file="includes/topbar.jsp" %>
<main class="main-content" id="mainContent">

    <div class="page-header">
        <div class="page-header-left"><h1>Project Management</h1></div>
        <div class="breadcrumb"><a href="dashboard.jsp">Home</a><span>/</span> Projects</div>
    </div>

    <!-- Stat mini cards (live) -->
    <div class="stat-mini-grid" style="grid-template-columns:repeat(4,1fr);">
        <div class="stat-mini-card">
            <div class="stat-mini-icon" style="color:#1a56db;">&#128193;</div>
            <div class="stat-mini-number" id="statTotal">-</div>
            <div class="stat-mini-label">Total Projects</div>
        </div>
        <div class="stat-mini-card">
            <div class="stat-mini-icon" style="color:#22c55e;">&#9654;</div>
            <div class="stat-mini-number" id="statInProgress">-</div>
            <div class="stat-mini-label">In Progress</div>
        </div>
        <div class="stat-mini-card">
            <div class="stat-mini-icon" style="color:#f59e0b;">&#9646;&#9646;</div>
            <div class="stat-mini-number" id="statOnHold">-</div>
            <div class="stat-mini-label">On Hold</div>
        </div>
        <div class="stat-mini-card">
            <div class="stat-mini-icon" style="color:#8b5cf6;">&#10003;</div>
            <div class="stat-mini-number" id="statCompleted">-</div>
            <div class="stat-mini-label">Completed</div>
        </div>
    </div>

    <div class="card">
        <div class="toolbar">
            <button class="btn-primary" onclick="PTS.Project.openAdd()">&#43; Add New Project</button>
            <div class="spacer"></div>
            <div class="search-box">
                <span class="search-icon">&#128269;</span>
                <input type="text" id="tableSearch" placeholder="Search projects...">
            </div>
            <button class="btn-outline">&#9874; Filters</button>
        </div>

        <div class="table-wrap">
            <table class="data-table">
                <thead>
                    <tr>
                        <th>#</th><th>Project Name</th><th>Client</th><th>Project Manager</th>
                        <th>Start Date</th><th>End Date</th><th>Budget</th>
                        <th>Status</th><th>Priority</th><th>Actions</th>
                    </tr>
                </thead>
                <tbody id="projTableBody">
                    <tr><td colspan="10" style="text-align:center;padding:32px;color:#6b7280;">Loading projects...</td></tr>
                </tbody>
            </table>
        </div>

        <div class="table-footer">
            <span id="projCountLabel">Loading...</span>
            <div class="pagination" id="projPagination"></div>
        </div>
    </div>

    <div class="note-box">
        <span class="note-icon">&#9432;</span>
        <div>
            <div class="note-title">Note</div>
            <div class="note-text">You can add new projects, edit project details, assign managers and team members.</div>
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

    function fmtBudget(b) {
        if (!b && b !== 0) return '-';
        return '\u20B9 ' + Number(b).toLocaleString('en-IN');
    }

    function statusBadge(s) {
        var map = { 'In Progress':'badge-inprogress','On Hold':'badge-onhold','Completed':'badge-completed','Not Started':'badge-notstarted' };
        return '<span class="badge ' + (map[s]||'') + '">' + esc(s) + '</span>';
    }

    function priorityBadge(p) {
        var map = { 'High':'badge-high','Medium':'badge-medium','Low':'badge-low' };
        return '<span class="badge ' + (map[p]||'') + '">' + esc(p) + '</span>';
    }

    function buildRow(p, i) {
        var d = esc(JSON.stringify({
            projectId: p.projectId, name: p.projectName, desc: p.description||'',
            client: p.clientName, manager: p.managerName,
            startDate: p.startDate, endDate: p.endDate,
            budget: p.budget, status: p.status, priority: p.priority
        }));
        return '<tr>' +
            '<td>' + (i+1) + '</td>' +
            '<td><strong>' + esc(p.projectName) + '</strong>' +
                (p.description ? '<br><small style="color:#9ca3af;">' + esc(p.description) + '</small>' : '') + '</td>' +
            '<td>' + esc(p.clientName) + '</td>' +
            '<td><span class="emp-avatar">\uD83D\uDC64</span>' + esc(p.managerName) + '</td>' +
            '<td>' + fmtDate(p.startDate) + '</td>' +
            '<td>' + fmtDate(p.endDate) + '</td>' +
            '<td>' + fmtBudget(p.budget) + '</td>' +
            '<td>' + statusBadge(p.status) + '</td>' +
            '<td>' + priorityBadge(p.priority) + '</td>' +
            '<td>' +
                '<button class="btn-edit" onclick=\'PTS.Project.openEdit('+d+')\'>' + window.PTS_ICONS.edit + '</button> ' +
                '<button class="btn-danger" onclick="PTS.Delete.open(\'Project\',\''+esc(p.projectName)+'\','+p.projectId+',ProjTable.load)">' + window.PTS_ICONS.delete + '</button>' +
            '</td></tr>';
    }

    function updateStats(rows) {
        document.getElementById('statTotal').textContent      = rows.length;
        document.getElementById('statInProgress').textContent = rows.filter(function(r){ return r.status==='In Progress'; }).length;
        document.getElementById('statOnHold').textContent     = rows.filter(function(r){ return r.status==='On Hold'; }).length;
        document.getElementById('statCompleted').textContent  = rows.filter(function(r){ return r.status==='Completed'; }).length;
    }

    function render(rows) {
        _filtered = rows || [];
        var totalPages = Math.ceil(_filtered.length / _pageSize);
        if (_page > totalPages) { _page = Math.max(1, totalPages); }

        var tb = document.getElementById('projTableBody');
        if (_filtered.length === 0) {
            tb.innerHTML = '<tr><td colspan="10" style="text-align:center;padding:32px;color:#6b7280;">No projects found.</td></tr>';
            document.getElementById('projCountLabel').textContent = 'No entries';
            renderPagination();
            return;
        }

        var startIdx = (_page - 1) * _pageSize;
        var endIdx = Math.min(startIdx + _pageSize, _filtered.length);
        var pageRows = _filtered.slice(startIdx, endIdx);

        var html = '';
        pageRows.forEach(function (p, i) { html += buildRow(p, startIdx + i); });
        tb.innerHTML = html;

        document.getElementById('projCountLabel').textContent =
            'Showing ' + (startIdx + 1) + ' to ' + endIdx + ' of ' + _filtered.length + ' entries';
        renderPagination();
    }

    function goPage(page) {
        _page = page;
        render(_filtered);
    }

    function renderPagination() {
        var pg = document.getElementById('projPagination');
        if (!pg) return;
        var totalPages = Math.ceil(_filtered.length / _pageSize);
        if (totalPages <= 1) {
            pg.innerHTML = '';
            return;
        }
        var html = '';
        html += '<button class="page-btn' + (_page <= 1 ? ' disabled' : '') + '" onclick="ProjTable.goPage(' + (_page - 1) + ')">Previous</button>';
        
        var start = Math.max(1, _page - 2), end = Math.min(totalPages, _page + 2);
        if (start > 1) {
            html += '<button class="page-btn" onclick="ProjTable.goPage(1)">1</button>';
            if (start > 2) html += '<button class="page-btn dots">...</button>';
        }
        for (var p = start; p <= end; p++) {
            html += '<button class="page-btn' + (p === _page ? ' active' : '') + '" onclick="ProjTable.goPage(' + p + ')">' + p + '</button>';
        }
        if (end < totalPages) {
            if (end < totalPages - 1) html += '<button class="page-btn dots">...</button>';
            html += '<button class="page-btn" onclick="ProjTable.goPage(' + totalPages + ')">' + totalPages + '</button>';
        }
        
        html += '<button class="page-btn' + (_page >= totalPages ? ' disabled' : '') + '" onclick="ProjTable.goPage(' + (_page + 1) + ')">Next</button>';
        pg.innerHTML = html;
    }

    function load() {
        _page = 1;
        document.getElementById('projTableBody').innerHTML =
            '<tr><td colspan="10" style="text-align:center;padding:32px;color:#6b7280;">Loading...</td></tr>';
        fetch(PTS._ctx + '/Project?action=list')
            .then(function(r){ return r.json(); })
            .then(function(data){
                _all = Array.isArray(data) ? data : [];
                updateStats(_all);
                render(_all);
            })
            .catch(function(e){ console.error(e);
                document.getElementById('projTableBody').innerHTML =
                    '<tr><td colspan="10" style="text-align:center;color:#ef4444;padding:24px;">Failed to load projects.</td></tr>'; });
    }

    window.ProjTable = { load: load, goPage: goPage };

    document.addEventListener('DOMContentLoaded', function () {
        PTS.Project.save = function () {
            var isEdit = !!PTS.Project.editData;
            if (!PTS.Validate.form('formProject')) { return; }
            var extra = { action: isEdit ? 'edit' : 'add' };
            if (isEdit && PTS.Project.editData.projectId) { extra.projectId = PTS.Project.editData.projectId; }
            PTS.ajax('Project', 'formProject', extra)
                .then(function(res){
                    if (res.success) { PTS.showToast(isEdit ? 'Project updated!' : 'Project added!', 'success'); PTS.Modal.close('modalProject'); load(); }
                    else { PTS.showToast(res.message || 'Operation failed.', 'danger'); }
                }).catch(function(e){ PTS.showToast('Error: '+e.message,'danger'); });
        };

        var si = document.getElementById('tableSearch');
        if (si) { si.addEventListener('input', function(){
            var q = this.value.toLowerCase().trim();
            _page = 1;
            render(q ? _all.filter(function(p){ return (p.projectName+' '+p.clientName+' '+p.managerName+' '+p.status).toLowerCase().indexOf(q)!==-1; }) : _all);
        }); }

        load();
    });
}());
</script>
<%@ include file="includes/modals.jsp" %>
</body>
</html>
