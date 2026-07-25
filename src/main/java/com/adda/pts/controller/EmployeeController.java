package com.adda.pts.controller;

import com.adda.pts.model.Employee;
import com.adda.pts.service.EmployeeService;
import com.adda.pts.service.impl.EmployeeServiceImpl;
import com.adda.pts.service.ActivityLogService;
import com.adda.pts.service.impl.ActivityLogServiceImpl;
import jakarta.servlet.http.HttpSession;

import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.io.PrintWriter;
import java.sql.SQLException;
import java.util.List;

/**
 * Servlet controller for Employee CRUD operations.
 *
 * URL mapping : /Employee
 *
 * GET  ?action=list              → JSON array of all employees
 * GET  ?action=get&empId=n       → JSON of single employee
 * POST ?action=add               → add new employee
 * POST ?action=edit              → update existing employee
 * POST ?action=delete            → delete employee
 */
public class EmployeeController extends HttpServlet {

    private static final long serialVersionUID = 1L;
    private EmployeeService employeeService;
    private ActivityLogService logService;

    @Override
    public void init() throws ServletException {
        employeeService = new EmployeeServiceImpl();
        logService      = new ActivityLogServiceImpl();
    }

    // helper
    private void log(HttpServletRequest req, String action, String desc, String status) {
        HttpSession s = req.getSession(false);
        String user = s != null && s.getAttribute("username") != null ? (String)s.getAttribute("username") : "system";
        String name = s != null && s.getAttribute("fullName") != null ? (String)s.getAttribute("fullName") : "System";
        logService.log(user, name, "Employee", action, desc, req.getRemoteAddr(), status);
    }

    // ─── GET (delegates to POST for action-based requests) ───────────────────

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String action = req.getParameter("action");
        resp.setContentType("application/json");
        resp.setCharacterEncoding("UTF-8");
        PrintWriter out = resp.getWriter();

