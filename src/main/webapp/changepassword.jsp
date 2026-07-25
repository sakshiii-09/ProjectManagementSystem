<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>PTS - Change Password</title>
    <link rel="stylesheet" href="assets/css/common.css">
    <link rel="stylesheet" href="assets/css/pages.css">
</head>
<body>

<%@ include file="includes/sidebar.jsp" %>
<%@ include file="includes/topbar.jsp" %>

<main class="main-content" id="mainContent">

    <div class="page-header">
        <div class="page-header-left">
            <h1>Change Password</h1>
            <p>For your security, please use a strong password that you have not used before.</p>
        </div>
        <div class="breadcrumb">
            <a href="dashboard.jsp">Home</a><span>/</span>
            Settings<span>/</span> Change Password
        </div>
    </div>

    <div class="cp-layout">

        <!-- Change Password Form -->
        <div class="card">
            <div style="font-size:16px;font-weight:700;color:#1e293b;margin-bottom:22px;">Change Your Password</div>

            <!-- Alert box -->
            <div id="cpAlert" style="display:none;padding:12px 16px;border-radius:8px;
                 font-size:13px;margin-bottom:18px;border:1px solid transparent;"></div>

            <form id="changePasswordForm" onsubmit="submitPasswordForm(event)">

                <!-- Current Password -->
                <div style="margin-bottom:18px;">
                    <label style="font-size:13px;font-weight:600;color:#374151;display:block;margin-bottom:8px;">
                        Current Password <span style="color:#ef4444;">*</span>
                    </label>
                    <div class="pw-input-wrap">
                        <span class="pw-icon">&#128274;</span>
                        <input type="password" id="currentPassword" name="currentPassword"
                               class="pw-input" placeholder="Enter current password" required>
                        <button type="button" class="pw-toggle" onclick="togglePw('currentPassword','eye1')">
                            <svg id="eye1" viewBox="0 0 24 24" fill="none" stroke="currentColor"
                                 stroke-width="2" stroke-linecap="round" stroke-linejoin="round" width="18" height="18">
                                <path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"></path>
                                <circle cx="12" cy="12" r="3"></circle>
                            </svg>
                        </button>
                    </div>
                </div>

                <!-- New Password -->
                <div style="margin-bottom:8px;">
                    <label style="font-size:13px;font-weight:600;color:#374151;display:block;margin-bottom:8px;">
                        New Password <span style="color:#ef4444;">*</span>
                    </label>
                    <div class="pw-input-wrap">
                        <span class="pw-icon">&#128274;</span>
                        <input type="password" id="newPassword" name="newPassword"
                               class="pw-input" placeholder="Enter new password"
                               oninput="checkStrength(this.value)" required>
                        <button type="button" class="pw-toggle" onclick="togglePw('newPassword','eye2')">
                            <svg id="eye2" viewBox="0 0 24 24" fill="none" stroke="currentColor"
                                 stroke-width="2" stroke-linecap="round" stroke-linejoin="round" width="18" height="18">
                                <path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"></path>
                                <circle cx="12" cy="12" r="3"></circle>
                            </svg>
                        </button>
                    </div>
                </div>

                <!-- Strength meter -->
                <div style="margin-bottom:16px;">
                    <div style="font-size:13px;color:#374151;margin-bottom:8px;">
                        Password Strength: <span id="strengthLabel" style="font-weight:600;color:#9ca3af;">—</span>
                    </div>
                    <div style="display:flex;gap:4px;margin-bottom:12px;">
                        <div class="strength-bar" id="bar1"></div>
                        <div class="strength-bar" id="bar2"></div>
                        <div class="strength-bar" id="bar3"></div>
                        <div class="strength-bar" id="bar4"></div>
                    </div>
                    <div style="display:flex;flex-direction:column;gap:7px;">
                        <div class="pw-check" id="check1">&#11096; At least 8 characters long</div>
                        <div class="pw-check" id="check2">&#11096; Contains uppercase letter (A-Z)</div>
                        <div class="pw-check" id="check3">&#11096; Contains lowercase letter (a-z)</div>
                        <div class="pw-check" id="check4">&#11096; Contains number (0-9)</div>
                        <div class="pw-check" id="check5">&#11096; Contains special character (!@#$%^&amp;*)</div>
                    </div>
                </div>

                <!-- Confirm Password -->
                <div style="margin-bottom:24px;">
                    <label style="font-size:13px;font-weight:600;color:#374151;display:block;margin-bottom:8px;">
                        Confirm New Password <span style="color:#ef4444;">*</span>
                    </label>
                    <div class="pw-input-wrap">
                        <span class="pw-icon">&#128274;</span>
                        <input type="password" id="confirmPassword" name="confirmPassword"
                               class="pw-input" placeholder="Confirm new password" required>
                        <button type="button" class="pw-toggle" onclick="togglePw('confirmPassword','eye3')">
                            <svg id="eye3" viewBox="0 0 24 24" fill="none" stroke="currentColor"
                                 stroke-width="2" stroke-linecap="round" stroke-linejoin="round" width="18" height="18">
                                <path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"></path>
                                <circle cx="12" cy="12" r="3"></circle>
                            </svg>
                        </button>
                    </div>
                </div>

                <div style="display:flex;gap:12px;">
                    <button type="submit" id="cpSubmitBtn" class="btn-primary" style="padding:11px 28px;">
                        &#128274; Update Password
                    </button>
                    <button type="button" class="btn-outline" style="padding:11px 28px;"
                            onclick="window.location='dashboard.jsp'">Cancel</button>
                </div>

            </form>
        </div>

        <!-- Tips panel -->
        <div class="card">
            <div style="text-align:center;margin-bottom:18px;">
                <div style="width:60px;height:60px;background:#e8f0fe;border-radius:50%;
                     display:inline-flex;align-items:center;justify-content:center;
                     font-size:26px;margin-bottom:10px;">&#128737;</div>
                <div style="font-size:15px;font-weight:700;color:#1e293b;">Password Tips</div>
            </div>
            <div style="display:flex;flex-direction:column;gap:16px;">
                <div style="display:flex;gap:12px;align-items:flex-start;">
                    <span style="font-size:20px;flex-shrink:0;margin-top:2px;">&#128274;</span>
                    <div>
                        <div style="font-size:13px;font-weight:600;color:#1e293b;margin-bottom:3px;">Use a Strong Password</div>
                        <div style="font-size:12px;color:#6b7280;line-height:1.6;">Mix uppercase, lowercase, numbers and special characters.</div>
                    </div>
                </div>
                <div style="display:flex;gap:12px;align-items:flex-start;">
                    <span style="font-size:20px;flex-shrink:0;margin-top:2px;">&#128683;</span>
                    <div>
                        <div style="font-size:13px;font-weight:600;color:#1e293b;margin-bottom:3px;">Avoid Common Passwords</div>
                        <div style="font-size:12px;color:#6b7280;line-height:1.6;">Do not use your name, birthdate or phone number.</div>
                    </div>
                </div>
                <div style="display:flex;gap:12px;align-items:flex-start;">
                    <span style="font-size:20px;flex-shrink:0;margin-top:2px;">&#128065;</span>
                    <div>
                        <div style="font-size:13px;font-weight:600;color:#1e293b;margin-bottom:3px;">Keep it Secure</div>
                        <div style="font-size:12px;color:#6b7280;line-height:1.6;">Never share your password with anyone.</div>
                    </div>
                </div>
                <div style="display:flex;gap:12px;align-items:flex-start;">
                    <span style="font-size:20px;flex-shrink:0;margin-top:2px;">&#128260;</span>
                    <div>
                        <div style="font-size:13px;font-weight:600;color:#1e293b;margin-bottom:3px;">Change Regularly</div>
                        <div style="font-size:12px;color:#6b7280;line-height:1.6;">Change your password periodically for better security.</div>
                    </div>
                </div>
            </div>
        </div>

    </div>

    <div class="note-box" style="background:#fff7ed;border-color:#fed7aa;">
        <span class="note-icon" style="color:#f59e0b;">&#9432;</span>
        <div>
            <div class="note-title">Important</div>
            <div class="note-text">You will be logged out after changing your password for security reasons.</div>
        </div>
    </div>

