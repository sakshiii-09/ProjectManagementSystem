package com.adda.pts.dao;

import com.adda.pts.model.Employee;
import java.sql.SQLException;
import java.util.List;

/**
 * DAO interface for Employee CRUD operations.
 */
public interface EmployeeDao {

    /** Insert a new employee. Returns generated empId, or -1 on failure. */
    int addEmployee(Employee emp) throws SQLException;

    /** Update an existing employee. Returns true on success. */
    boolean updateEmployee(Employee emp) throws SQLException;

    /** Delete an employee by ID. Returns true on success. */
    boolean deleteEmployee(int empId) throws SQLException;

    /** Fetch a single employee by primary key. */
    Employee getEmployeeById(int empId) throws SQLException;

    /** Fetch a single employee by employee code. */
    Employee getEmployeeByCode(String empCode) throws SQLException;

    /** Fetch all employees ordered by empId. */
    List<Employee> getAllEmployees() throws SQLException;

    /** Check whether an employee code already exists. */
    boolean isEmpCodeExists(String empCode) throws SQLException;

    /** Check whether an email already exists. */
    boolean isEmailExists(String email) throws SQLException;
}
