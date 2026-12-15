package com.mycompany.jobboardapplication.controller;

import com.mycompany.jobboardapplication.dao.AdminJobDAO;
import com.mycompany.jobboardapplication.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.math.BigDecimal;
import java.sql.SQLException;
import java.util.Objects;
import java.util.Set;

/**
 *
 * @author COLORFUL
 */
@WebServlet("/admin/jobs")
public class AdminJobServlet extends HttpServlet {
    private final AdminJobDAO dao = new AdminJobDAO();
    private static final Set<String> TYPES = Set.of("FULL_TIME", "PART_TIME", "CONTRACT", "INTERNSHIP", "FREELANCE");

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws IOException {
        response.sendRedirect(request.getContextPath() + "/admin/dashboard?tab=jobs");
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession(false);
        if (session == null || !(session.getAttribute("loggedInUser") instanceof User user)
                || !"ADMIN".equalsIgnoreCase(user.getUserType())) {
            response.sendError(403); return;
        }
        Object token = session.getAttribute("adminCsrf");
        if (token == null || !Objects.equals(token, request.getParameter("csrf"))) {
            response.sendError(403, "Invalid request token. Refresh the dashboard."); return;
        }
        String notice;
        try {
            int id = Integer.parseInt(request.getParameter("jobId"));
            if (id <= 0) throw new IllegalArgumentException("Invalid job ID.");
            String action = request.getParameter("action");
            if ("update".equals(action)) {
                String title = field(request, "title"), description = field(request, "description");
                String type = field(request, "type"), salaryText = field(request, "salary");
                if (title.isEmpty() || title.length() > 150 || title.chars().anyMatch(Character::isISOControl))
                    throw new IllegalArgumentException("Title must contain 1–150 valid characters.");
                if (description.isEmpty() || description.length() > 10000)
                    throw new IllegalArgumentException("Description must contain 1–10,000 characters.");
                if (!TYPES.contains(type)) throw new IllegalArgumentException("Select a valid employment type.");
                BigDecimal salary = null;
                if (!salaryText.isEmpty()) {
                    if (!salaryText.matches("[0-9]{1,8}(\\.[0-9]{1,2})?"))
                        throw new IllegalArgumentException("Salary must be between 0 and 99999999.99, with at most two decimal places.");
                    salary = new BigDecimal(salaryText);
                }
                notice = dao.updateJob(id, title, description, salary, type)
                        ? "Job details updated successfully." : "No job record was updated.";
            } else if ("delete".equals(action)) {
                if (!"yes".equals(request.getParameter("confirmDelete")))
                    throw new IllegalArgumentException("Please confirm deletion.");
                notice = switch (dao.deleteJob(id)) {
                    case DELETED -> "Job vacancy deleted successfully.";
                    case HAS_APPLICATIONS -> "Deletion blocked: this job has submitted applications.";
                    case HAS_SAVED_JOBS -> "Deletion blocked: this job has been saved by job seekers.";
                    case NOT_FOUND -> "Job vacancy was not found.";
                };
            } else { response.sendError(400, "Unknown action"); return; }
        } catch (NumberFormatException e) {
            notice = "Invalid job ID.";
        } catch (IllegalArgumentException e) {
            notice = e.getMessage();
        } catch (SQLException | ClassNotFoundException e) {
            log("Job database operation failed", e);
            notice = "Database operation failed. Please try again.";
        }
        session.setAttribute("adminJobNotice", notice);
        response.sendRedirect(request.getContextPath() + "/admin/dashboard?tab=jobs");
    }

    private String field(HttpServletRequest request, String name) {
        String value = request.getParameter(name);
        return value == null ? "" : value.strip();
    }
}
