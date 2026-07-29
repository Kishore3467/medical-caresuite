package com.hospital.controller;

import java.io.IOException;
import java.sql.*;
import javax.servlet.*;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import com.hospital.util.DBConnection;

@WebServlet("/SaveMeetingRoomServlet")
public class SaveMeetingRoomServlet extends HttpServlet {

    protected void doPost(HttpServletRequest req, HttpServletResponse res) throws IOException {
        res.setContentType("text/plain");

        Connection con = null;
        PreparedStatement ps = null;

        try {
            int appointmentId = Integer.parseInt(req.getParameter("appointment_id"));
            String roomId = req.getParameter("room_id");

            con = DBConnection.getConnection();

            ps = con.prepareStatement(
                "INSERT INTO video_meetings (appointment_id, room_id) VALUES (?, ?) " +
                "ON DUPLICATE KEY UPDATE room_id = VALUES(room_id)"
            );

            ps.setInt(1, appointmentId);
            ps.setString(2, roomId);

            int rows = ps.executeUpdate();

            if (rows > 0) {
                res.getWriter().write("success");
            } else {
                res.getWriter().write("error");
            }

        } catch (Exception e) {
            e.printStackTrace();
            res.getWriter().write("error");
        } finally {
            try { if (ps != null) ps.close(); } catch(Exception ignored) {}
            try { if (con != null) con.close(); } catch(Exception ignored) {}
        }
    }
}
