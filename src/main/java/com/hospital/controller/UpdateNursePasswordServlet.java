package com.hospital.controller;

import java.io.IOException;
import java.sql.*;
import javax.servlet.*;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/UpdateNursePasswordServlet")
public class UpdateNursePasswordServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        HttpSession session = request.getSession();
        if (session.getAttribute("user_id") == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        int userId = (int) session.getAttribute("user_id");

        String currentPassword = request.getParameter("current_password");
        String newPassword = request.getParameter("new_password");
        String confirmPassword = request.getParameter("confirm_password");

        // Check match
        if (!newPassword.equals(confirmPassword)) {
            session.setAttribute("error", "Passwords do not match!");
            response.sendRedirect("nurse_profile.jsp");
            return;
        }

        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            conn = DriverManager.getConnection(
                    "jdbc:mysql://findmyflat-db-poc.mysql.database.azure.com:3306/mediconnect" +
                    "?useSSL=true&requireSSL=true&verifyServerCertificate=false&allowPublicKeyRetrieval=true",
                    "fmfadmin",
                    "@Azure#2025Db!"
            );

            // Step 1: verify current password with DB (from users table)
            String checkSql = "SELECT password FROM users WHERE id=?";
            ps = conn.prepareStatement(checkSql);
            ps.setInt(1, userId);
            rs = ps.executeQuery();

            if (!rs.next()) {
                session.setAttribute("error", "User not found!");
                response.sendRedirect("nurse_profile.jsp");
                return;
            }

            String dbPassword = rs.getString("password");

            if (!dbPassword.equals(currentPassword)) {
                session.setAttribute("error", "Current password is incorrect!");
                response.sendRedirect("nurse_profile.jsp");
                return;
            }

            rs.close();
            ps.close();

            // Step 2: update password
            String updateSql = "UPDATE users SET password=? WHERE id=?";
            ps = conn.prepareStatement(updateSql);
            ps.setString(1, newPassword); // later we will store hashed
            ps.setInt(2, userId);

            int updated = ps.executeUpdate();
            if (updated > 0) {
                session.setAttribute("success", "Password updated successfully!");
            } else {
                session.setAttribute("error", "Unable to update password! Try again!");
            }

        } catch (Exception e) {
            session.setAttribute("error", "Error: " + e.getMessage());
            e.printStackTrace();
        } finally {
            try { if (rs != null) rs.close(); } catch (Exception ignored) {}
            try { if (ps != null) ps.close(); } catch (Exception ignored) {}
            try { if (conn != null) conn.close(); } catch (Exception ignored) {}
        }

        response.sendRedirect("nurse_profile.jsp");
    }
}
