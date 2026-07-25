package com.adda.pts.dao;

import com.adda.pts.model.Task;
import java.sql.SQLException;
import java.util.List;

/**
 * DAO interface for Task CRUD operations.
 */
public interface TaskDao {

    /** Insert a new task. Returns generated taskId, or -1 on failure. */
    int addTask(Task task) throws SQLException;

    /** Update an existing task. Returns true on success. */
    boolean updateTask(Task task) throws SQLException;

    /** Delete a task by ID. Returns true on success. */
    boolean deleteTask(int taskId) throws SQLException;

    /** Fetch a single task by primary key. */
    Task getTaskById(int taskId) throws SQLException;

    /** Fetch all tasks ordered by taskId. */
    List<Task> getAllTasks() throws SQLException;

    /** Fetch all tasks belonging to a specific project. */
    List<Task> getTasksByProject(String projectName) throws SQLException;

    /** Fetch all tasks assigned to a specific employee. */
    List<Task> getTasksByAssignee(String assigneeName) throws SQLException;
}
