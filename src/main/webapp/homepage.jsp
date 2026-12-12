<%-- 
    Document   : homepage
    Author     : Muhammad Danish
    Jobs, saved jobs and applied jobs now come from the database.
    Job list shows 6 jobs per page with numbered pagination.
--%>

<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.*, java.math.BigDecimal" %>
<%@ page import="com.mycompany.jobboardapplication.model.User" %>
<%@ page import="com.mycompany.jobboardapplication.dao.JobDAO" %>
<%@ page import="com.mycompany.jobboardapplication.dao.SavedJobDAO" %>
<%@ page import="com.mycompany.jobboardapplication.dao.ApplicationDAO" %>
<%!
    String h(String s) {
        if (s == null) return "";
        return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\"", "&quot;");
    }

    // JSON string literal that is also safe inside a <script> block
    String js(String s) {
        if (s == null) return "\"\"";
        StringBuilder sb = new StringBuilder("\"");
        for (int i = 0; i < s.length(); i++) {
            char c = s.charAt(i);
            switch (c) {
                case '"': sb.append("\\\""); break;
                case '\\': sb.append("\\\\"); break;
                case '\n': sb.append("\\n"); break;
                case '\r': sb.append("\\r"); break;
                case '\t': sb.append("\\t"); break;
                case '<': sb.append("\\u003c"); break;
                case '>': sb.append("\\u003e"); break;
                case '&': sb.append("\\u0026"); break;
                default:
                    if (c < 0x20 || c == 0x2028 || c == 0x2029) sb.append(String.format("\\u%04x", (int) c));
                    else sb.append(c);
            }
        }
        return sb.append('"').toString();
    }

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
%>
<%
    User loggedInUser = (User) session.getAttribute("loggedInUser");
    if (loggedInUser == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    String uname = loggedInUser.getUsername() == null ? "User" : loggedInUser.getUsername();
    String initial = uname.length() > 0 ? uname.substring(0, 1).toUpperCase() : "U";
    String role = loggedInUser.getUserType() == null ? "JOB_SEEKER" : loggedInUser.getUserType();
    boolean isEmployer = "EMPLOYER".equalsIgnoreCase(role);
    boolean isAdmin = "ADMIN".equalsIgnoreCase(role);

    String email = loggedInUser.getEmail() == null ? "" : loggedInUser.getEmail();
    String phone = loggedInUser.getPhoneNumber();
    if (phone == null || phone.trim().isEmpty()) {
        phone = "Not provided";
    }

    // ---------- DASHBOARD PAGES: change the file names here if yours are different ----------
    String ctx = request.getContextPath();
    String roleLabel;
    String dashboardLabel;
    String dashboardUrl;
    if (isAdmin) {
        roleLabel = "Admin";
        dashboardLabel = "Admin dashboard";
        dashboardUrl = ctx + "/admin/dashboard.jsp";
    } else if (isEmployer) {
        roleLabel = "Employer";
        dashboardLabel = "Employer dashboard";
        dashboardUrl = ctx + "/employer/dashboard.jsp";
    } else {
        roleLabel = "Job seeker";
        dashboardLabel = "My dashboard";
        dashboardUrl = ctx + "/jobSeeker/dashboard.jsp";
    }

    // ---------- JOBS FROM THE DATABASE ----------
    List<Map<String, Object>> jobs = new ArrayList<>();
    Set<Integer> savedIds = new HashSet<>();
    Set<Integer> appliedIds = new HashSet<>();
    String dbError = null;
    try {
        jobs = new JobDAO().getAllJobs();
        if ("JOB_SEEKER".equalsIgnoreCase(role)) {
            savedIds = new SavedJobDAO().getSavedJobIds(loggedInUser.getUserId());
            appliedIds = new ApplicationDAO().getAppliedJobIds(loggedInUser.getUserId());
        }
    } catch (Exception e) {
        dbError = e.getMessage();
    }

    Set<String> companies = new LinkedHashSet<>();
    StringBuilder jobsJson = new StringBuilder("[");
    for (int i = 0; i < jobs.size(); i++) {
        Map<String, Object> j = jobs.get(i);
        int id = (Integer) j.get("jobId");
        BigDecimal sal = (BigDecimal) j.get("salary");
        String company = (String) j.get("company");
        companies.add(company);
        if (i > 0) jobsJson.append(',');
        jobsJson.append("{\"id\":").append(id)
                .append(",\"title\":").append(js((String) j.get("title")))
                .append(",\"company\":").append(js(company))
                .append(",\"type\":").append(js(typeLabel((String) j.get("type"))))
                .append(",\"salary\":").append(sal == null ? "null" : sal.toPlainString())
                .append(",\"desc\":").append(js((String) j.get("description")))
                .append(",\"saved\":").append(savedIds.contains(id))
                .append(",\"applied\":").append(appliedIds.contains(id))
                .append('}');
    }
    jobsJson.append(']');

    // ---------- CAREER TIPS (different for employers and everyone else) ----------
    String tipsTitle;
    String tipsSub;
    String[][] tips;
    if (isEmployer) {
        tipsTitle = "Tips to hire the right people";
        tipsSub = "Simple steps that help your job post attract better applicants.";
        tips = new String[][] {
            {"Write a clear job title", "Use the title people actually search for, not an internal name."},
            {"Be open about salary", "Showing a salary range gets you more and better applications."},
            {"Describe the real work", "Explain what a normal day looks like and what skills matter most."},
            {"Reply quickly", "Good candidates apply to many jobs. A fast answer keeps them interested."}
        };
    } else {
        tipsTitle = "Tips to land the job";
        tipsSub = "Simple steps that help your application stand out.";
        tips = new String[][] {
            {"Write a clear cover letter", "Keep it short and explain why you fit the role. Mention the company by name."},
            {"Keep your profile updated", "Add your latest skills and experience so employers can find you."},
            {"Research the company", "Read about what they do before you apply. It helps a lot in interviews."},
            {"Prepare for the interview", "Practise common questions and have a few of your own ready to ask."}
        };
    }
    String[] tipIcons = {
        "<path stroke-linecap='round' stroke-linejoin='round' d='M7 3h7l5 5v13H7zM14 3v5h5M10 13h6M10 17h6'/>",
        "<circle cx='12' cy='8' r='4'/><path stroke-linecap='round' d='M4 21c0-4 4-6 8-6s8 2 8 6'/>",
        "<circle cx='11' cy='11' r='7'/><path stroke-linecap='round' d='M21 21l-4-4'/>",
        "<path stroke-linecap='round' stroke-linejoin='round' d='M4 5h16v11H9l-5 4z'/>"
    };
%>

<!DOCTYPE html>
<html lang="en" class="scroll-smooth">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Homepage - Job Board</title>
        <link rel="preconnect" href="https://fonts.googleapis.com">
        <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
        <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet">
        <script src="https://cdn.tailwindcss.com"></script>
        <script>
            tailwind.config = {
                theme: {
                    extend: {
                        fontFamily: {sans: ['"Plus Jakarta Sans"', 'system-ui', 'sans-serif']},
                        colors: {
                            ink: '#0E1A2B',
                            brand: {50: '#EEF3FF', 100: '#DCE6FF', 500: '#2F5BFF', 600: '#2149E0', 700: '#1A3AB8'},
                            mint: '#16B67A'
                        }
                    }
                }
            };
        </script>
        <style>
            body { font-family: 'Plus Jakarta Sans', system-ui, sans-serif; }
            .hero-bg {
                background:
                    radial-gradient(900px 400px at 85% -10%, rgba(47, 91, 255, .35), transparent 60%),
                    radial-gradient(600px 300px at 0% 100%, rgba(22, 182, 122, .18), transparent 60%),
                    #0E1A2B;
            }
            @keyframes floaty { 0%, 100% { transform: translateY(0); } 50% { transform: translateY(-12px); } }
            @keyframes pulse-ring { 0% { box-shadow: 0 0 0 0 rgba(22,182,122,.6); } 100% { box-shadow: 0 0 0 10px rgba(22,182,122,0); } }
            @keyframes rise { from { opacity: 0; transform: translateY(14px); } to { opacity: 1; transform: none; } }
            @keyframes marquee { from { transform: translateX(0); } to { transform: translateX(-50%); } }
            @keyframes toastin { from { opacity: 0; transform: translate(-50%, 16px); } to { opacity: 1; transform: translate(-50%, 0); } }
            .floaty { animation: floaty 6s ease-in-out infinite; }
            .floaty.d2 { animation-delay: -2s; }
            .floaty.d3 { animation-delay: -4s; }
            .live-dot { animation: pulse-ring 1.6s ease-out infinite; }
            .job-card { animation: rise .45s ease backwards; }
            .marquee-track { animation: marquee 32s linear infinite; width: max-content; }
            .marquee:hover .marquee-track { animation-play-state: paused; }
            .toast { animation: toastin .3s ease both; }
            .clamp-2 { display: -webkit-box; -webkit-line-clamp: 2; -webkit-box-orient: vertical; overflow: hidden; }
            :focus-visible { outline: 2px solid #2F5BFF; outline-offset: 2px; }
            @keyframes blink { 50% { opacity: 0; } }
            @keyframes drift { from { transform: translate(0, 0) scale(1); } to { transform: translate(40px, -30px) scale(1.2); } }
            .caret { display: inline-block; width: 3px; height: .95em; margin-left: 4px; background: #7DD3FC; vertical-align: -0.1em; animation: blink 1s steps(1) infinite; }
            .blob { position: absolute; border-radius: 9999px; filter: blur(70px); opacity: .45; animation: drift 14s ease-in-out infinite alternate; pointer-events: none; }
            .reveal { opacity: 0; }
            .reveal.in { opacity: 1; animation: rise .7s ease both; }
            .hc { transition: opacity .5s ease; }
            .hc.out { opacity: 0; }
            @media (prefers-reduced-motion: reduce) {
                *, *::before, *::after { animation: none !important; transition: none !important; scroll-behavior: auto !important; }
            }
        </style>
    </head>
    <body class="bg-slate-50 text-ink antialiased">
        <div id="progress" class="fixed top-0 left-0 h-[3px] bg-brand-500 z-[60]" style="width:0"></div>

        <!-- NAVBAR -->
        <header class="sticky top-0 z-40 bg-white/85 backdrop-blur border-b border-slate-200">
            <div class="max-w-6xl mx-auto px-4 h-16 flex items-center justify-between">
                <a href="#top" class="flex items-center gap-2">
                    <span class="w-8 h-8 rounded-lg bg-brand-500 text-white grid place-items-center font-extrabold">J</span>
                    <span class="text-lg font-extrabold tracking-tight">JobBoard</span>
                </a>

                <nav class="hidden md:flex items-center gap-8 text-sm font-medium text-slate-600">
                    <a href="#jobs" class="hover:text-brand-600 transition">Find jobs</a>
                    <a href="#tips" class="hover:text-brand-600 transition">Career tips</a>
                    <a href="#how" class="hover:text-brand-600 transition">How it works</a>
                    <a href="<%= dashboardUrl %>" class="hover:text-brand-600 transition">Dashboard</a>
                    <a href="#contact" class="hover:text-brand-600 transition">Contact</a>
                </nav>

                <div class="flex items-center gap-3">
                    <a id="savedLink" href="#jobs" class="hidden sm:flex items-center gap-1.5 text-sm font-medium text-slate-600 hover:text-brand-600" title="Show only my saved jobs">
                        Saved
                        <span id="savedCount" class="min-w-[1.4rem] text-center text-xs font-bold bg-brand-50 text-brand-600 rounded-full px-1.5 py-0.5">0</span>
                    </a>

                    <div class="relative">
                        <button id="profileBtn" class="flex items-center gap-2 pl-1 pr-3 py-1 rounded-full border border-slate-200 hover:border-slate-300 bg-white transition" aria-haspopup="true" aria-expanded="false">
                            <span class="w-8 h-8 rounded-full bg-brand-500 text-white grid place-items-center text-sm font-bold"><%= h(initial) %></span>
                            <span class="hidden sm:block text-sm font-semibold"><%= h(uname) %></span>
                        </button>
                        <div id="profileMenu" class="hidden absolute right-0 mt-2 w-72 bg-white rounded-xl shadow-xl border border-slate-200 overflow-hidden">
                            <div class="p-4 border-b border-slate-100">
                                <div class="flex items-center gap-3">
                                    <span class="w-11 h-11 rounded-full bg-brand-500 text-white grid place-items-center font-bold"><%= h(initial) %></span>
                                    <div class="min-w-0">
                                        <p class="font-semibold truncate"><%= h(uname) %></p>
                                        <span class="inline-block mt-0.5 px-2 py-0.5 text-xs rounded-full bg-brand-50 text-brand-700 font-semibold"><%= roleLabel %></span>
                                    </div>
                                </div>
                                <p class="mt-4 text-xs text-slate-500">Email</p>
                                <p class="text-sm break-all"><%= h(email) %></p>
                                <p class="mt-2 text-xs text-slate-500">Phone</p>
                                <p class="text-sm"><%= h(phone) %></p>
                            </div>
                            <div class="p-2">
                                <a href="<%= dashboardUrl %>"
                                   class="flex items-center gap-3 px-3 py-2.5 rounded-lg text-sm font-semibold hover:bg-brand-50 hover:text-brand-700 transition">
                                    <svg class="w-5 h-5" fill="none" stroke="currentColor" stroke-width="2" viewBox="0 0 24 24" aria-hidden="true"><rect x="3" y="3" width="7" height="7" rx="1.5"/><rect x="14" y="3" width="7" height="7" rx="1.5"/><rect x="3" y="14" width="7" height="7" rx="1.5"/><rect x="14" y="14" width="7" height="7" rx="1.5"/></svg>
                                    <%= dashboardLabel %>
                                </a>
                                <a href="<%= request.getContextPath() %>/LogoutServlet"
                                   class="flex items-center gap-3 px-3 py-2.5 rounded-lg text-sm font-semibold text-red-600 hover:bg-red-50 transition">
                                    <svg class="w-5 h-5" fill="none" stroke="currentColor" stroke-width="2" viewBox="0 0 24 24" aria-hidden="true"><path stroke-linecap="round" stroke-linejoin="round" d="M15 17l5-5-5-5M20 12H9M9 4H5a1 1 0 00-1 1v14a1 1 0 001 1h4"/></svg>
                                    Logout
                                </a>
                            </div>
                        </div>
                    </div>

                    <button id="menuBtn" class="md:hidden p-2 rounded-lg hover:bg-slate-100" aria-label="Open menu">
                        <svg class="w-6 h-6" fill="none" stroke="currentColor" stroke-width="2" viewBox="0 0 24 24"><path stroke-linecap="round" d="M4 7h16M4 12h16M4 17h16"/></svg>
                    </button>
                </div>
            </div>
            <div id="mobileMenu" class="hidden md:hidden border-t border-slate-200 bg-white px-4 py-3 space-y-2 text-sm font-medium">
                <a href="#jobs" class="block py-1.5">Find jobs</a>
                <a href="#tips" class="block py-1.5">Career tips</a>
                <a href="#how" class="block py-1.5">How it works</a>
                <a href="<%= dashboardUrl %>" class="block py-1.5 font-semibold text-brand-600"><%= dashboardLabel %></a>
                <a href="#contact" class="block py-1.5">Contact</a>
            </div>
        </header>

        <main id="top">

            <!-- HERO BANNER -->
            <section class="hero-bg text-white relative overflow-hidden isolate">
                <div class="blob -z-10 w-80 h-80 bg-brand-500 -top-20 right-10"></div>
                <div class="blob -z-10 w-72 h-72 bg-mint bottom-0 left-0" style="animation-delay:-6s"></div>
                <div class="max-w-6xl mx-auto px-4 pt-14 pb-16 lg:pt-20 lg:pb-24 grid lg:grid-cols-2 gap-12 items-center">
                    <div>
                        <span class="inline-flex items-center gap-2 text-xs font-semibold bg-white/10 border border-white/15 rounded-full px-3 py-1.5">
                            <span class="live-dot w-2 h-2 rounded-full bg-mint"></span>
                            <span id="liveText">New jobs added today</span>
                        </span>

                        <h1 class="mt-5 text-4xl sm:text-5xl font-extrabold leading-[1.1] tracking-tight">
                            Welcome back
                            <span class="block mt-2 min-h-[2.4em] bg-gradient-to-r from-sky-300 to-emerald-300 bg-clip-text text-transparent">
                                <span id="typed"></span><span class="caret"></span>
                            </span>
                        </h1>

                        <p class="mt-4 text-slate-300 max-w-lg">
                            <% if (isEmployer) { %>Post a role, reach thousands of qualified candidates, and manage every applicant in one place.<% } else if (isAdmin) { %>Review listings, manage users, and keep an eye on activity across the platform.<% } else { %>Search hundreds of openings from verified companies, save the ones you like, and apply in a few clicks.<% } %>
                        </p>

                        <!-- Search -->
                        <form id="heroSearch" class="mt-8 bg-white rounded-2xl p-2 shadow-2xl flex flex-col sm:flex-row gap-2 text-ink" autocomplete="off">
                            <label class="flex-1 flex items-center gap-2 px-3 rounded-xl hover:bg-slate-50">
                                <svg class="w-5 h-5 text-slate-400" fill="none" stroke="currentColor" stroke-width="2" viewBox="0 0 24 24"><circle cx="11" cy="11" r="7"/><path stroke-linecap="round" d="M21 21l-4-4"/></svg>
                                <input id="qInput" type="text" placeholder="Job title or company" class="w-full py-3 bg-transparent outline-none text-sm" aria-label="Job title or company">
                            </label>
                            <button type="submit" class="bg-brand-500 hover:bg-brand-600 active:scale-[.98] transition text-white font-semibold text-sm px-6 py-3 rounded-xl">
                                Search jobs
                            </button>
                        </form>

                        <p class="mt-4 text-sm text-slate-400">
                            Popular:
                            <button type="button" class="pop underline-offset-4 hover:underline text-slate-200 ml-1">Developer</button>,
                            <button type="button" class="pop underline-offset-4 hover:underline text-slate-200">Designer</button>,
                            <button type="button" class="pop underline-offset-4 hover:underline text-slate-200">Marketing</button>,
                            <button type="button" class="pop underline-offset-4 hover:underline text-slate-200">Analyst</button>
                        </p>
                    </div>

                    <!-- Floating preview cards (filled from the real jobs) -->
                    <div class="relative hidden lg:block h-[420px]">
                        <div id="hc0" class="hc floaty absolute top-0 left-6 w-72 bg-white text-ink rounded-2xl p-4 shadow-2xl"></div>
                        <div id="hc1" class="hc floaty d2 absolute top-36 right-0 w-72 bg-white text-ink rounded-2xl p-4 shadow-2xl"></div>
                        <div id="hc2" class="hc floaty d3 absolute bottom-0 left-16 w-72 bg-white text-ink rounded-2xl p-4 shadow-2xl"></div>
                        <div class="floaty d2 absolute top-10 right-4 flex items-center gap-2 bg-mint text-white text-xs font-semibold rounded-full px-3 py-1.5 shadow-lg">
                            <span class="live-dot w-2 h-2 rounded-full bg-white"></span> <span id="appliedBadge">128 applied today</span>
                        </div>
                    </div>
                </div>

                <!-- Stats -->
                <div class="border-t border-white/10">
                    <div class="max-w-6xl mx-auto px-4 py-6 grid grid-cols-2 md:grid-cols-4 gap-6 text-center md:text-left">
                        <div><p class="text-3xl font-extrabold"><span class="count" data-to="<%= jobs.size() %>">0</span></p><p class="text-sm text-slate-400">Open positions</p></div>
                        <div><p class="text-3xl font-extrabold"><span class="count" data-to="<%= companies.size() %>">0</span></p><p class="text-sm text-slate-400">Hiring companies</p></div>
                        <div><p class="text-3xl font-extrabold"><span class="count" data-to="9600">0</span>+</p><p class="text-sm text-slate-400">Registered job seekers</p></div>
                        <div><p class="text-3xl font-extrabold"><span class="count" data-to="870">0</span></p><p class="text-sm text-slate-400">Hired this month</p></div>
                    </div>
                </div>
            </section>

            <!-- COMPANY MARQUEE (real companies) -->
            <% if (!companies.isEmpty()) { %>
            <section class="bg-white border-b border-slate-200 py-6 overflow-hidden marquee" aria-label="Companies hiring now">
                <div class="marquee-track flex gap-12 text-slate-400 font-bold text-lg whitespace-nowrap">
                    <% for (int rep = 0; rep < 2; rep++) {
                           for (String c : companies) { %><span><%= h(c) %></span><% }
                       } %>
                </div>
            </section>
            <% } %>

            <!-- JOB LISTINGS -->
            <section id="jobs" class="max-w-6xl mx-auto px-4 py-16 scroll-mt-16">
                <div class="flex flex-col md:flex-row md:items-end md:justify-between gap-4">
                    <div>
                        <h2 class="text-3xl font-extrabold tracking-tight">Latest job openings</h2>
                        <p class="mt-1 text-slate-600">Showing <span id="resultCount" class="font-semibold text-ink">0</span> jobs<span id="savedNote"></span>.</p>
                    </div>
                    <div class="flex gap-2">
                        <select id="typeFilter" class="text-sm bg-white border border-slate-200 rounded-lg px-3 py-2" aria-label="Job type">
                            <option value="">All job types</option>
                            <option>Full time</option><option>Part time</option><option>Contract</option><option>Internship</option><option>Freelance</option>
                        </select>
                        <select id="sortFilter" class="text-sm bg-white border border-slate-200 rounded-lg px-3 py-2" aria-label="Sort">
                            <option value="new">Newest first</option>
                            <option value="salary">Highest salary</option>
                        </select>
                    </div>
                </div>

                <% if (dbError != null) { %>
                    <div class="mt-6 p-4 rounded-xl bg-red-50 text-red-700 text-sm">Could not load jobs: <%= h(dbError) %></div>
                <% } %>

                <div id="jobGrid" class="mt-8 grid md:grid-cols-2 gap-5"></div>

                <!-- PAGINATION -->
                <nav id="pager" class="hidden mt-8 flex flex-wrap items-center justify-center gap-2" aria-label="Job pages"></nav>

                <div id="emptyState" class="hidden mt-8 text-center bg-white border border-dashed border-slate-300 rounded-2xl py-14">
                    <p id="emptyTitle" class="font-semibold">No jobs match your filters</p>
                    <p class="text-sm text-slate-500 mt-1">Try a different keyword or clear the filters.</p>
                    <button id="clearBtn" class="mt-4 text-sm font-semibold bg-brand-500 hover:bg-brand-600 text-white px-4 py-2 rounded-lg transition">Clear filters</button>
                </div>
            </section>

            <!-- CAREER TIPS -->
            <section id="tips" class="bg-white border-y border-slate-200 scroll-mt-16">
                <div class="max-w-6xl mx-auto px-4 py-16">
                    <h2 class="text-3xl font-extrabold tracking-tight"><%= tipsTitle %></h2>
                    <p class="mt-1 text-slate-600"><%= tipsSub %></p>
                    <div class="mt-8 grid sm:grid-cols-2 lg:grid-cols-4 gap-4">
                        <% for (int i = 0; i < tips.length; i++) { %>
                            <article class="tip bg-slate-50 border border-slate-200 hover:border-brand-500 hover:shadow-lg rounded-xl p-5 transition">
                                <span class="w-11 h-11 rounded-lg bg-brand-50 text-brand-600 grid place-items-center">
                                    <svg class="w-6 h-6" fill="none" stroke="currentColor" stroke-width="2" viewBox="0 0 24 24" aria-hidden="true"><%= tipIcons[i] %></svg>
                                </span>
                                <h3 class="mt-4 font-bold"><%= tips[i][0] %></h3>
                                <p class="mt-1 text-sm text-slate-600"><%= tips[i][1] %></p>
                            </article>
                        <% } %>
                    </div>
                </div>
            </section>

            <!-- HOW IT WORKS -->
            <section id="how" class="max-w-6xl mx-auto px-4 py-16 scroll-mt-16">
                <h2 class="text-3xl font-extrabold tracking-tight text-center">How it works</h2>
                <p class="mt-1 text-slate-600 text-center">Three steps from search to offer.</p>
                <div class="mt-10 grid md:grid-cols-3 gap-6">
                    <div class="bg-white rounded-2xl border border-slate-200 p-6 hover:border-brand-500 transition">
                        <span class="w-10 h-10 rounded-full bg-brand-50 text-brand-600 font-bold grid place-items-center">1</span>
                        <h3 class="mt-4 font-bold text-lg">Create your profile</h3>
                        <p class="mt-1 text-sm text-slate-600">Add your skills and experience so employers can find you.</p>
                    </div>
                    <div class="bg-white rounded-2xl border border-slate-200 p-6 hover:border-brand-500 transition">
                        <span class="w-10 h-10 rounded-full bg-brand-50 text-brand-600 font-bold grid place-items-center">2</span>
                        <h3 class="mt-4 font-bold text-lg">Search and save jobs</h3>
                        <p class="mt-1 text-sm text-slate-600">Filter by role and type, then save the ones worth a closer look.</p>
                    </div>
                    <div class="bg-white rounded-2xl border border-slate-200 p-6 hover:border-brand-500 transition">
                        <span class="w-10 h-10 rounded-full bg-brand-50 text-brand-600 font-bold grid place-items-center">3</span>
                        <h3 class="mt-4 font-bold text-lg">Apply and track</h3>
                        <p class="mt-1 text-sm text-slate-600">Send your application and follow its progress from one dashboard.</p>
                    </div>
                </div>
            </section>

            <!-- CTA BANNER -->
            <section class="max-w-6xl mx-auto px-4 pb-16">
                <div class="rounded-3xl bg-brand-500 text-white px-8 py-12 md:px-14 flex flex-col md:flex-row items-center justify-between gap-6 relative overflow-hidden">
                    <div class="absolute -right-16 -top-16 w-64 h-64 rounded-full bg-white/10"></div>
                    <div class="absolute right-24 -bottom-20 w-52 h-52 rounded-full bg-white/10"></div>
                    <div class="relative">
                        <h2 class="text-2xl md:text-3xl font-extrabold">
                            <% if (isEmployer) { %>Ready to find your next team member?<% } else if (isAdmin) { %>Need to review today's activity?<% } else { %>Employers are looking for people like you.<% } %>
                        </h2>
                        <p class="mt-2 text-brand-100 max-w-xl">
                            <% if (isEmployer) { %>Post a job in minutes and start receiving applications today.<% } else if (isAdmin) { %>Open the admin panel to manage users and job listings.<% } else { %>Keep your profile up to date and apply before the listings close.<% } %>
                        </p>
                    </div>
                    <a href="<%= dashboardUrl %>" class="relative shrink-0 bg-white text-brand-700 font-semibold px-6 py-3 rounded-xl hover:bg-brand-50 active:scale-[.98] transition">
                        <% if (isEmployer) { %>Post a job<% } else if (isAdmin) { %>Open admin panel<% } else { %>View my applications<% } %>
                    </a>
                </div>
            </section>
        </main>

        <!-- FOOTER -->
        <footer id="contact" class="bg-ink text-slate-300 scroll-mt-16">
            <div class="max-w-6xl mx-auto px-4 py-12 grid sm:grid-cols-2 md:grid-cols-4 gap-8 text-sm">
                <div>
                    <div class="flex items-center gap-2 text-white">
                        <span class="w-8 h-8 rounded-lg bg-brand-500 grid place-items-center font-extrabold">J</span>
                        <span class="text-lg font-extrabold">JobBoard</span>
                    </div>
                    <p class="mt-3 text-slate-400">Connecting people with work that matters.</p>
                </div>
                <div>
                    <p class="font-semibold text-white mb-3">Job seekers</p>
                    <ul class="space-y-2"><li><a href="#jobs" class="hover:text-white">Browse jobs</a></li><li><a href="#tips" class="hover:text-white">Career tips</a></li><li><a href="#how" class="hover:text-white">How it works</a></li></ul>
                </div>
                <div>
                    <p class="font-semibold text-white mb-3">Employers</p>
                    <ul class="space-y-2"><li><a href="#" class="hover:text-white">Post a job</a></li><li><a href="#" class="hover:text-white">Manage listings</a></li><li><a href="#" class="hover:text-white">Pricing</a></li></ul>
                </div>
                <div>
                    <p class="font-semibold text-white mb-3">Contact</p>
                    <ul class="space-y-2 text-slate-400"><li>support@jobboard.com</li><li>Terengganu, Malaysia</li></ul>
                </div>
            </div>
            <div class="border-t border-white/10 py-5 text-center text-xs text-slate-500">&copy; 2026 JobBoard. All rights reserved.</div>
        </footer>

        <!-- JOB DETAIL MODAL -->
        <div id="modal" class="hidden fixed inset-0 z-50 bg-ink/60 backdrop-blur-sm p-4 overflow-y-auto" role="dialog" aria-modal="true">
            <div class="bg-white max-w-xl mx-auto mt-16 rounded-2xl shadow-2xl p-6 relative">
                <button id="modalClose" class="absolute top-4 right-4 p-1.5 rounded-lg hover:bg-slate-100" aria-label="Close">
                    <svg class="w-5 h-5" fill="none" stroke="currentColor" stroke-width="2" viewBox="0 0 24 24"><path stroke-linecap="round" d="M6 6l12 12M18 6L6 18"/></svg>
                </button>
                <div id="modalBody"></div>
            </div>
        </div>

        <div id="toastHost" class="fixed bottom-6 left-1/2 -translate-x-1/2 z-50"></div>

        <script>
            // NOTE: string concatenation is used instead of template literals so JSP EL does not interfere.
            var userType = "<%= role %>".toUpperCase();
            var CTX = <%= js(ctx) %>;
            var COLORS = ['bg-brand-500', 'bg-mint', 'bg-amber-500', 'bg-rose-500', 'bg-violet-500', 'bg-cyan-600'];

            // Real jobs from the database. "saved" and "applied" are true for the logged-in job seeker.
            var JOBS = <%= jobsJson.toString() %>;

            // Jobs per page. Change this number to show more or fewer jobs on each page.
            var PAGE = 6;
            var state = {q: '', type: '', sort: 'new', savedOnly: false, page: 1};

            function $(id) { return document.getElementById(id); }
            function esc(s) { return String(s).replace(/[&<>"']/g, function (c) { return {'&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;'}[c]; }); }
            function colorFor(name) { var n = 0; for (var i = 0; i < name.length; i++) n += name.charCodeAt(i); return COLORS[n % COLORS.length]; }
            function money(n) { return 'RM ' + Number(n).toLocaleString('en-US'); }
            function salaryText(j) { return j.salary == null ? 'Salary not disclosed' : money(j.salary) + ' / month'; }
            function findJob(id) { return JOBS.filter(function (x) { return x.id === id; })[0]; }
            function savedTotal() { return JOBS.filter(function (j) { return j.saved; }).length; }
            function applyUrl(id) { return CTX + '/ApplyServlet?jobId=' + id; }

            function toast(msg) {
                var el = document.createElement('div');
                el.className = 'toast bg-ink text-white text-sm font-medium px-4 py-2.5 rounded-xl shadow-xl';
                el.textContent = msg;
                $('toastHost').appendChild(el);
                setTimeout(function () { el.remove(); }, 2600);
            }

            /* ---------- pagination buttons ---------- */
            function renderPager(total) {
                var wrap = $('pager');
                wrap.classList.toggle('hidden', total <= 1);
                if (total <= 1) { wrap.innerHTML = ''; return; }
                var cur = state.page, nums = [];
                for (var p = 1; p <= total; p++) {
                    if (p === 1 || p === total || Math.abs(p - cur) <= 1) nums.push(p);
                    else if (nums[nums.length - 1] !== '...') nums.push('...');
                }
                var base = 'pg min-w-[2.5rem] h-10 px-3 rounded-lg text-sm font-semibold border transition ';
                var html = '<button class="' + base + 'border-slate-200 bg-white hover:border-brand-500 disabled:opacity-40 disabled:pointer-events-none" data-page="' + (cur - 1) + '"' + (cur === 1 ? ' disabled' : '') + '>Prev</button>';
                nums.forEach(function (n) {
                    if (n === '...') {
                        html += '<span class="px-1 text-slate-400">...</span>';
                    } else {
                        html += '<button class="' + base + (n === cur ? 'bg-brand-500 border-brand-500 text-white' : 'border-slate-200 bg-white hover:border-brand-500') + '" data-page="' + n + '"' + (n === cur ? ' aria-current="page"' : '') + '>' + n + '</button>';
                    }
                });
                html += '<button class="' + base + 'border-slate-200 bg-white hover:border-brand-500 disabled:opacity-40 disabled:pointer-events-none" data-page="' + (cur + 1) + '"' + (cur === total ? ' disabled' : '') + '>Next</button>';
                wrap.innerHTML = html;
            }

            /* ---------- render ---------- */
            function render() {
                var q = state.q.toLowerCase();
                var list = JOBS.filter(function (j) {
                    var hay = (j.title + ' ' + j.company + ' ' + j.type).toLowerCase();
                    return (!q || hay.indexOf(q) > -1) &&
                           (!state.type || j.type === state.type) &&
                           (!state.savedOnly || j.saved);
                });
                list.sort(function (a, b) {
                    return state.sort === 'salary' ? (b.salary || 0) - (a.salary || 0) : b.id - a.id;
                });

                $('resultCount').textContent = list.length;

                // Only show the jobs that belong to the current page
                var totalPages = Math.max(1, Math.ceil(list.length / PAGE));
                if (state.page > totalPages) state.page = totalPages;
                var shown = list.slice((state.page - 1) * PAGE, state.page * PAGE);
                renderPager(totalPages);

                $('savedNote').textContent = state.savedOnly ? ' from your saved list' : '';
                $('emptyTitle').textContent = JOBS.length === 0 ? 'No jobs have been posted yet' : (state.savedOnly ? 'You have no saved jobs here' : 'No jobs match your filters');
                $('emptyState').classList.toggle('hidden', list.length > 0);

                $('jobGrid').innerHTML = shown.map(function (j, i) {
                    return '<article class="job-card group bg-white border border-slate-200 hover:border-brand-500 hover:shadow-xl hover:-translate-y-1 rounded-2xl p-5 transition" style="animation-delay:' + (Math.min(i, 8) * 50) + 'ms">' +
                        '<div class="flex items-start justify-between gap-3">' +
                            '<div class="flex items-center gap-3">' +
                                '<span class="w-11 h-11 rounded-xl ' + colorFor(j.company) + ' text-white grid place-items-center font-bold">' + esc(j.company.charAt(0)) + '</span>' +
                                '<div><h3 class="font-bold leading-tight">' + esc(j.title) + '</h3><p class="text-sm text-slate-500">' + esc(j.company) + '</p></div>' +
                            '</div>' +
                            '<button class="save p-2 rounded-lg hover:bg-slate-100 transition ' + (j.saved ? 'text-brand-600' : 'text-slate-400') + '" data-id="' + j.id + '" aria-label="Save job" aria-pressed="' + j.saved + '">' +
                                '<svg class="w-5 h-5" viewBox="0 0 24 24" stroke="currentColor" stroke-width="2" fill="' + (j.saved ? 'currentColor' : 'none') + '"><path stroke-linejoin="round" d="M6 4h12v17l-6-4-6 4z"/></svg>' +
                            '</button>' +
                        '</div>' +
                        '<p class="mt-3 text-sm text-slate-600 clamp-2">' + esc(j.desc) + '</p>' +
                        '<div class="mt-4 pt-4 border-t border-slate-100 flex items-center justify-between">' +
                            '<div><p class="text-sm font-bold">' + esc(salaryText(j)) + '</p><p class="text-xs text-slate-500">' + esc(j.type) + (j.applied ? ' &bull; <span class="text-mint font-semibold">Applied</span>' : '') + '</p></div>' +
                            '<button class="view text-sm font-semibold text-brand-600 hover:text-white hover:bg-brand-500 border border-brand-500 px-4 py-2 rounded-lg transition" data-id="' + j.id + '">View details</button>' +
                        '</div>' +
                    '</article>';
                }).join('');

                $('savedCount').textContent = savedTotal();
                $('savedLink').classList.toggle('text-brand-600', state.savedOnly);
            }

            /* ---------- modal ---------- */
            function openJob(id) {
                var j = findJob(id);
                if (!j) return;
                var isSeeker = userType === 'JOB_SEEKER';
                var action;
                if (!isSeeker) {
                    action = '<p class="flex-1 text-sm text-slate-500 bg-slate-50 rounded-xl p-3">Applications are available to job seeker accounts.</p>';
                } else if (j.applied) {
                    action = '<p class="flex-1 text-center text-sm font-semibold text-mint bg-emerald-50 rounded-xl py-3">You have applied for this job</p>';
                } else {
                    action = '<a href="' + applyUrl(j.id) + '" class="flex-1 text-center bg-brand-500 hover:bg-brand-600 active:scale-[.98] text-white font-semibold py-3 rounded-xl transition">Apply now</a>';
                }
                $('modalBody').innerHTML =
                    '<div class="flex items-center gap-3 pr-8">' +
                        '<span class="w-12 h-12 rounded-xl ' + colorFor(j.company) + ' text-white grid place-items-center font-bold text-lg">' + esc(j.company.charAt(0)) + '</span>' +
                        '<div><h3 class="text-xl font-extrabold leading-tight">' + esc(j.title) + '</h3><p class="text-sm text-slate-500">' + esc(j.company) + '</p></div>' +
                    '</div>' +
                    '<div class="mt-5 grid grid-cols-2 gap-3 text-center">' +
                        '<div class="bg-slate-50 rounded-xl p-3"><p class="text-xs text-slate-500">Salary</p><p class="text-sm font-bold">' + esc(salaryText(j)) + '</p></div>' +
                        '<div class="bg-slate-50 rounded-xl p-3"><p class="text-xs text-slate-500">Type</p><p class="text-sm font-bold">' + esc(j.type) + '</p></div>' +
                    '</div>' +
                    '<h4 class="mt-5 font-bold">About the role</h4>' +
                    '<p class="mt-1 text-sm text-slate-600 leading-relaxed whitespace-pre-line">' + esc(j.desc) + '</p>' +
                    '<div class="mt-6 flex gap-3">' + action +
                        (isSeeker ? '<button class="save-m border border-slate-200 hover:border-slate-400 font-semibold px-5 rounded-xl transition" data-id="' + j.id + '">' + (j.saved ? 'Saved' : 'Save') + '</button>' : '') +
                    '</div>';
                $('modal').classList.remove('hidden');
                document.body.classList.add('overflow-hidden');
            }
            function closeModal() { $('modal').classList.add('hidden'); document.body.classList.remove('overflow-hidden'); }

            /* ---------- save / unsave (stored in the job_saved table) ---------- */
            function toggleSave(id) {
                if (userType !== 'JOB_SEEKER') { toast('Only job seeker accounts can save jobs'); return Promise.resolve(); }
                return fetch(CTX + '/SaveJobServlet', {
                    method: 'POST',
                    headers: {'Content-Type': 'application/x-www-form-urlencoded'},
                    body: 'jobId=' + encodeURIComponent(id),
                    credentials: 'same-origin'
                }).then(function (r) {
                    return r.json().then(function (data) { return {ok: r.ok, data: data}; });
                }).then(function (res) {
                    if (!res.ok) { toast(res.data.error || 'Could not save this job'); return; }
                    findJob(id).saved = res.data.saved;
                    toast(res.data.saved ? 'Job saved' : 'Removed from saved jobs');
                    render();
                }).catch(function () { toast('Could not reach the server'); });
            }

            /* ---------- events ---------- */
            document.addEventListener('click', function (e) {
                var t = e.target.closest('button, a');
                if (!t) { if (e.target === $('modal')) closeModal(); return; }
                if (t.classList.contains('save')) toggleSave(+t.dataset.id);
                else if (t.classList.contains('view')) openJob(+t.dataset.id);
                else if (t.classList.contains('save-m')) {
                    toggleSave(+t.dataset.id).then(function () {
                        var j = findJob(+t.dataset.id);
                        if (j) t.textContent = j.saved ? 'Saved' : 'Save';
                    });
                }
                else if (t.id === 'savedLink') {
                    e.preventDefault();
                    if (userType !== 'JOB_SEEKER') { toast('Only job seeker accounts can save jobs'); return; }
                    state.savedOnly = !state.savedOnly;
                    state.page = 1;
                    render();
                    $('jobs').scrollIntoView({behavior: 'smooth'});
                }
                else if (t.classList.contains('pop')) {
                    $('qInput').value = t.textContent; state.q = t.textContent;
                    state.page = 1;
                    render();
                    $('jobs').scrollIntoView({behavior: 'smooth'});
                }
                else if (t.classList.contains('pg')) {
                    state.page = +t.dataset.page;
                    render();
                    $('jobs').scrollIntoView({behavior: 'smooth'});
                }
            });
            $('modalClose').addEventListener('click', closeModal);
            document.addEventListener('keydown', function (e) {
                if (e.key === 'Escape') { closeModal(); $('profileMenu').classList.add('hidden'); }
            });

            $('heroSearch').addEventListener('submit', function (e) {
                e.preventDefault();
                state.q = $('qInput').value.trim();
                state.page = 1;
                render();
                $('jobs').scrollIntoView({behavior: 'smooth'});
            });
            $('qInput').addEventListener('input', function () { state.q = this.value.trim(); state.page = 1; render(); });
            $('typeFilter').addEventListener('change', function () { state.type = this.value; state.page = 1; render(); });
            $('sortFilter').addEventListener('change', function () { state.sort = this.value; state.page = 1; render(); });
            $('clearBtn').addEventListener('click', function () {
                state = {q: '', type: '', sort: 'new', savedOnly: false, page: 1};
                $('qInput').value = ''; $('typeFilter').value = ''; $('sortFilter').value = 'new';
                render();
            });

            $('profileBtn').addEventListener('click', function (e) {
                e.stopPropagation();
                var m = $('profileMenu'); m.classList.toggle('hidden');
                this.setAttribute('aria-expanded', !m.classList.contains('hidden'));
            });
            document.addEventListener('click', function (e) { if (!e.target.closest('#profileMenu')) $('profileMenu').classList.add('hidden'); });
            $('menuBtn').addEventListener('click', function () { $('mobileMenu').classList.toggle('hidden'); });
            document.querySelectorAll('#mobileMenu a').forEach(function (a) { a.addEventListener('click', function () { $('mobileMenu').classList.add('hidden'); }); });

            /* ---------- live touches ---------- */
            // Animated counters start when the stats scroll into view
            var counted = false;
            new IntersectionObserver(function (entries, obs) {
                if (!entries[0].isIntersecting || counted) return;
                counted = true; obs.disconnect();
                document.querySelectorAll('.count').forEach(function (el) {
                    var to = +el.dataset.to, start = performance.now(), dur = 1600;
                    (function tick(now) {
                        var p = Math.min((now - start) / dur, 1);
                        el.textContent = Math.round(to * (1 - Math.pow(1 - p, 3))).toLocaleString('en-US');
                        if (p < 1) requestAnimationFrame(tick);
                    })(start);
                });
            }, {threshold: 0.4}).observe(document.querySelector('.count'));

            // Rotating live status line in the hero badge
            var live = ['New jobs added today', '24 companies are hiring right now', 'Over 90 applications sent this hour'], li = 0;
            setInterval(function () { li = (li + 1) % live.length; $('liveText').textContent = live[li]; }, 3500);

            /* ---------- typing headline ---------- */
            var PHRASES = userType === 'EMPLOYER'
                ? ['Hire people who make your team better.', 'Post a job and reach thousands of candidates.', 'Manage every applicant in one place.']
                : userType === 'ADMIN'
                ? ['Keep the job board running smoothly.', 'Review listings and manage users.', 'Watch activity across the whole platform.']
                : ['Your next role is already listed.', 'Find work that fits your life.', 'Apply to top companies in minutes.', 'Save jobs and apply when you are ready.'];
            (function typer() {
                var el = $('typed'), p = 0, c = 0, del = false;
                function step() {
                    var full = PHRASES[p];
                    if (!del) {
                        c++; el.textContent = full.slice(0, c);
                        if (c === full.length) { del = true; return setTimeout(step, 1900); }
                        setTimeout(step, 55);
                    } else {
                        c--; el.textContent = full.slice(0, c);
                        if (c === 0) { del = false; p = (p + 1) % PHRASES.length; return setTimeout(step, 350); }
                        setTimeout(step, 24);
                    }
                }
                step();
            })();

            /* ---------- rotating placeholder in search ---------- */
            var PH = ['Frontend developer', 'Product designer', 'Data analyst', 'Marketing executive', 'Java engineer'], phi = 0;
            setInterval(function () {
                if (document.activeElement === $('qInput') || $('qInput').value) return;
                phi = (phi + 1) % PH.length; $('qInput').placeholder = 'Try: ' + PH[phi];
            }, 2200);
            $('qInput').placeholder = 'Try: ' + PH[0];

            /* ---------- hero cards built from the real jobs ---------- */
            function heroCard(j) {
                var tone = j.type === 'Freelance' ? 'bg-emerald-50 text-emerald-700' : j.type === 'Contract' ? 'bg-amber-50 text-amber-700' : 'bg-brand-50 text-brand-700';
                return '<div class="flex items-center gap-3">' +
                    '<span class="w-10 h-10 rounded-lg ' + colorFor(j.company) + ' text-white grid place-items-center font-bold">' + esc(j.company.charAt(0)) + '</span>' +
                    '<div class="min-w-0"><p class="font-semibold text-sm truncate">' + esc(j.title) + '</p><p class="text-xs text-slate-500 truncate">' + esc(j.company) + '</p></div></div>' +
                    '<div class="mt-3 flex gap-2 text-xs"><span class="px-2 py-1 rounded-full ' + tone + '">' + esc(j.type) + '</span>' +
                    '<span class="px-2 py-1 rounded-full bg-slate-100">' + (j.salary == null ? 'Salary not disclosed' : money(j.salary)) + '</span></div>';
            }
            if (JOBS.length > 0) {
                var heroPtr = 3;
                for (var h = 0; h < 3; h++) $('hc' + h).innerHTML = heroCard(JOBS[h % JOBS.length]);
                if (JOBS.length > 3) {
                    setInterval(function () {
                        var slot = $('hc' + (heroPtr % 3)), job = JOBS[heroPtr % JOBS.length];
                        slot.classList.add('out');
                        setTimeout(function () { slot.innerHTML = heroCard(job); slot.classList.remove('out'); }, 500);
                        heroPtr++;
                    }, 2800);
                }
            }

            // applied-today badge slowly ticks up
            var applied = 128;
            setInterval(function () { applied += 1 + Math.floor(Math.random() * 3); $('appliedBadge').textContent = applied + ' applied today'; }, 4000);

            /* ---------- scroll progress + reveal on scroll ---------- */
            window.addEventListener('scroll', function () {
                var h = document.documentElement;
                $('progress').style.width = (h.scrollTop / (h.scrollHeight - h.clientHeight) * 100) + '%';
            }, {passive: true});

            var ro = new IntersectionObserver(function (entries) {
                entries.forEach(function (en) { if (en.isIntersecting) { en.target.classList.add('in'); ro.unobserve(en.target); } });
            }, {threshold: 0.15});
            document.querySelectorAll('#jobs > div:first-child, #tips .max-w-6xl > h2, #tips .max-w-6xl > p, #tips .tip, #how h2, #how p, #how .grid > div, main > section:last-child > div').forEach(function (el, i) {
                el.classList.add('reveal');
                el.style.animationDelay = ((i % 4) * 90) + 'ms';
                ro.observe(el);
            });

            // After submitting an application ApplyServlet redirects here with ?applied=CompanyName
            (function () {
                var m = /[?&]applied=([^&]*)/.exec(location.search);
                if (m) {
                    toast('Application sent to ' + decodeURIComponent(m[1].replace(/\+/g, ' ')));
                    history.replaceState(null, '', location.pathname + location.hash);
                }
            })();

            render();
        </script>
    </body>
</html>
