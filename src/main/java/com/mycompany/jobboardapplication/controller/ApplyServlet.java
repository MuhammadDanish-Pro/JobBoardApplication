package com.mycompany.jobboardapplication.controller;

import com.mycompany.jobboardapplication.dao.ApplicationDAO;
import com.mycompany.jobboardapplication.dao.JobDAO;
import com.mycompany.jobboardapplication.dao.JobSeekerDAO;
import com.mycompany.jobboardapplication.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.Part;
import java.io.File;
import java.io.IOException;
import java.io.InputStream;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.StandardCopyOption;
import java.sql.SQLException;
import java.util.Arrays;
import java.util.List;
import java.util.Map;

/**
 * GET  /ApplyServlet?jobId=5  -> shows the application form
 * POST /ApplyServlet          -> saves the profile + resume and stores the application
 */
@WebServlet("/ApplyServlet")
//user can upload file, 5MB for 1 file and and 6MB for overall 
@MultipartConfig(maxFileSize = 5 * 1024 * 1024, maxRequestSize = 6 * 1024 * 1024)
public class ApplyServlet extends HttpServlet {

    //use ALLOWED_EXT to allow three type of file that can be uploaded 
    private static final List<String> ALLOWED_EXT = Arrays.asList("pdf", "doc", "docx");

    //create folder inside computer file and resume will be there, if put here worried that when rebuild, this app will delete it
    private static File uploadDir() {
        File dir = new File(System.getProperty("user.home"), "jobboard_uploads" + File.separator + "resumes");
        dir.mkdirs();
        return dir;
    }
    
    //check if the user login is job seeker or not, if not sent them back to login.jsp
    private User requireSeeker(HttpServletRequest request, HttpServletResponse response) throws IOException {
        User user = (User) request.getSession().getAttribute("loggedInUser");
        if (user == null || !"JOB_SEEKER".equalsIgnoreCase(user.getUserType())) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return null;
        }
        return user;
    }
    
    //loads the form page when user click apply button
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        User user = requireSeeker(request, response);
        if (user == null) return;
        showForm(request, response, user, parseJobId(request.getParameter("jobId")));
    }

    //run when user click submit button
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        User user = requireSeeker(request, response);
        if (user == null) return;
        
        //get all the text that user type in form
        int jobId = parseJobId(request.getParameter("jobId"));
        String fullname = trim(request.getParameter("fullname"));
        String education = trim(request.getParameter("educationLevel"));
        String experience = trim(request.getParameter("workExperience"));
        String coverLetter = trim(request.getParameter("coverLetter"));
        
        try {
            //check if the job exist in the database
            Map<String, Object> job = new JobDAO().getJobById(jobId);
            if (job == null) {
                response.sendError(404, "Job not found.");
                return;
            }
            
            //check if the name empty or too long
            if (fullname.isEmpty() || fullname.length() > 100) {
                fail(request, response, user, jobId, "Please enter your full name (up to 100 characters).");
                return;
            }
            
            //check if education text too long
            if (education.length() > 50) {
                fail(request, response, user, jobId, "Education level is too long (max 50 characters).");
                return;
            }

            //upload resume, optional if the user already have resume attached 
            String newResume = null;
            Part part = null;
            try {
                part = request.getPart("resume");
            } catch (IllegalStateException e) {
                fail(request, response, user, jobId, "Resume is too large. Maximum size is 5 MB.");
                return;
            }
            
            //if user pick new file, check and save it
            if (part != null && part.getSize() > 0) {
                String original = part.getSubmittedFileName() == null ? "" : part.getSubmittedFileName();
                int dot = original.lastIndexOf('.');
                String ext = dot < 0 ? "" : original.substring(dot + 1).toLowerCase();
                if (!ALLOWED_EXT.contains(ext)) {
                    fail(request, response, user, jobId, "Resume must be a PDF, DOC or DOCX file.");
                    return;
                }
                
                //rename the file
                newResume = "u" + user.getUserId() + "_" + System.currentTimeMillis() + "." + ext;
                try (InputStream in = part.getInputStream()) {
                    Files.copy(in, new File(uploadDir(), newResume).toPath(), StandardCopyOption.REPLACE_EXISTING);
                }
            }
            
            //check if the user already have the resume
            JobSeekerDAO seekerDAO = new JobSeekerDAO();
            Map<String, Object> existing = seekerDAO.getProfile(user.getUserId());
            boolean hasResume = newResume != null
                    || (existing != null && existing.get("resume") != null && !((String) existing.get("resume")).isEmpty());
            if (!hasResume) {
                fail(request, response, user, jobId, "Please upload your resume.");
                return;
            }
            
            //save or update user's profile in the job_seeker table
            int seekerId = seekerDAO.saveProfile(user.getUserId(), fullname, newResume, experience, education);
            
            //check if the user alrady applied the jon
            ApplicationDAO appDAO = new ApplicationDAO();
            if (appDAO.hasApplied(jobId, seekerId)) {
                fail(request, response, user, jobId, "You have already applied for this job.");
                return;
            }
            
            //save new job application into applications table
            appDAO.apply(jobId, seekerId, coverLetter.isEmpty() ? null : coverLetter);

            //back to homepage
            String company = URLEncoder.encode((String) job.get("company"), StandardCharsets.UTF_8);
            response.sendRedirect(request.getContextPath() + "/homepage.jsp?applied=" + company);
        } catch (ClassNotFoundException | SQLException e) {
            fail(request, response, user, jobId, "Database error: " + e.getMessage());
        }
    }

    //helper method 
    private void fail(HttpServletRequest request, HttpServletResponse response, User user, int jobId, String msg)
            throws ServletException, IOException {
        request.setAttribute("error", msg);
        showForm(request, response, user, jobId);
    }

    //helper method 
    private void showForm(HttpServletRequest request, HttpServletResponse response, User user, int jobId)
            throws ServletException, IOException {
        try {
            Map<String, Object> job = new JobDAO().getJobById(jobId);
            if (job == null) {
                response.sendError(404, "Job not found.");
                return;
            }
            Map<String, Object> profile = new JobSeekerDAO().getProfile(user.getUserId());
            boolean alreadyApplied = false;
            if (profile != null) {
                alreadyApplied = new ApplicationDAO().hasApplied(jobId, (Integer) profile.get("seekerId"));
            }
            
            //sent this 3 pieces od data to apply.jsp
            request.setAttribute("job", job);
            request.setAttribute("profile", profile);
            request.setAttribute("alreadyApplied", alreadyApplied);
        } catch (ClassNotFoundException | SQLException e) {
            request.setAttribute("error", "Database error: " + e.getMessage());
        }
        request.getRequestDispatcher("/jobSeeker/apply.jsp").forward(request, response);
    }

    //convert string to int
    private static int parseJobId(String s) {
        try {
            return Integer.parseInt(s);
        } catch (Exception e) {
            return -1;
        }
    }
    //trim extra space at full name
    private static String trim(String s) {
        return s == null ? "" : s.trim();
    }
}