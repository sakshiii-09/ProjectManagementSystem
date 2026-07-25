package com.adda.pts.service;

import com.adda.pts.model.ProjectTeam;
import java.sql.SQLException;
import java.util.List;

public interface ProjectTeamService {
    int  addMember(int projectId, int empId, String role) throws SQLException;
    boolean removeMember(int teamId) throws SQLException;
    List<ProjectTeam> getMembersByProject(int projectId) throws SQLException;
}
