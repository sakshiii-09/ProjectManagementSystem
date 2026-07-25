/**
 * PTS - Forgot Password Page Scripts
 * File: assets/js/forgotpassword.js
 */

/* =============================================
   STATE
   ============================================= */
var FP = {
    currentStep : 1,
    email       : '',
    timerHandle : null,
    timerSecs   : 120
};

/* =============================================
   STEP NAVIGATION
   ============================================= */
function goToStep(step) {
    // Update panels
    document.querySelectorAll('.fp-step-panel').forEach(function (p) {
        p.classList.remove('active');
    });
    var panel = document.getElementById('step' + step);
    if (panel) panel.classList.add('active');

    // Update step indicators
    document.querySelectorAll('.fp-step').forEach(function (el, i) {
        var num = i + 1;
        el.classList.remove('active', 'done');
        if (num < step)  el.classList.add('done');
        if (num === step) el.classList.add('active');
    });

    FP.currentStep = step;
    hideAlert('alertStep' + step);
}

/* =============================================
   STEP 1 — EMAIL SUBMIT  (calls backend)
   ============================================= */
function submitEmail() {
    var emailInput = document.getElementById('fpEmail');
    var val = emailInput.value.trim();

    if (!val) { showFieldError('fpEmail','emailError','Email address is required.'); return; }
    if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(val)) {
        showFieldError('fpEmail','emailError','Please enter a valid email address.'); return;
    }
    clearFieldError('fpEmail','emailError');

    var ctx = window.location.pathname.split('/').slice(0,-1).join('/');
    fetch(ctx + '/ForgotPassword', {
        method:'POST', headers:{'Content-Type':'application/x-www-form-urlencoded'},
        body:'action=verifyEmail&email='+encodeURIComponent(val)
    })
    .then(function(r){ return r.json(); })
    .then(function(res){
        if (res.success) {
            FP.email = val;
            document.getElementById('sentEmailDisplay').textContent = val;
            // Demo: show OTP in alert so it can be tested without email server
            if (res.demo_otp) {
                showAlert('alertStep1','success',
                    '\u2714 OTP sent! (Demo mode — OTP: <strong>'+res.demo_otp+'</strong>)');
                setTimeout(function(){ goToStep(2); startTimer(); }, 1200);
            } else {
                goToStep(2); startTimer();
            }
        } else {
            showAlert('alertStep1','error','\u26A0 '+res.message);
        }
    })
    .catch(function(){ showAlert('alertStep1','error','\u26A0 Network error. Please try again.'); });
}

/* =============================================
   STEP 2 — OTP VERIFICATION
   ============================================= */
function initOtpInputs() {
    var inputs = document.querySelectorAll('.otp-input');
    inputs.forEach(function (inp, i) {
        inp.addEventListener('input', function () {
            this.value = this.value.replace(/\D/g, '').slice(-1);
            if (this.value && i < inputs.length - 1) {
                inputs[i + 1].focus();
            }
            this.classList.toggle('filled', !!this.value);
            this.classList.remove('error');
        });
        inp.addEventListener('keydown', function (e) {
            if (e.key === 'Backspace' && !this.value && i > 0) {
                inputs[i - 1].focus();
                inputs[i - 1].value = '';
                inputs[i - 1].classList.remove('filled');
            }
        });
        inp.addEventListener('paste', function (e) {
            e.preventDefault();
            var text = (e.clipboardData || window.clipboardData).getData('text').replace(/\D/g,'').slice(0,6);
            text.split('').forEach(function (ch, j) {
                if (inputs[j]) {
                    inputs[j].value = ch;
                    inputs[j].classList.add('filled');
                }
            });
            var nextEmpty = Array.from(inputs).findIndex(function (n) { return !n.value; });
            if (nextEmpty >= 0) inputs[nextEmpty].focus();
            else inputs[inputs.length - 1].focus();
        });
    });
}

function getOtpValue() {
    return Array.from(document.querySelectorAll('.otp-input'))
                .map(function (i) { return i.value; })
                .join('');
}

