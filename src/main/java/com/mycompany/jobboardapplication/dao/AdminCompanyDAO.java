package com.mycompany.jobboardapplication.dao;

import com.mycompany.jobboardapplication.model.AdminCompany;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 *
 * @author COLORFUL
 */
public class AdminCompanyDAO {
    public List<AdminCompany> findCompanies(String search) throws SQLException, ClassNotFoundException {
        String sql = """
            SELECT c.company_id, c.company_name, c.company_address, c.website,
                (SELECT COUNT(*) FROM employer e WHERE e.company_id=c.company_id) AS employer_count,
                (SELECT COUNT(*) FROM jobs j JOIN employer e ON j.employer_id=e.employer_id
                    WHERE e.company_id=c.company_id) AS job_count
            FROM company c
            WHERE LOCATE(?, c.company_name)>0
               OR LOCATE(?, COALESCE(c.company_address,''))>0
               OR LOCATE(?, COALESCE(c.website,''))>0
            ORDER BY c.company_id DESC
            """;
        List<AdminCompany> companies = new ArrayList<>();
        try (Connection conn=DBConnection.getConnection(); PreparedStatement ps=conn.prepareStatement(sql)) {
            for(int i=1;i<=3;i++) ps.setString(i, search);
            try(ResultSet rs=ps.executeQuery()) {
                while(rs.next()) companies.add(new AdminCompany(rs.getInt("company_id"),
                    rs.getString("company_name"), rs.getString("company_address"), rs.getString("website"),
                    rs.getLong("employer_count"), rs.getLong("job_count")));
            }
        }
        return companies;
    }
    public boolean updateCompany(int id, String name, String address, String website)
            throws SQLException, ClassNotFoundException {
        try(Connection conn=DBConnection.getConnection(); PreparedStatement ps=conn.prepareStatement(
                "UPDATE company SET company_name=?, company_address=?, website=? WHERE company_id=?")) {
            ps.setString(1,name);
            ps.setString(2,address.isEmpty()?null:address);
            ps.setString(3,website.isEmpty()?null:website);
            ps.setInt(4,id);
            return ps.executeUpdate()>0;
        }
    }
    public enum DeleteResult { DELETED, NOT_FOUND, HAS_EMPLOYERS }
    public DeleteResult deleteCompany(int id) throws SQLException, ClassNotFoundException {
        try(Connection conn=DBConnection.getConnection()) {
            conn.setAutoCommit(false);
            try {
                if(!exists(conn,"SELECT company_id FROM company WHERE company_id=? FOR UPDATE",id)) {
                    conn.rollback(); return DeleteResult.NOT_FOUND;
                }
                if(exists(conn,"SELECT employer_id FROM employer WHERE company_id=? LIMIT 1 FOR UPDATE",id)) {
                    conn.rollback(); return DeleteResult.HAS_EMPLOYERS;
                }
                try(PreparedStatement ps=conn.prepareStatement("DELETE FROM company WHERE company_id=?")) {
                    ps.setInt(1,id);
                    if(ps.executeUpdate()!=1) { conn.rollback(); return DeleteResult.NOT_FOUND; }
                }
                conn.commit(); return DeleteResult.DELETED;
            } catch(SQLException | RuntimeException e) {
                conn.rollback(); throw e;
            }
        }
    }
    private boolean exists(Connection conn,String sql,int id) throws SQLException {
        try(PreparedStatement ps=conn.prepareStatement(sql)) {
            ps.setInt(1,id);
            try(ResultSet rs=ps.executeQuery()) { return rs.next(); }
        }
    }
}
