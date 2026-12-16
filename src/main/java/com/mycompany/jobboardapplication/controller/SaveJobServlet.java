package com.mycompany.jobboardapplication.controller;

import com.mycompany.jobboardapplication.dao.JobDAO;
import com.mycompany.jobboardapplication.dao.JobSeekerDAO;
import com.mycompany.jobboardapplication.dao.SavedJobDAO;
import com.mycompany.jobboardapplication.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.SQLException;

/**
 * Called with fetch() from the homepage. Toggles a saved job and replies with JSON.
 */
@WebServlet("/SaveJobServlet")
public class SaveJobServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");

        //if no user login
        User user = (User) request.getSession().getAttribute("loggedInUser");
        if (user == null) {
            response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
            response.getWriter().write("{\"error\":\"Please log in first.\"}");
            return;
        }
        //only work if the user is job seeker
        if (!"JOB_SEEKER".equalsIgnoreCase(user.getUserType())) {
            response.setStatus(HttpServletResponse.SC_FORBIDDEN);
            response.getWriter().write("{\"error\":\"Only job seekers can save jobs.\"}");
            return;
        }

        //reject any non integer value from the url (id)
        int jobId;
        try {
            jobId = Integer.parseInt(request.getParameter("jobId"));
        } catch (NumberFormatException e) {
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            response.getWriter().write("{\"error\":\"Invalid job.\"}");
            return;
        }

        //confirm the job exist before save the job
        try {
            if (new JobDAO().getJobById(jobId) == null) {
                response.setStatus(HttpServletResponse.SC_NOT_FOUND);
                response.getWriter().write("{\"error\":\"Job not found.\"}");
                return;
            }
            int seekerId = new JobSeekerDAO().ensureSeeker(user.getUserId(), user.getUsername());
            //update saved job
            SavedJobDAO dao = new SavedJobDAO();
            boolean saved = dao.toggle(jobId, seekerId);
            response.getWriter().write("{\"saved\":" + saved + ",\"count\":" + dao.count(seekerId) + "}");
        } catch (ClassNotFoundException | SQLException e) {
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            response.getWriter().write("{\"error\":\"Could not update saved jobs.\"}");
        }
    }
}