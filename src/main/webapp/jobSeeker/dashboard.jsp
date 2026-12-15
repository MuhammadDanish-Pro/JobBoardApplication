<%--
    Document   : dashboard (job seeker)
    Place at   : webapp/jobSeeker/dashboard.jsp
--%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.*, java.math.BigDecimal, java.text.SimpleDateFormat"%>
<%@page import="com.mycompany.jobboardapplication.model.User"%>
<%@page import="com.mycompany.jobboardapplication.dao.SeekerDAO"%>
<%!
    String esc(String s) {
        if (s == null) return "";
        return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\"", "&quot;");
    }
    String val(Object o) { return o == null ? "" : String.valueOf(o); }
    String typeLabel(String t) {
        if (t == null) return "";
        switch (t) {
            case "FULL_TIME": return "Full time";
            case "PART_TIME": return "Part time";
            case "CONTRACT": return "Contract";
            case "INTERNSHIP": return "Internship";
            case "FREELANCE": return "Freelance";
            default: return t;
        }
    }
    String salaryText(BigDecimal s) {
        return s == null ? "Salary not disclosed" : "RM " + String.format("%,.2f", s) + " / month";
    }
    String badge(String status) {
        switch (status) {
            case "ACCEPTED": return "bg-emerald-50 text-emerald-700";
            case "REJECTED": return "bg-red-50 text-red-600";
            case "REVIEWED": return "bg-sky-50 text-sky-700";
            default: return "bg-amber-50 text-amber-700";
        }
    }
    String statusNote(String status) {
        switch (status) {
            case "ACCEPTED": return "Good news! The employer accepted your application.";
            case "REJECTED": return "The employer did not choose your application this time.";
            case "REVIEWED": return "The employer has looked at your application.";
            default: return "Waiting for the employer to respond.";
        }
    }
    String cap(String s) { return s.charAt(0) + s.substring(1).toLowerCase(); }
%>
<%
    User loggedInUser = (User) session.getAttribute("loggedInUser");
    if (loggedInUser == null) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }
    if (!"JOB_SEEKER".equalsIgnoreCase(loggedInUser.getUserType())) {
        response.sendError(403, "Job seekers only.");
        return;
    }

    String ctx = request.getContextPath();
    int uid = loggedInUser.getUserId();

    Map<String, Object> profile = null;
    List<Map<String, Object>> apps = new ArrayList<>();
    List<Map<String, Object>> savedJobs = new ArrayList<>();
    String dbError = null;
    try {
        SeekerDAO dao = new SeekerDAO();
        profile = dao.getProfile(uid);
        apps = dao.getApplications(uid);
        savedJobs = dao.getSavedJobs(uid);
    } catch (Exception e) {
        dbError = e.getMessage();
    }

    String username = loggedInUser.getUsername();
    String fullname = profile == null ? "" : val(profile.get("fullname"));
    String displayName = fullname.isEmpty() ? (username == null ? "User" : username) : fullname;
    String initial = displayName.isEmpty() ? "?" : displayName.substring(0, 1).toUpperCase();
    String email = profile == null ? val(loggedInUser.getEmail()) : val(profile.get("email"));
    String phone = profile == null ? "" : val(profile.get("phone"));
    String education = profile == null ? "" : val(profile.get("educationLevel"));
    String experience = profile == null ? "" : val(profile.get("workExperience"));
    boolean hasResume = profile != null && !val(profile.get("resume")).trim().isEmpty();

    Set<Integer> appliedJobIds = new HashSet<>();
    int pending = 0, accepted = 0;
    for (Map<String, Object> a : apps) {
        appliedJobIds.add((Integer) a.get("jobId"));
        String st = (String) a.get("status");
        if ("PENDING".equals(st)) pending++;
        if ("ACCEPTED".equals(st)) accepted++;
    }

    String tab = request.getParameter("tab");
    if (!"profile".equals(tab) && !"saved".equals(tab)) tab = "applications";

    String msg = request.getParameter("msg");
    String msgText = null;
    boolean msgBad = false;
    if ("saved".equals(msg)) msgText = "Your profile was saved.";
    else if ("invalid".equals(msg)) { msgText = "Please check your details. Your name is required."; msgBad = true; }
    else if ("error".equals(msg)) { msgText = "Something went wrong. Please try again."; msgBad = true; }

    SimpleDateFormat fmt = new SimpleDateFormat("d MMM yyyy, h:mm a");
    SimpleDateFormat dayFmt = new SimpleDateFormat("d MMM yyyy");
