package com.adda.pts.dao.impl;

import com.adda.pts.dao.EmployeeDao;
import com.adda.pts.model.Employee;
import com.adda.pts.util.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 * JDBC implementation of EmployeeDao.
 *
 * Table DDL (run once in MySQL):
 * ─────────────────────────────────────────────────────────────────────────────
 * CREATE TABLE tbl_employees (
 *     emp_id       INT           AUTO_INCREMENT PRIMARY KEY,
 *     emp_code     VARCHAR(20)   NOT NULL UNIQUE,
 *     emp_name     VARCHAR(100)  NOT NULL,
 *     email        VARCHAR(100)  NOT NULL UNIQUE,
 *     mobile       VARCHAR(15)   NOT NULL,
 *     dob          VARCHAR(20),
 *     gender       VARCHAR(10),
 *     department   VARCHAR(50)   NOT NULL,
 *     designation  VARCHAR(100)  NOT NULL,
 *     joining_date VARCHAR(20)   NOT NULL,
 *     address      TEXT,
 *     status       VARCHAR(10)   NOT NULL DEFAULT 'Active'
 * );
 * ─────────────────────────────────────────────────────────────────────────────
 */
public class EmployeeDaoImpl implements EmployeeDao {

    // ─── SQL constants ───────────────────────────────────────────────────────

    private static final String INSERT_EMP =
        "INSERT INTO tbl_employees " +
        "(emp_code, emp_name, email, mobile, dob, gender, department, designation, joining_date, address, status) " +
        "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";

    private static final String UPDATE_EMP =
        "UPDATE tbl_employees SET " +
        "emp_name=?, email=?, mobile=?, dob=?, gender=?, department=?, designation=?, " +
        "joining_date=?, address=?, status=? " +
        "WHERE emp_id=?";

    private static final String DELETE_EMP =
        "DELETE FROM tbl_employees WHERE emp_id=?";

    private static final String SELECT_BY_ID =
        "SELECT * FROM tbl_employees WHERE emp_id=?";

    private static final String SELECT_BY_CODE =
        "SELECT * FROM tbl_employees WHERE emp_code=?";

    private static final String SELECT_ALL =
        "SELECT * FROM tbl_employees ORDER BY emp_id";

    private static final String CHECK_CODE =
        "SELECT COUNT(*) FROM tbl_employees WHERE emp_code=?";

    private static final String CHECK_EMAIL =
        "SELECT COUNT(*) FROM tbl_employees WHERE email=?";

    // ─── Row mapper ──────────────────────────────────────────────────────────

    private Employee mapRow(ResultSet rs) throws SQLException {
        Employee e = new Employee();
        e.setEmpId      (rs.getInt   ("emp_id"));
        e.setEmpCode    (rs.getString("emp_code"));
        e.setEmpName    (rs.getString("emp_name"));
        e.setEmail      (rs.getString("email"));
        e.setMobile     (rs.getString("mobile"));
        e.setDob        (rs.getString("dob"));
        e.setGender     (rs.getString("gender"));
        e.setDepartment (rs.getString("department"));
        e.setDesignation(rs.getString("designation"));
        e.setJoiningDate(rs.getString("joining_date"));
        e.setAddress    (rs.getString("address"));
        e.setStatus     (rs.getString("status"));
        return e;
    }

    // ─── DAO methods ─────────────────────────────────────────────────────────

    @Override
    public int addEmployee(Employee emp) throws SQLException {
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(INSERT_EMP, Statement.RETURN_GENERATED_KEYS)) {

            ps.setString( 1, emp.getEmpCode());
            ps.setString( 2, emp.getEmpName());
            ps.setString( 3, emp.getEmail());
            ps.setString( 4, emp.getMobile());
            ps.setString( 5, emp.getDob());
            ps.setString( 6, emp.getGender());
            ps.setString( 7, emp.getDepartment());
            ps.setString( 8, emp.getDesignation());
            ps.setString( 9, emp.getJoiningDate());
            ps.setString(10, emp.getAddress());
            ps.setString(11, emp.getStatus() != null ? emp.getStatus() : "Active");

            int rows = ps.executeUpdate();
            if (rows > 0) {
                try (ResultSet keys = ps.getGeneratedKeys()) {
                    if (keys.next()) return keys.getInt(1);
                }
            }
            return -1;
        }
    }

    @Override
    public boolean updateEmployee(Employee emp) throws SQLException {
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(UPDATE_EMP)) {

            ps.setString( 1, emp.getEmpName());
            ps.setString( 2, emp.getEmail());
            ps.setString( 3, emp.getMobile());
            ps.setString( 4, emp.getDob());
            ps.setString( 5, emp.getGender());
            ps.setString( 6, emp.getDepartment());
            ps.setString( 7, emp.getDesignation());
            ps.setString( 8, emp.getJoiningDate());
            ps.setString( 9, emp.getAddress());
            ps.setString(10, emp.getStatus());
            ps.setInt   (11, emp.getEmpId());

            return ps.executeUpdate() > 0;
        }
    }

    @Override
    public boolean deleteEmployee(int empId) throws SQLException {
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(DELETE_EMP)) {
            ps.setInt(1, empId);
            return ps.executeUpdate() > 0;
        }
    }

    @Override
    public Employee getEmployeeById(int empId) throws SQLException {
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(SELECT_BY_ID)) {
            ps.setInt(1, empId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? mapRow(rs) : null;
            }
        }
    }

    @Override
    public Employee getEmployeeByCode(String empCode) throws SQLException {
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(SELECT_BY_CODE)) {
            ps.setString(1, empCode);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? mapRow(rs) : null;
            }
        }
    }

    @Override
    public List<Employee> getAllEmployees() throws SQLException {
        List<Employee> list = new ArrayList<>();
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(SELECT_ALL);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) list.add(mapRow(rs));
        }
        return list;
    }

    @Override
    public boolean isEmpCodeExists(String empCode) throws SQLException {
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(CHECK_CODE)) {
            ps.setString(1, empCode);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() && rs.getInt(1) > 0;
            }
        }
    }

    @Override
    public boolean isEmailExists(String email) throws SQLException {
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(CHECK_EMAIL)) {
            ps.setString(1, email);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() && rs.getInt(1) > 0;
            }
        }
    }
}
