package com.hospital.controller;

import java.io.IOException;
import java.sql.*;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/BillerProfileServlet")
public class BillerProfileServlet extends HttpServlet {

    private static final String DB_URL =
        "jdbc:mysql://findmyflat-db-poc.mysql.database.azure.com:3306/mediconnect" +
        "?useSSL=true&requireSSL=true&verifyServerCertificate=false&allowPublicKeyRetrieval=true";
    private static final String DB_USER = "fmfadmin";
    private static final String DB_PASS = "@Azure#2025Db!";

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || !"pharmacy_biller".equals(session.getAttribute("role"))) {
            response.sendRedirect("login.jsp?error=unauthorized");
            return;
        }

        String action = request.getParameter("action");
        if (!"update".equals(action)) {
            response.sendRedirect("biller-profile.jsp?error=Invalid action");
            return;
        }

        int userId = Integer.parseInt(request.getParameter("user_id"));
        String name = request.getParameter("name");
        String phone = request.getParameter("phone");

        String currentPassword = request.getParameter("current_password");
        String newPassword = request.getParameter("new_password");

        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            conn = DriverManager.getConnection(DB_URL, DB_USER, DB_PASS);
            conn.setAutoCommit(false);

            /* ===============================
               1️⃣ UPDATE NAME & PHONE
               =============================== */
            String updateUserSql =
            	    "UPDATE users SET name = ? WHERE id = ?";

            	ps = conn.prepareStatement(updateUserSql);
            	ps.setString(1, name);
            	ps.setInt(2, userId);
            	ps.executeUpdate();
            	ps.close();


            /* ===============================
               2️⃣ PASSWORD CHANGE (OPTIONAL)
               =============================== */
            if (newPassword != null && !newPassword.trim().isEmpty()) {

                String checkPasswordSql =
                    "SELECT password FROM users WHERE id = ?";

                ps = conn.prepareStatement(checkPasswordSql);
                ps.setInt(1, userId);
                rs = ps.executeQuery();

                if (!rs.next()) {
                    conn.rollback();
                    response.sendRedirect("biller-profile.jsp?error=User not found");
                    return;
                }

                String dbPassword = rs.getString("password");
                rs.close();
                ps.close();

                // ⚠️ If you are using hashing, replace equals() with BCrypt check
                if (!dbPassword.equals(currentPassword)) {
                    conn.rollback();
                    response.sendRedirect("biller_profile.jsp?error=Current password is incorrect");
                    return;
                }

                String updatePasswordSql =
                    "UPDATE users SET password = ? WHERE id = ?";

                ps = conn.prepareStatement(updatePasswordSql);
                ps.setString(1, newPassword); // hash here if needed
                ps.setInt(2, userId);
                ps.executeUpdate();
                ps.close();
            }

            conn.commit();

            // Update session name
            session.setAttribute("name", name);

            response.sendRedirect("biller_profile.jsp?success=true");

        } catch (Exception e) {
            e.printStackTrace();
            try { if (conn != null) conn.rollback(); } catch (Exception ex) {}
            response.sendRedirect("biller_profile.jsp?error=Something went wrong");
        } finally {
            try { if (rs != null) rs.close(); } catch (Exception e) {}
            try { if (ps != null) ps.close(); } catch (Exception e) {}
            try { if (conn != null) conn.close(); } catch (Exception e) {}
        }
    }
}
