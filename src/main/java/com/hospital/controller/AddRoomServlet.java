package com.hospital.controller;



import java.io.IOException;
import java.sql.*;
import javax.servlet.*;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import com.hospital.util.DBConnection;


@WebServlet("/AddRoomServlet")
public class AddRoomServlet extends HttpServlet {
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        int hospitalId = Integer.parseInt(request.getParameter("hospital_id"));
        String roomNumber = request.getParameter("room_number");
        String roomType = request.getParameter("room_type");
        String floor = request.getParameter("floor");
        int bedCount = Integer.parseInt(request.getParameter("bed_count"));
        double chargePerDay = Double.parseDouble(request.getParameter("charge_per_day"));
        int isActive = request.getParameter("is_active") != null ? 1 : 0;
        
        Connection con = null;
        PreparedStatement ps = null;
        
        try {
            con = DBConnection.getConnection();
            ps = con.prepareStatement(
                "INSERT INTO rooms (hospital_id, room_number, room_type, floor, " +
                "bed_count, charge_per_day, is_active) VALUES (?, ?, ?, ?, ?, ?, ?)"
            );
            
            ps.setInt(1, hospitalId);
            ps.setString(2, roomNumber);
            ps.setString(3, roomType);
            ps.setString(4, floor);
            ps.setInt(5, bedCount);
            ps.setDouble(6, chargePerDay);
            ps.setInt(7, isActive);
            
            int rows = ps.executeUpdate();
            
            if(rows > 0) {
                request.setAttribute("success", "Room added successfully!");
            } else {
                request.setAttribute("error", "Failed to add room.");
            }
            
        } catch(SQLException e) {
            if(e.getMessage().contains("uk_room_hospital")) {
                request.setAttribute("error", "Room number already exists in this hospital.");
            } else {
                request.setAttribute("error", "Database error: " + e.getMessage());
            }
        } finally {
            try { if(ps != null) ps.close(); } catch(Exception e) {}
            try { if(con != null) con.close(); } catch(Exception e) {}
        }
        
        RequestDispatcher rd = request.getRequestDispatcher("HospitalDashboard.jsp");
        rd.forward(request, response);
    }
}