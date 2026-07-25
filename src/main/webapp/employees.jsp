<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>PTS - Employee Management</title>
    <link rel="stylesheet" href="assets/css/common.css">
    <link rel="stylesheet" href="assets/css/pages.css">
    <link rel="stylesheet" href="assets/css/modals.css">
</head>
<body>

<%@ include file="includes/sidebar.jsp" %>
<%@ include file="includes/topbar.jsp" %>

<main class="main-content" id="mainContent">

    <div class="page-header">
        <div class="page-header-left"><h1>Employee Management</h1></div>
        <div class="breadcrumb"><a href="dashboard.jsp">Home</a><span>/</span> Employees</div>
    </div>

    <div class="card">
        <div class="toolbar">
            <button class="btn-primary" onclick="PTS.Employee.openAdd()">&#43; Add Employee</button>
            <div class="spacer"></div>
            <div class="search-box">
                <span class="search-icon">&#128269;</span>
                <input type="text" id="tableSearch" placeholder="Search by name, email or mobile...">
            </div>
            <button class="btn-outline">&#9874; Filters</button>
        </div>

        <div class="table-wrap">
            <table class="data-table" id="empTable">
                <thead>
                    <tr>
                        <th>#</th>
                        <th>Employee Code</th>
                        <th>Name</th>
                        <th>Email</th>
                        <th>Department</th>
                        <th>Designation</th>
                        <th>Mobile</th>
                        <th>Joining Date</th>
                        <th>Status</th>
                        <th>Actions</th>
                    </tr>
                </thead>
                <tbody id="empTableBody">
                    <tr id="empLoadingRow">
                        <td colspan="10" style="text-align:center;padding:32px;color:#6b7280;">
                            Loading employees...
                        </td>
                    </tr>
                </tbody>
            </table>
        </div>

        <div class="table-footer">
            <span id="empCountLabel">Loading...</span>
            <div class="pagination" id="empPagination"></div>
        </div>
    </div>

    <div class="note-box">
        <span class="note-icon">&#9432;</span>
        <div>
            <div class="note-title">Note</div>
            <div class="note-text">You can add new employees, edit employee details or change their status.</div>
        </div>
    </div>

</main>

<script src="assets/js/common.js"></script>
<script src="assets/js/modals.js"></script>

