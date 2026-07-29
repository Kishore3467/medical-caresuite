package com.hospital.controller;

import java.io.*;
import javax.servlet.*;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.sql.*;
import org.json.JSONObject;
import com.hospital.util.DBConnection;

@WebServlet("/mobile/login")
public class MobileLoginServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        System.out.println("=== MOBILE LOGIN SERVLET HIT ===");

        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");

        JSONObject jsonResponse = new JSONObject();

        try {
            BufferedReader reader = request.getReader();
            StringBuilder sb = new StringBuilder();
            String line;

            while ((line = reader.readLine()) != null) {
                sb.append(line);
            }

            System.out.println("Request Body: " + sb.toString());

            if (sb.length() == 0) {
                System.out.println("Empty request body received");
                jsonResponse.put("success", false);
                jsonResponse.put("message", "Empty request body");
                response.getWriter().write(jsonResponse.toString());
                return;
            }

            JSONObject requestBody = new JSONObject(sb.toString());
            String email = requestBody.getString("email").trim();
            String password = requestBody.getString("password").trim();

            System.out.println("Email: " + email);
            System.out.println("Password: " + password);

            try (Connection con = DBConnection.getConnection()) {

                System.out.println("Database Connected Successfully");

                String sql = "SELECT id, name, role, status FROM users WHERE email=? AND password=?";
                PreparedStatement ps = con.prepareStatement(sql);
                ps.setString(1, email);
                ps.setString(2, password);

                ResultSet rs = ps.executeQuery();

                if (rs.next()) {
                    System.out.println("User Found in DB");

                    jsonResponse.put("success", true);
                    jsonResponse.put("userId", rs.getInt("id"));
                    jsonResponse.put("name", rs.getString("name"));
                    jsonResponse.put("role", rs.getString("role"));
                    jsonResponse.put("status", rs.getString("status"));
                } else {
                    System.out.println("Invalid credentials");

                    jsonResponse.put("success", false);
                    jsonResponse.put("message", "Invalid email or password");
                }
            }

        } catch (Exception e) {
            System.out.println("Exception occurred:");
            e.printStackTrace();

            jsonResponse.put("success", false);
            jsonResponse.put("message", "Server error");
        }

        System.out.println("Response Sent: " + jsonResponse.toString());
        System.out.println("================================");

        response.getWriter().write(jsonResponse.toString());
    }
}