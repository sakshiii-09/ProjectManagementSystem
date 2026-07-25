/**
 * PTS - Modal Manager + AJAX Backend Integration
 * File: assets/js/modals.js
 */

/* ── Namespace ─────────────────────────────────── */
var PTS = PTS || {};

/* ── Context root (e.g. /PTS) ──────────────────── */
PTS._ctx = (function () {
    var parts = window.location.pathname.split('/');
    parts.pop();               // remove filename
    return parts.join('/');    // e.g. /PTS
}());

/* ══════════════════════════════════════════════════
   MODAL ENGINE
   ══════════════════════════════════════════════════ */
PTS.Modal = {
    open: function (id) {
        var el = document.getElementById(id);
        if (!el) return;
        el.classList.add('open');
        document.body.style.overflow = 'hidden';
        var first = el.querySelector('input:not([type=hidden]), select, textarea');
        if (first) { setTimeout(function () { first.focus(); }, 150); }
    },
    close: function (id) {
        var el = document.getElementById(id);
        if (!el) return;
        el.classList.remove('open');
        document.body.style.overflow = '';
        var form = el.querySelector('form');
        if (form) {
            form.reset();
            el.querySelectorAll('.field-error').forEach(function (e) { e.style.display = 'none'; });
            el.querySelectorAll('.error').forEach(function (e) { e.classList.remove('error'); });
        }
    },
    closeOnOverlay: function (evt) {
        if (evt.target === evt.currentTarget) { PTS.Modal.close(evt.currentTarget.id); }
    }
};

document.addEventListener('keydown', function (e) {
    if (e.key === 'Escape') {
        document.querySelectorAll('.modal-overlay.open').forEach(function (el) {
            PTS.Modal.close(el.id);
        });
    }
});

/* ══════════════════════════════════════════════════
   VALIDATION
   ══════════════════════════════════════════════════ */
PTS.Validate = {
    required: function (f) {
        var ok = f.value.trim() !== '';
        var err = f.closest('.form-field') ? f.closest('.form-field').querySelector('.field-error') : null;
        if (err) { err.style.display = ok ? 'none' : 'block'; }
        f.classList.toggle('error', !ok);
        return ok;
    },
    email: function (f) {
        var ok = /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(f.value.trim());
        var err = f.closest('.form-field') ? f.closest('.form-field').querySelector('.field-error') : null;
        if (err) { err.style.display = ok ? 'none' : 'block'; }
        f.classList.toggle('error', !ok);
        return ok;
    },
    form: function (formId) {
        var form = document.getElementById(formId);
        if (!form) { return true; }
        var ok = true;
        form.querySelectorAll('[required]').forEach(function (f) {
            if (f.type === 'email') { if (!PTS.Validate.email(f)) { ok = false; } }
            else { if (!PTS.Validate.required(f)) { ok = false; } }
        });
        return ok;
    }
};

/* ══════════════════════════════════════════════════
   AJAX HELPER
   Collects form fields, then applies extraParams
   so 'action' is ALWAYS the final value sent.
   ══════════════════════════════════════════════════ */
PTS.ajax = function (servlet, formId, extraParams) {
    var params = new URLSearchParams();

    // Step 1 – form fields
    var form = document.getElementById(formId);
    if (form) {
        form.querySelectorAll('input, select, textarea').forEach(function (el) {
            if (!el.name) { return; }
            if (el.type === 'checkbox') {
                params.set(el.name, el.checked ? 'Active' : 'Inactive');
            } else {
                params.set(el.name, el.value);
            }
        });
    }

    // Step 2 – extra params overwrite (action, id, etc.)
    if (extraParams) {
        Object.keys(extraParams).forEach(function (k) {
            params.set(k, String(extraParams[k]));
        });
    }

    var url = PTS._ctx + '/' + servlet;
    console.log('[PTS.ajax] POST ' + url + ' | ' + params.toString());

    return fetch(url, {
        method : 'POST',
        headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
        body   : params.toString()
    }).then(function (res) {
        return res.text().then(function (text) {
            try {
                return JSON.parse(text);
            } catch (e) {
                console.error('[PTS.ajax] Non-JSON response:', text);
                throw new Error('Server returned non-JSON: ' + text.substring(0, 200));
            }
        });
    });
};

/* ══════════════════════════════════════════════════
   EMPLOYEE MODAL
   ══════════════════════════════════════════════════ */
