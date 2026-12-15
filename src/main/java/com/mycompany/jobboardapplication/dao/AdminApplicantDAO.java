package com.mycompany.jobboardapplication.dao;

import com.mycompany.jobboardapplication.model.AdminApplicant;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 *
 * @author COLORFUL
 */
public class AdminApplicantDAO {
    public List<AdminApplicant> findApplicants(String search) throws SQLException, ClassNotFoundException {
        String sql = """
            SELECT s.seeker_id, u.username, s.fullname, u.email, u.phone_number,
                   s.education_level, s.work_experience
            FROM job_seeker s JOIN `user` u ON s.user_id = u.user_id
            WHERE u.usertype = 'JOB_SEEKER' AND (
                LOCATE(?, u.username) > 0 OR LOCATE(?, s.fullname) > 0
                OR LOCATE(?, u.email) > 0 OR LOCATE(?, COALESCE(u.phone_number, '')) > 0
                OR LOCATE(?, COALESCE(s.education_level, '')) > 0)
            ORDER BY s.seeker_id DESC
            """;
        List<AdminApplicant> result = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
            for (int i = 1; i <= 5; i++) ps.setString(i, search);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) result.add(new AdminApplicant(rs.getInt("seeker_id"),
                    rs.getString("username"), rs.getString("fullname"), rs.getString("email"),
                    rs.getString("phone_number"), rs.getString("education_level"), rs.getString("work_experience")));
            }
        }
        return result;
    }

    public boolean updateApplicant(int id, String username, String fullname, String email,
            String phone, String education, String experience) throws SQLException, ClassNotFoundException {
        String sql = """
            UPDATE `user` u JOIN job_seeker s ON u.user_id = s.user_id
            SET u.username = ?, s.fullname = ?, u.email = ?, u.phone_number = ?,
                s.education_level = ?, s.work_experience = ?
            WHERE s.seeker_id = ? AND u.usertype = 'JOB_SEEKER'
            """;
        try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, username); ps.setString(2, fullname); ps.setString(3, email);
            ps.setString(4, phone); ps.setString(5, education); ps.setString(6, experience); ps.setInt(7, id);
            return ps.executeUpdate() > 0;
        }
    }

    public enum DeleteResult { DELETED, NOT_FOUND, HAS_APPLICATIONS, HAS_SAVED_JOBS }

    public DeleteResult deleteApplicant(int id) throws SQLException, ClassNotFoundException {
        try (Connection conn = DBConnection.getConnection()) {
            conn.setAutoCommit(false);
            try {
                int userId;
                // Lock the parent rows before checking dependent records.
                try (PreparedStatement ps = conn.prepareStatement("""
                    SELECT u.user_id FROM job_seeker s JOIN `user` u ON s.user_id = u.user_id
                    WHERE s.seeker_id = ? AND u.usertype = 'JOB_SEEKER' FOR UPDATE
                    """)) {
                    ps.setInt(1, id);
                    try (ResultSet rs = ps.executeQuery()) {
                        if (!rs.next()) { conn.rollback(); return DeleteResult.NOT_FOUND; }
                        userId = rs.getInt(1);
                    }
                }
                if (hasDependent(conn, "SELECT application_id FROM applications WHERE seeker_id = ? LIMIT 1 FOR UPDATE", id)) {
                    conn.rollback(); return DeleteResult.HAS_APPLICATIONS;
                }
                if (hasDependent(conn, "SELECT job_saved_id FROM job_saved WHERE seeker_id = ? LIMIT 1 FOR UPDATE", id)) {
                    conn.rollback(); return DeleteResult.HAS_SAVED_JOBS;
                }
                try (PreparedStatement ps = conn.prepareStatement("DELETE FROM `user` WHERE user_id = ? AND usertype = 'JOB_SEEKER'")) {
                    ps.setInt(1, userId);
                    if (ps.executeUpdate() != 1) { conn.rollback(); return DeleteResult.NOT_FOUND; }
                }
                conn.commit(); return DeleteResult.DELETED;
            } catch (SQLException | RuntimeException e) {
                conn.rollback(); throw e;
            }
        }
    }

    private boolean hasDependent(Connection conn, String sql, int id) throws SQLException {
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) { return rs.next(); }
        }
    }
}
