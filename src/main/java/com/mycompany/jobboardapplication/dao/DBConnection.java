/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package com.mycompany.jobboardapplication.dao;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;


/**
 *
 * @author Muhammad Danish
 */
public class DBConnection {

    private static final String URL =
            "jdbc:mysql://127.0.0.1:3306/jobboardapplication"
            + "?useSSL=false"
            + "&allowPublicKeyRetrieval=true"
            + "&serverTimezone=Asia/Kuala_Lumpur";

    private static final String USER = "root";
    private static final String PASSWORD = "root";

    
public static Connection getConnection()
        throws ClassNotFoundException, SQLException {

    Class.forName("com.mysql.cj.jdbc.Driver");

    return DriverManager.getConnection(URL, USER, PASSWORD);
}


    public void closeConnection(Connection conn)
            throws SQLException {

        if (conn != null) {
            conn.close();
        }
    }
}
