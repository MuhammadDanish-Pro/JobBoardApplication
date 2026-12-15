
package com.mycompany.jobboardapplication.dao;

import com.mycompany.jobboardapplication.model.AdminDashboardStats;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

public class AdminDAO {

    // Retrieve all administrator dashboard statistics
    public AdminDashboardStats getDashboardStats()
            throws SQLException, ClassNotFoundException {

        String sql = """
            SELECT
                (SELECT COUNT(*) FROM employer)
                    AS total_employers,
                (SELECT COUNT(*) FROM job_seeker)
                    AS total_applicants,
                (SELECT COUNT(*) FROM jobs)
                    AS total_jobs,
                (SELECT COUNT(*) FROM company)
                    AS total_companies
            """;

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            if (rs.next()) {

                return new AdminDashboardStats(
                    rs.getLong("total_employers"),
                    rs.getLong("total_applicants"),
                    rs.getLong("total_jobs"),
                    rs.getLong("total_companies")
                );
            }

            throw new SQLException(
                    "Unable to retrieve dashboard statistics.");
        }
    }
}
