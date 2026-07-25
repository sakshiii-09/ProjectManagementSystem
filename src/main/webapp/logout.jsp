<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>PTS - Logout</title>
    <link rel="stylesheet" href="assets/css/common.css">
    <link rel="stylesheet" href="assets/css/pages.css">
</head>
<body>

<%@ include file="includes/sidebar.jsp" %>
<%@ include file="includes/topbar.jsp" %>

<main class="main-content" id="mainContent">
    <div style="opacity:0.35;pointer-events:none;">
        <div class="page-header">
            <div class="page-header-left"><h1>Dashboard</h1></div>
        </div>
    </div>
</main>

<!-- Logout Confirmation Modal -->
<div class="modal-overlay" id="logoutModal" style="display:flex;">
    <div class="modal-box">
        <div class="modal-icon-wrap">&#128682;</div>
        <div class="modal-title">Logout</div>
        <div class="modal-subtitle">Are you sure you want to logout?</div>
        <div class="modal-info">
            <span class="modal-info-icon">&#9432;</span>
            For your security, please logout when you are done accessing the system.
        </div>
        <div class="modal-actions">
            <button class="btn-cancel" onclick="window.history.back()">Cancel</button>
            <button class="btn-logout-confirm" onclick="window.location.href='Login?action=logout'">
                &#128682; Logout
            </button>
        </div>
    </div>
</div>

<script src="assets/js/common.js"></script>
</body>
</html>
