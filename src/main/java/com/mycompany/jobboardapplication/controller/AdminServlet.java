package com.mycompany.jobboardapplication.controller;

import com.mycompany.jobboardapplication.dao.AdminDAO;
import com.mycompany.jobboardapplication.dao.AdminCompanyDAO;
import com.mycompany.jobboardapplication.dao.AdminJobDAO;
import com.mycompany.jobboardapplication.dao.AdminApplicantDAO;
import com.mycompany.jobboardapplication.dao.AdminEmployerDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.sql.SQLException;
import java.util.UUID;

/**
 *
 * @author COLORFUL
 */
@WebServlet("/admin/dashboard")
public class AdminServlet extends HttpServlet {
    private final AdminCompanyDAO companyDAO = new AdminCompanyDAO();
    private final AdminJobDAO jobDAO = new AdminJobDAO();
    private final AdminDAO adminDAO = new AdminDAO();
    private final AdminEmployerDAO employerDAO = new AdminEmployerDAO();

    private final AdminApplicantDAO applicantDAO = new AdminApplicantDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null) { response.sendRedirect(request.getContextPath() + "/login.jsp"); return; }
        synchronized (session) {
            if (session.getAttribute("adminCsrf") == null)
                session.setAttribute("adminCsrf", UUID.randomUUID().toString());
            request.setAttribute("csrf", session.getAttribute("adminCsrf"));
            request.setAttribute("notice", session.getAttribute("adminEmployerNotice"));
            session.removeAttribute("adminEmployerNotice");
            request.setAttribute("applicantNotice", session.getAttribute("adminApplicantNotice"));
            session.removeAttribute("adminApplicantNotice");
            request.setAttribute("jobNotice", session.getAttribute("adminJobNotice"));
            session.removeAttribute("adminJobNotice");
            request.setAttribute("companyNotice", session.getAttribute("adminCompanyNotice"));
            session.removeAttribute("adminCompanyNotice");
        }
        String search = request.getParameter("q");
        search = search == null ? "" : search.strip();
        if (search.length() > 100) search = search.substring(0, 100);
        request.setAttribute("search", search);
        String applicantSearch = request.getParameter("aq");
        applicantSearch = applicantSearch == null ? "" : applicantSearch.strip();
        if (applicantSearch.length() > 100) applicantSearch = applicantSearch.substring(0, 100);
        request.setAttribute("applicantSearch", applicantSearch);
        String jobSearch = request.getParameter("jq");
        jobSearch = jobSearch == null ? "" : jobSearch.strip();
        if (jobSearch.length() > 100) jobSearch = jobSearch.substring(0, 100);
        request.setAttribute("jobSearch", jobSearch);
        String companySearch = request.getParameter("cq");
        companySearch = companySearch == null ? "" : companySearch.strip();
        if (companySearch.length() > 100) companySearch = companySearch.substring(0, 100);
        request.setAttribute("companySearch", companySearch);
        String tab = request.getParameter("tab");
        request.setAttribute("activeTab", "companies".equals(tab) ? "companies" : "jobs".equals(tab) ? "jobs" : "applicants".equals(tab) ? "applicants" : "employers");
        try {
            request.setAttribute("stats", adminDAO.getDashboardStats());
        } catch (SQLException | ClassNotFoundException e) {
            log("Unable to retrieve admin dashboard statistics", e);
            response.setStatus(500);
            request.setAttribute("error", "Unable to retrieve dashboard statistics.");
        }
        try {
            request.setAttribute("employers", employerDAO.findEmployers(search));
        } catch (SQLException | ClassNotFoundException e) {
            log("Unable to retrieve employers", e);
            response.setStatus(500);
            request.setAttribute("employerError", "Unable to retrieve employer records. Please try again.");
        }
        try {
            request.setAttribute("applicants", applicantDAO.findApplicants(applicantSearch));
        } catch (SQLException | ClassNotFoundException e) {
            log("Unable to retrieve applicants", e);
            response.setStatus(500);
            request.setAttribute("applicantError", "Unable to retrieve applicant records. Please try again.");
        }
        try {
            request.setAttribute("jobs", jobDAO.findJobs(jobSearch));
        } catch (SQLException | ClassNotFoundException e) {
            log("Unable to retrieve jobs", e);
            response.setStatus(500);
            request.setAttribute("jobError", "Unable to retrieve job records. Please try again.");
        }
        try {
            request.setAttribute("companies", companyDAO.findCompanies(companySearch));
        } catch (SQLException | ClassNotFoundException e) {
            log("Unable to retrieve companies", e);
            response.setStatus(500);
            request.setAttribute("companyError", "Unable to retrieve company records. Please try again.");
        }
        request.getRequestDispatcher("/admin/dashboard.jsp").forward(request, response);
    }
}
