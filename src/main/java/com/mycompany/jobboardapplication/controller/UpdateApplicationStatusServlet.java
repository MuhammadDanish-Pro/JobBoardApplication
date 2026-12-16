package com.mycompany.jobboardapplication.controller;

import com.mycompany.jobboardapplication.dao.ApplicationDAO;
import com.mycompany.jobboardapplication.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.SQLException;
import java.util.Arrays;
import java.util.List;

//update via appliationDAO
@WebServlet("/UpdateApplicationStatusServlet")
public class UpdateApplicationStatusServlet extends HttpServlet {

    //only this 4 status are allow
    private static final List<String> STATUSES = Arrays.asList("PENDING", "REVIEWED", "ACCEPTED", "REJECTED");

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        //check if the user login is employer
        User user = (User) request.getSession().getAttribute("loggedInUser");
        if (user == null || !"EMPLOYER".equalsIgnoreCase(user.getUserType())) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        //make sure the id that come is into int
        String status = request.getParameter("status");
        int applicationId;
        try {
            applicationId = Integer.parseInt(request.getParameter("applicationId"));
        } catch (NumberFormatException e) {
            response.sendError(400, "Invalid application.");
            return;
        }
        //error if status other than that 4
        if (status == null || !STATUSES.contains(status)) {
            response.sendError(400, "Invalid status.");
            return;
        }

        //Keep the filters the employer was using (only validated values are put back in the URL)
        StringBuilder back = new StringBuilder(request.getContextPath() + "/employer/applications.jsp?updated=1");
        String jobFilter = request.getParameter("jobId");
        if (jobFilter != null && jobFilter.matches("\\d{1,9}")) back.append("&jobId=").append(jobFilter);
        String statusFilter = request.getParameter("filter");
        if (statusFilter != null && STATUSES.contains(statusFilter)) back.append("&status=").append(statusFilter);

        try {
            //if the applications is not the user 
            ApplicationDAO dao = new ApplicationDAO();
            if (!dao.ownsApplication(applicationId, user.getUserId())) {
                response.sendError(403, "This application is not for one of your jobs.");
                return;
            }
            //update the status changed
            dao.updateStatus(applicationId, status);
        } catch (ClassNotFoundException | SQLException e) {
            response.sendError(500, "Database error.");
            return;
        }
        response.sendRedirect(back.toString());
    }
}