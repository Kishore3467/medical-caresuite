package com.hospital.controller;

import java.io.*;
import javax.servlet.*;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.sql.*;

@WebServlet("/AddPrescriptionServlet")
public class AddPrescriptionServlet extends HttpServlet {
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        response.setContentType("text/html;charset=UTF-8");
        PrintWriter out = response.getWriter();

        int appointmentId = Integer.parseInt(request.getParameter("appointment_id"));
        int doctorId = Integer.parseInt(request.getParameter("doctor_id"));
        int patientId = Integer.parseInt(request.getParameter("patient_id"));
        int hospitalId = Integer.parseInt(request.getParameter("hospital_id"));
        String prescriptionText = request.getParameter("prescription");

        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
          con = DriverManager.getConnection(
            	    "jdbc:mysql://findmyflat-db-poc.mysql.database.azure.com:3306/mediconnect" +
            	    "?useSSL=true&requireSSL=true&verifyServerCertificate=false&allowPublicKeyRetrieval=true",
            	    "fmfadmin",
            	    "@Azure#2025Db!"
            	);


            // ✅ Step 1: Check if prescription already exists for this appointment
            String checkSql = "SELECT id FROM prescriptions WHERE appointment_id = ?";
            ps = con.prepareStatement(checkSql);
            ps.setInt(1, appointmentId);
            rs = ps.executeQuery();

            if (rs.next()) {
                // ✅ Step 2: Update existing prescription
                String updateSql = "UPDATE prescriptions " +
                                   "SET prescription = ?, doctor_id = ?, patient_id = ?, hospital_id = ? " +
                                   "WHERE appointment_id = ?";
                ps = con.prepareStatement(updateSql);
                ps.setString(1, prescriptionText);
                ps.setInt(2, doctorId);
                ps.setInt(3, patientId);
                ps.setInt(4, hospitalId);
                ps.setInt(5, appointmentId);

                int updated = ps.executeUpdate();

                if (updated > 0) {
                    // ✅ Step 3: Update appointment status → completed
                    String statusSql = "UPDATE appointments SET status = 'completed' WHERE id = ?";
                    ps = con.prepareStatement(statusSql);
                    ps.setInt(1, appointmentId);
                    ps.executeUpdate();

                    response.sendRedirect("doctorDashboard.jsp?msg=Prescription updated and appointment marked as completed");
                } else {
                    response.sendRedirect("doctorDashboard.jsp?error=Failed to update prescription");
                }

            } else {
                // 🚫 Step 4: Insert new prescription (if not found)
                String insertSql = "INSERT INTO prescriptions (appointment_id, doctor_id, patient_id, hospital_id, prescription) VALUES (?, ?, ?, ?, ?)";
                ps = con.prepareStatement(insertSql);
                ps.setInt(1, appointmentId);
                ps.setInt(2, doctorId);
                ps.setInt(3, patientId);
                ps.setInt(4, hospitalId);
                ps.setString(5, prescriptionText);

                int inserted = ps.executeUpdate();
                if (inserted > 0) {
                    // ✅ Also mark appointment completed
                    String statusSql = "UPDATE appointments SET status = 'completed' WHERE id = ?";
                    ps = con.prepareStatement(statusSql);
                    ps.setInt(1, appointmentId);
                    ps.executeUpdate();

                    response.sendRedirect("doctorDashboard.jsp?msg=Prescription added and appointment marked as completed");
                } else {
                    response.sendRedirect("doctorDashboard.jsp?error=Failed to add prescription");
                }
            }

        } catch (Exception e) {
            e.printStackTrace(out);
        } finally {
            try { if (rs != null) rs.close(); } catch (Exception ignored) {}
            try { if (ps != null) ps.close(); } catch (Exception ignored) {}
            try { if (con != null) con.close(); } catch (Exception ignored) {}
        }
    }
}
