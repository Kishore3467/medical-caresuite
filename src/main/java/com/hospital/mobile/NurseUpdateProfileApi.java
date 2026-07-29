package com.hospital.mobile;

import java.io.IOException;
import java.io.InputStream;
import java.sql.Connection;
import java.sql.PreparedStatement;

import javax.servlet.annotation.MultipartConfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

import org.json.JSONObject;

import com.hospital.util.DBConnection;

@WebServlet("/api/mobile/nurse/updateProfile")
@MultipartConfig(maxFileSize = 1024 * 1024 * 5)
public class NurseUpdateProfileApi extends HttpServlet {

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        response.setContentType("application/json");
        JSONObject result = new JSONObject();

        try {

            int userId = Integer.parseInt(request.getParameter("userId"));
            String name = request.getParameter("name");
            String email = request.getParameter("email");
            String phone = request.getParameter("phone");
            String dob = request.getParameter("dob");
            String address = request.getParameter("address");

            Connection conn = DBConnection.getConnection();

            Part imagePart = null;

            try {
                imagePart = request.getPart("profile_image");
            } catch (Exception ignored) {}

            boolean hasImage = imagePart != null && imagePart.getSize() > 0;

            String sql;

            if (hasImage) {
                sql = "UPDATE nurses SET name=?, email=?, phone=?, dob=?, address=?, profile_image=? WHERE user_id=?";
            } else {
                sql = "UPDATE nurses SET name=?, email=?, phone=?, dob=?, address=? WHERE user_id=?";
            }

            PreparedStatement ps = conn.prepareStatement(sql);

            ps.setString(1, name);
            ps.setString(2, email);
            ps.setString(3, phone);
            ps.setString(4, dob);
            ps.setString(5, address);

            if (hasImage) {

                InputStream imageStream = imagePart.getInputStream();
                ps.setBlob(6, imageStream);
                ps.setInt(7, userId);

            } else {

                ps.setInt(6, userId);

            }

            int updated = ps.executeUpdate();

            if (updated > 0) {
                result.put("success", true);
                result.put("message", "Profile updated successfully");
            } else {
                result.put("success", false);
                result.put("message", "Profile update failed");
            }

            ps.close();
            conn.close();

        } catch (Exception e) {

            result.put("success", false);
            result.put("message", "Server error: " + e.getMessage());
            e.printStackTrace();

        }

        response.getWriter().print(result.toString());
    }
}