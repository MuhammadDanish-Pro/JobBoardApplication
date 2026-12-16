package com.mycompany.jobboardapplication.controller;

import com.mycompany.jobboardapplication.dao.ApplicationDAO;
import com.mycompany.jobboardapplication.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.File;
import java.io.IOException;
import java.io.OutputStream;
import java.nio.file.Files;
import java.sql.SQLException;

/**
 * GET /DownloadResumeServlet?file=u3_1700000000000.pdf
 * Only an employer who received an application from that applicant can download the resume.
 */
@WebServlet("/DownloadResumeServlet")
public class DownloadResumeServlet extends HttpServlet {
   
    //run when employer click download resume
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        //check the user that login and if not employer sent back to login
        User user = (User) request.getSession().getAttribute("loggedInUser");
        if (user == null || !"EMPLOYER".equalsIgnoreCase(user.getUserType())) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        //security check if the file name follow the requirement
        String name = request.getParameter("file");
        //plain file names only: blocks ../ tricks
        if (name == null || !name.matches("[A-Za-z0-9_.\\-]{1,150}")) {
            response.sendError(400, "Invalid file name.");
            return;
        }

        //check in database if the job seeker actually apply for this job
        try {
            if (!new ApplicationDAO().canViewResume(name, user.getUserId())) {
                response.sendError(403, "You cannot view this resume.");
                return;
            }
        } catch (ClassNotFoundException | SQLException e) {
            response.sendError(500, "Database error.");
            return;
        }

        //check if the resume uploaded by the job seeker already inside the folder
        File file = new File(System.getProperty("user.home"),
                "jobboard_uploads" + File.separator + "resumes" + File.separator + name);
        if (!file.isFile()) {
            response.sendError(404, "Resume file not found on the server.");
            return;
        }

        //change the file name and check the type of filename (method where the file sent to the employer to download)
        String lower = name.toLowerCase();
        String type = lower.endsWith(".pdf") ? "application/pdf"
                : lower.endsWith(".docx") ? "application/vnd.openxmlformats-officedocument.wordprocessingml.document"
                : "application/msword";
        response.setContentType(type);
        response.setContentLengthLong(file.length());
        response.setHeader("Content-Disposition", "attachment; filename=\"" + name + "\"");
        response.setHeader("X-Content-Type-Options", "nosniff");
        try (OutputStream out = response.getOutputStream()) {
            Files.copy(file.toPath(), out);
        }
    }
}