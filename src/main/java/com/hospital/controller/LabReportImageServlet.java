package com.hospital.controller;

import java.io.*;
import java.sql.*;
import javax.servlet.*;
import javax.servlet.http.*;
import javax.servlet.annotation.WebServlet;

@WebServlet("/LabReportImageServlet")  // Make sure this matches exactly
public class LabReportImageServlet extends HttpServlet {
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        // Add debug logging
        System.out.println("=== LabReportImageServlet CALLED ===");
        System.out.println("Query String: " + request.getQueryString());
        
        String action = request.getParameter("action");
        String imageId = request.getParameter("id");
        
        System.out.println("Action: " + action);
        System.out.println("Image ID: " + imageId);
        
        if (action == null || imageId == null) {
            System.out.println("Missing parameters!");
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Missing parameters");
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
            
            // First, check if the image exists
            PreparedStatement checkPs = con.prepareStatement(
                "SELECT COUNT(*) FROM lab_report_images WHERE id = ?"
            );
            checkPs.setInt(1, Integer.parseInt(imageId));
            ResultSet checkRs = checkPs.executeQuery();
            checkRs.next();
            int count = checkRs.getInt(1);
            checkRs.close();
            checkPs.close();
            
            System.out.println("Image found in database: " + (count > 0));
            
            if (count == 0) {
                response.sendError(HttpServletResponse.SC_NOT_FOUND, "Image not found with ID: " + imageId);
                return;
            }
            
            // Get image data
            PreparedStatement ps = con.prepareStatement(
                "SELECT image_data, image_name FROM lab_report_images WHERE id = ?"
            );
            ps.setInt(1, Integer.parseInt(imageId));
            ResultSet rs = ps.executeQuery();
            
            if (rs.next()) {
                byte[] imageData = rs.getBytes("image_data");
                String imageName = rs.getString("image_name");
                
                System.out.println("Image Name: " + imageName);
                System.out.println("Image Size: " + (imageData != null ? imageData.length : 0) + " bytes");
                
                if (imageData == null || imageData.length == 0) {
                    response.sendError(HttpServletResponse.SC_NOT_FOUND, "Image data is empty");
                    return;
                }
                
                // Determine mime type from file extension
                String mimeType = "image/jpeg"; // default
                if (imageName != null) {
                    String lowerName = imageName.toLowerCase();
                    if (lowerName.endsWith(".png")) {
                        mimeType = "image/png";
                    } else if (lowerName.endsWith(".jpg") || lowerName.endsWith(".jpeg")) {
                        mimeType = "image/jpeg";
                    } else if (lowerName.endsWith(".gif")) {
                        mimeType = "image/gif";
                    } else if (lowerName.endsWith(".pdf")) {
                        mimeType = "application/pdf";
                    }
                }
                
                response.setContentType(mimeType);
                response.setContentLength(imageData.length);
                
                if ("view".equals(action)) {
                    response.setHeader("Content-Disposition", "inline; filename=\"" + imageName + "\"");
                } else if ("download".equals(action)) {
                    response.setHeader("Content-Disposition", "attachment; filename=\"" + imageName + "\"");
                }
                
                OutputStream out = response.getOutputStream();
                out.write(imageData);
                out.flush();
                out.close();
                System.out.println("Image sent successfully");
            } else {
                response.sendError(HttpServletResponse.SC_NOT_FOUND, "Image not found");
            }
            
            rs.close();
            ps.close();
            con.close();
            
        } catch (Exception e) {
            e.printStackTrace();
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR, "Error processing image: " + e.getMessage());
        }
    }
}