package com.hospital.controller;

import java.io.*;
import javax.servlet.*;
import javax.servlet.http.*;
import java.sql.*;
import com.hospital.util.DBConnection;

public class GenerateMeetingLinkServlet extends HttpServlet {
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        
        int appointmentId = Integer.parseInt(request.getParameter("appointment_id"));

        // Generate random room ID
        String roomId = "MEDICALL_" + appointmentId + "_" + System.currentTimeMillis();

        try (Connection con = DBConnection.getConnection()) {
            PreparedStatement ps = con.prepareStatement(
                "UPDATE appointments SET meeting_link=? WHERE id=?"
            );
            ps.setString(1, roomId);
            ps.setInt(2, appointmentId);
            ps.executeUpdate();

            response.sendRedirect("start-consultation.jsp?room=" + roomId);

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("doctorDashboard.jsp?error=Meeting creation failed");
        }
    }
}
