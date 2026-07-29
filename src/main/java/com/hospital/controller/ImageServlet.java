package com.hospital.controller;

import java.io.IOException;
import java.io.OutputStream;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import com.hospital.util.DBConnection;

@WebServlet("/ImageServlet")
public class ImageServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String idParam = request.getParameter("id");
        String source = request.getParameter("source");

        if (idParam == null || source == null) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Missing id or source");
            return;
        }

        int fileId;
        try {
            fileId = Integer.parseInt(idParam);
        } catch (NumberFormatException e) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Invalid id");
            return;
        }

        String sql;

        // 🔀 Dynamic table selection
        if ("LAB".equalsIgnoreCase(source)) {
            sql = "SELECT image_data, image_name FROM lab_report_images WHERE id = ?";
        } else if ("OFFLINE".equalsIgnoreCase(source)) {
            sql = "SELECT image_data, image_name FROM prescription_images WHERE id = ?";
        } else {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Invalid source");
            return;
        }

        System.out.println(
            "🖼️ [IMAGE SERVLET] id=" + fileId +
            ", source=" + source +
            ", table=" + (source.equalsIgnoreCase("LAB") ? "lab_report_images" : "prescription_images")
        );

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, fileId);
            ResultSet rs = ps.executeQuery();

            if (!rs.next()) {
                response.sendError(HttpServletResponse.SC_NOT_FOUND, "File not found");
                return;
            }

            byte[] fileBytes = rs.getBytes("image_data");
            String fileName = rs.getString("image_name");

            // 🔍 MIME type detection
            String contentType = getServletContext().getMimeType(fileName);
            if (contentType == null) {
                contentType = "application/octet-stream";
            }

            // 🧠 Response headers
            response.setContentType(contentType);
            response.setContentLength(fileBytes.length);
            response.setHeader("Cache-Control", "no-store, no-cache, must-revalidate");
            response.setHeader("Pragma", "no-cache");
            response.setHeader(
                "Content-Disposition",
                "inline; filename=\"" + fileName + "\""
            );

            OutputStream out = response.getOutputStream();
            out.write(fileBytes);
            out.flush();

            // 🔍 Debug file size
            System.out.println(
                "✅ [SERVED] " + fileName +
                " (" + fileBytes.length + " bytes)"
            );

        } catch (Exception e) {
            e.printStackTrace();
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
        }
    }
}
