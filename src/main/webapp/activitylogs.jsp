<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>PTS - Activity Logs</title>
    <link rel="stylesheet" href="assets/css/common.css">
    <link rel="stylesheet" href="assets/css/pages.css">
</head>
<body>
<%@ include file="includes/sidebar.jsp" %>
<%@ include file="includes/topbar.jsp" %>
<main class="main-content" id="mainContent">

    <div class="page-header">
        <div class="page-header-left">
            <h1>Activity Logs</h1>
            <p>Track all important activities and actions performed in the system.</p>
        </div>
        <div class="breadcrumb"><a href="dashboard.jsp">Home</a><span>/</span> Activity Logs</div>
    </div>

    <!-- Filters -->
    <div class="card" style="margin-bottom:18px;">
        <div style="display:flex;gap:12px;flex-wrap:wrap;align-items:flex-end;">
            <div>
                <label style="font-size:11.5px;color:#6b7280;display:block;margin-bottom:4px;">Module</label>
                <select id="filterModule" class="filter-select">
                    <option value="">All Modules</option>
                    <option>Employee</option><option>Client</option>
                    <option>Project</option><option>Task</option>
                    <option>User</option><option>Login</option><option>System</option>
                </select>
            </div>
            <div>
                <label style="font-size:11.5px;color:#6b7280;display:block;margin-bottom:4px;">Action</label>
                <select id="filterAction" class="filter-select">
                    <option value="">All Actions</option>
                    <option>Created</option><option>Updated</option>
                    <option>Deleted</option><option>Login</option><option>Logout</option>
                </select>
            </div>
            <div>
                <label style="font-size:11.5px;color:#6b7280;display:block;margin-bottom:4px;">Status</label>
                <select id="filterStatus" class="filter-select">
                    <option value="">All Status</option>
                    <option>Success</option><option>Failed</option>
                </select>
            </div>
            <div>
                <label style="font-size:11.5px;color:#6b7280;display:block;margin-bottom:4px;">Search</label>
                <div class="search-box" style="max-width:220px;">
                    <span class="search-icon">&#128269;</span>
                    <input type="text" id="filterSearch" placeholder="Search logs...">
                </div>
            </div>
            <div>
                <label style="font-size:11.5px;color:#6b7280;display:block;margin-bottom:4px;">Per page</label>
                <select id="filterPageSize" class="filter-select">
                    <option value="10">10</option>
                    <option value="20" selected>20</option>
                    <option value="50">50</option>
                </select>
            </div>
            <button class="btn-primary" onclick="LogTable.apply()">&#9874; Apply</button>
            <button class="btn-outline"  onclick="LogTable.reset()">Reset</button>
        </div>
    </div>

    <!-- Table -->
    <div class="card">
        <div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:14px;">
            <div style="font-size:15px;font-weight:700;color:#1e293b;">Activity Logs</div>
            <span id="logCountLabel" style="font-size:12px;color:#6b7280;">Loading...</span>
        </div>

        <div class="table-wrap">
            <table class="data-table">
                <thead>
                    <tr>
                        <th>#</th><th>Date &amp; Time</th><th>User</th><th>Module</th>
                        <th>Action</th><th>Description</th><th>IP Address</th><th>Status</th>
                    </tr>
                </thead>
                <tbody id="logTableBody">
                    <tr><td colspan="8" style="text-align:center;padding:32px;color:#6b7280;">Loading...</td></tr>
                </tbody>
            </table>
        </div>

        <div class="table-footer">
            <span id="logEntryLabel">Loading...</span>
            <div class="pagination" id="logPagination"></div>
        </div>
    </div>

    <div class="note-box">
        <span class="note-icon">&#9432;</span>
        <div>
            <div class="note-title">Note</div>
            <div class="note-text">Activity logs are recorded for security and monitoring purposes. Retention: 180 days.</div>
        </div>
    </div>

