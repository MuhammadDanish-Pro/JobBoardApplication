<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="com.mycompany.jobboardapplication.model.AdminReport,com.mycompany.jobboardapplication.model.User,java.util.List,java.util.Locale"%>
<%!
    private String h(String s) {
        return s == null ? "" : s.replace("&","&amp;").replace("<","&lt;").replace(">","&gt;").replace("\"","&quot;").replace("'","&#39;");
    }
%>
<%
    String ctx=request.getContextPath();
    User user=(User)session.getAttribute("loggedInUser");
    if(user==null){response.sendRedirect(ctx+"/login.jsp");return;}
    if(!"ADMIN".equalsIgnoreCase(user.getUserType())){response.sendError(403);return;}
    AdminReport report=(AdminReport)request.getAttribute("report");
    String error=(String)request.getAttribute("error");
    if(report==null && error==null){response.sendRedirect(ctx+"/admin/reports");return;}
    String from=(String)request.getAttribute("from"), to=(String)request.getAttribute("to"), today=(String)request.getAttribute("today");
%>
<!DOCTYPE html>
<html lang="en"><head>
<meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Recruitment Reports - JobBoard</title>
<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet">
<script src="https://cdn.tailwindcss.com"></script>
<script>tailwind.config={theme:{extend:{fontFamily:{sans:['"Plus Jakarta Sans"','system-ui','sans-serif']},colors:{ink:'#0E1A2B',brand:{50:'#EEF3FF',100:'#DCE6FF',500:'#2F5BFF',600:'#2149E0',700:'#1A3AB8'},mint:'#16B67A'}}}};</script>
<style>
body{font-family:'Plus Jakarta Sans',system-ui,sans-serif}.hero-bg{background:radial-gradient(900px 400px at 85% -10%,rgba(47,91,255,.35),transparent 60%),radial-gradient(600px 300px at 0% 100%,rgba(22,182,122,.18),transparent 60%),#0E1A2B}
.report-bar{background:#2F5BFF;height:10px;border-radius:999px;min-width:0}.report-track{background:#EEF3FF;border-radius:999px}.report-row{break-inside:avoid}
@media print{.no-print{display:none!important}body{background:white!important;color:black!important}.hero-bg{background:white!important;color:black!important}.hero-bg *{color:black!important}main .report-wrap{margin-top:0!important}.report-panel{box-shadow:none!important}.report-bar,.report-track{print-color-adjust:exact;-webkit-print-color-adjust:exact}.report-panel h2{break-after:avoid}footer{background:white!important;color:black!important}}
</style></head>
<body class="bg-slate-50 text-ink min-h-screen flex flex-col">
<header class="no-print sticky top-0 z-40 bg-white/85 backdrop-blur border-b border-slate-200"><div class="max-w-6xl mx-auto px-4 min-h-16 py-3 flex flex-wrap items-center justify-between gap-3">
<a href="<%= ctx %>/homepage.jsp" class="flex items-center gap-2"><span class="w-8 h-8 rounded-lg bg-brand-500 text-white grid place-items-center font-extrabold">J</span><span class="text-lg font-extrabold tracking-tight">JobBoard</span></a>
<nav class="flex items-center gap-4 text-sm font-semibold text-slate-600"><a href="<%= ctx %>/homepage.jsp">Homepage</a><a href="<%= ctx %>/admin/dashboard">Dashboard</a><a href="<%= ctx %>/admin/reports" aria-current="page" class="text-brand-600">Reports</a></nav>
<a href="<%= ctx %>/LogoutServlet" class="text-sm font-semibold text-white bg-brand-500 hover:bg-brand-600 rounded-xl px-4 py-2.5">Logout</a></div></header>
<main class="flex-1"><section class="hero-bg text-white"><div class="max-w-6xl mx-auto px-4 pt-10 pb-20"><span class="inline-flex items-center gap-2 text-xs font-semibold bg-white/10 rounded-full px-3 py-1.5"><span class="w-2 h-2 rounded-full bg-mint"></span> Administrator portal</span><h1 class="mt-5 text-3xl sm:text-5xl font-extrabold">Recruitment Reports</h1><p class="mt-3 text-slate-300">Monitor platform activity and analyse recruitment outcomes.</p></div></section>
<div class="report-wrap max-w-6xl mx-auto px-4 -mt-10 relative pb-12 space-y-6">
<section class="no-print bg-white rounded-2xl border border-slate-200 shadow-sm p-5">
<h2 class="font-bold text-lg mb-2">Application submission period</h2><p class="text-sm text-slate-500 mb-4">Only application statistics are filtered. Platform, employment type and company totals are current snapshots.</p>
<form method="get" action="<%= ctx %>/admin/reports" class="flex flex-wrap gap-3 items-end">
<label class="text-sm font-semibold">From<input required type="date" name="from" value="<%= h(from) %>" min="1000-01-01" max="<%= h(today) %>" class="block border border-slate-300 rounded-xl p-2 mt-1"></label>
<label class="text-sm font-semibold">To<input required type="date" name="to" value="<%= h(to) %>" min="1000-01-01" max="<%= h(today) %>" class="block border border-slate-300 rounded-xl p-2 mt-1"></label>
<button class="bg-brand-500 text-white rounded-xl px-4 py-2.5 font-semibold" type="submit">Generate Report</button><a class="rounded-xl border border-slate-300 px-4 py-2.5 text-sm" href="<%= ctx %>/admin/reports">Reset</a>
<% if(report!=null){ %><a class="bg-brand-50 text-brand-600 rounded-xl px-4 py-2.5 text-sm font-semibold" href="<%= ctx %>/admin/reports?format=csv&amp;from=<%= h(report.from().toString()) %>&amp;to=<%= h(report.to().toString()) %>">Export CSV</a><button type="button" onclick="window.print()" class="border border-slate-300 rounded-xl px-4 py-2.5 text-sm font-semibold">Print / Save PDF</button><% } %>
</form></section>
<% if(error!=null){ %><div role="alert" class="bg-red-50 border border-red-200 text-red-700 p-4 rounded-xl"><%= h(error) %></div><% } %>
<% if(report!=null){ %>
<p class="text-sm text-slate-500">Application submission period: <strong><%= h(report.from().toString()) %> to <%= h(report.to().toString()) %></strong> (inclusive). Statuses are current, not historical snapshots.</p>
<section><h2 class="text-xl font-extrabold mb-3">Platform overview <span class="text-xs font-medium text-slate-500">Current snapshot</span></h2><div class="grid grid-cols-2 md:grid-cols-5 gap-3">
<% String[] names={"Employers","Applicants","Jobs","Companies","Saved jobs"}; long[] totals={report.employers(),report.applicants(),report.jobs(),report.companies(),report.savedJobs()}; for(int i=0;i<names.length;i++){ %>
<article class="report-row bg-white rounded-2xl border border-slate-200 p-5 shadow-sm"><p class="text-sm text-slate-500 font-semibold"><%= names[i] %></p><p class="text-3xl font-extrabold mt-2"><%= totals[i] %></p></article><% } %></div></section>
<section><h2 class="text-xl font-extrabold mb-3">Application summary</h2><div class="grid grid-cols-2 md:grid-cols-3 lg:grid-cols-6 gap-3">
<% String[] labels={"Submitted","Pending","Reviewed","Accepted","Rejected","Acceptance rate"}; String[] vals={Long.toString(report.totalApplications()),Long.toString(report.statusCount("PENDING")),Long.toString(report.statusCount("REVIEWED")),Long.toString(report.statusCount("ACCEPTED")),Long.toString(report.statusCount("REJECTED")),report.totalApplications()==0?"N/A":String.format(Locale.ROOT,"%.1f%%",report.acceptanceRate())}; for(int i=0;i<labels.length;i++){ %><article class="report-row bg-white rounded-2xl border border-slate-200 p-4 shadow-sm"><p class="text-xs text-slate-500 font-semibold"><%= labels[i] %></p><p class="text-2xl font-extrabold mt-2"><%= vals[i] %></p></article><% } %></div><p class="text-xs text-slate-500 mt-2">Acceptance rate = currently accepted applications / all submitted applications within the selected period.</p></section>
<%
String[] headings={"Jobs by employment type","Application status distribution","Top 10 companies by vacancies","Monthly application submissions"};
String[] subtitles={"Current vacancies","Selected submission period","Current vacancies; companies with no vacancies excluded","Selected period; first and last months may be partial"};
List<List<AdminReport.Count>> groups=List.of(report.employmentTypes(),report.applicationStatuses(),report.topCompanies(),report.monthlyApplications());
%>
<div class="grid grid-cols-1 lg:grid-cols-2 gap-5">
<% for(int i=0;i<groups.size();i++){ List<AdminReport.Count> rows=groups.get(i);long max=rows.stream().mapToLong(AdminReport.Count::count).max().orElse(0); %>
<section class="report-panel bg-white rounded-2xl border border-slate-200 p-5 shadow-sm"><h2 class="text-lg font-extrabold"><%= headings[i] %></h2><p class="text-xs text-slate-500 mt-1 mb-5"><%= subtitles[i] %></p>
<% if(max==0){ %><p class="text-sm text-slate-500 mb-3">No records for this report.</p><% } %>
<div class="space-y-3"><% for(AdminReport.Count row:rows){ double width=max==0?0:100.0*row.count()/max; %>
<div class="report-row"><div class="flex justify-between gap-3 text-sm mb-1"><span class="break-all"><%= h(i<2?row.label().replace('_',' '):row.label()) %></span><strong><%= row.count() %></strong></div><div class="report-track" aria-hidden="true"><div class="report-bar" style="width:<%= String.format(Locale.ROOT,"%.4f",width) %>%"></div></div></div>
<% } %></div></section><% } %></div>
<% } %></div></main>
<footer class="bg-ink text-slate-300 py-5 text-center text-xs">CSC584 Job Board Application | Administrator Portal</footer>
</body></html>
