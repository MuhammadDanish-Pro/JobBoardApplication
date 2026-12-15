/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package com.mycompany.jobboardapplication.dao;

import com.mycompany.jobboardapplication.model.User;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

/**
 *
 * @author Muhammad Danish
 */
public class UserDAO {
    
    //check if the email already exist or not
    public boolean emailExist(String email) throws ClassNotFoundException, SQLException {
        String sql = "SELECT USER_ID FROM USER WHERE EMAIL = ?";
        Connection conn = DBConnection.getConnection();
        PreparedStatement ps = conn.prepareStatement(sql);
        
        ps.setString(1, email);
        
        ResultSet rs = ps.executeQuery();
        boolean exists = rs.next();
        
        rs.close();
        ps.close();
        conn.close();
        
        return exists;
    }
    
    //register user
    public boolean registerUser(User user) throws ClassNotFoundException, SQLException {
        String sql = "INSERT INTO USER (USERNAME, EMAIL, PASSWORD, PHONE_NUMBER, USERTYPE) VALUES (?, ?, ?, ?, ?)";
        Connection conn = DBConnection.getConnection();
        PreparedStatement ps = conn.prepareStatement(sql, java.sql.Statement.RETURN_GENERATED_KEYS);

        ps.setString(1, user.getUsername());
        ps.setString(2, user.getEmail());
        ps.setString(3, user.getPassword());
        ps.setString(4, user.getPhoneNumber());
        ps.setString(5, user.getUserType());

        int rowsAffected = ps.executeUpdate();

        // if this user is a JOB_SEEKER, also create the job_seeker row
                if (rowsAffected > 0 && "EMPLOYER".equalsIgnoreCase(user.getUserType())) {
                    ResultSet keys = ps.getGeneratedKeys();
                    if (keys.next()) {
                        int newUserId = keys.getInt(1);
                        PreparedStatement psEmp = conn.prepareStatement(
                                "INSERT INTO EMPLOYER (USER_ID, COMPANY_ID) VALUES (?, NULL)");
                        psEmp.setInt(1, newUserId);
                        psEmp.executeUpdate();
                        psEmp.close();
                    }
                    keys.close();
                } else if (rowsAffected > 0 && "JOB_SEEKER".equalsIgnoreCase(user.getUserType())) {
                    ResultSet keys = ps.getGeneratedKeys();
                    if (keys.next()) {
                        int newUserId = keys.getInt(1);
                        PreparedStatement psSeeker = conn.prepareStatement(
                                "INSERT INTO JOB_SEEKER (FULLNAME, USER_ID) VALUES (?, ?)");
                        psSeeker.setString(1, user.getUsername());
                        psSeeker.setInt(2, newUserId);
                        psSeeker.executeUpdate();
                        psSeeker.close();
                    }
                    keys.close();
                }

        ps.close();
        conn.close();

        return rowsAffected > 0;
    }
    
    public User loginUser(String email, String password) throws ClassNotFoundException, SQLException {
        String sql = "SELECT USER_ID, USERNAME, EMAIL, PHONE_NUMBER, USERTYPE FROM USER WHERE EMAIL = ? AND PASSWORD = ?";
        Connection conn = DBConnection.getConnection();
        PreparedStatement ps = conn.prepareStatement(sql);
        
        ps.setString(1, email);
        ps.setString(2, password);
        
        ResultSet rs = ps.executeQuery();
        User user = null;
        
        if(rs.next()) {
            user = new User();
            user.setUserId(rs.getInt("USER_ID"));
            user.setUsername(rs.getString("USERNAME"));
            user.setEmail(rs.getString("EMAIL"));
            user.setPhoneNumber(rs.getString("PHONE_NUMBER"));
            user.setUserType(rs.getString("USERTYPE"));
        }
        
        rs.close();
        ps.close();
        conn.close();
        
        return user;
    }
}
