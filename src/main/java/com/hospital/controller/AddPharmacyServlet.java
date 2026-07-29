package com.hospital.controller;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import com.hospital.util.DBConnection;

@WebServlet("/AddPharmacyServlet")
public class AddPharmacyServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        // 1️⃣ Read form data
        String pharmacyName = request.getParameter("name");
        String location = request.getParameter("location");
        String status = request.getParameter("status"); // default: active

        int hospitalId = Integer.parseInt(request.getParameter("hospital_id"));

        Connection con = null;
        PreparedStatement ps = null;

        try {
            con = DBConnection.getConnection();
            con.setAutoCommit(false);

            // 2️⃣ Insert pharmacy
            String sql =
                "INSERT INTO pharmacies (hospital_id, name, location, status) " +
                "VALUES (?, ?, ?, ?)";

            ps = con.prepareStatement(sql);
            ps.setInt(1, hospitalId);
            ps.setString(2, pharmacyName);
            ps.setString(3, location);
            ps.setString(4, status != null ? status : "active");

            ps.executeUpdate();

            con.commit();

            // 3️⃣ Redirect success
            response.sendRedirect("HospitalDashboard.jsp?msg=PharmacyAdded");

        } catch (Exception e) {
            try { if (con != null) con.rollback(); } catch (Exception ignored) {}
            e.printStackTrace();

            response.sendRedirect("HospitalDashboard.jsp?error=PharmacyAddFailed");

        } finally {
            try { if (ps != null) ps.close(); } catch (Exception ignored) {}
            try { if (con != null) con.close(); } catch (Exception ignored) {}
        }
    }
}
