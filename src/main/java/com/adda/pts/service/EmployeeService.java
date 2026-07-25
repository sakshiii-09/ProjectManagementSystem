package com.adda.pts.service;

import com.adda.pts.model.Employee;
import java.sql.SQLException;
import java.util.List;

/**
 * Service interface for Employee business logic.
 */
public interface EmployeeService {

    /**
     * Add a new employee.
     * Validates required fields and uniqueness of empCode and email.
     * Returns generated empId, or -1 on failure.
     */
    int addEmployee(Employee emp) throws SQLException;

    /**
     * Update an existing employee.
     * empCode cannot be changed after creation.
     * Returns true on success.
     */
    boolean updateEmployee(Employee emp) throws SQLException;

    /**
     * Delete an employee by ID.
     * Returns true on success.
     */
    boolean deleteEmployee(int empId) throws SQLException;

    /** Fetch a single employee by primary key. */
    Employee getEmployeeById(int empId) throws SQLException;

    /** Fetch all employees. */
    List<Employee> getAllEmployees() throws SQLException;
}
