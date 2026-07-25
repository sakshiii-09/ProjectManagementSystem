package com.adda.pts.model;

/**
 * Model class representing a Project.
 */
public class Project {

    private int    projectId;
    private String projectName;
    private String description;
    private String clientName;       // FK by name (denormalized for simplicity)
    private String managerName;      // FK by name
    private String startDate;        // VARCHAR yyyy-MM-dd
    private String endDate;          // VARCHAR yyyy-MM-dd
    private double budget;
    private String status;           // In Progress | On Hold | Completed | Not Started
    private String priority;         // High | Medium | Low

    // ─── Constructors ────────────────────────────────────────────────────────

    public Project() {}

    public Project(int projectId, String projectName, String description,
                   String clientName, String managerName, String startDate,
                   String endDate, double budget, String status, String priority) {
        this.projectId   = projectId;
        this.projectName = projectName;
        this.description = description;
        this.clientName  = clientName;
        this.managerName = managerName;
        this.startDate   = startDate;
        this.endDate     = endDate;
        this.budget      = budget;
        this.status      = status;
        this.priority    = priority;
    }

    // ─── Getters & Setters ───────────────────────────────────────────────────

    public int    getProjectId()               { return projectId; }
    public void   setProjectId(int v)          { this.projectId = v; }

    public String getProjectName()             { return projectName; }
    public void   setProjectName(String v)     { this.projectName = v; }

    public String getDescription()             { return description; }
    public void   setDescription(String v)     { this.description = v; }

    public String getClientName()              { return clientName; }
    public void   setClientName(String v)      { this.clientName = v; }

    public String getManagerName()             { return managerName; }
    public void   setManagerName(String v)     { this.managerName = v; }

    public String getStartDate()               { return startDate; }
    public void   setStartDate(String v)       { this.startDate = v; }

    public String getEndDate()                 { return endDate; }
    public void   setEndDate(String v)         { this.endDate = v; }

    public double getBudget()                  { return budget; }
    public void   setBudget(double v)          { this.budget = v; }

    public String getStatus()                  { return status; }
    public void   setStatus(String v)          { this.status = v; }

    public String getPriority()                { return priority; }
    public void   setPriority(String v)        { this.priority = v; }

    @Override
    public String toString() {
        return "Project{projectId=" + projectId + ", projectName='" + projectName +
               "', status='" + status + "', priority='" + priority + "'}";
    }
}
