<%--
    Document   : companyProfile
    Design only: Java logic and form fields are unchanged.
--%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.*"%>
<%@page import="com.mycompany.jobboardapplication.model.User"%>
<%@page import="com.mycompany.jobboardapplication.dao.CompanyDAO"%>
<%!
    String esc(String s) {
        if (s == null) return "";
        return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\"", "&quot;");
    }
    String pick(String param, Map<String, Object> company, String key) {
        if (param != null) return param;
        if (company != null && company.get(key) != null) return String.valueOf(company.get(key));
        return "";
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
    String uname = loggedInUser.getUsername();
    String initial = (uname == null || uname.isEmpty()) ? "?" : uname.substring(0, 1).toUpperCase();

    Map<String, Object> company = null;
    String dbError = null;
    try {
        company = new CompanyDAO().getByUser(loggedInUser.getUserId());
    } catch (Exception e) {
        dbError = e.getMessage();
    }

    String error = (String) request.getAttribute("error");
    boolean saved = "1".equals(request.getParameter("saved"));
    String cName = pick(request.getParameter("companyName"), company, "name");
    String cAddress = pick(request.getParameter("companyAddress"), company, "address");
    String cWebsite = pick(request.getParameter("website"), company, "website");
%>
<!DOCTYPE html>
<html lang="en">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Company Profile - JobBoard</title>
        <script src="https://cdn.tailwindcss.com"></script>
        <link rel="preconnect" href="https://fonts.googleapis.com">
        <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
        <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet">
        <style>
            body { font-family: 'Inter', system-ui, sans-serif; }
            @keyframes fadeUp { from { opacity: 0; transform: translateY(12px); } to { opacity: 1; transform: translateY(0); } }
            @keyframes ring { 0% { box-shadow: 0 0 0 0 rgba(16,185,129,.5); } 100% { box-shadow: 0 0 0 8px rgba(16,185,129,0); } }
            .fade-up { animation: fadeUp .5s ease both; }
            .d1 { animation-delay: .05s; } .d2 { animation-delay: .1s; } .d3 { animation-delay: .15s; }
            .live-dot { animation: ring 1.8s ease-out infinite; }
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
                    <a href="<%= ctx %>/employer/dashboard.jsp" class="flex items-center gap-3 px-3 py-2.5 rounded-xl text-slate-500 hover:bg-slate-50 hover:text-slate-900 transition">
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
                    <a href="<%= ctx %>/employer/companyProfile.jsp" class="flex items-center gap-3 px-3 py-2.5 rounded-xl bg-indigo-50 text-indigo-600">
                        <svg class="w-4 h-4" fill="none" stroke="currentColor" stroke-width="2" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" d="M4 21V5l8-2v18M12 9h8v12M8 8h1M8 12h1M8 16h1"/></svg>
                        Company Profile
                    </a>
                </nav>
                <div class="mt-auto pt-6 border-t border-slate-100 flex items-center gap-3">
                    <div class="w-9 h-9 rounded-full bg-indigo-100 text-indigo-600 flex items-center justify-center font-semibold text-sm"><%= esc(initial) %></div>
                    <div class="flex-1 min-w-0">
                        <div class="text-sm font-medium truncate"><%= esc(uname) %></div>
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
                        <a href="<%= ctx %>/employer/applications.jsp" class="px-3 py-1.5 rounded-lg text-slate-500">Applications</a>
                        <a href="<%= ctx %>/employer/companyProfile.jsp" class="px-3 py-1.5 rounded-lg bg-indigo-50 text-indigo-600">Company</a>
                        <a href="<%= ctx %>/LogoutServlet" class="px-3 py-1.5 rounded-lg text-red-500">Log out</a>
                    </nav>
                </header>

                <!-- Main -->
                <main class="flex-1 w-full px-6 lg:px-10 py-8">
                    <div class="fade-up mb-8">
                        <h1 class="text-2xl font-bold tracking-tight">Company Profile</h1>
                        <p class="text-sm text-slate-500 mt-1">This is the company name job seekers see on your job listings.</p>
                    </div>

                    <% if (dbError != null) { %>
                        <div class="mb-6 p-4 rounded-xl bg-red-50 text-red-700 text-sm">Database error: <%= esc(dbError) %></div>
                    <% } %>
                    <% if (saved) { %>
                        <div class="mb-6 p-4 rounded-xl bg-emerald-50 text-emerald-700 text-sm">Company profile saved.</div>
                    <% } %>
                    <% if (error != null) { %>
                        <div class="mb-6 p-4 rounded-xl bg-red-50 border border-red-200 text-red-800 text-sm"><%= esc(error) %></div>
                    <% } %>

                    <div class="grid lg:grid-cols-3 gap-6 items-start">

                        <!-- Form -->
                        <form id="companyForm" action="<%= ctx %>/SaveCompanyServlet" method="post"
                              class="fade-up d1 lg:col-span-2 bg-white rounded-2xl border border-slate-100 p-6 sm:p-8 space-y-6">
                            <div>
                                <label class="block text-sm font-medium mb-1.5" for="companyName">Company name</label>
                                <input id="companyName" type="text" name="companyName" required maxlength="100" placeholder="e.g. Acme Sdn Bhd" value="<%= esc(cName) %>" class="field">
                            </div>
                            <div>
                                <label class="block text-sm font-medium mb-1.5" for="companyAddress">Address <span class="text-slate-400 font-normal">(optional)</span></label>
                                <input id="companyAddress" type="text" name="companyAddress" maxlength="255" placeholder="Street, city, state" value="<%= esc(cAddress) %>" class="field">
                            </div>
                            <div>
                                <label class="block text-sm font-medium mb-1.5" for="website">Website <span class="text-slate-400 font-normal">(optional)</span></label>
                                <input id="website" type="text" name="website" maxlength="255" placeholder="https://example.com" value="<%= esc(cWebsite) %>" class="field">
                            </div>
                            <div class="pt-2 flex items-center gap-3">
                                <button id="submitBtn" type="submit" class="px-6 py-2.5 rounded-xl bg-indigo-600 hover:bg-indigo-700 active:scale-[.98] text-white text-sm font-medium shadow-sm transition">
                                    Save profile
                                </button>
                                <a href="<%= ctx %>/employer/dashboard.jsp" class="px-5 py-2.5 rounded-xl text-sm font-medium text-slate-500 hover:text-slate-900 transition">Cancel</a>
                            </div>
                        </form>

                        <!-- Live preview -->
                        <aside class="fade-up d2 lg:sticky lg:top-24 space-y-4">
                            <div class="flex items-center gap-2 text-xs font-semibold uppercase tracking-wide text-slate-400">
                                <span class="live-dot w-2 h-2 rounded-full bg-emerald-500"></span> Live preview
                            </div>

                            <article class="bg-white border border-slate-200 rounded-2xl p-5 shadow-sm">
                                <div class="flex items-center gap-3">
                                    <span id="pvInitial" class="w-11 h-11 rounded-xl bg-indigo-600 text-white grid place-items-center font-bold">I</span>
                                    <div class="min-w-0">
                                        <p class="font-bold leading-tight truncate">Your job title</p>
                                        <p id="pvName" class="text-sm text-slate-500 truncate">Independent employer</p>
                                    </div>
                                </div>
                                <div class="mt-4 pt-4 border-t border-slate-100 space-y-2 text-sm">
                                    <p id="pvAddress" class="text-slate-500 break-words">No address added</p>
                                    <p id="pvWebsite" class="text-slate-500 break-all">No website added</p>
                                </div>
                            </article>

                            <p class="text-xs text-slate-400 px-1">Without a company name, your jobs show as "Independent employer".</p>

                            <div class="rounded-2xl bg-indigo-600 text-white p-5 relative overflow-hidden">
                                <div class="absolute -right-8 -top-8 w-28 h-28 rounded-full bg-white/10"></div>
                                <p class="relative font-semibold text-sm">Tip</p>
                                <p class="relative text-sm text-indigo-100 mt-1">A clear company name builds trust and gets more people to apply.</p>
                            </div>
                        </aside>
                    </div>
                </main>
            </div>
        </div>

        <script>
            function $(id) { return document.getElementById(id); }

            $('todayText').textContent = new Date().toLocaleDateString('en-GB', {weekday: 'long', day: 'numeric', month: 'long', year: 'numeric'});

            function updatePreview() {
                var n = $('companyName').value.trim(), a = $('companyAddress').value.trim(), w = $('website').value.trim();
                $('pvName').textContent = n || 'Independent employer';
                $('pvInitial').textContent = (n || 'I').charAt(0).toUpperCase();

                $('pvAddress').textContent = a || 'No address added';
                $('pvAddress').classList.toggle('text-slate-400', !a);
                $('pvAddress').classList.toggle('text-slate-600', !!a);

                var site = $('pvWebsite');
                site.textContent = w || 'No website added';
                site.classList.toggle('text-slate-400', !w);
                site.classList.toggle('text-indigo-600', !!w);
            }

            ['companyName', 'companyAddress', 'website'].forEach(function (id) {
                $(id).addEventListener('input', updatePreview);
            });

            // Stop double clicks from saving twice
            $('companyForm').addEventListener('submit', function () {
                var b = $('submitBtn');
                setTimeout(function () { b.disabled = true; b.textContent = 'Saving...'; b.classList.add('opacity-60'); }, 0);
            });

            updatePreview();
        </script>
    </body>
</html>
