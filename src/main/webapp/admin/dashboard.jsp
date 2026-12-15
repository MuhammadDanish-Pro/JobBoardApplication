<%-- 
    Document   : dashboard
    Created on : Dec 1, 2026, 4:52:43 PM
    Author     : Muhammad Danish
--%>


<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="com.mycompany.jobboardapplication.model.AdminDashboardStats"%>
<%@page import="com.mycompany.jobboardapplication.model.User"%>
<%@page import="com.mycompany.jobboardapplication.model.AdminEmployer"%>
<%@page import="java.util.List"%>
<%@page import="com.mycompany.jobboardapplication.model.AdminCompany"%>
<%@page import="com.mycompany.jobboardapplication.model.AdminJob"%>
<%@page import="com.mycompany.jobboardapplication.model.AdminApplicant"%>
<%!
    private String h(String s) {
        return s == null ? "" : s.replace("&", "&amp;").replace("<", "&lt;")
                .replace(">", "&gt;").replace("\"", "&quot;").replace("'", "&#39;");
    }
%>
<%
    User loggedInUser = (User) session.getAttribute("loggedInUser");
    String ctx = request.getContextPath();
    if (loggedInUser == null) {
        response.sendRedirect(ctx + "/login.jsp");
        return;
    }
    if (!"ADMIN".equalsIgnoreCase(loggedInUser.getUserType())) {
        response.sendError(403, "Access denied: Admin privileges required.");
        return;
    }
    AdminDashboardStats stats = (AdminDashboardStats) request.getAttribute("stats");
    String error = (String) request.getAttribute("error");
    if (stats == null && error == null) {
        response.sendRedirect(ctx + "/admin/dashboard");
        return;
    }
    List<AdminEmployer> employers = (List<AdminEmployer>) request.getAttribute("employers");
    String search = (String) request.getAttribute("search");
    String csrf = (String) request.getAttribute("csrf");
    String notice = (String) request.getAttribute("notice");
    String employerError = (String) request.getAttribute("employerError");
    List<AdminApplicant> applicants = (List<AdminApplicant>) request.getAttribute("applicants");
    String applicantSearch = (String) request.getAttribute("applicantSearch");
    String applicantNotice = (String) request.getAttribute("applicantNotice");
    String applicantError = (String) request.getAttribute("applicantError");
    List<AdminJob> jobs = (List<AdminJob>) request.getAttribute("jobs");
    String jobSearch = (String) request.getAttribute("jobSearch");
    String jobNotice = (String) request.getAttribute("jobNotice");
    String jobError = (String) request.getAttribute("jobError");
    List<AdminCompany> companies = (List<AdminCompany>) request.getAttribute("companies");
    String companySearch = (String) request.getAttribute("companySearch");
    String companyNotice = (String) request.getAttribute("companyNotice");
    String companyError = (String) request.getAttribute("companyError");
    String activeTab = "companies".equals(request.getAttribute("activeTab")) ? "companies" : "jobs".equals(request.getAttribute("activeTab")) ? "jobs" : "applicants".equals(request.getAttribute("activeTab")) ? "applicants" : "employers";
    String[] jobTypes = {"FULL_TIME", "PART_TIME", "CONTRACT", "INTERNSHIP", "FREELANCE"};
    String uname = loggedInUser.getUsername();
    if (uname == null || uname.trim().isEmpty()) uname = "Admin";
    String initial = uname.substring(0, 1).toUpperCase(java.util.Locale.ROOT);
    String[] names = {"Employers", "Applicants", "Jobs", "Companies"};
    String[] ids = {"employers", "applicants", "jobs", "companies"};
    String[] descriptions = {"Registered employers", "Registered job seekers", "Job vacancies", "Registered companies"};
    String[] values = stats == null ? new String[]{"N/A", "N/A", "N/A", "N/A"} : new String[]{
        String.valueOf(stats.getTotalEmployers()), String.valueOf(stats.getTotalApplicants()),
        String.valueOf(stats.getTotalJobs()), String.valueOf(stats.getTotalCompanies())};
    String[] icons = {
        "<rect x='3' y='7' width='18' height='14' rx='2'/><path d='M8 7V4h8v3M3 13h18M10 13v2h4v-2'/>",
        "<circle cx='12' cy='8' r='4'/><path d='M4 21v-2a8 8 0 0 1 16 0v2'/>",
        "<rect x='5' y='3' width='14' height='18' rx='2'/><path d='M9 8h6M9 12h6M9 16h4'/>",
        "<rect x='4' y='3' width='16' height='18' rx='2'/><path d='M8 7h1m6 0h1M8 11h1m6 0h1M8 15h1m6 0h1M10 21v-3h4v3'/>"};
