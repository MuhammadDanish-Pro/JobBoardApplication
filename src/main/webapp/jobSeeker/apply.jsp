<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.*, java.math.BigDecimal"%>
<%@page import="com.mycompany.jobboardapplication.model.User"%>
<%!
    String esc(String s) {
        if (s == null) return "";
        return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\"", "&quot;");
    }
    String pick(String param, Map<String, Object> profile, String key) {
        if (param != null) return param;
        if (profile != null && profile.get(key) != null) return String.valueOf(profile.get(key));
        return "";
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
    Map<String, Object> job = (Map<String, Object>) request.getAttribute("job");
    Map<String, Object> profile = (Map<String, Object>) request.getAttribute("profile");
    String error = (String) request.getAttribute("error");
    boolean alreadyApplied = Boolean.TRUE.equals(request.getAttribute("alreadyApplied"));

    String fullname = pick(request.getParameter("fullname"), profile, "fullname");
    if (fullname.isEmpty()) fullname = loggedInUser.getUsername();
    String education = pick(request.getParameter("educationLevel"), profile, "educationLevel");
    String experience = pick(request.getParameter("workExperience"), profile, "workExperience");
    String coverLetter = request.getParameter("coverLetter") == null ? "" : request.getParameter("coverLetter");
    String savedResume = profile == null || profile.get("resume") == null ? "" : String.valueOf(profile.get("resume"));

    String jobTitle = "", company = "", typeLabel = "", salaryText = "";
    int jobId = -1;
    if (job != null) {
        jobId = (Integer) job.get("jobId");
        jobTitle = (String) job.get("title");
        company = (String) job.get("company");
        typeLabel = String.valueOf(job.get("type")).replace("_", " ");
        BigDecimal salary = (BigDecimal) job.get("salary");
        salaryText = salary == null ? "Salary not disclosed" : "RM " + String.format("%,.2f", salary) + " / month";
    }
%>
<!DOCTYPE html>
<html lang="en">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Apply - JobBoard</title>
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
            :focus-visible { outline: 2px solid #2F5BFF; outline-offset: 2px; }
        </style>
    </head>
    <body class="bg-slate-50 text-ink antialiased">

        <header class="bg-white border-b border-slate-200">
            <div class="max-w-5xl mx-auto px-4 h-16 flex items-center justify-between">
                <a href="<%= ctx %>/homepage.jsp" class="flex items-center gap-2">
                    <span class="w-8 h-8 rounded-lg bg-brand-500 text-white grid place-items-center font-extrabold">J</span>
                    <span class="text-lg font-extrabold tracking-tight">JobBoard</span>
                </a>
                <a href="<%= ctx %>/homepage.jsp#jobs" class="text-sm font-semibold text-slate-600 hover:text-brand-600">&larr; Back to jobs</a>
            </div>
        </header>

        <main class="max-w-5xl mx-auto px-4 py-10">
            <% if (job == null) { %>
                <div class="p-4 rounded-xl bg-red-50 text-red-700 text-sm"><%= esc(error == null ? "Job not found." : error) %></div>
            <% } else { %>
            <h1 class="text-3xl font-extrabold tracking-tight">Apply for this job</h1>
            <p class="mt-1 text-slate-600">Check your details, add a cover letter, and send your application.</p>

            <div class="mt-8 grid lg:grid-cols-3 gap-8 items-start">

                <!-- Form -->
                <div class="lg:col-span-2">
                    <% if (error != null) { %>
                        <div class="mb-4 p-4 rounded-xl bg-red-50 border border-red-200 text-red-800 text-sm"><%= esc(error) %></div>
                    <% } %>

                    <% if (alreadyApplied) { %>
                        <div class="p-6 rounded-2xl bg-white border border-slate-200">
                            <p class="font-bold">You have already applied for this job.</p>
                            <p class="mt-1 text-sm text-slate-600">The employer will review your application.</p>
                            <a href="<%= ctx %>/homepage.jsp#jobs" class="inline-block mt-4 text-sm font-semibold bg-brand-500 hover:bg-brand-600 text-white px-4 py-2 rounded-lg transition">Browse more jobs</a>
                        </div>
                    <% } else { %>
                    <form action="<%= ctx %>/ApplyServlet" method="post" enctype="multipart/form-data"
                          class="bg-white rounded-2xl border border-slate-200 p-6 space-y-5">
                        <input type="hidden" name="jobId" value="<%= jobId %>">

                        <div>
                            <label class="block text-sm font-semibold mb-1" for="fullname">Full name</label>
                            <input id="fullname" type="text" name="fullname" required maxlength="100" value="<%= esc(fullname) %>"
                                   class="w-full px-3 py-2.5 border border-slate-300 rounded-xl text-sm">
                        </div>

                        <div class="grid sm:grid-cols-2 gap-4">
                            <div>
                                <label class="block text-sm font-semibold mb-1">Email</label>
                                <input type="text" value="<%= esc(loggedInUser.getEmail()) %>" disabled
                                       class="w-full px-3 py-2.5 border border-slate-200 bg-slate-50 text-slate-500 rounded-xl text-sm">
                            </div>
                            <div>
                                <label class="block text-sm font-semibold mb-1">Phone</label>
                                <input type="text" value="<%= esc(loggedInUser.getPhoneNumber() == null ? "Not provided" : loggedInUser.getPhoneNumber()) %>" disabled
                                       class="w-full px-3 py-2.5 border border-slate-200 bg-slate-50 text-slate-500 rounded-xl text-sm">
                            </div>
                        </div>

                        <div>
                            <label class="block text-sm font-semibold mb-1" for="edu">Education level</label>
                            <select id="edu" name="educationLevel" class="w-full px-3 py-2.5 border border-slate-300 rounded-xl text-sm bg-white">
                                <%
                                    String[] levels = {"", "SPM", "Certificate", "Diploma", "Bachelor's degree", "Master's degree", "PhD"};
                                    boolean found = false;
                                    for (String l : levels) {
                                        boolean sel = l.equals(education);
                                        if (sel) found = true;
                                %>
                                    <option value="<%= esc(l) %>" <%= sel ? "selected" : "" %>><%= l.isEmpty() ? "Select..." : esc(l) %></option>
                                <% }
                                   if (!found && !education.isEmpty()) { %>
                                    <option value="<%= esc(education) %>" selected><%= esc(education) %></option>
                                <% } %>
                            </select>
                        </div>

                        <div>
                            <label class="block text-sm font-semibold mb-1" for="exp">Work experience</label>
                            <textarea id="exp" name="workExperience" rows="4" placeholder="Where have you worked, and what did you do?"
                                      class="w-full px-3 py-2.5 border border-slate-300 rounded-xl text-sm"><%= esc(experience) %></textarea>
                        </div>

                        <div>
                            <label class="block text-sm font-semibold mb-1" for="resume">Resume (PDF, DOC or DOCX, max 5 MB)</label>
                            <input id="resume" type="file" name="resume" accept=".pdf,.doc,.docx"
                                   class="w-full text-sm file:mr-3 file:px-4 file:py-2 file:rounded-lg file:border-0 file:bg-brand-50 file:text-brand-700 file:font-semibold hover:file:bg-brand-100">
                            <% if (!savedResume.isEmpty()) { %>
                                <p class="mt-1 text-xs text-slate-500">Current resume on your profile: <span class="font-medium"><%= esc(savedResume) %></span>. Leave empty to keep using it.</p>
                            <% } %>
                        </div>

                        <div>
                            <label class="block text-sm font-semibold mb-1" for="cover">Cover letter</label>
                            <textarea id="cover" name="coverLetter" rows="6" placeholder="Why are you a good fit for this role?"
                                      class="w-full px-3 py-2.5 border border-slate-300 rounded-xl text-sm"><%= esc(coverLetter) %></textarea>
                        </div>

                        <div class="flex items-center gap-3 pt-2">
                            <button type="submit" class="bg-brand-500 hover:bg-brand-600 active:scale-[.98] transition text-white font-semibold text-sm px-6 py-3 rounded-xl">
                                Submit application
                            </button>
                            <a href="<%= ctx %>/homepage.jsp#jobs" class="text-sm font-semibold text-slate-500 hover:text-ink">Cancel</a>
                        </div>
                    </form>
                    <% } %>
                </div>

                <!-- Job summary -->
                <aside class="bg-white rounded-2xl border border-slate-200 p-6 lg:sticky lg:top-6">
                    <div class="flex items-center gap-3">
                        <span class="w-11 h-11 rounded-xl bg-brand-500 text-white grid place-items-center font-bold"><%= esc(company.substring(0, 1).toUpperCase()) %></span>
                        <div class="min-w-0">
                            <h2 class="font-bold leading-tight"><%= esc(jobTitle) %></h2>
                            <p class="text-sm text-slate-500"><%= esc(company) %></p>
                        </div>
                    </div>
                    <div class="mt-4 flex flex-wrap gap-2 text-xs">
                        <span class="px-2.5 py-1 rounded-full bg-brand-50 text-brand-700 font-medium"><%= esc(typeLabel) %></span>
                        <span class="px-2.5 py-1 rounded-full bg-slate-100 text-slate-600"><%= esc(salaryText) %></span>
                    </div>
                    <p class="mt-4 text-sm text-slate-600 leading-relaxed whitespace-pre-line"><%= esc((String) job.get("description")) %></p>
                </aside>
            </div>
            <% } %>
        </main>
    </body>
</html>
