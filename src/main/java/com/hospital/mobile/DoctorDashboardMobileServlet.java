package com.hospital.mobile;

import java.io.IOException;
import java.io.PrintWriter;
import java.sql.*;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

import com.google.gson.JsonArray;
import com.google.gson.JsonObject;

@WebServlet("/api/mobile/doctor/dashboard")
public class DoctorDashboardMobileServlet extends HttpServlet {

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        PrintWriter out = response.getWriter();
        JsonObject json = new JsonObject();

        try {

            String userIdParam = request.getParameter("userId");
            if (userIdParam == null || userIdParam.trim().isEmpty()) {
                throw new Exception("userId parameter is missing");
            }
            
            int userId = Integer.parseInt(userIdParam);
            
            String hospitalIdParam = request.getParameter("hospitalId");
            int selectedHospitalId = -1; // -1 means all hospitals

            if (hospitalIdParam != null && !hospitalIdParam.isEmpty() && !hospitalIdParam.equals("all")) {
                try {
                    selectedHospitalId = Integer.parseInt(hospitalIdParam);
                } catch (NumberFormatException e) {
                    selectedHospitalId = -1;
                }
            }

            Class.forName("com.mysql.cj.jdbc.Driver");

            Connection con = DriverManager.getConnection(
                "jdbc:mysql://findmyflat-db-poc.mysql.database.azure.com:3306/mediconnect?useSSL=true",
                "fmfadmin",
                "@Azure#2025Db!"
            );

            // Get doctor
            PreparedStatement psDoctor = con.prepareStatement(
                "SELECT id, name, specialization FROM doctors WHERE user_id=?"
            );

            psDoctor.setInt(1, userId);
            ResultSet rsDoctor = psDoctor.executeQuery();

            int doctorId = 0;
            String doctorName = "";
            String specialty = "";

            if(rsDoctor.next()) {
                doctorId = rsDoctor.getInt("id");
                doctorName = rsDoctor.getString("name");
                specialty = rsDoctor.getString("specialization");
            } else {
                 throw new Exception("No doctor profile found for this user");
            }
            
            rsDoctor.close();
            psDoctor.close();

            json.addProperty("doctorName", doctorName);
            json.addProperty("specialty", specialty);
            
            // Get hospitals this doctor has access to
            PreparedStatement psHospitals = con.prepareStatement(
                "SELECT h.id, h.name, " +
                "CASE WHEN dhm.is_primary = 1 THEN 'Primary' ELSE 'Secondary' END as hospital_type " +
                "FROM doctor_hospital_mapping dhm " +
                "JOIN hospitals h ON dhm.hospital_id = h.id " +
                "WHERE dhm.doctor_id = ? AND dhm.status = 'active' " +
                "ORDER BY dhm.is_primary DESC, h.name ASC"
            );
            
            psHospitals.setInt(1, doctorId);
            ResultSet rsHospitals = psHospitals.executeQuery();
            
            JsonArray hospitals = new JsonArray();
            int primaryHospitalId = -1;
            
            while(rsHospitals.next()) {
                JsonObject h = new JsonObject();
                int id = rsHospitals.getInt("id");
                h.addProperty("id", String.valueOf(id));
                h.addProperty("name", rsHospitals.getString("name"));
                h.addProperty("type", rsHospitals.getString("hospital_type"));
                
                if (rsHospitals.getString("hospital_type").equals("Primary") && primaryHospitalId == -1) {
                    primaryHospitalId = id;
                }
                
                hospitals.add(h);
            }
            
            rsHospitals.close();
            psHospitals.close();
            
            json.add("hospitals", hospitals);

            // Appointments Query with Prescriptions Data
            String appointmentQuery = 
                "SELECT a.id, a.appointment_date, a.appointment_time, a.status, a.patient_arrived, " +
                "p.name AS patient_name, p.contact AS patient_email, " +
                "h.name AS hospital_name, " +
                "pr.prescription AS prescription_text, pr.age, pr.weight, pr.height, " +
                "pr.blood_pressure, pr.sugar_level, pr.bmi " +
                "FROM appointments a " +
                "JOIN patients p ON a.patient_id = p.id " +
                "JOIN hospitals h ON a.hospital_id = h.id " +
                "LEFT JOIN prescriptions pr ON a.id = pr.appointment_id " +
                "WHERE a.doctor_id = ? ";

            // Add hospital filter if selected
            if (selectedHospitalId != -1) {
                appointmentQuery += " AND a.hospital_id = ? ";
            }

            appointmentQuery += " AND a.appointment_date >= CURDATE() - INTERVAL 30 DAY " +
                                "ORDER BY a.appointment_date DESC, a.appointment_time DESC";

            PreparedStatement psAppointments = con.prepareStatement(appointmentQuery);
            psAppointments.setInt(1, doctorId);
            
            if (selectedHospitalId != -1) {
                psAppointments.setInt(2, selectedHospitalId);
            }

            ResultSet rsAppointments = psAppointments.executeQuery();

            JsonArray appointmentsArr = new JsonArray();
            
            // Stats counters
            int todayCount = 0;
            int pendingCount = 0;
            int confirmedCount = 0;
            
            // Get today's date formatted as string for comparison
            java.sql.Date todaySqlDate = new java.sql.Date(System.currentTimeMillis());
            String todayStr = todaySqlDate.toString();

            while(rsAppointments.next()){

                JsonObject a = new JsonObject();

                a.addProperty("id", rsAppointments.getInt("id"));
                a.addProperty("patientName", rsAppointments.getString("patient_name"));
                a.addProperty("patientEmail", rsAppointments.getString("patient_email"));
                
                String status = rsAppointments.getString("status");
                a.addProperty("status", status);
                
                // Construct ISO Date string (append time if available)
                String apptDate = rsAppointments.getDate("appointment_date").toString();
                String apptIsoDateTime = apptDate;
                if (rsAppointments.getTime("appointment_time") != null) {
                    apptIsoDateTime += "T" + rsAppointments.getTime("appointment_time").toString();
                } else {
                    apptIsoDateTime += "T00:00:00"; 
                }
                
                a.addProperty("appointmentDate", apptIsoDateTime);
                a.addProperty("hospitalName", rsAppointments.getString("hospital_name"));
                a.addProperty("patientArrived", rsAppointments.getInt("patient_arrived"));
                
                // Add Prescription Details
                if (rsAppointments.getString("prescription_text") != null) {
                    a.addProperty("prescription", rsAppointments.getString("prescription_text"));
                }
                
                // Add vitals if exist
                if (rsAppointments.getObject("age") != null) {
                    a.addProperty("vitalAge", rsAppointments.getInt("age"));
                }
                if (rsAppointments.getObject("weight") != null) {
                    a.addProperty("weight", rsAppointments.getDouble("weight"));
                }
                if (rsAppointments.getObject("height") != null) {
                    a.addProperty("height", rsAppointments.getDouble("height"));
                }
                if (rsAppointments.getObject("blood_pressure") != null) {
                    a.addProperty("bloodPressure", rsAppointments.getString("blood_pressure"));
                }
                if (rsAppointments.getObject("sugar_level") != null) {
                    a.addProperty("sugarLevel", rsAppointments.getString("sugar_level"));
                }
                if (rsAppointments.getObject("bmi") != null) {
                    double bmi = rsAppointments.getDouble("bmi");
                    a.addProperty("bmi", bmi);
                    
                    String bmiCategory = (bmi < 18.5) ? "Underweight" :
                                         (bmi < 25) ? "Normal" :
                                         (bmi < 30) ? "Overweight" : "Obese";
                    a.addProperty("bmiCategory", bmiCategory);
                }

                appointmentsArr.add(a);
                
                // Calculate Stats
                if (apptDate.equals(todayStr)) {
                    todayCount++;
                }
                if ("pending".equalsIgnoreCase(status)) {
                    pendingCount++;
                } else if ("confirmed".equalsIgnoreCase(status)) {
                    confirmedCount++;
                }
            }
            
            rsAppointments.close();
            psAppointments.close();
            con.close();

            json.add("appointments", appointmentsArr);
            
            // Create stats object
            JsonObject statsObj = new JsonObject();
            statsObj.addProperty("today", todayCount);
            statsObj.addProperty("pending", pendingCount);
            statsObj.addProperty("confirmed", confirmedCount);
            statsObj.addProperty("total", appointmentsArr.size());
            
            json.add("stats", statsObj);
            
            json.addProperty("success", true);

        } catch(Exception e) {
            e.printStackTrace();
            json.addProperty("success", false);
            json.addProperty("message", e.getMessage());
        }

        out.print(json.toString());
    }
}
