package com.adda.pts.dao;

import com.adda.pts.model.Client;
import java.sql.SQLException;
import java.util.List;

/**
 * DAO interface for Client CRUD operations.
 */
public interface ClientDao {

    /** Insert a new client. Returns generated clientId, or -1 on failure. */
    int addClient(Client client) throws SQLException;

    /** Update an existing client. Returns true on success. */
    boolean updateClient(Client client) throws SQLException;

    /** Delete a client by ID. Returns true on success. */
    boolean deleteClient(int clientId) throws SQLException;

    /** Fetch a single client by primary key. */
    Client getClientById(int clientId) throws SQLException;

    /** Fetch all clients ordered by clientId. */
    List<Client> getAllClients() throws SQLException;

    /** Check whether a client email already exists. */
    boolean isEmailExists(String email) throws SQLException;

    /** Check whether a client name already exists. */
    boolean isClientNameExists(String clientName) throws SQLException;
}
