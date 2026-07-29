package com.hospital.controller;

import java.io.*;
import java.sql.*;
import javax.servlet.*;
import javax.servlet.http.*;
import javax.servlet.annotation.WebServlet;
import org.json.JSONObject;

@WebServlet("/GetPrescriptionDetailsServlet")
public class GetPrescriptionDetailsServlet extends HttpServlet {
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        PrintWriter out = response.getWriter();
        
        JSONObject result = new JSONObject();
        
        try {
            int prescriptionId = Integer.parseInt(request.getParameter("prescription_id"));
            
            Class.forName("com.mysql.cj.jdbc.Driver");
            Connection con = DriverManager.getConnection(
                "jdbc:mysql://findmyflat-db-poc.mysql.database.azure.com:3306/mediconnect" +
                "?useSSL=true&requireSSL=true&verifyServerCertificate=false&allowPublicKeyRetrieval=true",
                "fmfadmin",
                "@Azure#2025Db!"
            );
            
            // Get prescription details with doctor, hospital, and patient info
            String sql = 
                "SELECT p.*, d.name as doctor_name, d.specialization, d.email as doctor_email, " +
                "h.name as hospital_name, h.location as hospital_address, " +
                "a.appointment_date, a.appointment_time, a.status, " +
                "pat.name as patient_name, pat.age as patient_age, pat.gender as patient_gender " +
                "FROM prescriptions p " +
                "JOIN doctors d ON p.doctor_id = d.id " +
                "JOIN hospitals h ON p.hospital_id = h.id " +
                "JOIN appointments a ON p.appointment_id = a.id " +
                "JOIN patients pat ON p.patient_id = pat.id " +
                "WHERE p.id = ?";
            
            PreparedStatement ps = con.prepareStatement(sql);
            ps.setInt(1, prescriptionId);
            ResultSet rs = ps.executeQuery();
            
            if (rs.next()) {
                result.put("success", true);
                result.put("prescription_id", rs.getInt("id"));
                result.put("prescription_text", rs.getString("prescription") != null ? rs.getString("prescription") : "");
                result.put("doctor_name", rs.getString("doctor_name"));
                result.put("specialization", rs.getString("specialization"));
                result.put("doctor_email", rs.getString("doctor_email"));
                result.put("hospital_name", rs.getString("hospital_name"));
                result.put("hospital_address", rs.getString("hospital_address"));
                result.put("appointment_id", rs.getInt("appointment_id"));
                result.put("appointment_date", rs.getString("appointment_date"));
                result.put("status", rs.getString("status"));
                result.put("created_at", rs.getTimestamp("created_at") != null ? rs.getTimestamp("created_at").toString() : "");
                
                // Patient info
                result.put("patient_name", rs.getString("patient_name"));
                result.put("patient_age", rs.getInt("patient_age"));
                result.put("patient_gender", rs.getString("patient_gender"));
                
                // Vital signs
                result.put("age", rs.getInt("age"));
                result.put("weight", rs.getDouble("weight"));
                result.put("height", rs.getDouble("height"));
                result.put("blood_pressure", rs.getString("blood_pressure"));
                result.put("sugar_level", rs.getString("sugar_level"));
                result.put("bmi", rs.getDouble("bmi"));
                
                // Calculate BMI category
                double bmi = rs.getDouble("bmi");
                String bmiCategory = "";
                if (bmi > 0) {
                    if (bmi < 18.5) bmiCategory = "Underweight";
                    else if (bmi < 25) bmiCategory = "Normal";
                    else if (bmi < 30) bmiCategory = "Overweight";
                    else bmiCategory = "Obese";
                }
                result.put("bmi_category", bmiCategory);
                
            } else {
                result.put("success", false);
                result.put("message", "Prescription not found");
            }
            
            rs.close();
            ps.close();
            con.close();
            
        } catch (Exception e) {
            e.printStackTrace();
            result.put("success", false);
            result.put("message", e.getMessage());
        }
        
        out.print(result.toString());
        out.flush();
    }
}