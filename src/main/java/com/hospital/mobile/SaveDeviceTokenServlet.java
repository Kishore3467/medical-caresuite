package com.hospital.mobile;

import javax.servlet.*;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.*;
import java.sql.*;
import org.json.JSONObject;
import com.hospital.util.DBConnection;

@WebServlet("/api/mobile/save-token")
public class SaveDeviceTokenServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");

        JSONObject result = new JSONObject();

        try {
            // 🔹 Read request body
            BufferedReader reader = request.getReader();
            StringBuilder sb = new StringBuilder();
            String line;

            while ((line = reader.readLine()) != null) {
                sb.append(line);
            }

            if (sb.length() == 0) {
                result.put("success", false);
                result.put("message", "Empty request body");
                response.getWriter().write(result.toString());
                return;
            }

            JSONObject requestBody = new JSONObject(sb.toString());

            int userId = requestBody.getInt("userId");
            String token = requestBody.getString("token");

            System.out.println("📱 Saving token for user: " + userId);
            System.out.println("🔑 Token: " + token);

            try (Connection con = DBConnection.getConnection()) {

                String sql = "UPDATE users SET device_token=? WHERE id=?";
                PreparedStatement ps = con.prepareStatement(sql);

                ps.setString(1, token);
                ps.setInt(2, userId);

                int rows = ps.executeUpdate();

                if (rows > 0) {
                    result.put("success", true);
                    result.put("message", "Token saved successfully");
                } else {
                    result.put("success", false);
                    result.put("message", "User not found");
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
            result.put("success", false);
            result.put("message", "Server error");
        }

        response.getWriter().write(result.toString());
    }
}