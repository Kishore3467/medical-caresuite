package com.hospital.mobile;

import javax.servlet.*;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;
import org.json.JSONArray;
import org.json.JSONObject;
import java.text.SimpleDateFormat;

@WebServlet("/api/mobile/my-reports")
public class MobileReportsServlet extends HttpServlet {

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        response.setContentType("application/json");
        JSONObject result = new JSONObject();

        String patientIdStr = request.getParameter("patientId");
        if (patientIdStr == null) {
            result.put("success", false);
            result.put("message", "Patient ID required");
            response.getWriter().write(result.toString());
            return;
        }

        int patientId = Integer.parseInt(patientIdStr);

        Connection con = null;
        PreparedStatement psPatient = null;
        PreparedStatement ps = null;
        ResultSet rsPatient = null;
        ResultSet rs = null;

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            con = DriverManager.getConnection(
                "jdbc:mysql://findmyflat-db-poc.mysql.database.azure.com:3306/mediconnect" +
                "?useSSL=true&requireSSL=true&verifyServerCertificate=false",
                "fmfadmin",
                "@Azure#2025Db!"
            );

            // Get patient name
            psPatient = con.prepareStatement(
                "SELECT name,id, age FROM patients WHERE user_id=?"
            );
            psPatient.setInt(1, patientId);
            rsPatient = psPatient.executeQuery();
            
            String patientName = "";
            int patientAge = 0;
            int patientID1 = 0;
            if (rsPatient.next()) {
                patientName = rsPatient.getString("name");
                patientAge = rsPatient.getInt("age");
                patientID1 = rsPatient.getInt("id");
            }
            
            result.put("patientName", patientName);
            result.put("patientAge", patientAge);

            // Get prescriptions with all details
            String query = 
                "SELECT " +
                "  p.id AS prescription_id, " +
                "  p.appointment_id, " +
                "  p.doctor_id, " +
                "  p.patient_id, " +
                "  p.age, " +
                "  p.hospital_id, " +
                "  p.prescription, " +
                "  p.diagnosis, " +
                "  p.follow_up_date, " +
                "  p.advice, " +
                "  p.blood_pressure, " +
                "  p.sugar_level, " +
                "  p.weight, " +
                "  p.height, " +
                "  p.created_at, " +
                "  p.bmi, " +
                "  p.temperature, " +
                "  p.respiratory_rate, " +
                "  p.pulse_rate, " +
                "  p.notes, " +
                "  p.recorded_by, " +
                "  a.appointment_date, " +
                "  a.appointment_time, " +
                "  a.status, " +
                "  a.reason, " +
                "  d.name AS doctor_name, " +
                "  d.specialization, " +
                "  d.qualification, " +
                "  d.experience_years, " +
                "  h.name AS hospital_name, " +
                "  h.location AS hospital_location " +
                "FROM prescriptions p " +
                "JOIN appointments a ON p.appointment_id = a.id " +
                "JOIN doctors d ON p.doctor_id = d.id " +
                "JOIN hospitals h ON p.hospital_id = h.id " +
                "WHERE p.patient_id = ? " +
                "ORDER BY p.created_at DESC";

            ps = con.prepareStatement(query);
            ps.setInt(1, patientID1);
            System.out.println("patientId"+patientID1);
            rs = ps.executeQuery();

            JSONArray prescriptions = new JSONArray();
            int totalCount = 0;
            int activeCount = 0;

            SimpleDateFormat outputDateFormat = new SimpleDateFormat("yyyy-MM-dd");
            SimpleDateFormat outputDateTimeFormat = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss");

