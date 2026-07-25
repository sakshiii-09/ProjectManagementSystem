package com.adda.pts.model;

/**
 * Model class representing an Employee.
 */
public class Employee {

    private int    empId;
    private String empCode;
    private String empName;
    private String email;
    private String mobile;
    private String dob;           // stored as VARCHAR yyyy-MM-dd
    private String gender;        // Male | Female | Other
    private String department;
    private String designation;
    private String joiningDate;   // VARCHAR yyyy-MM-dd
    private String address;
    private String status;        // Active | Inactive

    // ─── Constructors ────────────────────────────────────────────────────────

    public Employee() {}

    public Employee(int empId, String empCode, String empName, String email,
                    String mobile, String department, String designation,
                    String joiningDate, String status) {
        this.empId       = empId;
        this.empCode     = empCode;
        this.empName     = empName;
        this.email       = email;
        this.mobile      = mobile;
        this.department  = department;
        this.designation = designation;
        this.joiningDate = joiningDate;
        this.status      = status;
    }

    // ─── Getters & Setters ───────────────────────────────────────────────────

    public int    getEmpId()                  { return empId; }
    public void   setEmpId(int v)             { this.empId = v; }

    public String getEmpCode()                { return empCode; }
    public void   setEmpCode(String v)        { this.empCode = v; }

    public String getEmpName()                { return empName; }
    public void   setEmpName(String v)        { this.empName = v; }

    public String getEmail()                  { return email; }
    public void   setEmail(String v)          { this.email = v; }

    public String getMobile()                 { return mobile; }
    public void   setMobile(String v)         { this.mobile = v; }

    public String getDob()                    { return dob; }
    public void   setDob(String v)            { this.dob = v; }

    public String getGender()                 { return gender; }
    public void   setGender(String v)         { this.gender = v; }

    public String getDepartment()             { return department; }
    public void   setDepartment(String v)     { this.department = v; }

    public String getDesignation()            { return designation; }
    public void   setDesignation(String v)    { this.designation = v; }

    public String getJoiningDate()            { return joiningDate; }
    public void   setJoiningDate(String v)    { this.joiningDate = v; }

    public String getAddress()                { return address; }
    public void   setAddress(String v)        { this.address = v; }

    public String getStatus()                 { return status; }
    public void   setStatus(String v)         { this.status = v; }

    @Override
    public String toString() {
        return "Employee{empId=" + empId + ", empCode='" + empCode +
               "', empName='" + empName + "', status='" + status + "'}";
    }
}
