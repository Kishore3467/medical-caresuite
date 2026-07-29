package com.hospital.controller;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

import com.hospital.util.DBConnection;

@WebServlet("/AddLabServlet")
public class AddLabServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        String labName = request.getParameter("lab_name");
        String phone = request.getParameter("phone");

        int hospitalId = Integer.parseInt(request.getParameter("hospital_id"));

        Connection con = null;
        PreparedStatement ps = null;

        try {
            con = DBConnection.getConnection();
            con.setAutoCommit(false);

            String sql =
                "INSERT INTO laboratories (hospital_id, name, phone, status) " +
                "VALUES (?, ?, ?, 'active')";

            ps = con.prepareStatement(sql);
            ps.setInt(1, hospitalId);
            ps.setString(2, labName);
            ps.setString(3, phone);

            ps.executeUpdate();
            con.commit();

            response.sendRedirect("HospitalDashboard.jsp?msg=LabAdded");

        } catch (Exception e) {
            try { if (con != null) con.rollback(); } catch (Exception ignored) {}
            e.printStackTrace();

            response.sendRedirect("HospitalDashboard.jsp?error=LabAddFailed");

        } finally {
            try { if (ps != null) ps.close(); } catch (Exception ignored) {}
            try { if (con != null) con.close(); } catch (Exception ignored) {}
        }
    }
}
