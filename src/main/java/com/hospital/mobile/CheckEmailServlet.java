package com.hospital.mobile;

import java.io.*;
import java.sql.*;
import java.util.*;

import javax.servlet.*;
import javax.servlet.annotation.*;
import javax.servlet.http.*;

import com.google.gson.*;
import com.hospital.util.DBConnection;

@WebServlet("/api/mobile/check-email")
public class CheckEmailServlet extends HttpServlet {
    
    private static final long serialVersionUID = 1L;
    private Gson gson = new Gson();
    
    @Override
    protected void doOptions(HttpServletRequest request, HttpServletResponse response) {
        setCorsHeaders(response);
        response.setStatus(HttpServletResponse.SC_OK);
    }
    
    private void setCorsHeaders(HttpServletResponse response) {
        response.setHeader("Access-Control-Allow-Origin", "*");
        response.setHeader("Access-Control-Allow-Methods", "POST, OPTIONS");
        response.setHeader("Access-Control-Allow-Headers", "Content-Type");
    }
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws IOException {
        
        setCorsHeaders(response);
        response.setContentType("application/json");
        
        try {
            BufferedReader reader = request.getReader();
            Map<String, String> data = gson.fromJson(reader, Map.class);
            String email = data.get("email");
            
            if (email == null || email.isEmpty()) {
                response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                response.getWriter().write(gson.toJson(Map.of(
                    "success", false,
                    "message", "Email is required"
                )));
                return;
            }
            
            try (Connection con = DBConnection.getConnection()) {
                String sql = "SELECT COUNT(*) FROM users WHERE email = ?";
                try (PreparedStatement ps = con.prepareStatement(sql)) {
                    ps.setString(1, email);
                    try (ResultSet rs = ps.executeQuery()) {
                        if (rs.next()) {
                            boolean exists = rs.getInt(1) > 0;
                            response.getWriter().write(gson.toJson(Map.of(
                                "success", true,
                                "available", !exists,
                                "message", exists ? "Email already registered" : "Email available"
                            )));
                        }
                    }
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            response.getWriter().write(gson.toJson(Map.of(
                "success", false,
                "message", "Error checking email"
            )));
        }
    }
}