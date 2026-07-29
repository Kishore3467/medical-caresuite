package com.hospital.controller;

import java.io.*;
import java.sql.*;
import javax.servlet.*;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

import com.hospital.util.DBConnection;

@WebServlet("/GetMeetingRoomServlet")
public class GetMeetingRoomServlet extends HttpServlet {

    protected void doGet(HttpServletRequest req, HttpServletResponse res) throws IOException {
        res.setContentType("application/json");
        PrintWriter out = res.getWriter();

        try {
            int appointmentId = Integer.parseInt(req.getParameter("appointment_id"));

            try (Connection con = DBConnection.getConnection()) {

                PreparedStatement ps = con.prepareStatement(
                    "SELECT room_id FROM video_meetings WHERE appointment_id=?"
                );
                ps.setInt(1, appointmentId);

                ResultSet rs = ps.executeQuery();

                if (rs.next()) {

                    String roomId = rs.getString("room_id");
                    roomId = roomId == null ? "" : roomId.replace("\"", "\\\"");

                    out.write("{\"status\":\"success\", \"room_id\":\"" + roomId + "\"}");
                } else {
                    out.write("{\"status\":\"not_found\"}");
                }

            } catch (Exception e) {
                e.printStackTrace();
                out.write("{\"status\":\"error\"}");
            }

        } catch (Exception e) {
            out.write("{\"status\":\"invalid_request\"}");
        }
    }
}
