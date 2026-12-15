package com.mycompany.jobboardapplication.dao;

import com.mycompany.jobboardapplication.model.AdminJob;
import java.math.BigDecimal;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 *
 * @author COLORFUL
 */
public class AdminJobDAO {
    public List<AdminJob> findJobs(String search) throws SQLException, ClassNotFoundException {
        String sql = """
            SELECT j.jobs_id, j.title, j.description, j.salary, j.type,
                   u.username AS employer_name, c.company_name
            FROM jobs j JOIN employer e ON j.employer_id = e.employer_id
            JOIN `user` u ON e.user_id = u.user_id
            LEFT JOIN company c ON e.company_id = c.company_id
            WHERE LOCATE(?, j.title) > 0 OR LOCATE(?, j.description) > 0
               OR LOCATE(?, u.username) > 0 OR LOCATE(?, COALESCE(c.company_name, '')) > 0
               OR LOCATE(?, REPLACE(j.type, '_', ' ')) > 0
               OR LOCATE(?, j.type) > 0
            ORDER BY j.jobs_id DESC
            """;
        List<AdminJob> jobs = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
            for (int i = 1; i <= 6; i++) ps.setString(i, search);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) jobs.add(new AdminJob(rs.getInt("jobs_id"), rs.getString("title"),
                    rs.getString("description"), rs.getBigDecimal("salary"), rs.getString("type"),
                    rs.getString("employer_name"), rs.getString("company_name")));
            }
        }
        return jobs;
    }

    public boolean updateJob(int id, String title, String description, BigDecimal salary, String type)
            throws SQLException, ClassNotFoundException {
        String sql = "UPDATE jobs SET title = ?, description = ?, salary = ?, type = ? WHERE jobs_id = ?";
        try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, title); ps.setString(2, description);
            if (salary == null) ps.setNull(3, Types.DECIMAL); else ps.setBigDecimal(3, salary);
            ps.setString(4, type); ps.setInt(5, id);
            return ps.executeUpdate() > 0;
        }
    }

    public enum DeleteResult { DELETED, NOT_FOUND, HAS_APPLICATIONS, HAS_SAVED_JOBS }

    public DeleteResult deleteJob(int id) throws SQLException, ClassNotFoundException {
        try (Connection conn = DBConnection.getConnection()) {
            conn.setAutoCommit(false);
            try {
                // Lock the job before checking dependencies; FK inserts must acquire a parent lock.
                if (!exists(conn, "SELECT jobs_id FROM jobs WHERE jobs_id = ? FOR UPDATE", id)) {
                    conn.rollback(); return DeleteResult.NOT_FOUND;
                }
                if (exists(conn, "SELECT application_id FROM applications WHERE jobs_id = ? LIMIT 1 FOR UPDATE", id)) {
                    conn.rollback(); return DeleteResult.HAS_APPLICATIONS;
                }
                if (exists(conn, "SELECT job_saved_id FROM job_saved WHERE jobs_id = ? LIMIT 1 FOR UPDATE", id)) {
                    conn.rollback(); return DeleteResult.HAS_SAVED_JOBS;
                }
                try (PreparedStatement ps = conn.prepareStatement("DELETE FROM jobs WHERE jobs_id = ?")) {
                    ps.setInt(1, id);
                    if (ps.executeUpdate() != 1) { conn.rollback(); return DeleteResult.NOT_FOUND; }
                }
                conn.commit(); return DeleteResult.DELETED;
            } catch (SQLException | RuntimeException e) {
                conn.rollback(); throw e;
            }
        }
    }

    private boolean exists(Connection conn, String sql, int id) throws SQLException {
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) { return rs.next(); }
        }
    }
}
