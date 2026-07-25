package com.adda.pts.dao.impl;

import com.adda.pts.dao.TaskDao;
import com.adda.pts.model.Task;
import com.adda.pts.util.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 * JDBC implementation of TaskDao.
 *
 * Table DDL (run once in MySQL):
 * ─────────────────────────────────────────────────────────────────────────────
 * CREATE TABLE tbl_tasks (
 *     task_id       INT          AUTO_INCREMENT PRIMARY KEY,
 *     task_name     VARCHAR(150) NOT NULL,
 *     description   TEXT,
 *     project_name  VARCHAR(150) NOT NULL,
 *     assignee_name VARCHAR(100) NOT NULL,
 *     priority      VARCHAR(10)  NOT NULL DEFAULT 'Medium',
 *     status        VARCHAR(20)  NOT NULL DEFAULT 'Not Started',
 *     start_date    VARCHAR(20)  NOT NULL,
 *     due_date      VARCHAR(20)  NOT NULL,
 *     progress      INT          NOT NULL DEFAULT 0
 * );
 * ─────────────────────────────────────────────────────────────────────────────
 */
public class TaskDaoImpl implements TaskDao {

    // ─── SQL constants ───────────────────────────────────────────────────────

    private static final String INSERT_TASK =
        "INSERT INTO tbl_tasks " +
        "(task_name, description, project_name, assignee_name, priority, status, start_date, due_date, progress) " +
        "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)";

    private static final String UPDATE_TASK =
        "UPDATE tbl_tasks SET " +
        "task_name=?, description=?, project_name=?, assignee_name=?, " +
        "priority=?, status=?, start_date=?, due_date=?, progress=? " +
        "WHERE task_id=?";

    private static final String DELETE_TASK =
        "DELETE FROM tbl_tasks WHERE task_id=?";

    private static final String SELECT_BY_ID =
        "SELECT * FROM tbl_tasks WHERE task_id=?";

    private static final String SELECT_ALL =
        "SELECT * FROM tbl_tasks ORDER BY task_id";

    private static final String SELECT_BY_PROJECT =
        "SELECT * FROM tbl_tasks WHERE project_name=? ORDER BY task_id";

    private static final String SELECT_BY_ASSIGNEE =
        "SELECT * FROM tbl_tasks WHERE assignee_name=? ORDER BY task_id";

    // ─── Row mapper ──────────────────────────────────────────────────────────

    private Task mapRow(ResultSet rs) throws SQLException {
        Task t = new Task();
        t.setTaskId      (rs.getInt   ("task_id"));
        t.setTaskName    (rs.getString("task_name"));
        t.setDescription (rs.getString("description"));
        t.setProjectName (rs.getString("project_name"));
        t.setAssigneeName(rs.getString("assignee_name"));
        t.setPriority    (rs.getString("priority"));
        t.setStatus      (rs.getString("status"));
        t.setStartDate   (rs.getString("start_date"));
        t.setDueDate     (rs.getString("due_date"));
        t.setProgress    (rs.getInt   ("progress"));
        return t;
    }

    // ─── DAO methods ─────────────────────────────────────────────────────────

    @Override
    public int addTask(Task t) throws SQLException {
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(INSERT_TASK, Statement.RETURN_GENERATED_KEYS)) {

            ps.setString(1, t.getTaskName());
            ps.setString(2, t.getDescription());
            ps.setString(3, t.getProjectName());
            ps.setString(4, t.getAssigneeName());
            ps.setString(5, t.getPriority() != null ? t.getPriority() : "Medium");
            ps.setString(6, t.getStatus()   != null ? t.getStatus()   : "Not Started");
            ps.setString(7, t.getStartDate());
            ps.setString(8, t.getDueDate());
            ps.setInt   (9, t.getProgress());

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
    public boolean updateTask(Task t) throws SQLException {
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(UPDATE_TASK)) {

            ps.setString( 1, t.getTaskName());
            ps.setString( 2, t.getDescription());
            ps.setString( 3, t.getProjectName());
            ps.setString( 4, t.getAssigneeName());
            ps.setString( 5, t.getPriority());
            ps.setString( 6, t.getStatus());
            ps.setString( 7, t.getStartDate());
            ps.setString( 8, t.getDueDate());
            ps.setInt   ( 9, t.getProgress());
            ps.setInt   (10, t.getTaskId());

            return ps.executeUpdate() > 0;
        }
    }

    @Override
    public boolean deleteTask(int taskId) throws SQLException {
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(DELETE_TASK)) {
            ps.setInt(1, taskId);
            return ps.executeUpdate() > 0;
        }
    }

    @Override
    public Task getTaskById(int taskId) throws SQLException {
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(SELECT_BY_ID)) {
            ps.setInt(1, taskId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? mapRow(rs) : null;
            }
        }
    }

    @Override
    public List<Task> getAllTasks() throws SQLException {
        List<Task> list = new ArrayList<>();
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(SELECT_ALL);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) list.add(mapRow(rs));
        }
        return list;
    }

    @Override
    public List<Task> getTasksByProject(String projectName) throws SQLException {
        List<Task> list = new ArrayList<>();
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(SELECT_BY_PROJECT)) {
            ps.setString(1, projectName);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(mapRow(rs));
            }
        }
        return list;
    }

    @Override
    public List<Task> getTasksByAssignee(String assigneeName) throws SQLException {
        List<Task> list = new ArrayList<>();
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(SELECT_BY_ASSIGNEE)) {
            ps.setString(1, assigneeName);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(mapRow(rs));
            }
        }
        return list;
    }
}
