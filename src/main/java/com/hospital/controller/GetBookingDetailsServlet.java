package com.hospital.controller;

import com.hospital.util.DBConnection;
import org.json.JSONObject;
import javax.servlet.*;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.*;
import java.sql.*;
import java.text.SimpleDateFormat;

@WebServlet("/GetBookingDetailsServlet")
public class GetBookingDetailsServlet extends HttpServlet {
    
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        response.setContentType("application/json");
        PrintWriter out = response.getWriter();
        JSONObject jsonResponse = new JSONObject();
        
        String allocationId = request.getParameter("id");
        
        if (allocationId == null || allocationId.isEmpty()) {
            jsonResponse.put("success", false);
            jsonResponse.put("message", "Allocation ID is required");
            out.print(jsonResponse.toString());
            return;
        }
        
        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        
        try {
            con = DBConnection.getConnection();
            
            String query =
            	    "SELECT ra.allocation_id, ra.assigned_at, ra.status, " +
            	    "ra.bed_number, r.room_id, r.room_number, r.room_type, " +
            	    "r.floor, r.charge_per_day, r.is_active, " +
            	    "p.id AS patient_id, p.name AS patient_name, p.age, " +
            	    "p.gender, p.contact, p.email, " +
            	    "u.name AS handled_by_name " +
            	    "FROM room_allocation ra " +
            	    "JOIN rooms r ON ra.room_id = r.room_id " +
            	    "JOIN patients p ON ra.patient_id = p.id " +
            	    "LEFT JOIN users u ON ra.handled_by = u.id " +
            	    "WHERE ra.allocation_id = ? " +
            	    "AND ra.vacated_at IS NULL";

            
            ps = con.prepareStatement(query);
            ps.setInt(1, Integer.parseInt(allocationId));
            rs = ps.executeQuery();
            
            if (rs.next()) {
                SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd'T'HH:mm");
                String assignedAt = sdf.format(rs.getTimestamp("assigned_at"));
                
                jsonResponse.put("success", true);
                jsonResponse.put("allocation_id", rs.getInt("allocation_id"));
                jsonResponse.put("assigned_at", assignedAt);
                jsonResponse.put("status", rs.getString("status"));
                jsonResponse.put("bed_number", rs.getInt("bed_number"));
                jsonResponse.put("room_id", rs.getInt("room_id"));
                jsonResponse.put("room_number", rs.getString("room_number"));
                jsonResponse.put("room_type", rs.getString("room_type"));
                jsonResponse.put("floor", rs.getString("floor"));
                jsonResponse.put("charge_per_day", rs.getDouble("charge_per_day"));
                jsonResponse.put("patient_id", rs.getInt("patient_id"));
                jsonResponse.put("patient_name", rs.getString("patient_name"));
                jsonResponse.put("age", rs.getInt("age"));
                jsonResponse.put("gender", rs.getString("gender"));
                jsonResponse.put("contact", rs.getString("contact"));
                jsonResponse.put("email", rs.getString("email"));
                jsonResponse.put("handled_by", rs.getString("handled_by_name"));
            } else {
                jsonResponse.put("success", false);
                jsonResponse.put("message", "Booking not found or already checked out");
            }
            
            out.print(jsonResponse.toString());
            
        } catch (Exception e) {
            e.printStackTrace();
            jsonResponse.put("success", false);
            jsonResponse.put("message", "Error: " + e.getMessage());
            out.print(jsonResponse.toString());
        } finally {
            try {
                if (rs != null) rs.close();
                if (ps != null) ps.close();
                if (con != null) con.close();
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
    }
}