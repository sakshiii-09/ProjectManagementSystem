package com.adda.pts.model;

/**
 * Model class representing a Client.
 */
public class Client {

    private int    clientId;
    private String clientName;
    private String companyName;
    private String contactPerson;
    private String email;
    private String phone;
    private String country;
    private String address;
    private String status;        // Active | Inactive

    // ─── Constructors ────────────────────────────────────────────────────────

    public Client() {}

    public Client(int clientId, String clientName, String companyName,
                  String contactPerson, String email, String phone,
                  String country, String status) {
        this.clientId      = clientId;
        this.clientName    = clientName;
        this.companyName   = companyName;
        this.contactPerson = contactPerson;
        this.email         = email;
        this.phone         = phone;
        this.country       = country;
        this.status        = status;
    }

    // ─── Getters & Setters ───────────────────────────────────────────────────

    public int    getClientId()                  { return clientId; }
    public void   setClientId(int v)             { this.clientId = v; }

    public String getClientName()                { return clientName; }
    public void   setClientName(String v)        { this.clientName = v; }

    public String getCompanyName()               { return companyName; }
    public void   setCompanyName(String v)       { this.companyName = v; }

    public String getContactPerson()             { return contactPerson; }
    public void   setContactPerson(String v)     { this.contactPerson = v; }

    public String getEmail()                     { return email; }
    public void   setEmail(String v)             { this.email = v; }

    public String getPhone()                     { return phone; }
    public void   setPhone(String v)             { this.phone = v; }

    public String getCountry()                   { return country; }
    public void   setCountry(String v)           { this.country = v; }

    public String getAddress()                   { return address; }
    public void   setAddress(String v)           { this.address = v; }

    public String getStatus()                    { return status; }
    public void   setStatus(String v)            { this.status = v; }

    @Override
    public String toString() {
        return "Client{clientId=" + clientId + ", clientName='" + clientName +
               "', company='" + companyName + "', status='" + status + "'}";
    }
}
