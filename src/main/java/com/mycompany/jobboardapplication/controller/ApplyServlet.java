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
@MultipartConfig(maxFileSize = 5 * 1024 * 1024, maxRequestSize = 6 * 1024 * 1024)
public class ApplyServlet extends HttpServlet {

    private static final List<String> ALLOWED_EXT = Arrays.asList("pdf", "doc", "docx");

    // Resumes are stored outside the web app so a redeploy does not delete them
    private static File uploadDir() {
        File dir = new File(System.getProperty("user.home"), "jobboard_uploads" + File.separator + "resumes");
        dir.mkdirs();
        return dir;
    }

    private User requireSeeker(HttpServletRequest request, HttpServletResponse response) throws IOException {
        User user = (User) request.getSession().getAttribute("loggedInUser");
        if (user == null || !"JOB_SEEKER".equalsIgnoreCase(user.getUserType())) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return null;
        }
        return user;
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        User user = requireSeeker(request, response);
        if (user == null) return;
        showForm(request, response, user, parseJobId(request.getParameter("jobId")));
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        User user = requireSeeker(request, response);
        if (user == null) return;

        int jobId = parseJobId(request.getParameter("jobId"));
        String fullname = trim(request.getParameter("fullname"));
        String education = trim(request.getParameter("educationLevel"));
        String experience = trim(request.getParameter("workExperience"));
        String coverLetter = trim(request.getParameter("coverLetter"));

        try {
            Map<String, Object> job = new JobDAO().getJobById(jobId);
            if (job == null) {
                response.sendError(404, "Job not found.");
                return;
            }

            if (fullname.isEmpty() || fullname.length() > 100) {
                fail(request, response, user, jobId, "Please enter your full name (up to 100 characters).");
                return;
            }
            if (education.length() > 50) {
                fail(request, response, user, jobId, "Education level is too long (max 50 characters).");
                return;
            }

            // Resume: optional if one is already on the profile
            String newResume = null;
            Part part = null;
            try {
                part = request.getPart("resume");
            } catch (IllegalStateException e) {
                fail(request, response, user, jobId, "Resume is too large. Maximum size is 5 MB.");
                return;
            }
            if (part != null && part.getSize() > 0) {
                String original = part.getSubmittedFileName() == null ? "" : part.getSubmittedFileName();
                int dot = original.lastIndexOf('.');
                String ext = dot < 0 ? "" : original.substring(dot + 1).toLowerCase();
                if (!ALLOWED_EXT.contains(ext)) {
                    fail(request, response, user, jobId, "Resume must be a PDF, DOC or DOCX file.");
                    return;
                }
                newResume = "u" + user.getUserId() + "_" + System.currentTimeMillis() + "." + ext;
                try (InputStream in = part.getInputStream()) {
                    Files.copy(in, new File(uploadDir(), newResume).toPath(), StandardCopyOption.REPLACE_EXISTING);
                }
            }

            JobSeekerDAO seekerDAO = new JobSeekerDAO();
            Map<String, Object> existing = seekerDAO.getProfile(user.getUserId());
            boolean hasResume = newResume != null
                    || (existing != null && existing.get("resume") != null && !((String) existing.get("resume")).isEmpty());
            if (!hasResume) {
                fail(request, response, user, jobId, "Please upload your resume.");
                return;
            }

            int seekerId = seekerDAO.saveProfile(user.getUserId(), fullname, newResume, experience, education);

            ApplicationDAO appDAO = new ApplicationDAO();
            if (appDAO.hasApplied(jobId, seekerId)) {
                fail(request, response, user, jobId, "You have already applied for this job.");
                return;
            }
            appDAO.apply(jobId, seekerId, coverLetter.isEmpty() ? null : coverLetter);

            String company = URLEncoder.encode((String) job.get("company"), StandardCharsets.UTF_8);
            response.sendRedirect(request.getContextPath() + "/homepage.jsp?applied=" + company);
        } catch (ClassNotFoundException | SQLException e) {
            fail(request, response, user, jobId, "Database error: " + e.getMessage());
        }
    }

    private void fail(HttpServletRequest request, HttpServletResponse response, User user, int jobId, String msg)
            throws ServletException, IOException {
        request.setAttribute("error", msg);
        showForm(request, response, user, jobId);
    }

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
            request.setAttribute("job", job);
            request.setAttribute("profile", profile);
            request.setAttribute("alreadyApplied", alreadyApplied);
        } catch (ClassNotFoundException | SQLException e) {
            request.setAttribute("error", "Database error: " + e.getMessage());
        }
        request.getRequestDispatcher("/jobSeeker/apply.jsp").forward(request, response);
    }

    private static int parseJobId(String s) {
        try {
            return Integer.parseInt(s);
        } catch (Exception e) {
            return -1;
        }
    }

    private static String trim(String s) {
        return s == null ? "" : s.trim();
    }
}