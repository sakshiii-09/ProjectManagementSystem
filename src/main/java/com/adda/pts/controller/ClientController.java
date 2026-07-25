package com.adda.pts.controller;

import com.adda.pts.model.Client;
import com.adda.pts.service.ClientService;
import com.adda.pts.service.impl.ClientServiceImpl;
import com.adda.pts.service.ActivityLogService;
import com.adda.pts.service.impl.ActivityLogServiceImpl;
import jakarta.servlet.http.HttpSession;

import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.io.PrintWriter;
import java.sql.SQLException;
import java.util.List;

/**
 * Servlet controller for Client CRUD operations.
 *
 * URL mapping : /Client
 *
 * GET  ?action=list                → JSON array of all clients
 * GET  ?action=get&clientId=n      → JSON of single client
 * POST ?action=add                 → add new client
 * POST ?action=edit                → update existing client
 * POST ?action=delete              → delete client
 */
public class ClientController extends HttpServlet {

    private static final long serialVersionUID = 1L;
    private ClientService clientService;
    private ActivityLogService logService;

    @Override
    public void init() throws ServletException {
        clientService = new ClientServiceImpl();
        logService    = new ActivityLogServiceImpl();
    }

    private void log(HttpServletRequest req, String action, String desc, String status) {
        HttpSession s = req.getSession(false);
        String user = s != null && s.getAttribute("username") != null ? (String)s.getAttribute("username") : "system";
        String name = s != null && s.getAttribute("fullName") != null ? (String)s.getAttribute("fullName") : "System";
        logService.log(user, name, "Client", action, desc, req.getRemoteAddr(), status);
    }

    // ─── GET (delegates to POST for action-based requests) ───────────────────

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String action = req.getParameter("action");
        resp.setContentType("application/json");
        resp.setCharacterEncoding("UTF-8");
        PrintWriter out = resp.getWriter();

        try {
            if ("list".equals(action)) {
                List<Client> clients = clientService.getAllClients();
                out.print(clientsToJson(clients));
            } else if ("get".equals(action)) {
                int clientId  = parseId(req.getParameter("clientId"));
                Client client = clientService.getClientById(clientId);
                out.print(client != null ? clientToJson(client) : "{\"error\":\"Client not found\"}");
            } else {
                doPost(req, resp);
            }
        } catch (SQLException e) {
            resp.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            out.print("{\"error\":\"Database error: " + escape(e.getMessage()) + "\"}");
        }
    }

    // ─── POST ────────────────────────────────────────────────────────────────

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        req.setCharacterEncoding("UTF-8");
        resp.setContentType("application/json");
        resp.setCharacterEncoding("UTF-8");

        String action = req.getParameter("action");
        PrintWriter out = resp.getWriter();

        try {
            switch (action == null ? "" : action) {

                case "add": {
                    Client client = buildClientFromRequest(req);
                    int newId     = clientService.addClient(client);
                    if (newId > 0) {
                        log(req, "Created", "Added client: " + client.getClientName(), "Success");
                        out.print("{\"success\":true,\"clientId\":" + newId + ",\"message\":\"Client added successfully.\"}");
                    } else {
                        log(req, "Created", "Failed to add client: " + client.getClientName(), "Failed");
                        resp.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
                        out.print("{\"success\":false,\"message\":\"Failed to add client.\"}");
                    }
                    break;
                }
                case "edit": {
                    Client client    = buildClientFromRequest(req);
                    client.setClientId(parseId(req.getParameter("clientId")));
                    boolean updated  = clientService.updateClient(client);
                    log(req, "Updated", "Updated client: " + client.getClientName(), updated ? "Success" : "Failed");
                    out.print(updated
                        ? "{\"success\":true,\"message\":\"Client updated successfully.\"}"
                        : "{\"success\":false,\"message\":\"Update failed — client not found.\"}");
                    break;
                }
                case "delete": {
                    int clientId = parseId(req.getParameter("clientId"));
                    boolean del  = clientService.deleteClient(clientId);
                    log(req, "Deleted", "Deleted client ID: " + clientId, del ? "Success" : "Failed");
                    out.print(del
                        ? "{\"success\":true,\"message\":\"Client deleted successfully.\"}"
                        : "{\"success\":false,\"message\":\"Delete failed — client not found.\"}");
                    break;
                }

                default:
                    out.print("{\"error\":\"Unknown action\"}");
            }

        } catch (IllegalArgumentException e) {
            resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            out.print("{\"success\":false,\"message\":\"" + escape(e.getMessage()) + "\"}");

        } catch (SQLException e) {
            resp.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            out.print("{\"success\":false,\"message\":\"Database error: " + escape(e.getMessage()) + "\"}");
        }
    }

    // ─── Helpers ─────────────────────────────────────────────────────────────

    /** Reads form parameters and builds a Client object. */
    private Client buildClientFromRequest(HttpServletRequest req) {
        Client client = new Client();
        client.setClientName   (req.getParameter("clientName"));
        client.setCompanyName  (req.getParameter("clientCompany"));
        client.setContactPerson(req.getParameter("clientContact"));
        client.setEmail        (req.getParameter("clientEmail"));
        client.setPhone        (req.getParameter("clientPhone"));
        client.setCountry      (req.getParameter("clientCountry"));
        client.setAddress      (req.getParameter("clientAddress"));
        // status toggle: Active | Inactive
        String statusParam = req.getParameter("status");
        client.setStatus("Active".equalsIgnoreCase(statusParam) ? "Active" : "Inactive");
        return client;
    }

    /** Safely parse an integer ID. */
    private int parseId(String value) {
        try {
            return Integer.parseInt(value);
        } catch (NumberFormatException e) {
            throw new IllegalArgumentException("Invalid ID: " + value);
        }
    }

    /** Escapes characters unsafe inside a JSON string. */
    private String escape(String s) {
        if (s == null) return "";
        return s.replace("\\", "\\\\")
                .replace("\"", "\\\"")
                .replace("\n", "\\n")
                .replace("\r", "\\r");
    }

    /** Converts a single Client to a JSON object string. */
    private String clientToJson(Client c) {
        return "{" +
            "\"clientId\":"       + c.getClientId()                    + "," +
            "\"clientName\":\""   + escape(c.getClientName())          + "\"," +
            "\"companyName\":\""  + escape(c.getCompanyName())         + "\"," +
            "\"contactPerson\":\"" + escape(c.getContactPerson())      + "\"," +
            "\"email\":\""        + escape(c.getEmail())               + "\"," +
            "\"phone\":\""        + escape(c.getPhone())               + "\"," +
            "\"country\":\""      + escape(c.getCountry())             + "\"," +
            "\"address\":\""      + escape(c.getAddress())             + "\"," +
            "\"status\":\""       + escape(c.getStatus())              + "\"" +
        "}";
    }

    /** Converts a list of Clients to a JSON array string. */
    private String clientsToJson(List<Client> list) {
        StringBuilder sb = new StringBuilder("[");
        for (int i = 0; i < list.size(); i++) {
            if (i > 0) sb.append(",");
            sb.append(clientToJson(list.get(i)));
        }
        sb.append("]");
        return sb.toString();
    }
}