function verifyOtp() {
    var otp = getOtpValue();
    var inputs = document.querySelectorAll('.otp-input');

    if (otp.length < 6) {
        inputs.forEach(function (i) { if (!i.value) i.classList.add('error'); });
        showAlert('alertStep2', 'error', '&#9888; Please enter the complete 6-digit OTP.');
        return;
    }

    var ctx = window.location.pathname.split('/').slice(0,-1).join('/');
    fetch(ctx + '/ForgotPassword', {
        method:'POST', headers:{'Content-Type':'application/x-www-form-urlencoded'},
        body:'action=verifyOtp&otp='+encodeURIComponent(otp)
    })
    .then(function(r){ return r.json(); })
    .then(function(res){
        if (res.success) {
            hideAlert('alertStep2');
            inputs.forEach(function(i){ i.classList.remove('error'); i.classList.add('filled'); });
            clearInterval(FP.timerHandle);
            goToStep(3);
        } else {
            inputs.forEach(function(i){ i.classList.add('error'); });
            showAlert('alertStep2','error','\u26A0 '+res.message);
        }
    })
    .catch(function(){ showAlert('alertStep2','error','\u26A0 Network error. Please try again.'); });
}

/* ===== OTP Timer ===== */
function startTimer() {
    FP.timerSecs = 120;
    clearInterval(FP.timerHandle);
    updateTimerDisplay();
    FP.timerHandle = setInterval(function () {
        FP.timerSecs--;
        updateTimerDisplay();
        if (FP.timerSecs <= 0) {
            clearInterval(FP.timerHandle);
            showAlert('alertStep2', 'info', '&#9432; OTP has expired. Please request a new one.');
        }
    }, 1000);
}

function updateTimerDisplay() {
    var el = document.getElementById('otpTimer');
    if (!el) return;
    var m = Math.floor(FP.timerSecs / 60);
    var s = FP.timerSecs % 60;
    el.textContent = m + ':' + (s < 10 ? '0' : '') + s;
}

function resendOtp() {
    if (FP.timerSecs > 0) return;
    document.querySelectorAll('.otp-input').forEach(function (i) {
        i.value = ''; i.classList.remove('filled', 'error');
    });
    hideAlert('alertStep2');

    var ctx = window.location.pathname.split('/').slice(0,-1).join('/');
    fetch(ctx + '/ForgotPassword', {
        method:'POST', headers:{'Content-Type':'application/x-www-form-urlencoded'},
        body:'action=verifyEmail&email='+encodeURIComponent(FP.email)
    })
    .then(function(r){ return r.json(); })
    .then(function(res){
        if (res.success) {
            var msg = '\u2714 New OTP sent to ' + FP.email;
            if (res.demo_otp) msg += ' (Demo OTP: <strong>'+res.demo_otp+'</strong>)';
            showAlert('alertStep2','success', msg);
            startTimer();
        } else {
            showAlert('alertStep2','error','\u26A0 '+res.message);
        }
    })
    .catch(function(){ showAlert('alertStep2','error','\u26A0 Network error.'); });
}

/* =============================================
   STEP 3 — NEW PASSWORD
   ============================================= */
