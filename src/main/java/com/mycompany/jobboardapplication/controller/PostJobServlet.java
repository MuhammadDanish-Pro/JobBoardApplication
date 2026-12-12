/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package com.mycompany.jobboardapplication.controller;

import com.mycompany.jobboardapplication.dao.JobDAO;
import com.mycompany.jobboardapplication.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.math.BigDecimal;
import java.sql.SQLException;
/**
 *
 * @author Muhammad Danish
 */
@WebServlet("/PostJobServlet")
public class PostJobServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        User user = (User) request.getSession().getAttribute("loggedInUser");
        if (user == null || !"EMPLOYER".equalsIgnoreCase(user.getUserType())) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        String title = request.getParameter("title");
        String description = request.getParameter("description");
        String salaryText = request.getParameter("salary");
        String type = request.getParameter("type");

        try {
            BigDecimal salary = null;
            if (salaryText != null && !salaryText.trim().isEmpty()) {
                salary = new BigDecimal(salaryText.trim());
            }

            boolean saved = new JobDAO().addJob(user.getUserId(), title, description, salary, type);
            if (saved) {
                request.setAttribute("message", "Job posted successfully.");
            } else {
                request.setAttribute("error", "Could not post job.");
            }
        } catch (NumberFormatException e) {
            request.setAttribute("error", "Salary must be a number.");
        } catch (ClassNotFoundException | SQLException e) {
            request.setAttribute("error", "Database error: " + e.getMessage());
        }

        request.getRequestDispatcher("employer/postJob.jsp").forward(request, response);
    }
}