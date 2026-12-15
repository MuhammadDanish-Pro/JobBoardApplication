package com.mycompany.jobboardapplication.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * Everything the job seeker dashboard needs.
 * Every method takes the logged-in USER id (user.user_id) and finds the seeker from it,
 * so a job seeker can only ever see or change their own data.
 */
public class SeekerDAO {

    /** Account + profile in one map. Returns null if the user has no job_seeker row. */
    public Map<String, Object> getProfile(int userId) throws SQLException, ClassNotFoundException {
        String sql = "SELECT u.username, u.email, u.phone_number, "
                + "s.fullname, s.resume, s.work_experience, s.education_level "
                + "FROM `user` u JOIN job_seeker s ON s.user_id = u.user_id "
                + "WHERE u.user_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                if (!rs.next()) return null;
                Map<String, Object> p = new HashMap<>();
                p.put("username", rs.getString("username"));
                p.put("email", rs.getString("email"));
                p.put("phone", rs.getString("phone_number"));
                p.put("fullname", rs.getString("fullname"));
                p.put("resume", rs.getString("resume"));
                p.put("workExperience", rs.getString("work_experience"));
                p.put("educationLevel", rs.getString("education_level"));
                return p;
            }
        }
    }

    /** Updates phone (user table) and name, education, experience (job_seeker table) together. */
    public boolean updateProfile(int userId, String fullname, String phone,
                                 String educationLevel, String workExperience)
            throws SQLException, ClassNotFoundException {
        String sqlUser = "UPDATE `user` SET phone_number = ? WHERE user_id = ?";
        String sqlSeeker = "UPDATE job_seeker SET fullname = ?, education_level = ?, work_experience = ? WHERE user_id = ?";
        try (Connection conn = DBConnection.getConnection()) {
            conn.setAutoCommit(false);
            try (PreparedStatement p1 = conn.prepareStatement(sqlUser);
                 PreparedStatement p2 = conn.prepareStatement(sqlSeeker)) {

                if (phone == null || phone.isEmpty()) {
                    p1.setNull(1, java.sql.Types.VARCHAR);
                } else {
                    p1.setString(1, phone);
                }
                p1.setInt(2, userId);
                p1.executeUpdate();

                p2.setString(1, fullname);
                p2.setString(2, educationLevel == null || educationLevel.isEmpty() ? null : educationLevel);
                p2.setString(3, workExperience == null || workExperience.isEmpty() ? null : workExperience);
                p2.setInt(4, userId);
                int rows = p2.executeUpdate();

                if (rows == 0) {
                    conn.rollback();
                    return false;
                }
                conn.commit();
                return true;
            } catch (SQLException e) {
                conn.rollback();
                throw e;
            }
        }
    }

    /** All applications of this job seeker, newest first. */
    public List<Map<String, Object>> getApplications(int userId) throws SQLException, ClassNotFoundException {
        String sql = "SELECT a.application_id, a.status, a.applied_date, a.cover_letter, "
                + "j.jobs_id, j.title, j.type, j.salary, c.company_name "
                + "FROM applications a "
                + "JOIN job_seeker s ON a.seeker_id = s.seeker_id "
                + "JOIN jobs j ON a.jobs_id = j.jobs_id "
                + "JOIN employer e ON j.employer_id = e.employer_id "
                + "LEFT JOIN company c ON e.company_id = c.company_id "
                + "WHERE s.user_id = ? ORDER BY a.applied_date DESC, a.application_id DESC";
        List<Map<String, Object>> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Map<String, Object> m = new HashMap<>();
                    m.put("applicationId", rs.getInt("application_id"));
                    m.put("status", rs.getString("status"));
                    m.put("appliedDate", rs.getTimestamp("applied_date"));
                    m.put("coverLetter", rs.getString("cover_letter"));
                    m.put("jobId", rs.getInt("jobs_id"));
                    m.put("title", rs.getString("title"));
                    m.put("type", rs.getString("type"));
                    m.put("salary", rs.getBigDecimal("salary"));
                    m.put("company", rs.getString("company_name"));
                    list.add(m);
                }
            }
        }
        return list;
    }

    /** All saved jobs of this job seeker, most recently saved first. */
    public List<Map<String, Object>> getSavedJobs(int userId) throws SQLException, ClassNotFoundException {
        String sql = "SELECT sv.saved_date, j.jobs_id, j.title, j.type, j.salary, j.description, "
                + "c.company_name, c.company_address "
                + "FROM job_saved sv "
                + "JOIN job_seeker s ON sv.seeker_id = s.seeker_id "
                + "JOIN jobs j ON sv.jobs_id = j.jobs_id "
                + "JOIN employer e ON j.employer_id = e.employer_id "
                + "LEFT JOIN company c ON e.company_id = c.company_id "
                + "WHERE s.user_id = ? ORDER BY sv.saved_date DESC, sv.job_saved_id DESC";
        List<Map<String, Object>> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Map<String, Object> m = new HashMap<>();
                    m.put("savedDate", rs.getTimestamp("saved_date"));
                    m.put("jobId", rs.getInt("jobs_id"));
                    m.put("title", rs.getString("title"));
                    m.put("type", rs.getString("type"));
                    m.put("salary", rs.getBigDecimal("salary"));
                    m.put("description", rs.getString("description"));
                    m.put("company", rs.getString("company_name"));
                    m.put("address", rs.getString("company_address"));
                    list.add(m);
                }
            }
        }
        return list;
    }

    /** Numbers for the dashboard cards: {total applications, pending, accepted, saved jobs}. */
    public int[] getCounts(int userId) throws SQLException, ClassNotFoundException {
        String sqlApps = "SELECT COUNT(*) AS total, SUM(a.status = 'PENDING') AS pending, "
                + "SUM(a.status = 'ACCEPTED') AS accepted "
                + "FROM applications a JOIN job_seeker s ON a.seeker_id = s.seeker_id "
                + "WHERE s.user_id = ?";
        String sqlSaved = "SELECT COUNT(*) FROM job_saved sv JOIN job_seeker s ON sv.seeker_id = s.seeker_id "
                + "WHERE s.user_id = ?";
        int[] counts = new int[4];
        try (Connection conn = DBConnection.getConnection()) {
            try (PreparedStatement ps = conn.prepareStatement(sqlApps)) {
                ps.setInt(1, userId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        counts[0] = rs.getInt("total");
                        counts[1] = rs.getInt("pending");
                        counts[2] = rs.getInt("accepted");
                    }
                }
            }
            try (PreparedStatement ps = conn.prepareStatement(sqlSaved)) {
                ps.setInt(1, userId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) counts[3] = rs.getInt(1);
                }
            }
        }
        return counts;
    }
}