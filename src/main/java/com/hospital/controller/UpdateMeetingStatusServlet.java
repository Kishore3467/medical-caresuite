package com.hospital.controller;

import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;
import java.sql.*;

@WebServlet("/UpdateMeetingStatusServlet")
public class UpdateMeetingStatusServlet extends HttpServlet {

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        String roomId = request.getParameter("room_id");
        String newStatus = "user_rejected";  // always rejected by user

        response.setContentType("application/json");

        if (roomId == null) {
            response.getWriter().write("{\"status\":\"error\",\"message\":\"Missing room ID\"}");
            return;
        }

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            Connection con = DriverManager.getConnection(
                "jdbc:mysql://findmyflat-db-poc.mysql.database.azure.com:3306/mediconnect" +
                "?useSSL=true&requireSSL=true&verifyServerCertificate=false&allowPublicKeyRetrieval=true",
                "fmfadmin",
                "@Azure#2025Db!"
            );

            String sql = "UPDATE video_meetings SET status = ? WHERE room_id = ?";
            PreparedStatement ps = con.prepareStatement(sql);
            ps.setString(1, newStatus);
            ps.setString(2, roomId);

            int updated = ps.executeUpdate();

            if (updated > 0) {
                response.getWriter().write("{\"status\":\"success\"}");
            } else {
                response.getWriter().write("{\"status\":\"not_found\"}");
            }

            con.close();

        } catch (Exception e) {
            e.printStackTrace();
            response.getWriter().write("{\"status\":\"error\"}");
        }
    }
}
