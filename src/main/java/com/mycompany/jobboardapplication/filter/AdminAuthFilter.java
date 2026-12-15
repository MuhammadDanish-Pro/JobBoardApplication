/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package com.mycompany.jobboardapplication.filter;

import com.mycompany.jobboardapplication.model.User;
import jakarta.servlet.Filter;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.ServletRequest;
import jakarta.servlet.ServletResponse;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;

/**
 *
 * @author COLORFUL
 */

@WebFilter("/admin/*")
public class AdminAuthFilter implements Filter {

    @Override
    public void doFilter(
            ServletRequest request,
            ServletResponse response,
            FilterChain chain)
            throws IOException, ServletException {

        HttpServletRequest httpRequest =
                (HttpServletRequest) request;

        HttpServletResponse httpResponse =
                (HttpServletResponse) response;

        // Prevent caching of administrator pages
        httpResponse.setHeader(
                "Cache-Control", "no-store, no-cache, must-revalidate");

        httpResponse.setHeader("Pragma", "no-cache");
        httpResponse.setDateHeader("Expires", 0);

        // Retrieve the existing session
        HttpSession session = httpRequest.getSession(false);

        Object sessionUser = session == null
                ? null
                : session.getAttribute("loggedInUser");

        // Check whether the user has logged in
        if (!(sessionUser instanceof User)) {

            httpResponse.sendRedirect(
                    httpRequest.getContextPath()
                    + "/login.jsp");

            return;
        }

        User loggedInUser = (User) sessionUser;

        // Check whether the user is an administrator
        if (!"ADMIN".equalsIgnoreCase(
                loggedInUser.getUserType())) {

            httpResponse.sendError(
                    HttpServletResponse.SC_FORBIDDEN,
                    "Access denied: Admin privileges required.");

            return;
        }

        // Allow authorized administrators to proceed
        chain.doFilter(request, response);
    }
}

