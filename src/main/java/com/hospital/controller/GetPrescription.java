package com.hospital.controller;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import org.json.JSONObject;

import java.io.IOException;
import java.io.PrintWriter;
import java.sql.*;

@WebServlet("/GetPrescriptionServlet")
public class GetPrescription extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        response.setContentType("application/json");
        PrintWriter out = response.getWriter();

        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            int appointmentId = Integer.parseInt(request.getParameter("appointment_id"));

            Class.forName("com.mysql.cj.jdbc.Driver");
            conn = DriverManager.getConnection(
            		"jdbc:mysql://findmyflat-db-poc.mysql.database.azure.com:3306/mediconnect" +
            	            "?useSSL=true&requireSSL=true&verifyServerCertificate=false&allowPublicKeyRetrieval=true",
            	            "fmfadmin",
            	            "@Azure#2025Db!"
            );

            String query = "SELECT p.name AS patient_name, p.age, p.gender, p.contact, " +
                    "pr.prescription, pr.blood_pressure, pr.sugar_level, " +
                    "pr.weight, pr.height, pr.bmi, " +
                    "d.name AS doctor_name, d.specialization " +
                    "FROM prescriptions pr " +
                    "JOIN appointments a ON pr.appointment_id = a.id " +
                    "JOIN patients p ON a.patient_id = p.id " +
                    "JOIN doctors d ON a.doctor_id = d.id " +
                    "WHERE pr.appointment_id = ?";

            pstmt = conn.prepareStatement(query);
            pstmt.setInt(1, appointmentId);
            rs = pstmt.executeQuery();

            JSONObject jsonResponse = new JSONObject();

            if (rs.next()) {
                jsonResponse.put("status", "success");
                jsonResponse.put("patient_name", rs.getString("patient_name"));
                jsonResponse.put("age", rs.getInt("age"));
                jsonResponse.put("gender", rs.getString("gender"));
                jsonResponse.put("contact", rs.getString("contact"));
                jsonResponse.put("prescription", rs.getString("prescription"));
                jsonResponse.put("blood_pressure", rs.getString("blood_pressure"));
                jsonResponse.put("sugar_level", rs.getString("sugar_level"));
                jsonResponse.put("weight", rs.getDouble("weight"));
                jsonResponse.put("height", rs.getDouble("height"));
                jsonResponse.put("bmi", rs.getDouble("bmi"));
                jsonResponse.put("doctor_name", rs.getString("doctor_name"));
                jsonResponse.put("specialization", rs.getString("specialization"));
            } else {
                jsonResponse.put("status", "no_data");
                jsonResponse.put("message", "No prescription found for this appointment.");
            }

            out.print(jsonResponse.toString());

        } catch (Exception e) {
            e.printStackTrace();
            JSONObject error = new JSONObject();
            error.put("status", "error");
            error.put("message", e.getMessage());
            out.print(error.toString());
        } finally {
            try { if (rs != null) rs.close(); } catch (Exception ignored) {}
            try { if (pstmt != null) pstmt.close(); } catch (Exception ignored) {}
            try { if (conn != null) conn.close(); } catch (Exception ignored) {}
        }
    }
}
