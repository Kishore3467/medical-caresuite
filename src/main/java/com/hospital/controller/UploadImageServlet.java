package com.hospital.controller;

import java.io.*;
import javax.servlet.*;
import javax.servlet.annotation.*;
import javax.servlet.http.*;

import com.hospital.util.DBConnection;

import java.sql.*;

@WebServlet("/UploadImageServlet")
@MultipartConfig(
    maxFileSize = 10 * 1024 * 1024,
    maxRequestSize = 50 * 1024 * 1024
)
public class UploadImageServlet extends HttpServlet {

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String appointmentIdStr = request.getParameter("appointmentId");

        if (appointmentIdStr == null || appointmentIdStr.isEmpty()) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Appointment ID missing");
            return;
        }

        int appointmentId = Integer.parseInt(appointmentIdStr);

        try (Connection conn = DBConnection.getConnection()) {

            String sql = "INSERT INTO prescription_images (appointment_id, image_data, image_name) VALUES (?, ?, ?)";
            PreparedStatement ps = conn.prepareStatement(sql);

            for (Part part : request.getParts()) {

                if (!"reportFiles".equals(part.getName()) || part.getSize() == 0)
                    continue;

                ps.setInt(1, appointmentId);
                ps.setBlob(2, part.getInputStream());
                ps.setString(3, part.getSubmittedFileName());
                ps.executeUpdate();
            }

            ps.close();

            response.sendRedirect("PatientDashboard.jsp?upload=success");

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("PatientDashboard.jsp?upload=error");
        }
    }
}
