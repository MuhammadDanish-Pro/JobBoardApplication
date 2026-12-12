package com.mycompany.jobboardapplication.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.HashMap;
import java.util.Map;

public class CompanyDAO {

    // The company linked to this employer user, or null if none has been set up yet
    public Map<String, Object> getByUser(int userId) throws ClassNotFoundException, SQLException {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(
                     "SELECT c.company_id, c.company_name, c.company_address, c.website "
                   + "FROM employer e JOIN company c ON e.company_id = c.company_id "
                   + "WHERE e.user_id = ?")) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                if (!rs.next()) {
                    return null;
                }
                Map<String, Object> c = new HashMap<>();
                c.put("companyId", rs.getInt("company_id"));
                c.put("name", rs.getString("company_name"));
                c.put("address", rs.getString("company_address"));
                c.put("website", rs.getString("website"));
                return c;
            }
        }
    }

    // Updates the employer's company, or creates one and links it. Returns false if the user has no employer row.
    public boolean save(int userId, String name, String address, String website)
            throws ClassNotFoundException, SQLException {
        try (Connection conn = DBConnection.getConnection()) {
            conn.setAutoCommit(false);
            try {
                int employerId;
                int companyId;
                boolean hasCompany;
                try (PreparedStatement ps = conn.prepareStatement(
                        "SELECT employer_id, company_id FROM employer WHERE user_id = ? FOR UPDATE")) {
                    ps.setInt(1, userId);
                    try (ResultSet rs = ps.executeQuery()) {
                        if (!rs.next()) {
                            conn.rollback();
                            return false;
                        }
                        employerId = rs.getInt("employer_id");
                        companyId = rs.getInt("company_id");
                        hasCompany = !rs.wasNull();
                    }
                }

                if (hasCompany) {
                    try (PreparedStatement ps = conn.prepareStatement(
                            "UPDATE company SET company_name = ?, company_address = ?, website = ? WHERE company_id = ?")) {
                        ps.setString(1, name);
                        ps.setString(2, address);
                        ps.setString(3, website);
                        ps.setInt(4, companyId);
                        ps.executeUpdate();
                    }
                } else {
                    try (PreparedStatement ps = conn.prepareStatement(
                            "INSERT INTO company (company_name, company_address, website) VALUES (?, ?, ?)",
                            Statement.RETURN_GENERATED_KEYS)) {
                        ps.setString(1, name);
                        ps.setString(2, address);
                        ps.setString(3, website);
                        ps.executeUpdate();
                        try (ResultSet keys = ps.getGeneratedKeys()) {
                            keys.next();
                            companyId = keys.getInt(1);
                        }
                    }
                    try (PreparedStatement ps = conn.prepareStatement(
                            "UPDATE employer SET company_id = ? WHERE employer_id = ?")) {
                        ps.setInt(1, companyId);
                        ps.setInt(2, employerId);
                        ps.executeUpdate();
                    }
                }
                conn.commit();
                return true;
            } catch (SQLException | RuntimeException e) {
                conn.rollback();
                throw e;
            }
        }
    }
}