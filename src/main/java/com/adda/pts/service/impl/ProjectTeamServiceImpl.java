package com.adda.pts.service.impl;

import com.adda.pts.dao.ProjectTeamDao;
import com.adda.pts.dao.impl.ProjectTeamDaoImpl;
import com.adda.pts.model.ProjectTeam;
import com.adda.pts.service.ProjectTeamService;

import java.sql.SQLException;
import java.util.List;

public class ProjectTeamServiceImpl implements ProjectTeamService {

    private final ProjectTeamDao dao = new ProjectTeamDaoImpl();

    @Override
    public int addMember(int projectId, int empId, String role) throws SQLException {
        if (projectId <= 0) throw new IllegalArgumentException("Invalid project ID.");
        if (empId     <= 0) throw new IllegalArgumentException("Invalid employee ID.");
        if (role == null || role.isBlank()) throw new IllegalArgumentException("Role is required.");

        if (dao.isMemberExists(projectId, empId))
            throw new IllegalArgumentException("Employee is already a member of this project.");

        ProjectTeam pt = new ProjectTeam();
        pt.setProjectId    (projectId);
        pt.setEmpId        (empId);
        pt.setRoleInProject(role);
        pt.setStatus       ("Active");
        return dao.addMember(pt);
    }

    @Override
    public boolean removeMember(int teamId) throws SQLException {
        if (teamId <= 0) throw new IllegalArgumentException("Invalid team ID.");
        return dao.removeMember(teamId);
    }

    @Override
    public List<ProjectTeam> getMembersByProject(int projectId) throws SQLException {
        if (projectId <= 0) throw new IllegalArgumentException("Invalid project ID.");
        return dao.getMembersByProject(projectId);
    }
}
