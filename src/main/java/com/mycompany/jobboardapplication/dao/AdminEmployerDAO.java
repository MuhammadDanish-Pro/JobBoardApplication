
package com.mycompany.jobboardapplication.dao;

import com.mycompany.jobboardapplication.model.AdminEmployer;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 *
 * @author COLORFUL
 */
public class AdminEmployerDAO {
    public List<AdminEmployer> findEmployers(String search)
            throws SQLException, ClassNotFoundException {
        String sql = """
            SELECT e.employer_id, u.username, u.email, u.phone_number, c.company_name
            FROM employer e JOIN `user` u ON e.user_id = u.user_id
            LEFT JOIN company c ON e.company_id = c.company_id
            WHERE u.usertype = 'EMPLOYER' AND (
                LOCATE(?, u.username) > 0 OR LOCATE(?, u.email) > 0
                OR LOCATE(?, COALESCE(u.phone_number, '')) > 0
                OR LOCATE(?, COALESCE(c.company_name, '')) > 0)
            ORDER BY e.employer_id DESC
            """;
        List<AdminEmployer> result = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            for (int i = 1; i <= 4; i++) ps.setString(i, search);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) result.add(new AdminEmployer(
                    rs.getInt("employer_id"), rs.getString("username"),
                    rs.getString("email"), rs.getString("phone_number"),
                    rs.getString("company_name")));
            }
        }
        return result;
    }

    public boolean updateEmployer(int id, String username, String email, String phone)
            throws SQLException, ClassNotFoundException {
        String sql = """
            UPDATE `user` u JOIN employer e ON u.user_id = e.user_id
            SET u.username = ?, u.email = ?, u.phone_number = ?
            WHERE e.employer_id = ? AND u.usertype = 'EMPLOYER'
            """;
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, username); ps.setString(2, email);
            ps.setString(3, phone); ps.setInt(4, id);
            return ps.executeUpdate() > 0;
        }
    }

    public enum DeleteResult { DELETED, NOT_FOUND, HAS_JOBS }

    // Lock the employer before checking jobs to prevent concurrent FK inserts.
    public DeleteResult deleteEmployer(int id)
            throws SQLException, ClassNotFoundException {
        try (Connection conn = DBConnection.getConnection()) {
            conn.setAutoCommit(false);
            try {
                int userId;
                try (PreparedStatement ps = conn.prepareStatement("""
                    SELECT u.user_id FROM employer e JOIN `user` u ON e.user_id = u.user_id
                    WHERE e.employer_id = ? AND u.usertype = 'EMPLOYER' FOR UPDATE
                    """)) {
                    ps.setInt(1, id);
                    try (ResultSet rs = ps.executeQuery()) {
                        if (!rs.next()) { conn.rollback(); return DeleteResult.NOT_FOUND; }
                        userId = rs.getInt(1);
                    }
                }
                try (PreparedStatement ps = conn.prepareStatement(
                        "SELECT jobs_id FROM jobs WHERE employer_id = ? LIMIT 1 FOR UPDATE")) {
                    ps.setInt(1, id);
                    try (ResultSet rs = ps.executeQuery()) {
                        if (rs.next()) { conn.rollback(); return DeleteResult.HAS_JOBS; }
                    }
                }
                try (PreparedStatement ps = conn.prepareStatement(
                        "DELETE FROM `user` WHERE user_id = ? AND usertype = 'EMPLOYER'")) {
                    ps.setInt(1, userId);
                    if (ps.executeUpdate() != 1) { conn.rollback(); return DeleteResult.NOT_FOUND; }
                }
                conn.commit();
                return DeleteResult.DELETED;
            } catch (SQLException | RuntimeException e) {
                conn.rollback();
                throw e;
            }
        }
    }
}
