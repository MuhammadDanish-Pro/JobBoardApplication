<%--
    Document   : savedJobs (job seeker)
    Place at   : webapp/jobSeeker/savedJobs.jsp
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
    List<Map<String, Object>> savedJobs = new ArrayList<>();
    List<Map<String, Object>> apps = new ArrayList<>();
    String dbError = null;
    try {
        SeekerDAO dao = new SeekerDAO();
        savedJobs = dao.getSavedJobs(loggedInUser.getUserId());
        apps = dao.getApplications(loggedInUser.getUserId());
    } catch (Exception e) {
        dbError = e.getMessage();
    }

    Set<Integer> appliedJobIds = new HashSet<>();
    for (Map<String, Object> a : apps) appliedJobIds.add((Integer) a.get("jobId"));
    SimpleDateFormat dayFmt = new SimpleDateFormat("d MMM yyyy");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Saved Jobs - JobBoard</title>
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <script src="https://cdn.tailwindcss.com"></script>
    <script>
        tailwind.config = {theme: {extend: {
            fontFamily: {sans: ['"Plus Jakarta Sans"', 'system-ui', 'sans-serif']},
            colors: {ink: '#0E1A2B', brand: {50: '#EEF3FF', 100: '#DCE6FF', 500: '#2F5BFF', 600: '#2149E0', 700: '#1A3AB8'}}
        }}};
    </script>
    <style>
        .card { background: #fff; border: 1px solid #e2e8f0; border-radius: 1rem; animation: rise .5s ease both; }
        .blob { position: absolute; border-radius: 9999px; background: #2F5BFF; filter: blur(60px); opacity: .22; animation: drift 10s ease-in-out infinite alternate; }
        .floaty { animation: floaty 5s ease-in-out infinite; }
        .clamp-2 { display: -webkit-box; -webkit-line-clamp: 2; -webkit-box-orient: vertical; overflow: hidden; }
        @keyframes rise { from { opacity: 0; transform: translateY(12px); } to { opacity: 1; transform: none; } }
        @keyframes drift { to { transform: translate(40px, 25px) scale(1.2); } }
        @keyframes floaty { 50% { transform: translateY(-12px) rotate(3deg); } }
        :focus-visible { outline: 2px solid #2F5BFF; outline-offset: 2px; }
        @media (prefers-reduced-motion: reduce) { *, *::before, *::after { animation: none !important; transition: none !important; } }
    </style>
</head>
<body class="bg-slate-50 text-ink font-sans antialiased">

    <jsp:include page="_nav.jsp"><jsp:param name="active" value="saved"/></jsp:include>

    <main class="max-w-6xl mx-auto px-4 py-10">

        <section class="card relative overflow-hidden isolate px-7 py-10 md:px-10 !rounded-3xl" style="background:linear-gradient(120deg,#fff 30%,#DCE6FF)">
            <div class="blob -z-10 w-64 h-64 -top-24 right-10"></div>
            <div class="blob -z-10 w-56 h-56 -bottom-28 right-72" style="animation-delay:-6s"></div>
            <h1 class="text-3xl md:text-4xl font-extrabold tracking-tight">Saved jobs</h1>
            <p class="mt-2 text-slate-600 max-w-md">Jobs you bookmarked. Apply when you are ready.</p>
            <p class="mt-4 text-sm font-semibold text-brand-600"><span id="savedCount"><%= savedJobs.size() %></span> saved</p>
            <div class="floaty hidden md:grid absolute right-16 top-1/2 -mt-14 w-28 h-28 place-items-center rounded-3xl bg-white shadow-xl text-brand-500" aria-hidden="true">
                <svg class="w-14 h-14" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linejoin="round" viewBox="0 0 24 24"><path d="M6 4h12v17l-6-4-6 4z"/></svg>
            </div>
        </section>

        <% if (dbError != null) { %>
            <div class="mt-6 p-4 rounded-xl bg-red-50 text-red-700 text-sm">Database error: <%= esc(dbError) %></div>
        <% } %>

        <% if (!savedJobs.isEmpty()) { %>
            <div class="card mt-5 p-3 flex flex-wrap items-center gap-3">
                <input id="savedSearch" type="text" placeholder="Search by job or company" aria-label="Search saved jobs" class="w-full sm:w-72 px-4 py-2.5 text-sm border border-slate-200 rounded-xl outline-none focus:border-brand-500">
                <a href="<%= ctx %>/homepage.jsp#jobs" class="sm:ml-auto px-5 py-2.5 rounded-xl bg-brand-500 hover:bg-brand-600 text-white text-sm font-semibold transition">Browse jobs</a>
            </div>
        <% } %>

        <div id="savedEmpty" class="<%= savedJobs.isEmpty() ? "" : "hidden " %>card mt-5 py-16 px-6 text-center">
            <p class="font-bold">No saved jobs</p>
            <p class="text-sm text-slate-500 mt-1">Tap the bookmark on a job to keep it here for later.</p>
            <a href="<%= ctx %>/homepage.jsp#jobs" class="inline-block mt-4 px-6 py-2.5 rounded-xl bg-brand-500 hover:bg-brand-600 text-white text-sm font-semibold transition">Browse jobs</a>
        </div>

        <div id="savedList" class="mt-5 grid lg:grid-cols-2 gap-5">
        <% for (Map<String, Object> sj : savedJobs) {
               int sjId = (Integer) sj.get("jobId");
               String company = val(sj.get("company")).isEmpty() ? "Independent employer" : val(sj.get("company"));
               java.sql.Timestamp savedAt = (java.sql.Timestamp) sj.get("savedDate");
               boolean alreadyApplied = appliedJobIds.contains(sjId);
        %>
            <article class="saved-card card flex flex-col p-6 hover:!border-brand-500 hover:shadow-xl hover:-translate-y-1 transition"
                     data-search="<%= esc(val(sj.get("title"))).toLowerCase() %> <%= esc(company).toLowerCase() %>">
                <div class="flex items-start justify-between gap-4">
                    <div class="flex items-center gap-3 min-w-0">
                        <span class="w-11 h-11 rounded-xl bg-brand-500 text-white grid place-items-center font-bold shrink-0"><%= esc(company.substring(0, 1).toUpperCase()) %></span>
                        <div class="min-w-0">
                            <h2 class="font-bold truncate"><%= esc(val(sj.get("title"))) %></h2>
                            <p class="text-sm text-slate-500 truncate"><%= esc(company) %></p>
                        </div>
                    </div>
                    <span class="px-3 py-1 rounded-full text-xs font-semibold shrink-0 bg-brand-50 text-brand-700"><%= esc(typeLabel(val(sj.get("type")))) %></span>
                </div>

                <p class="mt-4 text-sm text-slate-600 clamp-2"><%= esc(val(sj.get("description"))) %></p>
                <p class="mt-4 text-sm font-bold"><%= esc(salaryText((BigDecimal) sj.get("salary"))) %></p>
                <p class="mt-1 flex flex-wrap gap-x-4 text-xs text-slate-500">
                    <% if (!val(sj.get("address")).isEmpty()) { %><span><%= esc(val(sj.get("address"))) %></span><% } %>
                    <% if (savedAt != null) { %><span>Saved <%= esc(dayFmt.format(savedAt)) %></span><% } %>
                </p>

                <div class="mt-auto pt-5 flex items-center gap-2">
                    <% if (alreadyApplied) { %>
                        <span class="px-5 py-2.5 rounded-xl bg-slate-100 text-slate-600 text-sm font-semibold">Applied</span>
                    <% } else { %>
                        <a href="<%= ctx %>/ApplyServlet?jobId=<%= sjId %>" class="px-6 py-2.5 rounded-xl bg-brand-500 hover:bg-brand-600 text-white text-sm font-semibold transition">Apply now</a>
                    <% } %>
                    <button type="button" class="remove-saved ml-auto px-4 py-2.5 rounded-xl text-slate-500 hover:text-red-600 hover:bg-red-50 text-sm font-semibold transition" data-id="<%= sjId %>">Remove</button>
                </div>
            </article>
        <% } %>
        </div>

        <div id="savedNoMatch" class="hidden card mt-5 py-14 text-center text-sm text-slate-500">No saved jobs match your search.</div>
        <div id="savedPagerBar" class="hidden mt-6 flex flex-col sm:flex-row items-center justify-between gap-3">
            <p id="savedInfo" class="text-xs text-slate-500"></p>
            <nav id="savedPager" class="flex flex-wrap items-center gap-1.5" aria-label="Saved job pages"></nav>
        </div>
    </main>

    <div id="toastHost" class="fixed bottom-6 left-1/2 -translate-x-1/2 z-50"></div>

    <script>
        function $(id) { return document.getElementById(id); }
        var CTX = '<%= ctx %>';
        var PAGE = 6, page = 1, q = '';

        function toast(msg) {
            var el = document.createElement('div');
            el.className = 'bg-ink text-white text-sm font-medium px-4 py-2.5 rounded-xl shadow-xl';
            el.textContent = msg;
            $('toastHost').appendChild(el);
            setTimeout(function () { el.remove(); }, 2600);
        }

        function cards() { return Array.prototype.slice.call(document.querySelectorAll('.saved-card')); }

        function btn(label, target, active, disabled) {
            var cls = 'min-w-[2.25rem] h-9 px-3 rounded-lg text-sm font-semibold border transition ' +
                (active ? 'bg-brand-500 border-brand-500 text-white' : 'bg-white border-slate-200 text-slate-600 hover:border-brand-500') +
                ' disabled:opacity-40 disabled:pointer-events-none';
            return '<button type="button" class="pg ' + cls + '" data-page="' + target + '"' + (disabled ? ' disabled' : '') + (active ? ' aria-current="page"' : '') + '>' + label + '</button>';
        }

        function draw() {
            var all = cards();
            var list = all.filter(function (c) { return !q || c.dataset.search.indexOf(q) > -1; });
            var total = Math.max(1, Math.ceil(list.length / PAGE));
            if (page > total) page = total;
            all.forEach(function (c) { c.classList.add('hidden'); });
            list.slice((page - 1) * PAGE, page * PAGE).forEach(function (c) { c.classList.remove('hidden'); });

            $('savedNoMatch').classList.toggle('hidden', list.length > 0 || all.length === 0);
            $('savedPagerBar').classList.toggle('hidden', list.length <= PAGE);
            if (list.length <= PAGE) return;

            var from = (page - 1) * PAGE + 1, to = Math.min(page * PAGE, list.length);
            $('savedInfo').textContent = 'Showing ' + from + ' to ' + to + ' of ' + list.length + ' saved jobs';
            var nums = [];
            for (var p = 1; p <= total; p++) {
                if (p === 1 || p === total || Math.abs(p - page) <= 1) nums.push(p);
                else if (nums[nums.length - 1] !== '...') nums.push('...');
            }
            var html = btn('Prev', page - 1, false, page === 1);
            nums.forEach(function (n) { html += n === '...' ? '<span class="px-1 text-slate-400">...</span>' : btn(n, n, n === page, false); });
            html += btn('Next', page + 1, false, page === total);
            $('savedPager').innerHTML = html;
        }

        $('savedPager').addEventListener('click', function (e) {
            var b = e.target.closest('.pg');
            if (!b) return;
            page = +b.dataset.page;
            draw();
            $('savedList').scrollIntoView({behavior: 'smooth', block: 'start'});
        });
        if ($('savedSearch')) $('savedSearch').addEventListener('input', function () { q = this.value.trim().toLowerCase(); page = 1; draw(); });

        /* remove a saved job (uses your existing SaveJobServlet, which toggles save on and off) */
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
                var left = cards().length;
                $('savedCount').textContent = left;
                $('savedEmpty').classList.toggle('hidden', left > 0);
                draw();
                toast('Removed from saved jobs');
            }).catch(function () { b.disabled = false; toast('Could not reach the server'); });
        });

        draw();
    </script>
</body>
</html>
