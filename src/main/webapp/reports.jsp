<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>PTS - Reports</title>
    <link rel="stylesheet" href="assets/css/common.css">
    <link rel="stylesheet" href="assets/css/pages.css">
</head>
<body>
<%@ include file="includes/sidebar.jsp" %>
<%@ include file="includes/topbar.jsp" %>
<main class="main-content" id="mainContent">

    <div class="page-header">
        <div class="page-header-left">
            <h1>Reports</h1>
            <p>View live statistics and export reports from the system.</p>
        </div>
        <div class="breadcrumb"><a href="dashboard.jsp">Home</a><span>/</span> Reports</div>
    </div>

    <!-- Live summary cards -->
    <div style="display:grid;grid-template-columns:repeat(6,1fr);gap:14px;margin-bottom:22px;">
        <div class="card" style="padding:16px 14px;">
            <div style="font-size:22px;margin-bottom:4px;">&#128101;</div>
            <div style="font-size:11px;color:#6b7280;">Employees</div>
            <div id="rEmp" style="font-size:22px;font-weight:700;color:#1e293b;margin:4px 0;">-</div>
            <div style="font-size:11px;color:#6b7280;margin-bottom:8px;">Total</div>
            <a href="employees.jsp" style="font-size:11.5px;color:#1a56db;font-weight:500;">View &#8594;</a>
        </div>
        <div class="card" style="padding:16px 14px;">
            <div style="font-size:22px;margin-bottom:4px;">&#127970;</div>
            <div style="font-size:11px;color:#6b7280;">Clients</div>
            <div id="rClient" style="font-size:22px;font-weight:700;color:#1e293b;margin:4px 0;">-</div>
            <div style="font-size:11px;color:#6b7280;margin-bottom:8px;">Total</div>
            <a href="clients.jsp" style="font-size:11.5px;color:#1a56db;font-weight:500;">View &#8594;</a>
        </div>
        <div class="card" style="padding:16px 14px;">
            <div style="font-size:22px;margin-bottom:4px;">&#128193;</div>
            <div style="font-size:11px;color:#6b7280;">Projects</div>
            <div id="rProj" style="font-size:22px;font-weight:700;color:#1e293b;margin:4px 0;">-</div>
            <div style="font-size:11px;color:#6b7280;margin-bottom:8px;">Total</div>
            <a href="projects.jsp" style="font-size:11.5px;color:#1a56db;font-weight:500;">View &#8594;</a>
        </div>
        <div class="card" style="padding:16px 14px;">
            <div style="font-size:22px;margin-bottom:4px;">&#128203;</div>
            <div style="font-size:11px;color:#6b7280;">Tasks</div>
            <div id="rTask" style="font-size:22px;font-weight:700;color:#1e293b;margin:4px 0;">-</div>
            <div style="font-size:11px;color:#6b7280;margin-bottom:8px;">Total</div>
            <a href="tasks.jsp" style="font-size:11.5px;color:#1a56db;font-weight:500;">View &#8594;</a>
        </div>
        <div class="card" style="padding:16px 14px;">
            <div style="font-size:22px;margin-bottom:4px;">&#9203;</div>
            <div style="font-size:11px;color:#6b7280;">Pending Tasks</div>
            <div id="rPending" style="font-size:22px;font-weight:700;color:#f59e0b;margin:4px 0;">-</div>
            <div style="font-size:11px;color:#6b7280;margin-bottom:8px;">Not done</div>
            <a href="tasks.jsp" style="font-size:11.5px;color:#1a56db;font-weight:500;">View &#8594;</a>
        </div>
        <div class="card" style="padding:16px 14px;">
            <div style="font-size:22px;margin-bottom:4px;">&#10004;</div>
            <div style="font-size:11px;color:#6b7280;">Completed Projects</div>
            <div id="rDone" style="font-size:22px;font-weight:700;color:#22c55e;margin:4px 0;">-</div>
            <div style="font-size:11px;color:#6b7280;margin-bottom:8px;">Completed</div>
            <a href="projects.jsp" style="font-size:11.5px;color:#1a56db;font-weight:500;">View &#8594;</a>
        </div>
    </div>

    <div class="reports-layout">

        <!-- Reports table -->
        <div>
            <!-- Filter bar -->
            <div class="card" style="margin-bottom:18px;">
                <div style="font-size:14px;font-weight:700;color:#1e293b;margin-bottom:14px;">Filter Reports</div>
                <div style="display:flex;gap:12px;flex-wrap:wrap;align-items:flex-end;">
                    <div>
                        <label style="font-size:11.5px;color:#6b7280;display:block;margin-bottom:4px;">Report Type</label>
                        <select id="filterType" class="filter-select">
                            <option value="">All Reports</option>
                            <option value="Employee">Employee</option>
                            <option value="Client">Client</option>
                            <option value="Project">Project</option>
                            <option value="Task">Task</option>
                        </select>
                    </div>
                    <div>
                        <label style="font-size:11.5px;color:#6b7280;display:block;margin-bottom:4px;">Search</label>
                        <input type="text" id="filterSearch" class="filter-select" placeholder="Search report...">
                    </div>
                    <button class="btn-outline" onclick="applyFilter()">&#9874; Apply</button>
                    <button class="btn-outline" onclick="resetFilter()">Reset</button>
                </div>
            </div>

            <!-- Reports list -->
            <div class="card">
                <div style="font-size:14px;font-weight:700;color:#1e293b;margin-bottom:14px;">
                    Available Reports
                </div>
                <div class="table-wrap">
                    <table class="data-table">
                        <thead>
                            <tr>
                                <th>Report Name</th><th>Type</th><th>Description</th>
                                <th>Records</th><th>Actions</th>
                            </tr>
                        </thead>
                        <tbody id="reportTableBody">
                            <tr><td colspan="5" style="text-align:center;padding:28px;color:#6b7280;">
                                Loading reports...</td></tr>
                        </tbody>
                    </table>
                </div>
                <div class="table-footer">
                    <span id="reportCountLabel">Loading...</span>
                </div>
            </div>
        </div>

        <!-- Actions panel -->
        <div class="card">
            <div style="font-size:14px;font-weight:700;color:#1e293b;margin-bottom:16px;">Report Actions</div>
            <div style="display:flex;flex-direction:column;gap:14px;">
                <div style="padding-bottom:14px;border-bottom:1px solid #f0f0f0;">
                    <div style="font-size:13px;font-weight:600;color:#1e293b;margin-bottom:4px;">&#128202; Print Report</div>
                    <div style="font-size:11.5px;color:#6b7280;margin-bottom:8px;">Print the current view</div>
                    <button class="btn-outline" style="width:100%;justify-content:center;"
                            onclick="window.print()">&#128424; Print</button>
                </div>
                <div style="padding-bottom:14px;border-bottom:1px solid #f0f0f0;">
                    <div style="font-size:13px;font-weight:600;color:#1e293b;margin-bottom:4px;">&#128196; Export as CSV</div>
                    <div style="font-size:11.5px;color:#6b7280;margin-bottom:8px;">Download report data</div>
                    <button class="btn-outline" style="width:100%;justify-content:center;"
                            onclick="ReportManager.exportCSV()">&#11015; Export CSV</button>
                </div>
                <div>
                    <div style="font-size:13px;font-weight:600;color:#1e293b;margin-bottom:4px;">&#128336; Refresh Data</div>
                    <div style="font-size:11.5px;color:#6b7280;margin-bottom:8px;">Reload latest stats from DB</div>
                    <button class="btn-primary" style="width:100%;justify-content:center;"
                            onclick="ReportManager.loadStats()">&#8635; Refresh</button>
                </div>
            </div>
        </div>

    </div>

    <div class="note-box">
        <span class="note-icon">&#9432;</span>
        <div>
            <div class="note-title">Note</div>
            <div class="note-text">Stats are loaded live from the database. Use Print or Export CSV to save reports.</div>
        </div>
    </div>

