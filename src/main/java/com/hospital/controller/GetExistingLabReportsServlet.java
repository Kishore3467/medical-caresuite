package com.hospital.controller;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Blob;
import java.util.Base64;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import org.json.JSONArray;
import org.json.JSONObject;

import com.hospital.util.DBConnection;

@WebServlet("/GetExistingLabReports")
public class GetExistingLabReportsServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        String patientId = request.getParameter("patientId");

        JSONArray reports = new JSONArray();

        String sql =
            "SELECT lri.id, lri.image_name, lri.uploaded_at, lri.image_data, " +
            "lr.request_id, u.name AS uploaded_by " +
            "FROM lab_report_images lri " +
            "JOIN lab_requests lr ON lr.id = lri.lab_request_id " +
            "JOIN users u ON u.id = lri.uploaded_by " +
            "WHERE lr.patient_id = ? " +
            "ORDER BY lri.uploaded_at DESC";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, Integer.parseInt(patientId));
            ResultSet rs = ps.executeQuery();

            while (rs.next()) {
                JSONObject obj = new JSONObject();
                obj.put("id", rs.getInt("id"));
                obj.put("fileName", rs.getString("image_name"));
                obj.put("uploadedDate", rs.getTimestamp("uploaded_at").toString());
                obj.put("requestId", rs.getString("request_id"));
                obj.put("uploadedBy", rs.getString("uploaded_by"));
                obj.put("status", "completed");
                
                // Get image data as Base64
                Blob imageBlob = rs.getBlob("image_data");
                if (imageBlob != null && imageBlob.length() > 0) {
                    try {
                        byte[] imageBytes = imageBlob.getBytes(1, (int) imageBlob.length());
                        String base64Image = Base64.getEncoder().encodeToString(imageBytes);
                        obj.put("base64Image", base64Image);
                        
                        // Determine MIME type based on file name
                        String fileName = rs.getString("image_name");
                        String mimeType = getMimeTypeFromFileName(fileName);
                        obj.put("mimeType", mimeType);
                    } catch (Exception e) {
                        e.printStackTrace();
                        // If there's an error reading blob, still return other data
                        obj.put("base64Image", "");
                        obj.put("mimeType", "image/jpeg");
                    }
                } else {
                    obj.put("base64Image", "");
                    obj.put("mimeType", "image/jpeg");
                }

                reports.put(obj);
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        response.getWriter().write(reports.toString());
    }
    
    private String getMimeTypeFromFileName(String fileName) {
        if (fileName == null) return "image/jpeg";
        
        String lowerFileName = fileName.toLowerCase();
        if (lowerFileName.endsWith(".jpg") || lowerFileName.endsWith(".jpeg")) {
            return "image/jpeg";
        } else if (lowerFileName.endsWith(".png")) {
            return "image/png";
        } else if (lowerFileName.endsWith(".gif")) {
            return "image/gif";
        } else if (lowerFileName.endsWith(".bmp")) {
            return "image/bmp";
        } else if (lowerFileName.endsWith(".pdf")) {
            return "application/pdf";
        } else if (lowerFileName.endsWith(".doc")) {
            return "application/msword";
        } else if (lowerFileName.endsWith(".docx")) {
            return "application/vnd.openxmlformats-officedocument.wordprocessingml.document";
        } else if (lowerFileName.endsWith(".xls")) {
            return "application/vnd.ms-excel";
        } else if (lowerFileName.endsWith(".xlsx")) {
            return "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet";
        } else if (lowerFileName.endsWith(".txt")) {
            return "text/plain";
        }
        
        return "image/jpeg"; // default
    }
}