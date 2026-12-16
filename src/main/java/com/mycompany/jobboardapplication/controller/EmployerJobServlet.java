/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package com.mycompany.jobboardapplication.controller;

import com.mycompany.jobboardapplication.dao.JobDAO;
import com.mycompany.jobboardapplication.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.math.BigDecimal;
import java.util.Map;
import java.util.Set;
/**
 *
 * @author Muhammad Danish
 */

//this servlet let employer to view, delete or edit the job at their dashboard
@WebServlet(name = "EmployerJobServlet", urlPatterns = {"/EmployerJobServlet"})
public class EmployerJobServlet extends HttpServlet {
    
    //only 5 type of job is allow
    private static final Set<String> TYPES
            = Set.of("FULL_TIME", "PART_TIME", "CONTRACT", "INTERNSHIP", "FREELANCE");
 
    //check if the user that login is employer, if not then return null
    private User currentEmployer(HttpServletRequest req) {
        HttpSession session = req.getSession(false);
        if (session == null) return null;
        User u = (User) session.getAttribute("loggedInUser");
        if (u == null || !"EMPLOYER".equalsIgnoreCase(u.getUserType())) return null;
        return u;
    }
 
    //prevent so that data that user insert not break JSON 
    private static String json(String s) {
        if (s == null) return "\"\"";
        StringBuilder sb = new StringBuilder("\"");
        for (int i = 0; i < s.length(); i++) {
            char c = s.charAt(i);
            switch (c) {
                case '"': sb.append("\\\""); break;
                case '\\': sb.append("\\\\"); break;
                case '\n': sb.append("\\n"); break;
                case '\r': sb.append("\\r"); break;
                case '\t': sb.append("\\t"); break;
                default:
                    if (c < 0x20) sb.append(String.format("\\u%04x", (int) c));
                    else sb.append(c);
            }
        }
        return sb.append('"').toString();
    }
 
    //run when javascript at dashboard fetch job details (usually the edit modal)
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        User user = currentEmployer(req);
        resp.setContentType("application/json");
        resp.setCharacterEncoding("UTF-8");
 
        //stop if the user not employer
        if (user == null) {
            resp.setStatus(HttpServletResponse.SC_FORBIDDEN);
            resp.getWriter().write("{\"error\":\"Employers only.\"}");
            return;
        }
        
        //check the job id only digit
        String idParam = req.getParameter("jobId");
        if (idParam == null || !idParam.matches("\\d{1,9}")) {
            resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            resp.getWriter().write("{\"error\":\"Invalid job.\"}");
            return;
        }
        try {
            //get this job only if it belong to the employer
            Map<String, Object> job = new JobDAO().getJobForEmployer(Integer.parseInt(idParam), user.getUserId());
            if (job == null) {
                resp.setStatus(HttpServletResponse.SC_NOT_FOUND);
                resp.getWriter().write("{\"error\":\"Job not found.\"}");
                return;
            }
            //grab value from job and this is where it make sure the format dont broke
            BigDecimal salary = (BigDecimal) job.get("salary");
            resp.getWriter().write("{\"id\":" + job.get("jobId")
                    + ",\"title\":" + json((String) job.get("title"))
                    + ",\"description\":" + json((String) job.get("description"))
                    + ",\"salary\":" + (salary == null ? "null" : salary.toPlainString())
                    + ",\"type\":" + json((String) job.get("type")) + "}");
        } catch (Exception e) {
            resp.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            resp.getWriter().write("{\"error\":\"Could not load the job.\"}");
        }
    }
 
    //happen when the user submit the delete or update from dashboard.jsp
    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        String ctx = req.getContextPath();
        User user = currentEmployer(req);
        if (user == null) {
            resp.sendRedirect(ctx + "/login.jsp");
            return;
        }
 
        //get the job id, and what action happen (update or delete)
        String idParam = req.getParameter("jobId");
        String action = req.getParameter("action");
        if (idParam == null || !idParam.matches("\\d{1,9}") || action == null) {
            resp.sendRedirect(ctx + "/employer/dashboard.jsp?jobMsg=invalid");
            return;
        }
        int jobId = Integer.parseInt(idParam);
 
        try {
            JobDAO dao = new JobDAO();
 
            //delete button
            if ("delete".equals(action)) {
                boolean ok = dao.deleteJob(jobId, user.getUserId()); //only can delete if the employer owns the jobs
                resp.sendRedirect(ctx + "/employer/dashboard.jsp?jobMsg=" + (ok ? "deleted" : "notfound"));
                return;
            }
 
            //edit or update button 
            if ("update".equals(action)) {
                //grab data when user click update, changes make
                String title = req.getParameter("title");
                String description = req.getParameter("description");
                String type = req.getParameter("type");
                String salaryText = req.getParameter("salary");
 
                
                //trim extra space from title and description 
                title = title == null ? "" : title.trim();
                description = description == null ? "" : description.trim();
 
                //salary is optional 
                BigDecimal salary = null;
                if (salaryText != null && !salaryText.trim().isEmpty()) {
                    try {
                        salary = new BigDecimal(salaryText.trim());
                    //non-numeric text like letter
                    } catch (NumberFormatException ex) {
                        resp.sendRedirect(ctx + "/employer/dashboard.jsp?jobMsg=invalid");
                        return;
                    }
                    //block any negative number 
                    if (salary.signum() < 0) {
                        resp.sendRedirect(ctx + "/employer/dashboard.jsp?jobMsg=invalid");
                        return;
                    }
                }
                
                //title empty, more than 150 and desc empty, and also check type
                if (title.isEmpty() || title.length() > 150 || description.isEmpty()
                        || type == null || !TYPES.contains(type)) {
                    resp.sendRedirect(ctx + "/employer/dashboard.jsp?jobMsg=invalid");
                    return;
                }
 
                //if all check pass update job to database (called jobDAO to run sql update statement)
                boolean ok = dao.updateJob(jobId, user.getUserId(), title, description, salary, type);
                resp.sendRedirect(ctx + "/employer/dashboard.jsp?jobMsg=" + (ok ? "updated" : "notfound"));
                return;
            }
 
            //catch unknown action and database error
            resp.sendRedirect(ctx + "/employer/dashboard.jsp?jobMsg=invalid");
        } catch (Exception e) {
            resp.sendRedirect(ctx + "/employer/dashboard.jsp?jobMsg=error");
        }
    }
}