package com.adda.pts.dao;

import com.adda.pts.model.Project;
import java.sql.SQLException;
import java.util.List;

/**
 * DAO interface for Project CRUD operations.
 */
public interface ProjectDao {

    /** Insert a new project. Returns generated projectId, or -1 on failure. */
    int addProject(Project project) throws SQLException;

    /** Update an existing project. Returns true on success. */
    boolean updateProject(Project project) throws SQLException;

    /** Delete a project by ID. Returns true on success. */
    boolean deleteProject(int projectId) throws SQLException;

    /** Fetch a single project by primary key. */
    Project getProjectById(int projectId) throws SQLException;

    /** Fetch all projects ordered by projectId. */
    List<Project> getAllProjects() throws SQLException;

    /** Check whether a project name already exists. */
    boolean isProjectNameExists(String projectName) throws SQLException;
}
