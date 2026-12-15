<%--
    Document   : applications (job seeker)
    Place at   : webapp/jobSeeker/applications.jsp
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
    List<Map<String, Object>> apps = new ArrayList<>();
    String dbError = null;
    try {
        apps = new SeekerDAO().getApplications(loggedInUser.getUserId());
    } catch (Exception e) {
        dbError = e.getMessage();
    }

    int pending = 0, reviewed = 0, accepted = 0, rejected = 0;
    for (Map<String, Object> a : apps) {
        String st = (String) a.get("status");
        if ("PENDING".equals(st)) pending++;
        else if ("REVIEWED".equals(st)) reviewed++;
        else if ("ACCEPTED".equals(st)) accepted++;
        else if ("REJECTED".equals(st)) rejected++;
    }
    SimpleDateFormat fmt = new SimpleDateFormat("d MMM yyyy, h:mm a");
    String[][] chips = {{"", "All", "" + apps.size()}, {"PENDING", "Pending", "" + pending}, {"REVIEWED", "Reviewed", "" + reviewed},
                        {"ACCEPTED", "Accepted", "" + accepted}, {"REJECTED", "Rejected", "" + rejected}};
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>My Applications - JobBoard</title>
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <script src="https://cdn.tailwindcss.com"></script>
    <script>
        tailwind.config = {theme: {extend: {
            fontFamily: {sans: ['"Plus Jakarta Sans"', 'system-ui', 'sans-serif']},
            colors: {ink: '#0E1A2B', brand: {50: '#EEF3FF', 100: '#DCE6FF', 500: '#2F5BFF', 600: '#2149E0', 700: '#1A3AB8'}, mint: '#16B67A'}
        }}};
    </script>
    <style>
        .card { background: #fff; border: 1px solid #e2e8f0; border-radius: 1rem; animation: rise .5s ease both; }
        .blob { position: absolute; border-radius: 9999px; background: #2F5BFF; filter: blur(60px); opacity: .22; animation: drift 10s ease-in-out infinite alternate; }
        .floaty { animation: floaty 5s ease-in-out infinite; }
        @keyframes rise { from { opacity: 0; transform: translateY(12px); } to { opacity: 1; transform: none; } }
        @keyframes drift { to { transform: translate(40px, 25px) scale(1.2); } }
        @keyframes floaty { 50% { transform: translateY(-12px) rotate(3deg); } }
        :focus-visible { outline: 2px solid #2F5BFF; outline-offset: 2px; }
        @media (prefers-reduced-motion: reduce) { *, *::before, *::after { animation: none !important; transition: none !important; } }
    </style>
</head>
<body class="bg-slate-50 text-ink font-sans antialiased">

    <jsp:include page="_nav.jsp"><jsp:param name="active" value="applications"/></jsp:include>

    <main class="max-w-6xl mx-auto px-4 py-10">

        <section class="card relative overflow-hidden isolate px-7 py-10 md:px-10 !rounded-3xl" style="background:linear-gradient(120deg,#fff 30%,#DCE6FF)">
            <div class="blob -z-10 w-64 h-64 -top-24 right-10"></div>
            <div class="blob -z-10 w-56 h-56 -bottom-28 right-72" style="animation-delay:-6s"></div>
            <h1 class="text-3xl md:text-4xl font-extrabold tracking-tight">My applications</h1>
            <p class="mt-2 text-slate-600 max-w-md">See which employers replied and where each application stands.</p>
            <a href="<%= ctx %>/homepage.jsp#jobs" class="inline-block mt-5 px-6 py-3 rounded-xl bg-brand-500 hover:bg-brand-600 text-white text-sm font-semibold shadow-lg shadow-brand-500/30 transition">Browse jobs</a>
            <div class="floaty hidden md:grid absolute right-16 top-1/2 -mt-14 w-28 h-28 place-items-center rounded-3xl bg-white shadow-xl text-brand-500" aria-hidden="true">
                <svg class="w-14 h-14" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linejoin="round" viewBox="0 0 24 24"><path d="M21 3L10 14M21 3l-7 18-4-7-7-4z"/></svg>
            </div>
        </section>

        <% if (dbError != null) { %>
            <div class="mt-6 p-4 rounded-xl bg-red-50 text-red-700 text-sm">Database error: <%= esc(dbError) %></div>
        <% } %>

        <div class="card mt-5 p-3 flex flex-wrap items-center gap-3">
            <div id="statusChips" class="flex flex-wrap gap-1 text-sm font-semibold">
                <% for (String[] c : chips) { %>
                    <button type="button" data-status="<%= c[0] %>" class="chip"><%= c[1] %> <span class="opacity-70"><%= c[2] %></span></button>
                <% } %>
            </div>
            <% if (!apps.isEmpty()) { %>
                <input id="appSearch" type="text" placeholder="Search by job or company" aria-label="Search applications" class="w-full sm:w-64 sm:ml-auto px-4 py-2.5 text-sm border border-slate-200 rounded-xl outline-none focus:border-brand-500">
            <% } %>
        </div>

        <% if (apps.isEmpty()) { %>
            <div class="card mt-5 py-16 px-6 text-center">
                <p class="font-bold">You have not applied to any job yet</p>
                <p class="text-sm text-slate-500 mt-1">Find a job you like and apply. You can follow the result here.</p>
                <a href="<%= ctx %>/homepage.jsp#jobs" class="inline-block mt-4 px-6 py-2.5 rounded-xl bg-brand-500 hover:bg-brand-600 text-white text-sm font-semibold transition">Browse jobs</a>
            </div>
        <% } %>

        <div id="appList" class="mt-5 grid lg:grid-cols-2 gap-5 items-start">
        <% for (Map<String, Object> a : apps) {
               String status = (String) a.get("status");
               String company = val(a.get("company")).isEmpty() ? "Independent employer" : val(a.get("company"));
               java.sql.Timestamp when = (java.sql.Timestamp) a.get("appliedDate");
               String cover = val(a.get("coverLetter"));
               boolean reviewedDone = !"PENDING".equals(status);
               boolean decided = "ACCEPTED".equals(status) || "REJECTED".equals(status);
               String decisionDot = "ACCEPTED".equals(status) ? "bg-mint" : "REJECTED".equals(status) ? "bg-red-400" : "bg-slate-200";
               String decisionLabel = "ACCEPTED".equals(status) ? "Accepted" : "REJECTED".equals(status) ? "Rejected" : "Decision";
        %>
            <article class="app-card card p-6 hover:!border-brand-500 hover:shadow-xl hover:-translate-y-1 transition"
                     data-status="<%= status %>"
                     data-search="<%= esc(val(a.get("title"))).toLowerCase() %> <%= esc(company).toLowerCase() %>">
                <div class="flex items-start justify-between gap-4">
                    <div class="flex items-center gap-3 min-w-0">
                        <span class="w-11 h-11 rounded-xl bg-brand-500 text-white grid place-items-center font-bold shrink-0"><%= esc(company.substring(0, 1).toUpperCase()) %></span>
                        <div class="min-w-0">
                            <h2 class="font-bold truncate"><%= esc(val(a.get("title"))) %></h2>
                            <p class="text-sm text-slate-500 truncate"><%= esc(company) %></p>
                        </div>
                    </div>
                    <span class="px-3 py-1 rounded-full text-xs font-semibold shrink-0 <%= badge(status) %>"><%= cap(status) %></span>
                </div>

                <p class="mt-4 text-sm font-bold"><%= esc(salaryText((BigDecimal) a.get("salary"))) %></p>
                <p class="mt-1 flex flex-wrap gap-x-4 text-xs text-slate-500">
                    <span><%= esc(typeLabel(val(a.get("type")))) %></span>
                    <% if (when != null) { %><span>Applied <%= esc(fmt.format(when)) %></span><% } %>
                </p>

                <div class="mt-4 rounded-xl bg-slate-50 p-4">
                    <div class="flex items-center gap-2 text-xs font-semibold">
                        <span class="w-2.5 h-2.5 rounded-full bg-brand-500"></span><span>Submitted</span>
                        <span class="flex-1 h-0.5 <%= reviewedDone ? "bg-brand-500" : "bg-slate-200" %>"></span>
                        <span class="w-2.5 h-2.5 rounded-full <%= reviewedDone ? "bg-brand-500" : "bg-slate-200" %>"></span><span>Reviewed</span>
                        <span class="flex-1 h-0.5 <%= decided ? "bg-brand-500" : "bg-slate-200" %>"></span>
                        <span class="w-2.5 h-2.5 rounded-full <%= decisionDot %>"></span><span><%= decisionLabel %></span>
                    </div>
                    <p class="mt-3 text-sm text-slate-600"><%= statusNote(status) %></p>
                </div>

                <% if (!cover.isEmpty()) { %>
                <details class="mt-4 text-sm">
                    <summary class="cursor-pointer font-semibold text-brand-600">My cover letter</summary>
                    <p class="mt-2 text-slate-600 whitespace-pre-line"><%= esc(cover) %></p>
                </details>
                <% } %>
            </article>
        <% } %>
        </div>

        <div id="appNoMatch" class="hidden card mt-5 py-14 text-center text-sm text-slate-500">No applications match your filters.</div>
        <div id="appPagerBar" class="hidden mt-6 flex flex-col sm:flex-row items-center justify-between gap-3">
            <p id="appInfo" class="text-xs text-slate-500"></p>
            <nav id="appPager" class="flex flex-wrap items-center gap-1.5" aria-label="Application pages"></nav>
        </div>
    </main>

    <script>
        function $(id) { return document.getElementById(id); }

        var PAGE = 6, page = 1, state = {q: '', status: ''};
        var STATUSES = ['', 'PENDING', 'REVIEWED', 'ACCEPTED', 'REJECTED'];

        function cards() { return Array.prototype.slice.call(document.querySelectorAll('.app-card')); }

        function btn(label, target, active, disabled) {
            var cls = 'min-w-[2.25rem] h-9 px-3 rounded-lg text-sm font-semibold border transition ' +
                (active ? 'bg-brand-500 border-brand-500 text-white' : 'bg-white border-slate-200 text-slate-600 hover:border-brand-500') +
                ' disabled:opacity-40 disabled:pointer-events-none';
            return '<button type="button" class="pg ' + cls + '" data-page="' + target + '"' + (disabled ? ' disabled' : '') + (active ? ' aria-current="page"' : '') + '>' + label + '</button>';
        }

        function draw() {
            var all = cards();
            var list = all.filter(function (c) {
                return (!state.status || c.dataset.status === state.status) &&
                       (!state.q || c.dataset.search.indexOf(state.q) > -1);
            });
            var total = Math.max(1, Math.ceil(list.length / PAGE));
            if (page > total) page = total;
            all.forEach(function (c) { c.classList.add('hidden'); });
            list.slice((page - 1) * PAGE, page * PAGE).forEach(function (c) { c.classList.remove('hidden'); });

            $('appNoMatch').classList.toggle('hidden', list.length > 0 || all.length === 0);
            $('appPagerBar').classList.toggle('hidden', list.length <= PAGE);
            if (list.length <= PAGE) return;

            var from = (page - 1) * PAGE + 1, to = Math.min(page * PAGE, list.length);
            $('appInfo').textContent = 'Showing ' + from + ' to ' + to + ' of ' + list.length + ' applications';
            var nums = [];
            for (var p = 1; p <= total; p++) {
                if (p === 1 || p === total || Math.abs(p - page) <= 1) nums.push(p);
                else if (nums[nums.length - 1] !== '...') nums.push('...');
            }
            var html = btn('Prev', page - 1, false, page === 1);
            nums.forEach(function (n) { html += n === '...' ? '<span class="px-1 text-slate-400">...</span>' : btn(n, n, n === page, false); });
            html += btn('Next', page + 1, false, page === total);
            $('appPager').innerHTML = html;
        }

        function setChip(status) {
            state.status = status;
            page = 1;
            document.querySelectorAll('.chip').forEach(function (c) {
                var on = c.dataset.status === status;
                c.className = 'chip px-4 py-2 rounded-xl transition ' + (on ? 'bg-brand-500 text-white' : 'text-slate-600 hover:bg-brand-50');
            });
            draw();
        }

        $('statusChips').addEventListener('click', function (e) {
            var c = e.target.closest('.chip');
            if (c) setChip(c.dataset.status);
        });
        $('appPager').addEventListener('click', function (e) {
            var b = e.target.closest('.pg');
            if (!b) return;
            page = +b.dataset.page;
            draw();
            $('appList').scrollIntoView({behavior: 'smooth', block: 'start'});
        });
        if ($('appSearch')) $('appSearch').addEventListener('input', function () { state.q = this.value.trim().toLowerCase(); page = 1; draw(); });

        // The dashboard cards link here with ?status=PENDING or ?status=ACCEPTED
        var wanted = new URLSearchParams(location.search).get('status') || '';
        setChip(STATUSES.indexOf(wanted) > -1 ? wanted : '');
    </script>
</body>
</html>
