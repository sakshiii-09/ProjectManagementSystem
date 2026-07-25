<%-- =============================================
     PTS - Shared Modal Templates
     Include in any page that needs modals
     ============================================= --%>

<!-- =============================================
     EMPLOYEE MODAL (Add / Edit)
     ============================================= -->
<div class="modal-overlay" id="modalEmployee" onclick="PTS.Modal.closeOnOverlay(event)">
    <div class="modal modal-lg">
        <div class="modal-header">
            <div class="modal-header-left">
                <div class="modal-header-icon blue">&#128101;</div>
                <div>
                    <div class="modal-title">Add Employee</div>
                    <div class="modal-subtitle">Fill in the details to add a new employee</div>
                </div>
            </div>
            <button class="modal-close" onclick="PTS.Modal.close('modalEmployee')" aria-label="Close">&#10005;</button>
        </div>
        <form class="modal-body" id="formEmployee" onsubmit="return false;">
            <div class="form-grid">
                <div class="form-section-title">Personal Information</div>

                <div class="form-field">
                    <label class="form-label">Employee Code <span class="required">*</span></label>
                    <input type="text" id="empCode" name="empCode" class="form-input" placeholder="e.g. EMP1001" required>
                    <span class="field-error">Employee code is required</span>
                </div>
                <div class="form-field">
                    <label class="form-label">Full Name <span class="required">*</span></label>
                    <input type="text" id="empName" name="empName" class="form-input" placeholder="Enter full name" required>
                    <span class="field-error">Full name is required</span>
                </div>
                <div class="form-field">
                    <label class="form-label">Email Address <span class="required">*</span></label>
                    <input type="email" id="empEmail" name="empEmail" class="form-input" placeholder="email@example.com" required>
                    <span class="field-error">Valid email is required</span>
                </div>
                <div class="form-field">
                    <label class="form-label">Mobile Number <span class="required">*</span></label>
                    <input type="tel" id="empMobile" name="empMobile" class="form-input" placeholder="10-digit mobile number" required>
                    <span class="field-error">Mobile number is required</span>
                </div>
                <div class="form-field">
                    <label class="form-label">Date of Birth</label>
                    <input type="date" id="empDOB" name="empDOB" class="form-input">
                </div>
                <div class="form-field">
                    <label class="form-label">Gender</label>
                    <select id="empGender" name="empGender" class="form-select">
                        <option value="">-- Select Gender --</option>
                        <option>Male</option>
                        <option>Female</option>
                        <option>Other</option>
                    </select>
                </div>

                <div class="form-section-title">Job Details</div>

                <div class="form-field">
                    <label class="form-label">Department <span class="required">*</span></label>
                    <select id="empDept" name="empDept" class="form-select" required>
                        <option value="">-- Select Department --</option>
                        <option>Development</option>
                        <option>Testing</option>
                        <option>Design</option>
                        <option>HR</option>
                        <option>BA</option>
                        <option>Infrastructure</option>
                        <option>Management</option>
                    </select>
                    <span class="field-error">Department is required</span>
                </div>
                <div class="form-field">
                    <label class="form-label">Designation <span class="required">*</span></label>
                    <input type="text" id="empDesig" name="empDesig" class="form-input" placeholder="e.g. Senior Developer" required>
                    <span class="field-error">Designation is required</span>
                </div>
                <div class="form-field">
                    <label class="form-label">Joining Date <span class="required">*</span></label>
                    <input type="date" id="empJoining" name="empJoining" class="form-input" required>
                    <span class="field-error">Joining date is required</span>
                </div>
                <div class="form-field">
                    <label class="form-label">Status</label>
                    <div class="status-toggle-wrap" style="padding-top:8px;">
                        <label class="toggle-switch">
                            <input type="checkbox" id="empStatus" name="empStatus" checked>
                            <span class="toggle-slider"></span>
                        </label>
                        <span class="toggle-label">Active</span>
                    </div>
                </div>

                <div class="form-field span-2">
                    <label class="form-label">Address</label>
                    <textarea id="empAddress" name="empAddress" class="form-textarea" placeholder="Enter full address"></textarea>
                </div>
            </div>
        </form>
        <div class="modal-footer">
            <button class="btn-modal-cancel" onclick="PTS.Modal.close('modalEmployee')">Cancel</button>
            <button class="btn-modal-save" id="empModalSaveBtn" onclick="PTS.Employee.save()">&#128190; Save Employee</button>
        </div>
    </div>
