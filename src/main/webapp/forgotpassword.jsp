<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>PTS - Forgot Password</title>
    <link rel="stylesheet" href="assets/css/forgotpassword.css">
</head>
<body>

<div class="fp-wrapper">
    <div class="fp-card">

        <!-- ===== BANNER ===== -->
        <div class="fp-banner">
            <div class="fp-banner-logo">&#128200;</div>
            <div class="fp-banner-text">
                <h2>PTS</h2>
                <p>Project Tracking System</p>
            </div>
        </div>

        <!-- ===== STEP INDICATORS ===== -->
        <div class="fp-steps">
            <div class="fp-step active" id="indicator1">
                <div class="fp-step-circle">1</div>
                <div class="fp-step-label">Email</div>
            </div>
            <div class="fp-step" id="indicator2">
                <div class="fp-step-circle">2</div>
                <div class="fp-step-label">Verify OTP</div>
            </div>
            <div class="fp-step" id="indicator3">
                <div class="fp-step-circle">3</div>
                <div class="fp-step-label">New Password</div>
            </div>
            <div class="fp-step" id="indicator4">
                <div class="fp-step-circle">&#10003;</div>
                <div class="fp-step-label">Done</div>
            </div>
        </div>

        <!-- ===== CARD BODY ===== -->
        <div class="fp-body">

            <!-- =========================================
                 STEP 1 — Enter Email
                 ========================================= -->
            <div class="fp-step-panel active" id="step1">

                <div class="fp-icon-wrap blue">&#128274;</div>
                <div class="fp-heading">Forgot Password?</div>
                <div class="fp-subtext">
                    No worries! Enter your registered email address and we'll send you a 6-digit OTP to reset your password.
                </div>

                <div id="alertStep1" class="fp-alert"></div>

                <div class="fp-form-group">
                    <label class="fp-label" for="fpEmail">Email Address</label>
                    <div class="fp-input-wrap">
                        <span class="fp-input-icon">&#9993;</span>
                        <input type="email" id="fpEmail" class="fp-input"
                               placeholder="Enter your registered email"
                               autocomplete="email">
                    </div>
                    <div class="fp-field-error" id="emailError"></div>
                </div>

                <button class="fp-btn" onclick="submitEmail()">
                    &#128231; Send OTP
                </button>

                <div class="fp-back">
                    <a href="login.jsp">&#8592; Back to Login</a>
                </div>

            </div><!-- /step1 -->

            <!-- =========================================
                 STEP 2 — OTP Verification
                 ========================================= -->
            <div class="fp-step-panel" id="step2">

                <div class="fp-icon-wrap blue">&#128241;</div>
                <div class="fp-heading">Enter OTP</div>
                <div class="fp-subtext">
                    We've sent a 6-digit OTP to<br>
                    <strong id="sentEmailDisplay">your email</strong>.<br>
                    Please check your inbox.
                </div>

                <div id="alertStep2" class="fp-alert"></div>

                <!-- OTP boxes -->
                <div class="otp-row">
                    <input type="text" class="otp-input" maxlength="1" inputmode="numeric" autocomplete="one-time-code" aria-label="OTP digit 1">
                    <input type="text" class="otp-input" maxlength="1" inputmode="numeric" aria-label="OTP digit 2">
                    <input type="text" class="otp-input" maxlength="1" inputmode="numeric" aria-label="OTP digit 3">
                    <input type="text" class="otp-input" maxlength="1" inputmode="numeric" aria-label="OTP digit 4">
                    <input type="text" class="otp-input" maxlength="1" inputmode="numeric" aria-label="OTP digit 5">
                    <input type="text" class="otp-input" maxlength="1" inputmode="numeric" aria-label="OTP digit 6">
                </div>
                <div class="otp-hint">Enter the 6-digit code sent to your email</div>

                <button class="fp-btn" onclick="verifyOtp()">
                    &#10003; Verify OTP
                </button>

                <div class="otp-resend">
                    Didn't receive it?
                    <a onclick="resendOtp()">Resend OTP</a>
                    &nbsp;
                    <span class="otp-timer">&#128336; <span id="otpTimer">2:00</span></span>
                </div>

                <div class="fp-back" style="margin-top:16px;">
                    <a href="javascript:void(0)" onclick="goToStep(1)">&#8592; Change Email</a>
                </div>

            </div><!-- /step2 -->

            <!-- =========================================
                 STEP 3 — New Password
                 ========================================= -->
            <div class="fp-step-panel" id="step3">

                <div class="fp-icon-wrap purple">&#128272;</div>
                <div class="fp-heading">Set New Password</div>
                <div class="fp-subtext">
                    Create a strong password that you haven't used before.
                </div>

                <div id="alertStep3" class="fp-alert"></div>

                <!-- New Password -->
                <div class="fp-form-group">
                    <label class="fp-label" for="fpNewPw">New Password</label>
                    <div class="fp-input-wrap">
                        <span class="fp-input-icon">&#128274;</span>
                        <input type="password" id="fpNewPw" class="fp-input"
                               placeholder="Enter new password" autocomplete="new-password">
                        <button type="button" class="fp-toggle-pw" onclick="toggleFpPw('fpNewPw','eyeNew')" aria-label="Show password">
                            <svg id="eyeNew" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                                <path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"></path>
                                <circle cx="12" cy="12" r="3"></circle>
                            </svg>
                        </button>
                    </div>
                    <div class="fp-field-error" id="newPwError"></div>

                    <!-- Strength meter -->
                    <div class="strength-row">
                        <div class="strength-seg" id="seg1"></div>
                        <div class="strength-seg" id="seg2"></div>
                        <div class="strength-seg" id="seg3"></div>
                        <div class="strength-seg" id="seg4"></div>
                        <div class="strength-seg" id="seg5"></div>
                    </div>
                    <div class="strength-label-row">
                        <span style="font-size:12px;color:#9ca3af;">Password Strength</span>
                        <span class="strength-text" id="strengthText"></span>
                    </div>

                    <!-- Rules -->
                    <div class="pw-rules">
                        <div class="pw-rule" id="rule1"><span class="rule-icon">⭕</span> At least 8 characters</div>
                        <div class="pw-rule" id="rule2"><span class="rule-icon">⭕</span> Uppercase (A-Z)</div>
                        <div class="pw-rule" id="rule3"><span class="rule-icon">⭕</span> Lowercase (a-z)</div>
                        <div class="pw-rule" id="rule4"><span class="rule-icon">⭕</span> Number (0-9)</div>
                        <div class="pw-rule" id="rule5"><span class="rule-icon">⭕</span> Special (!@#$%^&amp;*)</div>
                    </div>
                </div>

                <!-- Confirm Password -->
                <div class="fp-form-group">
                    <label class="fp-label" for="fpConfPw">Confirm New Password</label>
                    <div class="fp-input-wrap">
                        <span class="fp-input-icon">&#128274;</span>
                        <input type="password" id="fpConfPw" class="fp-input"
                               placeholder="Confirm your new password" autocomplete="new-password">
                        <button type="button" class="fp-toggle-pw" onclick="toggleFpPw('fpConfPw','eyeConf')" aria-label="Show confirm password">
                            <svg id="eyeConf" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                                <path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"></path>
                                <circle cx="12" cy="12" r="3"></circle>
                            </svg>
                        </button>
                    </div>
                    <div class="fp-field-error" id="confPwError"></div>
                </div>

                <button class="fp-btn green-btn" onclick="submitNewPassword()">
                    &#128272; Reset Password
                </button>

                <div class="fp-back">
                    <a href="javascript:void(0)" onclick="goToStep(2)">&#8592; Back to OTP</a>
                </div>

            </div><!-- /step3 -->

            <!-- =========================================
                 STEP 4 — Success
                 ========================================= -->
            <div class="fp-step-panel" id="step4">

                <div class="fp-success-icon">&#10003;</div>
                <div class="fp-heading">Password Reset!</div>
                <div class="fp-subtext" style="margin-bottom:10px;">
                    Your password has been reset successfully.<br>
                    You can now login with your new password.
                </div>

                <div class="fp-alert success show" style="margin-bottom:24px;">
                    <span>&#10004;</span>
                    <span>Password changed successfully for <strong id="successEmail"></strong></span>
                </div>

                <a href="login.jsp">
                    <button class="fp-btn" style="margin-bottom:0;">
                        &#128682; Go to Login
                    </button>
                </a>

            </div><!-- /step4 -->

        </div><!-- /fp-body -->
    </div><!-- /fp-card -->
</div><!-- /fp-wrapper -->

<footer>
    &copy; 2025 Project Tracking System. All rights reserved.
</footer>

<!-- Show success email on step 4 -->
<script>
    // Patch goToStep to populate success email
    var _origGoToStep = null;
    document.addEventListener('DOMContentLoaded', function () {
        _origGoToStep = goToStep;
        goToStep = function (step) {
            _origGoToStep(step);
            if (step === 4) {
                var el = document.getElementById('successEmail');
                if (el) el.textContent = FP.email;
            }
        };
    });
</script>
<script src="assets/js/forgotpassword.js"></script>

</body>
</html>
