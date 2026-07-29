package com.hospital.controller;

import java.io.IOException;
import java.io.InputStream;
import java.sql.*;
import javax.servlet.*;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@MultipartConfig(maxFileSize = 1024 * 1024 * 5) // 5MB limit
@WebServlet("/UpdateNurseProfileServlet")
public class UpdateNurseProfileServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession();
        int userId = (int) session.getAttribute("user_id");

        String name = request.getParameter("name");
        String email = request.getParameter("email");
        String phone = request.getParameter("phone");
        String dob = request.getParameter("dob");
        String address = request.getParameter("address");

        Connection conn = null;
        PreparedStatement ps = null;

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            conn = DriverManager.getConnection(
                "jdbc:mysql://findmyflat-db-poc.mysql.database.azure.com:3306/mediconnect?useSSL=true&requireSSL=true&verifyServerCertificate=false&allowPublicKeyRetrieval=true",
                "fmfadmin", "@Azure#2025Db!"
            );

            Part filePart = request.getPart("profile_image");
            boolean hasImage = (filePart != null && filePart.getSize() > 0);

            String sql;
            if (hasImage) {
                sql = "UPDATE nurses SET name=?, email=?, phone=?, dob=?, address=?, profile_image=? WHERE user_id=?";
            } else {
                sql = "UPDATE nurses SET name=?, email=?, phone=?, dob=?, address=? WHERE user_id=?";
            }

            ps = conn.prepareStatement(sql);

            ps.setString(1, name);
            ps.setString(2, email);
            ps.setString(3, phone);
            ps.setString(4, dob);
            ps.setString(5, address);

            if (hasImage) {
                InputStream imageInputStream = filePart.getInputStream();
                ps.setBlob(6, imageInputStream);
                ps.setInt(7, userId);
            } else {
                ps.setInt(6, userId);
            }

            int updated = ps.executeUpdate();

            if (updated > 0) {
                session.setAttribute("success", "Profile updated successfully!");
            } else {
                session.setAttribute("error", "Unable to update profile. Try again!");
            }

        } catch (Exception e) {
            e.printStackTrace();
            session.setAttribute("error", "Error: " + e.getMessage());
        } finally {
            try { if (ps != null) ps.close(); } catch (Exception ignored) {}
            try { if (conn != null) conn.close(); } catch (Exception ignored) {}
        }

        response.sendRedirect("nurse_profile.jsp");
    }
}
