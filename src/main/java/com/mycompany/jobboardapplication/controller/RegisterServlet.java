/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package com.mycompany.jobboardapplication.controller;

import com.mycompany.jobboardapplication.dao.PasswordUtil;
import com.mycompany.jobboardapplication.model.User;
import com.mycompany.jobboardapplication.dao.UserDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.SQLException;
import java.util.logging.Level;
import java.util.logging.Logger;

/**
 *
 * @author Muhammad Danish
 */
@WebServlet("/RegisterServlet")
public class RegisterServlet extends HttpServlet{
    
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        //retrieve value from register.jsp
        String username = request.getParameter("username");
        String email = request.getParameter("email");
        String password = request.getParameter("password");
        String phoneNumber = request.getParameter("phoneNumber");
        String userType = request.getParameter("userType");
        
        UserDAO userDAO = new UserDAO();
        
        //prevent the email by duplicate
        try {
            if (userDAO.emailExist(email)) {
                request.setAttribute("error", "Email is already registered.");
                request.getRequestDispatcher("register.jsp").forward(request, response);
                return;
            }
            //hash the password
            String hashedPassword = PasswordUtil.hashPassword(password);
            User newUser = new User(username, email, hashedPassword, phoneNumber, userType);
            
            //try to save new user in database
            boolean isRegistered = userDAO.registerUser(newUser);
            
            //message if the registration succeed or failed
            if (isRegistered) {
                request.setAttribute("success", "Registration successful! Please log in.");
                request.getRequestDispatcher("login.jsp").forward(request, response);
            } else {
                request.setAttribute("error", "Registration failed. Please try again.");
                request.getRequestDispatcher("register.jsp").forward(request, response);
            }
        } catch (ClassNotFoundException | SQLException ex) {
            //error message if the error occur on the sql part
            Logger.getLogger(RegisterServlet.class.getName()).log(Level.SEVERE, null, ex);
            request.setAttribute("error", "Database error: " + ex.getMessage());
            request.getRequestDispatcher("register.jsp").forward(request, response);
        }
    }
}
