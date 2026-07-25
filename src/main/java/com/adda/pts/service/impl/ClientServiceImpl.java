package com.adda.pts.service.impl;

import com.adda.pts.dao.ClientDao;
import com.adda.pts.dao.impl.ClientDaoImpl;
import com.adda.pts.model.Client;
import com.adda.pts.service.ClientService;

import java.sql.SQLException;
import java.util.List;

/**
 * Business-logic implementation of ClientService.
 *
 * Responsibilities:
 *  - Validates required fields
 *  - Checks uniqueness of clientName and email
 *  - Delegates persistence to ClientDao
 */
public class ClientServiceImpl implements ClientService {

    private final ClientDao clientDao;

    public ClientServiceImpl() {
        this.clientDao = new ClientDaoImpl();
    }

    // ─── Service methods ─────────────────────────────────────────────────────

    @Override
    public int addClient(Client client) throws SQLException {

        // Required field validation
        if (isBlank(client.getClientName()))    throw new IllegalArgumentException("Client name is required.");
        if (isBlank(client.getCompanyName()))   throw new IllegalArgumentException("Company name is required.");
        if (isBlank(client.getContactPerson())) throw new IllegalArgumentException("Contact person is required.");
        if (isBlank(client.getEmail()))         throw new IllegalArgumentException("Email is required.");
        if (isBlank(client.getPhone()))         throw new IllegalArgumentException("Phone number is required.");
        if (isBlank(client.getCountry()))       throw new IllegalArgumentException("Country is required.");

        // Uniqueness checks
        if (clientDao.isClientNameExists(client.getClientName()))
            throw new IllegalArgumentException("Client name '" + client.getClientName() + "' already exists.");
        if (clientDao.isEmailExists(client.getEmail()))
            throw new IllegalArgumentException("Email '" + client.getEmail() + "' is already registered.");

        // Default status
        if (isBlank(client.getStatus())) client.setStatus("Active");

        return clientDao.addClient(client);
    }

    @Override
    public boolean updateClient(Client client) throws SQLException {

        if (client.getClientId() <= 0)          throw new IllegalArgumentException("Invalid client ID.");
        if (isBlank(client.getClientName()))    throw new IllegalArgumentException("Client name is required.");
        if (isBlank(client.getCompanyName()))   throw new IllegalArgumentException("Company name is required.");
        if (isBlank(client.getContactPerson())) throw new IllegalArgumentException("Contact person is required.");
        if (isBlank(client.getEmail()))         throw new IllegalArgumentException("Email is required.");
        if (isBlank(client.getPhone()))         throw new IllegalArgumentException("Phone number is required.");
        if (isBlank(client.getCountry()))       throw new IllegalArgumentException("Country is required.");

        return clientDao.updateClient(client);
    }

    @Override
    public boolean deleteClient(int clientId) throws SQLException {
        if (clientId <= 0) throw new IllegalArgumentException("Invalid client ID.");
        return clientDao.deleteClient(clientId);
    }

    @Override
    public Client getClientById(int clientId) throws SQLException {
        return clientDao.getClientById(clientId);
    }

    @Override
    public List<Client> getAllClients() throws SQLException {
        return clientDao.getAllClients();
    }

    // ─── Helper ──────────────────────────────────────────────────────────────

    private boolean isBlank(String s) {
        return s == null || s.isBlank();
    }
}
