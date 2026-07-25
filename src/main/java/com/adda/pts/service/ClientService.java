package com.adda.pts.service;

import com.adda.pts.model.Client;
import java.sql.SQLException;
import java.util.List;

/**
 * Service interface for Client business logic.
 */
public interface ClientService {

    /**
     * Add a new client.
     * Validates required fields and uniqueness of clientName and email.
     * Returns generated clientId, or -1 on failure.
     */
    int addClient(Client client) throws SQLException;

    /**
     * Update an existing client.
     * Returns true on success.
     */
    boolean updateClient(Client client) throws SQLException;

    /**
     * Delete a client by ID.
     * Returns true on success.
     */
    boolean deleteClient(int clientId) throws SQLException;

    /** Fetch a single client by primary key. */
    Client getClientById(int clientId) throws SQLException;

    /** Fetch all clients. */
    List<Client> getAllClients() throws SQLException;
}
