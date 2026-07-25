package com.adda.pts.service.impl;

import com.adda.pts.dao.EmployeeDao;
import com.adda.pts.dao.impl.EmployeeDaoImpl;
import com.adda.pts.model.Employee;
import com.adda.pts.service.EmployeeService;

import java.sql.SQLException;
import java.util.List;

/**
 * Business-logic implementation of EmployeeService.
 *
 * Responsibilities:
 *  - Validates required fields
 *  - Checks uniqueness of empCode and email
 *  - Delegates persistence to EmployeeDao
 */
public class EmployeeServiceImpl implements EmployeeService {

    private final EmployeeDao employeeDao;

    public EmployeeServiceImpl() {
        this.employeeDao = new EmployeeDaoImpl();
    }

    // ─── Service methods ─────────────────────────────────────────────────────

    @Override
    public int addEmployee(Employee emp) throws SQLException {

        // Required field validation
        if (isBlank(emp.getEmpCode()))      throw new IllegalArgumentException("Employee code is required.");
        if (isBlank(emp.getEmpName()))      throw new IllegalArgumentException("Employee name is required.");
        if (isBlank(emp.getEmail()))        throw new IllegalArgumentException("Email is required.");
        if (isBlank(emp.getMobile()))       throw new IllegalArgumentException("Mobile number is required.");
        if (isBlank(emp.getDepartment()))   throw new IllegalArgumentException("Department is required.");
        if (isBlank(emp.getDesignation()))  throw new IllegalArgumentException("Designation is required.");
        if (isBlank(emp.getJoiningDate()))  throw new IllegalArgumentException("Joining date is required.");

        // Uniqueness checks
        if (employeeDao.isEmpCodeExists(emp.getEmpCode()))
            throw new IllegalArgumentException("Employee code '" + emp.getEmpCode() + "' already exists.");
        if (employeeDao.isEmailExists(emp.getEmail()))
            throw new IllegalArgumentException("Email '" + emp.getEmail() + "' is already registered.");

        // Default status
        if (isBlank(emp.getStatus())) emp.setStatus("Active");

        return employeeDao.addEmployee(emp);
    }

    @Override
    public boolean updateEmployee(Employee emp) throws SQLException {

        if (emp.getEmpId() <= 0)            throw new IllegalArgumentException("Invalid employee ID.");
        if (isBlank(emp.getEmpName()))      throw new IllegalArgumentException("Employee name is required.");
        if (isBlank(emp.getEmail()))        throw new IllegalArgumentException("Email is required.");
        if (isBlank(emp.getMobile()))       throw new IllegalArgumentException("Mobile number is required.");
        if (isBlank(emp.getDepartment()))   throw new IllegalArgumentException("Department is required.");
        if (isBlank(emp.getDesignation()))  throw new IllegalArgumentException("Designation is required.");
        if (isBlank(emp.getJoiningDate()))  throw new IllegalArgumentException("Joining date is required.");

        return employeeDao.updateEmployee(emp);
    }

    @Override
    public boolean deleteEmployee(int empId) throws SQLException {
        if (empId <= 0) throw new IllegalArgumentException("Invalid employee ID.");
        return employeeDao.deleteEmployee(empId);
    }

    @Override
    public Employee getEmployeeById(int empId) throws SQLException {
        return employeeDao.getEmployeeById(empId);
    }

    @Override
    public List<Employee> getAllEmployees() throws SQLException {
        return employeeDao.getAllEmployees();
    }

    // ─── Helper ──────────────────────────────────────────────────────────────

    private boolean isBlank(String s) {
        return s == null || s.isBlank();
    }
}
