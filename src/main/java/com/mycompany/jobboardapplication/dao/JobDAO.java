/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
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
 *
 * @author Muhammad Danish
 */
public class JobDAO {

    // Save a new job for the employer that belongs to this user
    public boolean addJob(int userId, String title, String description, BigDecimal salary, String type)
            throws ClassNotFoundException, SQLException {
        Connection conn = DBConnection.getConnection();

        PreparedStatement psFind = conn.prepareStatement("SELECT employer_id FROM employer WHERE user_id = ?");
        psFind.setInt(1, userId);
        ResultSet rs = psFind.executeQuery();

        if (!rs.next()) {
            rs.close();
            psFind.close();
            conn.close();
            return false;
        }
        int employerId = rs.getInt("employer_id");
        rs.close();
        psFind.close();

        PreparedStatement ps = conn.prepareStatement(
                "INSERT INTO jobs (title, description, salary, type, employer_id) VALUES (?, ?, ?, ?, ?)");
        ps.setString(1, title);
        ps.setString(2, description);
        ps.setBigDecimal(3, salary);
        ps.setString(4, type);
        ps.setInt(5, employerId);
        int rows = ps.executeUpdate();

        ps.close();
        conn.close();
        return rows > 0;
    }

    // NEW: get all jobs posted by this user (newest first)
    public List<Map<String, Object>> getJobsByUser(int userId) throws ClassNotFoundException, SQLException {
        List<Map<String, Object>> list = new ArrayList<>();

        Connection conn = DBConnection.getConnection();
        PreparedStatement ps = conn.prepareStatement(
                "SELECT j.jobs_id, j.title, j.salary, j.type "
              + "FROM jobs j JOIN employer e ON j.employer_id = e.employer_id "
              + "WHERE e.user_id = ? ORDER BY j.jobs_id DESC");
        ps.setInt(1, userId);
        ResultSet rs = ps.executeQuery();

        while (rs.next()) {
            Map<String, Object> row = new HashMap<>();
            row.put("jobId", rs.getInt("jobs_id"));
            row.put("title", rs.getString("title"));
            row.put("salary", rs.getBigDecimal("salary"));
            row.put("type", rs.getString("type"));
            list.add(row);
        }

        rs.close();
        ps.close();
        conn.close();
        return list;
    }
}