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
<body class="bg-slate-50 flex items-center justify-center min-h-screen">

    <div class="w-full max-w-md bg-white p-8 rounded-xl shadow-md border border-slate-100">
        <div class="mb-6 text-center">
            <h2 class="text-2xl font-bold text-slate-800">Create an Account</h2>
            <p class="text-sm text-slate-500 mt-1">Sign up to get started on the job board</p>
        </div>

        <!-- Form submits via POST to your /register servlet -->
        <form action="register" method="POST" class="space-y-4">
            <div>
                <label class="block text-sm font-medium text-slate-700 mb-1">Full Name</label>
                <input type="text" name="fullname" required 
                    class="w-full px-4 py-2 border border-slate-300 rounded-lg focus:outline-none focus:ring-2 focus:ring-blue-500 focus:border-transparent text-slate-800"
                    placeholder="John Doe">
            </div>

            <div>
                <label class="block text-sm font-medium text-slate-700 mb-1">Email Address</label>
                <input type="email" name="email" required 
                    class="w-full px-4 py-2 border border-slate-300 rounded-lg focus:outline-none focus:ring-2 focus:ring-blue-500 focus:border-transparent text-slate-800"
                    placeholder="john@example.com">
            </div>

            <button type="submit" 
                class="w-full bg-blue-600 hover:bg-blue-700 text-white font-medium py-2.5 rounded-lg transition duration-200 shadow-sm">
                Register
            </button>
        </form>

        <div class="mt-6 text-center text-sm text-slate-500">
            Already have an account? miaw <a href="#" class="text-blue-600 hover:underline font-medium">Log in</a>
        </div>
    </div>

</body>
</html>
