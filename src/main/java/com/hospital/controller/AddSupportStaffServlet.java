package com.hospital.controller;

import com.hospital.util.DBConnection;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;

@WebServlet("/AddSupportStaffServlet")
public class AddSupportStaffServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        // 🔐 Session validation
        if (session == null || session.getAttribute("hospital_id") == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        int hospitalId = (Integer) session.getAttribute("hospital_id");

        // 📥 Form data
        String name = request.getParameter("name");
        String staffType = request.getParameter("role");       // Cleaner, Security
        String department = request.getParameter("department");
        String shift = request.getParameter("shift");
        String phone = request.getParameter("phone");
        String employmentType = request.getParameter("employment_type"); // Permanent / Contract
        String notes = request.getParameter("notes");

        Connection con = null;
        PreparedStatement ps = null;

        try {
            con = DBConnection.getConnection();

            ps = con.prepareStatement(
                "INSERT INTO support_staff " +
                "(hospital_id, name, staff_type, department, shift, phone, employment_type, notes, status) " +
                "VALUES (?, ?, ?, ?, ?, ?, ?, ?, 'active')"
            );

            ps.setInt(1, hospitalId);
            ps.setString(2, name);
            ps.setString(3, staffType);
            ps.setString(4, department);
            ps.setString(5, shift);
            ps.setString(6, phone);
            ps.setString(7, employmentType);
            ps.setString(8, notes);

            ps.executeUpdate();

        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            try { if (ps != null) ps.close(); } catch (Exception ignored) {}
            try { if (con != null) con.close(); } catch (Exception ignored) {}
        }

        // 🔁 Redirect back to dashboard (Support Staff section)
        response.sendRedirect("hospitalDashboard.jsp#supportStaff");
    }
}