PTS.Employee = {
    editData: null,

    openAdd: function () {
        PTS.Employee.editData = null;
        var m = document.getElementById('modalEmployee');
        if (!m) { return; }
        m.querySelector('.modal-title').textContent    = 'Add Employee';
        m.querySelector('.modal-subtitle').textContent = 'Fill in the details to add a new employee';
        m.querySelector('#empModalSaveBtn').textContent = '\uD83D\uDCBE Save Employee';
        PTS.Modal.open('modalEmployee');
    },

    openEdit: function (data) {
        PTS.Employee.editData = data;
        var m = document.getElementById('modalEmployee');
        if (!m) { return; }
        m.querySelector('.modal-title').textContent    = 'Edit Employee';
        m.querySelector('.modal-subtitle').textContent = 'Update employee information';
        m.querySelector('#empModalSaveBtn').textContent = '\u270F\uFE0F Update Employee';
        if (data) {
            m.querySelector('#empCode').value    = data.code        || '';
            m.querySelector('#empName').value    = data.name        || '';
            m.querySelector('#empEmail').value   = data.email       || '';
            m.querySelector('#empMobile').value  = data.mobile      || '';
            m.querySelector('#empDept').value    = data.dept        || '';
            m.querySelector('#empDesig').value   = data.designation || '';
            m.querySelector('#empDOB').value     = data.dob         || '';
            m.querySelector('#empJoining').value = data.joining     || '';
            m.querySelector('#empGender').value  = data.gender      || '';
            m.querySelector('#empAddress').value = data.address     || '';
            var tog = m.querySelector('#empStatus');
            if (tog) { tog.checked = (data.status === 'Active'); }
        }
        PTS.Modal.open('modalEmployee');
    },

    save: function () {
        if (!PTS.Validate.form('formEmployee')) { return; }
        var isEdit = !!PTS.Employee.editData;
        var extra  = { action: isEdit ? 'edit' : 'add' };
        if (isEdit && PTS.Employee.editData.empId) { extra.empId = PTS.Employee.editData.empId; }

        PTS.ajax('Employee', 'formEmployee', extra)
            .then(function (res) {
                if (res.success) {
                    PTS.showToast(isEdit ? 'Employee updated!' : 'Employee added!', 'success');
                    PTS.Modal.close('modalEmployee');
                } else {
                    PTS.showToast(res.message || 'Operation failed.', 'danger');
                }
            })
            .catch(function (err) {
                console.error(err);
                PTS.showToast('Error: ' + err.message, 'danger');
            });
    }
};

/* ══════════════════════════════════════════════════
   CLIENT MODAL
   ══════════════════════════════════════════════════ */
PTS.Client = {
    editData: null,

    openAdd: function () {
        PTS.Client.editData = null;
        var m = document.getElementById('modalClient');
        if (!m) { return; }
        m.querySelector('.modal-title').textContent    = 'Add New Client';
        m.querySelector('.modal-subtitle').textContent = 'Fill in the details to add a new client';
        m.querySelector('#clientModalSaveBtn').textContent = '\uD83D\uDCBE Save Client';
        PTS.Modal.open('modalClient');
    },

    openEdit: function (data) {
        PTS.Client.editData = data;
        var m = document.getElementById('modalClient');
        if (!m) { return; }
        m.querySelector('.modal-title').textContent    = 'Edit Client';
        m.querySelector('.modal-subtitle').textContent = 'Update client information';
        m.querySelector('#clientModalSaveBtn').textContent = '\u270F\uFE0F Update Client';
        if (data) {
            m.querySelector('#clientName').value    = data.name    || '';
            m.querySelector('#clientCompany').value = data.company || '';
            m.querySelector('#clientContact').value = data.contact || '';
            m.querySelector('#clientEmail').value   = data.email   || '';
            m.querySelector('#clientPhone').value   = data.phone   || '';
            m.querySelector('#clientCountry').value = data.country || '';
            m.querySelector('#clientAddress').value = data.address || '';
            var tog = m.querySelector('#clientStatus');
            if (tog) { tog.checked = (data.status === 'Active'); }
        }
        PTS.Modal.open('modalClient');
    },

    save: function () {
        if (!PTS.Validate.form('formClient')) { return; }
        var isEdit = !!PTS.Client.editData;
        var extra  = { action: isEdit ? 'edit' : 'add' };
        if (isEdit && PTS.Client.editData.clientId) { extra.clientId = PTS.Client.editData.clientId; }

        PTS.ajax('Client', 'formClient', extra)
            .then(function (res) {
                if (res.success) {
                    PTS.showToast(isEdit ? 'Client updated!' : 'Client added!', 'success');
                    PTS.Modal.close('modalClient');
                } else {
                    PTS.showToast(res.message || 'Operation failed.', 'danger');
                }
            })
            .catch(function (err) {
                console.error(err);
                PTS.showToast('Error: ' + err.message, 'danger');
            });
    }
};