</main>
<script src="assets/js/common.js"></script>
<script>
(function () {
    var ctx = window.location.pathname.split('/').slice(0,-1).join('/');

    /* Report definitions */
    var REPORTS = [
        { name:'Employee Report',          type:'Employee', desc:'All employees with details.',          dataKey:'employees' },
        { name:'Client Report',            type:'Client',   desc:'All clients and contact info.',        dataKey:'clients'   },
        { name:'Project Report',           type:'Project',  desc:'All projects with status & manager.',  dataKey:'projects'  },
        { name:'Completed Project Report', type:'Project',  desc:'Projects marked as Completed.',        dataKey:'projCompleted' },
        { name:'Task Report',              type:'Task',     desc:'All tasks with priority and status.',  dataKey:'tasks'     },
        { name:'Pending Task Report',      type:'Task',     desc:'Tasks not yet completed.',             dataKey:'taskPending'},
        { name:'Overdue Task Report',      type:'Task',     desc:'Tasks marked as Overdue.',             dataKey:'taskOverdue'},
        { name:'In-Progress Task Report',  type:'Task',     desc:'Tasks currently In Progress.',         dataKey:'taskInProg' }
    ];

    var _stats  = {};
    var _all    = REPORTS;
    var _shown  = REPORTS;

    var TYPE_BADGE = {
        'Employee':'badge-active','Client':'badge-manager',
        'Project':'badge-inprogress','Task':'badge-high'
    };

    function esc(s){ return s?String(s).replace(/&/g,'&amp;').replace(/</g,'&lt;'):'';}

    function render(rows) {
        _shown = rows;
        var tb = document.getElementById('reportTableBody');
        if (!rows.length) {
            tb.innerHTML='<tr><td colspan="5" style="text-align:center;padding:28px;color:#6b7280;">No reports found.</td></tr>';
            document.getElementById('reportCountLabel').textContent='No entries'; return;
        }
        tb.innerHTML = rows.map(function(r){
            var count = _stats[r.dataKey] !== undefined ? _stats[r.dataKey] : '-';
            return '<tr>'+
                '<td><strong>'+esc(r.name)+'</strong></td>'+
                '<td><span class="badge '+(TYPE_BADGE[r.type]||'')+'">'+esc(r.type)+'</span></td>'+
                '<td>'+esc(r.desc)+'</td>'+
                '<td><strong>'+count+'</strong></td>'+
                '<td>'+
                    '<button class="btn-outline" style="padding:5px 10px;font-size:12px;"'+
                    ' onclick="window.print()" title="Print">&#128424;</button>'+
                '</td>'+
            '</tr>';
        }).join('');
        document.getElementById('reportCountLabel').textContent =
            'Showing '+rows.length+' of '+_all.length+' reports';
    }

    function loadStats() {
        fetch(ctx+'/Dashboard?action=stats')
            .then(function(r){ return r.json(); })
            .then(function(d){
                var pending = (d.tasks||0) - (d.tasksCompleted||0);
                _stats = {
                    employees      : d.employees||0,
                    clients        : d.clients||0,
                    projects       : d.projects||0,
                    projCompleted  : (d.projectStats&&d.projectStats.completed)||0,
                    tasks          : d.tasks||0,
                    taskPending    : pending > 0 ? pending : 0,
                    taskOverdue    : (d.taskStats&&d.taskStats.overdue)||0,
                    taskInProg     : (d.taskStats&&d.taskStats.inProgress)||0
                };
                // Stat cards
                document.getElementById('rEmp').textContent     = d.employees||0;
                document.getElementById('rClient').textContent  = d.clients||0;
                document.getElementById('rProj').textContent    = d.projects||0;
                document.getElementById('rTask').textContent    = d.tasks||0;
                document.getElementById('rPending').textContent = _stats.taskPending;
                document.getElementById('rDone').textContent    = _stats.projCompleted;

                render(_shown);
            })
            .catch(function(e){ console.error(e); });
    }

    function applyFilter() {
        var type   = document.getElementById('filterType').value.toLowerCase();
        var search = document.getElementById('filterSearch').value.toLowerCase().trim();
        var filtered = _all.filter(function(r){
            var typeMatch   = !type   || r.type.toLowerCase()===type;
            var searchMatch = !search || r.name.toLowerCase().indexOf(search)!==-1 ||
                                         r.desc.toLowerCase().indexOf(search)!==-1;
            return typeMatch && searchMatch;
        });
        render(filtered);
    }

    function resetFilter() {
        document.getElementById('filterType').value='';
        document.getElementById('filterSearch').value='';
        render(_all);
    }

    function exportCSV() {
        var lines = ['Report Name,Type,Description,Records'];
        _shown.forEach(function(r){
            lines.push('"'+r.name+'","'+r.type+'","'+r.desc+'",'+ (_stats[r.dataKey]||0));
        });
        var blob = new Blob([lines.join('\n')], {type:'text/csv'});
        var a = document.createElement('a');
        a.href = URL.createObjectURL(blob);
        a.download = 'PTS_Reports.csv';
        a.click();
    }

    window.ReportManager = { loadStats: loadStats, exportCSV: exportCSV };
    window.applyFilter   = applyFilter;
    window.resetFilter   = resetFilter;

    document.addEventListener('DOMContentLoaded', function(){
        render(_all);
        loadStats();
    });
}());
</script>
</body>
</html>
