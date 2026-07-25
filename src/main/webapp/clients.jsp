<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>PTS - Client Management</title>
    <link rel="stylesheet" href="assets/css/common.css">
    <link rel="stylesheet" href="assets/css/pages.css">
    <link rel="stylesheet" href="assets/css/modals.css">
</head>
<body>
<%@ include file="includes/sidebar.jsp" %>
<%@ include file="includes/topbar.jsp" %>
<main class="main-content" id="mainContent">

    <div class="page-header">
        <div class="page-header-left"><h1>Client Management</h1></div>
        <div class="breadcrumb"><a href="dashboard.jsp">Home</a><span>/</span> Clients</div>
    </div>

    <div class="card">
        <div class="toolbar">
            <button class="btn-primary" onclick="PTS.Client.openAdd()">&#43; Add New Client</button>
            <div class="spacer"></div>
            <div class="search-box">
                <span class="search-icon">&#128269;</span>
                <input type="text" id="tableSearch" placeholder="Search by client name, email or phone...">
            </div>
            <button class="btn-outline">&#9874; Filters</button>
        </div>

        <div class="table-wrap">
            <table class="data-table">
                <thead>
                    <tr>
                        <th>#</th><th>Client Name</th><th>Company</th><th>Contact Person</th>
                        <th>Email</th><th>Phone</th><th>Country</th><th>Status</th><th>Actions</th>
                    </tr>
                </thead>
                <tbody id="clientTableBody">
                    <tr><td colspan="9" style="text-align:center;padding:32px;color:#6b7280;">Loading clients...</td></tr>
                </tbody>
            </table>
        </div>

        <div class="table-footer">
            <span id="clientCountLabel">Loading...</span>
            <div class="pagination" id="clientPagination"></div>
        </div>
    </div>

    <div class="note-box">
        <span class="note-icon">&#9432;</span>
        <div>
            <div class="note-title">Note</div>
            <div class="note-text">You can add new clients, edit client details, activate or deactivate clients.</div>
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

    var BG_COLORS = ['#dbeafe','#f0ebff','#dcfce7','#fef9c3','#e0f2fe','#fff7ed','#fee2e2','#f0fdf4'];
    var FG_COLORS = ['#1d4ed8','#6d28d9','#15803d','#a16207','#0369a1','#c2410c','#b91c1c','#166534'];

    function esc(s) {
        if (!s) return '';
        return String(s).replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;').replace(/"/g,'&quot;');
    }

    function initials(name) {
        if (!name) return '??';
        var w = name.trim().split(/\s+/);
        return (w[0][0] + (w[1] ? w[1][0] : '')).toUpperCase();
    }

    function statusBadge(s) {
        return s === 'Active'
            ? '<span class="badge badge-active">Active</span>'
            : '<span class="badge badge-inactive">Inactive</span>';
    }

    function buildRow(c, i) {
        var bg = BG_COLORS[i % BG_COLORS.length];
        var fg = FG_COLORS[i % FG_COLORS.length];
        var d = esc(JSON.stringify({
            clientId: c.clientId, name: c.clientName, company: c.companyName,
            contact: c.contactPerson, email: c.email, phone: c.phone,
            country: c.country, address: c.address || '', status: c.status
        }));
        return '<tr>' +
            '<td>' + (i+1) + '</td>' +
            '<td><span class="client-avatar" style="background:'+bg+';color:'+fg+';">' + initials(c.clientName) + '</span>' + esc(c.clientName) + '</td>' +
            '<td>' + esc(c.companyName) + '</td>' +
            '<td>' + esc(c.contactPerson) + '</td>' +
            '<td>' + esc(c.email) + '</td>' +
            '<td>' + esc(c.phone) + '</td>' +
            '<td>' + esc(c.country) + '</td>' +
            '<td>' + statusBadge(c.status) + '</td>' +
            '<td>' +
                '<button class="btn-edit" onclick=\'PTS.Client.openEdit('+d+')\'>' + window.PTS_ICONS.edit + '</button> ' +
                '<button class="btn-danger" onclick="PTS.Delete.open(\'Client\',\''+esc(c.clientName)+'\','+c.clientId+',ClientTable.load)">' + window.PTS_ICONS.delete + '</button>' +
            '</td></tr>';
    }

    function render(rows) {
        _filtered = rows || [];
        var totalPages = Math.ceil(_filtered.length / _pageSize);
        if (_page > totalPages) { _page = Math.max(1, totalPages); }

        var tb = document.getElementById('clientTableBody');
        if (_filtered.length === 0) {
            tb.innerHTML = '<tr><td colspan="9" style="text-align:center;padding:32px;color:#6b7280;">No clients found.</td></tr>';
            document.getElementById('clientCountLabel').textContent = 'No entries';
            renderPagination();
            return;
        }

        var startIdx = (_page - 1) * _pageSize;
        var endIdx = Math.min(startIdx + _pageSize, _filtered.length);
        var pageRows = _filtered.slice(startIdx, endIdx);

        var html = '';
        pageRows.forEach(function (c, i) { html += buildRow(c, startIdx + i); });
        tb.innerHTML = html;

        document.getElementById('clientCountLabel').textContent =
            'Showing ' + (startIdx + 1) + ' to ' + endIdx + ' of ' + _filtered.length + ' entries';
        renderPagination();
    }

    function goPage(page) {
        _page = page;
        render(_filtered);
    }

    function renderPagination() {
        var pg = document.getElementById('clientPagination');
        if (!pg) return;
        var totalPages = Math.ceil(_filtered.length / _pageSize);
        if (totalPages <= 1) {
            pg.innerHTML = '';
            return;
        }
        var html = '';
        html += '<button class="page-btn' + (_page <= 1 ? ' disabled' : '') + '" onclick="ClientTable.goPage(' + (_page - 1) + ')">Previous</button>';
        
        var start = Math.max(1, _page - 2), end = Math.min(totalPages, _page + 2);
        if (start > 1) {
            html += '<button class="page-btn" onclick="ClientTable.goPage(1)">1</button>';
            if (start > 2) html += '<button class="page-btn dots">...</button>';
        }
        for (var p = start; p <= end; p++) {
            html += '<button class="page-btn' + (p === _page ? ' active' : '') + '" onclick="ClientTable.goPage(' + p + ')">' + p + '</button>';
        }
        if (end < totalPages) {
            if (end < totalPages - 1) html += '<button class="page-btn dots">...</button>';
            html += '<button class="page-btn" onclick="ClientTable.goPage(' + totalPages + ')">' + totalPages + '</button>';
        }
        
        html += '<button class="page-btn' + (_page >= totalPages ? ' disabled' : '') + '" onclick="ClientTable.goPage(' + (_page + 1) + ')">Next</button>';
        pg.innerHTML = html;
    }

    function load() {
        _page = 1;
        document.getElementById('clientTableBody').innerHTML =
            '<tr><td colspan="9" style="text-align:center;padding:32px;color:#6b7280;">Loading...</td></tr>';
        fetch(PTS._ctx + '/Client?action=list')
            .then(function(r){ return r.json(); })
            .then(function(data){ _all = Array.isArray(data) ? data : []; render(_all); })
            .catch(function(e){ console.error(e);
                document.getElementById('clientTableBody').innerHTML =
                    '<tr><td colspan="9" style="text-align:center;color:#ef4444;padding:24px;">Failed to load clients.</td></tr>'; });
    }

    window.ClientTable = { load: load, goPage: goPage };

    document.addEventListener('DOMContentLoaded', function () {
        PTS.Client.save = function () {
            var isEdit = !!PTS.Client.editData;
            if (!PTS.Validate.form('formClient')) { return; }
            var extra = { action: isEdit ? 'edit' : 'add' };
            if (isEdit && PTS.Client.editData.clientId) { extra.clientId = PTS.Client.editData.clientId; }
            PTS.ajax('Client', 'formClient', extra)
                .then(function(res){
                    if (res.success) { PTS.showToast(isEdit ? 'Client updated!' : 'Client added!', 'success'); PTS.Modal.close('modalClient'); load(); }
                    else { PTS.showToast(res.message || 'Operation failed.', 'danger'); }
                }).catch(function(e){ PTS.showToast('Error: '+e.message,'danger'); });
        };

        var si = document.getElementById('tableSearch');
        if (si) { si.addEventListener('input', function(){
            var q = this.value.toLowerCase().trim();
            _page = 1;
            render(q ? _all.filter(function(c){ return (c.clientName+' '+c.email+' '+c.phone+' '+c.country).toLowerCase().indexOf(q)!==-1; }) : _all);
        }); }

        load();
    });
}());
</script>
<%@ include file="includes/modals.jsp" %>
</body>
</html>
