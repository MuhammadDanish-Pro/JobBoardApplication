<%-- 
    Document   : homepage
    Created on : Dec 2, 2026, 9:16:48 PM
    Author     : Muhammad Danish
--%>

<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.mycompany.jobboardapplication.model.User" %>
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
                    <a href="#jobs" class="hidden sm:flex items-center gap-1.5 text-sm font-medium text-slate-600 hover:text-brand-600" title="Saved jobs">
                        Saved
                        <span id="savedCount" class="min-w-[1.4rem] text-center text-xs font-bold bg-brand-50 text-brand-600 rounded-full px-1.5 py-0.5">0</span>
                    </a>

                    <div class="relative">
                        <button id="profileBtn" class="flex items-center gap-2 pl-1 pr-3 py-1 rounded-full border border-slate-200 hover:border-slate-300 bg-white transition" aria-haspopup="true" aria-expanded="false">
                            <span class="w-8 h-8 rounded-full bg-brand-500 text-white grid place-items-center text-sm font-bold"><%= initial %></span>
                            <span class="hidden sm:block text-sm font-semibold"><%= uname %></span>
                        </button>
                        <div id="profileMenu" class="hidden absolute right-0 mt-2 w-72 bg-white rounded-xl shadow-xl border border-slate-200 overflow-hidden">
                            <div class="p-4 border-b border-slate-100">
                                <div class="flex items-center gap-3">
                                    <span class="w-11 h-11 rounded-full bg-brand-500 text-white grid place-items-center font-bold"><%= initial %></span>
                                    <div class="min-w-0">
                                        <p class="font-semibold truncate"><%= uname %></p>
                                        <span class="inline-block mt-0.5 px-2 py-0.5 text-xs rounded-full bg-brand-50 text-brand-700 font-semibold"><%= roleLabel %></span>
                                    </div>
                                </div>
                                <p class="mt-4 text-xs text-slate-500">Email</p>
                                <p class="text-sm break-all"><%= email %></p>
                                <p class="mt-2 text-xs text-slate-500">Phone</p>
                                <p class="text-sm"><%= phone %></p>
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
                                <input id="qInput" type="text" placeholder="Job title or skill" class="w-full py-3 bg-transparent outline-none text-sm" aria-label="Job title or skill">
                            </label>
                            <label class="flex-1 flex items-center gap-2 px-3 rounded-xl hover:bg-slate-50 sm:border-l border-slate-200">
                                <svg class="w-5 h-5 text-slate-400" fill="none" stroke="currentColor" stroke-width="2" viewBox="0 0 24 24"><path d="M12 21s7-6.2 7-11a7 7 0 10-14 0c0 4.8 7 11 7 11z"/><circle cx="12" cy="10" r="2.5"/></svg>
                                <select id="locInput" class="w-full py-3 bg-transparent outline-none text-sm" aria-label="Location">
                                    <option value="">All locations</option>
                                </select>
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

                    <!-- Floating preview cards -->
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
                        <div><p class="text-3xl font-extrabold"><span class="count" data-to="1280">0</span>+</p><p class="text-sm text-slate-400">Open positions</p></div>
                        <div><p class="text-3xl font-extrabold"><span class="count" data-to="340">0</span>+</p><p class="text-sm text-slate-400">Hiring companies</p></div>
                        <div><p class="text-3xl font-extrabold"><span class="count" data-to="9600">0</span>+</p><p class="text-sm text-slate-400">Registered job seekers</p></div>
                        <div><p class="text-3xl font-extrabold"><span class="count" data-to="870">0</span></p><p class="text-sm text-slate-400">Hired this month</p></div>
                    </div>
                </div>
            </section>

            <!-- COMPANY MARQUEE -->
            <section class="bg-white border-b border-slate-200 py-6 overflow-hidden marquee" aria-label="Companies hiring now">
                <div class="marquee-track flex gap-12 text-slate-400 font-bold text-lg whitespace-nowrap">
                    <span>Nexa Labs</span><span>Pixelhaus</span><span>Southbank Group</span><span>Orbit Pay</span><span>GreenGrid</span><span>Kopitiam Digital</span><span>Harbor Health</span><span>Bluewave</span>
                    <span>Nexa Labs</span><span>Pixelhaus</span><span>Southbank Group</span><span>Orbit Pay</span><span>GreenGrid</span><span>Kopitiam Digital</span><span>Harbor Health</span><span>Bluewave</span>
                </div>
            </section>

            <!-- JOB LISTINGS -->
            <section id="jobs" class="max-w-6xl mx-auto px-4 py-16 scroll-mt-16">
                <div class="flex flex-col md:flex-row md:items-end md:justify-between gap-4">
                    <div>
                        <h2 class="text-3xl font-extrabold tracking-tight">Latest job openings</h2>
                        <p class="mt-1 text-slate-600">Showing <span id="resultCount" class="font-semibold text-ink">0</span> jobs that match your search.</p>
                    </div>
                    <div class="flex gap-2">
                        <select id="typeFilter" class="text-sm bg-white border border-slate-200 rounded-lg px-3 py-2" aria-label="Job type">
                            <option value="">All job types</option>
                            <option>Full time</option><option>Part time</option><option>Contract</option><option>Remote</option><option>Internship</option>
                        </select>
                        <select id="sortFilter" class="text-sm bg-white border border-slate-200 rounded-lg px-3 py-2" aria-label="Sort">
                            <option value="new">Newest first</option>
                            <option value="salary">Highest salary</option>
                        </select>
                    </div>
                </div>

                <div id="chips" class="mt-6 flex flex-wrap gap-2"></div>

                <div id="jobGrid" class="mt-8 grid md:grid-cols-2 gap-5"></div>

                <div id="emptyState" class="hidden mt-8 text-center bg-white border border-dashed border-slate-300 rounded-2xl py-14">
                    <p class="font-semibold">No jobs match your filters</p>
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
                        <p class="mt-1 text-sm text-slate-600">Filter by role, location, and type, then save the ones worth a closer look.</p>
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
            var COLORS = ['bg-brand-500', 'bg-mint', 'bg-amber-500', 'bg-rose-500', 'bg-violet-500', 'bg-cyan-600'];

            var JOBS = [
                {id: 1, title: 'Frontend Developer', company: 'Nexa Labs', loc: 'Kuala Lumpur', type: 'Full time', cat: 'Engineering', min: 5000, max: 8000, days: 0, tags: ['React', 'Tailwind', 'REST'], desc: 'Build fast, accessible interfaces for a growing SaaS product. You will work closely with designers and backend engineers.'},
                {id: 2, title: 'Product Designer', company: 'Pixelhaus', loc: 'Remote', type: 'Remote', cat: 'Design', min: 4000, max: 7000, days: 1, tags: ['Figma', 'Research', 'Prototyping'], desc: 'Own the design of key product flows from first sketch to shipped feature, backed by user research.'},
                {id: 3, title: 'Data Analyst', company: 'Southbank Group', loc: 'Penang', type: 'Contract', cat: 'Finance', min: 4000, max: 6000, days: 2, tags: ['SQL', 'Excel', 'Power BI'], desc: 'Turn raw business data into clear dashboards and recommendations for the finance leadership team.'},
                {id: 4, title: 'Java Backend Engineer', company: 'Orbit Pay', loc: 'Kuala Lumpur', type: 'Full time', cat: 'Engineering', min: 6500, max: 10000, days: 2, tags: ['Java', 'JSP', 'MySQL'], desc: 'Design and maintain secure payment services. Experience with servlets and relational databases is a plus.'},
                {id: 5, title: 'Digital Marketing Executive', company: 'Kopitiam Digital', loc: 'Johor Bahru', type: 'Full time', cat: 'Marketing', min: 3200, max: 4800, days: 3, tags: ['SEO', 'Ads', 'Content'], desc: 'Plan and run campaigns across search, social, and email, then report on what actually moved the numbers.'},
                {id: 6, title: 'Customer Support Specialist', company: 'Harbor Health', loc: 'Remote', type: 'Remote', cat: 'Support', min: 2800, max: 4000, days: 4, tags: ['Communication', 'CRM'], desc: 'Help patients and partners through chat and email with clear, friendly answers.'},
                {id: 7, title: 'UI Design Intern', company: 'Bluewave', loc: 'Kota Bharu', type: 'Internship', cat: 'Design', min: 1000, max: 1500, days: 5, tags: ['Figma', 'Learning'], desc: 'Support the design team on real projects while learning from senior designers. Six month placement.'},
                {id: 8, title: 'Full Stack Developer', company: 'GreenGrid', loc: 'Kuala Terengganu', type: 'Full time', cat: 'Engineering', min: 5500, max: 9000, days: 6, tags: ['Node.js', 'React', 'PostgreSQL'], desc: 'Ship features end to end for an energy monitoring platform used by factories across the region.'},
                {id: 9, title: 'Part-time Content Writer', company: 'Kopitiam Digital', loc: 'Remote', type: 'Part time', cat: 'Marketing', min: 1800, max: 2600, days: 7, tags: ['Writing', 'Editing'], desc: 'Write blog posts and product guides for a fast-growing local brand. Flexible hours.'}
            ];

            var state = {q: '', loc: '', type: '', cat: 'All', sort: 'new'};
            var saved = {};

            function $(id) { return document.getElementById(id); }
            function esc(s) { return String(s).replace(/[&<>"']/g, function (c) { return {'&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;'}[c]; }); }
            function colorFor(name) { var n = 0; for (var i = 0; i < name.length; i++) n += name.charCodeAt(i); return COLORS[n % COLORS.length]; }
            function ago(d) { return d === 0 ? 'Today' : d === 1 ? 'Yesterday' : d + ' days ago'; }
            function money(n) { return 'RM ' + n.toLocaleString('en-US'); }

            function toast(msg) {
                var el = document.createElement('div');
                el.className = 'toast bg-ink text-white text-sm font-medium px-4 py-2.5 rounded-xl shadow-xl';
                el.textContent = msg;
                $('toastHost').appendChild(el);
                setTimeout(function () { el.remove(); }, 2600);
            }

            /* ---------- filters setup ---------- */
            (function setup() {
                var locs = {}, cats = ['All'];
                JOBS.forEach(function (j) {
                    if (j.loc !== 'Remote') locs[j.loc] = 1;
                    if (cats.indexOf(j.cat) < 0) cats.push(j.cat);
                });
                Object.keys(locs).sort().forEach(function (l) { $('locInput').insertAdjacentHTML('beforeend', '<option>' + esc(l) + '</option>'); });
                $('locInput').insertAdjacentHTML('beforeend', '<option>Remote</option>');

                $('chips').innerHTML = cats.map(function (c) {
                    return '<button class="chip text-sm font-medium px-4 py-2 rounded-full border transition" data-cat="' + esc(c) + '">' + esc(c) + '</button>';
                }).join('');
            })();

            /* ---------- render ---------- */
            function render() {
                var q = state.q.toLowerCase();
                var list = JOBS.filter(function (j) {
                    var hay = (j.title + ' ' + j.company + ' ' + j.cat + ' ' + j.tags.join(' ')).toLowerCase();
                    return (!q || hay.indexOf(q) > -1) &&
                           (!state.loc || j.loc === state.loc) &&
                           (!state.type || j.type === state.type) &&
                           (state.cat === 'All' || j.cat === state.cat);
                });
                list.sort(function (a, b) { return state.sort === 'salary' ? b.max - a.max : a.days - b.days; });

                $('resultCount').textContent = list.length;
                $('emptyState').classList.toggle('hidden', list.length > 0);

                $('jobGrid').innerHTML = list.map(function (j, i) {
                    var isSaved = !!saved[j.id];
                    return '<article class="job-card group bg-white border border-slate-200 hover:border-brand-500 hover:shadow-xl hover:-translate-y-1 rounded-2xl p-5 transition" style="animation-delay:' + (i * 50) + 'ms">' +
                        '<div class="flex items-start justify-between gap-3">' +
                            '<div class="flex items-center gap-3">' +
                                '<span class="w-11 h-11 rounded-xl ' + colorFor(j.company) + ' text-white grid place-items-center font-bold">' + esc(j.company.charAt(0)) + '</span>' +
                                '<div><h3 class="font-bold leading-tight">' + esc(j.title) + '</h3><p class="text-sm text-slate-500">' + esc(j.company) + ' &bull; ' + esc(j.loc) + '</p></div>' +
                            '</div>' +
                            '<button class="save p-2 rounded-lg hover:bg-slate-100 transition ' + (isSaved ? 'text-brand-600' : 'text-slate-400') + '" data-id="' + j.id + '" aria-label="Save job" aria-pressed="' + isSaved + '">' +
                                '<svg class="w-5 h-5" viewBox="0 0 24 24" stroke="currentColor" stroke-width="2" fill="' + (isSaved ? 'currentColor' : 'none') + '"><path stroke-linejoin="round" d="M6 4h12v17l-6-4-6 4z"/></svg>' +
                            '</button>' +
                        '</div>' +
                        '<p class="mt-3 text-sm text-slate-600 clamp-2">' + esc(j.desc) + '</p>' +
                        '<div class="mt-3 flex flex-wrap gap-2">' +
                            j.tags.map(function (t) { return '<span class="text-xs px-2.5 py-1 rounded-full bg-slate-100 text-slate-600">' + esc(t) + '</span>'; }).join('') +
                        '</div>' +
                        '<div class="mt-4 pt-4 border-t border-slate-100 flex items-center justify-between">' +
                            '<div><p class="text-sm font-bold">' + money(j.min) + ' - ' + money(j.max) + '</p><p class="text-xs text-slate-500">' + esc(j.type) + ' &bull; ' + ago(j.days) + '</p></div>' +
                            '<button class="view text-sm font-semibold text-brand-600 hover:text-white hover:bg-brand-500 border border-brand-500 px-4 py-2 rounded-lg transition" data-id="' + j.id + '">View details</button>' +
                        '</div>' +
                    '</article>';
                }).join('');

                // active style for the category chips
                document.querySelectorAll('.chip').forEach(function (c) {
                    var on = c.dataset.cat === state.cat;
                    c.className = 'chip text-sm font-medium px-4 py-2 rounded-full border transition ' + (on ? 'bg-ink text-white border-ink' : 'bg-white text-slate-600 border-slate-200 hover:border-slate-400');
                });
                $('savedCount').textContent = Object.keys(saved).length;
            }

            /* ---------- modal ---------- */
            function openJob(id) {
                var j = JOBS.filter(function (x) { return x.id === id; })[0];
                if (!j) return;
                var canApply = userType !== 'EMPLOYER' && userType !== 'ADMIN';
                $('modalBody').innerHTML =
                    '<div class="flex items-center gap-3 pr-8">' +
                        '<span class="w-12 h-12 rounded-xl ' + colorFor(j.company) + ' text-white grid place-items-center font-bold text-lg">' + esc(j.company.charAt(0)) + '</span>' +
                        '<div><h3 class="text-xl font-extrabold leading-tight">' + esc(j.title) + '</h3><p class="text-sm text-slate-500">' + esc(j.company) + ' &bull; ' + esc(j.loc) + '</p></div>' +
                    '</div>' +
                    '<div class="mt-5 grid grid-cols-3 gap-3 text-center">' +
                        '<div class="bg-slate-50 rounded-xl p-3"><p class="text-xs text-slate-500">Salary</p><p class="text-sm font-bold">' + money(j.min) + '+</p></div>' +
                        '<div class="bg-slate-50 rounded-xl p-3"><p class="text-xs text-slate-500">Type</p><p class="text-sm font-bold">' + esc(j.type) + '</p></div>' +
                        '<div class="bg-slate-50 rounded-xl p-3"><p class="text-xs text-slate-500">Posted</p><p class="text-sm font-bold">' + ago(j.days) + '</p></div>' +
                    '</div>' +
                    '<h4 class="mt-5 font-bold">About the role</h4>' +
                    '<p class="mt-1 text-sm text-slate-600 leading-relaxed">' + esc(j.desc) + '</p>' +
                    '<h4 class="mt-5 font-bold">Skills</h4>' +
                    '<div class="mt-2 flex flex-wrap gap-2">' + j.tags.map(function (t) { return '<span class="text-xs px-2.5 py-1 rounded-full bg-brand-50 text-brand-700 font-medium">' + esc(t) + '</span>'; }).join('') + '</div>' +
                    '<div class="mt-6 flex gap-3">' +
                        (canApply
                            ? '<button class="apply flex-1 bg-brand-500 hover:bg-brand-600 active:scale-[.98] text-white font-semibold py-3 rounded-xl transition" data-id="' + j.id + '">Apply now</button>'
                            : '<p class="flex-1 text-sm text-slate-500 bg-slate-50 rounded-xl p-3">Applications are available to job seeker accounts.</p>') +
                        '<button class="save-m border border-slate-200 hover:border-slate-400 font-semibold px-5 rounded-xl transition" data-id="' + j.id + '">' + (saved[j.id] ? 'Saved' : 'Save') + '</button>' +
                    '</div>';
                $('modal').classList.remove('hidden');
                document.body.classList.add('overflow-hidden');
            }
            function closeModal() { $('modal').classList.add('hidden'); document.body.classList.remove('overflow-hidden'); }

            function toggleSave(id) {
                if (saved[id]) { delete saved[id]; toast('Removed from saved jobs'); }
                else { saved[id] = true; toast('Job saved'); }
                render();
            }

            /* ---------- events ---------- */
            document.addEventListener('click', function (e) {
                var t = e.target.closest('button, a');
                if (!t) { if (e.target === $('modal')) closeModal(); return; }
                if (t.classList.contains('save')) toggleSave(+t.dataset.id);
                else if (t.classList.contains('view')) openJob(+t.dataset.id);
                else if (t.classList.contains('save-m')) { toggleSave(+t.dataset.id); t.textContent = saved[t.dataset.id] ? 'Saved' : 'Save'; }
                else if (t.classList.contains('apply')) {
                    var j = JOBS.filter(function (x) { return x.id === +t.dataset.id; })[0];
                    closeModal();
                    toast('Application sent to ' + j.company);
                }
                else if (t.classList.contains('chip')) { state.cat = t.dataset.cat; render(); }
                else if (t.classList.contains('pop')) {
                    $('qInput').value = t.textContent; state.q = t.textContent; render();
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
                state.loc = $('locInput').value;
                render();
                $('jobs').scrollIntoView({behavior: 'smooth'});
            });
            $('qInput').addEventListener('input', function () { state.q = this.value.trim(); render(); });
            $('typeFilter').addEventListener('change', function () { state.type = this.value; render(); });
            $('sortFilter').addEventListener('change', function () { state.sort = this.value; render(); });
            $('clearBtn').addEventListener('click', function () {
                state = {q: '', loc: '', type: '', cat: 'All', sort: 'new'};
                $('qInput').value = ''; $('locInput').value = ''; $('typeFilter').value = ''; $('sortFilter').value = 'new';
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

            /* ---------- hero cards that keep changing ---------- */
            function heroCard(j) {
                var tone = j.type === 'Remote' ? 'bg-emerald-50 text-emerald-700' : j.type === 'Contract' ? 'bg-amber-50 text-amber-700' : 'bg-brand-50 text-brand-700';
                return '<div class="flex items-center gap-3">' +
                    '<span class="w-10 h-10 rounded-lg ' + colorFor(j.company) + ' text-white grid place-items-center font-bold">' + esc(j.company.charAt(0)) + '</span>' +
                    '<div><p class="font-semibold text-sm">' + esc(j.title) + '</p><p class="text-xs text-slate-500">' + esc(j.company) + ', ' + esc(j.loc) + '</p></div></div>' +
                    '<div class="mt-3 flex gap-2 text-xs"><span class="px-2 py-1 rounded-full ' + tone + '">' + esc(j.type) + '</span>' +
                    '<span class="px-2 py-1 rounded-full bg-slate-100">RM ' + (j.min / 1000) + 'k - ' + (j.max / 1000) + 'k</span></div>';
            }
            var heroPtr = 3;
            for (var h = 0; h < 3; h++) $('hc' + h).innerHTML = heroCard(JOBS[h]);
            setInterval(function () {
                var slot = $('hc' + (heroPtr % 3)), job = JOBS[heroPtr % JOBS.length];
                slot.classList.add('out');
                setTimeout(function () { slot.innerHTML = heroCard(job); slot.classList.remove('out'); }, 500);
                heroPtr++;
            }, 2800);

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
            document.querySelectorAll('#jobs > div:first-child, #chips, #tips .max-w-6xl > h2, #tips .max-w-6xl > p, #tips .tip, #how h2, #how p, #how .grid > div, main > section:last-child > div').forEach(function (el, i) {
                el.classList.add('reveal');
                el.style.animationDelay = ((i % 4) * 90) + 'ms';
                ro.observe(el);
            });

            render();
        </script>
    </body>
</html>