/* ══════════════════════════════════════════════════
   PROJECT MODAL
   ══════════════════════════════════════════════════ */
PTS.Project = {
    editData: null,

    openAdd: function () {
        PTS.Project.editData = null;
        var m = document.getElementById('modalProject');
        if (!m) { return; }
        m.querySelector('.modal-title').textContent    = 'Add New Project';
        m.querySelector('.modal-subtitle').textContent = 'Fill in the details to create a new project';
        m.querySelector('#projectModalSaveBtn').textContent = '\uD83D\uDCBE Save Project';
        PTS.Modal.open('modalProject');
    },

    openEdit: function (data) {
        PTS.Project.editData = data;
        var m = document.getElementById('modalProject');
        if (!m) { return; }
        m.querySelector('.modal-title').textContent    = 'Edit Project';
        m.querySelector('.modal-subtitle').textContent = 'Update project information';
        m.querySelector('#projectModalSaveBtn').textContent = '\u270F\uFE0F Update Project';
        if (data) {
            m.querySelector('#projName').value      = data.name      || '';
            m.querySelector('#projDesc').value      = data.desc      || '';
            m.querySelector('#projClient').value    = data.client    || '';
            m.querySelector('#projManager').value   = data.manager   || '';
            m.querySelector('#projStartDate').value = data.startDate || '';
            m.querySelector('#projEndDate').value   = data.endDate   || '';
            m.querySelector('#projBudget').value    = data.budget    || '';
            m.querySelector('#projStatus').value    = data.status    || '';
            m.querySelector('#projPriority').value  = data.priority  || '';
        }
        PTS.Modal.open('modalProject');
    },

    save: function () {
        if (!PTS.Validate.form('formProject')) { return; }
        var isEdit = !!PTS.Project.editData;
        var extra  = { action: isEdit ? 'edit' : 'add' };
        if (isEdit && PTS.Project.editData.projectId) { extra.projectId = PTS.Project.editData.projectId; }

        PTS.ajax('Project', 'formProject', extra)
            .then(function (res) {
                if (res.success) {
                    PTS.showToast(isEdit ? 'Project updated!' : 'Project added!', 'success');
                    PTS.Modal.close('modalProject');
                } else {
                    PTS.showToast(res.message || 'Operation failed.', 'danger');
                }
            })
            .catch(function (err) {
                console.error(err);
                PTS.showToast('Error: ' + err.message, 'danger');
            });
    }
};

/* ══════════════════════════════════════════════════
   TASK MODAL
   ══════════════════════════════════════════════════ */
PTS.Task = {
    editData: null,

    openAdd: function () {
        PTS.Task.editData = null;
        var m = document.getElementById('modalTask');
        if (!m) { return; }
        m.querySelector('.modal-title').textContent    = 'Add New Task';
        m.querySelector('.modal-subtitle').textContent = 'Fill in the details to create a new task';
        m.querySelector('#taskModalSaveBtn').textContent = '\uD83D\uDCBE Save Task';
        PTS.Modal.open('modalTask');
    },

    openEdit: function (data) {
        PTS.Task.editData = data;
        var m = document.getElementById('modalTask');
        if (!m) { return; }
        m.querySelector('.modal-title').textContent    = 'Edit Task';
        m.querySelector('.modal-subtitle').textContent = 'Update task information';
        m.querySelector('#taskModalSaveBtn').textContent = '\u270F\uFE0F Update Task';
        if (data) {
            m.querySelector('#taskName').value      = data.name      || '';
            m.querySelector('#taskDesc').value      = data.desc      || '';
            m.querySelector('#taskProject').value   = data.project   || '';
            m.querySelector('#taskAssignee').value  = data.assignee  || '';
            m.querySelector('#taskPriority').value  = data.priority  || '';
            m.querySelector('#taskStatus').value    = data.status    || '';
            m.querySelector('#taskStartDate').value = data.startDate || '';
            m.querySelector('#taskDueDate').value   = data.dueDate   || '';
            m.querySelector('#taskProgress').value  = data.progress  || 0;
            var lbl = document.getElementById('taskProgressLabel');
            if (lbl) { lbl.textContent = (data.progress || 0) + '%'; }
        }
        PTS.Modal.open('modalTask');
    },

    save: function () {
        if (!PTS.Validate.form('formTask')) { return; }
        var isEdit = !!PTS.Task.editData;
        var extra  = { action: isEdit ? 'edit' : 'add' };
        if (isEdit && PTS.Task.editData.taskId) { extra.taskId = PTS.Task.editData.taskId; }

        PTS.ajax('Task', 'formTask', extra)
            .then(function (res) {
                if (res.success) {
                    PTS.showToast(isEdit ? 'Task updated!' : 'Task added!', 'success');
                    PTS.Modal.close('modalTask');
                } else {
                    PTS.showToast(res.message || 'Operation failed.', 'danger');
                }
            })
            .catch(function (err) {
                console.error(err);
                PTS.showToast('Error: ' + err.message, 'danger');
            });
    }
};

