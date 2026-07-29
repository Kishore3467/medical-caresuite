package com.hospital.controller;

import java.io.IOException;
import java.sql.Blob;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.Base64;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import org.json.JSONObject;

import com.hospital.util.DBConnection;

@WebServlet("/GetLabReportById")
public class GetLabReportByIdServlet extends HttpServlet {

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        int reportId = Integer.parseInt(request.getParameter("reportId"));

        JSONObject obj = new JSONObject();

        String sql = "SELECT image_name, image_data FROM lab_report_images WHERE id = ?";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, reportId);
            ResultSet rs = ps.executeQuery();

            if (rs.next()) {
                String fileName = rs.getString("image_name");
                Blob blob = rs.getBlob("image_data");

                byte[] bytes = blob.getBytes(1, (int) blob.length());
                String base64 = Base64.getEncoder().encodeToString(bytes);

                obj.put("id", reportId);
                obj.put("fileName", fileName);
                obj.put("base64Image", base64);
                obj.put("mimeType", getMimeType(fileName));
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        response.setContentType("application/json");
        response.getWriter().write(obj.toString());
    }

    private String getMimeType(String name) {
        name = name.toLowerCase();
        if (name.endsWith(".pdf")) return "application/pdf";
        if (name.endsWith(".png")) return "image/png";
        if (name.endsWith(".jpg") || name.endsWith(".jpeg")) return "image/jpeg";
        return "application/octet-stream";
    }
}
