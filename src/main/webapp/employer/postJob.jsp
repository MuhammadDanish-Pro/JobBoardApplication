<%-- 
    Document   : postJob
    Created on : Dec 12, 2026, 10:23:37 AM
    Author     : Muhammad Danish
--%>

<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="com.mycompany.jobboardapplication.model.User"%>
<%
    User loggedInUser = (User) session.getAttribute("loggedInUser");
    if (loggedInUser == null) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }
    if (!"EMPLOYER".equalsIgnoreCase(loggedInUser.getUserType())) {
        response.sendError(403, "Employers only.");
        return;
    }
    String message = (String) request.getAttribute("message");
    String error = (String) request.getAttribute("error");
%>
<!DOCTYPE html>
<html lang="en">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Post New Job - JobBoard</title>
        <script src="https://cdn.tailwindcss.com"></script>
    </head>
    <body class="bg-slate-100 min-h-screen text-slate-800">
        <div class="flex min-h-screen">

            <aside class="w-64 bg-white shadow-sm p-4 space-y-2">
                <div class="text-xl font-bold text-blue-600 mb-6 px-2">JobBoard</div>
                <a href="<%= request.getContextPath() %>/employer/dashboard.jsp" class="block px-4 py-3 rounded-lg hover:bg-slate-100">Dashboard</a>
                <a href="#" class="block px-4 py-3 rounded-lg bg-blue-600 text-white font-medium">Post New Job</a>
                <a href="#" class="block px-4 py-3 rounded-lg hover:bg-slate-100">Applications</a>
                <a href="#" class="block px-4 py-3 rounded-lg hover:bg-slate-100">Company Profile</a>
                <a href="<%= request.getContextPath() %>/LogoutServlet" class="block px-4 py-3 rounded-lg text-red-600 hover:bg-red-50">Logout</a>
            </aside>

            <main class="flex-1 p-8">
                <h1 class="text-2xl font-bold mb-6">Post New Job</h1>

                <% if (message != null) { %>
                    <div class="mb-4 p-4 rounded-lg bg-emerald-50 border border-emerald-200 text-emerald-800 text-sm max-w-xl"><%= message %></div>
                <% } %>
                <% if (error != null) { %>
                    <div class="mb-4 p-4 rounded-lg bg-red-50 border border-red-200 text-red-800 text-sm max-w-xl"><%= error %></div>
                <% } %>

                <form action="<%= request.getContextPath() %>/PostJobServlet" method="post"
                      class="bg-white rounded-xl shadow-sm p-6 max-w-xl space-y-4">

                    <div>
                        <label class="block text-sm font-medium mb-1">Job Title</label>
                        <input type="text" name="title" required maxlength="150"
                               class="w-full px-3 py-2 border border-slate-300 rounded-lg">
                    </div>

                    <div>
                        <label class="block text-sm font-medium mb-1">Description</label>
                        <textarea name="description" rows="5" required
                                  class="w-full px-3 py-2 border border-slate-300 rounded-lg"></textarea>
                    </div>

                    <div class="grid grid-cols-2 gap-4">
                        <div>
                            <label class="block text-sm font-medium mb-1">Monthly Salary (RM, optional)</label>
                            <input type="number" name="salary" step="0.01" min="0"
                                   class="w-full px-3 py-2 border border-slate-300 rounded-lg">
                        </div>
                        <div>
                            <label class="block text-sm font-medium mb-1">Job Type</label>
                            <select name="type" required class="w-full px-3 py-2 border border-slate-300 rounded-lg bg-white">
                                <option value="FULL_TIME">Full Time</option>
                                <option value="PART_TIME">Part Time</option>
                                <option value="CONTRACT">Contract</option>
                                <option value="INTERNSHIP">Internship</option>
                                <option value="FREELANCE">Freelance</option>
                            </select>
                        </div>
                    </div>

                    <button type="submit" class="px-5 py-2 rounded-lg bg-blue-600 hover:bg-blue-700 text-white text-sm font-medium">
                        Post Job
                    </button>
                </form>
            </main>
        </div>
    </body>
</html>