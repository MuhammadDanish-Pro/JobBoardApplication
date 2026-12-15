package com.mycompany.jobboardapplication.controller;

import com.mycompany.jobboardapplication.dao.AdminCompanyDAO;
import com.mycompany.jobboardapplication.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.net.URI;
import java.sql.SQLException;
import java.util.Objects;

/**
 *
 * @author COLORFUL
 */
@WebServlet("/admin/companies")
public class AdminCompanyServlet extends HttpServlet {
    private final AdminCompanyDAO dao = new AdminCompanyDAO();
    @Override
    protected void doGet(HttpServletRequest request,HttpServletResponse response) throws IOException {
        response.sendRedirect(request.getContextPath()+"/admin/dashboard?tab=companies");
    }
    @Override
    protected void doPost(HttpServletRequest request,HttpServletResponse response) throws IOException, ServletException {
        request.setCharacterEncoding("UTF-8");
        HttpSession session=request.getSession(false);
        if(session==null || !(session.getAttribute("loggedInUser") instanceof User user)
                || !"ADMIN".equalsIgnoreCase(user.getUserType())) { response.sendError(403); return; }
        Object token=session.getAttribute("adminCsrf");
        if(token==null || !Objects.equals(token,request.getParameter("csrf"))) {
            response.sendError(403,"Invalid request token. Refresh the dashboard."); return;
        }
        String notice;
        try {
            int id=Integer.parseInt(request.getParameter("companyId"));
            if(id<=0) throw new IllegalArgumentException("Invalid company ID.");
            String action=request.getParameter("action");
            if("update".equals(action)) {
                String name=field(request,"companyName"), address=field(request,"companyAddress"), website=field(request,"website");
                if(name.isEmpty() || name.length()>100 || name.chars().anyMatch(Character::isISOControl))
                    throw new IllegalArgumentException("Company name must contain 1–100 valid characters.");
                if(address.length()>255) throw new IllegalArgumentException("Address must not exceed 255 characters.");
                if(!website.isEmpty()) {
                    if(!website.matches("(?i)^https?://.*")) website="https://"+website;
                    if(website.length()>255 || !validWebsite(website))
                        throw new IllegalArgumentException("Enter a valid HTTP or HTTPS website (maximum 255 characters).");
                }
                notice=dao.updateCompany(id,name,address,website)?"Company details updated successfully.":"No company record was updated.";
            } else if("delete".equals(action)) {
                if(!"yes".equals(request.getParameter("confirmDelete"))) throw new IllegalArgumentException("Please confirm deletion.");
                notice=switch(dao.deleteCompany(id)) {
                    case DELETED -> "Company deleted successfully.";
                    case NOT_FOUND -> "Company was not found.";
                    case HAS_EMPLOYERS -> "Deletion blocked: this company has associated employers.";
                };
            } else { response.sendError(400,"Unknown action"); return; }
        } catch(NumberFormatException e) { notice="Invalid company ID."; }
          catch(IllegalArgumentException e) { notice=e.getMessage(); }
          catch(SQLException | ClassNotFoundException e) {
            log("Company database operation failed",e); notice="Database operation failed. Please try again.";
        }
        session.setAttribute("adminCompanyNotice",notice);
        response.sendRedirect(request.getContextPath()+"/admin/dashboard?tab=companies");
    }
    private String field(HttpServletRequest request,String name) {
        String value=request.getParameter(name); return value==null?"":value.strip();
    }
    private boolean validWebsite(String website) {
        try {
            URI uri=URI.create(website);
            return ("https".equalsIgnoreCase(uri.getScheme()) || "http".equalsIgnoreCase(uri.getScheme()))
                && uri.getHost()!=null && uri.getRawUserInfo()==null
                && (uri.getPort()==-1 || (uri.getPort()>0 && uri.getPort()<=65535));
        } catch(IllegalArgumentException e) { return false; }
    }
}
