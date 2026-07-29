package com.hospital.mobile;

import java.io.IOException;
import java.io.PrintWriter;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.HashMap;
import java.util.Map;
import java.util.stream.Collectors;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import com.google.gson.Gson;
import com.google.gson.JsonObject;

@WebServlet("/api/mobile/doctor/profile")
public class DoctorProfileMobileServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    // Database connection details
    private static final String DB_URL = "jdbc:mysql://findmyflat-db-poc.mysql.database.azure.com:3306/mediconnect?useSSL=true&requireSSL=true&verifyServerCertificate=false&allowPublicKeyRetrieval=true";
    private static final String DB_USER = "fmfadmin";
    private static final String DB_PASSWORD = "@Azure#2025Db!";
    private Gson gson = new Gson();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        PrintWriter out = response.getWriter();
        Map<String, Object> jsonResponse = new HashMap<>();

        String userIdStr = request.getParameter("userId");
        if (userIdStr == null || userIdStr.isEmpty()) {
            jsonResponse.put("success", false);
            jsonResponse.put("message", "userId is required");
            out.print(gson.toJson(jsonResponse));
            return;
        }

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
        } catch (Exception e) {
        }

        try (Connection conn = DriverManager.getConnection(DB_URL, DB_USER, DB_PASSWORD)) {
            String q = "SELECT * FROM doctors WHERE user_id = ?";
            try (PreparedStatement ps = conn.prepareStatement(q)) {
                ps.setInt(1, Integer.parseInt(userIdStr));
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        Map<String, Object> profile = new HashMap<>();
                        profile.put("id", rs.getInt("id"));
                        profile.put("name", rs.getString("name"));
                        profile.put("contact", rs.getString("contact"));
                        profile.put("gender", rs.getString("gender"));
                        profile.put("specialization", rs.getString("specialization"));
                        profile.put("qualification", rs.getString("qualification"));
                        profile.put("experience_years", rs.getInt("experience_years"));
                        profile.put("consultation_fee", rs.getDouble("consultation_fee"));
                        profile.put("license_number", rs.getString("license_number"));
                        profile.put("license_authority", rs.getString("license_authority"));
                        profile.put("available_online", rs.getInt("available_online"));
                        profile.put("profile_status", rs.getString("profile_status"));
                        profile.put("hospital_id", rs.getInt("hospital_id"));

                        jsonResponse.put("success", true);
                        jsonResponse.put("profile", profile);
                    } else {
                        jsonResponse.put("success", false);
                        jsonResponse.put("message", "Doctor not found");
                    }
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
            jsonResponse.put("success", false);
            jsonResponse.put("message", e.getMessage());
        }
        out.print(gson.toJson(jsonResponse));
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        PrintWriter out = response.getWriter();
        Map<String, Object> jsonResponse = new HashMap<>();

        try {
            String jsonPayload = request.getReader().lines().collect(Collectors.joining(System.lineSeparator()));
            JsonObject data = gson.fromJson(jsonPayload, JsonObject.class);

            if (data == null || !data.has("userId")) {
                jsonResponse.put("success", false);
                jsonResponse.put("message", "userId is required");
                out.print(gson.toJson(jsonResponse));
                return;
            }

            int userId = data.get("userId").getAsInt();
            String name = data.has("name") && !data.get("name").isJsonNull() ? data.get("name").getAsString() : "";
            String contact = data.has("contact") && !data.get("contact").isJsonNull()
                    ? data.get("contact").getAsString()
                    : "";
            String gender = data.has("gender") && !data.get("gender").isJsonNull() ? data.get("gender").getAsString()
                    : "Male";
            String specialization = data.has("specialization") && !data.get("specialization").isJsonNull()
                    ? data.get("specialization").getAsString()
                    : "";
            String qualification = data.has("qualification") && !data.get("qualification").isJsonNull()
                    ? data.get("qualification").getAsString()
                    : "";
            int experienceYears = data.has("experience_years") && !data.get("experience_years").isJsonNull()
                    ? data.get("experience_years").getAsInt()
                    : 0;
            double consultationFee = data.has("consultation_fee") && !data.get("consultation_fee").isJsonNull()
                    ? data.get("consultation_fee").getAsDouble()
                    : 0.0;
            String licenseNumber = data.has("license_number") && !data.get("license_number").isJsonNull()
                    ? data.get("license_number").getAsString()
                    : "";
            String licenseAuthority = data.has("license_authority") && !data.get("license_authority").isJsonNull()
                    ? data.get("license_authority").getAsString()
                    : "";
            int availableOnline = data.has("available_online") && !data.get("available_online").isJsonNull()
                    ? data.get("available_online").getAsInt()
                    : 0;

            if (name.trim().isEmpty() || specialization.trim().isEmpty()) {
                jsonResponse.put("success", false);
                jsonResponse.put("message", "Name and Specialization are required fields.");
                out.print(gson.toJson(jsonResponse));
                return;
            }

            try {
                Class.forName("com.mysql.cj.jdbc.Driver");
            } catch (Exception e) {
            }

            try (Connection conn = DriverManager.getConnection(DB_URL, DB_USER, DB_PASSWORD)) {
                PreparedStatement ps = conn.prepareStatement(
                        "UPDATE doctors SET " +
                                "name = ?, contact = ?, gender = ?, specialization = ?, " +
                                "qualification = ?, experience_years = ?, consultation_fee = ?, " +
                                "license_number = ?, license_authority = ?, " +
                                "available_online = ?, updated_at = NOW() " +
                                "WHERE user_id = ?");

                ps.setString(1, name.trim());
                ps.setString(2, contact.trim());
                ps.setString(3, gender.trim());
                ps.setString(4, specialization.trim());
                ps.setString(5, qualification.trim());
                ps.setInt(6, experienceYears);
                ps.setDouble(7, consultationFee);
                ps.setString(8, licenseNumber.trim());
                ps.setString(9, licenseAuthority.trim());
                ps.setInt(10, availableOnline);
                ps.setInt(11, userId);

                int updated = ps.executeUpdate();
                if (updated > 0) {
                    jsonResponse.put("success", true);
                    jsonResponse.put("message", "Profile updated successfully");
                } else {
                    jsonResponse.put("success", false);
                    jsonResponse.put("message", "Doctor not found or update failed");
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
            jsonResponse.put("success", false);
            jsonResponse.put("message", "Error updating profile: " + e.getMessage());
        }

        out.print(gson.toJson(jsonResponse));
    }
}
