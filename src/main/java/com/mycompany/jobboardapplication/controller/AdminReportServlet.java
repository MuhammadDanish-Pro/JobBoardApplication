package com.mycompany.jobboardapplication.controller;

import com.mycompany.jobboardapplication.dao.AdminReportDAO;
import com.mycompany.jobboardapplication.model.AdminReport;
import com.mycompany.jobboardapplication.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.*;
import java.sql.SQLException;
import java.time.*;
import java.time.format.DateTimeParseException;
import java.util.Locale;

/**
 *
 * @author COLORFUL
 */
@WebServlet("/admin/reports")
public class AdminReportServlet extends HttpServlet {
    private final AdminReportDAO dao = new AdminReportDAO();
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res) throws IOException, ServletException {
        res.setHeader("Cache-Control", "no-store");
        HttpSession session=req.getSession(false);
        Object user=session==null?null:session.getAttribute("loggedInUser");
        if (!(user instanceof User)) { res.sendRedirect(req.getContextPath()+"/login.jsp"); return; }
        if (!"ADMIN".equalsIgnoreCase(((User)user).getUserType())) {res.sendError(403);return;}
        LocalDate today=LocalDate.now(ZoneId.of("Asia/Kuala_Lumpur"));
        LocalDate from=today.withDayOfMonth(1).minusMonths(5), to=today;
        boolean csv="csv".equals(req.getParameter("format"));
        try {
            from=parse(req.getParameter("from"),from);
            to=parse(req.getParameter("to"),to);
            if (from.isAfter(to) || from.isBefore(LocalDate.of(1000,1,1)) || to.isAfter(today) || to.isAfter(from.plusYears(5)))
                throw new IllegalArgumentException("Invalid date range");
            AdminReport report=dao.generate(from,to);
            if(csv){ export(res,report); return; }
            req.setAttribute("report",report);
        } catch (DateTimeParseException | IllegalArgumentException ex) {
            if(csv){res.sendError(400,"Invalid date range");return;}
            res.setStatus(400);
            req.setAttribute("error","Select a valid date range of up to five years, ending today or earlier.");
        } catch(SQLException | ClassNotFoundException ex) {
            log("Cannot generate admin report",ex);
            if(csv){res.sendError(500,"Unable to generate report");return;}
            res.setStatus(500); req.setAttribute("error","Unable to retrieve report data. Please try again.");
        }
        req.setAttribute("from",from.toString()); req.setAttribute("to",to.toString());
        req.setAttribute("today",today.toString());
        req.getRequestDispatcher("/admin/reports.jsp").forward(req,res);
    }
    private LocalDate parse(String s,LocalDate fallback){return s==null||s.isBlank()?fallback:LocalDate.parse(s);}
    private void export(HttpServletResponse res,AdminReport r) throws IOException {
        res.setContentType("text/csv; charset=UTF-8");
        res.setHeader("Content-Disposition","attachment; filename=jobboard-report-"+r.from()+"-to-"+r.to()+".csv");
        PrintWriter w=res.getWriter(); w.write('\uFEFF');
        row(w,"Section","Metric","Value","Scope");
        String period=r.from()+" to "+r.to();
        row(w,"Platform","Employers",r.employers(),"Current");
        row(w,"Platform","Applicants",r.applicants(),"Current");
        row(w,"Platform","Jobs",r.jobs(),"Current");
        row(w,"Platform","Companies",r.companies(),"Current");
        row(w,"Platform","Saved jobs",r.savedJobs(),"Current");
        row(w,"Applications","Total",r.totalApplications(),period);
        row(w,"Applications","Acceptance rate (%)",r.totalApplications()==0?"N/A":String.format(Locale.ROOT,"%.2f",r.acceptanceRate()),period);
        for(var x:r.applicationStatuses()) row(w,"Application status",x.label(),x.count(),period);
        for(var x:r.employmentTypes()) row(w,"Employment type",x.label(),x.count(),"Current");
        for(var x:r.topCompanies()) row(w,"Top companies",x.label(),x.count(),"Current");
        for(var x:r.monthlyApplications()) row(w,"Monthly applications",x.label(),x.count(),period);
    }
    private void row(PrintWriter w,String section,String label,Object value,String scope){
        w.print(cell(section)+","+cell(label)+","+cell(String.valueOf(value))+","+cell(scope)+"\r\n");
    }
    private String cell(String s){
        // Prevent spreadsheet formula injection from database-controlled company names.
        String t=s.stripLeading();
        if(!t.isEmpty() && "=+-@".indexOf(t.charAt(0))>=0 || s.startsWith("\t") || s.startsWith("\r") || s.startsWith("\n")) s="'"+s;
        return "\""+s.replace("\"","\"\"")+"\"";
    }
}
