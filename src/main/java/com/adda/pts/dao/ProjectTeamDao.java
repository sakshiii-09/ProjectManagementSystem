package com.adda.pts.dao;

import com.adda.pts.model.ProjectTeam;
import java.sql.SQLException;
import java.util.List;

/**
 * DAO interface for Project Team operations.
 */
public interface ProjectTeamDao {

    /** Add an employee to a project team. Returns generated teamId or -1. */
    int addMember(ProjectTeam pt) throws SQLException;

    /** Remove a member from a project team by teamId. */
    boolean removeMember(int teamId) throws SQLException;

    /** Get all team members for a specific project. */
    List<ProjectTeam> getMembersByProject(int projectId) throws SQLException;

    /** Get all projects a specific employee belongs to. */
    List<ProjectTeam> getProjectsByEmployee(int empId) throws SQLException;

    /** Check if employee already exists on the project. */
    boolean isMemberExists(int projectId, int empId) throws SQLException;
}
