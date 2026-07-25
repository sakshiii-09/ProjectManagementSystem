package com.adda.pts.service.impl;

import com.adda.pts.dao.ProjectDao;
import com.adda.pts.dao.impl.ProjectDaoImpl;
import com.adda.pts.model.Project;
import com.adda.pts.service.ProjectService;

import java.sql.SQLException;
import java.util.List;

/**
 * Business-logic implementation of ProjectService.
 */
public class ProjectServiceImpl implements ProjectService {

    private final ProjectDao projectDao;

    public ProjectServiceImpl() {
        this.projectDao = new ProjectDaoImpl();
    }

    private static final java.util.Set<String> VALID_STATUS = java.util.Set.of(
        "In Progress", "On Hold", "Completed", "Not Started"
    );

    private static final java.util.Set<String> VALID_PRIORITY = java.util.Set.of(
        "High", "Medium", "Low"
    );

    // ─── Service methods ─────────────────────────────────────────────────────

    @Override
    public int addProject(Project p) throws SQLException {
        validateProject(p);

        if (projectDao.isProjectNameExists(p.getProjectName()))
            throw new IllegalArgumentException("Project name '" + p.getProjectName() + "' already exists.");

        if (isBlank(p.getStatus()))   p.setStatus("Not Started");
        if (isBlank(p.getPriority())) p.setPriority("Medium");

        return projectDao.addProject(p);
    }

    @Override
    public boolean updateProject(Project p) throws SQLException {
        if (p.getProjectId() <= 0) throw new IllegalArgumentException("Invalid project ID.");
        validateProject(p);
        return projectDao.updateProject(p);
    }

    @Override
    public boolean deleteProject(int projectId) throws SQLException {
        if (projectId <= 0) throw new IllegalArgumentException("Invalid project ID.");
        return projectDao.deleteProject(projectId);
    }

    @Override
    public Project getProjectById(int projectId) throws SQLException {
        return projectDao.getProjectById(projectId);
    }

    @Override
    public List<Project> getAllProjects() throws SQLException {
        return projectDao.getAllProjects();
    }

    // ─── Helpers ─────────────────────────────────────────────────────────────

    private void validateProject(Project p) {
        if (isBlank(p.getProjectName())) throw new IllegalArgumentException("Project name is required.");
        if (isBlank(p.getClientName()))  throw new IllegalArgumentException("Client is required.");
        if (isBlank(p.getManagerName())) throw new IllegalArgumentException("Project manager is required.");
        if (isBlank(p.getStartDate()))   throw new IllegalArgumentException("Start date is required.");
        if (isBlank(p.getEndDate()))     throw new IllegalArgumentException("End date is required.");
        if (isBlank(p.getPriority()))    throw new IllegalArgumentException("Priority is required.");
        if (isBlank(p.getStatus()))      throw new IllegalArgumentException("Status is required.");

        if (!VALID_STATUS.contains(p.getStatus()))
            throw new IllegalArgumentException("Invalid status: " + p.getStatus());
        if (!VALID_PRIORITY.contains(p.getPriority()))
            throw new IllegalArgumentException("Invalid priority: " + p.getPriority());
    }

    private boolean isBlank(String s) {
        return s == null || s.isBlank();
    }
}
