package com.hospital.controller;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

import javax.servlet.ServletOutputStream;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import com.hospital.util.DBConnection;

@WebServlet("/ViewLabReportImageServlet")
public class ViewLabReportImageServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        HttpSession session = request.getSession(false);
        if (session == null ||
            session.getAttribute("hospital_id") == null ||
            session.getAttribute("lab_id") == null) {
            response.sendError(HttpServletResponse.SC_UNAUTHORIZED);
            return;
        }

        int imageId;
        try {
            imageId = Integer.parseInt(request.getParameter("id"));
        } catch (Exception e) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST);
            return;
        }

        int hospitalId = (Integer) session.getAttribute("hospital_id");
        int labId = (Integer) session.getAttribute("lab_id");

        String sql =
            "SELECT lri.image_data, lri.image_name " +
            "FROM lab_report_images lri " +
            "JOIN lab_requests lr ON lri.lab_request_id = lr.id " +
            "WHERE lri.id = ? AND lr.hospital_id = ? AND lr.lab_id = ?";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, imageId);
            ps.setInt(2, hospitalId);
            ps.setInt(3, labId);

            ResultSet rs = ps.executeQuery();
            if (!rs.next()) {
                response.sendError(HttpServletResponse.SC_NOT_FOUND);
                return;
            }

            byte[] data = rs.getBytes("image_data");
            String fileName = rs.getString("image_name");

            // 🔥 CRITICAL
            response.reset();

            String contentType;
            if (fileName.toLowerCase().endsWith(".pdf")) {
                contentType = "application/pdf";
            } else {
                contentType = getServletContext().getMimeType(fileName);
                if (contentType == null) {
                    contentType = "image/jpeg";
                }
            }

            response.setContentType(contentType);
            response.setHeader(
                "Content-Disposition",
                "inline; filename=\"" + fileName + "\""
            );
            response.setContentLength(data.length);

            // Disable caching (important for PDFs)
            response.setHeader("Cache-Control", "no-store, no-cache");
            response.setHeader("Pragma", "no-cache");

            ServletOutputStream out = response.getOutputStream();
            out.write(data);
            out.flush();

        } catch (Exception e) {
            e.printStackTrace();
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
        }
    }
}