            while (rs.next()) {
                totalCount++;
                
                JSONObject pres = new JSONObject();
                
                // Basic Info from prescriptions table
                pres.put("id", rs.getInt("prescription_id"));
                pres.put("appointmentId", rs.getInt("appointment_id"));
                pres.put("doctorId", rs.getInt("doctor_id"));
                pres.put("patientId", rs.getInt("patient_id"));
                pres.put("age", rs.getInt("age"));
                pres.put("hospitalId", rs.getInt("hospital_id"));
                
                // Doctor info from doctors table
                pres.put("doctorName", rs.getString("doctor_name"));
                pres.put("doctorSpecialization", rs.getString("specialization"));
                pres.put("doctorQualification", rs.getString("qualification"));
                pres.put("doctorExperience", rs.getInt("experience_years"));
                
                // Hospital info from hospitals table
                pres.put("hospitalName", rs.getString("hospital_name"));
                pres.put("hospitalLocation", rs.getString("hospital_location"));
                
                // Appointment details from appointments table
                Date appointmentDate = rs.getDate("appointment_date");
                if (appointmentDate != null) {
                    pres.put("appointmentDate", outputDateFormat.format(appointmentDate));
                } else {
                    pres.put("appointmentDate", JSONObject.NULL);
                }
                
                Time appointmentTime = rs.getTime("appointment_time");
                if (appointmentTime != null) {
                    pres.put("appointmentTime", appointmentTime.toString());
                } else {
                    pres.put("appointmentTime", JSONObject.NULL);
                }
                
                pres.put("appointmentReason", rs.getString("reason"));
                pres.put("status", rs.getString("status"));

                // Prescription Text and Notes
                pres.put("prescription", rs.getString("prescription"));
                pres.put("diagnosis", rs.getString("diagnosis"));
                pres.put("advice", rs.getString("advice"));
                pres.put("notes", rs.getString("notes"));

                // Follow-up Date
                Date followUpDate = rs.getDate("follow_up_date");
                if (followUpDate != null) {
                    pres.put("followUpDate", outputDateFormat.format(followUpDate));
                } else {
                    pres.put("followUpDate", JSONObject.NULL);
                }

                // Vital Signs
                pres.put("bloodPressure", rs.getString("blood_pressure"));
                pres.put("sugarLevel", rs.getString("sugar_level"));
                
                // Handle decimal values
                java.math.BigDecimal weight = rs.getBigDecimal("weight");
                pres.put("weight", weight != null ? weight.doubleValue() : JSONObject.NULL);
                
                java.math.BigDecimal height = rs.getBigDecimal("height");
                pres.put("height", height != null ? height.doubleValue() : JSONObject.NULL);
                
                java.math.BigDecimal bmi = rs.getBigDecimal("bmi");
                pres.put("bmi", bmi != null ? bmi.doubleValue() : JSONObject.NULL);
                
                java.math.BigDecimal temperature = rs.getBigDecimal("temperature");
                pres.put("temperature", temperature != null ? temperature.doubleValue() : JSONObject.NULL);
                
                pres.put("respiratoryRate", rs.getInt("respiratory_rate"));
                pres.put("pulseRate", rs.getInt("pulse_rate"));
                pres.put("recordedBy", rs.getInt("recorded_by"));

                // Created At
                Timestamp createdAt = rs.getTimestamp("created_at");
                if (createdAt != null) {
                    pres.put("createdAt", outputDateTimeFormat.format(createdAt));
                    
                    // Check if active (within last 30 days)
                    long thirtyDaysAgo = System.currentTimeMillis() - (30L * 24 * 60 * 60 * 1000);
                    if (createdAt.getTime() > thirtyDaysAgo) {
                        activeCount++;
                    }
                } else {
                    pres.put("createdAt", JSONObject.NULL);
                }

                // Parse medications from prescription text
                String prescriptionText = rs.getString("prescription");
                JSONArray medications = new JSONArray();
                
                if (prescriptionText != null && !prescriptionText.trim().isEmpty()) {
                    String[] lines = prescriptionText.split("\n");
                    for (String line : lines) {
                        String trimmedLine = line.trim();
                        if (!trimmedLine.isEmpty()) {
                            medications.put(trimmedLine);
                        }
                    }
                }
                pres.put("medications", medications);

                prescriptions.put(pres);
            }

            result.put("success", true);
            result.put("patientId", patientId);
            result.put("patientName", patientName);
            result.put("patientAge", patientAge);
            result.put("totalPrescriptions", totalCount);
            result.put("activePrescriptions", activeCount);
            result.put("prescriptions", prescriptions);

        } catch (Exception e) {
            e.printStackTrace();
            result.put("success", false);
            result.put("message", "Server error: " + e.getMessage());
        } finally {
            // Close resources
            try { if (rs != null) rs.close(); } catch (SQLException e) { e.printStackTrace(); }
            try { if (ps != null) ps.close(); } catch (SQLException e) { e.printStackTrace(); }
            try { if (rsPatient != null) rsPatient.close(); } catch (SQLException e) { e.printStackTrace(); }
            try { if (psPatient != null) psPatient.close(); } catch (SQLException e) { e.printStackTrace(); }
            try { if (con != null) con.close(); } catch (SQLException e) { e.printStackTrace(); }
        }

        response.getWriter().write(result.toString());
    }
}