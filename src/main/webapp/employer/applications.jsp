<%--
    Document   : applications
    Design only: Java logic and forms are unchanged.
--%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.*, java.text.SimpleDateFormat"%>
<%@page import="com.mycompany.jobboardapplication.model.User"%>
<%@page import="com.mycompany.jobboardapplication.dao.JobDAO"%>
<%@page import="com.mycompany.jobboardapplication.dao.ApplicationDAO"%>
<%!
    String esc(String s) {
        if (s == null) return "";
        return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\"", "&quot;");
    }
    String badge(String status) {
        switch (status) {
            case "ACCEPTED": return "bg-emerald-50 text-emerald-700";
            case "REJECTED": return "bg-red-50 text-red-600";
            case "REVIEWED": return "bg-sky-50 text-sky-700";
            default: return "bg-amber-50 text-amber-700";
        }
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

    String ctx = request.getContextPath();
    String name = loggedInUser.getUsername();
    String initial = (name == null || name.isEmpty()) ? "?" : name.substring(0, 1).toUpperCase();

    // filters from the URL
    Integer jobFilter = null;
    String jp = request.getParameter("jobId");
    if (jp != null && jp.matches("\\d{1,9}")) jobFilter = Integer.valueOf(jp);
    List<String> allStatus = Arrays.asList("PENDING", "REVIEWED", "ACCEPTED", "REJECTED");
    String statusFilter = request.getParameter("status");
    if (statusFilter != null && !allStatus.contains(statusFilter)) statusFilter = null;

    List<Map<String, Object>> apps = new ArrayList<>();
    List<Map<String, Object>> myJobs = new ArrayList<>();
    String dbError = null;
    try {
        myJobs = new JobDAO().getJobsByUser(loggedInUser.getUserId());
        apps = new ApplicationDAO().getForEmployer(loggedInUser.getUserId(), jobFilter, statusFilter);
    } catch (Exception e) {
        dbError = e.getMessage();
    }
    boolean updated = "1".equals(request.getParameter("updated"));
    SimpleDateFormat fmt = new SimpleDateFormat("d MMM yyyy, h:mm a");
%>
<!DOCTYPE html>
<html lang="en">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Applications - JobBoard</title>
        <script src="https://cdn.tailwindcss.com"></script>
        <link rel="preconnect" href="https://fonts.googleapis.com">
        <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
        <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet">
        <style>
            body { font-family: 'Inter', system-ui, sans-serif; }
            @keyframes fadeUp { from { opacity: 0; transform: translateY(12px); } to { opacity: 1; transform: translateY(0); } }
            @keyframes ring { 0% { box-shadow: 0 0 0 0 rgba(16,185,129,.5); } 100% { box-shadow: 0 0 0 8px rgba(16,185,129,0); } }
            .fade-up { animation: fadeUp .5s ease both; }
            .d1 { animation-delay: .05s; } .d2 { animation-delay: .1s; } .d3 { animation-delay: .15s; } .d4 { animation-delay: .2s; }
            .live-dot { animation: ring 1.8s ease-out infinite; }
            details > summary { cursor: pointer; list-style: none; }
            details > summary::-webkit-details-marker { display: none; }
            details[open] > summary .chev { transform: rotate(180deg); }
            .chev { transition: transform .2s; }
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
                    <a href="<%= ctx %>/employer/dashboard.jsp" class="flex items-center gap-3 px-3 py-2.5 rounded-xl text-slate-500 hover:bg-slate-50 hover:text-slate-900 transition">
                        <svg class="w-4 h-4" fill="none" stroke="currentColor" stroke-width="2" viewBox="0 0 24 24"><rect x="3" y="3" width="7" height="7" rx="1.5"/><rect x="14" y="3" width="7" height="7" rx="1.5"/><rect x="3" y="14" width="7" height="7" rx="1.5"/><rect x="14" y="14" width="7" height="7" rx="1.5"/></svg>
                        Dashboard
                    </a>
                    <a href="<%= ctx %>/employer/postJob.jsp" class="flex items-center gap-3 px-3 py-2.5 rounded-xl text-slate-500 hover:bg-slate-50 hover:text-slate-900 transition">
                        <svg class="w-4 h-4" fill="none" stroke="currentColor" stroke-width="2" viewBox="0 0 24 24"><path stroke-linecap="round" d="M12 5v14M5 12h14"/></svg>
                        Post New Job
                    </a>
                    <a href="<%= ctx %>/employer/applications.jsp" class="flex items-center gap-3 px-3 py-2.5 rounded-xl bg-indigo-50 text-indigo-600">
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
                        <a href="<%= ctx %>/homepage.jsp" class="inline-flex items-center gap-2 px-4 py-2 rounded-xl bg-white border border-slate-200 hover:border-indigo-300 hover:text-indigo-600 text-sm font-medium transition">
                            <svg class="w-4 h-4" fill="none" stroke="currentColor" stroke-width="2" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" d="M3 11l9-8 9 8M5 10v10h5v-6h4v6h5V10"/></svg>
                            Back to homepage
                        </a>
                    </div>
                    <nav class="md:hidden flex gap-2 overflow-x-auto px-6 pb-3 text-sm font-medium whitespace-nowrap">
                        <a href="<%= ctx %>/employer/dashboard.jsp" class="px-3 py-1.5 rounded-lg text-slate-500">Dashboard</a>
                        <a href="<%= ctx %>/employer/postJob.jsp" class="px-3 py-1.5 rounded-lg text-slate-500">Post New Job</a>
                        <a href="<%= ctx %>/employer/applications.jsp" class="px-3 py-1.5 rounded-lg bg-indigo-50 text-indigo-600">Applications</a>
                        <a href="<%= ctx %>/employer/companyProfile.jsp" class="px-3 py-1.5 rounded-lg text-slate-500">Company</a>
                        <a href="<%= ctx %>/LogoutServlet" class="px-3 py-1.5 rounded-lg text-red-500">Log out</a>
                    </nav>
                </header>

                <!-- Main -->
                <main class="flex-1 w-full px-6 lg:px-10 py-8">
                    <div class="fade-up mb-8">
                        <h1 class="text-2xl font-bold tracking-tight">Applications</h1>
                        <p class="text-sm text-slate-500 mt-1">Review the people who applied to your jobs.</p>
                    </div>

                    <% if (dbError != null) { %>
                        <div class="mb-6 p-4 rounded-xl bg-red-50 text-red-700 text-sm">Database error: <%= esc(dbError) %></div>
                    <% } %>
                    <% if (updated) { %>
                        <div class="mb-6 p-4 rounded-xl bg-emerald-50 text-emerald-700 text-sm">Application status updated.</div>
                    <% } %>

                    <!-- Status summary (counted from the list below) -->
                    <div class="grid grid-cols-2 xl:grid-cols-4 gap-4 mb-6">
                        <div class="fade-up d1 bg-white rounded-2xl p-5 border border-slate-100">
                            <div class="flex items-center gap-2 text-xs font-medium text-slate-500"><span class="w-2 h-2 rounded-full bg-amber-400"></span>Pending</div>
                            <div class="mt-2 text-3xl font-bold tracking-tight"><span class="count" data-status-count="PENDING">0</span></div>
                        </div>
                        <div class="fade-up d2 bg-white rounded-2xl p-5 border border-slate-100">
                            <div class="flex items-center gap-2 text-xs font-medium text-slate-500"><span class="w-2 h-2 rounded-full bg-sky-400"></span>Reviewed</div>
                            <div class="mt-2 text-3xl font-bold tracking-tight"><span class="count" data-status-count="REVIEWED">0</span></div>
                        </div>
                        <div class="fade-up d3 bg-white rounded-2xl p-5 border border-slate-100">
                            <div class="flex items-center gap-2 text-xs font-medium text-slate-500"><span class="w-2 h-2 rounded-full bg-emerald-500"></span>Accepted</div>
                            <div class="mt-2 text-3xl font-bold tracking-tight"><span class="count" data-status-count="ACCEPTED">0</span></div>
                        </div>
                        <div class="fade-up d4 bg-white rounded-2xl p-5 border border-slate-100">
                            <div class="flex items-center gap-2 text-xs font-medium text-slate-500"><span class="w-2 h-2 rounded-full bg-red-400"></span>Rejected</div>
                            <div class="mt-2 text-3xl font-bold tracking-tight"><span class="count" data-status-count="REJECTED">0</span></div>
                        </div>
                    </div>

                    <!-- Filters -->
                    <div class="fade-up d3 mb-6 flex flex-wrap items-center gap-3">
                        <form method="get" class="flex flex-wrap items-center gap-3">
                            <select name="jobId" onchange="this.form.submit()" class="text-sm bg-white border border-slate-200 rounded-xl px-3 py-2.5 outline-none focus:border-indigo-400" aria-label="Filter by job">
                                <option value="">All jobs</option>
                                <% for (Map<String, Object> j : myJobs) {
                                       int jid = (Integer) j.get("jobId"); %>
                                    <option value="<%= jid %>" <%= (jobFilter != null && jobFilter == jid) ? "selected" : "" %>><%= esc((String) j.get("title")) %></option>
                                <% } %>
                            </select>
                            <select name="status" onchange="this.form.submit()" class="text-sm bg-white border border-slate-200 rounded-xl px-3 py-2.5 outline-none focus:border-indigo-400" aria-label="Filter by status">
                                <option value="">All statuses</option>
                                <% for (String s : allStatus) { %>
                                    <option value="<%= s %>" <%= s.equals(statusFilter) ? "selected" : "" %>><%= s.charAt(0) + s.substring(1).toLowerCase() %></option>
                                <% } %>
                            </select>
                            <% if (jobFilter != null || statusFilter != null) { %>
                                <a href="<%= ctx %>/employer/applications.jsp" class="text-sm font-medium text-indigo-600 hover:underline px-1">Clear filters</a>
                            <% } %>
                        </form>

                        <% if (!apps.isEmpty()) { %>
                        <label class="relative block ml-auto">
                            <svg class="w-4 h-4 text-slate-400 absolute left-3 top-1/2 -translate-y-1/2" fill="none" stroke="currentColor" stroke-width="2" viewBox="0 0 24 24"><circle cx="11" cy="11" r="7"/><path stroke-linecap="round" d="M21 21l-4-4"/></svg>
                            <input id="appSearch" type="text" placeholder="Search by name or job" class="w-full sm:w-60 pl-9 pr-3 py-2.5 text-sm bg-white border border-slate-200 rounded-xl outline-none focus:border-indigo-400 transition" aria-label="Search applications">
                        </label>
                        <% } %>
                        <span class="<%= apps.isEmpty() ? "ml-auto " : "" %>text-sm text-slate-500"><%= apps.size() %> application<%= apps.size() == 1 ? "" : "s" %></span>
                    </div>

                    <% if (apps.isEmpty()) { %>
                        <div class="fade-up bg-white rounded-2xl border border-dashed border-slate-300 py-16 text-center">
                            <p class="font-semibold">No applications found</p>
                            <p class="text-sm text-slate-500 mt-1">When job seekers apply to your jobs, they will show up here.</p>
                        </div>
                    <% } %>

                    <div id="appList" class="grid xl:grid-cols-2 gap-4 items-start">
                    <% for (Map<String, Object> a : apps) {
                           int appId = (Integer) a.get("applicationId");
                           String status = (String) a.get("status");
                           String full = (String) a.get("fullname");
                           String resume = (String) a.get("resume");
                           String edu = (String) a.get("educationLevel");
                           String exp = (String) a.get("workExperience");
                           String cover = (String) a.get("coverLetter");
                           String phone = (String) a.get("phone");
                           java.sql.Timestamp when = (java.sql.Timestamp) a.get("appliedDate");
                    %>
                        <article class="app-card fade-up bg-white rounded-2xl border border-slate-100 hover:border-indigo-200 hover:shadow-lg transition p-6"
                                 data-status="<%= status %>"
                                 data-search="<%= esc(full).toLowerCase() %> <%= esc((String) a.get("jobTitle")).toLowerCase() %>">
                            <div class="flex items-start justify-between gap-4">
                                <div class="flex items-center gap-3 min-w-0">
                                    <div class="w-11 h-11 rounded-full bg-indigo-100 text-indigo-600 flex items-center justify-center font-semibold shrink-0"><%= esc(full == null || full.isEmpty() ? "?" : full.substring(0, 1).toUpperCase()) %></div>
                                    <div class="min-w-0">
                                        <h2 class="font-semibold truncate"><%= esc(full) %></h2>
                                        <p class="text-sm text-slate-500 truncate">Applied for <span class="font-medium text-slate-700"><%= esc((String) a.get("jobTitle")) %></span><%= when == null ? "" : " &bull; " + esc(fmt.format(when)) %></p>
                                    </div>
                                </div>
                                <span class="px-2.5 py-1 rounded-full text-xs font-medium shrink-0 <%= badge(status) %>"><%= status.charAt(0) + status.substring(1).toLowerCase() %></span>
                            </div>

                            <div class="mt-5 grid sm:grid-cols-3 gap-4 text-sm">
                                <div class="min-w-0"><p class="text-xs text-slate-400">Email</p><a href="mailto:<%= esc((String) a.get("email")) %>" class="text-indigo-600 hover:underline break-all"><%= esc((String) a.get("email")) %></a></div>
                                <div><p class="text-xs text-slate-400">Phone</p><p><%= (phone == null || phone.isEmpty()) ? "Not provided" : esc(phone) %></p></div>
                                <div><p class="text-xs text-slate-400">Education</p><p><%= (edu == null || edu.isEmpty()) ? "Not provided" : esc(edu) %></p></div>
                            </div>

                            <div class="mt-5 space-y-2">
                                <details class="bg-slate-50 rounded-xl px-4 py-3">
                                    <summary class="flex items-center justify-between text-sm font-medium">
                                        Cover letter
                                        <svg class="chev w-4 h-4 text-slate-400" fill="none" stroke="currentColor" stroke-width="2" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" d="M6 9l6 6 6-6"/></svg>
                                    </summary>
                                    <p class="mt-2 text-sm text-slate-600 whitespace-pre-line"><%= (cover == null || cover.isEmpty()) ? "No cover letter." : esc(cover) %></p>
                                </details>
                                <details class="bg-slate-50 rounded-xl px-4 py-3">
                                    <summary class="flex items-center justify-between text-sm font-medium">
                                        Work experience
                                        <svg class="chev w-4 h-4 text-slate-400" fill="none" stroke="currentColor" stroke-width="2" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" d="M6 9l6 6 6-6"/></svg>
                                    </summary>
                                    <p class="mt-2 text-sm text-slate-600 whitespace-pre-line"><%= (exp == null || exp.isEmpty()) ? "Not provided." : esc(exp) %></p>
                                </details>
                            </div>

                            <div class="mt-5 pt-4 border-t border-slate-100 flex flex-wrap items-center gap-2">
                                <% if (resume != null && !resume.isEmpty()) { %>
                                    <a href="<%= ctx %>/DownloadResumeServlet?file=<%= java.net.URLEncoder.encode(resume, "UTF-8") %>"
                                       class="px-4 py-2 rounded-xl bg-white border border-slate-200 hover:border-indigo-300 hover:text-indigo-600 text-sm font-medium transition">Download resume</a>
                                <% } else { %>
                                    <span class="text-sm text-slate-400">No resume</span>
                                <% } %>

                                <div class="ml-auto flex flex-wrap gap-2">
                                    <% String[][] actions = {{"REVIEWED", "Mark reviewed", "bg-white border border-slate-200 hover:border-slate-300 text-slate-700"},
                                                             {"ACCEPTED", "Accept", "bg-emerald-600 hover:bg-emerald-700 text-white"},
                                                             {"REJECTED", "Reject", "bg-white border border-red-200 hover:bg-red-50 text-red-600"}};
                                       for (String[] act : actions) {
                                           if (act[0].equals(status)) continue; %>
                                        <form action="<%= ctx %>/UpdateApplicationStatusServlet" method="post">
                                            <input type="hidden" name="applicationId" value="<%= appId %>">
                                            <input type="hidden" name="status" value="<%= act[0] %>">
                                            <input type="hidden" name="jobId" value="<%= jobFilter == null ? "" : jobFilter %>">
                                            <input type="hidden" name="filter" value="<%= statusFilter == null ? "" : statusFilter %>">
                                            <button type="submit" class="px-4 py-2 rounded-xl text-sm font-medium transition <%= act[2] %>"><%= act[1] %></button>
                                        </form>
                                    <% } %>
                                </div>
                            </div>
                        </article>
                    <% } %>
                    </div>

                    <div id="noMatch" class="hidden bg-white rounded-2xl border border-dashed border-slate-300 py-14 text-center text-sm text-slate-500">No applications match your search.</div>

                    <!-- Pagination -->
                    <div id="pagerBar" class="hidden mt-6 flex flex-col sm:flex-row items-center justify-between gap-3">
                        <p id="pageInfo" class="text-xs text-slate-500"></p>
                        <nav id="pager" class="flex flex-wrap items-center gap-1.5" aria-label="Application pages"></nav>
                    </div>
                </main>
            </div>
        </div>

        <script>
            function $(id) { return document.getElementById(id); }

            $('todayText').textContent = new Date().toLocaleDateString('en-GB', {weekday: 'long', day: 'numeric', month: 'long', year: 'numeric'});

            var cards = Array.prototype.slice.call(document.querySelectorAll('.app-card'));

            /* status counts + count-up */
            (function () {
                var totals = {PENDING: 0, REVIEWED: 0, ACCEPTED: 0, REJECTED: 0};
                cards.forEach(function (c) { if (totals[c.dataset.status] !== undefined) totals[c.dataset.status]++; });
                document.querySelectorAll('[data-status-count]').forEach(function (el) {
                    var to = totals[el.dataset.statusCount] || 0, start = performance.now(), dur = 1000;
                    (function tick(now) {
                        var p = Math.min((now - start) / dur, 1);
                        el.textContent = Math.round(to * (1 - Math.pow(1 - p, 3)));
                        if (p < 1) requestAnimationFrame(tick);
                    })(start);
                });
            })();

            /* search + pagination */
            (function () {
                if (!cards.length) return;
                var PAGE = 6, page = 1, q = '';

                function pageButton(label, target, active, disabled) {
                    var cls = 'min-w-[2.25rem] h-9 px-3 rounded-lg text-sm font-medium border transition ' +
                        (active ? 'bg-indigo-600 border-indigo-600 text-white' : 'bg-white border-slate-200 text-slate-600 hover:border-indigo-300 hover:text-indigo-600') +
                        ' disabled:opacity-40 disabled:pointer-events-none';
                    return '<button type="button" class="pg ' + cls + '" data-page="' + target + '"' + (disabled ? ' disabled' : '') + (active ? ' aria-current="page"' : '') + '>' + label + '</button>';
                }

                function draw() {
                    var list = cards.filter(function (c) { return !q || c.dataset.search.indexOf(q) > -1; });
                    var total = Math.max(1, Math.ceil(list.length / PAGE));
                    if (page > total) page = total;

                    cards.forEach(function (c) { c.classList.add('hidden'); });
                    list.slice((page - 1) * PAGE, page * PAGE).forEach(function (c) { c.classList.remove('hidden'); });

                    $('noMatch').classList.toggle('hidden', list.length > 0);
                    $('pagerBar').classList.toggle('hidden', list.length <= PAGE);
                    if (list.length <= PAGE) return;

                    var from = (page - 1) * PAGE + 1, to = Math.min(page * PAGE, list.length);
                    $('pageInfo').textContent = 'Showing ' + from + ' to ' + to + ' of ' + list.length + ' applications';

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
                    $('appList').scrollIntoView({behavior: 'smooth', block: 'start'});
                });
                $('appSearch').addEventListener('input', function () { q = this.value.trim().toLowerCase(); page = 1; draw(); });
                $('appSearch').addEventListener('keydown', function (e) { if (e.key === 'Enter') e.preventDefault(); });
                draw();
            })();
        </script>
    </body>
</html>