</main>
<script src="assets/js/common.js"></script>
<script>
(function () {
    var ctx = window.location.pathname.split('/').slice(0,-1).join('/');
    var _page = 1, _pageSize = 20, _total = 0, _totalPages = 1;

    function esc(s){ return s?String(s).replace(/&/g,'&amp;').replace(/</g,'&lt;'):'';}

    var MOD_BADGE = {
        'Employee':'badge-mod-emp','Client':'badge-mod-user','Project':'badge-mod-proj',
        'Task':'badge-mod-task','User':'badge-mod-user','Login':'badge-mod-login',
        'System':'badge-mod-set'
    };

    /* Format 2025-05-20 10:30:25.0 */
    function fmtDateTime(dt) {
        if (!dt) return '-';
        var parts = dt.split(' ');
        if (parts.length < 2) return dt;
        var d = parts[0].split('-');
        var t = parts[1].substring(0,8);
        var months=['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
        var date = d.length===3 ? d[2]+' '+months[parseInt(d[1],10)-1]+' '+d[0] : parts[0];
        return date + '<br><small style="color:#9ca3af;">' + t + '</small>';
    }

    function render(data) {
        _total      = data.total || 0;
        _totalPages = data.totalPages || 1;
        _page       = data.page || 1;

        var from = (_page-1)*_pageSize + 1;
        var to   = Math.min(_page*_pageSize, _total);
        document.getElementById('logCountLabel').textContent  = _total + ' entries';
        document.getElementById('logEntryLabel').textContent  =
            _total > 0 ? 'Showing '+from+' to '+to+' of '+_total+' entries' : 'No entries';

        var tb = document.getElementById('logTableBody');
        var logs = data.logs || [];
        if (!logs.length) {
            tb.innerHTML='<tr><td colspan="8" style="text-align:center;padding:28px;color:#6b7280;">No logs found.</td></tr>';
            renderPagination();
            return;
        }
        tb.innerHTML = logs.map(function(l, i){
            var statusBadge = l.status==='Success'
                ? '<span class="badge badge-success">Success</span>'
                : '<span class="badge badge-failed">Failed</span>';
            return '<tr>'+
                '<td>'+((_page-1)*_pageSize+(i+1))+'</td>'+
                '<td>'+fmtDateTime(l.createdAt)+'</td>'+
                '<td><span class="emp-avatar">\uD83D\uDC64</span>'+esc(l.fullName)+
                    '<br><small style="color:#9ca3af;">'+esc(l.username)+'</small></td>'+
                '<td><span class="badge '+(MOD_BADGE[l.module]||'')+'">'+esc(l.module)+'</span></td>'+
                '<td>'+esc(l.action)+'</td>'+
                '<td>'+esc(l.description)+'</td>'+
                '<td style="font-size:12px;color:#6b7280;">'+esc(l.ipAddress||'-')+'</td>'+
                '<td>'+statusBadge+'</td>'+
            '</tr>';
        }).join('');
        renderPagination();
    }

    function renderPagination() {
        var pg = document.getElementById('logPagination');
        if (!pg) return;
        var html = '';
        html += '<button class="page-btn'+((_page<=1)?' disabled':'')+'" onclick="LogTable.goPage('+(_page-1)+')">Previous</button>';
        var start = Math.max(1, _page-2), end = Math.min(_totalPages, _page+2);
        if (start > 1) html += '<button class="page-btn" onclick="LogTable.goPage(1)">1</button>';
        if (start > 2) html += '<button class="page-btn dots">...</button>';
        for (var p = start; p <= end; p++) {
            html += '<button class="page-btn'+(p===_page?' active':'')+'" onclick="LogTable.goPage('+p+')">'+p+'</button>';
        }
        if (end < _totalPages-1) html += '<button class="page-btn dots">...</button>';
        if (end < _totalPages)   html += '<button class="page-btn" onclick="LogTable.goPage('+_totalPages+')">'+_totalPages+'</button>';
        html += '<button class="page-btn'+((_page>=_totalPages)?' disabled':'')+'" onclick="LogTable.goPage('+(_page+1)+')">Next</button>';
        pg.innerHTML = html;
    }

    function loadPage(page) {
        _page = page;
        var params = '?action=list'
            + '&module='      + encodeURIComponent(document.getElementById('filterModule').value)
            + '&filterAction='+ encodeURIComponent(document.getElementById('filterAction').value)
            + '&status='      + encodeURIComponent(document.getElementById('filterStatus').value)
            + '&search='      + encodeURIComponent(document.getElementById('filterSearch').value)
            + '&page='        + _page
            + '&pageSize='    + _pageSize;

        document.getElementById('logTableBody').innerHTML =
            '<tr><td colspan="8" style="text-align:center;padding:28px;color:#6b7280;">Loading...</td></tr>';

        fetch(ctx + '/ActivityLog' + params)
            .then(function(r){ return r.json(); })
            .then(function(d){ render(d); })
            .catch(function(e){
                console.error(e);
                document.getElementById('logTableBody').innerHTML =
                    '<tr><td colspan="8" style="text-align:center;color:#ef4444;padding:24px;">Failed to load logs.</td></tr>';
            });
    }

    window.LogTable = {
        goPage  : function(p){ if(p>=1&&p<=_totalPages) loadPage(p); },
        apply   : function(){ _pageSize=parseInt(document.getElementById('filterPageSize').value)||20; loadPage(1); },
        reset   : function(){
            document.getElementById('filterModule').value='';
            document.getElementById('filterAction').value='';
            document.getElementById('filterStatus').value='';
            document.getElementById('filterSearch').value='';
            document.getElementById('filterPageSize').value='20';
            _pageSize=20; loadPage(1);
        }
    };

    document.addEventListener('DOMContentLoaded', function(){ loadPage(1); });
}());
</script>
</body>
</html>