</div>

<!-- =============================================
     CLIENT MODAL (Add / Edit)
     ============================================= -->
<div class="modal-overlay" id="modalClient" onclick="PTS.Modal.closeOnOverlay(event)">
    <div class="modal modal-lg">
        <div class="modal-header">
            <div class="modal-header-left">
                <div class="modal-header-icon green">&#129309;</div>
                <div>
                    <div class="modal-title">Add New Client</div>
                    <div class="modal-subtitle">Fill in the details to add a new client</div>
                </div>
            </div>
            <button class="modal-close" onclick="PTS.Modal.close('modalClient')" aria-label="Close">&#10005;</button>
        </div>
        <form class="modal-body" id="formClient" onsubmit="return false;">
            <div class="form-grid">
                <div class="form-section-title">Client Information</div>
                <div class="form-field">
                    <label class="form-label">Client Name <span class="required">*</span></label>
                    <input type="text" id="clientName" name="clientName" class="form-input" placeholder="e.g. Tech Solutions" required>
                    <span class="field-error">Client name is required</span>
                </div>
                <div class="form-field">
                    <label class="form-label">Company Name <span class="required">*</span></label>
                    <input type="text" id="clientCompany" name="clientCompany" class="form-input" placeholder="e.g. Tech Solutions Pvt Ltd" required>
                    <span class="field-error">Company name is required</span>
                </div>
                <div class="form-field">
                    <label class="form-label">Contact Person <span class="required">*</span></label>
                    <input type="text" id="clientContact" name="clientContact" class="form-input" placeholder="Primary contact name" required>
                    <span class="field-error">Contact person is required</span>
                </div>
                <div class="form-field">
                    <label class="form-label">Email Address <span class="required">*</span></label>
                    <input type="email" id="clientEmail" name="clientEmail" class="form-input" placeholder="info@company.com" required>
                    <span class="field-error">Valid email is required</span>
                </div>
                <div class="form-field">
                    <label class="form-label">Phone Number <span class="required">*</span></label>
                    <input type="tel" id="clientPhone" name="clientPhone" class="form-input" placeholder="Phone number" required>
                    <span class="field-error">Phone number is required</span>
                </div>
                <div class="form-field">
                    <label class="form-label">Country <span class="required">*</span></label>
                    <select id="clientCountry" name="clientCountry" class="form-select" required>
                        <option value="">-- Select Country --</option>
                        <option>India</option>
                        <option>USA</option>
                        <option>UAE</option>
                        <option>UK</option>
                        <option>Australia</option>
                        <option>Canada</option>
                    </select>
                    <span class="field-error">Country is required</span>
                </div>
                <div class="form-field">
                    <label class="form-label">Status</label>
                    <div class="status-toggle-wrap" style="padding-top:8px;">
                        <label class="toggle-switch">
                            <input type="checkbox" id="clientStatus" name="status" checked>
                            <span class="toggle-slider"></span>
                        </label>
                        <span class="toggle-label">Active</span>
                    </div>
                </div>
                <div class="form-field span-2">
                    <label class="form-label">Address</label>
                    <textarea id="clientAddress" name="clientAddress" class="form-textarea" placeholder="Enter client address"></textarea>
                </div>
            </div>
        </form>
        <div class="modal-footer">
            <button class="btn-modal-cancel" onclick="PTS.Modal.close('modalClient')">Cancel</button>
            <button class="btn-modal-save" id="clientModalSaveBtn" onclick="PTS.Client.save()">&#128190; Save Client</button>
        </div>
    </div>
</div>

<!-- =============================================
     PROJECT MODAL (Add / Edit)
     ============================================= -->
