<%--
    Shared top bar for the job seeker pages.
    Used with:  <jsp:include page="_nav.jsp"><jsp:param name="active" value="profile"/></jsp:include>
    active = profile | applications | saved
--%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="com.mycompany.jobboardapplication.model.User"%>
<%
    String navCtx = request.getContextPath();
    String active = request.getParameter("active");
    User navUser = (User) session.getAttribute("loggedInUser");
    String navName = (navUser == null || navUser.getUsername() == null) ? "User" : navUser.getUsername();
    String navInitial = navName.isEmpty() ? "U" : navName.substring(0, 1).toUpperCase();
    String safeName = navName.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\"", "&quot;");

    String[][] links = {
        {"profile", "My Profile", navCtx + "/jobSeeker/dashboard.jsp"},
        {"applications", "My Applications", navCtx + "/jobSeeker/applications.jsp"},
        {"saved", "Saved Jobs", navCtx + "/jobSeeker/savedJobs.jsp"}
    };
    String on = "text-brand-600 border-brand-500";
    String off = "text-slate-600 border-transparent hover:text-brand-600 hover:border-brand-100";
%>
<header class="sticky top-0 z-40 bg-white/85 backdrop-blur border-b border-slate-200">
    <div class="max-w-6xl mx-auto px-4 h-16 flex items-center justify-between gap-4">
        <a href="<%= navCtx %>/homepage.jsp" class="group flex items-center gap-2 shrink-0">
            <span class="w-8 h-8 rounded-lg bg-brand-500 text-white grid place-items-center font-extrabold group-hover:-rotate-6 transition">J</span>
            <span class="text-lg font-extrabold tracking-tight">JobBoard</span>
        </a>

        <nav class="hidden md:flex self-stretch gap-7 text-sm font-semibold">
            <% for (String[] l : links) { %>
                <a href="<%= l[2] %>" class="flex items-center border-b-2 transition <%= l[0].equals(active) ? on : off %>"><%= l[1] %></a>
            <% } %>
        </nav>

        <div class="flex items-center gap-3">
            <a href="<%= navCtx %>/homepage.jsp#jobs" class="hidden sm:inline-block px-4 py-2 rounded-xl bg-brand-500 hover:bg-brand-600 text-white text-sm font-semibold transition">Browse jobs</a>
            <div class="flex items-center gap-2">
                <span class="w-9 h-9 rounded-full bg-brand-50 text-brand-700 ring-2 ring-brand-100 grid place-items-center text-sm font-bold"><%= navInitial %></span>
                <span class="hidden lg:block text-sm font-semibold max-w-[8rem] truncate"><%= safeName %></span>
            </div>
            <a href="<%= navCtx %>/LogoutServlet" class="text-sm font-semibold text-slate-500 hover:text-red-600 transition">Log out</a>
        </div>
    </div>

    <nav class="md:hidden flex gap-6 overflow-x-auto px-4 text-sm font-semibold whitespace-nowrap">
        <% for (String[] l : links) { %>
            <a href="<%= l[2] %>" class="py-2.5 border-b-2 <%= l[0].equals(active) ? on : off %>"><%= l[1] %></a>
        <% } %>
        <a href="<%= navCtx %>/homepage.jsp#jobs" class="sm:hidden py-2.5 text-brand-600">Browse jobs</a>
    </nav>
</header>
