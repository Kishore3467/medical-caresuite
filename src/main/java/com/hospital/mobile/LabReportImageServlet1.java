package com.hospital.mobile;

import java.io.*;
import java.sql.*;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

@WebServlet("/api/mobile/patient/lab-report-image")
public class LabReportImageServlet1 extends HttpServlet {
    
    private static final long serialVersionUID = 1L;
    
    private static final String DB_URL = "jdbc:mysql://findmyflat-db-poc.mysql.database.azure.com:3306/mediconnect?useSSL=true&requireSSL=true&verifyServerCertificate=false&allowPublicKeyRetrieval=true";
    private static final String DB_USER = "fmfadmin";
    private static final String DB_PASSWORD = "@Azure#2025Db!";
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        String action = request.getParameter("action");
        String imageIdParam = request.getParameter("id");
        
        if (imageIdParam == null || imageIdParam.trim().isEmpty()) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Image ID is required");
            return;
        }
        
        int imageId = Integer.parseInt(imageIdParam);
        
        if ("view".equals(action)) {
            viewImage(imageId, response);
        } else if ("download".equals(action)) {
            downloadImage(imageId, response);
        } else {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Invalid action");
        }
    }
    
    private void viewImage(int imageId, HttpServletResponse response) throws IOException {
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            conn = DriverManager.getConnection(DB_URL, DB_USER, DB_PASSWORD);
            
            String sql = "SELECT image_name, image_data FROM lab_report_images WHERE id = ?";
            ps = conn.prepareStatement(sql);
            ps.setInt(1, imageId);
            rs = ps.executeQuery();
            
            if (rs.next()) {
                String imageName = rs.getString("image_name");
                Blob imageBlob = rs.getBlob("image_data");
                
                if (imageBlob != null) {
                    
                    response.setHeader("Content-Disposition", "inline; filename=\"" + imageName + "\"");
                    
                    InputStream inputStream = imageBlob.getBinaryStream();
                    OutputStream outputStream = response.getOutputStream();
                    
                    byte[] buffer = new byte[4096];
                    int bytesRead;
                    while ((bytesRead = inputStream.read(buffer)) != -1) {
                        outputStream.write(buffer, 0, bytesRead);
                    }
                    
                    inputStream.close();
                    outputStream.flush();
                } else {
                    response.sendError(HttpServletResponse.SC_NOT_FOUND, "Image data not found");
                }
            } else {
                response.sendError(HttpServletResponse.SC_NOT_FOUND, "Image not found");
            }
            
        } catch (Exception e) {
            e.printStackTrace();
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR, "Error loading image: " + e.getMessage());
        } finally {
            try { if (rs != null) rs.close(); } catch (Exception e) {}
            try { if (ps != null) ps.close(); } catch (Exception e) {}
            try { if (conn != null) conn.close(); } catch (Exception e) {}
        }
    }
    
    private void downloadImage(int imageId, HttpServletResponse response) throws IOException {
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            conn = DriverManager.getConnection(DB_URL, DB_USER, DB_PASSWORD);
            
            String sql = "SELECT image_name, image_data, image_type FROM lab_report_images WHERE id = ?";
            ps = conn.prepareStatement(sql);
            ps.setInt(1, imageId);
            rs = ps.executeQuery();
            
            if (rs.next()) {
                String imageName = rs.getString("image_name");
                Blob imageBlob = rs.getBlob("image_data");
                String imageType = rs.getString("image_type");
                
                if (imageBlob != null) {
                    response.setContentType(imageType != null ? imageType : "application/octet-stream");
                    response.setHeader("Content-Disposition", "attachment; filename=\"" + imageName + "\"");
                    
                    InputStream inputStream = imageBlob.getBinaryStream();
                    OutputStream outputStream = response.getOutputStream();
                    
                    byte[] buffer = new byte[4096];
                    int bytesRead;
                    while ((bytesRead = inputStream.read(buffer)) != -1) {
                        outputStream.write(buffer, 0, bytesRead);
                    }
                    
                    inputStream.close();
                    outputStream.flush();
                } else {
                    response.sendError(HttpServletResponse.SC_NOT_FOUND, "Image data not found");
                }
            } else {
                response.sendError(HttpServletResponse.SC_NOT_FOUND, "Image not found");
            }
            
        } catch (Exception e) {
            e.printStackTrace();
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR, "Error downloading image: " + e.getMessage());
        } finally {
            try { if (rs != null) rs.close(); } catch (Exception e) {}
            try { if (ps != null) ps.close(); } catch (Exception e) {}
            try { if (conn != null) conn.close(); } catch (Exception e) {}
        }
    }
}