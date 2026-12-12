package com.mycompany.jobboardapplication.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;

public class ApplicationDAO {

    /* ===================== job seeker side ===================== */

    public boolean hasApplied(int jobId, int seekerId) throws ClassNotFoundException, SQLException {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(
                     "SELECT 1 FROM applications WHERE jobs_id = ? AND seeker_id = ?")) {
            ps.setInt(1, jobId);
            ps.setInt(2, seekerId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    // status and applied_date use the table defaults (PENDING, now)
    public boolean apply(int jobId, int seekerId, String coverLetter) throws ClassNotFoundException, SQLException {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(
                     "INSERT INTO applications (cover_letter, jobs_id, seeker_id) VALUES (?, ?, ?)")) {
            ps.setString(1, coverLetter);
            ps.setInt(2, jobId);
            ps.setInt(3, seekerId);
            return ps.executeUpdate() > 0;
        }
    }

    public Set<Integer> getAppliedJobIds(int userId) throws ClassNotFoundException, SQLException {
        Set<Integer> ids = new HashSet<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(
                     "SELECT a.jobs_id FROM applications a "
                   + "JOIN job_seeker s ON a.seeker_id = s.seeker_id WHERE s.user_id = ?")) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    ids.add(rs.getInt(1));
                }
            }
        }
        return ids;
    }

    /* ===================== employer side (NEW) ===================== */

    // Applications for jobs owned by this employer user. jobId and status are optional filters (null = all).
    public List<Map<String, Object>> getForEmployer(int userId, Integer jobId, String status)
            throws ClassNotFoundException, SQLException {
        StringBuilder sql = new StringBuilder(
                "SELECT a.application_id, a.cover_letter, a.status, a.applied_date, "
              + "j.jobs_id, j.title, "
              + "s.fullname, s.resume, s.work_experience, s.education_level, "
              + "u.email, u.phone_number "
              + "FROM applications a "
              + "JOIN jobs j ON a.jobs_id = j.jobs_id "
              + "JOIN employer e ON j.employer_id = e.employer_id "
              + "JOIN job_seeker s ON a.seeker_id = s.seeker_id "
              + "JOIN `user` u ON s.user_id = u.user_id "
              + "WHERE e.user_id = ? ");
        if (jobId != null) sql.append("AND j.jobs_id = ? ");
        if (status != null) sql.append("AND a.status = ? ");
        sql.append("ORDER BY a.applied_date DESC, a.application_id DESC");

        List<Map<String, Object>> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql.toString())) {
            int i = 1;
            ps.setInt(i++, userId);
            if (jobId != null) ps.setInt(i++, jobId);
            if (status != null) ps.setString(i++, status);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Map<String, Object> row = new HashMap<>();
                    row.put("applicationId", rs.getInt("application_id"));
                    row.put("coverLetter", rs.getString("cover_letter"));
                    row.put("status", rs.getString("status"));
                    row.put("appliedDate", rs.getTimestamp("applied_date"));
                    row.put("jobId", rs.getInt("jobs_id"));
                    row.put("jobTitle", rs.getString("title"));
                    row.put("fullname", rs.getString("fullname"));
                    row.put("resume", rs.getString("resume"));
                    row.put("workExperience", rs.getString("work_experience"));
                    row.put("educationLevel", rs.getString("education_level"));
                    row.put("email", rs.getString("email"));
                    row.put("phone", rs.getString("phone_number"));
                    list.add(row);
                }
            }
        }
        return list;
    }

    // {total, pending, accepted} across all of this employer's jobs
    public int[] getStats(int userId) throws ClassNotFoundException, SQLException {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(
                     "SELECT COUNT(*), "
                   + "COALESCE(SUM(a.status = 'PENDING'), 0), "
                   + "COALESCE(SUM(a.status = 'ACCEPTED'), 0) "
                   + "FROM applications a "
                   + "JOIN jobs j ON a.jobs_id = j.jobs_id "
                   + "JOIN employer e ON j.employer_id = e.employer_id "
                   + "WHERE e.user_id = ?")) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                rs.next();
                return new int[]{rs.getInt(1), rs.getInt(2), rs.getInt(3)};
            }
        }
    }

    // jobId -> number of applicants, for this employer's jobs
    public Map<Integer, Integer> getApplicantCounts(int userId) throws ClassNotFoundException, SQLException {
        Map<Integer, Integer> map = new HashMap<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(
                     "SELECT a.jobs_id, COUNT(*) FROM applications a "
                   + "JOIN jobs j ON a.jobs_id = j.jobs_id "
                   + "JOIN employer e ON j.employer_id = e.employer_id "
                   + "WHERE e.user_id = ? GROUP BY a.jobs_id")) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    map.put(rs.getInt(1), rs.getInt(2));
                }
            }
        }
        return map;
    }

    // Does this application belong to one of this employer's jobs?
    public boolean ownsApplication(int applicationId, int userId) throws ClassNotFoundException, SQLException {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(
                     "SELECT 1 FROM applications a "
                   + "JOIN jobs j ON a.jobs_id = j.jobs_id "
                   + "JOIN employer e ON j.employer_id = e.employer_id "
                   + "WHERE a.application_id = ? AND e.user_id = ?")) {
            ps.setInt(1, applicationId);
            ps.setInt(2, userId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    public void updateStatus(int applicationId, String status) throws ClassNotFoundException, SQLException {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(
                     "UPDATE applications SET status = ? WHERE application_id = ?")) {
            ps.setString(1, status);
            ps.setInt(2, applicationId);
            ps.executeUpdate();
        }
    }

    // May this employer download this resume? Only if the owner applied to one of the employer's jobs.
    public boolean canViewResume(String resumeFile, int userId) throws ClassNotFoundException, SQLException {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(
                     "SELECT 1 FROM job_seeker s "
                   + "JOIN applications a ON a.seeker_id = s.seeker_id "
                   + "JOIN jobs j ON a.jobs_id = j.jobs_id "
                   + "JOIN employer e ON j.employer_id = e.employer_id "
                   + "WHERE s.resume = ? AND e.user_id = ? LIMIT 1")) {
            ps.setString(1, resumeFile);
            ps.setInt(2, userId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }
}