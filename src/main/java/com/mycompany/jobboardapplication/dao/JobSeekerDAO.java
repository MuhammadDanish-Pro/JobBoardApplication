package com.mycompany.jobboardapplication.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.HashMap;
import java.util.Map;

public class JobSeekerDAO {

    // Profile row for this user, or null if the user has no job_seeker row yet
    public Map<String, Object> getProfile(int userId) throws ClassNotFoundException, SQLException {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(
                     "SELECT seeker_id, fullname, resume, work_experience, education_level "
                   + "FROM job_seeker WHERE user_id = ?")) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                if (!rs.next()) {
                    return null;
                }
                Map<String, Object> p = new HashMap<>();
                p.put("seekerId", rs.getInt("seeker_id"));
                p.put("fullname", rs.getString("fullname"));
                p.put("resume", rs.getString("resume"));
                p.put("workExperience", rs.getString("work_experience"));
                p.put("educationLevel", rs.getString("education_level"));
                return p;
            }
        }
    }

    //check if the user also have the row inside job seeker table
    public int ensureSeeker(int userId, String defaultName) throws ClassNotFoundException, SQLException {
        try (Connection conn = DBConnection.getConnection()) {
            try (PreparedStatement ps = conn.prepareStatement("SELECT seeker_id FROM job_seeker WHERE user_id = ?")) {
                ps.setInt(1, userId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        return rs.getInt("seeker_id");
                    }
                }
            }
            //if there is no then insert into it
            try (PreparedStatement ps = conn.prepareStatement(
                    "INSERT INTO job_seeker (fullname, user_id) VALUES (?, ?)", Statement.RETURN_GENERATED_KEYS)) {
                ps.setString(1, defaultName);
                ps.setInt(2, userId);
                ps.executeUpdate();
                try (ResultSet keys = ps.getGeneratedKeys()) {
                    keys.next();
                    return keys.getInt(1);
                }
            }
        }
    }

    // Creates or updates the profile. resumeFile == null keeps the existing resume. Returns seeker_id.
    public int saveProfile(int userId, String fullname, String resumeFile, String workExperience, String educationLevel)
            throws ClassNotFoundException, SQLException {
        int seekerId = ensureSeeker(userId, fullname);
        String sql = resumeFile == null
                ? "UPDATE job_seeker SET fullname = ?, work_experience = ?, education_level = ? WHERE seeker_id = ?"
                : "UPDATE job_seeker SET fullname = ?, work_experience = ?, education_level = ?, resume = ? WHERE seeker_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, fullname);
            ps.setString(2, workExperience);
            ps.setString(3, educationLevel);
            if (resumeFile == null) {
                ps.setInt(4, seekerId);
            } else {
                ps.setString(4, resumeFile);
                ps.setInt(5, seekerId);
            }
            ps.executeUpdate();
        }
        return seekerId;
    }
}