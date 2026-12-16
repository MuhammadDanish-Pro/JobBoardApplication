package com.mycompany.jobboardapplication.controller;

import com.mycompany.jobboardapplication.dao.CompanyDAO;
import com.mycompany.jobboardapplication.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.SQLException;

@WebServlet("/SaveCompanyServlet")
public class SaveCompanyServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");

        //check if the user that login is employer or not, if not bring them back to login
        User user = (User) request.getSession().getAttribute("loggedInUser");
        if (user == null || !"EMPLOYER".equalsIgnoreCase(user.getUserType())) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        //read and trim the input 
        String name = trim(request.getParameter("companyName"));
        String address = trim(request.getParameter("companyAddress"));
        String website = trim(request.getParameter("website"));

        //validate company information
        String error = null;
        if (name.isEmpty() || name.length() > 100) {
            error = "Company name is required (up to 100 characters).";
        } else if (address.length() > 255) {
            error = "Address is too long (max 255 characters).";
        } else if (!website.isEmpty()) {
            if (!website.matches("(?i)^https?://.*")) {
                website = "https://" + website;
            }
            // only http(s) links, no spaces
            if (website.length() > 255 || !website.matches("(?i)^https?://[^\\s]+$")) {
                error = "Please enter a valid website, like https://example.com";
            }
        }

        //save into companyDAO
        if (error == null) {
            try {
                //convert optional field with null (address/link)
                boolean ok = new CompanyDAO().save(user.getUserId(), name, address.isEmpty() ? null : address,
                        website.isEmpty() ? null : website);
                if (ok) {
                    //using redirect to prevent re submission form if the user hit refresh 
                    response.sendRedirect(request.getContextPath() + "/employer/companyProfile.jsp?saved=1");
                    return;
                }
                error = "Your account has no employer record, so a company cannot be linked to it.";
            } catch (ClassNotFoundException | SQLException e) {
                error = "Database error: " + e.getMessage();
            }
        }

        //attach error message and show company page still
        request.setAttribute("error", error);
        request.getRequestDispatcher("/employer/companyProfile.jsp").forward(request, response);
    }

    //safely return an empty string for null and trims outerspace
    private static String trim(String s) {
        return s == null ? "" : s.trim();
    }
}