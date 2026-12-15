package com.mycompany.jobboardapplication.controller;

import com.mycompany.jobboardapplication.dao.AdminApplicantDAO;
import com.mycompany.jobboardapplication.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.sql.SQLException;
import java.util.Objects;

/**
 *
 * @author COLORFUL
 */
@WebServlet("/admin/applicants")
public class AdminApplicantServlet extends HttpServlet {
    private final AdminApplicantDAO dao = new AdminApplicantDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        response.sendRedirect(request.getContextPath() + "/admin/dashboard?tab=applicants");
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
            int id = Integer.parseInt(request.getParameter("seekerId"));
            if (id <= 0) throw new IllegalArgumentException("Invalid applicant ID.");
            String action = request.getParameter("action");
            if ("update".equals(action)) {
                String name = field(request, "username"), email = field(request, "email"), phone = field(request, "phone");
                String fullname = field(request, "fullname"), education = field(request, "education"), experience = field(request, "experience");
                if (fullname.isEmpty() || fullname.length() > 100 || fullname.chars().anyMatch(Character::isISOControl))
                    throw new IllegalArgumentException("Full name must contain 1–100 valid characters.");
                if (education.length() > 50 || education.chars().anyMatch(Character::isISOControl))
                    throw new IllegalArgumentException("Education level must contain at most 50 valid characters.");
                if (experience.length() > 10000)
                    throw new IllegalArgumentException("Work experience must contain at most 10,000 characters.");
                if (name.isEmpty() || name.length() > 50 || name.chars().anyMatch(Character::isISOControl))
                    throw new IllegalArgumentException("Username must contain 1–50 valid characters.");
                if (email.length() > 100 || !email.matches("[^\\s@]+@[^\\s@]+\\.[^\\s@]+"))
                    throw new IllegalArgumentException("Enter a valid email of at most 100 characters.");
                if (!phone.isEmpty() && (!phone.matches("[+0-9() -]{7,20}") || phone.chars().filter(Character::isDigit).count() < 7))
                    throw new IllegalArgumentException("Enter a valid phone number (7–20 characters), or leave it empty.");
                notice = dao.updateApplicant(id, name, fullname, email, phone, education, experience)
                        ? "Applicant details updated successfully." : "No applicant record was updated.";
            } else if ("delete".equals(action)) {
                if (!"yes".equals(request.getParameter("confirmDelete")))
                    throw new IllegalArgumentException("Please confirm deletion.");
                notice = switch (dao.deleteApplicant(id)) {
                    case DELETED -> "Applicant account deleted successfully.";
                    case HAS_APPLICATIONS -> "Deletion blocked: this applicant has submitted applications.";
                    case HAS_SAVED_JOBS -> "Deletion blocked: this applicant has saved jobs.";
                    case NOT_FOUND -> "Applicant account was not found.";
                };
            } else { response.sendError(400, "Unknown action"); return; }
        } catch (NumberFormatException e) {
            notice = "Invalid applicant ID.";
        } catch (IllegalArgumentException e) {
            notice = e.getMessage();
        } catch (SQLException e) {
            log("Applicant database operation failed", e);
            notice = e.getErrorCode() == 1062 ? "Username or email already exists." : "Database operation failed. Please try again.";
        } catch (ClassNotFoundException e) {
            log("Database driver unavailable", e);
            notice = "Database operation failed. Please try again.";
        }
        session.setAttribute("adminApplicantNotice", notice);
        response.sendRedirect(request.getContextPath() + "/admin/dashboard?tab=applicants");
    }

    private String field(HttpServletRequest request, String name) {
        String value = request.getParameter(name);
        return value == null ? "" : value.strip();
    }
}
