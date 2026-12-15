<%--
    Document   : dashboard (job seeker = profile page)
    Place at   : webapp/jobSeeker/dashboard.jsp
--%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.*"%>
<%@page import="com.mycompany.jobboardapplication.model.User"%>
<%@page import="com.mycompany.jobboardapplication.dao.SeekerDAO"%>
<%!
    String esc(String s) {
        if (s == null) return "";
        return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\"", "&quot;");
    }
    String val(Object o) { return o == null ? "" : String.valueOf(o); }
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
    int[] counts = {0, 0, 0, 0}; // applications, pending, accepted, saved
    String dbError = null;
    try {
        SeekerDAO dao = new SeekerDAO();
        profile = dao.getProfile(uid);
        counts = dao.getCounts(uid);
    } catch (Exception e) {
        dbError = e.getMessage();
    }

    String username = val(loggedInUser.getUsername());
    String fullname = profile == null ? "" : val(profile.get("fullname"));
    String displayName = fullname.isEmpty() ? username : fullname;
    String email = profile == null ? val(loggedInUser.getEmail()) : val(profile.get("email"));
    String phone = profile == null ? "" : val(profile.get("phone"));
    String education = profile == null ? "" : val(profile.get("educationLevel"));
    String experience = profile == null ? "" : val(profile.get("workExperience"));
    boolean hasResume = profile != null && !val(profile.get("resume")).trim().isEmpty();
    String initial = displayName.isEmpty() ? "U" : displayName.substring(0, 1).toUpperCase();

    String msg = request.getParameter("msg");
    String msgText = null;
    boolean msgBad = false;
    if ("saved".equals(msg)) msgText = "Your profile was saved.";
    else if ("invalid".equals(msg)) { msgText = "Please check your details. Your name is required."; msgBad = true; }
    else if ("error".equals(msg)) { msgText = "Something went wrong. Please try again."; msgBad = true; }

    String[][] activity = {
        {"Applications sent", "" + counts[0], "/jobSeeker/applications.jsp"},
        {"Waiting for reply", "" + counts[1], "/jobSeeker/applications.jsp?status=PENDING"},
        {"Accepted", "" + counts[2], "/jobSeeker/applications.jsp?status=ACCEPTED"},
        {"Saved jobs", "" + counts[3], "/jobSeeker/savedJobs.jsp"}
    };
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>My Profile - JobBoard</title>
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
        .field { width: 100%; padding: .7rem .9rem; font-size: .875rem; border: 1px solid #e2e8f0; border-radius: .75rem; outline: none; transition: border-color .15s, box-shadow .15s; }
        .field:focus { border-color: #2F5BFF; box-shadow: 0 0 0 3px rgba(47,91,255,.12); }
        .field[readonly] { background: #f8fafc; color: #64748b; }
        .label { display: block; font-size: .875rem; font-weight: 600; margin-bottom: .375rem; }
        @keyframes rise { from { opacity: 0; transform: translateY(12px); } to { opacity: 1; transform: none; } }
        .blob { position: absolute; border-radius: 9999px; background: #2F5BFF; filter: blur(60px); opacity: .22; animation: drift 10s ease-in-out infinite alternate; }
        @keyframes drift { to { transform: translate(40px, 25px) scale(1.2); } }
        .floaty { animation: floaty 5s ease-in-out infinite; }
        @keyframes floaty { 50% { transform: translateY(-12px) rotate(3deg); } }
        .caret { display: inline-block; width: 2px; height: 1em; margin-left: 3px; background: #2F5BFF; vertical-align: -.15em; animation: blink 1s steps(1) infinite; }
        @keyframes blink { 50% { opacity: 0; } }
        .live { animation: ping 1.6s ease-out infinite; }
        @keyframes ping { from { box-shadow: 0 0 0 0 rgba(47,91,255,.5); } to { box-shadow: 0 0 0 8px rgba(47,91,255,0); } }
        :focus-visible { outline: 2px solid #2F5BFF; outline-offset: 2px; }
        @media (prefers-reduced-motion: reduce) { *, *::before, *::after { animation: none !important; transition: none !important; } }
    </style>
</head>
<body class="bg-slate-50 text-ink font-sans antialiased">

    <jsp:include page="_nav.jsp"><jsp:param name="active" value="profile"/></jsp:include>

    <main class="max-w-6xl mx-auto px-4 py-10">

        <section class="card relative overflow-hidden isolate px-7 py-10 md:px-10 !rounded-3xl" style="background:linear-gradient(120deg,#fff 30%,#DCE6FF)">
            <div class="blob -z-10 w-64 h-64 -top-24 right-10"></div>
            <div class="blob -z-10 w-56 h-56 -bottom-28 right-72" style="animation-delay:-6s"></div>
            <p id="greet" class="text-sm font-semibold text-brand-600">Hello</p>
            <h1 class="mt-1 text-3xl md:text-4xl font-extrabold tracking-tight break-words"><%= esc(displayName) %></h1>
            <p class="mt-2 text-slate-600 min-h-[1.5rem]"><span id="typed"></span><span class="caret"></span></p>
            <a href="<%= ctx %>/homepage.jsp#jobs" class="inline-block mt-5 px-6 py-3 rounded-xl bg-brand-500 hover:bg-brand-600 hover:-translate-y-0.5 text-white text-sm font-semibold shadow-lg shadow-brand-500/30 transition">Browse jobs</a>
            <!-- floating briefcase -->
            <div class="floaty hidden md:grid absolute right-16 top-1/2 -mt-14 w-28 h-28 place-items-center rounded-3xl bg-white shadow-xl text-brand-500" aria-hidden="true">
                <svg class="w-14 h-14" fill="none" stroke="currentColor" stroke-width="1.6" viewBox="0 0 24 24"><rect x="3" y="7" width="18" height="13" rx="3"/><path d="M9 7V5a1 1 0 011-1h4a1 1 0 011 1v2M3 12h18"/></svg>
            </div>
        </section>

        <nav class="mt-5 grid grid-cols-2 lg:grid-cols-4 gap-4" aria-label="Your activity">
            <% for (String[] a : activity) { %>
                <a href="<%= ctx + a[2] %>" class="card group p-5 hover:-translate-y-1 hover:shadow-xl hover:!border-brand-500 transition">
                    <span class="flex items-center justify-between text-sm font-medium text-slate-500"><%= a[0] %>
                        <span class="text-brand-500 group-hover:translate-x-1 transition">&rsaquo;</span></span>
                    <span class="count block mt-2 text-3xl font-extrabold group-hover:text-brand-600"><%= a[1] %></span>
                </a>
            <% } %>
        </nav>

        <% if (dbError != null) { %>
            <div class="mt-6 p-4 rounded-xl bg-red-50 text-red-700 text-sm">Database error: <%= esc(dbError) %></div>
        <% } %>
        <% if (msgText != null) { %>
            <div id="flash" class="mt-6 p-4 rounded-xl text-sm flex justify-between gap-4 <%= msgBad ? "bg-red-50 text-red-700" : "bg-brand-50 text-brand-700" %>">
                <span><%= msgText %></span>
                <button type="button" id="flashClose" aria-label="Dismiss">&times;</button>
            </div>
        <% } %>

        <div class="mt-8 grid lg:grid-cols-3 gap-5 items-start">
            <aside class="space-y-5">
                <section class="card p-6">
                    <div class="flex items-center gap-4">
                        <span class="ring-4 ring-brand-100 w-14 h-14 shrink-0 rounded-full bg-brand-500 text-white grid place-items-center text-xl font-bold"><%= esc(initial) %></span>
                        <div class="min-w-0">
                            <p id="pName" class="font-bold text-lg truncate"><%= esc(displayName) %></p>
                            <p class="text-sm text-slate-500 truncate"><%= esc(email) %></p>
                        </div>
                    </div>
                    <dl class="mt-5 pt-5 border-t border-slate-100 space-y-3 text-sm">
                        <div class="flex justify-between gap-4"><dt class="text-slate-500">Phone</dt><dd id="pPhone" class="font-semibold truncate"></dd></div>
                        <div class="flex justify-between gap-4"><dt class="text-slate-500">Education</dt><dd id="pEdu" class="font-semibold truncate"></dd></div>
                        <div class="flex justify-between gap-4"><dt class="text-slate-500">Resume</dt><dd class="font-semibold"><%= hasResume ? "On file" : "Not added" %></dd></div>
                    </dl>
                </section>

                <section class="card p-6">
                    <h2 class="font-bold flex items-center gap-2"><span class="live w-2 h-2 rounded-full bg-brand-500"></span>Career tip</h2>
                    <p id="tip" class="mt-3 text-sm text-slate-600 min-h-[3.75rem]">Keep your profile updated so employers can find you.</p>
                </section>
            </aside>

            <form id="profileForm" action="<%= ctx %>/UpdateProfileServlet" method="post" class="card lg:col-span-2 p-6 sm:p-8 space-y-5">
                <h2 class="text-lg font-bold">Edit details</h2>
                <div class="grid sm:grid-cols-2 gap-5">
                    <div><label class="label" for="username">Username</label>
                        <input id="username" type="text" value="<%= esc(username) %>" readonly class="field"></div>
                    <div><label class="label" for="email">Email</label>
                        <input id="email" type="text" value="<%= esc(email) %>" readonly class="field"></div>
                    <div><label class="label" for="fullname">Full name</label>
                        <input id="fullname" type="text" name="fullname" required maxlength="100" value="<%= esc(fullname) %>" class="field"></div>
                    <div><label class="label" for="phone">Phone number <span class="font-normal text-slate-400">(optional)</span></label>
                        <input id="phone" type="text" name="phone" maxlength="20" value="<%= esc(phone) %>" class="field"></div>
                </div>
                <div><label class="label" for="educationLevel">Education level <span class="font-normal text-slate-400">(optional)</span></label>
                    <input id="educationLevel" type="text" name="educationLevel" maxlength="50" list="eduList" placeholder="e.g. Diploma" value="<%= esc(education) %>" class="field">
                    <datalist id="eduList">
                        <option value="SPM"></option><option value="Certificate"></option><option value="Diploma"></option>
                        <option value="Bachelor's Degree"></option><option value="Master's Degree"></option><option value="PhD"></option>
                    </datalist>
                </div>
                <div><label class="label" for="workExperience">Work experience <span class="font-normal text-slate-400">(optional)</span></label>
                    <textarea id="workExperience" name="workExperience" rows="7" maxlength="5000" placeholder="Where you worked, what you did, and for how long." class="field resize-y"><%= esc(experience) %></textarea>
                </div>
                <div class="pt-5 border-t border-slate-100 flex justify-end">
                    <button id="profileSave" type="submit" class="px-7 py-3 rounded-xl bg-brand-500 hover:bg-brand-600 text-white text-sm font-semibold transition">Save profile</button>
                </div>
            </form>
        </div>
    </main>

    <script>
        function $(id) { return document.getElementById(id); }

        /* the profile card updates while the person types */
        function preview() {
            $('pName').textContent = $('fullname').value.trim() || $('username').value;
            $('pPhone').textContent = $('phone').value.trim() || 'Not added';
            $('pEdu').textContent = $('educationLevel').value.trim() || 'Not added';
        }
        ['fullname', 'phone', 'educationLevel'].forEach(function (id) { $(id).addEventListener('input', preview); });
        preview();

        var hr = new Date().getHours();
        $('greet').textContent = hr < 12 ? 'Good morning' : hr < 18 ? 'Good afternoon' : 'Good evening';
        var calm = window.matchMedia('(prefers-reduced-motion: reduce)').matches;

        /* typing line, like the homepage */
        var phrases = ['Your next role is already listed.', 'Find work that fits your life.', 'A fresh profile gets you noticed.'], p = 0, c = 0, back = false;
        (function type() {
            if (calm) { $('typed').textContent = phrases[0]; return; }
            c += back ? -1 : 1;
            $('typed').textContent = phrases[p].slice(0, c);
            var wait = back ? 25 : 55;
            if (!back && c === phrases[p].length) { back = true; wait = 2000; }
            else if (back && c === 0) { back = false; p = (p + 1) % phrases.length; }
            setTimeout(type, wait);
        })();

        var tips = ['Keep your profile updated so employers can find you.', 'Keep your cover letter short and mention the company by name.', 'Read about the company before you apply.', 'Practise common interview questions.'], t = 0;
        setInterval(function () { t = (t + 1) % tips.length; $('tip').textContent = tips[t]; }, 6000);

        /* numbers count up */
        document.querySelectorAll('.count').forEach(function (el) {
            var to = +el.textContent, start = performance.now();
            if (calm) return;
            (function tick(now) {
                var k = Math.max(0, Math.min((now - start) / 900, 1));
                el.textContent = Math.round(to * k);
                if (k < 1) requestAnimationFrame(tick);
            })(start);
        });

        if ($('flash')) {
            history.replaceState(null, '', location.pathname);
            $('flashClose').addEventListener('click', function () { $('flash').remove(); });
            setTimeout(function () { if ($('flash')) $('flash').remove(); }, 5000);
        }

        $('profileForm').addEventListener('submit', function () {
            var b = $('profileSave');
            setTimeout(function () { b.disabled = true; b.textContent = 'Saving...'; }, 0);
        });
    </script>
</body>
</html>
