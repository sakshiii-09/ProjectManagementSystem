package com.adda.pts.dao.impl;

import com.adda.pts.dao.ProjectTeamDao;
import com.adda.pts.model.ProjectTeam;
import com.adda.pts.util.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 * JDBC implementation of ProjectTeamDao.
 *
 * Table DDL (run once in MySQL):
 * ─────────────────────────────────────────────────────────────────────────────
 * CREATE TABLE tbl_project_team (
 *     team_id         INT          NOT NULL AUTO_INCREMENT,
 *     project_id      INT          NOT NULL,
 *     emp_id          INT          NOT NULL,
 *     role_in_project VARCHAR(50)  NOT NULL DEFAULT 'Developer',
 *     status          VARCHAR(20)  NOT NULL DEFAULT 'Active',
 *     CONSTRAINT pk_team   PRIMARY KEY (team_id),
 *     CONSTRAINT uq_team   UNIQUE (project_id, emp_id)
 * );
 * ─────────────────────────────────────────────────────────────────────────────
 */
public class ProjectTeamDaoImpl implements ProjectTeamDao {

    private static final String INSERT =
        "INSERT INTO tbl_project_team (project_id, emp_id, role_in_project, status) VALUES (?,?,?,?)";

    private static final String DELETE =
        "DELETE FROM tbl_project_team WHERE team_id=?";

    private static final String SELECT_BY_PROJECT =
        "SELECT t.team_id, t.project_id, p.project_name, t.emp_id, " +
        "       e.emp_code, e.emp_name, e.department, e.designation, " +
        "       t.role_in_project, t.status " +
        "FROM tbl_project_team t " +
        "JOIN tbl_projects  p ON p.project_id = t.project_id " +
        "JOIN tbl_employees e ON e.emp_id     = t.emp_id " +
        "WHERE t.project_id = ? ORDER BY t.team_id";

    private static final String SELECT_BY_EMP =
        "SELECT t.team_id, t.project_id, p.project_name, t.emp_id, " +
        "       e.emp_code, e.emp_name, e.department, e.designation, " +
        "       t.role_in_project, t.status " +
        "FROM tbl_project_team t " +
        "JOIN tbl_projects  p ON p.project_id = t.project_id " +
        "JOIN tbl_employees e ON e.emp_id     = t.emp_id " +
        "WHERE t.emp_id = ? ORDER BY t.team_id";

    private static final String CHECK_EXISTS =
        "SELECT COUNT(*) FROM tbl_project_team WHERE project_id=? AND emp_id=?";

    private ProjectTeam mapRow(ResultSet rs) throws SQLException {
        ProjectTeam pt = new ProjectTeam();
        pt.setTeamId       (rs.getInt   ("team_id"));
        pt.setProjectId    (rs.getInt   ("project_id"));
        pt.setProjectName  (rs.getString("project_name"));
        pt.setEmpId        (rs.getInt   ("emp_id"));
        pt.setEmpCode      (rs.getString("emp_code"));
        pt.setEmpName      (rs.getString("emp_name"));
        pt.setDepartment   (rs.getString("department"));
        pt.setDesignation  (rs.getString("designation"));
        pt.setRoleInProject(rs.getString("role_in_project"));
        pt.setStatus       (rs.getString("status"));
        return pt;
    }

    @Override
    public int addMember(ProjectTeam pt) throws SQLException {
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(INSERT, Statement.RETURN_GENERATED_KEYS)) {
            ps.setInt   (1, pt.getProjectId());
            ps.setInt   (2, pt.getEmpId());
            ps.setString(3, pt.getRoleInProject() != null ? pt.getRoleInProject() : "Developer");
            ps.setString(4, pt.getStatus()        != null ? pt.getStatus()        : "Active");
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
    public boolean removeMember(int teamId) throws SQLException {
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(DELETE)) {
            ps.setInt(1, teamId);
            return ps.executeUpdate() > 0;
        }
    }

    @Override
    public List<ProjectTeam> getMembersByProject(int projectId) throws SQLException {
        List<ProjectTeam> list = new ArrayList<>();
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(SELECT_BY_PROJECT)) {
            ps.setInt(1, projectId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(mapRow(rs));
            }
        }
        return list;
    }

    @Override
    public List<ProjectTeam> getProjectsByEmployee(int empId) throws SQLException {
        List<ProjectTeam> list = new ArrayList<>();
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(SELECT_BY_EMP)) {
            ps.setInt(1, empId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(mapRow(rs));
            }
        }
        return list;
    }

    @Override
    public boolean isMemberExists(int projectId, int empId) throws SQLException {
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(CHECK_EXISTS)) {
            ps.setInt(1, projectId);
            ps.setInt(2, empId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() && rs.getInt(1) > 0;
            }
        }
    }
}
