<%-- 
    Document   : dashboard
    Created on : Dec 1, 2026, 4:52:43 PM
    Author     : Muhammad Danish
--%>

<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="com.mycompany.jobboardapplication.model.User"%>
<%
    //prevent from the user to change the url to access admin page
    User loggedInUser = (User) session.getAttribute("loggedInUser");
    if (loggedInUser == null) {
        response.sendRedirect(request.getContextPath() + "/login.jsp"); //no one login so push back to login
        return;
    }
    //if the user login other than admin, then show the error page
    if (!"ADMIN".equalsIgnoreCase(loggedInUser.getUserType())) {
        response.sendError(HttpServletResponse.SC_FORBIDDEN, "Access denied: Admin privileges required.");
        return;
    }
%>
<!DOCTYPE html>
<html>
    <head>
        <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
        <title>JSP Page</title>
    </head>
    <body>
        <h1>This is Admin Page</h1>
    </body>
</html>
