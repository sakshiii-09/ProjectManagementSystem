/**
 * PTS - Change Password Page Scripts
 * File: assets/js/changepassword.js
 */

function togglePw(inputId, iconId) {
    var input = document.getElementById(inputId);
    var icon  = document.getElementById(iconId);
    if (input.type === 'password') {
        input.type = 'text';
        icon.innerHTML = '<path d="M17.94 17.94A10.07 10.07 0 0 1 12 20c-7 0-11-8-11-8a18.45 18.45 0 0 1 5.06-5.94"></path><path d="M9.9 4.24A9.12 9.12 0 0 1 12 4c7 0 11 8 11 8a18.5 18.5 0 0 1-2.16 3.19"></path><line x1="1" y1="1" x2="23" y2="23"></line>';
    } else {
        input.type = 'password';
        icon.innerHTML = '<path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"></path><circle cx="12" cy="12" r="3"></circle>';
    }
}

function checkStrength(val) {
    var checks = [
        val.length >= 8,
        /[A-Z]/.test(val),
        /[a-z]/.test(val),
        /[0-9]/.test(val),
        /[!@#$%^&*]/.test(val)
    ];

    var passed = checks.filter(Boolean).length;

    // Update checklist icons
    checks.forEach(function (ok, i) {
        var el = document.getElementById('check' + (i + 1));
        if (!el) return;
        var labels = [
            'At least 8 characters long',
            'Contains uppercase letter (A-Z)',
            'Contains lowercase letter (a-z)',
            'Contains number (0-9)',
            'Contains special character (!@#$%^&*)'
        ];
        el.className = 'pw-check ' + (ok ? 'checked' : 'failed');
        el.textContent = (ok ? '✅' : '❌') + ' ' + labels[i];
    });

    // Strength bars
    var colors = ['red', 'red', 'orange', 'yellow', 'green'];
    var labels = ['Very Weak', 'Weak', 'Fair', 'Good', 'Strong'];
    var labelColors = ['#ef4444', '#ef4444', '#f59e0b', '#eab308', '#22c55e'];

    for (var b = 1; b <= 5; b++) {
        var bar = document.getElementById('bar' + b);
        if (!bar) continue;
        bar.className = 'strength-bar' + (b <= passed ? ' active ' + colors[passed - 1] : '');
    }

    var lbl = document.getElementById('strengthLabel');
    if (lbl) {
        lbl.textContent = passed > 0 ? labels[passed - 1] : 'Very Weak';
        lbl.style.color = passed > 0 ? labelColors[passed - 1] : '#ef4444';
    }
}

function submitPasswordForm(e) {
    e.preventDefault();
    var np = document.getElementById('newPassword').value;
    var cp = document.getElementById('confirmPassword').value;
    if (np !== cp) {
        alert('New password and confirm password do not match.');
        return false;
    }
    alert('Password updated successfully! You will be logged out.');
    window.location = 'login.jsp';
}
