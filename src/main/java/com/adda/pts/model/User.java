package com.adda.pts.model;

/**
 * Model class representing a system User.
 */
public class User {

    private int    userId;
    private String username;
    private String fullName;
    private String email;
    private String password;          // stored as hashed value
    private String role;              // ROLE_ADMIN | ROLE_MANAGER | ROLE_EMPLOYEE
    private String empName;           // linked employee name
    private String empCode;           // linked employee code
    private String status;            // Active | Inactive
    private String lastLogin;         // display string (read-only from DB)

    // ─── Constructors ────────────────────────────────────────────────────────

    public User() {}

    public User(int userId, String username, String fullName, String email,
                String password, String role, String empName, String empCode,
                String status) {
        this.userId   = userId;
        this.username = username;
        this.fullName = fullName;
        this.email    = email;
        this.password = password;
        this.role     = role;
        this.empName  = empName;
        this.empCode  = empCode;
        this.status   = status;
    }

    // ─── Getters & Setters ───────────────────────────────────────────────────

    public int    getUserId()               { return userId;   }
    public void   setUserId(int userId)     { this.userId = userId; }

    public String getUsername()             { return username; }
    public void   setUsername(String v)     { this.username = v; }

    public String getFullName()             { return fullName; }
    public void   setFullName(String v)     { this.fullName = v; }

    public String getEmail()                { return email; }
    public void   setEmail(String v)        { this.email = v; }

    public String getPassword()             { return password; }
    public void   setPassword(String v)     { this.password = v; }

    public String getRole()                 { return role; }
    public void   setRole(String v)         { this.role = v; }

    public String getEmpName()              { return empName; }
    public void   setEmpName(String v)      { this.empName = v; }

    public String getEmpCode()              { return empCode; }
    public void   setEmpCode(String v)      { this.empCode = v; }

    public String getStatus()               { return status; }
    public void   setStatus(String v)       { this.status = v; }

    public String getLastLogin()            { return lastLogin; }
    public void   setLastLogin(String v)    { this.lastLogin = v; }

    @Override
    public String toString() {
        return "User{userId=" + userId + ", username='" + username +
               "', role='" + role + "', status='" + status + "'}";
    }
}
