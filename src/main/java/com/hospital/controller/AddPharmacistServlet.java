package com.hospital.controller;

import java.io.IOException;
import java.sql.*;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

import com.hospital.util.DBConnection;

@WebServlet("/AddPharmacistServlet")
public class AddPharmacistServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        String name = request.getParameter("name");
        String email = request.getParameter("email");
        String phone = request.getParameter("phone");
        String licenseNumber = request.getParameter("license_number");

        int hospitalId = Integer.parseInt(request.getParameter("hospital_id"));
        int pharmacyId = Integer.parseInt(request.getParameter("pharmacy_id")); // for future use if needed

        String defaultPassword = "temp123";

        Connection con = null;
        PreparedStatement psUser = null;
        PreparedStatement psPharmacist = null;
        ResultSet rs = null;

        try {
            con = DBConnection.getConnection();
            con.setAutoCommit(false);

            // 1️⃣ Create user
            String userSql =
                "INSERT INTO users (name, email, password, role, status, registration_type) " +
                "VALUES (?, ?, ?, 'pharmacist', 'active', 'offline')";

            psUser = con.prepareStatement(userSql, Statement.RETURN_GENERATED_KEYS);
            psUser.setString(1, name);
            psUser.setString(2, email);
            psUser.setString(3, defaultPassword);
            psUser.executeUpdate();

            rs = psUser.getGeneratedKeys();
            if (!rs.next()) throw new SQLException("User ID not generated");
            int userId = rs.getInt(1);
            rs.close();

            // 2️⃣ Insert pharmacist
            String pharmacistSql =
                "INSERT INTO pharmacists " +
                "(user_id, hospital_id, name, email, phone, license_number, license_verified, profile_status) " +
                "VALUES (?, ?, ?, ?, ?, ?, 0, 'pending')";

            psPharmacist = con.prepareStatement(pharmacistSql);
            psPharmacist.setInt(1, userId);
            psPharmacist.setInt(2, hospitalId);
            psPharmacist.setString(3, name);
            psPharmacist.setString(4, email);
            psPharmacist.setString(5, phone);
            psPharmacist.setString(6, licenseNumber);

            psPharmacist.executeUpdate();

            con.commit();

            response.sendRedirect("HospitalDashboard.jsp?msg=PharmacistAdded");

        } catch (Exception e) {
            try { if (con != null) con.rollback(); } catch (Exception ignored) {}
            e.printStackTrace();
            response.sendRedirect("HospitalDashboard.jsp?error=PharmacistAddFailed");

        } finally {
            try { if (rs != null) rs.close(); } catch (Exception ignored) {}
            try { if (psUser != null) psUser.close(); } catch (Exception ignored) {}
            try { if (psPharmacist != null) psPharmacist.close(); } catch (Exception ignored) {}
            try { if (con != null) con.close(); } catch (Exception ignored) {}
        }
    }
}