<script>
/* ── Employee table loader ─────────────────────── */
(function () {

    var _allRows = [];   // full list from server
    var _page = 1;
    var _pageSize = 10;
    var _filteredRows = [];

    /* Format yyyy-MM-dd → dd Mon yyyy */
    function fmtDate(d) {
        if (!d) return '';
        var months = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
        var parts = d.split('-');
        if (parts.length !== 3) return d;
        return parts[2] + ' ' + months[parseInt(parts[1], 10) - 1] + ' ' + parts[0];
    }

    /* Escape HTML to prevent XSS */
    function esc(s) {
        if (!s) return '';
        return String(s)
            .replace(/&/g, '&amp;')
            .replace(/</g, '&lt;')
            .replace(/>/g, '&gt;')
            .replace(/"/g, '&quot;');
    }

    /* Build one <tr> from an employee JSON object */
    function buildRow(emp, idx) {
        var statusBadge = emp.status === 'Active'
            ? '<span class="badge badge-active">Active</span>'
            : '<span class="badge badge-inactive">Inactive</span>';

        /* Data object passed back to modals */
        var dataAttr = esc(JSON.stringify({
            empId      : emp.empId,
            code       : emp.empCode,
            name       : emp.empName,
            email      : emp.email,
            mobile     : emp.mobile,
            dept       : emp.department,
            designation: emp.designation,
            dob        : emp.dob        || '',
            joining    : emp.joiningDate|| '',
            gender     : emp.gender     || '',
            address    : emp.address    || '',
            status     : emp.status
        }));

        return '<tr>' +
            '<td>' + (idx + 1) + '</td>' +
            '<td>' + esc(emp.empCode) + '</td>' +
            '<td><span class="emp-avatar">\uD83D\uDC64</span>' + esc(emp.empName) + '</td>' +
            '<td>' + esc(emp.email) + '</td>' +
            '<td>' + esc(emp.department) + '</td>' +
            '<td>' + esc(emp.designation) + '</td>' +
            '<td>' + esc(emp.mobile) + '</td>' +
            '<td>' + fmtDate(emp.joiningDate) + '</td>' +
            '<td>' + statusBadge + '</td>' +
            '<td>' +
                '<button class="btn-edit" onclick=\'PTS.Employee.openEdit(' + dataAttr + ')\'>' + window.PTS_ICONS.edit + '</button> ' +
                '<button class="btn-danger" onclick="PTS.Delete.open(\'Employee\',\'' + esc(emp.empName) + '\',' + emp.empId + ', EmpTable.load)">' + window.PTS_ICONS.delete + '</button>' +
            '</td>' +
        '</tr>';
    }

    /* Render rows into tbody */
    function renderRows(rows) {
        _filteredRows = rows || [];
        var totalPages = Math.ceil(_filteredRows.length / _pageSize);
        if (_page > totalPages) { _page = Math.max(1, totalPages); }

        var tbody = document.getElementById('empTableBody');
        if (_filteredRows.length === 0) {
            tbody.innerHTML = '<tr><td colspan="10" style="text-align:center;padding:32px;color:#6b7280;">No employees found.</td></tr>';
            document.getElementById('empCountLabel').textContent = 'No entries';
            renderPagination();
            return;
        }

        var startIdx = (_page - 1) * _pageSize;
        var endIdx = Math.min(startIdx + _pageSize, _filteredRows.length);
        var pageRows = _filteredRows.slice(startIdx, endIdx);

        var html = '';
        pageRows.forEach(function (emp, i) { html += buildRow(emp, startIdx + i); });
        tbody.innerHTML = html;

        document.getElementById('empCountLabel').textContent =
            'Showing ' + (startIdx + 1) + ' to ' + endIdx + ' of ' + _filteredRows.length + ' entries';
        renderPagination();
    }

    function goPage(page) {
        _page = page;
        renderRows(_filteredRows);
    }

    function renderPagination() {
        var pg = document.getElementById('empPagination');
        if (!pg) return;
        var totalPages = Math.ceil(_filteredRows.length / _pageSize);
        if (totalPages <= 1) {
            pg.innerHTML = '';
            return;
        }
        var html = '';
        html += '<button class="page-btn' + (_page <= 1 ? ' disabled' : '') + '" onclick="EmpTable.goPage(' + (_page - 1) + ')">Previous</button>';
        
        var start = Math.max(1, _page - 2), end = Math.min(totalPages, _page + 2);
        if (start > 1) {
            html += '<button class="page-btn" onclick="EmpTable.goPage(1)">1</button>';
            if (start > 2) html += '<button class="page-btn dots">...</button>';
        }
        for (var p = start; p <= end; p++) {
            html += '<button class="page-btn' + (p === _page ? ' active' : '') + '" onclick="EmpTable.goPage(' + p + ')">' + p + '</button>';
        }
        if (end < totalPages) {
            if (end < totalPages - 1) html += '<button class="page-btn dots">...</button>';
            html += '<button class="page-btn" onclick="EmpTable.goPage(' + totalPages + ')">' + totalPages + '</button>';
        }
        
        html += '<button class="page-btn' + (_page >= totalPages ? ' disabled' : '') + '" onclick="EmpTable.goPage(' + (_page + 1) + ')">Next</button>';
        pg.innerHTML = html;
    }

    /* Fetch all employees from servlet */
    function load() {
        _page = 1;
        var url = PTS._ctx + '/Employee?action=list';
        document.getElementById('empTableBody').innerHTML =
            '<tr id="empLoadingRow"><td colspan="10" style="text-align:center;padding:32px;color:#6b7280;">Loading...</td></tr>';

        fetch(url)
            .then(function (res) { return res.json(); })
            .then(function (data) {
                if (Array.isArray(data)) {
                    _allRows = data;
                    renderRows(data);
                } else {
                    document.getElementById('empTableBody').innerHTML =
                        '<tr><td colspan="10" style="text-align:center;color:#ef4444;padding:24px;">' +
                        'Error loading employees: ' + (data.error || 'Unknown error') + '</td></tr>';
                }
            })
            .catch(function (err) {
                console.error('Employee load error:', err);
                document.getElementById('empTableBody').innerHTML =
                    '<tr><td colspan="10" style="text-align:center;color:#ef4444;padding:24px;">' +
                    'Failed to connect to server. Check console for details.</td></tr>';
            });
    }

    /* Expose globally so modals can reload after save/delete */
    window.EmpTable = { load: load, goPage: goPage };

    /* Override PTS.Employee.save to reload table on success */
    document.addEventListener('DOMContentLoaded', function () {

        var origSave = PTS.Employee.save.bind(PTS.Employee);
        PTS.Employee.save = function () {
            var isEdit = !!PTS.Employee.editData;
            if (!PTS.Validate.form('formEmployee')) { return; }
            var extra = { action: isEdit ? 'edit' : 'add' };
            if (isEdit && PTS.Employee.editData.empId) { extra.empId = PTS.Employee.editData.empId; }

            PTS.ajax('Employee', 'formEmployee', extra)
                .then(function (res) {
                    if (res.success) {
                        PTS.showToast(isEdit ? 'Employee updated!' : 'Employee added!', 'success');
                        PTS.Modal.close('modalEmployee');
                        load();   // ← refresh table
                    } else {
                        PTS.showToast(res.message || 'Operation failed.', 'danger');
                    }
                })
                .catch(function (err) {
                    console.error(err);
                    PTS.showToast('Error: ' + err.message, 'danger');
                });
        };

        /* Live search filter */
        var searchInput = document.getElementById('tableSearch');
        if (searchInput) {
            searchInput.addEventListener('input', function () {
                var q = this.value.toLowerCase().trim();
                _page = 1;
                if (!q) { renderRows(_allRows); return; }
                var filtered = _allRows.filter(function (e) {
                    return (e.empName   + ' ' + e.email    + ' ' +
                            e.mobile   + ' ' + e.empCode  + ' ' +
                            e.department + ' ' + e.designation)
                           .toLowerCase().indexOf(q) !== -1;
                });
                renderRows(filtered);
            });
        }

        load();   // initial load
    });

}());
</script>

<%@ include file="includes/modals.jsp" %>
</body>
</html>
