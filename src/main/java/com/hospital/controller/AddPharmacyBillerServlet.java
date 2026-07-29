package com.hospital.controller;

import java.io.IOException;
import java.sql.*;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

import com.hospital.util.DBConnection;

@WebServlet("/AddPharmacyBillerServlet")
public class AddPharmacyBillerServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        String name = request.getParameter("name");
        String email = request.getParameter("email");

        int hospitalId = Integer.parseInt(request.getParameter("hospital_id"));
        int pharmacyId = Integer.parseInt(request.getParameter("pharmacy_id"));

        String defaultPassword = "temp123";

        Connection con = null;
        PreparedStatement psUser = null;
        PreparedStatement psMapping = null;
        ResultSet rs = null;

        try {
            con = DBConnection.getConnection();
            con.setAutoCommit(false);

            // 1️⃣ Create user
            String userSql =
                "INSERT INTO users (name, email, password, role, status, registration_type) " +
                "VALUES (?, ?, ?, 'pharmacy_biller', 'active', 'offline')";

            psUser = con.prepareStatement(userSql, Statement.RETURN_GENERATED_KEYS);
            psUser.setString(1, name);
            psUser.setString(2, email);
            psUser.setString(3, defaultPassword);
            psUser.executeUpdate();

            rs = psUser.getGeneratedKeys();
            if (!rs.next()) throw new SQLException("User ID not generated");
            int userId = rs.getInt(1);
            rs.close();

            // 2️⃣ Map biller to pharmacy
            String mapSql =
                "INSERT INTO pharmacy_biller_mapping " +
                "(user_id, hospital_id, pharmacy_id, status) " +
                "VALUES (?, ?, ?, 'active')";

            psMapping = con.prepareStatement(mapSql);
            psMapping.setInt(1, userId);
            psMapping.setInt(2, hospitalId);
            psMapping.setInt(3, pharmacyId);

            psMapping.executeUpdate();

            con.commit();

            response.sendRedirect("HospitalDashboard.jsp?msg=PharmacyBillerAdded");

        } catch (Exception e) {
            try { if (con != null) con.rollback(); } catch (Exception ignored) {}
            e.printStackTrace();
            response.sendRedirect("HospitalDashboard.jsp?error=PharmacyBillerAddFailed");

        } finally {
            try { if (rs != null) rs.close(); } catch (Exception ignored) {}
            try { if (psUser != null) psUser.close(); } catch (Exception ignored) {}
            try { if (psMapping != null) psMapping.close(); } catch (Exception ignored) {}
            try { if (con != null) con.close(); } catch (Exception ignored) {}
        }
    }
}