%>
<!DOCTYPE html>
<html lang="en">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>My Dashboard - JobBoard</title>
        <script src="https://cdn.tailwindcss.com"></script>
        <link rel="preconnect" href="https://fonts.googleapis.com">
        <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
        <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet">
        <style>
            body { font-family: 'Inter', system-ui, sans-serif; }
            @keyframes fadeUp { from { opacity: 0; transform: translateY(12px); } to { opacity: 1; transform: translateY(0); } }
            @keyframes ring { 0% { box-shadow: 0 0 0 0 rgba(16,185,129,.5); } 100% { box-shadow: 0 0 0 8px rgba(16,185,129,0); } }
            @keyframes toastin { from { opacity: 0; transform: translate(-50%, 16px); } to { opacity: 1; transform: translate(-50%, 0); } }
            .fade-up { animation: fadeUp .5s ease both; }
            .d1 { animation-delay: .05s; } .d2 { animation-delay: .1s; } .d3 { animation-delay: .15s; } .d4 { animation-delay: .2s; }
            .live-dot { animation: ring 1.8s ease-out infinite; }
            .toast { animation: toastin .3s ease both; }
            .bar { transition: width .8s cubic-bezier(.2,.8,.2,1); }
            .clamp-2 { display: -webkit-box; -webkit-line-clamp: 2; -webkit-box-orient: vertical; overflow: hidden; }
            .field { width: 100%; padding: .65rem .85rem; font-size: .875rem; background: #f8fafc; border: 1px solid #e2e8f0; border-radius: .75rem; outline: none; transition: border-color .15s, background .15s, box-shadow .15s; }
            .field:focus { background: #fff; border-color: #818cf8; box-shadow: 0 0 0 3px rgba(99,102,241,.12); }
            .field[readonly] { color: #64748b; cursor: not-allowed; }
            details > summary { cursor: pointer; list-style: none; }
            details > summary::-webkit-details-marker { display: none; }
            details[open] > summary .chev { transform: rotate(180deg); }
            .chev { transition: transform .2s; }
            .tab-btn.active { background: #eef2ff; color: #4f46e5; }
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
                    <button type="button" data-tab="profile" class="tab-btn w-full flex items-center gap-3 px-3 py-2.5 rounded-xl text-slate-500 hover:bg-slate-50 hover:text-slate-900 transition text-left">
                        <svg class="w-4 h-4" fill="none" stroke="currentColor" stroke-width="2" viewBox="0 0 24 24"><circle cx="12" cy="8" r="4"/><path stroke-linecap="round" d="M4 21c0-4 4-6 8-6s8 2 8 6"/></svg>
                        My Profile
                    </button>
                    <button type="button" data-tab="applications" class="tab-btn w-full flex items-center gap-3 px-3 py-2.5 rounded-xl text-slate-500 hover:bg-slate-50 hover:text-slate-900 transition text-left">
                        <svg class="w-4 h-4" fill="none" stroke="currentColor" stroke-width="2" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" d="M7 3h7l5 5v13H7zM14 3v5h5"/></svg>
                        My Applications
                    </button>
                    <button type="button" data-tab="saved" class="tab-btn w-full flex items-center gap-3 px-3 py-2.5 rounded-xl text-slate-500 hover:bg-slate-50 hover:text-slate-900 transition text-left">
                        <svg class="w-4 h-4" fill="none" stroke="currentColor" stroke-width="2" viewBox="0 0 24 24"><path stroke-linejoin="round" d="M6 4h12v17l-6-4-6 4z"/></svg>
                        Saved Jobs
                    </button>
                </nav>

                <div class="mt-auto pt-6 border-t border-slate-100 flex items-center gap-3">
                    <div class="w-9 h-9 rounded-full bg-indigo-100 text-indigo-600 flex items-center justify-center font-semibold text-sm"><%= esc(initial) %></div>
                    <div class="flex-1 min-w-0">
                        <div class="text-sm font-medium truncate"><%= esc(displayName) %></div>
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
                        <a href="<%= ctx %>/homepage.jsp" class="inline-flex items-center gap-2 px-4 py-2 rounded-xl bg-white border border-slate-200 hover:border-indigo-300 hover:text-indigo-600 text-sm font-medium transition">
                            <svg class="w-4 h-4" fill="none" stroke="currentColor" stroke-width="2" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" d="M3 11l9-8 9 8M5 10v10h5v-6h4v6h5V10"/></svg>
                            Back to homepage
                        </a>
                    </div>
                    <nav class="md:hidden flex gap-2 overflow-x-auto px-6 pb-3 text-sm font-medium whitespace-nowrap">
                        <button type="button" data-tab="profile" class="tab-btn px-3 py-1.5 rounded-lg text-slate-500">My Profile</button>
                        <button type="button" data-tab="applications" class="tab-btn px-3 py-1.5 rounded-lg text-slate-500">My Applications</button>
                        <button type="button" data-tab="saved" class="tab-btn px-3 py-1.5 rounded-lg text-slate-500">Saved Jobs</button>
                        <a href="<%= ctx %>/LogoutServlet" class="px-3 py-1.5 rounded-lg text-red-500">Log out</a>
                    </nav>
                </header>

                <!-- Main -->
                <main class="flex-1 w-full px-6 lg:px-10 py-8">
                    <div class="fade-up mb-8">
                        <h1 class="text-2xl font-bold tracking-tight"><span id="greet">Hi</span>, <%= esc(displayName) %></h1>
                        <p class="text-sm text-slate-500 mt-1">Keep track of your applications, saved jobs and profile.</p>
                    </div>

                    <% if (dbError != null) { %>
                        <div class="mb-6 p-4 rounded-xl bg-red-50 text-red-700 text-sm">Database error: <%= esc(dbError) %></div>
                    <% } %>
                    <% if (msgText != null) { %>
                        <div class="mb-6 p-4 rounded-xl text-sm <%= msgBad ? "bg-red-50 text-red-700" : "bg-emerald-50 text-emerald-700" %>"><%= msgText %></div>
                    <% } %>

                    <!-- Stat cards -->
                    <div class="grid grid-cols-2 xl:grid-cols-4 gap-4 mb-8">
                        <button type="button" data-tab="applications" class="tab-link fade-up d1 text-left bg-white rounded-2xl p-5 border border-slate-100 hover:border-indigo-200 hover:shadow-lg hover:-translate-y-0.5 transition">
                            <div class="flex items-center justify-between">
                                <span class="text-xs font-medium text-slate-500">Applications</span>
                                <span class="w-8 h-8 rounded-lg bg-indigo-50 text-indigo-600 grid place-items-center">
                                    <svg class="w-4 h-4" fill="none" stroke="currentColor" stroke-width="2" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" d="M7 3h7l5 5v13H7zM14 3v5h5"/></svg>
                                </span>
                            </div>
                            <div class="mt-3 text-3xl font-bold tracking-tight"><span class="count" data-to="<%= apps.size() %>">0</span></div>
                        </button>
                        <button type="button" data-tab="saved" class="tab-link fade-up d2 text-left bg-white rounded-2xl p-5 border border-slate-100 hover:border-emerald-200 hover:shadow-lg hover:-translate-y-0.5 transition">
                            <div class="flex items-center justify-between">
                                <span class="text-xs font-medium text-slate-500">Saved Jobs</span>
                                <span class="w-8 h-8 rounded-lg bg-emerald-50 text-emerald-600 grid place-items-center">
                                    <svg class="w-4 h-4" fill="none" stroke="currentColor" stroke-width="2" viewBox="0 0 24 24"><path stroke-linejoin="round" d="M6 4h12v17l-6-4-6 4z"/></svg>
                                </span>
                            </div>
                            <div class="mt-3 text-3xl font-bold tracking-tight"><span id="savedStat"><%= savedJobs.size() %></span></div>
                        </button>
                        <button type="button" data-tab="applications" data-filter="PENDING" class="tab-link fade-up d3 text-left bg-white rounded-2xl p-5 border border-slate-100 hover:border-amber-200 hover:shadow-lg hover:-translate-y-0.5 transition">
                            <div class="flex items-center justify-between">
                                <span class="text-xs font-medium text-slate-500">Pending</span>
                                <span class="w-8 h-8 rounded-lg bg-amber-50 text-amber-600 grid place-items-center">
                                    <svg class="w-4 h-4" fill="none" stroke="currentColor" stroke-width="2" viewBox="0 0 24 24"><circle cx="12" cy="12" r="9"/><path stroke-linecap="round" d="M12 7v5l3 2"/></svg>
                                </span>
                            </div>
                            <div class="mt-3 text-3xl font-bold tracking-tight"><span class="count" data-to="<%= pending %>">0</span></div>
                        </button>
                        <button type="button" data-tab="applications" data-filter="ACCEPTED" class="tab-link fade-up d4 text-left bg-white rounded-2xl p-5 border border-slate-100 hover:border-sky-200 hover:shadow-lg hover:-translate-y-0.5 transition">
                            <div class="flex items-center justify-between">
                                <span class="text-xs font-medium text-slate-500">Accepted</span>
                                <span class="w-8 h-8 rounded-lg bg-sky-50 text-sky-600 grid place-items-center">
                                    <svg class="w-4 h-4" fill="none" stroke="currentColor" stroke-width="2" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" d="M5 13l4 4L19 7"/></svg>
                                </span>
                            </div>
                            <div class="mt-3 text-3xl font-bold tracking-tight"><span class="count" data-to="<%= accepted %>">0</span></div>
                        </button>
                    </div>

                    <!-- ============ APPLICATIONS ============ -->
                    <section id="panel-applications" class="panel hidden">
                        <div class="mb-6 flex flex-wrap items-center gap-3">
                            <div id="statusChips" class="flex flex-wrap gap-2 text-sm font-medium">
                                <button type="button" data-status="" class="chip px-4 py-2 rounded-xl border transition">All</button>
                                <button type="button" data-status="PENDING" class="chip px-4 py-2 rounded-xl border transition">Pending</button>
                                <button type="button" data-status="REVIEWED" class="chip px-4 py-2 rounded-xl border transition">Reviewed</button>
                                <button type="button" data-status="ACCEPTED" class="chip px-4 py-2 rounded-xl border transition">Accepted</button>
                                <button type="button" data-status="REJECTED" class="chip px-4 py-2 rounded-xl border transition">Rejected</button>
                            </div>
                            <% if (!apps.isEmpty()) { %>
                            <label class="relative block ml-auto">
                                <svg class="w-4 h-4 text-slate-400 absolute left-3 top-1/2 -translate-y-1/2" fill="none" stroke="currentColor" stroke-width="2" viewBox="0 0 24 24"><circle cx="11" cy="11" r="7"/><path stroke-linecap="round" d="M21 21l-4-4"/></svg>
                                <input id="appSearch" type="text" placeholder="Search by job or company" class="w-full sm:w-64 pl-9 pr-3 py-2.5 text-sm bg-white border border-slate-200 rounded-xl outline-none focus:border-indigo-400 transition" aria-label="Search applications">
                            </label>
                            <% } %>
                        </div>

                        <% if (apps.isEmpty()) { %>
                            <div class="bg-white rounded-2xl border border-dashed border-slate-300 py-16 text-center">
                                <p class="font-semibold">You have not applied to any job yet</p>
                                <p class="text-sm text-slate-500 mt-1">Find a job you like and apply. You can follow the result here.</p>
                                <a href="<%= ctx %>/homepage.jsp#jobs" class="inline-block mt-4 px-5 py-2.5 rounded-xl bg-indigo-600 hover:bg-indigo-700 text-white text-sm font-medium transition">Browse jobs</a>
                            </div>
                        <% } %>

                        <div id="appList" class="grid xl:grid-cols-2 gap-4 items-start">
                        <% for (Map<String, Object> a : apps) {
                               String status = (String) a.get("status");
                               String company = val(a.get("company")).isEmpty() ? "Independent employer" : val(a.get("company"));
                               java.sql.Timestamp when = (java.sql.Timestamp) a.get("appliedDate");
                               String cover = val(a.get("coverLetter"));
                               boolean reviewedDone = !"PENDING".equals(status);
                               String decisionDot = "ACCEPTED".equals(status) ? "bg-emerald-500" : "REJECTED".equals(status) ? "bg-red-400" : "bg-slate-200";
                               String decisionLabel = "ACCEPTED".equals(status) ? "Accepted" : "REJECTED".equals(status) ? "Rejected" : "Decision";
                        %>
                            <article class="app-card bg-white rounded-2xl border border-slate-100 hover:border-indigo-200 hover:shadow-lg transition p-6"
                                     data-status="<%= status %>"
                                     data-search="<%= esc(val(a.get("title"))).toLowerCase() %> <%= esc(company).toLowerCase() %>">
                                <div class="flex items-start justify-between gap-4">
                                    <div class="flex items-center gap-3 min-w-0">
                                        <span class="w-11 h-11 rounded-xl bg-indigo-600 text-white grid place-items-center font-bold shrink-0"><%= esc(company.substring(0, 1).toUpperCase()) %></span>
                                        <div class="min-w-0">
                                            <h2 class="font-semibold truncate"><%= esc(val(a.get("title"))) %></h2>
                                            <p class="text-sm text-slate-500 truncate"><%= esc(company) %></p>
                                        </div>
                                    </div>
                                    <span class="px-2.5 py-1 rounded-full text-xs font-medium shrink-0 <%= badge(status) %>"><%= cap(status) %></span>
                                </div>

                                <div class="mt-4 flex flex-wrap gap-x-5 gap-y-1 text-sm text-slate-500">
                                    <span><%= esc(typeLabel(val(a.get("type")))) %></span>
                                    <span><%= esc(salaryText((BigDecimal) a.get("salary"))) %></span>
                                    <% if (when != null) { %><span>Applied <%= esc(fmt.format(when)) %></span><% } %>
                                </div>

                                <!-- progress -->
                                <div class="mt-5 flex items-center gap-2 text-xs text-slate-500">
                                    <span class="w-2.5 h-2.5 rounded-full bg-indigo-600"></span><span>Submitted</span>
                                    <span class="flex-1 h-px <%= reviewedDone ? "bg-indigo-300" : "bg-slate-200" %>"></span>
                                    <span class="w-2.5 h-2.5 rounded-full <%= reviewedDone ? "bg-indigo-600" : "bg-slate-200" %>"></span><span>Reviewed</span>
                                    <span class="flex-1 h-px <%= "PENDING".equals(status) || "REVIEWED".equals(status) ? "bg-slate-200" : "bg-indigo-300" %>"></span>
                                    <span class="w-2.5 h-2.5 rounded-full <%= decisionDot %>"></span><span class="<%= "ACCEPTED".equals(status) ? "text-emerald-600 font-semibold" : "REJECTED".equals(status) ? "text-red-500 font-semibold" : "" %>"><%= decisionLabel %></span>
                                </div>
                                <p class="mt-3 text-sm <%= "ACCEPTED".equals(status) ? "text-emerald-700" : "text-slate-600" %>"><%= statusNote(status) %></p>

                                <% if (!cover.isEmpty()) { %>
                                <details class="mt-4 bg-slate-50 rounded-xl px-4 py-3">
                                    <summary class="flex items-center justify-between text-sm font-medium">
                                        My cover letter
                                        <svg class="chev w-4 h-4 text-slate-400" fill="none" stroke="currentColor" stroke-width="2" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" d="M6 9l6 6 6-6"/></svg>
                                    </summary>
                                    <p class="mt-2 text-sm text-slate-600 whitespace-pre-line"><%= esc(cover) %></p>
                                </details>
                                <% } %>
                            </article>
                        <% } %>
                        </div>

                        <div id="appNoMatch" class="hidden bg-white rounded-2xl border border-dashed border-slate-300 py-14 text-center text-sm text-slate-500">No applications match your filters.</div>
                        <div id="appPagerBar" class="hidden mt-6 flex flex-col sm:flex-row items-center justify-between gap-3">
                            <p id="appInfo" class="text-xs text-slate-500"></p>
                            <nav id="appPager" class="flex flex-wrap items-center gap-1.5" aria-label="Application pages"></nav>
                        </div>
                    </section>

                    <!-- ============ SAVED JOBS ============ -->
                    <section id="panel-saved" class="panel hidden">
                        <% if (!savedJobs.isEmpty()) { %>
                        <div class="mb-6 flex">
                            <label class="relative block ml-auto">
                                <svg class="w-4 h-4 text-slate-400 absolute left-3 top-1/2 -translate-y-1/2" fill="none" stroke="currentColor" stroke-width="2" viewBox="0 0 24 24"><circle cx="11" cy="11" r="7"/><path stroke-linecap="round" d="M21 21l-4-4"/></svg>
                                <input id="savedSearch" type="text" placeholder="Search by job or company" class="w-full sm:w-64 pl-9 pr-3 py-2.5 text-sm bg-white border border-slate-200 rounded-xl outline-none focus:border-indigo-400 transition" aria-label="Search saved jobs">
                            </label>
                        </div>
                        <% } %>

                        <div id="savedEmpty" class="<%= savedJobs.isEmpty() ? "" : "hidden " %>bg-white rounded-2xl border border-dashed border-slate-300 py-16 text-center">
                            <p class="font-semibold">No saved jobs</p>
                            <p class="text-sm text-slate-500 mt-1">Tap the bookmark on a job to keep it here for later.</p>
                            <a href="<%= ctx %>/homepage.jsp#jobs" class="inline-block mt-4 px-5 py-2.5 rounded-xl bg-indigo-600 hover:bg-indigo-700 text-white text-sm font-medium transition">Browse jobs</a>
                        </div>

                        <div id="savedList" class="grid xl:grid-cols-2 gap-4 items-start">
                        <% for (Map<String, Object> sj : savedJobs) {
                               int sjId = (Integer) sj.get("jobId");
                               String company = val(sj.get("company")).isEmpty() ? "Independent employer" : val(sj.get("company"));
                               java.sql.Timestamp savedAt = (java.sql.Timestamp) sj.get("savedDate");
                               boolean alreadyApplied = appliedJobIds.contains(sjId);
                        %>
                            <article class="saved-card bg-white rounded-2xl border border-slate-100 hover:border-indigo-200 hover:shadow-lg transition p-6"
                                     data-search="<%= esc(val(sj.get("title"))).toLowerCase() %> <%= esc(company).toLowerCase() %>">
                                <div class="flex items-start justify-between gap-4">
                                    <div class="flex items-center gap-3 min-w-0">
                                        <span class="w-11 h-11 rounded-xl bg-indigo-600 text-white grid place-items-center font-bold shrink-0"><%= esc(company.substring(0, 1).toUpperCase()) %></span>
                                        <div class="min-w-0">
                                            <h2 class="font-semibold truncate"><%= esc(val(sj.get("title"))) %></h2>
                                            <p class="text-sm text-slate-500 truncate"><%= esc(company) %></p>
                                        </div>
                                    </div>
                                    <span class="px-2.5 py-1 rounded-full text-xs font-medium shrink-0 bg-indigo-50 text-indigo-600"><%= esc(typeLabel(val(sj.get("type")))) %></span>
                                </div>

                                <p class="mt-3 text-sm text-slate-600 clamp-2"><%= esc(val(sj.get("description"))) %></p>

                                <div class="mt-3 flex flex-wrap gap-x-5 gap-y-1 text-sm text-slate-500">
                                    <% if (!val(sj.get("address")).isEmpty()) { %><span><%= esc(val(sj.get("address"))) %></span><% } %>
                                    <span><%= esc(salaryText((BigDecimal) sj.get("salary"))) %></span>
                                    <% if (savedAt != null) { %><span>Saved <%= esc(dayFmt.format(savedAt)) %></span><% } %>
                                </div>

                                <div class="mt-5 pt-4 border-t border-slate-100 flex flex-wrap items-center gap-2">
                                    <% if (alreadyApplied) { %>
                                        <span class="px-4 py-2 rounded-xl bg-emerald-50 text-emerald-700 text-sm font-medium">Applied</span>
                                    <% } else { %>
                                        <a href="<%= ctx %>/ApplyServlet?jobId=<%= sjId %>" class="px-5 py-2 rounded-xl bg-indigo-600 hover:bg-indigo-700 text-white text-sm font-medium transition">Apply now</a>
                                    <% } %>
                                    <button type="button" class="remove-saved ml-auto px-4 py-2 rounded-xl border border-red-200 text-red-600 hover:bg-red-50 text-sm font-medium transition" data-id="<%= sjId %>">Remove</button>
                                </div>
                            </article>
                        <% } %>
                        </div>

                        <div id="savedNoMatch" class="hidden bg-white rounded-2xl border border-dashed border-slate-300 py-14 text-center text-sm text-slate-500">No saved jobs match your search.</div>
                        <div id="savedPagerBar" class="hidden mt-6 flex flex-col sm:flex-row items-center justify-between gap-3">
                            <p id="savedInfo" class="text-xs text-slate-500"></p>
                            <nav id="savedPager" class="flex flex-wrap items-center gap-1.5" aria-label="Saved job pages"></nav>
                        </div>
                    </section>

                    <!-- ============ PROFILE ============ -->
                    <section id="panel-profile" class="panel hidden">
                        <div class="grid lg:grid-cols-3 gap-6 items-start">

                            <form id="profileForm" action="<%= ctx %>/UpdateProfileServlet" method="post"
                                  class="lg:col-span-2 bg-white rounded-2xl border border-slate-100 p-6 sm:p-8 space-y-6">
                                <div class="grid sm:grid-cols-2 gap-5">
                                    <div>
                                        <label class="block text-sm font-medium mb-1.5" for="username">Username</label>
                                        <input id="username" type="text" value="<%= esc(username) %>" readonly class="field">
                                    </div>
                                    <div>
                                        <label class="block text-sm font-medium mb-1.5" for="email">Email</label>
                                        <input id="email" type="text" value="<%= esc(email) %>" readonly class="field">
                                    </div>
                                </div>

                                <div class="grid sm:grid-cols-2 gap-5">
                                    <div>
                                        <label class="block text-sm font-medium mb-1.5" for="fullname">Full name</label>
                                        <input id="fullname" type="text" name="fullname" required maxlength="100" value="<%= esc(fullname) %>" class="field">
                                    </div>
                                    <div>
                                        <label class="block text-sm font-medium mb-1.5" for="phone">Phone number <span class="text-slate-400 font-normal">(optional)</span></label>
                                        <input id="phone" type="text" name="phone" maxlength="20" value="<%= esc(phone) %>" class="field">
                                    </div>
                                </div>

                                <div>
                                    <label class="block text-sm font-medium mb-1.5" for="educationLevel">Education level <span class="text-slate-400 font-normal">(optional)</span></label>
                                    <input id="educationLevel" type="text" name="educationLevel" maxlength="50" list="eduList" placeholder="e.g. Diploma" value="<%= esc(education) %>" class="field">
                                    <datalist id="eduList">
                                        <option value="SPM"></option>
                                        <option value="Certificate"></option>
                                        <option value="Diploma"></option>
                                        <option value="Bachelor's Degree"></option>
                                        <option value="Master's Degree"></option>
                                        <option value="PhD"></option>
                                    </datalist>
                                </div>

                                <div>
                                    <label class="block text-sm font-medium mb-1.5" for="workExperience">Work experience <span class="text-slate-400 font-normal">(optional)</span></label>
                                    <textarea id="workExperience" name="workExperience" rows="6" maxlength="5000" placeholder="Where you worked, what you did, and for how long." class="field resize-y"><%= esc(experience) %></textarea>
                                </div>

                                <div class="pt-2 flex items-center gap-3">
                                    <button id="profileSave" type="submit" class="px-6 py-2.5 rounded-xl bg-indigo-600 hover:bg-indigo-700 active:scale-[.98] text-white text-sm font-medium shadow-sm transition">Save profile</button>
                                    <span class="text-xs text-slate-400">Username and email cannot be changed here.</span>
                                </div>
                            </form>

                            <aside class="lg:sticky lg:top-24 space-y-6" id="strengthBox" data-resume="<%= hasResume ? "1" : "0" %>">
                                <section class="bg-white rounded-2xl border border-slate-100 p-6">
                                    <div class="flex items-center gap-3">
                                        <div class="w-12 h-12 rounded-full bg-indigo-100 text-indigo-600 flex items-center justify-center font-semibold text-lg"><%= esc(initial) %></div>
                                        <div class="min-w-0">
                                            <p class="font-semibold truncate"><%= esc(displayName) %></p>
                                            <p class="text-xs text-slate-500 truncate"><%= esc(email) %></p>
                                        </div>
                                    </div>

                                    <div class="mt-6 flex justify-between text-xs mb-1.5"><span class="text-slate-600 font-medium">Profile strength</span><span id="strengthPct" class="font-semibold">0%</span></div>
                                    <div class="h-2 rounded-full bg-slate-100 overflow-hidden"><div id="strengthBar" class="bar h-full w-0 rounded-full bg-indigo-500"></div></div>
                                    <p id="strengthHint" class="mt-3 text-xs text-slate-500"></p>
                                </section>

                                <section class="rounded-2xl bg-indigo-600 text-white p-6 relative overflow-hidden">
                                    <div class="absolute -right-8 -top-8 w-32 h-32 rounded-full bg-white/10"></div>
                                    <div class="absolute -right-2 -bottom-10 w-24 h-24 rounded-full bg-white/10"></div>
                                    <h2 class="relative font-semibold">Resume</h2>
                                    <p class="relative text-sm text-indigo-100 mt-1"><%= hasResume ? "Your resume is saved. Employers can download it when you apply." : "No resume saved yet. You can upload one when you apply for a job." %></p>
                                </section>
                            </aside>
                        </div>
                    </section>
                </main>
            </div>
        </div>

        <div id="toastHost" class="fixed bottom-6 left-1/2 -translate-x-1/2 z-50"></div>

        <script>
            function $(id) { return document.getElementById(id); }
            var CTX = '<%= ctx %>';

            (function () {
                var d = new Date(), hr = d.getHours();
                $('greet').textContent = hr < 12 ? 'Good morning' : hr < 18 ? 'Good afternoon' : 'Good evening';
                $('todayText').textContent = d.toLocaleDateString('en-GB', {weekday: 'long', day: 'numeric', month: 'long', year: 'numeric'});
            })();

            function toast(msg) {
                var el = document.createElement('div');
                el.className = 'toast bg-slate-900 text-white text-sm font-medium px-4 py-2.5 rounded-xl shadow-xl';
                el.textContent = msg;
                $('toastHost').appendChild(el);
                setTimeout(function () { el.remove(); }, 2600);
            }

            /* animated counters */
            document.querySelectorAll('.count').forEach(function (el) {
                var to = +el.dataset.to, start = performance.now(), dur = 1000;
                (function tick(now) {
                    var p = Math.min((now - start) / dur, 1);
                    el.textContent = Math.round(to * (1 - Math.pow(1 - p, 3)));
                    if (p < 1) requestAnimationFrame(tick);
                })(start);
            });

            /* generic pager: items() returns the cards, match(card) says if a card passes the filters */
            function makePager(o) {
                var PAGE = 6, page = 1;
                function btn(label, target, active, disabled) {
                    var cls = 'min-w-[2.25rem] h-9 px-3 rounded-lg text-sm font-medium border transition ' +
                        (active ? 'bg-indigo-600 border-indigo-600 text-white' : 'bg-white border-slate-200 text-slate-600 hover:border-indigo-300 hover:text-indigo-600') +
                        ' disabled:opacity-40 disabled:pointer-events-none';
                    return '<button type="button" class="pg ' + cls + '" data-page="' + target + '"' + (disabled ? ' disabled' : '') + (active ? ' aria-current="page"' : '') + '>' + label + '</button>';
                }
                function draw() {
                    var all = o.items(), list = all.filter(o.match);
                    var total = Math.max(1, Math.ceil(list.length / PAGE));
                    if (page > total) page = total;
                    all.forEach(function (c) { c.classList.add('hidden'); });
                    list.slice((page - 1) * PAGE, page * PAGE).forEach(function (c) { c.classList.remove('hidden'); });
                    $(o.noMatch).classList.toggle('hidden', list.length > 0 || all.length === 0);
                    $(o.bar).classList.toggle('hidden', list.length <= PAGE);
                    if (list.length <= PAGE) return;
                    var from = (page - 1) * PAGE + 1, to = Math.min(page * PAGE, list.length);
                    $(o.info).textContent = 'Showing ' + from + ' to ' + to + ' of ' + list.length + ' ' + o.label;
                    var nums = [];
                    for (var p = 1; p <= total; p++) {
                        if (p === 1 || p === total || Math.abs(p - page) <= 1) nums.push(p);
                        else if (nums[nums.length - 1] !== '...') nums.push('...');
                    }
                    var html = btn('Prev', page - 1, false, page === 1);
                    nums.forEach(function (n) { html += n === '...' ? '<span class="px-1 text-slate-400">...</span>' : btn(n, n, n === page, false); });
                    html += btn('Next', page + 1, false, page === total);
                    $(o.pager).innerHTML = html;
                }
                $(o.pager).addEventListener('click', function (e) {
                    var b = e.target.closest('.pg');
                    if (!b) return;
                    page = +b.dataset.page;
                    draw();
                    $(o.list).scrollIntoView({behavior: 'smooth', block: 'start'});
                });
                return {draw: draw, reset: function () { page = 1; draw(); }};
            }

            /* ---------- applications ---------- */
            var appState = {q: '', status: ''};
            var appPager = makePager({
                items: function () { return Array.prototype.slice.call(document.querySelectorAll('.app-card')); },
                match: function (c) {
                    return (!appState.status || c.dataset.status === appState.status) &&
                           (!appState.q || c.dataset.search.indexOf(appState.q) > -1);
                },
                list: 'appList', noMatch: 'appNoMatch', bar: 'appPagerBar', pager: 'appPager', info: 'appInfo', label: 'applications'
            });

            function setChip(status) {
                appState.status = status;
                document.querySelectorAll('.chip').forEach(function (c) {
                    var on = c.dataset.status === status;
                    c.className = 'chip px-4 py-2 rounded-xl border transition ' +
                        (on ? 'bg-indigo-600 border-indigo-600 text-white' : 'bg-white border-slate-200 text-slate-600 hover:border-indigo-300');
                });
                appPager.reset();
            }
            $('statusChips').addEventListener('click', function (e) {
                var c = e.target.closest('.chip');
                if (c) setChip(c.dataset.status);
            });
            if ($('appSearch')) $('appSearch').addEventListener('input', function () { appState.q = this.value.trim().toLowerCase(); appPager.reset(); });

            /* ---------- saved jobs ---------- */
            var savedState = {q: ''};
            var savedPager = makePager({
                items: function () { return Array.prototype.slice.call(document.querySelectorAll('.saved-card')); },
                match: function (c) { return !savedState.q || c.dataset.search.indexOf(savedState.q) > -1; },
                list: 'savedList', noMatch: 'savedNoMatch', bar: 'savedPagerBar', pager: 'savedPager', info: 'savedInfo', label: 'saved jobs'
            });
            if ($('savedSearch')) $('savedSearch').addEventListener('input', function () { savedState.q = this.value.trim().toLowerCase(); savedPager.reset(); });

            document.addEventListener('click', function (e) {
                var b = e.target.closest('.remove-saved');
                if (!b) return;
                b.disabled = true;
                fetch(CTX + '/SaveJobServlet', {
                    method: 'POST',
                    headers: {'Content-Type': 'application/x-www-form-urlencoded'},
                    body: 'jobId=' + encodeURIComponent(b.dataset.id),
                    credentials: 'same-origin'
                }).then(function (r) {
                    return r.json().then(function (data) { return {ok: r.ok, data: data}; });
                }).then(function (res) {
                    if (!res.ok || res.data.saved) { b.disabled = false; toast(res.data.error || 'Could not remove this job'); return; }
                    b.closest('.saved-card').remove();
                    var left = document.querySelectorAll('.saved-card').length;
                    $('savedStat').textContent = left;
                    $('savedEmpty').classList.toggle('hidden', left > 0);
                    savedPager.draw();
                    toast('Removed from saved jobs');
                }).catch(function () { b.disabled = false; toast('Could not reach the server'); });
            });

            /* ---------- profile strength ---------- */
            function updateStrength() {
                var checks = [
                    ['full name', $('fullname').value.trim() !== ''],
                    ['phone number', $('phone').value.trim() !== ''],
                    ['education level', $('educationLevel').value.trim() !== ''],
                    ['work experience', $('workExperience').value.trim() !== ''],
                    ['resume', $('strengthBox').dataset.resume === '1']
                ];
                var done = checks.filter(function (c) { return c[1]; }).length;
                var pct = Math.round(done / checks.length * 100);
                $('strengthPct').textContent = pct + '%';
                $('strengthBar').style.width = pct + '%';
                var missing = checks.filter(function (c) { return !c[1]; }).map(function (c) { return c[0]; });
                $('strengthHint').textContent = missing.length ? 'Still missing: ' + missing.join(', ') + '.' : 'Your profile is complete.';
            }
            ['fullname', 'phone', 'educationLevel', 'workExperience'].forEach(function (id) { $(id).addEventListener('input', updateStrength); });
            setTimeout(updateStrength, 250);

            $('profileForm').addEventListener('submit', function () {
                var b = $('profileSave');
                setTimeout(function () { b.disabled = true; b.textContent = 'Saving...'; b.classList.add('opacity-60'); }, 0);
            });

            /* ---------- tabs ---------- */
            function showTab(name, pushUrl) {
                document.querySelectorAll('.panel').forEach(function (p) { p.classList.add('hidden'); });
                $('panel-' + name).classList.remove('hidden');
                document.querySelectorAll('.tab-btn').forEach(function (b) { b.classList.toggle('active', b.dataset.tab === name); });
                if (pushUrl) history.replaceState(null, '', location.pathname + '?tab=' + name);
                if (name === 'applications') appPager.draw();
                if (name === 'saved') savedPager.draw();
            }
            document.addEventListener('click', function (e) {
                var t = e.target.closest('[data-tab]');
                if (!t) return;
                if (t.dataset.filter) setChip(t.dataset.filter);
                else if (t.classList.contains('tab-link') && t.dataset.tab === 'applications') setChip('');
                showTab(t.dataset.tab, true);
                window.scrollTo({top: 0, behavior: 'smooth'});
            });

            setChip('');
            showTab('<%= tab %>', false);
        </script>
    </body>
</html>
