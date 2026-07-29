package com.hospital.controller;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import org.json.JSONArray;
import org.json.JSONObject;

import java.io.IOException;
import java.io.PrintWriter;
import java.sql.*;

@WebServlet("/GetPatientListServlet")
public class GetPatientListServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        response.setContentType("application/json");
        PrintWriter out = response.getWriter();

        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            int hospitalId = Integer.parseInt(request.getParameter("hospital_id"));

            Class.forName("com.mysql.cj.jdbc.Driver");
            conn = DriverManager.getConnection(
            		"jdbc:mysql://findmyflat-db-poc.mysql.database.azure.com:3306/mediconnect" +
            	            "?useSSL=true&requireSSL=true&verifyServerCertificate=false&allowPublicKeyRetrieval=true",
            	            "fmfadmin",
            	            "@Azure#2025Db!"
            );

            String query = "SELECT p.id AS patient_id, p.name AS patient_name, p.contact, p.gender, " +
                    "a.id AS appointment_id, a.appointment_date, d.name AS doctor_name, " +
                    "a.patient_arrived AS arrived " +
                    "FROM patients p " +
                    "JOIN appointments a ON p.id = a.patient_id " +
                    "JOIN doctors d ON a.doctor_id = d.id " +
                    "WHERE a.hospital_id = ? AND a.appointment_date >= CURDATE() - INTERVAL 7 DAY " +
                    "ORDER BY a.appointment_date DESC";

            pstmt = conn.prepareStatement(query);
            pstmt.setInt(1, hospitalId);
            rs = pstmt.executeQuery();

            JSONArray jsonArray = new JSONArray();

            while (rs.next()) {
                JSONObject obj = new JSONObject();
                obj.put("patient_id", rs.getInt("patient_id"));
                obj.put("patient_name", rs.getString("patient_name"));
                obj.put("contact", rs.getString("contact"));
                obj.put("gender", rs.getString("gender"));
                obj.put("appointment_id", rs.getInt("appointment_id"));
                obj.put("appointment_date", rs.getString("appointment_date"));
                obj.put("doctor_name", rs.getString("doctor_name"));
                obj.put("arrived", rs.getBoolean("arrived"));

                jsonArray.put(obj);
            }

            JSONObject jsonResponse = new JSONObject();
            jsonResponse.put("status", "success");
            jsonResponse.put("data", jsonArray);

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
