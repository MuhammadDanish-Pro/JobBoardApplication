<%-- 
    Document   : dashboard
    Created on : Dec 1, 2026, 4:52:56 PM
    Author     : Muhammad Danish
--%>

<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.*, java.math.BigDecimal"%>
<%@page import="com.mycompany.jobboardapplication.model.User"%>
<%@page import="com.mycompany.jobboardapplication.dao.JobDAO"%>
<%!
    String esc(String s) {
        if (s == null) return "";
        return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\"", "&quot;");
    }
%>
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

    List<Map<String, Object>> jobs = new ArrayList<>();
    String dbError = null;
    try {
        jobs = new JobDAO().getJobsByUser(loggedInUser.getUserId());
    } catch (Exception e) {
        dbError = e.getMessage();
    }

    String ctx = request.getContextPath();
    String name = loggedInUser.getUsername();
    String initial = (name == null || name.isEmpty()) ? "?" : name.substring(0, 1).toUpperCase();
%>
<!DOCTYPE html>
<html lang="en">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Dashboard - JobBoard</title>
        <script src="https://cdn.tailwindcss.com"></script>
        <link rel="preconnect" href="https://fonts.googleapis.com">
        <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet">
        <style>
            body { font-family: 'Inter', system-ui, sans-serif; }
            @keyframes fadeUp { from { opacity: 0; transform: translateY(10px); } to { opacity: 1; transform: translateY(0); } }
            .fade-up { animation: fadeUp .5s ease both; }
            .d1 { animation-delay: .05s; } .d2 { animation-delay: .1s; } .d3 { animation-delay: .15s; } .d4 { animation-delay: .2s; }
        </style>
    </head>
    <body class="bg-slate-50 text-slate-800 antialiased">
        <div class="flex min-h-screen">

            <!-- Sidebar -->
            <aside class="w-60 bg-white border-r border-slate-100 p-5 flex flex-col">
                <div class="flex items-center gap-2 mb-8 px-2">
                    <span class="w-2.5 h-2.5 rounded-full bg-indigo-500"></span>
                    <span class="font-bold text-lg tracking-tight">JobBoard</span>
                </div>

                <nav class="space-y-1 text-sm font-medium">
                    <a href="<%= ctx %>/employer/dashboard.jsp" class="block px-3 py-2.5 rounded-xl bg-indigo-50 text-indigo-600">Dashboard</a>
                    <a href="<%= ctx %>/employer/postJob.jsp" class="block px-3 py-2.5 rounded-xl text-slate-500 hover:bg-slate-50 hover:text-slate-900 transition">Post New Job</a>
                    <a href="#" class="block px-3 py-2.5 rounded-xl text-slate-500 hover:bg-slate-50 hover:text-slate-900 transition">Applications</a>
                    <a href="#" class="block px-3 py-2.5 rounded-xl text-slate-500 hover:bg-slate-50 hover:text-slate-900 transition">Company Profile</a>
                </nav>

                <div class="mt-auto pt-6 border-t border-slate-100 flex items-center gap-3">
                    <div class="w-9 h-9 rounded-full bg-indigo-100 text-indigo-600 flex items-center justify-center font-semibold text-sm"><%= esc(initial) %></div>
                    <div class="flex-1 min-w-0">
                        <div class="text-sm font-medium truncate"><%= esc(name) %></div>
                        <a href="<%= ctx %>/LogoutServlet" class="text-xs text-slate-400 hover:text-red-500 transition">Log out</a>
                    </div>
                </div>
            </aside>

            <!-- Main -->
            <main class="flex-1 p-10 max-w-5xl">
                <div class="fade-up mb-8">
                    <h1 class="text-2xl font-bold tracking-tight">Hi, <%= esc(name) %> 👋</h1>
                    <p class="text-sm text-slate-500 mt-1">Here's what's happening with your jobs.</p>
                </div>

                <% if (dbError != null) { %>
                    <div class="mb-6 p-4 rounded-xl bg-red-50 text-red-700 text-sm">Database error: <%= esc(dbError) %></div>
                <% } %>

                <!-- Stat cards -->
                <div class="grid grid-cols-2 lg:grid-cols-4 gap-4 mb-8">
                    <div class="fade-up d1 bg-white rounded-2xl p-5 border border-slate-100 hover:shadow-md hover:-translate-y-0.5 transition">
                        <div class="text-3xl font-bold text-indigo-600"><%= jobs.size() %></div>
                        <div class="text-xs text-slate-500 mt-1">Active Jobs</div>
                    </div>
                    <div class="fade-up d2 bg-white rounded-2xl p-5 border border-slate-100 hover:shadow-md hover:-translate-y-0.5 transition">
                        <div class="text-3xl font-bold text-emerald-500">0</div>
                        <div class="text-xs text-slate-500 mt-1">Total Applications</div>
                    </div>
                    <div class="fade-up d3 bg-white rounded-2xl p-5 border border-slate-100 hover:shadow-md hover:-translate-y-0.5 transition">
                        <div class="text-3xl font-bold text-amber-500">0</div>
                        <div class="text-xs text-slate-500 mt-1">Pending Reviews</div>
                    </div>
                    <div class="fade-up d4 bg-white rounded-2xl p-5 border border-slate-100 hover:shadow-md hover:-translate-y-0.5 transition">
                        <div class="text-3xl font-bold text-sky-500">0</div>
                        <div class="text-xs text-slate-500 mt-1">Hired Candidates</div>
                    </div>
                </div>

                <!-- Actions -->
                <div class="fade-up d4 flex gap-3 mb-8">
                    <a href="<%= ctx %>/employer/postJob.jsp"
                       class="px-5 py-2.5 rounded-xl bg-indigo-600 hover:bg-indigo-700 text-white text-sm font-medium shadow-sm hover:shadow transition">
                        + Post New Job
                    </a>
                    <a href="#" class="px-5 py-2.5 rounded-xl bg-white border border-slate-200 hover:border-slate-300 text-sm font-medium transition">
                        View Applications
                    </a>
                </div>

                <!-- Jobs table -->
                <div class="fade-up d4 bg-white rounded-2xl border border-slate-100 overflow-hidden">
                    <div class="px-6 py-4 border-b border-slate-100 font-semibold text-sm">Your Jobs</div>
                    <table class="w-full text-left text-sm">
                        <thead class="text-xs uppercase tracking-wide text-slate-400">
                            <tr>
                                <th class="py-3 px-6 font-medium">Job Title</th>
                                <th class="py-3 px-6 font-medium">Type</th>
                                <th class="py-3 px-6 font-medium">Salary / month</th>
                            </tr>
                        </thead>
                        <tbody class="divide-y divide-slate-50">
                            <% if (jobs.isEmpty()) { %>
                                <tr>
                                    <td colspan="3" class="py-12 text-center text-slate-400">
                                        No jobs yet. Post your first one!
                                    </td>
                                </tr>
                            <% } else {
                                for (Map<String, Object> job : jobs) {
                                    BigDecimal salary = (BigDecimal) job.get("salary");
                                    String type = String.valueOf(job.get("type")).replace("_", " ");
                            %>
                                <tr class="hover:bg-slate-50 transition">
                                    <td class="py-4 px-6 font-medium"><%= esc((String) job.get("title")) %></td>
                                    <td class="py-4 px-6">
                                        <span class="px-2.5 py-1 rounded-full bg-indigo-50 text-indigo-600 text-xs font-medium"><%= esc(type) %></span>
                                    </td>
                                    <td class="py-4 px-6 text-slate-600">
                                        <%= salary == null ? "—" : "RM " + String.format("%,.2f", salary) %>
                                    </td>
                                </tr>
                            <%  }
                               } %>
                        </tbody>
                    </table>
                </div>
            </main>
        </div>
    </body>
</html>