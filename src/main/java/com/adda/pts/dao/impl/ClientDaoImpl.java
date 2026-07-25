package com.adda.pts.dao.impl;

import com.adda.pts.dao.ClientDao;
import com.adda.pts.model.Client;
import com.adda.pts.util.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 * JDBC implementation of ClientDao.
 *
 * Table DDL (run once in MySQL):
 * ─────────────────────────────────────────────────────────────────────────────
 * CREATE TABLE tbl_clients (
 *     client_id      INT           AUTO_INCREMENT PRIMARY KEY,
 *     client_name    VARCHAR(100)  NOT NULL UNIQUE,
 *     company_name   VARCHAR(150)  NOT NULL,
 *     contact_person VARCHAR(100)  NOT NULL,
 *     email          VARCHAR(100)  NOT NULL UNIQUE,
 *     phone          VARCHAR(20)   NOT NULL,
 *     country        VARCHAR(50)   NOT NULL,
 *     address        TEXT,
 *     status         VARCHAR(10)   NOT NULL DEFAULT 'Active'
 * );
 * ─────────────────────────────────────────────────────────────────────────────
 */
public class ClientDaoImpl implements ClientDao {

    // ─── SQL constants ───────────────────────────────────────────────────────

    private static final String INSERT_CLIENT =
        "INSERT INTO tbl_clients " +
        "(client_name, company_name, contact_person, email, phone, country, address, status) " +
        "VALUES (?, ?, ?, ?, ?, ?, ?, ?)";

    private static final String UPDATE_CLIENT =
        "UPDATE tbl_clients SET " +
        "client_name=?, company_name=?, contact_person=?, email=?, phone=?, " +
        "country=?, address=?, status=? " +
        "WHERE client_id=?";

    private static final String DELETE_CLIENT =
        "DELETE FROM tbl_clients WHERE client_id=?";

    private static final String SELECT_BY_ID =
        "SELECT * FROM tbl_clients WHERE client_id=?";

    private static final String SELECT_ALL =
        "SELECT * FROM tbl_clients ORDER BY client_id";

    private static final String CHECK_EMAIL =
        "SELECT COUNT(*) FROM tbl_clients WHERE email=?";

    private static final String CHECK_NAME =
        "SELECT COUNT(*) FROM tbl_clients WHERE client_name=?";

    // ─── Row mapper ──────────────────────────────────────────────────────────

    private Client mapRow(ResultSet rs) throws SQLException {
        Client c = new Client();
        c.setClientId     (rs.getInt   ("client_id"));
        c.setClientName   (rs.getString("client_name"));
        c.setCompanyName  (rs.getString("company_name"));
        c.setContactPerson(rs.getString("contact_person"));
        c.setEmail        (rs.getString("email"));
        c.setPhone        (rs.getString("phone"));
        c.setCountry      (rs.getString("country"));
        c.setAddress      (rs.getString("address"));
        c.setStatus       (rs.getString("status"));
        return c;
    }

    // ─── DAO methods ─────────────────────────────────────────────────────────

    @Override
    public int addClient(Client client) throws SQLException {
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(INSERT_CLIENT, Statement.RETURN_GENERATED_KEYS)) {

            ps.setString(1, client.getClientName());
            ps.setString(2, client.getCompanyName());
            ps.setString(3, client.getContactPerson());
            ps.setString(4, client.getEmail());
            ps.setString(5, client.getPhone());
            ps.setString(6, client.getCountry());
            ps.setString(7, client.getAddress());
            ps.setString(8, client.getStatus() != null ? client.getStatus() : "Active");

            int rows = ps.executeUpdate();
            if (rows > 0) {
                try (ResultSet keys = ps.getGeneratedKeys()) {
                    if (keys.next()) return keys.getInt(1);
                }
            }
            return -1;
        }
    }

    @Override
    public boolean updateClient(Client client) throws SQLException {
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(UPDATE_CLIENT)) {

            ps.setString(1, client.getClientName());
            ps.setString(2, client.getCompanyName());
            ps.setString(3, client.getContactPerson());
            ps.setString(4, client.getEmail());
            ps.setString(5, client.getPhone());
            ps.setString(6, client.getCountry());
            ps.setString(7, client.getAddress());
            ps.setString(8, client.getStatus());
            ps.setInt   (9, client.getClientId());

            return ps.executeUpdate() > 0;
        }
    }

    @Override
    public boolean deleteClient(int clientId) throws SQLException {
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(DELETE_CLIENT)) {
            ps.setInt(1, clientId);
            return ps.executeUpdate() > 0;
        }
    }

    @Override
    public Client getClientById(int clientId) throws SQLException {
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(SELECT_BY_ID)) {
            ps.setInt(1, clientId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? mapRow(rs) : null;
            }
        }
    }

    @Override
    public List<Client> getAllClients() throws SQLException {
        List<Client> list = new ArrayList<>();
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(SELECT_ALL);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) list.add(mapRow(rs));
        }
        return list;
    }

    @Override
    public boolean isEmailExists(String email) throws SQLException {
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(CHECK_EMAIL)) {
            ps.setString(1, email);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() && rs.getInt(1) > 0;
            }
        }
    }

    @Override
    public boolean isClientNameExists(String clientName) throws SQLException {
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(CHECK_NAME)) {
            ps.setString(1, clientName);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() && rs.getInt(1) > 0;
            }
        }
    }
}
