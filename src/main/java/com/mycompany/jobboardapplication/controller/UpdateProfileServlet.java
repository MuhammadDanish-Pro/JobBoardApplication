package com.mycompany.jobboardapplication.controller;

import com.mycompany.jobboardapplication.dao.SeekerDAO;
import com.mycompany.jobboardapplication.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;

/** Saves the profile form from jobSeeker/dashboard.jsp. */
@WebServlet(name = "UpdateProfileServlet", urlPatterns = {"/UpdateProfileServlet"})
public class UpdateProfileServlet extends HttpServlet {

    private static String clean(String s) {
        return s == null ? "" : s.trim();
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        String ctx = req.getContextPath();

        HttpSession session = req.getSession(false);
        User user = session == null ? null : (User) session.getAttribute("loggedInUser");
        if (user == null) {
            resp.sendRedirect(ctx + "/login.jsp");
            return;
        }
        if (!"JOB_SEEKER".equalsIgnoreCase(user.getUserType())) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Job seekers only.");
            return;
        }

        String fullname = clean(req.getParameter("fullname"));
        String phone = clean(req.getParameter("phone"));
        String education = clean(req.getParameter("educationLevel"));
        String experience = clean(req.getParameter("workExperience"));

        String back = ctx + "/jobSeeker/dashboard.jsp?tab=profile&msg=";

        if (fullname.isEmpty() || fullname.length() > 100
                || phone.length() > 20
                || education.length() > 50
                || experience.length() > 5000) {
            resp.sendRedirect(back + "invalid");
            return;
        }

        try {
            boolean ok = new SeekerDAO().updateProfile(user.getUserId(), fullname, phone, education, experience);
            resp.sendRedirect(back + (ok ? "saved" : "error"));
        } catch (Exception e) {
            resp.sendRedirect(back + "error");
        }
    }
}