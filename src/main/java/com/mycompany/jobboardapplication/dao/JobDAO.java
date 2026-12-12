package com.mycompany.jobboardapplication.dao;

import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * @author Muhammad Danish
 */
public class JobDAO {

    // Save a new job for the employer that belongs to this user
    public boolean addJob(int userId, String title, String description, BigDecimal salary, String type)
            throws ClassNotFoundException, SQLException {
        try (Connection conn = DBConnection.getConnection()) {
            int employerId;
            try (PreparedStatement psFind = conn.prepareStatement("SELECT employer_id FROM employer WHERE user_id = ?")) {
                psFind.setInt(1, userId);
                try (ResultSet rs = psFind.executeQuery()) {
                    if (!rs.next()) {
                        return false;
                    }
                    employerId = rs.getInt("employer_id");
                }
            }
            try (PreparedStatement ps = conn.prepareStatement(
                    "INSERT INTO jobs (title, description, salary, type, employer_id) VALUES (?, ?, ?, ?, ?)")) {
                ps.setString(1, title);
                ps.setString(2, description);
                ps.setBigDecimal(3, salary);
                ps.setString(4, type);
                ps.setInt(5, employerId);
                return ps.executeUpdate() > 0;
            }
        }
    }

    // All jobs posted by this employer user (newest first)
    public List<Map<String, Object>> getJobsByUser(int userId) throws ClassNotFoundException, SQLException {
        List<Map<String, Object>> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(
                     "SELECT j.jobs_id, j.title, j.salary, j.type "
                   + "FROM jobs j JOIN employer e ON j.employer_id = e.employer_id "
                   + "WHERE e.user_id = ? ORDER BY j.jobs_id DESC")) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Map<String, Object> row = new HashMap<>();
                    row.put("jobId", rs.getInt("jobs_id"));
                    row.put("title", rs.getString("title"));
                    row.put("salary", rs.getBigDecimal("salary"));
                    row.put("type", rs.getString("type"));
                    list.add(row);
                }
            }
        }
        return list;
    }

    // NEW: every job on the board, with the company name (newest first)
    public List<Map<String, Object>> getAllJobs() throws ClassNotFoundException, SQLException {
        List<Map<String, Object>> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(BASE_SELECT + " ORDER BY j.jobs_id DESC");
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(mapRow(rs));
            }
        }
        return list;
    }

    // NEW: one job by id, or null if it does not exist
    public Map<String, Object> getJobById(int jobId) throws ClassNotFoundException, SQLException {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(BASE_SELECT + " WHERE j.jobs_id = ?")) {
            ps.setInt(1, jobId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? mapRow(rs) : null;
            }
        }
    }

    private static final String BASE_SELECT =
            "SELECT j.jobs_id, j.title, j.description, j.salary, j.type, c.company_name "
          + "FROM jobs j "
          + "JOIN employer e ON j.employer_id = e.employer_id "
          + "LEFT JOIN company c ON e.company_id = c.company_id";

    private Map<String, Object> mapRow(ResultSet rs) throws SQLException {
        Map<String, Object> row = new HashMap<>();
        row.put("jobId", rs.getInt("jobs_id"));
        row.put("title", rs.getString("title"));
        row.put("description", rs.getString("description"));
        row.put("salary", rs.getBigDecimal("salary"));
        row.put("type", rs.getString("type"));
        String company = rs.getString("company_name");
        row.put("company", company == null || company.trim().isEmpty() ? "Independent employer" : company);
        return row;
    }
    
    
    
    
    
        /** One job, only if it belongs to this user (employer). Returns null if not found. */
    public Map<String, Object> getJobForEmployer(int jobId, int userId) throws SQLException, ClassNotFoundException {
        String sql = "SELECT j.jobs_id, j.title, j.description, j.salary, j.type "
                + "FROM jobs j JOIN employer e ON j.employer_id = e.employer_id "
                + "WHERE j.jobs_id = ? AND e.user_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, jobId);
            ps.setInt(2, userId);
            try (ResultSet rs = ps.executeQuery()) {
                if (!rs.next()) return null;
                Map<String, Object> job = new HashMap<>();
                job.put("jobId", rs.getInt("jobs_id"));
                job.put("title", rs.getString("title"));
                job.put("description", rs.getString("description"));
                job.put("salary", rs.getBigDecimal("salary"));
                job.put("type", rs.getString("type"));
                return job;
            }
        }
    }
 
    /** Updates a job only if it belongs to this user. Returns true if a row was changed. */
    public boolean updateJob(int jobId, int userId, String title, String description,
                             BigDecimal salary, String type) throws SQLException, ClassNotFoundException {
        String sql = "UPDATE jobs j JOIN employer e ON j.employer_id = e.employer_id "
                + "SET j.title = ?, j.description = ?, j.salary = ?, j.type = ? "
                + "WHERE j.jobs_id = ? AND e.user_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, title);
            ps.setString(2, description);
            if (salary == null) {
                ps.setNull(3, java.sql.Types.DECIMAL);
            } else {
                ps.setBigDecimal(3, salary);
            }
            ps.setString(4, type);
            ps.setInt(5, jobId);
            ps.setInt(6, userId);
            return ps.executeUpdate() > 0;
        }
    }
 
    /**
     * Deletes a job only if it belongs to this user.
     * The database also deletes its applications and saved entries (ON DELETE CASCADE).
     */
    public boolean deleteJob(int jobId, int userId) throws SQLException, ClassNotFoundException {
        String sql = "DELETE j FROM jobs j JOIN employer e ON j.employer_id = e.employer_id "
                + "WHERE j.jobs_id = ? AND e.user_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, jobId);
            ps.setInt(2, userId);
            return ps.executeUpdate() > 0;
        }
    }
}