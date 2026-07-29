package com.hospital.controller;

import java.io.IOException;
import java.sql.*;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/PharmacistProfileServlet")
public class PharmacistProfileServlet extends HttpServlet {

    private static final String DB_URL =
        "jdbc:mysql://findmyflat-db-poc.mysql.database.azure.com:3306/mediconnect" +
        "?useSSL=true&requireSSL=true&verifyServerCertificate=false&allowPublicKeyRetrieval=true";

    private static final String DB_USER = "fmfadmin";
    private static final String DB_PASS = "@Azure#2025Db!";

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        // 🔐 Security check
        if (session == null || !"pharmacist".equals(session.getAttribute("role"))) {
            response.sendRedirect("login.jsp?error=unauthorized");
            return;
        }

        String action = request.getParameter("action");
        if (!"update".equals(action)) {
            response.sendRedirect("pharmacist_profile.jsp?error=Invalid action");
            return;
        }

        int pharmacistId = Integer.parseInt(request.getParameter("pharmacist_id"));
        String name = request.getParameter("name");
        String phone = request.getParameter("phone");
        String licenseNumber = request.getParameter("license_number");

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
               1️⃣ UPDATE BASIC PROFILE
               =============================== */
            String updateProfileSql =
                "UPDATE pharmacists " +
                "SET name = ?, phone = ?, license_number = ?, profile_status = 'pending' " +
                "WHERE id = ?";

            ps = conn.prepareStatement(updateProfileSql);
            ps.setString(1, name);
            ps.setString(2, phone);
            ps.setString(3, licenseNumber);
            ps.setInt(4, pharmacistId);
            ps.executeUpdate();
            ps.close();

            /* ===============================
               2️⃣ PASSWORD CHANGE (OPTIONAL)
               =============================== */
            if (newPassword != null && !newPassword.trim().isEmpty()) {

                String fetchPasswordSql =
                    "SELECT password FROM users WHERE id = ?";

                ps = conn.prepareStatement(fetchPasswordSql);
                ps.setInt(1, pharmacistId);
                rs = ps.executeQuery();

                if (!rs.next()) {
                    conn.rollback();
                    response.sendRedirect("pharmacist_profile.jsp?error=User not found");
                    return;
                }

                String dbPassword = rs.getString("password");
                rs.close();
                ps.close();

                // ⚠️ Plain-text comparison (OK for dev, not prod)
                if (!dbPassword.equals(currentPassword)) {
                	System.out.println(dbPassword);
                	System.out.println(currentPassword);
                    conn.rollback();
                    response.sendRedirect("pharmacist_profile.jsp?error=Current password is incorrect");
                    return;
                }

                String updatePasswordSql =
                    "UPDATE users SET password = ? WHERE id = ?";

                ps = conn.prepareStatement(updatePasswordSql);
                ps.setString(1, newPassword); // hash in production
                ps.setInt(2, pharmacistId);
                ps.executeUpdate();
                ps.close();
            }

            /* ===============================
               3️⃣ COMMIT
               =============================== */
            conn.commit();

            // Update session name
            session.setAttribute("name", name);

            response.sendRedirect("pharmacist_profile.jsp?success=true");

        } catch (Exception e) {
            e.printStackTrace();
            try { if (conn != null) conn.rollback(); } catch (Exception ex) {}
            response.sendRedirect("pharmacist_profile.jsp?error=Something went wrong");
        } finally {
            try { if (rs != null) rs.close(); } catch (Exception e) {}
            try { if (ps != null) ps.close(); } catch (Exception e) {}
            try { if (conn != null) conn.close(); } catch (Exception e) {}
        }
    }
}
