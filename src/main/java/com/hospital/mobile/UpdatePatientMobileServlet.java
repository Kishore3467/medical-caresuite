package com.hospital.mobile;

import java.io.BufferedReader;
import java.io.IOException;
import java.io.PrintWriter;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import com.google.gson.JsonObject;
import com.google.gson.JsonParser;

@WebServlet("/api/mobile/patient/update-profile")
public class UpdatePatientMobileServlet extends HttpServlet {
    
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        response.setContentType("application/json");
        PrintWriter out = response.getWriter();
        JsonObject jsonResponse = new JsonObject();
        
        try {
            // Read JSON from request
            BufferedReader reader = request.getReader();
            StringBuilder sb = new StringBuilder();
            String line;
            while ((line = reader.readLine()) != null) {
                sb.append(line);
            }
            
            JsonObject jsonRequest = JsonParser.parseString(sb.toString()).getAsJsonObject();
            
            int id = jsonRequest.get("id").getAsInt();
            int userId = jsonRequest.get("user_id").getAsInt();
            String name = jsonRequest.get("name").getAsString();
            String email = jsonRequest.get("email").getAsString();
            String contact = jsonRequest.get("contact").getAsString();
            int age = jsonRequest.get("age").getAsInt();
            String bloodGroup = jsonRequest.get("blood_group").getAsString();
            String gender = jsonRequest.get("gender").getAsString();
            
            // Database update
            Connection con = null;
            PreparedStatement ps = null;
            
            try {
                Class.forName("com.mysql.cj.jdbc.Driver");
                con = DriverManager.getConnection(
                    "jdbc:mysql://findmyflat-db-poc.mysql.database.azure.com:3306/mediconnect" +
                    "?useSSL=true&requireSSL=true&verifyServerCertificate=false&allowPublicKeyRetrieval=true",
                    "fmfadmin",
                    "@Azure#2025Db!"
                );
                
                String updateQuery = "UPDATE patients SET name=?, contact=?, age=?, blood_group=?, gender=? WHERE id=? AND user_id=?";
                ps = con.prepareStatement(updateQuery);
                ps.setString(1, name);
                ps.setString(2, contact);
                ps.setInt(3, age);
                ps.setString(4, bloodGroup);
                ps.setString(5, gender);
                ps.setInt(6, id);
                ps.setInt(7, userId);
                
                int rowsUpdated = ps.executeUpdate();
                
                if (rowsUpdated > 0) {
                    jsonResponse.addProperty("success", true);
                    jsonResponse.addProperty("message", "Profile updated successfully");
                } else {
                    jsonResponse.addProperty("success", false);
                    jsonResponse.addProperty("message", "Failed to update profile");
                }
                
            } catch (Exception e) {
                e.printStackTrace();
                jsonResponse.addProperty("success", false);
                jsonResponse.addProperty("message", "Database error: " + e.getMessage());
            } finally {
                if (ps != null) try { ps.close(); } catch (SQLException e) {}
                if (con != null) try { con.close(); } catch (SQLException e) {}
            }
            
        } catch (Exception e) {
            e.printStackTrace();
            jsonResponse.addProperty("success", false);
            jsonResponse.addProperty("message", "Server error: " + e.getMessage());
        }
        
        out.print(jsonResponse.toString());
        out.flush();
    }
    
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        response.setContentType("application/json");
        PrintWriter out = response.getWriter();
        JsonObject jsonResponse = new JsonObject();
        
        try {
            int userId = Integer.parseInt(request.getParameter("userId"));
            
            Connection con = null;
            PreparedStatement ps = null;
            ResultSet rs = null;
            
            try {
                Class.forName("com.mysql.cj.jdbc.Driver");
                con = DriverManager.getConnection(
                    "jdbc:mysql://findmyflat-db-poc.mysql.database.azure.com:3306/mediconnect" +
                    "?useSSL=true&requireSSL=true&verifyServerCertificate=false&allowPublicKeyRetrieval=true",
                    "fmfadmin",
                    "@Azure#2025Db!"
                );
                
                String query = "SELECT * FROM patients WHERE user_id = ?";
                ps = con.prepareStatement(query);
                ps.setInt(1, userId);
                
                rs = ps.executeQuery();
                
                if (rs.next()) {
                    JsonObject patientJson = new JsonObject();
                    patientJson.addProperty("id", rs.getInt("id"));
                    patientJson.addProperty("user_id", rs.getInt("user_id"));
                    patientJson.addProperty("name", rs.getString("name"));
                    patientJson.addProperty("email", rs.getString("email"));
                    patientJson.addProperty("contact", rs.getString("contact"));
                    patientJson.addProperty("blood_group", rs.getString("blood_group"));
                    patientJson.addProperty("gender", rs.getString("gender"));
                    patientJson.addProperty("age", rs.getInt("age"));
                    
                    jsonResponse.addProperty("success", true);
                    jsonResponse.add("patient", patientJson);
                } else {
                    jsonResponse.addProperty("success", false);
                    jsonResponse.addProperty("message", "Patient not found");
                }
                
            } catch (Exception e) {
                e.printStackTrace();
                jsonResponse.addProperty("success", false);
                jsonResponse.addProperty("message", "Database error: " + e.getMessage());
            } finally {
                if (rs != null) try { rs.close(); } catch (SQLException e) {}
                if (ps != null) try { ps.close(); } catch (SQLException e) {}
                if (con != null) try { con.close(); } catch (SQLException e) {}
            }
            
        } catch (Exception e) {
            e.printStackTrace();
            jsonResponse.addProperty("success", false);
            jsonResponse.addProperty("message", "Server error: " + e.getMessage());
        }
        
        out.print(jsonResponse.toString());
        out.flush();
    }
}