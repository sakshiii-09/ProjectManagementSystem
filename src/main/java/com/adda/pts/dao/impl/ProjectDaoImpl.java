package com.adda.pts.dao.impl;

import com.adda.pts.dao.ProjectDao;
import com.adda.pts.model.Project;
import com.adda.pts.util.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 * JDBC implementation of ProjectDao.
 *
 * Table DDL (run once in MySQL):
 * ─────────────────────────────────────────────────────────────────────────────
 * CREATE TABLE tbl_projects (
 *     project_id   INT           AUTO_INCREMENT PRIMARY KEY,
 *     project_name VARCHAR(150)  NOT NULL UNIQUE,
 *     description  TEXT,
 *     client_name  VARCHAR(100)  NOT NULL,
 *     manager_name VARCHAR(100)  NOT NULL,
 *     start_date   VARCHAR(20)   NOT NULL,
 *     end_date     VARCHAR(20)   NOT NULL,
 *     budget       DECIMAL(15,2) DEFAULT 0.00,
 *     status       VARCHAR(20)   NOT NULL DEFAULT 'Not Started',
 *     priority     VARCHAR(10)   NOT NULL DEFAULT 'Medium'
 * );
 * ─────────────────────────────────────────────────────────────────────────────
 */
public class ProjectDaoImpl implements ProjectDao {

    // ─── SQL constants ───────────────────────────────────────────────────────

    private static final String INSERT_PROJECT =
        "INSERT INTO tbl_projects " +
        "(project_name, description, client_name, manager_name, start_date, end_date, budget, status, priority) " +
        "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)";

    private static final String UPDATE_PROJECT =
        "UPDATE tbl_projects SET " +
        "project_name=?, description=?, client_name=?, manager_name=?, " +
        "start_date=?, end_date=?, budget=?, status=?, priority=? " +
        "WHERE project_id=?";

    private static final String DELETE_PROJECT =
        "DELETE FROM tbl_projects WHERE project_id=?";

    private static final String SELECT_BY_ID =
        "SELECT * FROM tbl_projects WHERE project_id=?";

    private static final String SELECT_ALL =
        "SELECT * FROM tbl_projects ORDER BY project_id";

    private static final String CHECK_NAME =
        "SELECT COUNT(*) FROM tbl_projects WHERE project_name=?";

    // ─── Row mapper ──────────────────────────────────────────────────────────

    private Project mapRow(ResultSet rs) throws SQLException {
        Project p = new Project();
        p.setProjectId  (rs.getInt   ("project_id"));
        p.setProjectName(rs.getString("project_name"));
        p.setDescription(rs.getString("description"));
        p.setClientName (rs.getString("client_name"));
        p.setManagerName(rs.getString("manager_name"));
        p.setStartDate  (rs.getString("start_date"));
        p.setEndDate    (rs.getString("end_date"));
        p.setBudget     (rs.getDouble("budget"));
        p.setStatus     (rs.getString("status"));
        p.setPriority   (rs.getString("priority"));
        return p;
    }

    // ─── DAO methods ─────────────────────────────────────────────────────────

    @Override
    public int addProject(Project p) throws SQLException {
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(INSERT_PROJECT, Statement.RETURN_GENERATED_KEYS)) {

            ps.setString(1, p.getProjectName());
            ps.setString(2, p.getDescription());
            ps.setString(3, p.getClientName());
            ps.setString(4, p.getManagerName());
            ps.setString(5, p.getStartDate());
            ps.setString(6, p.getEndDate());
            ps.setDouble(7, p.getBudget());
            ps.setString(8, p.getStatus() != null ? p.getStatus() : "Not Started");
            ps.setString(9, p.getPriority() != null ? p.getPriority() : "Medium");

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
    public boolean updateProject(Project p) throws SQLException {
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(UPDATE_PROJECT)) {

            ps.setString( 1, p.getProjectName());
            ps.setString( 2, p.getDescription());
            ps.setString( 3, p.getClientName());
            ps.setString( 4, p.getManagerName());
            ps.setString( 5, p.getStartDate());
            ps.setString( 6, p.getEndDate());
            ps.setDouble( 7, p.getBudget());
            ps.setString( 8, p.getStatus());
            ps.setString( 9, p.getPriority());
            ps.setInt   (10, p.getProjectId());

            return ps.executeUpdate() > 0;
        }
    }

    @Override
    public boolean deleteProject(int projectId) throws SQLException {
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(DELETE_PROJECT)) {
            ps.setInt(1, projectId);
            return ps.executeUpdate() > 0;
        }
    }

    @Override
    public Project getProjectById(int projectId) throws SQLException {
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(SELECT_BY_ID)) {
            ps.setInt(1, projectId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? mapRow(rs) : null;
            }
        }
    }

    @Override
    public List<Project> getAllProjects() throws SQLException {
        List<Project> list = new ArrayList<>();
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(SELECT_ALL);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) list.add(mapRow(rs));
        }
        return list;
    }

    @Override
    public boolean isProjectNameExists(String projectName) throws SQLException {
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(CHECK_NAME)) {
            ps.setString(1, projectName);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() && rs.getInt(1) > 0;
            }
        }
    }
}