        try {
            if ("list".equals(action)) {
                List<Employee> employees = employeeService.getAllEmployees();
                out.print(employeesToJson(employees));
            } else if ("get".equals(action)) {
                int empId    = parseId(req.getParameter("empId"));
                Employee emp = employeeService.getEmployeeById(empId);
                out.print(emp != null ? employeeToJson(emp) : "{\"error\":\"Employee not found\"}");
            } else {
                // Fallback: treat as POST (handles cases where browser issues GET)
                doPost(req, resp);
            }
        } catch (SQLException e) {
            resp.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            out.print("{\"error\":\"Database error: " + escape(e.getMessage()) + "\"}");
        }
    }

    // ─── POST ────────────────────────────────────────────────────────────────

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        req.setCharacterEncoding("UTF-8");
        resp.setContentType("application/json");
        resp.setCharacterEncoding("UTF-8");

        String action = req.getParameter("action");
        PrintWriter out = resp.getWriter();

        try {
            switch (action == null ? "" : action) {

                case "add": {
                    Employee emp = buildEmployeeFromRequest(req);
                    int newId    = employeeService.addEmployee(emp);
                    if (newId > 0) {
                        log(req, "Created", "Added employee: " + emp.getEmpName(), "Success");
                        out.print("{\"success\":true,\"empId\":" + newId + ",\"message\":\"Employee added successfully.\"}");
                    } else {
                        log(req, "Created", "Failed to add employee: " + emp.getEmpName(), "Failed");
                        resp.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
                        out.print("{\"success\":false,\"message\":\"Failed to add employee.\"}");
                    }
                    break;
                }
                case "edit": {
                    Employee emp     = buildEmployeeFromRequest(req);
                    emp.setEmpId(parseId(req.getParameter("empId")));
                    boolean updated  = employeeService.updateEmployee(emp);
                    log(req, "Updated", "Updated employee: " + emp.getEmpName(), updated ? "Success" : "Failed");
                    out.print(updated
                        ? "{\"success\":true,\"message\":\"Employee updated successfully.\"}"
                        : "{\"success\":false,\"message\":\"Update failed — employee not found.\"}");
                    break;
                }
                case "delete": {
                    int empId    = parseId(req.getParameter("empId"));
                    boolean del  = employeeService.deleteEmployee(empId);
                    log(req, "Deleted", "Deleted employee ID: " + empId, del ? "Success" : "Failed");
                    out.print(del
                        ? "{\"success\":true,\"message\":\"Employee deleted successfully.\"}"
                        : "{\"success\":false,\"message\":\"Delete failed — employee not found.\"}");
                    break;
                }

                default:
                    out.print("{\"error\":\"Unknown action\"}");
            }

        } catch (IllegalArgumentException e) {
            resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            out.print("{\"success\":false,\"message\":\"" + escape(e.getMessage()) + "\"}");

        } catch (SQLException e) {
            resp.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            out.print("{\"success\":false,\"message\":\"Database error: " + escape(e.getMessage()) + "\"}");
        }
    }

    // ─── Helpers ─────────────────────────────────────────────────────────────

    /** Reads form parameters and builds an Employee object. */
    private Employee buildEmployeeFromRequest(HttpServletRequest req) {
        Employee emp = new Employee();
        emp.setEmpCode    (req.getParameter("empCode"));
        emp.setEmpName    (req.getParameter("empName"));
        emp.setEmail      (req.getParameter("empEmail"));
        emp.setMobile     (req.getParameter("empMobile"));
        emp.setDob        (req.getParameter("empDOB"));
        emp.setGender     (req.getParameter("empGender"));
        emp.setDepartment (req.getParameter("empDept"));
        emp.setDesignation(req.getParameter("empDesig"));
        emp.setJoiningDate(req.getParameter("empJoining"));
        emp.setAddress    (req.getParameter("empAddress"));
        // checkbox: empStatus present = Active, absent = Inactive
        String statusParam = req.getParameter("empStatus");
        emp.setStatus("Active".equalsIgnoreCase(statusParam) ? "Active" : "Inactive");
        return emp;
    }

    /** Safely parse an integer ID. */
    private int parseId(String value) {
        try {
            return Integer.parseInt(value);
        } catch (NumberFormatException e) {
            throw new IllegalArgumentException("Invalid ID: " + value);
        }
    }

    /** Escapes characters unsafe inside a JSON string. */
    private String escape(String s) {
        if (s == null) return "";
        return s.replace("\\", "\\\\")
                .replace("\"", "\\\"")
                .replace("\n", "\\n")
                .replace("\r", "\\r");
    }

    /** Converts a single Employee to a JSON object string. */
    private String employeeToJson(Employee e) {
        return "{" +
            "\"empId\":"         + e.getEmpId()                      + "," +
            "\"empCode\":\""     + escape(e.getEmpCode())            + "\"," +
            "\"empName\":\""     + escape(e.getEmpName())            + "\"," +
            "\"email\":\""       + escape(e.getEmail())              + "\"," +
            "\"mobile\":\""      + escape(e.getMobile())             + "\"," +
            "\"dob\":\""         + escape(e.getDob())                + "\"," +
            "\"gender\":\""      + escape(e.getGender())             + "\"," +
            "\"department\":\""  + escape(e.getDepartment())         + "\"," +
            "\"designation\":\"" + escape(e.getDesignation())        + "\"," +
            "\"joiningDate\":\"" + escape(e.getJoiningDate())        + "\"," +
            "\"address\":\""     + escape(e.getAddress())            + "\"," +
            "\"status\":\""      + escape(e.getStatus())             + "\"" +
        "}";
    }

    /** Converts a list of Employees to a JSON array string. */
    private String employeesToJson(List<Employee> list) {
        StringBuilder sb = new StringBuilder("[");
        for (int i = 0; i < list.size(); i++) {
            if (i > 0) sb.append(",");
            sb.append(employeeToJson(list.get(i)));
        }
        sb.append("]");
        return sb.toString();
    }
}
