package com.adda.pts.model;

/**
 * Model representing an employee's membership on a project team.
 */
public class ProjectTeam {

    private int    teamId;
    private int    projectId;
    private String projectName;
    private int    empId;
    private String empCode;
    private String empName;
    private String department;
    private String designation;
    private String roleInProject;   // Developer | Designer | Tester | DevOps | Analyst | Team Lead | Project Manager
    private String status;          // Active | Inactive | On Leave

    public ProjectTeam() {}

    // ─── Getters & Setters ───────────────────────────────────────────────────

    public int    getTeamId()                   { return teamId; }
    public void   setTeamId(int v)              { this.teamId = v; }

    public int    getProjectId()                { return projectId; }
    public void   setProjectId(int v)           { this.projectId = v; }

    public String getProjectName()              { return projectName; }
    public void   setProjectName(String v)      { this.projectName = v; }

    public int    getEmpId()                    { return empId; }
    public void   setEmpId(int v)               { this.empId = v; }

    public String getEmpCode()                  { return empCode; }
    public void   setEmpCode(String v)          { this.empCode = v; }

    public String getEmpName()                  { return empName; }
    public void   setEmpName(String v)          { this.empName = v; }

    public String getDepartment()               { return department; }
    public void   setDepartment(String v)       { this.department = v; }

    public String getDesignation()              { return designation; }
    public void   setDesignation(String v)      { this.designation = v; }

    public String getRoleInProject()            { return roleInProject; }
    public void   setRoleInProject(String v)    { this.roleInProject = v; }

    public String getStatus()                   { return status; }
    public void   setStatus(String v)           { this.status = v; }
}
