package com.hospital.controller;

import java.io.IOException;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

/**
 * Servlet implementation class UpdatePatientServlet
 */
@WebServlet("/UpdatePatientServlet")
public class UpdatePatientServlet extends HttpServlet {

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        int id = Integer.parseInt(request.getParameter("id"));
        int userId = Integer.parseInt(request.getParameter("user_id"));
        String name = request.getParameter("name");
        String email = request.getParameter("email");
        String contact = request.getParameter("contact");
        String bloodGroup = request.getParameter("blood_group");
        String gender = request.getParameter("gender");
        int age = Integer.parseInt(request.getParameter("age"));

        Connection con = null;

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");

            con = DriverManager.getConnection(
                "jdbc:mysql://findmyflat-db-poc.mysql.database.azure.com:3306/mediconnect" +
                "?useSSL=true&requireSSL=true&verifyServerCertificate=false&allowPublicKeyRetrieval=true",
                "fmfadmin",
                "@Azure#2025Db!"
            );

            String sql = "UPDATE patients SET name=?, email=?, contact=?, blood_group=?, gender=?, age=? WHERE id=? AND user_id=?";

            PreparedStatement ps = con.prepareStatement(sql);
            ps.setString(1, name);
            ps.setString(2, email);
            ps.setString(3, contact);
            ps.setString(4, bloodGroup);
            ps.setString(5, gender);
            ps.setInt(6, age);
            ps.setInt(7, id);
            ps.setInt(8, userId);

            ps.executeUpdate();

            // Redirect back to profile page
            response.sendRedirect("PatientDashboard.jsp");

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("PatientEditProfile.jsp.jsp?error=1");
        }
    }
}