<div class="modal-overlay" id="modalProject" onclick="PTS.Modal.closeOnOverlay(event)">
    <div class="modal modal-lg">
        <div class="modal-header">
            <div class="modal-header-left">
                <div class="modal-header-icon purple">&#128193;</div>
                <div>
                    <div class="modal-title">Add New Project</div>
                    <div class="modal-subtitle">Fill in the details to create a new project</div>
                </div>
            </div>
            <button class="modal-close" onclick="PTS.Modal.close('modalProject')" aria-label="Close">&#10005;</button>
        </div>
        <form class="modal-body" id="formProject" onsubmit="return false;">
            <div class="form-grid">
                <div class="form-section-title">Project Details</div>
                <div class="form-field span-2">
                    <label class="form-label">Project Name <span class="required">*</span></label>
                    <input type="text" id="projName" name="projName" class="form-input" placeholder="Enter project name" required>
                    <span class="field-error">Project name is required</span>
                </div>
                <div class="form-field span-2">
                    <label class="form-label">Description</label>
                    <textarea id="projDesc" name="projDesc" class="form-textarea" placeholder="Describe the project scope and objectives"></textarea>
                </div>
                <div class="form-field">
                    <label class="form-label">Client <span class="required">*</span></label>
                    <select id="projClient" name="projClient" class="form-select" required>
                        <option value="">-- Select Client --</option>
                        <option>Tech Solutions</option>
                        <option>Innovative Corp</option>
                        <option>FinServe Pvt Ltd</option>
                        <option>Global Traders</option>
                        <option>HealthCare Ltd</option>
                        <option>EduSoft Systems</option>
                        <option>BuildDreams Inc</option>
                        <option>WebDigital</option>
                    </select>
                    <span class="field-error">Client is required</span>
                </div>
                <div class="form-field">
                    <label class="form-label">Project Manager <span class="required">*</span></label>
                    <select id="projManager" name="projManager" class="form-select" required>
                        <option value="">-- Select Manager --</option>
                        <option>Amit Verma</option>
                        <option>Neha Singh</option>
                        <option>Rajeev Nair</option>
                        <option>Pooja Mehta</option>
                        <option>Rohit Sharma</option>
                    </select>
                    <span class="field-error">Project Manager is required</span>
                </div>

                <div class="form-section-title">Schedule &amp; Budget</div>

                <div class="form-field">
                    <label class="form-label">Start Date <span class="required">*</span></label>
                    <input type="date" id="projStartDate" name="projStartDate" class="form-input" required>
                    <span class="field-error">Start date is required</span>
                </div>
                <div class="form-field">
                    <label class="form-label">End Date <span class="required">*</span></label>
                    <input type="date" id="projEndDate" name="projEndDate" class="form-input" required>
                    <span class="field-error">End date is required</span>
                </div>
                <div class="form-field">
                    <label class="form-label">Budget (&#8377;)</label>
                    <input type="number" id="projBudget" name="projBudget" class="form-input" placeholder="e.g. 1200000" min="0">
                </div>
                <div class="form-field">
                    <label class="form-label">Priority <span class="required">*</span></label>
                    <select id="projPriority" name="projPriority" class="form-select" required>
                        <option value="">-- Select Priority --</option>
                        <option>High</option>
                        <option>Medium</option>
                        <option>Low</option>
                    </select>
                    <span class="field-error">Priority is required</span>
                </div>
                <div class="form-field">
                    <label class="form-label">Status <span class="required">*</span></label>
                    <select id="projStatus" name="projStatus" class="form-select" required>
                        <option value="">-- Select Status --</option>
                        <option>In Progress</option>
                        <option>On Hold</option>
                        <option>Completed</option>
                        <option>Not Started</option>
                    </select>
                    <span class="field-error">Status is required</span>
                </div>
            </div>
        </form>
        <div class="modal-footer">
            <button class="btn-modal-cancel" onclick="PTS.Modal.close('modalProject')">Cancel</button>
            <button class="btn-modal-save" id="projectModalSaveBtn" onclick="PTS.Project.save()">&#128190; Save Project</button>
        </div>
    </div>
</div>

<!-- =============================================
     TASK MODAL (Add / Edit)
     ============================================= -->
<div class="modal-overlay" id="modalTask" onclick="PTS.Modal.closeOnOverlay(event)">
    <div class="modal modal-lg">
        <div class="modal-header">
            <div class="modal-header-left">
                <div class="modal-header-icon orange">&#128203;</div>
                <div>
                    <div class="modal-title">Add New Task</div>
                    <div class="modal-subtitle">Fill in the details to create a new task</div>
                </div>
            </div>
            <button class="modal-close" onclick="PTS.Modal.close('modalTask')" aria-label="Close">&#10005;</button>
        </div>
        <form class="modal-body" id="formTask" onsubmit="return false;">
            <div class="form-grid">
                <div class="form-section-title">Task Details</div>
                <div class="form-field span-2">
                    <label class="form-label">Task Name <span class="required">*</span></label>
                    <input type="text" id="taskName" name="taskName" class="form-input" placeholder="Enter task name" required>
                    <span class="field-error">Task name is required</span>
                </div>
                <div class="form-field span-2">
                    <label class="form-label">Description</label>
                    <textarea id="taskDesc" name="taskDesc" class="form-textarea" placeholder="Describe what needs to be done"></textarea>
                </div>
                <div class="form-field">
                    <label class="form-label">Project <span class="required">*</span></label>
                    <select id="taskProject" name="taskProject" class="form-select" required>
                        <option value="">-- Select Project --</option>
                        <option>E-Commerce Platform</option>
                        <option>Mobile Banking App</option>
                        <option>HR Management System</option>
                        <option>Inventory Management</option>
                        <option>Learning Management System</option>
                        <option>Customer Support Portal</option>
                    </select>
                    <span class="field-error">Project is required</span>
                </div>
                <div class="form-field">
                    <label class="form-label">Assigned To <span class="required">*</span></label>
                    <select id="taskAssignee" name="taskAssignee" class="form-select" required>
                        <option value="">-- Select Assignee --</option>
                        <option>Amit Verma</option>
                        <option>Neha Singh</option>
                        <option>Rajeev Nair</option>
                        <option>Pooja Mehta</option>
                        <option>Vikas Kumar</option>
                        <option>Anjali Reddy</option>
                        <option>Rohit Sharma</option>
                    </select>
                    <span class="field-error">Assignee is required</span>
                </div>

                <div class="form-section-title">Schedule &amp; Status</div>

                <div class="form-field">
                    <label class="form-label">Priority <span class="required">*</span></label>
                    <select id="taskPriority" name="taskPriority" class="form-select" required>
                        <option value="">-- Select Priority --</option>
                        <option>High</option>
                        <option>Medium</option>
                        <option>Low</option>
                    </select>
                    <span class="field-error">Priority is required</span>
                </div>
                <div class="form-field">
                    <label class="form-label">Status <span class="required">*</span></label>
                    <select id="taskStatus" name="taskStatus" class="form-select" required>
                        <option value="">-- Select Status --</option>
                        <option>Not Started</option>
                        <option>In Progress</option>
                        <option>On Hold</option>
                        <option>Completed</option>
                        <option>Overdue</option>
                    </select>
                    <span class="field-error">Status is required</span>
                </div>
                <div class="form-field">
                    <label class="form-label">Start Date <span class="required">*</span></label>
                    <input type="date" id="taskStartDate" name="taskStartDate" class="form-input" required>
                    <span class="field-error">Start date is required</span>
                </div>
                <div class="form-field">
                    <label class="form-label">Due Date <span class="required">*</span></label>
                    <input type="date" id="taskDueDate" name="taskDueDate" class="form-input" required>
                    <span class="field-error">Due date is required</span>
                </div>
                <div class="form-field span-2">
                    <label class="form-label">Progress: <span id="taskProgressLabel" style="color:#1a56db;font-weight:700;">0%</span></label>
                    <input type="range" id="taskProgress" name="taskProgress" min="0" max="100" value="0"
                           style="width:100%;accent-color:#1a56db;"
                           oninput="document.getElementById('taskProgressLabel').textContent = this.value + '%'">
                </div>
            </div>
        </form>
        <div class="modal-footer">
            <button class="btn-modal-cancel" onclick="PTS.Modal.close('modalTask')">Cancel</button>
            <button class="btn-modal-save" id="taskModalSaveBtn" onclick="PTS.Task.save()">&#128190; Save Task</button>
        </div>
    </div>
</div>

<!-- =============================================
     USER MODAL (Add / Edit)
     ============================================= -->
<div class="modal-overlay" id="modalUser" onclick="PTS.Modal.closeOnOverlay(event)">
    <div class="modal modal-lg">
        <div class="modal-header">
            <div class="modal-header-left">
                <div class="modal-header-icon blue">&#128100;</div>
                <div>
                    <div class="modal-title">Add New User</div>
                    <div class="modal-subtitle">Fill in the details to create a new user account</div>
                </div>
            </div>
            <button class="modal-close" onclick="PTS.Modal.close('modalUser')" aria-label="Close">&#10005;</button>
        </div>
        <form class="modal-body" id="formUser" onsubmit="return false;">
            <div class="form-grid">
                <div class="form-section-title">Account Information</div>

                <div class="form-field">
                    <label class="form-label">Username <span class="required">*</span></label>
                    <input type="text" id="userUsername" name="username" class="form-input" placeholder="e.g. john.doe" required>
                    <span class="field-error">Username is required</span>
                </div>
                <div class="form-field">
                    <label class="form-label">Full Name <span class="required">*</span></label>
                    <input type="text" id="userName" name="fullName" class="form-input" placeholder="Enter full name" required>
                    <span class="field-error">Full name is required</span>
                </div>
                <div class="form-field">
                    <label class="form-label">Email Address <span class="required">*</span></label>
                    <input type="email" id="userEmail" name="email" class="form-input" placeholder="email@example.com" required>
                    <span class="field-error">Valid email is required</span>
                </div>
                <div class="form-field">
                    <label class="form-label">Role <span class="required">*</span></label>
                    <select id="userRole" name="role" class="form-select" required>
                        <option value="">-- Select Role --</option>
                        <option value="ROLE_ADMIN">Admin</option>
                        <option value="ROLE_MANAGER">Manager</option>
                        <option value="ROLE_EMPLOYEE">Employee</option>
                    </select>
                    <span class="field-error">Role is required</span>
                </div>

                <div class="form-section-title">Linked Employee</div>

                <div class="form-field">
                    <label class="form-label">Employee</label>
                    <select id="userEmpSelect" class="form-select" onchange="PTS.User.onEmpSelect(this)">
                        <option value="">-- Select Employee --</option>
                        <option value="Rahul Sharma|EMP1001">Rahul Sharma (EMP1001)</option>
                        <option value="Amit Verma|EMP1002">Amit Verma (EMP1002)</option>
                        <option value="Neha Singh|EMP1003">Neha Singh (EMP1003)</option>
                        <option value="Priya Sharma|EMP1004">Priya Sharma (EMP1004)</option>
                        <option value="Rajeev Nair|EMP1005">Rajeev Nair (EMP1005)</option>
                        <option value="Pooja Mehta|EMP1006">Pooja Mehta (EMP1006)</option>
                        <option value="Vikas Kumar|EMP1007">Vikas Kumar (EMP1007)</option>
                        <option value="Anjali Reddy|EMP1008">Anjali Reddy (EMP1008)</option>
                        <option value="Sanjay Patel|EMP1009">Sanjay Patel (EMP1009)</option>
                        <option value="Rohit Sharma|EMP1010">Rohit Sharma (EMP1010)</option>
                    </select>
                </div>
                <div class="form-field">
                    <label class="form-label">Employee Code</label>
                    <input type="text" id="userEmpCode" name="empCode" class="form-input"
                           placeholder="Auto-filled" readonly
                           style="background:#f3f4f6;color:#6b7280;cursor:not-allowed;">
                </div>
                <input type="hidden" id="userEmpName" name="empName">

                <div class="form-section-title">Password</div>

                <div class="form-field" id="userPasswordField">
                    <label class="form-label">Password <span class="required">*</span></label>
                    <input type="password" id="userPassword" name="password" class="form-input"
                           placeholder="Enter password" required>
                    <span class="field-error">Password is required</span>
                </div>
                <div class="form-field">
                    <label class="form-label">Status</label>
                    <div class="status-toggle-wrap" style="padding-top:8px;">
                        <label class="toggle-switch">
                            <input type="checkbox" id="userStatus" name="status" checked>
                            <span class="toggle-slider"></span>
                        </label>
                        <span class="toggle-label">Active</span>
                    </div>
                </div>
            </div>
        </form>
        <div class="modal-footer">
            <button class="btn-modal-cancel" onclick="PTS.Modal.close('modalUser')">Cancel</button>
            <button class="btn-modal-save" id="userModalSaveBtn" onclick="PTS.User.save()">&#128190; Save User</button>
        </div>
    </div>
</div>

<!-- =============================================
     DELETE CONFIRM MODAL
     ============================================= -->
<div class="modal-overlay" id="modalDelete" onclick="PTS.Modal.closeOnOverlay(event)">
    <div class="modal modal-sm">
        <div class="modal-body" style="text-align:center;padding:32px 28px;">
            <div class="delete-icon-wrap">&#128465;</div>
            <div class="delete-title">Delete <span id="deleteEntityName">Record</span></div>
            <div class="delete-subtitle">
                Are you sure you want to delete <strong id="deleteRecordName"></strong>?
                <br>This action cannot be undone.
            </div>
            <div class="modal-actions">
                <button class="btn-modal-cancel" onclick="PTS.Modal.close('modalDelete')">Cancel</button>
                <button class="btn-delete-confirm" onclick="PTS.Delete.confirm()">&#128465; Delete</button>
            </div>
        </div>
    </div>
</div>