/* ══════════════════════════════════════════════════
   USER MODAL
   ══════════════════════════════════════════════════ */
PTS.User = {
    editData: null,

    onEmpSelect: function (sel) {
        var m = document.getElementById('modalUser');
        if (!m) { return; }
        var parts = sel.value.split('|');
        m.querySelector('#userEmpName').value = parts[0] || '';
        m.querySelector('#userEmpCode').value = parts[1] || '';
    },

    _setEmployee: function (m, empName, empCode) {
        var sel = m.querySelector('#userEmpSelect');
        if (!sel) { return; }
        sel.value = '';
        for (var i = 0; i < sel.options.length; i++) {
            var p = sel.options[i].value.split('|');
            if (p[0] === empName && p[1] === empCode) { sel.value = sel.options[i].value; break; }
        }
        m.querySelector('#userEmpName').value = empName || '';
        m.querySelector('#userEmpCode').value = empCode || '';
    },

    openAdd: function () {
        PTS.User.editData = null;
        var m = document.getElementById('modalUser');
        if (!m) { return; }
        m.querySelector('.modal-title').textContent    = 'Add New User';
        m.querySelector('.modal-subtitle').textContent = 'Fill in the details to create a new user account';
        m.querySelector('#userModalSaveBtn').textContent = '\uD83D\uDCBE Save User';
        var pw = m.querySelector('#userPassword');
        if (pw) { pw.required = true; pw.placeholder = 'Enter password'; }
        PTS.Modal.open('modalUser');
    },

    openEdit: function (data) {
        PTS.User.editData = data;
        var m = document.getElementById('modalUser');
        if (!m) { return; }
        m.querySelector('.modal-title').textContent    = 'Edit User';
        m.querySelector('.modal-subtitle').textContent = 'Update user account information';
        m.querySelector('#userModalSaveBtn').textContent = '\u270F\uFE0F Update User';
        if (data) {
            m.querySelector('#userUsername').value = data.username || '';
            m.querySelector('#userName').value     = data.name     || '';
            m.querySelector('#userEmail').value    = data.email    || '';
            m.querySelector('#userRole').value     = data.role     || '';
            PTS.User._setEmployee(m, data.empName || '', data.empCode || '');
            var pw = m.querySelector('#userPassword');
            if (pw) { pw.value = ''; pw.required = false; pw.placeholder = 'Leave blank to keep current'; }
            var tog = m.querySelector('#userStatus');
            if (tog) { tog.checked = (data.status === 'Active'); }
        }
        PTS.Modal.open('modalUser');
    },

    save: function () {
        if (!PTS.Validate.form('formUser')) { return; }
        var isEdit = !!PTS.User.editData;
        var extra  = { action: isEdit ? 'edit' : 'add' };
        if (isEdit && PTS.User.editData.userId) { extra.userId = PTS.User.editData.userId; }

        PTS.ajax('User', 'formUser', extra)
            .then(function (res) {
                if (res.success) {
                    PTS.showToast(isEdit ? 'User updated!' : 'User added!', 'success');
                    PTS.Modal.close('modalUser');
                } else {
                    PTS.showToast(res.message || 'Operation failed.', 'danger');
                }
            })
            .catch(function (err) {
                console.error(err);
                PTS.showToast('Error: ' + err.message, 'danger');
            });
    }
};

