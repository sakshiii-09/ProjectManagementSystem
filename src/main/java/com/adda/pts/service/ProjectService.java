package com.adda.pts.service;

import com.adda.pts.model.Project;
import java.sql.SQLException;
import java.util.List;

/**
 * Service interface for Project business logic.
 */
public interface ProjectService {

    /**
     * Add a new project.
     * Validates required fields and uniqueness of projectName.
     * Returns generated projectId, or -1 on failure.
     */
    int addProject(Project project) throws SQLException;

    /**
     * Update an existing project.
     * Returns true on success.
     */
    boolean updateProject(Project project) throws SQLException;

    /**
     * Delete a project by ID.
     * Returns true on success.
     */
    boolean deleteProject(int projectId) throws SQLException;

    /** Fetch a single project by primary key. */
    Project getProjectById(int projectId) throws SQLException;

    /** Fetch all projects. */
    List<Project> getAllProjects() throws SQLException;
}
