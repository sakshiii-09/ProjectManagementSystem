package com.adda.pts.service.impl;

import com.adda.pts.dao.TaskDao;
import com.adda.pts.dao.impl.TaskDaoImpl;
import com.adda.pts.model.Task;
import com.adda.pts.service.TaskService;

import java.sql.SQLException;
import java.util.List;

/**
 * Business-logic implementation of TaskService.
 */
public class TaskServiceImpl implements TaskService {

    private final TaskDao taskDao;

    public TaskServiceImpl() {
        this.taskDao = new TaskDaoImpl();
    }

    private static final java.util.Set<String> VALID_STATUS = java.util.Set.of(
        "Not Started", "In Progress", "On Hold", "Completed", "Overdue"
    );

    private static final java.util.Set<String> VALID_PRIORITY = java.util.Set.of(
        "High", "Medium", "Low"
    );

    // ─── Service methods ─────────────────────────────────────────────────────

    @Override
    public int addTask(Task t) throws SQLException {
        validateTask(t);

        if (isBlank(t.getStatus()))   t.setStatus("Not Started");
        if (isBlank(t.getPriority())) t.setPriority("Medium");
        if (t.getProgress() < 0 || t.getProgress() > 100)
            throw new IllegalArgumentException("Progress must be between 0 and 100.");

        return taskDao.addTask(t);
    }

    @Override
    public boolean updateTask(Task t) throws SQLException {
        if (t.getTaskId() <= 0) throw new IllegalArgumentException("Invalid task ID.");
        validateTask(t);

        if (t.getProgress() < 0 || t.getProgress() > 100)
            throw new IllegalArgumentException("Progress must be between 0 and 100.");

        return taskDao.updateTask(t);
    }

    @Override
    public boolean deleteTask(int taskId) throws SQLException {
        if (taskId <= 0) throw new IllegalArgumentException("Invalid task ID.");
        return taskDao.deleteTask(taskId);
    }

    @Override
    public Task getTaskById(int taskId) throws SQLException {
        return taskDao.getTaskById(taskId);
    }

    @Override
    public List<Task> getAllTasks() throws SQLException {
        return taskDao.getAllTasks();
    }

    @Override
    public List<Task> getTasksByProject(String projectName) throws SQLException {
        if (isBlank(projectName)) throw new IllegalArgumentException("Project name is required.");
        return taskDao.getTasksByProject(projectName);
    }

    @Override
    public List<Task> getTasksByAssignee(String assigneeName) throws SQLException {
        if (isBlank(assigneeName)) throw new IllegalArgumentException("Assignee name is required.");
        return taskDao.getTasksByAssignee(assigneeName);
    }

    // ─── Helpers ─────────────────────────────────────────────────────────────

    private void validateTask(Task t) {
        if (isBlank(t.getTaskName()))    throw new IllegalArgumentException("Task name is required.");
        if (isBlank(t.getProjectName())) throw new IllegalArgumentException("Project is required.");
        if (isBlank(t.getAssigneeName()))throw new IllegalArgumentException("Assignee is required.");
        if (isBlank(t.getPriority()))    throw new IllegalArgumentException("Priority is required.");
        if (isBlank(t.getStatus()))      throw new IllegalArgumentException("Status is required.");
        if (isBlank(t.getStartDate()))   throw new IllegalArgumentException("Start date is required.");
        if (isBlank(t.getDueDate()))     throw new IllegalArgumentException("Due date is required.");

        if (!VALID_STATUS.contains(t.getStatus()))
            throw new IllegalArgumentException("Invalid status: " + t.getStatus());
        if (!VALID_PRIORITY.contains(t.getPriority()))
            throw new IllegalArgumentException("Invalid priority: " + t.getPriority());
    }

    private boolean isBlank(String s) {
        return s == null || s.isBlank();
    }
}
