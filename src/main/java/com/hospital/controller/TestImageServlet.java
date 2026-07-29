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

@WebServlet("/test")
public class TestImageServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String idParam = request.getParameter("id");
        if (idParam == null) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Missing id parameter");
            return;
        }

        int imageId;
        try {
            imageId = Integer.parseInt(idParam);
        } catch (NumberFormatException e) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Invalid id");
            return;
        }

        try (Connection con = DBConnection.getConnection()) {

            // ✅ CHANGED TABLE HERE
            String sql =
                "SELECT image_data, image_name " +
                "FROM prescription_images " +
                "WHERE id = ?";

            PreparedStatement ps = con.prepareStatement(sql);
            ps.setInt(1, imageId);

            ResultSet rs = ps.executeQuery();

            if (!rs.next()) {
                response.sendError(HttpServletResponse.SC_NOT_FOUND, "File not found");
                return;
            }

            byte[] fileBytes = rs.getBytes("image_data");
            String fileName = rs.getString("image_name");

            // 🔍 Detect MIME type using file name
            String contentType = getServletContext().getMimeType(fileName);
            if (contentType == null) {
                contentType = "application/octet-stream";
            }

            // 🔐 Anti-cache headers (important for medical data)
            response.setContentType(contentType);
            response.setContentLength(fileBytes.length);
            response.setHeader("Cache-Control", "no-store, no-cache, must-revalidate");
            response.setHeader("Pragma", "no-cache");

            OutputStream out = response.getOutputStream();
            out.write(fileBytes);
            out.flush();

        } catch (Exception e) {
            e.printStackTrace();
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
        }
    }
}
