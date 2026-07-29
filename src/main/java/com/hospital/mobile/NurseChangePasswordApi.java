package com.hospital.mobile;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

import org.json.JSONObject;

import com.hospital.util.DBConnection;

@WebServlet("/api/mobile/nurse/changePassword")
public class NurseChangePasswordApi extends HttpServlet {

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        response.setContentType("application/json");
        JSONObject result = new JSONObject();

        try {

            int userId = Integer.parseInt(request.getParameter("userId"));
            String currentPassword = request.getParameter("currentPassword");
            String newPassword = request.getParameter("newPassword");

            Connection conn = DBConnection.getConnection();

            PreparedStatement ps = conn.prepareStatement(
                "SELECT password FROM users WHERE id=?"
            );

            ps.setInt(1, userId);

            ResultSet rs = ps.executeQuery();

            if (!rs.next()) {

                result.put("success", false);
                result.put("message", "User not found");

            } else {

                String dbPassword = rs.getString("password");

                if (!dbPassword.equals(currentPassword)) {

                    result.put("success", false);
                    result.put("message", "Current password incorrect");

                } else {

                    PreparedStatement update = conn.prepareStatement(
                        "UPDATE users SET password=? WHERE id=?"
                    );

                    update.setString(1, newPassword);
                    update.setInt(2, userId);

                    int updated = update.executeUpdate();

                    if (updated > 0) {

                        result.put("success", true);
                        result.put("message", "Password updated");

                    } else {

                        result.put("success", false);
                        result.put("message", "Password update failed");

                    }

                    update.close();
                }
            }

            rs.close();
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