function checkNewPasswordStrength(val) {
    var rules = [
        { id: 'rule1', ok: val.length >= 8       },
        { id: 'rule2', ok: /[A-Z]/.test(val)     },
        { id: 'rule3', ok: /[a-z]/.test(val)     },
        { id: 'rule4', ok: /[0-9]/.test(val)     },
        { id: 'rule5', ok: /[!@#$%^&*]/.test(val)}
    ];

    var passed = rules.filter(function (r) { return r.ok; }).length;

    rules.forEach(function (r) {
        var el = document.getElementById(r.id);
        if (!el) return;
        el.classList.remove('ok','bad');
        el.classList.add(r.ok ? 'ok' : 'bad');
        el.querySelector('.rule-icon').textContent = r.ok ? '✅' : '⭕';
    });

    var segs  = document.querySelectorAll('.strength-seg');
    var colors = ['red','red','orange','yellow','green'];
    var texts  = ['Very Weak','Weak','Fair','Good','Strong'];
    var tColors = ['#ef4444','#ef4444','#f59e0b','#eab308','#22c55e'];

    segs.forEach(function (s, i) {
        s.className = 'strength-seg' + (i < passed && passed > 0 ? ' ' + colors[passed-1] : '');
    });

    var lbl = document.getElementById('strengthText');
    if (lbl) {
        lbl.textContent = passed > 0 ? texts[passed-1] : '';
        lbl.style.color = passed > 0 ? tColors[passed-1] : '#9ca3af';
    }
}

function toggleFpPw(inputId, iconId) {
    var inp  = document.getElementById(inputId);
    var icon = document.getElementById(iconId);
    if (!inp || !icon) return;
    if (inp.type === 'password') {
        inp.type = 'text';
        icon.innerHTML = '<path d="M17.94 17.94A10.07 10.07 0 0 1 12 20c-7 0-11-8-11-8a18.45 18.45 0 0 1 5.06-5.94"></path><path d="M9.9 4.24A9.12 9.12 0 0 1 12 4c7 0 11 8 11 8a18.5 18.5 0 0 1-2.16 3.19"></path><line x1="1" y1="1" x2="23" y2="23"></line>';
    } else {
        inp.type = 'password';
        icon.innerHTML = '<path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"></path><circle cx="12" cy="12" r="3"></circle>';
    }
}

function submitNewPassword() {
    var newPw  = document.getElementById('fpNewPw').value;
    var confPw = document.getElementById('fpConfPw').value;
    var ok = true;

    if (!newPw) {
        showFieldError('fpNewPw', 'newPwError', 'New password is required.');
        ok = false;
    } else if (newPw.length < 8) {
        showFieldError('fpNewPw', 'newPwError', 'Password must be at least 8 characters.');
        ok = false;
    } else {
        clearFieldError('fpNewPw', 'newPwError');
    }

    if (!confPw) {
        showFieldError('fpConfPw', 'confPwError', 'Please confirm your password.');
        ok = false;
    } else if (newPw !== confPw) {
        showFieldError('fpConfPw', 'confPwError', 'Passwords do not match.');
        ok = false;
    } else {
        clearFieldError('fpConfPw', 'confPwError');
    }

    if (!ok) return;

    var ctx = window.location.pathname.split('/').slice(0,-1).join('/');
    fetch(ctx + '/ForgotPassword', {
        method:'POST', headers:{'Content-Type':'application/x-www-form-urlencoded'},
        body:'action=resetPassword'
            +'&newPassword='     + encodeURIComponent(newPw)
            +'&confirmPassword=' + encodeURIComponent(confPw)
    })
    .then(function(r){ return r.json(); })
    .then(function(res){
        if (res.success) {
            goToStep(4);
        } else {
            showAlert('alertStep3','error','\u26A0 '+res.message);
        }
    })
    .catch(function(){ showAlert('alertStep3','error','\u26A0 Network error. Please try again.'); });
}

/* =============================================
   HELPERS
   ============================================= */
function showFieldError(inputId, errorId, msg) {
    var inp = document.getElementById(inputId);
    var err = document.getElementById(errorId);
    if (inp) { inp.closest('.fp-input-wrap') && inp.closest('.fp-input-wrap').classList.add('error-border'); }
    if (err) { err.textContent = msg; err.style.display = 'block'; }
}

function clearFieldError(inputId, errorId) {
    var inp = document.getElementById(inputId);
    var err = document.getElementById(errorId);
    if (inp) { inp.closest('.fp-input-wrap') && inp.closest('.fp-input-wrap').classList.remove('error-border'); }
    if (err) { err.style.display = 'none'; }
}

function showAlert(id, type, html) {
    var el = document.getElementById(id);
    if (!el) return;
    el.className = 'fp-alert ' + type + ' show';
    el.innerHTML = '<span>' + (type==='error'?'⚠️':type==='success'?'✅':'ℹ️') + '</span><span>' + html + '</span>';
}

function hideAlert(id) {
    var el = document.getElementById(id);
    if (el) el.className = 'fp-alert';
}

/* =============================================
   INIT
   ============================================= */
document.addEventListener('DOMContentLoaded', function () {
    initOtpInputs();

    // Clear field errors on input
    ['fpEmail','fpNewPw','fpConfPw'].forEach(function (id) {
        var el = document.getElementById(id);
        if (el) {
            el.addEventListener('input', function () {
                var wrap = this.closest('.fp-input-wrap');
                if (wrap) wrap.classList.remove('error-border');
                var errId = this.id + 'Error';
                var errEl = document.getElementById(errId) ||
                            (id === 'fpEmail' ? document.getElementById('emailError') :
                             id === 'fpNewPw' ? document.getElementById('newPwError') :
                             document.getElementById('confPwError'));
                if (errEl) errEl.style.display = 'none';
            });
        }
    });

    // Password strength live check
    var newPwInput = document.getElementById('fpNewPw');
    if (newPwInput) {
        newPwInput.addEventListener('input', function () {
            checkNewPasswordStrength(this.value);
        });
    }

    // Enter key support
    document.addEventListener('keydown', function (e) {
        if (e.key !== 'Enter') return;
        if (FP.currentStep === 1) submitEmail();
        if (FP.currentStep === 2) verifyOtp();
        if (FP.currentStep === 3) submitNewPassword();
    });
});
