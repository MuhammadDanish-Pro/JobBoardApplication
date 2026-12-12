<%-- 
    Document   : dashboard
    Author     : Muhammad Danish
    Design only: Java logic is unchanged.
--%>

<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.*, java.math.BigDecimal"%>
<%@page import="com.mycompany.jobboardapplication.model.User"%>
<%@page import="com.mycompany.jobboardapplication.dao.JobDAO"%>
<%@page import="com.mycompany.jobboardapplication.dao.ApplicationDAO"%>
<%@page import="com.mycompany.jobboardapplication.dao.CompanyDAO"%>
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
    Map<Integer, Integer> applicantCounts = new HashMap<>();
    int[] stats = {0, 0, 0}; // total, pending, accepted
    boolean hasCompany = true;
    String dbError = null;
    try {
        jobs = new JobDAO().getJobsByUser(loggedInUser.getUserId());
        ApplicationDAO appDao = new ApplicationDAO();
        applicantCounts = appDao.getApplicantCounts(loggedInUser.getUserId());
        stats = appDao.getStats(loggedInUser.getUserId());
        Map<String, Object> company = new CompanyDAO().getByUser(loggedInUser.getUserId());
        hasCompany = company != null && company.get("name") != null && !((String) company.get("name")).trim().isEmpty();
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
        <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
        <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet">
        <style>
            body { font-family: 'Inter', system-ui, sans-serif; }
            @keyframes fadeUp { from { opacity: 0; transform: translateY(12px); } to { opacity: 1; transform: translateY(0); } }
            @keyframes ring { 0% { box-shadow: 0 0 0 0 rgba(16,185,129,.5); } 100% { box-shadow: 0 0 0 8px rgba(16,185,129,0); } }
            .fade-up { animation: fadeUp .5s ease both; }
            .d1 { animation-delay: .05s; } .d2 { animation-delay: .1s; } .d3 { animation-delay: .15s; } .d4 { animation-delay: .2s; } .d5 { animation-delay: .25s; }
            .live-dot { animation: ring 1.8s ease-out infinite; }
            .bar { transition: width 1s cubic-bezier(.2,.8,.2,1); }
            .field { width: 100%; padding: .65rem .85rem; font-size: .875rem; background: #f8fafc; border: 1px solid #e2e8f0; border-radius: .75rem; outline: none; transition: border-color .15s, background .15s, box-shadow .15s; }
            .field:focus { background: #fff; border-color: #818cf8; box-shadow: 0 0 0 3px rgba(99,102,241,.12); }
            :focus-visible { outline: 2px solid #6366f1; outline-offset: 2px; }
            @media (prefers-reduced-motion: reduce) { *, *::before, *::after { animation: none !important; transition: none !important; } }
        </style>
    </head>
    <body class="bg-slate-50 text-slate-800 antialiased">
        <div class="flex min-h-screen">

            <!-- Sidebar -->
            <aside class="hidden md:flex w-60 shrink-0 bg-white border-r border-slate-100 p-5 flex-col sticky top-0 h-screen">
                <a href="<%= ctx %>/homepage.jsp" class="flex items-center gap-2 mb-8 px-2">
                    <span class="w-7 h-7 rounded-lg bg-indigo-600 text-white grid place-items-center text-sm font-bold">J</span>
                    <span class="font-bold text-lg tracking-tight">JobBoard</span>
                </a>

                <nav class="space-y-1 text-sm font-medium">
                    <a href="<%= ctx %>/employer/dashboard.jsp" class="flex items-center gap-3 px-3 py-2.5 rounded-xl bg-indigo-50 text-indigo-600">
                        <svg class="w-4 h-4" fill="none" stroke="currentColor" stroke-width="2" viewBox="0 0 24 24"><rect x="3" y="3" width="7" height="7" rx="1.5"/><rect x="14" y="3" width="7" height="7" rx="1.5"/><rect x="3" y="14" width="7" height="7" rx="1.5"/><rect x="14" y="14" width="7" height="7" rx="1.5"/></svg>
                        Dashboard
                    </a>
                    <a href="<%= ctx %>/employer/postJob.jsp" class="flex items-center gap-3 px-3 py-2.5 rounded-xl text-slate-500 hover:bg-slate-50 hover:text-slate-900 transition">
                        <svg class="w-4 h-4" fill="none" stroke="currentColor" stroke-width="2" viewBox="0 0 24 24"><path stroke-linecap="round" d="M12 5v14M5 12h14"/></svg>
                        Post New Job
                    </a>
                    <a href="<%= ctx %>/employer/applications.jsp" class="flex items-center gap-3 px-3 py-2.5 rounded-xl text-slate-500 hover:bg-slate-50 hover:text-slate-900 transition">
                        <svg class="w-4 h-4" fill="none" stroke="currentColor" stroke-width="2" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" d="M7 3h7l5 5v13H7zM14 3v5h5"/></svg>
                        Applications
                    </a>
                    <a href="<%= ctx %>/employer/companyProfile.jsp" class="flex items-center gap-3 px-3 py-2.5 rounded-xl text-slate-500 hover:bg-slate-50 hover:text-slate-900 transition">
                        <svg class="w-4 h-4" fill="none" stroke="currentColor" stroke-width="2" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" d="M4 21V5l8-2v18M12 9h8v12M8 8h1M8 12h1M8 16h1"/></svg>
                        Company Profile
                    </a>
                </nav>

                <div class="mt-auto pt-6 border-t border-slate-100 flex items-center gap-3">
                    <div class="w-9 h-9 rounded-full bg-indigo-100 text-indigo-600 flex items-center justify-center font-semibold text-sm"><%= esc(initial) %></div>
                    <div class="flex-1 min-w-0">
                        <div class="text-sm font-medium truncate"><%= esc(name) %></div>
                        <a href="<%= ctx %>/LogoutServlet" class="text-xs text-slate-400 hover:text-red-500 transition">Log out</a>
                    </div>
                </div>
            </aside>

            <div class="flex-1 min-w-0 flex flex-col">

                <!-- Top bar -->
                <header class="sticky top-0 z-30 bg-white/80 backdrop-blur border-b border-slate-100">
                    <div class="px-6 lg:px-10 h-16 flex items-center justify-between gap-4">
                        <div class="flex items-center gap-2 text-sm text-slate-500">
                            <span class="live-dot w-2 h-2 rounded-full bg-emerald-500"></span>
                            <span id="todayText">Today</span>
                        </div>
                        <div class="flex items-center gap-2">
                            <a href="<%= ctx %>/homepage.jsp" class="inline-flex items-center gap-2 px-4 py-2 rounded-xl bg-white border border-slate-200 hover:border-indigo-300 hover:text-indigo-600 text-sm font-medium transition">
                                <svg class="w-4 h-4" fill="none" stroke="currentColor" stroke-width="2" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" d="M3 11l9-8 9 8M5 10v10h5v-6h4v6h5V10"/></svg>
                                Back to homepage
                            </a>
                            <a href="<%= ctx %>/employer/postJob.jsp" class="hidden sm:inline-flex px-4 py-2 rounded-xl bg-indigo-600 hover:bg-indigo-700 text-white text-sm font-medium shadow-sm transition">
                                + Post New Job
                            </a>
                        </div>
                    </div>
                    <!-- Mobile links -->
                    <nav class="md:hidden flex gap-2 overflow-x-auto px-6 pb-3 text-sm font-medium whitespace-nowrap">
                        <a href="<%= ctx %>/employer/dashboard.jsp" class="px-3 py-1.5 rounded-lg bg-indigo-50 text-indigo-600">Dashboard</a>
                        <a href="<%= ctx %>/employer/postJob.jsp" class="px-3 py-1.5 rounded-lg text-slate-500">Post New Job</a>
                        <a href="<%= ctx %>/employer/applications.jsp" class="px-3 py-1.5 rounded-lg text-slate-500">Applications</a>
                        <a href="<%= ctx %>/employer/companyProfile.jsp" class="px-3 py-1.5 rounded-lg text-slate-500">Company</a>
                        <a href="<%= ctx %>/LogoutServlet" class="px-3 py-1.5 rounded-lg text-red-500">Log out</a>
                    </nav>
                </header>

                <!-- Main -->
                <main class="flex-1 w-full px-6 lg:px-10 py-8">
                    <div class="fade-up mb-8">
                        <h1 class="text-2xl font-bold tracking-tight"><span id="greet">Hi</span>, <%= esc(name) %></h1>
                        <p class="text-sm text-slate-500 mt-1">Here's what's happening with your jobs.</p>
                    </div>

                    <% if (dbError != null) { %>
                        <div class="mb-6 p-4 rounded-xl bg-red-50 text-red-700 text-sm">Database error: <%= esc(dbError) %></div>
                    <% } %>

                    <%
                        String jobMsg = request.getParameter("jobMsg");
                        String jobMsgText = null;
                        boolean jobMsgBad = false;
                        if ("updated".equals(jobMsg)) jobMsgText = "Job updated.";
                        else if ("deleted".equals(jobMsg)) jobMsgText = "Job deleted.";
                        else if ("notfound".equals(jobMsg)) { jobMsgText = "That job could not be found."; jobMsgBad = true; }
                        else if ("invalid".equals(jobMsg)) { jobMsgText = "Please check the job details and try again."; jobMsgBad = true; }
                        else if ("error".equals(jobMsg)) { jobMsgText = "Something went wrong. Please try again."; jobMsgBad = true; }
                    %>
                    <% if (jobMsgText != null) { %>
                        <div class="mb-6 p-4 rounded-xl text-sm <%= jobMsgBad ? "bg-red-50 text-red-700" : "bg-emerald-50 text-emerald-700" %>"><%= jobMsgText %></div>
                    <% } %>

                    <% if (!hasCompany) { %>
                        <div class="mb-6 p-4 rounded-xl bg-amber-50 text-amber-800 text-sm flex items-center justify-between gap-4">
                            <span>Your jobs show as "Independent employer". Add your company name so job seekers know who is hiring.</span>
                            <a href="<%= ctx %>/employer/companyProfile.jsp" class="shrink-0 font-semibold underline">Set up company</a>
                        </div>
                    <% } %>

                    <!-- Stat cards -->
                    <div class="grid grid-cols-2 xl:grid-cols-4 gap-4 mb-6">
                        <a href="<%= ctx %>/employer/dashboard.jsp" class="fade-up d1 group bg-white rounded-2xl p-5 border border-slate-100 hover:border-indigo-200 hover:shadow-lg hover:-translate-y-0.5 transition">
                            <div class="flex items-center justify-between">
                                <span class="text-xs font-medium text-slate-500">Active Jobs</span>
                                <span class="w-8 h-8 rounded-lg bg-indigo-50 text-indigo-600 grid place-items-center">
                                    <svg class="w-4 h-4" fill="none" stroke="currentColor" stroke-width="2" viewBox="0 0 24 24"><rect x="3" y="7" width="18" height="13" rx="2"/><path d="M9 7V5a2 2 0 012-2h2a2 2 0 012 2v2"/></svg>
                                </span>
                            </div>
                            <div class="mt-3 text-3xl font-bold tracking-tight"><span class="count" data-to="<%= jobs.size() %>">0</span></div>
                        </a>
                        <a href="<%= ctx %>/employer/applications.jsp" class="fade-up d2 group bg-white rounded-2xl p-5 border border-slate-100 hover:border-emerald-200 hover:shadow-lg hover:-translate-y-0.5 transition">
                            <div class="flex items-center justify-between">
                                <span class="text-xs font-medium text-slate-500">Total Applications</span>
                                <span class="w-8 h-8 rounded-lg bg-emerald-50 text-emerald-600 grid place-items-center">
                                    <svg class="w-4 h-4" fill="none" stroke="currentColor" stroke-width="2" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" d="M7 3h7l5 5v13H7zM14 3v5h5"/></svg>
                                </span>
                            </div>
                            <div class="mt-3 text-3xl font-bold tracking-tight"><span id="totalApps" class="count" data-to="<%= stats[0] %>">0</span></div>
                        </a>
                        <a href="<%= ctx %>/employer/applications.jsp?status=PENDING" class="fade-up d3 group bg-white rounded-2xl p-5 border border-slate-100 hover:border-amber-200 hover:shadow-lg hover:-translate-y-0.5 transition">
                            <div class="flex items-center justify-between">
                                <span class="text-xs font-medium text-slate-500">Pending Reviews</span>
                                <span class="w-8 h-8 rounded-lg bg-amber-50 text-amber-600 grid place-items-center">
                                    <svg class="w-4 h-4" fill="none" stroke="currentColor" stroke-width="2" viewBox="0 0 24 24"><circle cx="12" cy="12" r="9"/><path stroke-linecap="round" d="M12 7v5l3 2"/></svg>
                                </span>
                            </div>
                            <div class="mt-3 text-3xl font-bold tracking-tight"><span id="pendingApps" class="count" data-to="<%= stats[1] %>">0</span></div>
                        </a>
                        <a href="<%= ctx %>/employer/applications.jsp?status=ACCEPTED" class="fade-up d4 group bg-white rounded-2xl p-5 border border-slate-100 hover:border-sky-200 hover:shadow-lg hover:-translate-y-0.5 transition">
                            <div class="flex items-center justify-between">
                                <span class="text-xs font-medium text-slate-500">Hired Candidates</span>
                                <span class="w-8 h-8 rounded-lg bg-sky-50 text-sky-600 grid place-items-center">
                                    <svg class="w-4 h-4" fill="none" stroke="currentColor" stroke-width="2" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" d="M5 13l4 4L19 7"/></svg>
                                </span>
                            </div>
                            <div class="mt-3 text-3xl font-bold tracking-tight"><span id="hiredApps" class="count" data-to="<%= stats[2] %>">0</span></div>
                        </a>
                    </div>

                    <div class="grid lg:grid-cols-3 gap-6 items-start">

                        <!-- Jobs table -->
                        <section class="fade-up d4 lg:col-span-2 bg-white rounded-2xl border border-slate-100 overflow-hidden">
                            <div class="px-6 py-4 border-b border-slate-100 flex flex-col sm:flex-row sm:items-center sm:justify-between gap-3">
                                <h2 class="font-semibold text-sm">Your Jobs</h2>
                                <% if (!jobs.isEmpty()) { %>
                                <label class="relative block">
                                    <svg class="w-4 h-4 text-slate-400 absolute left-3 top-1/2 -translate-y-1/2" fill="none" stroke="currentColor" stroke-width="2" viewBox="0 0 24 24"><circle cx="11" cy="11" r="7"/><path stroke-linecap="round" d="M21 21l-4-4"/></svg>
                                    <input id="jobSearch" type="text" placeholder="Search your jobs" class="w-full sm:w-56 pl-9 pr-3 py-2 text-sm bg-slate-50 border border-slate-200 rounded-lg outline-none focus:border-indigo-400 focus:bg-white transition" aria-label="Search your jobs">
                                </label>
                                <% } %>
                            </div>
                            <div class="overflow-x-auto">
                                <table class="w-full text-left text-sm">
                                    <thead class="text-xs uppercase tracking-wide text-slate-400">
                                        <tr>
                                            <th class="py-3 px-6 font-medium">Job Title</th>
                                            <th class="py-3 px-6 font-medium">Type</th>
                                            <th class="py-3 px-6 font-medium">Salary / month</th>
                                            <th class="py-3 px-6 font-medium">Applicants</th>
                                            <th class="py-3 px-6 font-medium text-right">Actions</th>
                                        </tr>
                                    </thead>
                                    <tbody class="divide-y divide-slate-50">
                                        <% if (jobs.isEmpty()) { %>
                                            <tr>
                                                <td colspan="5" class="py-14 text-center text-slate-400">
                                                    No jobs yet. Post your first one!
                                                </td>
                                            </tr>
                                        <% } else {
                                            for (Map<String, Object> job : jobs) {
                                                int jid = (Integer) job.get("jobId");
                                                BigDecimal salary = (BigDecimal) job.get("salary");
                                                String type = String.valueOf(job.get("type")).replace("_", " ");
                                                int applicants = applicantCounts.containsKey(jid) ? applicantCounts.get(jid) : 0;
                                        %>
                                            <tr class="job-row hover:bg-indigo-50/40 transition" data-title="<%= esc((String) job.get("title")).toLowerCase() %>">
                                                <td class="py-4 px-6 font-medium"><%= esc((String) job.get("title")) %></td>
                                                <td class="py-4 px-6">
                                                    <span class="px-2.5 py-1 rounded-full bg-indigo-50 text-indigo-600 text-xs font-medium"><%= esc(type) %></span>
                                                </td>
                                                <td class="py-4 px-6 text-slate-600">
                                                    <%= salary == null ? "—" : "RM " + String.format("%,.2f", salary) %>
                                                </td>
                                                <td class="py-4 px-6">
                                                    <% if (applicants > 0) { %>
                                                        <a href="<%= ctx %>/employer/applications.jsp?jobId=<%= jid %>" class="text-indigo-600 font-medium hover:underline"><%= applicants %> applicant<%= applicants == 1 ? "" : "s" %></a>
                                                    <% } else { %>
                                                        <span class="text-slate-400">None yet</span>
                                                    <% } %>
                                                </td>
                                                <td class="py-4 px-6 text-right whitespace-nowrap">
                                                    <button type="button" class="edit-job px-3 py-1.5 rounded-lg border border-slate-200 text-xs font-medium text-slate-600 hover:border-indigo-300 hover:text-indigo-600 transition" data-id="<%= jid %>">Edit</button>
                                                    <button type="button" class="del-job ml-1 px-3 py-1.5 rounded-lg border border-red-200 text-xs font-medium text-red-600 hover:bg-red-50 transition" data-id="<%= jid %>" data-title="<%= esc((String) job.get("title")) %>" data-applicants="<%= applicants %>">Delete</button>
                                                </td>
                                            </tr>
                                        <%  }
                                           } %>
                                    </tbody>
                                </table>
                            </div>
                            <div id="noMatch" class="hidden py-12 text-center text-sm text-slate-400">No jobs match your search.</div>

                            <!-- Pagination -->
                            <div id="pagerBar" class="hidden px-6 py-4 border-t border-slate-100 flex flex-col sm:flex-row items-center justify-between gap-3">
                                <p id="pageInfo" class="text-xs text-slate-500"></p>
                                <nav id="pager" class="flex flex-wrap items-center gap-1.5" aria-label="Job pages"></nav>
                            </div>
                        </section>

                        <!-- Right column -->
                        <div class="space-y-6">

                            <section class="fade-up d4 bg-white rounded-2xl border border-slate-100 p-6">
                                <h2 class="font-semibold text-sm">Application overview</h2>
                                <p class="text-xs text-slate-500 mt-1">Share of all applications you received.</p>

                                <div class="mt-5">
                                    <div class="flex justify-between text-xs mb-1.5"><span class="text-slate-600">Pending</span><span id="pendPct" class="font-semibold">0%</span></div>
                                    <div class="h-2 rounded-full bg-slate-100 overflow-hidden"><div id="pendBar" class="bar h-full w-0 rounded-full bg-amber-400"></div></div>
                                </div>
                                <div class="mt-4">
                                    <div class="flex justify-between text-xs mb-1.5"><span class="text-slate-600">Accepted</span><span id="accPct" class="font-semibold">0%</span></div>
                                    <div class="h-2 rounded-full bg-slate-100 overflow-hidden"><div id="accBar" class="bar h-full w-0 rounded-full bg-emerald-500"></div></div>
                                </div>
                                <a href="<%= ctx %>/employer/applications.jsp" class="mt-6 inline-flex items-center gap-1 text-sm font-medium text-indigo-600 hover:underline">
                                    Review applications
                                    <svg class="w-4 h-4" fill="none" stroke="currentColor" stroke-width="2" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" d="M5 12h14M13 6l6 6-6 6"/></svg>
                                </a>
                            </section>

                            <section class="fade-up d5 rounded-2xl bg-indigo-600 text-white p-6 relative overflow-hidden">
                                <div class="absolute -right-8 -top-8 w-32 h-32 rounded-full bg-white/10"></div>
                                <div class="absolute -right-2 -bottom-10 w-24 h-24 rounded-full bg-white/10"></div>
                                <h2 class="relative font-semibold">Reply fast</h2>
                                <p class="relative text-sm text-indigo-100 mt-1">Good candidates apply to many jobs. A quick answer keeps them interested.</p>
                            </section>
                        </div>
                    </div>
                </main>
            </div>
        </div>

        <!-- Edit job modal -->
        <div id="editModal" class="hidden fixed inset-0 z-50 bg-slate-900/50 backdrop-blur-sm p-4 overflow-y-auto" role="dialog" aria-modal="true" aria-labelledby="editTitle">
            <div class="bg-white max-w-lg mx-auto mt-12 rounded-2xl shadow-2xl p-6 sm:p-8 relative">
                <button type="button" class="modal-close absolute top-4 right-4 p-1.5 rounded-lg hover:bg-slate-100" aria-label="Close">
                    <svg class="w-5 h-5" fill="none" stroke="currentColor" stroke-width="2" viewBox="0 0 24 24"><path stroke-linecap="round" d="M6 6l12 12M18 6L6 18"/></svg>
                </button>
                <h2 id="editTitle" class="text-lg font-bold tracking-tight">Edit job</h2>
                <p id="editStatus" class="mt-4 text-sm text-slate-500">Loading...</p>

                <form id="editForm" action="<%= ctx %>/EmployerJobServlet" method="post" class="hidden mt-5 space-y-4">
                    <input type="hidden" name="action" value="update">
                    <input type="hidden" name="jobId" id="editJobId">
                    <div>
                        <label for="editTitleInput" class="block text-sm font-medium mb-1.5">Job Title</label>
                        <input id="editTitleInput" type="text" name="title" required maxlength="150" class="field">
                    </div>
                    <div>
                        <label for="editDesc" class="block text-sm font-medium mb-1.5">Description</label>
                        <textarea id="editDesc" name="description" rows="6" required class="field resize-y"></textarea>
                    </div>
                    <div class="grid sm:grid-cols-2 gap-4">
                        <div>
                            <label for="editSalary" class="block text-sm font-medium mb-1.5">Monthly Salary <span class="text-slate-400 font-normal">(RM, optional)</span></label>
                            <input id="editSalary" type="number" name="salary" step="0.01" min="0" class="field">
                        </div>
                        <div>
                            <label for="editType" class="block text-sm font-medium mb-1.5">Job Type</label>
                            <select id="editType" name="type" required class="field">
                                <option value="FULL_TIME">Full Time</option>
                                <option value="PART_TIME">Part Time</option>
                                <option value="CONTRACT">Contract</option>
                                <option value="INTERNSHIP">Internship</option>
                                <option value="FREELANCE">Freelance</option>
                            </select>
                        </div>
                    </div>
                    <div class="pt-2 flex items-center gap-3">
                        <button id="editSave" type="submit" class="px-6 py-2.5 rounded-xl bg-indigo-600 hover:bg-indigo-700 active:scale-[.98] text-white text-sm font-medium shadow-sm transition">Save changes</button>
                        <button type="button" class="modal-close px-5 py-2.5 rounded-xl text-sm font-medium text-slate-500 hover:text-slate-900 transition">Cancel</button>
                    </div>
                </form>
            </div>
        </div>

        <!-- Delete job modal -->
        <div id="delModal" class="hidden fixed inset-0 z-50 bg-slate-900/50 backdrop-blur-sm p-4 overflow-y-auto" role="dialog" aria-modal="true" aria-labelledby="delHeading">
            <div class="bg-white max-w-md mx-auto mt-24 rounded-2xl shadow-2xl p-6 sm:p-8">
                <h2 id="delHeading" class="text-lg font-bold tracking-tight">Delete this job?</h2>
                <p class="mt-2 text-sm text-slate-600"><span id="delName" class="font-semibold text-slate-800"></span></p>
                <p id="delWarn" class="mt-2 text-sm text-slate-500"></p>
                <form action="<%= ctx %>/EmployerJobServlet" method="post" class="mt-6 flex items-center gap-3">
                    <input type="hidden" name="action" value="delete">
                    <input type="hidden" name="jobId" id="delJobId">
                    <button id="delConfirm" type="submit" class="px-6 py-2.5 rounded-xl bg-red-600 hover:bg-red-700 active:scale-[.98] text-white text-sm font-medium shadow-sm transition">Delete job</button>
                    <button type="button" class="modal-close px-5 py-2.5 rounded-xl text-sm font-medium text-slate-500 hover:text-slate-900 transition">Cancel</button>
                </form>
            </div>
        </div>

        <script>
            function $(id) { return document.getElementById(id); }

            /* greeting + date */
            (function () {
                var d = new Date(), hr = d.getHours();
                $('greet').textContent = hr < 12 ? 'Good morning' : hr < 18 ? 'Good afternoon' : 'Good evening';
                $('todayText').textContent = d.toLocaleDateString('en-GB', {weekday: 'long', day: 'numeric', month: 'long', year: 'numeric'});
            })();

            /* animated counters */
            document.querySelectorAll('.count').forEach(function (el) {
                var to = +el.dataset.to, start = performance.now(), dur = 1200;
                (function tick(now) {
                    var p = Math.min((now - start) / dur, 1);
                    el.textContent = Math.round(to * (1 - Math.pow(1 - p, 3))).toLocaleString('en-US');
                    if (p < 1) requestAnimationFrame(tick);
                })(start);
            });

            /* overview bars (from the numbers already on the page) */
            (function () {
                var total = +$('totalApps').dataset.to, pend = +$('pendingApps').dataset.to, acc = +$('hiredApps').dataset.to;
                var pp = total ? Math.round(pend / total * 100) : 0, ap = total ? Math.round(acc / total * 100) : 0;
                $('pendPct').textContent = pp + '%';
                $('accPct').textContent = ap + '%';
                setTimeout(function () { $('pendBar').style.width = pp + '%'; $('accBar').style.width = ap + '%'; }, 250);
            })();

            /* search + pagination for the jobs table */
            (function () {
                var PAGE = 6, page = 1, q = '';
                var rows = Array.prototype.slice.call(document.querySelectorAll('.job-row'));
                if (!rows.length) return;

                function pageButton(label, target, active, disabled) {
                    var cls = 'min-w-[2.25rem] h-9 px-3 rounded-lg text-sm font-medium border transition ' +
                        (active ? 'bg-indigo-600 border-indigo-600 text-white' : 'bg-white border-slate-200 text-slate-600 hover:border-indigo-300 hover:text-indigo-600') +
                        ' disabled:opacity-40 disabled:pointer-events-none';
                    return '<button class="pg ' + cls + '" data-page="' + target + '"' + (disabled ? ' disabled' : '') + (active ? ' aria-current="page"' : '') + '>' + label + '</button>';
                }

                function draw() {
                    var list = rows.filter(function (r) { return !q || r.dataset.title.indexOf(q) > -1; });
                    var total = Math.max(1, Math.ceil(list.length / PAGE));
                    if (page > total) page = total;

                    rows.forEach(function (r) { r.classList.add('hidden'); });
                    list.slice((page - 1) * PAGE, page * PAGE).forEach(function (r) { r.classList.remove('hidden'); });

                    $('noMatch').classList.toggle('hidden', list.length > 0);
                    $('pagerBar').classList.toggle('hidden', list.length <= PAGE);
                    if (list.length <= PAGE) return;

                    var from = (page - 1) * PAGE + 1, to = Math.min(page * PAGE, list.length);
                    $('pageInfo').textContent = 'Showing ' + from + ' to ' + to + ' of ' + list.length + ' jobs';

                    var nums = [];
                    for (var p = 1; p <= total; p++) {
                        if (p === 1 || p === total || Math.abs(p - page) <= 1) nums.push(p);
                        else if (nums[nums.length - 1] !== '...') nums.push('...');
                    }
                    var html = pageButton('Prev', page - 1, false, page === 1);
                    nums.forEach(function (n) {
                        html += n === '...' ? '<span class="px-1 text-slate-400">...</span>' : pageButton(n, n, n === page, false);
                    });
                    html += pageButton('Next', page + 1, false, page === total);
                    $('pager').innerHTML = html;
                }

                $('pager').addEventListener('click', function (e) {
                    var b = e.target.closest('.pg');
                    if (!b) return;
                    page = +b.dataset.page;
                    draw();
                });
                $('jobSearch').addEventListener('input', function () { q = this.value.trim().toLowerCase(); page = 1; draw(); });
                draw();
            })();

            /* edit + delete modals */
            (function () {
                var CTX = '<%= ctx %>';
                var editModal = $('editModal'), delModal = $('delModal');

                function openModal(m) { m.classList.remove('hidden'); document.body.classList.add('overflow-hidden'); }
                function closeModals() {
                    editModal.classList.add('hidden');
                    delModal.classList.add('hidden');
                    document.body.classList.remove('overflow-hidden');
                }

                function openEdit(id) {
                    $('editForm').classList.add('hidden');
                    $('editStatus').textContent = 'Loading...';
                    $('editStatus').classList.remove('hidden', 'text-red-600');
                    openModal(editModal);

                    fetch(CTX + '/EmployerJobServlet?jobId=' + encodeURIComponent(id), {credentials: 'same-origin'})
                        .then(function (r) { return r.json().then(function (d) { return {ok: r.ok, data: d}; }); })
                        .then(function (res) {
                            if (!res.ok) { throw new Error(res.data.error || 'Could not load the job.'); }
                            var j = res.data;
                            $('editJobId').value = j.id;
                            $('editTitleInput').value = j.title;
                            $('editDesc').value = j.description;
                            $('editSalary').value = j.salary == null ? '' : j.salary;
                            $('editType').value = j.type;
                            $('editStatus').classList.add('hidden');
                            $('editForm').classList.remove('hidden');
                            $('editTitleInput').focus();
                        })
                        .catch(function (err) {
                            $('editStatus').textContent = err.message || 'Could not reach the server.';
                            $('editStatus').classList.add('text-red-600');
                        });
                }

                function openDelete(btn) {
                    var n = +btn.dataset.applicants;
                    $('delJobId').value = btn.dataset.id;
                    $('delName').textContent = btn.dataset.title;
                    $('delWarn').textContent = n > 0
                        ? 'This will also delete ' + n + ' application' + (n === 1 ? '' : 's') + ' for this job. This cannot be undone.'
                        : 'This cannot be undone.';
                    openModal(delModal);
                }

                document.addEventListener('click', function (e) {
                    var b = e.target.closest('button');
                    if (b && b.classList.contains('edit-job')) openEdit(b.dataset.id);
                    else if (b && b.classList.contains('del-job')) openDelete(b);
                    else if (b && b.classList.contains('modal-close')) closeModals();
                    else if (e.target === editModal || e.target === delModal) closeModals();
                });
                document.addEventListener('keydown', function (e) { if (e.key === 'Escape') closeModals(); });

                // Stop double clicks
                $('editForm').addEventListener('submit', function () {
                    var b = $('editSave');
                    setTimeout(function () { b.disabled = true; b.textContent = 'Saving...'; b.classList.add('opacity-60'); }, 0);
                });
                $('delModal').querySelector('form').addEventListener('submit', function () {
                    var b = $('delConfirm');
                    setTimeout(function () { b.disabled = true; b.textContent = 'Deleting...'; b.classList.add('opacity-60'); }, 0);
                });
            })();
        </script>
    </body>
</html>