/* ══════════════════════════════════════════════════
   DELETE MODAL
   ══════════════════════════════════════════════════ */
PTS.Delete = {
    entityType : null,
    recordName : null,
    recordId   : null,
    callback   : null,

    open: function (entityType, name, id, cb) {
        PTS.Delete.entityType = entityType;
        PTS.Delete.recordName = name;
        PTS.Delete.recordId   = id  || null;
        PTS.Delete.callback   = cb  || null;
        var m = document.getElementById('modalDelete');
        if (!m) { return; }
        m.querySelector('#deleteEntityName').textContent = entityType;
        m.querySelector('#deleteRecordName').textContent = name;
        PTS.Modal.open('modalDelete');
    },

    confirm: function () {
        var id   = PTS.Delete.recordId;
        var type = PTS.Delete.entityType;

        var map = {
            'Employee': { servlet: 'Employee', idParam: 'empId'     },
            'Client'  : { servlet: 'Client',   idParam: 'clientId'  },
            'Project' : { servlet: 'Project',  idParam: 'projectId' },
            'Task'    : { servlet: 'Task',      idParam: 'taskId'    },
            'User'    : { servlet: 'User',      idParam: 'userId'    }
        };

        var entry = map[type];
        if (!id || !entry) {
            PTS.Modal.close('modalDelete');
            PTS.showToast('Record deleted.', 'danger');
            if (PTS.Delete.callback) { PTS.Delete.callback(); }
            return;
        }

        var params = new URLSearchParams();
        params.set('action', 'delete');
        params.set(entry.idParam, id);

        fetch(PTS._ctx + '/' + entry.servlet, {
            method : 'POST',
            headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
            body   : params.toString()
        })
        .then(function (res) { return res.json(); })
        .then(function (r) {
            PTS.Modal.close('modalDelete');
            PTS.showToast(r.success ? (type + ' deleted.') : (r.message || 'Delete failed.'), r.success ? 'danger' : 'danger');
            if (r.success && PTS.Delete.callback) { PTS.Delete.callback(); }
        })
        .catch(function () {
            PTS.Modal.close('modalDelete');
            PTS.showToast('Network error.', 'danger');
        });
    }
};

/* ══════════════════════════════════════════════════
   TOAST
   ══════════════════════════════════════════════════ */
PTS.showToast = function (msg, type) {
    var existing = document.getElementById('ptsToast');
    if (existing) { existing.remove(); }

    var colors = { success: '#22c55e', danger: '#ef4444', info: '#3b82f6', warning: '#f59e0b' };
    var icons  = { success: '\u2705', danger: '\uD83D\uDDD1\uFE0F', info: '\u2139\uFE0F', warning: '\u26A0\uFE0F' };

    var toast = document.createElement('div');
    toast.id = 'ptsToast';
    toast.style.cssText = [
        'position:fixed', 'bottom:28px', 'right:28px', 'z-index:9999',
        'background:#1e293b', 'color:#fff', 'padding:13px 20px', 'border-radius:10px',
        'font-size:13.5px', 'font-family:inherit', 'display:flex', 'align-items:center',
        'gap:10px', 'box-shadow:0 8px 24px rgba(0,0,0,0.18)', 'min-width:260px',
        'animation:toastIn 0.3s ease'
    ].join(';');

    var bar = document.createElement('div');
    bar.style.cssText = 'width:4px;height:36px;border-radius:4px;flex-shrink:0;background:' + (colors[type] || colors.info);

    var txt = document.createElement('span');
    txt.textContent = (icons[type] || '') + '  ' + msg;

    toast.appendChild(bar);
    toast.appendChild(txt);
    document.body.appendChild(toast);

    setTimeout(function () {
        toast.style.animation = 'toastOut 0.3s ease forwards';
        setTimeout(function () { if (toast.parentNode) { toast.remove(); } }, 320);
    }, 3000);
};

/* inject keyframes once */
(function () {
    var s = document.createElement('style');
    s.textContent = '@keyframes toastIn{from{opacity:0;transform:translateY(16px)}to{opacity:1;transform:translateY(0)}}' +
                    '@keyframes toastOut{from{opacity:1;transform:translateY(0)}to{opacity:0;transform:translateY(16px)}}';
    document.head.appendChild(s);
}());
