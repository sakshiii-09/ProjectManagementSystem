package com.adda.pts.model;

/**
 * Model representing an activity log entry.
 */
public class ActivityLog {

    private int    logId;
    private String username;
    private String fullName;
    private String module;       // Employee | Client | Project | Task | User | Login | System
    private String action;       // Created | Updated | Deleted | Login | Logout | Generated
    private String description;
    private String ipAddress;
    private String status;       // Success | Failed
    private String createdAt;    // datetime string from DB

    public ActivityLog() {}

    // ─── Getters & Setters ───────────────────────────────────────────────────
    public int    getLogId()                { return logId; }
    public void   setLogId(int v)           { this.logId = v; }

    public String getUsername()             { return username; }
    public void   setUsername(String v)     { this.username = v; }

    public String getFullName()             { return fullName; }
    public void   setFullName(String v)     { this.fullName = v; }

    public String getModule()               { return module; }
    public void   setModule(String v)       { this.module = v; }

    public String getAction()               { return action; }
    public void   setAction(String v)       { this.action = v; }

    public String getDescription()          { return description; }
    public void   setDescription(String v)  { this.description = v; }

    public String getIpAddress()            { return ipAddress; }
    public void   setIpAddress(String v)    { this.ipAddress = v; }

    public String getStatus()               { return status; }
    public void   setStatus(String v)       { this.status = v; }

    public String getCreatedAt()            { return createdAt; }
    public void   setCreatedAt(String v)    { this.createdAt = v; }
}
