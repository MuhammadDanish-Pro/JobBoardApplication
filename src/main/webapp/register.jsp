<%-- 
    Document   : register
    Created on : Nov 15, 2026, 12:35:12 PM
    Author     : Muhammad Danish
--%>

<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Register - Job Board</title>
    <!-- Tailwind CSS CDN -->
    <script src="https://cdn.tailwindcss.com"></script>
</head>
    <body class="min-h-screen bg-gradient-to-br from-slate-900 via-blue-950 to-slate-900 flex items-center justify-center p-4 selection:bg-blue-500 selection:text-white">
        <div class="w-full max-w-4xl bg-white rounded-2xl shadow-2xl overflow-hidden grid grid-cols-1 md:grid-cols-12">
            <!-- Left Brand Panel -->
            <div class="md:col-span-5 bg-gradient-to-br from-blue-600 to-indigo-700 text-white p-8 flex flex-col justify-between">
                <div>
                    <div class="inline-flex items-center gap-2 px-3 py-1 rounded-full bg-white/15 text-xs font-medium tracking-wide backdrop-blur-sm">
                        <span class="h-2 w-2 rounded-full bg-emerald-300 animate-pulse"></span>
                        CSC584 Job Portal
                    </div>
                    <h1 class="mt-6 text-3xl font-extrabold leading-tight tracking-tight">
                        Start your next chapter on JobBoard.
                    </h1>
                    <p class="mt-3 text-blue-100 text-sm leading-relaxed">
                        Whether you're hunting for your next role or hiring top talent, set up your account in under a minute.
                    </p>
                </div>

                <div class="mt-8 space-y-3 text-xs text-blue-100/90 border-t border-white/15 pt-5">
                    <div class="flex items-center gap-2.5">
                        <span class="h-5 w-5 rounded-full bg-white/20 flex items-center justify-center font-bold">✓</span>
                        <span>Dedicated Job Seeker &amp; Employer accounts</span>
                    </div>
                    <div class="flex items-center gap-2.5">
                        <span class="h-5 w-5 rounded-full bg-white/20 flex items-center justify-center font-bold">✓</span>
                        <span>Instant profile &amp; session access</span>
                    </div>
                </div>
            </div>

            <!-- Right Form Panel -->
            <div class="md:col-span-7 p-8 sm:p-10">
                <div class="mb-6">
                    <h2 class="text-2xl font-bold text-slate-900">Create an account</h2>
                    <p class="text-sm text-slate-500 mt-1">Fill in your details below to get started.</p>
                </div>

                <% if (request.getAttribute("error") != null) { %>
                    <div class="mb-5 p-3.5 rounded-xl bg-red-50 border border-red-200 text-red-700 text-sm flex items-start gap-2.5">
                        <span class="font-bold">!</span>
                        <span><%= request.getAttribute("error") %></span>
                    </div>
                <% } %>

                <form action="<%= request.getContextPath() %>/RegisterServlet" method="post" class="space-y-4">
                    <div>
                        <label class="block text-xs font-semibold uppercase tracking-wider text-slate-600 mb-1.5">Username</label>
                        <input type="text" name="username" placeholder="e.g. Muhammad Danish" required
                               class="w-full px-3.5 py-2.5 text-sm bg-slate-50 border border-slate-200 rounded-xl text-slate-900 placeholder-slate-400 focus:bg-white focus:outline-none focus:ring-2 focus:ring-blue-500 focus:border-transparent transition">
                    </div>

                    <div class="grid grid-cols-1 sm:grid-cols-2 gap-4">
                        <div>
                            <label class="block text-xs font-semibold uppercase tracking-wider text-slate-600 mb-1.5">Email</label>
                            <input type="email" name="email" placeholder="you@example.com" required
                                   class="w-full px-3.5 py-2.5 text-sm bg-slate-50 border border-slate-200 rounded-xl text-slate-900 placeholder-slate-400 focus:bg-white focus:outline-none focus:ring-2 focus:ring-blue-500 focus:border-transparent transition">
                        </div>

                        <div>
                            <label class="block text-xs font-semibold uppercase tracking-wider text-slate-600 mb-1.5">Phone Number</label>
                            <input type="text" name="phoneNumber" placeholder="01155317190" required
                                   class="w-full px-3.5 py-2.5 text-sm bg-slate-50 border border-slate-200 rounded-xl text-slate-900 placeholder-slate-400 focus:bg-white focus:outline-none focus:ring-2 focus:ring-blue-500 focus:border-transparent transition">
                        </div>
                    </div>

                    <div class="grid grid-cols-1 sm:grid-cols-2 gap-4">
                        <div>
                            <label class="block text-xs font-semibold uppercase tracking-wider text-slate-600 mb-1.5">Password</label>
                            <input type="password" name="password" placeholder="••••••••" required
                                   class="w-full px-3.5 py-2.5 text-sm bg-slate-50 border border-slate-200 rounded-xl text-slate-900 placeholder-slate-400 focus:bg-white focus:outline-none focus:ring-2 focus:ring-blue-500 focus:border-transparent transition">
                        </div>

                        <div>
                            <label class="block text-xs font-semibold uppercase tracking-wider text-slate-600 mb-1.5">Register As</label>
                            <select name="userType" required
                                    class="w-full px-3.5 py-2.5 text-sm bg-slate-50 border border-slate-200 rounded-xl text-slate-900 focus:bg-white focus:outline-none focus:ring-2 focus:ring-blue-500 focus:border-transparent transition">
                                <option value="JOB_SEEKER">Job Seeker</option>
                                <option value="EMPLOYER">Employer</option>
                            </select>
                        </div>
                    </div>

                    <button type="submit"
                            class="mt-2 w-full bg-gradient-to-r from-blue-600 to-indigo-600 hover:from-blue-700 hover:to-indigo-700 text-white font-semibold py-3 rounded-xl shadow-lg shadow-blue-600/25 hover:shadow-blue-600/40 active:scale-[0.99] transition">
                        Create Account
                    </button>
                </form>

                <p class="mt-6 text-center text-sm text-slate-500">
                    Already have an account?
                    <a href="login.jsp" class="text-blue-600 hover:text-blue-700 font-semibold hover:underline">Sign in</a>
                </p>
            </div>
        </div>
    </body>
</html>
