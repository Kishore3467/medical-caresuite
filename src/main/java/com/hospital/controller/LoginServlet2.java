package com.hospital.controller;



import java.io.*;
import javax.servlet.*;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/LoginServlet2")
public class LoginServlet2 extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
        throws ServletException, IOException {

        String email = request.getParameter("email");
        String password = request.getParameter("password");

        System.out.println("🚀 LoginServlet2 triggered - Email: " + email);

        // Hardcoded test credentials
        String testEmail = "admin@findmyflatuk.com";
        String testPassword = "admin123";

        if (email.equals(testEmail) && password.equals(testPassword)) {
            HttpSession session = request.getSession();
            session.setAttribute("userEmail", email);
            System.out.println("✅ Login success - Redirecting to dashboard.jsp");
            response.sendRedirect("index.jsp");
        } else {
            System.out.println("❌ Invalid login attempt");
            response.sendRedirect("login.jsp?error=Invalid email or password");
        }
    }
}
