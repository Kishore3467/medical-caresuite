package com.hospital.controller;

import java.io.IOException;
import java.sql.*;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

import com.hospital.util.DBConnection;

@WebServlet("/SubmitSelectedReportsServlet")
public class SubmitSelectedReportsServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String appointmentIdStr = request.getParameter("appointmentId");
        System.out.println("Get:"+appointmentIdStr);
        String[] selectedReportIds = request.getParameterValues("selectedReportIds");
        System.out.println(selectedReportIds[0]);

        if (appointmentIdStr == null || selectedReportIds == null || selectedReportIds.length == 0) {
            response.sendRedirect("PatientDashboard.jsp?error=missing_data");
            return;
        }

        int appointmentId = Integer.parseInt(appointmentIdStr);

        String insertSql =
            "INSERT INTO appointment_lab_reports (appointment_id, lab_report_id) VALUES (?, ?)";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(insertSql)) {

            for (String reportIdStr : selectedReportIds) {
                ps.setInt(1, appointmentId);
                ps.setInt(2, Integer.parseInt(reportIdStr));
                ps.addBatch();
            }

            ps.executeBatch();

            response.sendRedirect(
                "PatientDashboard.jsp?appointmentId=" + appointmentId + "&status=existing_attached"
            );

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(
                "PatientDashboard.jsp?appointmentId=" + appointmentId + "&error=server_error"
            );
        }
    }
}
