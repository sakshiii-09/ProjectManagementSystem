package com.adda.pts.model;

/**
 * Model class representing a Task.
 */
public class Task {

    private int    taskId;
    private String taskName;
    private String description;
    private String projectName;      // FK by name
    private String assigneeName;     // FK by name
    private String priority;         // High | Medium | Low
    private String status;           // Not Started | In Progress | On Hold | Completed | Overdue
    private String startDate;        // VARCHAR yyyy-MM-dd
    private String dueDate;          // VARCHAR yyyy-MM-dd
    private int    progress;         // 0-100

    // ─── Constructors ────────────────────────────────────────────────────────

    public Task() {}

    public Task(int taskId, String taskName, String description,
                String projectName, String assigneeName, String priority,
                String status, String startDate, String dueDate, int progress) {
        this.taskId       = taskId;
        this.taskName     = taskName;
        this.description  = description;
        this.projectName  = projectName;
        this.assigneeName = assigneeName;
        this.priority     = priority;
        this.status       = status;
        this.startDate    = startDate;
        this.dueDate      = dueDate;
        this.progress     = progress;
    }

    // ─── Getters & Setters ───────────────────────────────────────────────────

    public int    getTaskId()                  { return taskId; }
    public void   setTaskId(int v)             { this.taskId = v; }

    public String getTaskName()                { return taskName; }
    public void   setTaskName(String v)        { this.taskName = v; }

    public String getDescription()             { return description; }
    public void   setDescription(String v)     { this.description = v; }

    public String getProjectName()             { return projectName; }
    public void   setProjectName(String v)     { this.projectName = v; }

    public String getAssigneeName()            { return assigneeName; }
    public void   setAssigneeName(String v)    { this.assigneeName = v; }

    public String getPriority()                { return priority; }
    public void   setPriority(String v)        { this.priority = v; }

    public String getStatus()                  { return status; }
    public void   setStatus(String v)          { this.status = v; }

    public String getStartDate()               { return startDate; }
    public void   setStartDate(String v)       { this.startDate = v; }

    public String getDueDate()                 { return dueDate; }
    public void   setDueDate(String v)         { this.dueDate = v; }

    public int    getProgress()                { return progress; }
    public void   setProgress(int v)           { this.progress = v; }

    @Override
    public String toString() {
        return "Task{taskId=" + taskId + ", taskName='" + taskName +
               "', status='" + status + "', progress=" + progress + "}";
    }
}
