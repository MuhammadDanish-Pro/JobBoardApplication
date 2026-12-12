package com.mycompany.jobboardapplication.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.HashSet;
import java.util.Set;

public class SavedJobDAO {

    public Set<Integer> getSavedJobIds(int userId) throws ClassNotFoundException, SQLException {
        Set<Integer> ids = new HashSet<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(
                     "SELECT js.jobs_id FROM job_saved js "
                   + "JOIN job_seeker s ON js.seeker_id = s.seeker_id WHERE s.user_id = ?")) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    ids.add(rs.getInt(1));
                }
            }
        }
        return ids;
    }

    // Saves the job if it is not saved yet, removes it if it is. Returns true when it is saved afterwards.
    public boolean toggle(int jobId, int seekerId) throws ClassNotFoundException, SQLException {
        try (Connection conn = DBConnection.getConnection()) {
            try (PreparedStatement del = conn.prepareStatement(
                    "DELETE FROM job_saved WHERE jobs_id = ? AND seeker_id = ?")) {
                del.setInt(1, jobId);
                del.setInt(2, seekerId);
                if (del.executeUpdate() > 0) {
                    return false;
                }
            }
            try (PreparedStatement ins = conn.prepareStatement(
                    "INSERT INTO job_saved (jobs_id, seeker_id) VALUES (?, ?)")) {
                ins.setInt(1, jobId);
                ins.setInt(2, seekerId);
                ins.executeUpdate();
                return true;
            }
        }
    }

    public int count(int seekerId) throws ClassNotFoundException, SQLException {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement("SELECT COUNT(*) FROM job_saved WHERE seeker_id = ?")) {
            ps.setInt(1, seekerId);
            try (ResultSet rs = ps.executeQuery()) {
                rs.next();
                return rs.getInt(1);
            }
        }
    }
}