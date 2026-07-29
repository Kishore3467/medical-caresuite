package com.hospital.controller;

import java.io.IOException;
import java.sql.*;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

import com.hospital.util.DBConnection;

@WebServlet("/AddLabAssistantServlet")
public class AddLabAssistantServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        String name = request.getParameter("name");
        String email = request.getParameter("email");
        String phone = request.getParameter("phone");
        String designation = request.getParameter("designation"); // LAB_ASSISTANT

        int hospitalId = Integer.parseInt(request.getParameter("hospital_id"));
        int labId = Integer.parseInt(request.getParameter("lab_id"));

        String defaultPassword = "temp123";

        Connection con = null;
        PreparedStatement psUser = null;
        PreparedStatement psStaff = null;
        ResultSet rs = null;

        try {
            con = DBConnection.getConnection();
            con.setAutoCommit(false);

            // 1️⃣ Create user account
            String userSql =
                "INSERT INTO users (name, email, password, role, status, registration_type) " +
                "VALUES (?, ?, ?, 'laboratory', 'active', 'offline')";

            psUser = con.prepareStatement(userSql, Statement.RETURN_GENERATED_KEYS);
            psUser.setString(1, name);
            psUser.setString(2, email);
            psUser.setString(3, defaultPassword);
            psUser.executeUpdate();

            rs = psUser.getGeneratedKeys();
            if (!rs.next()) throw new SQLException("User ID not generated");
            int userId = rs.getInt(1);
            rs.close();

            // 2️⃣ Insert into lab_staff
            String staffSql =
                "INSERT INTO lab_staff " +
                "(name, email, phone, designation, hospital_id, lab_id, user_id, status) " +
                "VALUES (?, ?, ?, ?, ?, ?, ?, 'active')";

            psStaff = con.prepareStatement(staffSql);
            psStaff.setString(1, name);
            psStaff.setString(2, email);
            psStaff.setString(3, phone);
            psStaff.setString(4, designation);
            psStaff.setInt(5, hospitalId);
            psStaff.setInt(6, labId);
            psStaff.setInt(7, userId);

            psStaff.executeUpdate();

            con.commit();

            response.sendRedirect("HospitalDashboard.jsp?msg=LabAssistantAdded");

        } catch (Exception e) {
            try { if (con != null) con.rollback(); } catch (Exception ignored) {}
            e.printStackTrace();

            response.sendRedirect("HospitalDashboard.jsp?error=LabAssistantAddFailed");

        } finally {
            try { if (rs != null) rs.close(); } catch (Exception ignored) {}
            try { if (psUser != null) psUser.close(); } catch (Exception ignored) {}
            try { if (psStaff != null) psStaff.close(); } catch (Exception ignored) {}
            try { if (con != null) con.close(); } catch (Exception ignored) {}
        }
    }
}
