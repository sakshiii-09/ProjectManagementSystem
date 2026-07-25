package com.adda.pts.service;

import com.adda.pts.model.Task;
import java.sql.SQLException;
import java.util.List;

/**
 * Service interface for Task business logic.
 */
public interface TaskService {

    /**
     * Add a new task.
     * Validates required fields.
     * Returns generated taskId, or -1 on failure.
     */
    int addTask(Task task) throws SQLException;

    /**
     * Update an existing task.
     * Returns true on success.
     */
    boolean updateTask(Task task) throws SQLException;

    /**
     * Delete a task by ID.
     * Returns true on success.
     */
    boolean deleteTask(int taskId) throws SQLException;

    /** Fetch a single task by primary key. */
    Task getTaskById(int taskId) throws SQLException;

    /** Fetch all tasks. */
    List<Task> getAllTasks() throws SQLException;

    /** Fetch tasks by project name. */
    List<Task> getTasksByProject(String projectName) throws SQLException;

    /** Fetch tasks by assignee name. */
    List<Task> getTasksByAssignee(String assigneeName) throws SQLException;
}
