/**
 * PTS - Project Tracking System
 * Login Page Scripts
 * File: assets/js/login.js
 */

/* =============================================
   PASSWORD VISIBILITY TOGGLE
   ============================================= */
function togglePassword() {
    const pwd  = document.getElementById('password');
    const icon = document.getElementById('eyeIcon');

    if (pwd.type === 'password') {
        pwd.type = 'text';
        // Eye-off icon (password visible)
        icon.innerHTML = `
            <path d="M17.94 17.94A10.07 10.07 0 0 1 12 20c-7 0-11-8-11-8a18.45 18.45 0 0 1 5.06-5.94"></path>
            <path d="M9.9 4.24A9.12 9.12 0 0 1 12 4c7 0 11 8 11 8a18.5 18.5 0 0 1-2.16 3.19"></path>
            <line x1="1" y1="1" x2="23" y2="23"></line>`;
    } else {
        pwd.type = 'password';
        // Eye icon (password hidden)
        icon.innerHTML = `
            <path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"></path>
            <circle cx="12" cy="12" r="3"></circle>`;
    }
}

/* =============================================
   FORM VALIDATION
   ============================================= */
function validateForm() {
    const username = document.getElementById('username').value.trim();
    const password = document.getElementById('password').value.trim();
    const errorAlert = document.getElementById('errorAlert');

    if (!username || !password) {
        showError('Please enter both username and password.');
        return false;
    }

    hideError();
    return true;
}

/* =============================================
   ALERT HELPERS
   ============================================= */
function showError(message) {
    const errorAlert = document.getElementById('errorAlert');
    errorAlert.textContent = message;
    errorAlert.style.display = 'block';
}

function hideError() {
    const errorAlert = document.getElementById('errorAlert');
    errorAlert.style.display = 'none';
}

/* =============================================
   INIT — runs after DOM is ready
   ============================================= */
document.addEventListener('DOMContentLoaded', function () {

    // Clear error when user starts typing
    const inputs = document.querySelectorAll('.form-control');
    inputs.forEach(function (input) {
        input.addEventListener('input', hideError);
    });

    // Allow pressing Enter anywhere in form to submit
    document.querySelector('.login-form').addEventListener('keydown', function (e) {
        if (e.key === 'Enter') {
            e.preventDefault();
            if (validateForm()) {
                this.submit();
            }
        }
    });
});