</main>

<script src="assets/js/common.js"></script>
<script>
/* ── Password strength checker ─────────────────── */
function checkStrength(val) {
    var rules = [
        val.length >= 8,
        /[A-Z]/.test(val),
        /[a-z]/.test(val),
        /[0-9]/.test(val),
        /[!@#$%^&*(),.?":{}|<>]/.test(val)
    ];
    var score = rules.filter(Boolean).length;
    var colors = ['','#ef4444','#f59e0b','#eab308','#22c55e'];
    var labels = ['','Weak','Fair','Good','Strong'];
    for (var i = 1; i <= 4; i++) {
        var b = document.getElementById('bar' + i);
        b.className = 'strength-bar' + (i <= score ? ' active' : '');
        if (i <= score) b.style.background = colors[score];
    }
    var lbl = document.getElementById('strengthLabel');
    lbl.textContent = score > 0 ? labels[score] : '—';
    lbl.style.color = score > 0 ? colors[score] : '#9ca3af';

    var icons = ['&#11096;','&#9989;','&#10060;'];
    rules.forEach(function(ok, idx) {
        var el = document.getElementById('check' + (idx+1));
        if (!el) return;
        el.innerHTML = (ok ? '&#9989;' : '&#11096;') + el.innerHTML.substring(el.innerHTML.indexOf(' '));
        el.className = 'pw-check' + (ok ? ' checked' : '');
    });
}

/* ── Toggle password visibility ────────────────── */
function togglePw(id, eyeId) {
    var inp = document.getElementById(id);
    inp.type = inp.type === 'password' ? 'text' : 'password';
}

/* ── Alert helper ───────────────────────────────── */
function showAlert(msg, type) {
    var el = document.getElementById('cpAlert');
    el.style.display = 'block';
    if (type === 'success') {
        el.style.background = '#f0fdf4'; el.style.borderColor = '#86efac'; el.style.color = '#166534';
    } else {
        el.style.background = '#fef2f2'; el.style.borderColor = '#fca5a5'; el.style.color = '#991b1b';
    }
    el.textContent = msg;
    el.scrollIntoView({ behavior: 'smooth', block: 'nearest' });
}

/* ── Form submit via AJAX ───────────────────────── */
function submitPasswordForm(e) {
    e.preventDefault();
    var cur  = document.getElementById('currentPassword').value.trim();
    var np   = document.getElementById('newPassword').value.trim();
    var conf = document.getElementById('confirmPassword').value.trim();

    if (!cur || !np || !conf) { showAlert('All fields are required.', 'error'); return; }
    if (np !== conf)          { showAlert('New password and confirm password do not match.', 'error'); return; }
    if (np.length < 8)        { showAlert('Password must be at least 8 characters long.', 'error'); return; }

    var btn = document.getElementById('cpSubmitBtn');
    btn.disabled = true;
    btn.textContent = 'Updating...';

    var ctx = window.location.pathname.split('/').slice(0,-1).join('/');
    var params = 'currentPassword=' + encodeURIComponent(cur) +
                 '&newPassword='    + encodeURIComponent(np)  +
                 '&confirmPassword='+ encodeURIComponent(conf);

    fetch(ctx + '/ChangePassword', {
        method : 'POST',
        headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
        body   : params
    })
    .then(function(r){ return r.json(); })
    .then(function(res) {
        if (res.success) {
            showAlert(res.message, 'success');
            setTimeout(function(){ window.location.href = res.redirect || 'login.jsp'; }, 1800);
        } else {
            showAlert(res.message || 'Operation failed.', 'error');
            btn.disabled = false;
            btn.textContent = '\uD83D\uDD12 Update Password';
        }
    })
    .catch(function(e) {
        showAlert('Network error. Please try again.', 'error');
        btn.disabled = false;
        btn.textContent = '\uD83D\uDD12 Update Password';
    });
}
</script>
</body>
</html>
