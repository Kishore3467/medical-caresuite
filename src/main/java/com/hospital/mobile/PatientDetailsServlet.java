package com.hospital.mobile;

import java.io.*;
import java.sql.*;
import java.util.*;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import com.google.gson.Gson;

@WebServlet("/api/mobile/patient/details")
public class PatientDetailsServlet extends HttpServlet {
    
    private static final long serialVersionUID = 1L;
    private static final String DB_URL = "jdbc:mysql://findmyflat-db-poc.mysql.database.azure.com:3306/mediconnect?useSSL=true&requireSSL=true&verifyServerCertificate=false&allowPublicKeyRetrieval=true";
    private static final String DB_USER = "fmfadmin";
    private static final String DB_PASSWORD = "@Azure#2025Db!";
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        
        String userIdParam = request.getParameter("userId");
        
        if (userIdParam == null || userIdParam.trim().isEmpty()) {
            sendErrorResponse(response, "User ID is required");
            return;
        }
        
        int userId = Integer.parseInt(userIdParam);
        
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            conn = DriverManager.getConnection(DB_URL, DB_USER, DB_PASSWORD);
            
            // Query to get patient details using user_id
            String sql = "SELECT p.id as patient_id, p.name, p.age, p.gender, p.contact, p.blood_group, u.email " +
                        "FROM patients p " +
                        "JOIN users u ON p.user_id = u.id " +
                        "WHERE p.user_id = ?";
            ps = conn.prepareStatement(sql);
            ps.setInt(1, userId);
            rs = ps.executeQuery();
            
            Map<String, Object> responseMap = new HashMap<>();
            
            if (rs.next()) {
                responseMap.put("success", true);
                responseMap.put("patientId", rs.getInt("patient_id"));
                responseMap.put("patientName", rs.getString("name"));
                responseMap.put("patientAge", rs.getInt("age"));
                responseMap.put("patientGender", rs.getString("gender"));
                responseMap.put("patientContact", rs.getString("contact"));
                responseMap.put("patientBloodGroup", rs.getString("blood_group"));
                responseMap.put("patientEmail", rs.getString("email"));
            } else {
                responseMap.put("success", false);
                responseMap.put("message", "Patient not found for user ID: " + userId);
            }
            
            Gson gson = new Gson();
            response.getWriter().write(gson.toJson(responseMap));
            
        } catch (Exception e) {
            e.printStackTrace();
            sendErrorResponse(response, "Error loading patient details: " + e.getMessage());
        } finally {
            try { if (rs != null) rs.close(); } catch (Exception e) {}
            try { if (ps != null) ps.close(); } catch (Exception e) {}
            try { if (conn != null) conn.close(); } catch (Exception e) {}
        }
    }
    
    private void sendErrorResponse(HttpServletResponse response, String message) throws IOException {
        response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
        Map<String, Object> errorMap = new HashMap<>();
        errorMap.put("success", false);
        errorMap.put("message", message);
        Gson gson = new Gson();
        response.getWriter().write(gson.toJson(errorMap));
    }
}