%>
<!DOCTYPE html>
<html lang="en" class="scroll-smooth">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Admin Dashboard - JobBoard</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <script src="https://cdn.tailwindcss.com"></script>
    <script>
        tailwind.config = {theme: {extend: {
            fontFamily: {sans: ['"Plus Jakarta Sans"', 'system-ui', 'sans-serif']},
            colors: {ink: '#0E1A2B', brand: {50: '#EEF3FF', 100: '#DCE6FF', 500: '#2F5BFF', 600: '#2149E0', 700: '#1A3AB8'}, mint: '#16B67A'}
        }}};
    </script>
    <style>
        body { font-family: 'Plus Jakarta Sans', system-ui, sans-serif; }
        .hero-bg {
            background: radial-gradient(900px 400px at 85% -10%, rgba(47,91,255,.35), transparent 60%),
                radial-gradient(600px 300px at 0% 100%, rgba(22,182,122,.18), transparent 60%), #0E1A2B;
        }
        .tab-button { border-bottom: 3px solid transparent; }
        .tab-button.active { color: #2149E0; border-bottom-color: #2F5BFF; font-weight: 700; }
        .tab-content[hidden] { display: none; }
        :focus-visible { outline: 2px solid #2F5BFF; outline-offset: 2px; }
        @media (prefers-reduced-motion: reduce) { *, *::before, *::after { transition: none !important; scroll-behavior: auto !important; } }
    </style>
</head>
<body class="bg-slate-50 text-ink antialiased min-h-screen flex flex-col">
    <header class="sticky top-0 z-40 bg-white/85 backdrop-blur border-b border-slate-200">
        <div class="max-w-6xl mx-auto px-4 min-h-16 py-3 flex flex-wrap items-center justify-between gap-3">
            <a href="<%= ctx %>/homepage.jsp" class="flex items-center gap-2" aria-label="JobBoard homepage">
                <span class="w-8 h-8 rounded-lg bg-brand-500 text-white grid place-items-center font-extrabold">J</span>
                <span class="text-lg font-extrabold tracking-tight">JobBoard</span>
            </a>
            <nav class="flex items-center gap-4 text-sm font-semibold text-slate-600" aria-label="Main navigation">
                <a href="<%= ctx %>/homepage.jsp" class="hover:text-brand-600 transition">Homepage</a>
                <a href="<%= ctx %>/admin/dashboard" aria-current="page" class="text-brand-600">Dashboard</a>
                <a href="<%= ctx %>/admin/reports" class="hover:text-brand-600 transition">Reports</a>
            </nav>
            <div class="flex items-center gap-3">
                <div class="hidden sm:flex items-center gap-2 border border-slate-200 rounded-full pl-1 pr-3 py-1 bg-white">
                    <span class="w-8 h-8 rounded-full bg-brand-500 text-white grid place-items-center text-sm font-bold"><%= h(initial) %></span>
                    <span class="text-sm font-semibold max-w-[150px] truncate"><%= h(uname) %></span>
                </div>
                <a href="<%= ctx %>/LogoutServlet" class="text-sm font-semibold text-white bg-brand-500 hover:bg-brand-600 rounded-xl px-4 py-2.5 transition">Logout</a>
            </div>
        </div>
    </header>
    <main class="flex-1">
        <section class="hero-bg text-white">
            <div class="max-w-6xl mx-auto px-4 pt-10 pb-20 sm:pt-14 sm:pb-24">
                <span class="inline-flex items-center gap-2 text-xs font-semibold bg-white/10 border border-white/15 rounded-full px-3 py-1.5">
                    <span class="w-2 h-2 rounded-full bg-mint"></span> Administrator portal
                </span>
                <h1 class="mt-5 text-3xl sm:text-5xl font-extrabold tracking-tight">Admin <span class="bg-gradient-to-r from-sky-300 to-emerald-300 bg-clip-text text-transparent">Dashboard</span></h1>
                <p class="mt-3 text-slate-300">Welcome back, <%= h(uname) %>. Manage users, job vacancies and companies in one place.</p>
            </div>
        </section>
        <div class="max-w-6xl mx-auto px-4 -mt-10 relative pb-12">
            <% if (error != null) { %>
            <div role="alert" class="bg-red-50 border border-red-200 text-red-700 rounded-xl p-4 mb-5">Unable to retrieve dashboard statistics. Please try again later.</div>
            <% } %>
            <section aria-label="Dashboard statistics" class="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4 mb-8">
                <% for (int i = 0; i < names.length; i++) { %>
                <article class="bg-white rounded-2xl border border-slate-200 shadow-sm p-5 hover:shadow-md transition">
                    <div class="flex items-center justify-between gap-2">
                        <p class="text-sm font-semibold text-slate-600">Total <%= names[i] %></p>
                        <span class="w-10 h-10 shrink-0 rounded-xl bg-brand-50 text-brand-600 grid place-items-center">
                            <svg class="w-5 h-5" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" viewBox="0 0 24 24" aria-hidden="true"><%= icons[i] %></svg>
                        </span>
                    </div>
                    <p class="mt-3 text-3xl font-extrabold tracking-tight"><%= values[i] %></p>
                    <p class="mt-2 text-xs text-slate-500"><%= descriptions[i] %></p>
                </article>
                <% } %>
            </section>
            <section class="bg-white rounded-2xl border border-slate-200 shadow-sm overflow-hidden">
                <div class="px-6 pt-6 pb-2">
                    <h2 class="text-xl font-extrabold tracking-tight">Platform management</h2>
                    <p class="text-sm text-slate-500 mt-1">Select a section to manage system records.</p>
                </div>
                <nav role="tablist" aria-label="Management sections" class="flex overflow-x-auto border-b border-slate-200 px-4 sm:px-6 gap-2">
                    <% for (int i = 0; i < names.length; i++) { %>
                    <button type="button" role="tab" id="tab-<%= ids[i] %>" aria-controls="<%= ids[i] %>" aria-selected="<%= ids[i].equals(activeTab) %>" tabindex="<%= ids[i].equals(activeTab) ? 0 : -1 %>" class="tab-button <%= ids[i].equals(activeTab) ? "active" : "" %> px-4 py-4 text-sm font-medium text-slate-600 hover:text-brand-600 whitespace-nowrap" data-tab="<%= ids[i] %>" onclick="openTab('<%= ids[i] %>')"><%= names[i] %></button>
                    <% } %>
                </nav>
                <% for (int i = 0; i < names.length; i++) { %>
                <div id="<%= ids[i] %>" role="tabpanel" aria-labelledby="tab-<%= ids[i] %>" class="tab-content p-6" <%= ids[i].equals(activeTab) ? "" : "hidden" %>>
                    <h3 class="text-lg font-bold">Manage <%= names[i] %></h3>
                    <p class="mt-1 text-sm text-slate-500">View and manage <%= descriptions[i].toLowerCase(java.util.Locale.ROOT) %>.</p>
                    <% if (i == 0) { %>
                    <% if (notice != null) { %>
                    <div role="status" class="mt-4 rounded-xl border border-brand-100 bg-brand-50 text-ink p-4 text-sm"><%= h(notice) %></div>
                    <% } %>
                    <form method="get" action="<%= ctx %>/admin/dashboard" class="mt-5 flex flex-wrap gap-2">
                        <label for="employer-search" class="sr-only">Search employers</label>
                        <input id="employer-search" name="q" value="<%= h(search) %>" maxlength="100" placeholder="Search name, email, phone or company" class="flex-1 min-w-[180px] border border-slate-200 rounded-xl px-4 py-2.5 text-sm">
                        <button class="bg-brand-500 hover:bg-brand-600 text-white rounded-xl px-5 py-2.5 text-sm font-semibold">Search</button>
                        <a href="<%= ctx %>/admin/dashboard" class="border border-slate-200 rounded-xl px-4 py-2.5 text-sm">Reset</a>
                    </form>
                    <% if (employerError != null) { %>
                        <p role="alert" class="mt-4 text-red-700"><%= h(employerError) %></p>
                    <% } else if (employers == null || employers.isEmpty()) { %>
                        <p class="mt-6 bg-slate-50 rounded-xl p-6 text-center text-slate-500">No matching employer records.</p>
                    <% } else { %>
                    <div class="mt-5 overflow-x-auto rounded-xl border border-slate-200">
                    <table class="w-full text-left text-sm">
                        <thead class="bg-slate-50 text-slate-600"><tr>
                            <th class="p-3">ID</th><th class="p-3">Username</th><th class="p-3">Email</th><th class="p-3">Phone</th><th class="p-3">Company</th><th class="p-3">Actions</th>
                        </tr></thead>
                        <tbody class="divide-y divide-slate-200">
                        <% for (AdminEmployer employer : employers) { %>
                        <tr>
                            <td class="p-3"><%= employer.employerId() %></td>
                            <td class="p-3 font-semibold"><%= h(employer.username()) %></td>
                            <td class="p-3"><%= h(employer.email()) %></td>
                            <td class="p-3"><%= h(employer.phoneNumber()) %></td>
                            <td class="p-3"><%= employer.companyName() == null ? "Not assigned" : h(employer.companyName()) %></td>
                            <td class="p-3 whitespace-nowrap">
                                <button type="button" class="bg-brand-50 text-brand-600 rounded-lg px-3 py-2 font-semibold" onclick="document.getElementById('edit-<%= employer.employerId() %>').showModal()">Edit</button>
                                <button type="button" class="bg-red-50 text-red-700 rounded-lg px-3 py-2 font-semibold" onclick="document.getElementById('delete-<%= employer.employerId() %>').showModal()">Delete</button>
                            </td>
                        </tr>
                        <% } %>
                        </tbody>
                    </table>
                    </div>
                    <p class="mt-3 text-xs text-slate-500"><%= employers.size() %> matching employer record(s)</p>
                    <% for (AdminEmployer employer : employers) { %>
                    <dialog id="edit-<%= employer.employerId() %>" class="m-auto rounded-2xl p-6 w-[92%] max-w-md shadow-xl backdrop:bg-black/50">
                        <h3 class="text-xl font-extrabold">Edit employer #<%= employer.employerId() %></h3>
                        <form method="post" action="<%= ctx %>/admin/employers" class="mt-4 space-y-4">
                            <input type="hidden" name="csrf" value="<%= h(csrf) %>">
                            <input type="hidden" name="action" value="update">
                            <input type="hidden" name="employerId" value="<%= employer.employerId() %>">
                            <label class="block text-sm font-semibold">Username<input required maxlength="50" name="username" value="<%= h(employer.username()) %>" class="block w-full mt-1 rounded-xl border border-slate-200 p-3 font-normal"></label>
                            <label class="block text-sm font-semibold">Email<input required type="email" maxlength="100" name="email" value="<%= h(employer.email()) %>" class="block w-full mt-1 rounded-xl border border-slate-200 p-3 font-normal"></label>
                            <label class="block text-sm font-semibold">Phone number<input type="tel" maxlength="20" name="phone" value="<%= h(employer.phoneNumber()) %>" class="block w-full mt-1 rounded-xl border border-slate-200 p-3 font-normal"></label>
                            <div class="flex justify-end gap-2"><button type="button" onclick="this.closest('dialog').close()" class="border rounded-xl px-4 py-2">Cancel</button><button class="bg-brand-500 text-white rounded-xl px-4 py-2">Save changes</button></div>
                        </form>
                    </dialog>
                    <dialog id="delete-<%= employer.employerId() %>" class="m-auto rounded-2xl p-6 w-[92%] max-w-md shadow-xl backdrop:bg-black/50">
                        <h3 class="text-xl font-extrabold text-red-700">Delete employer?</h3>
                        <p class="mt-3 text-sm">Permanently delete <strong><%= h(employer.username()) %></strong>'s account? Employers with job vacancies cannot be deleted here.</p>
                        <form method="post" action="<%= ctx %>/admin/employers" class="mt-5 space-y-4">
                            <input type="hidden" name="csrf" value="<%= h(csrf) %>">
                            <input type="hidden" name="action" value="delete">
                            <input type="hidden" name="employerId" value="<%= employer.employerId() %>">
                            <label class="flex gap-2 text-sm"><input type="checkbox" required name="confirmDelete" value="yes"> I confirm permanent account deletion.</label>
                            <div class="flex justify-end gap-2"><button type="button" onclick="this.closest('dialog').close()" class="border rounded-xl px-4 py-2">Cancel</button><button class="bg-red-600 text-white rounded-xl px-4 py-2">Delete account</button></div>
                        </form>
                    </dialog>
                    <% } %>
                    <% } %>
                    <% } else if (i == 1) { %>
                    <% if (applicantNotice != null) { %>
                    <div role="status" class="mt-4 rounded-xl border border-brand-100 bg-brand-50 text-ink p-4 text-sm"><%= h(applicantNotice) %></div>
                    <% } %>
                    <form method="get" action="<%= ctx %>/admin/dashboard" class="mt-5 flex flex-wrap gap-2">
                        <input type="hidden" name="tab" value="applicants">
                        <label for="applicant-search" class="sr-only">Search applicants</label>
                        <input id="applicant-search" name="aq" value="<%= h(applicantSearch) %>" maxlength="100" placeholder="Search name, email, phone or education" class="flex-1 min-w-[180px] border border-slate-200 rounded-xl px-4 py-2.5 text-sm">
                        <button class="bg-brand-500 hover:bg-brand-600 text-white rounded-xl px-5 py-2.5 text-sm font-semibold">Search</button>
                        <a href="<%= ctx %>/admin/dashboard?tab=applicants" class="border border-slate-200 rounded-xl px-4 py-2.5 text-sm">Reset</a>
                    </form>
                    <% if (applicantError != null) { %>
                        <p role="alert" class="mt-4 text-red-700"><%= h(applicantError) %></p>
                    <% } else if (applicants == null || applicants.isEmpty()) { %>
                        <p class="mt-6 bg-slate-50 rounded-xl p-6 text-center text-slate-500">No matching applicant records.</p>
                    <% } else { %>
                    <div class="mt-5 overflow-x-auto rounded-xl border border-slate-200">
                    <table class="w-full text-left text-sm">
                        <thead class="bg-slate-50 text-slate-600"><tr>
                            <th class="p-3">ID</th><th class="p-3">Username</th><th class="p-3">Email</th><th class="p-3">Phone</th><th class="p-3">Full name</th><th class="p-3">Education</th><th class="p-3">Actions</th>
                        </tr></thead>
                        <tbody class="divide-y divide-slate-200">
                        <% for (AdminApplicant applicant : applicants) { %>
                        <tr>
                            <td class="p-3"><%= applicant.seekerId() %></td>
                            <td class="p-3 font-semibold"><%= h(applicant.username()) %></td>
                            <td class="p-3"><%= h(applicant.email()) %></td>
                            <td class="p-3"><%= h(applicant.phoneNumber()) %></td>
                            <td class="p-3"><%= h(applicant.fullname()) %></td>
                            <td class="p-3"><%= h(applicant.educationLevel()) %></td>
                            <td class="p-3 whitespace-nowrap">
                                <button type="button" class="bg-brand-50 text-brand-600 rounded-lg px-3 py-2 font-semibold" onclick="document.getElementById('edit-applicant-<%= applicant.seekerId() %>').showModal()">Edit</button>
                                <button type="button" class="bg-red-50 text-red-700 rounded-lg px-3 py-2 font-semibold" onclick="document.getElementById('delete-applicant-<%= applicant.seekerId() %>').showModal()">Delete</button>
                            </td>
                        </tr>
                        <% } %>
                        </tbody>
                    </table>
                    </div>
                    <p class="mt-3 text-xs text-slate-500"><%= applicants.size() %> matching applicant record(s)</p>
                    <% for (AdminApplicant applicant : applicants) { %>
                    <dialog id="edit-applicant-<%= applicant.seekerId() %>" class="m-auto rounded-2xl p-6 w-[92%] max-w-md max-h-[90vh] overflow-y-auto shadow-xl backdrop:bg-black/50">
                        <h3 class="text-xl font-extrabold">Edit applicant #<%= applicant.seekerId() %></h3>
                        <form method="post" action="<%= ctx %>/admin/applicants" class="mt-4 space-y-4">
                            <input type="hidden" name="csrf" value="<%= h(csrf) %>">
                            <input type="hidden" name="action" value="update">
                            <input type="hidden" name="seekerId" value="<%= applicant.seekerId() %>">
                            <label class="block text-sm font-semibold">Username<input required maxlength="50" name="username" value="<%= h(applicant.username()) %>" class="block w-full mt-1 rounded-xl border border-slate-200 p-3 font-normal"></label>
                            <label class="block text-sm font-semibold">Email<input required type="email" maxlength="100" name="email" value="<%= h(applicant.email()) %>" class="block w-full mt-1 rounded-xl border border-slate-200 p-3 font-normal"></label>
                            <label class="block text-sm font-semibold">Phone number<input type="tel" maxlength="20" name="phone" value="<%= h(applicant.phoneNumber()) %>" class="block w-full mt-1 rounded-xl border border-slate-200 p-3 font-normal"></label>
                            <label class="block text-sm font-semibold">Full name<input required maxlength="100" name="fullname" value="<%= h(applicant.fullname()) %>" class="block w-full mt-1 rounded-xl border border-slate-200 p-3 font-normal"></label>
                            <label class="block text-sm font-semibold">Education level<input maxlength="50" name="education" value="<%= h(applicant.educationLevel()) %>" class="block w-full mt-1 rounded-xl border border-slate-200 p-3 font-normal"></label>
                            <label class="block text-sm font-semibold">Work experience<textarea maxlength="10000" name="experience" rows="4" class="block w-full mt-1 rounded-xl border border-slate-200 p-3 font-normal"><%= h(applicant.workExperience()) %></textarea></label>
                            <div class="flex justify-end gap-2"><button type="button" onclick="this.closest('dialog').close()" class="border rounded-xl px-4 py-2">Cancel</button><button class="bg-brand-500 text-white rounded-xl px-4 py-2">Save changes</button></div>
                        </form>
                    </dialog>
                    <dialog id="delete-applicant-<%= applicant.seekerId() %>" class="m-auto rounded-2xl p-6 w-[92%] max-w-md max-h-[90vh] overflow-y-auto shadow-xl backdrop:bg-black/50">
                        <h3 class="text-xl font-extrabold text-red-700">Delete applicant?</h3>
                        <p class="mt-3 text-sm">Permanently delete <strong><%= h(applicant.username()) %></strong>'s account? Applicants with submitted applications or saved jobs cannot be deleted here.</p>
                        <form method="post" action="<%= ctx %>/admin/applicants" class="mt-5 space-y-4">
                            <input type="hidden" name="csrf" value="<%= h(csrf) %>">
                            <input type="hidden" name="action" value="delete">
                            <input type="hidden" name="seekerId" value="<%= applicant.seekerId() %>">
                            <label class="flex gap-2 text-sm"><input type="checkbox" required name="confirmDelete" value="yes"> I confirm permanent account deletion.</label>
                            <div class="flex justify-end gap-2"><button type="button" onclick="this.closest('dialog').close()" class="border rounded-xl px-4 py-2">Cancel</button><button class="bg-red-600 text-white rounded-xl px-4 py-2">Delete account</button></div>
                        </form>
                    </dialog>
                    <% } %>
                    <% } %>
                    <% } else if (i == 2) { %>
                    <% if (jobNotice != null) { %>
                    <div role="status" class="mt-4 rounded-xl border border-brand-100 bg-brand-50 text-ink p-4 text-sm"><%= h(jobNotice) %></div>
                    <% } %>
                    <form method="get" action="<%= ctx %>/admin/dashboard" class="mt-5 flex flex-wrap gap-2">
                        <input type="hidden" name="tab" value="jobs">
                        <label for="job-search" class="sr-only">Search jobs</label>
                        <input id="job-search" name="jq" value="<%= h(jobSearch) %>" maxlength="100" placeholder="Search title, description, employer, company or type" class="flex-1 min-w-[180px] border border-slate-200 rounded-xl px-4 py-2.5 text-sm">
                        <button class="bg-brand-500 hover:bg-brand-600 text-white rounded-xl px-5 py-2.5 text-sm font-semibold">Search</button>
                        <a href="<%= ctx %>/admin/dashboard?tab=jobs" class="border border-slate-200 rounded-xl px-4 py-2.5 text-sm">Reset</a>
                    </form>
                    <% if (jobError != null) { %>
                        <p role="alert" class="mt-4 text-red-700"><%= h(jobError) %></p>
                    <% } else if (jobs == null || jobs.isEmpty()) { %>
                        <p class="mt-6 bg-slate-50 rounded-xl p-6 text-center text-slate-500">No matching job records.</p>
                    <% } else { %>
                    <div class="mt-5 overflow-x-auto rounded-xl border border-slate-200">
                    <table class="w-full text-left text-sm">
                        <thead class="bg-slate-50 text-slate-600"><tr><th class="p-3">ID</th><th class="p-3">Title</th><th class="p-3">Employer</th><th class="p-3">Company</th><th class="p-3">Salary</th><th class="p-3">Type</th><th class="p-3">Actions</th></tr></thead>
                        <tbody class="divide-y divide-slate-200">
                        <% for (AdminJob job : jobs) { %>
                        <tr>
                            <td class="p-3"><%= job.jobId() %></td>
                            <td class="p-3 font-semibold"><%= h(job.title()) %></td>
                            <td class="p-3"><%= h(job.employerName()) %></td>
                            <td class="p-3"><%= h(job.companyName() == null ? "Not assigned" : job.companyName()) %></td>
                            <td class="p-3 whitespace-nowrap"><%= job.salary() == null ? "Not specified" : "RM " + h(job.salary().toPlainString()) %></td>
                            <td class="p-3"><%= h(job.type().replace('_', ' ')) %></td>
                            <td class="p-3 whitespace-nowrap">
                                <button type="button" class="border border-slate-200 rounded-lg px-3 py-2" onclick="document.getElementById('view-job-<%= job.jobId() %>').showModal()">View</button>
                                <button type="button" class="bg-brand-50 text-brand-600 rounded-lg px-3 py-2 font-semibold" onclick="document.getElementById('edit-job-<%= job.jobId() %>').showModal()">Edit</button>
                                <button type="button" class="bg-red-50 text-red-700 rounded-lg px-3 py-2 font-semibold" onclick="document.getElementById('delete-job-<%= job.jobId() %>').showModal()">Delete</button>
                            </td>
                        </tr>
                        <% } %>
                        </tbody>
                    </table></div>
                    <p class="mt-3 text-xs text-slate-500"><%= jobs.size() %> matching job record(s)</p>
                    <% for (AdminJob job : jobs) { %>
                    <dialog id="view-job-<%= job.jobId() %>" class="m-auto rounded-2xl p-6 w-[92%] max-w-lg max-h-[90vh] overflow-y-auto shadow-xl backdrop:bg-black/50">
                        <h3 class="text-xl font-extrabold"><%= h(job.title()) %></h3>
                        <p class="mt-2 text-sm text-slate-500"><%= h(job.employerName()) %> | <%= h(job.companyName() == null ? "Not assigned" : job.companyName()) %></p>
                        <p class="mt-4 text-sm font-semibold">Job description</p>
                        <p class="mt-2 whitespace-pre-wrap break-words text-sm"><%= h(job.description()) %></p>
                        <button type="button" onclick="this.closest('dialog').close()" class="mt-5 border rounded-xl px-4 py-2">Close</button>
                    </dialog>
                    <dialog id="edit-job-<%= job.jobId() %>" class="m-auto rounded-2xl p-6 w-[92%] max-w-lg max-h-[90vh] overflow-y-auto shadow-xl backdrop:bg-black/50">
                        <h3 class="text-xl font-extrabold">Edit job #<%= job.jobId() %></h3>
                        <p class="mt-2 text-sm text-slate-500">Employer: <%= h(job.employerName()) %> (read-only)</p>
                        <form method="post" action="<%= ctx %>/admin/jobs" class="mt-4 space-y-4">
                            <input type="hidden" name="csrf" value="<%= h(csrf) %>">
                            <input type="hidden" name="action" value="update">
                            <input type="hidden" name="jobId" value="<%= job.jobId() %>">
                            <label class="block text-sm font-semibold">Job title<input required maxlength="150" name="title" value="<%= h(job.title()) %>" class="block w-full mt-1 rounded-xl border border-slate-200 p-3 font-normal"></label>
                            <label class="block text-sm font-semibold">Description<textarea required maxlength="10000" name="description" rows="5" class="block w-full mt-1 rounded-xl border border-slate-200 p-3 font-normal"><%= h(job.description()) %></textarea></label>
                            <label class="block text-sm font-semibold">Salary (RM, optional)<input type="number" min="0" max="99999999.99" step="0.01" name="salary" value="<%= job.salary() == null ? "" : h(job.salary().toPlainString()) %>" class="block w-full mt-1 rounded-xl border border-slate-200 p-3 font-normal"></label>
                            <label class="block text-sm font-semibold">Employment type<select required name="type" class="block w-full mt-1 rounded-xl border border-slate-200 p-3 font-normal">
                            <% for (String jobType : jobTypes) { %><option value="<%= jobType %>" <%= jobType.equals(job.type()) ? "selected" : "" %>><%= jobType.replace('_', ' ') %></option><% } %>
                            </select></label>
                            <div class="flex justify-end gap-2"><button type="button" onclick="this.closest('dialog').close()" class="border rounded-xl px-4 py-2">Cancel</button><button class="bg-brand-500 text-white rounded-xl px-4 py-2">Save changes</button></div>
                        </form>
                    </dialog>
                    <dialog id="delete-job-<%= job.jobId() %>" class="m-auto rounded-2xl p-6 w-[92%] max-w-md shadow-xl backdrop:bg-black/50">
                        <h3 class="text-xl font-extrabold text-red-700">Delete job vacancy?</h3>
                        <p class="mt-3 text-sm">Permanently delete <strong><%= h(job.title()) %></strong>? Jobs with applications or saved-job records cannot be deleted here.</p>
                        <form method="post" action="<%= ctx %>/admin/jobs" class="mt-5 space-y-4">
                            <input type="hidden" name="csrf" value="<%= h(csrf) %>">
                            <input type="hidden" name="action" value="delete">
                            <input type="hidden" name="jobId" value="<%= job.jobId() %>">
                            <label class="flex gap-2 text-sm"><input type="checkbox" required name="confirmDelete" value="yes"> I confirm permanent job deletion.</label>
                            <div class="flex justify-end gap-2"><button type="button" onclick="this.closest('dialog').close()" class="border rounded-xl px-4 py-2">Cancel</button><button class="bg-red-600 text-white rounded-xl px-4 py-2">Delete job</button></div>
                        </form>
                    </dialog>
                    <% } %>
                    <% } %>
                    <% } else { %>
                    <% if (companyNotice != null) { %>
                    <div role="status" class="mt-4 rounded-xl border border-brand-100 bg-brand-50 text-ink p-4 text-sm"><%= h(companyNotice) %></div>
                    <% } %>
                    <form method="get" action="<%= ctx %>/admin/dashboard" class="mt-5 flex flex-wrap gap-2">
                        <input type="hidden" name="tab" value="companies">
                        <input aria-label="Search companies" name="cq" maxlength="100" value="<%= h(companySearch) %>" placeholder="Search name, address or website..." class="flex-1 min-w-[180px] border border-slate-200 rounded-xl px-4 py-2.5 text-sm">
                        <button class="bg-brand-500 hover:bg-brand-600 text-white rounded-xl px-5 py-2.5 text-sm font-semibold">Search</button>
                        <a href="<%= ctx %>/admin/dashboard?tab=companies" class="border border-slate-200 rounded-xl px-4 py-2.5 text-sm">Reset</a>
                    </form>
                    <% if (companyError != null) { %>
                    <p role="alert" class="mt-4 text-red-700"><%= h(companyError) %></p>
                    <% } else if (companies == null || companies.isEmpty()) { %>
                    <p class="mt-6 bg-slate-50 rounded-xl p-6 text-center text-slate-500">No matching company records.</p>
                    <% } else { %>
                    <div class="mt-5 overflow-x-auto rounded-xl border border-slate-200">
                    <table class="w-full text-left text-sm">
                    <thead class="bg-slate-50 text-slate-600"><tr><th class="p-3">ID</th><th class="p-3">Company</th><th class="p-3">Address</th><th class="p-3">Website</th><th class="p-3">Employers</th><th class="p-3">Jobs</th><th class="p-3">Actions</th></tr></thead>
                    <tbody class="divide-y divide-slate-200">
                    <% for (AdminCompany c : companies) { %>
                    <tr><td class="p-3"><%= c.companyId() %></td><td class="p-3 font-semibold break-words"><%= h(c.companyName()) %></td><td class="p-3 break-words"><%= h(c.companyAddress()==null?"Not specified":c.companyAddress()) %></td><td class="p-3 break-all"><%= h(c.website()==null?"Not specified":c.website()) %></td><td class="p-3"><%= c.employerCount() %></td><td class="p-3"><%= c.jobCount() %></td>
                    <td class="p-3 whitespace-nowrap">
                    <button type="button" class="border border-slate-200 rounded-lg px-3 py-2" onclick="document.getElementById('view-company-<%= c.companyId() %>').showModal()">View</button>
                    <button type="button" class="bg-brand-50 text-brand-600 rounded-lg px-3 py-2 font-semibold" onclick="document.getElementById('edit-company-<%= c.companyId() %>').showModal()">Edit</button>
                    <button type="button" class="bg-red-50 text-red-700 rounded-lg px-3 py-2 font-semibold" onclick="document.getElementById('delete-company-<%= c.companyId() %>').showModal()">Delete</button>
                    </td></tr>
                    <% } %>
                    </tbody></table></div>
                    <p class="mt-3 text-xs text-slate-500"><%= companies.size() %> matching company record(s)</p>
                    <% for (AdminCompany c : companies) { %>
                    <dialog id="view-company-<%= c.companyId() %>" class="m-auto rounded-2xl p-6 w-[92%] max-w-lg max-h-[90vh] overflow-y-auto shadow-xl backdrop:bg-black/50">
                    <h3 class="text-xl font-extrabold break-words"><%= h(c.companyName()) %></h3>
                    <dl class="mt-4 space-y-3 text-sm"><dt class="font-semibold">Address</dt><dd class="whitespace-pre-wrap break-words"><%= h(c.companyAddress()==null?"Not specified":c.companyAddress()) %></dd><dt class="font-semibold">Website</dt><dd class="break-all"><%= h(c.website()==null?"Not specified":c.website()) %></dd><dt class="font-semibold">Associated employers</dt><dd><%= c.employerCount() %></dd><dt class="font-semibold">Published jobs</dt><dd><%= c.jobCount() %></dd></dl>
                    <button type="button" onclick="this.closest('dialog').close()" class="mt-5 border rounded-xl px-4 py-2">Close</button></dialog>
                    <dialog id="edit-company-<%= c.companyId() %>" class="m-auto rounded-2xl p-6 w-[92%] max-w-lg max-h-[90vh] overflow-y-auto shadow-xl backdrop:bg-black/50">
                    <h3 class="text-xl font-extrabold">Edit company #<%= c.companyId() %></h3>
                    <form method="post" action="<%= ctx %>/admin/companies" class="mt-4 space-y-4">
                    <input type="hidden" name="csrf" value="<%= h(csrf) %>"><input type="hidden" name="action" value="update"><input type="hidden" name="companyId" value="<%= c.companyId() %>">
                    <label class="block text-sm font-semibold">Company name<input required maxlength="100" name="companyName" value="<%= h(c.companyName()) %>" class="block w-full mt-1 rounded-xl border border-slate-200 p-3 font-normal"></label>
                    <label class="block text-sm font-semibold">Address (optional)<textarea maxlength="255" name="companyAddress" rows="3" class="block w-full mt-1 rounded-xl border border-slate-200 p-3 font-normal"><%= h(c.companyAddress()) %></textarea></label>
                    <label class="block text-sm font-semibold">Website (optional)<input maxlength="255" name="website" placeholder="https://example.com" value="<%= h(c.website()) %>" class="block w-full mt-1 rounded-xl border border-slate-200 p-3 font-normal"></label>
                    <div class="flex justify-end gap-2"><button type="button" onclick="this.closest('dialog').close()" class="border rounded-xl px-4 py-2">Cancel</button><button class="bg-brand-500 text-white rounded-xl px-4 py-2">Save changes</button></div></form></dialog>
                    <dialog id="delete-company-<%= c.companyId() %>" class="m-auto rounded-2xl p-6 w-[92%] max-w-md shadow-xl backdrop:bg-black/50">
                    <h3 class="text-xl font-extrabold text-red-700">Delete company?</h3><p class="mt-3 text-sm break-words">Permanently delete <strong><%= h(c.companyName()) %></strong>? Companies with associated employers cannot be deleted.</p>
                    <% if (c.employerCount()>0) { %>
                    <p class="mt-4 text-sm text-red-700">Deletion blocked: <%= c.employerCount() %> associated employer(s).</p><button type="button" onclick="this.closest('dialog').close()" class="mt-5 border rounded-xl px-4 py-2">Close</button>
                    <% } else { %>
                    <form method="post" action="<%= ctx %>/admin/companies" class="mt-5 space-y-4"><input type="hidden" name="csrf" value="<%= h(csrf) %>"><input type="hidden" name="action" value="delete"><input type="hidden" name="companyId" value="<%= c.companyId() %>">
                    <label class="flex gap-2 text-sm"><input type="checkbox" required name="confirmDelete" value="yes"> I confirm permanent company deletion.</label>
                    <div class="flex justify-end gap-2"><button type="button" onclick="this.closest('dialog').close()" class="border rounded-xl px-4 py-2">Cancel</button><button class="bg-red-600 text-white rounded-xl px-4 py-2">Delete company</button></div></form>
                    <% } %></dialog>
                    <% } %>
                    <% } %>
                    <% } %>
                </div>
                <% } %>
            </section>
        </div>
    </main>
    <footer class="bg-ink text-slate-400">
        <div class="max-w-6xl mx-auto px-4 py-6 flex flex-wrap items-center justify-between gap-3 text-sm">
            <a href="<%= ctx %>/homepage.jsp" class="flex items-center gap-2 text-white font-extrabold"><span class="w-8 h-8 rounded-lg bg-brand-500 grid place-items-center">J</span>JobBoard</a>
            <p>CSC584 Job Board Application | Administrator Portal</p>
        </div>
    </footer>
    <script>
        function openTab(tabName) {
            document.querySelectorAll('.tab-button').forEach(function (button) {
                const active = button.dataset.tab === tabName;
                button.classList.toggle('active', active);
                button.setAttribute('aria-selected', String(active));
                button.tabIndex = active ? 0 : -1;
            });
            document.querySelectorAll('.tab-content').forEach(function (panel) {
                panel.hidden = panel.id !== tabName;
            });
        }
        const tabs = Array.from(document.querySelectorAll('.tab-button'));
        tabs.forEach(function (button, index) {
            button.addEventListener('keydown', function (event) {
                let next;
                if (event.key === 'ArrowRight') next = (index + 1) % tabs.length;
                else if (event.key === 'ArrowLeft') next = (index + tabs.length - 1) % tabs.length;
                else if (event.key === 'Home') next = 0;
                else if (event.key === 'End') next = tabs.length - 1;
                else return;
                event.preventDefault();
                openTab(tabs[next].dataset.tab);
                tabs[next].focus();
            });
        });
    </script>
</body>
</html>


