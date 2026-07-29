package com.hospital.controller;

import java.io.IOException;
import java.sql.*;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet("/CheckLiveMeetingServlet")
public class CheckLiveMeetingServlet extends HttpServlet {

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        System.out.println("\n========== DEBUG START ==========");

        // Debug 1
        System.out.println("DEBUG: CheckLiveMeetingServlet called");

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user_id") == null) {
            System.out.println("DEBUG: User not logged in!");
            response.getWriter().write("{\"status\":\"not_logged_in\"}");
            return;
        }

        int userId = (int) session.getAttribute("user_id");

        // Debug 2
        System.out.println("DEBUG: user_id = " + userId);

        response.setContentType("application/json");

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            Connection con = DriverManager.getConnection(
                "jdbc:mysql://findmyflat-db-poc.mysql.database.azure.com:3306/mediconnect" +
                "?useSSL=true&requireSSL=true&verifyServerCertificate=false&allowPublicKeyRetrieval=true",
                "fmfadmin",
                "@Azure#2025Db!"
            );

            System.out.println("DEBUG: DB Connection Successful");

            String sql = 
            	    "SELECT vm.appointment_id, vm.room_id, vm.created_at " +
            	    "FROM video_meetings vm " +
            	    "JOIN appointments a ON vm.appointment_id = a.id " +
            	    "JOIN patients p ON a.patient_id = p.id " +
            	    "WHERE p.user_id = ? " +
            	    "AND (vm.status IS NULL OR vm.status = 'live') " +
            	    "AND TIMESTAMPDIFF( " +
            	    "    MINUTE, " +
            	    "    vm.created_at, " +
            	    "    UTC_TIMESTAMP() " +
            	    ") BETWEEN 0 AND 10 " +
            	    "ORDER BY vm.created_at DESC " +
            	    "LIMIT 1";







            System.out.println("DEBUG: SQL Query Prepared");
            System.out.println("DEBUG: Running SQL for user_id = " + userId);

            PreparedStatement ps = con.prepareStatement(sql);
            ps.setInt(1, userId);

            ResultSet rs = ps.executeQuery();

            if (rs.next()) {
                int appointmentId = rs.getInt("appointment_id");
                String room = rs.getString("room_id");

                System.out.println("DEBUG: LIVE MEETING FOUND!");
                System.out.println("DEBUG: appointment_id = " + appointmentId);
                System.out.println("DEBUG: room_id = " + room);

                if (room == null || room.trim().isEmpty()) {
                    response.getWriter().write("{\"status\":\"waiting_for_doctor\"}");
                    return;
                }

                response.getWriter().write(
                    "{\"status\":\"live\",\"room\":\"" + room + "\",\"appointment_id\":" + appointmentId + "}"
                );
            }


            con.close();
            System.out.println("DEBUG: Connection Closed");
            System.out.println("========== DEBUG END ==========\n");

        } catch (Exception e) {
            System.out.println("DEBUG: ERROR OCCURRED:");
            e.printStackTrace();
            response.getWriter().write("{\"status\":\"error\"}");
        }
    }
}
