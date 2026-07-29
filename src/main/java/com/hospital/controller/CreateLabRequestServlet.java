package com.hospital.controller;

import com.hospital.util.DBConnection;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;
import java.sql.*;
import java.util.UUID;

@WebServlet("/CreateLabRequestServlet")
public class CreateLabRequestServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        if (session == null || session.getAttribute("hospital_id") == null ||
            session.getAttribute("lab_id") == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        int hospitalId = Integer.parseInt(request.getParameter("hospital_id"));
        int labId = Integer.parseInt(request.getParameter("lab_id"));
        int createdBy = Integer.parseInt(request.getParameter("created_by"));

        String patientType = request.getParameter("patient_type");
        String patientIdStr = request.getParameter("patient_id");
        String walkinName = request.getParameter("walkin_name");

        String[] testIds = request.getParameterValues("test_ids[]");
        String priority = request.getParameter("priority");
        String instructions = request.getParameter("instructions");

        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            con = DBConnection.getConnection();
            con.setAutoCommit(false); // 🔴 TRANSACTION START

            Integer patientId = null;

            // ✅ WALK-IN PATIENT
            if ("walkin".equals(patientType)) {
                String insertPatient =
                    "INSERT INTO patients (name, hospital_id, created_at) VALUES (?,?,NOW())";

                ps = con.prepareStatement(insertPatient, Statement.RETURN_GENERATED_KEYS);
                ps.setString(1, walkinName);
                ps.setInt(2, hospitalId);
                ps.executeUpdate();

                rs = ps.getGeneratedKeys();
                if (rs.next()) {
                    patientId = rs.getInt(1);
                }
                rs.close();
                ps.close();

            } else {
                // ✅ EXISTING PATIENT
                patientId = Integer.parseInt(patientIdStr);
            }

            // ✅ GENERATE REQUEST ID
            String requestId = "LAB-" + UUID.randomUUID().toString().substring(0, 8).toUpperCase();

            // ✅ INSERT INTO lab_requests
            String insertRequest =
                "INSERT INTO lab_requests " +
                "(request_id, hospital_id, lab_id, patient_id, status, priority, instructions, created_by, requested_date) " +
                "VALUES (?,?,?,?, 'requested', ?, ?, ?, NOW())";

            ps = con.prepareStatement(insertRequest, Statement.RETURN_GENERATED_KEYS);
            ps.setString(1, requestId);
            ps.setInt(2, hospitalId);
            ps.setInt(3, labId);
            ps.setInt(4, patientId);
            ps.setString(5, priority);
            ps.setString(6, instructions);
            ps.setInt(7, createdBy);
            ps.executeUpdate();

            rs = ps.getGeneratedKeys();
            int labRequestId = 0;
            if (rs.next()) {
                labRequestId = rs.getInt(1);
            }
            rs.close();
            ps.close();

            // ✅ INSERT TESTS INTO lab_request_items
            String insertItem =
                "INSERT INTO lab_request_items (lab_request_id, test_id) VALUES (?,?)";

            ps = con.prepareStatement(insertItem);
            for (String testId : testIds) {
                ps.setInt(1, labRequestId);
                ps.setInt(2, Integer.parseInt(testId));
                ps.addBatch();
            }
            ps.executeBatch();

            con.commit(); // ✅ SUCCESS

            response.sendRedirect("lab_dashboard.jsp?success=Lab request created");

        } catch (Exception e) {
            try {
                if (con != null) con.rollback();
            } catch (Exception ex) {
                ex.printStackTrace();
            }
            e.printStackTrace();
            response.sendRedirect("lab_dashboard.jsp?error=Failed to create lab request");

        } finally {
            try { if (rs != null) rs.close(); } catch (Exception e) {}
            try { if (ps != null) ps.close(); } catch (Exception e) {}
            try { if (con != null) con.close(); } catch (Exception e) {}
        }
    }
}
