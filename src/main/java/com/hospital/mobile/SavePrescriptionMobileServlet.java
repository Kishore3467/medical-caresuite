package com.hospital.mobile;

import java.io.BufferedReader;
import java.io.IOException;
import java.io.PrintWriter;
import java.io.UnsupportedEncodingException;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Statement;
import java.util.*;
import java.util.Date;
import java.util.Properties;
import java.util.UUID;

import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import com.google.gson.Gson;
import com.google.gson.JsonObject;
import com.google.gson.JsonArray;

import jakarta.mail.*;
import jakarta.mail.internet.*;

@WebServlet("/api/mobile/doctor/save-prescription")
public class SavePrescriptionMobileServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;
    
    private static final String DB_URL = "jdbc:mysql://findmyflat-db-poc.mysql.database.azure.com:3306/mediconnect?useSSL=true";
    private static final String DB_USER = "fmfadmin";
    private static final String DB_PASS = "@Azure#2025Db!";
    
    // Email configuration
    private static final String SMTP_HOST = "smtp.gmail.com";
    private static final String SMTP_PORT = "587";
    private static final String EMAIL_USERNAME = "devopstrioglobal@gmail.com";
    private static final String EMAIL_PASSWORD = "mdki ibrw zbas essn";
    
    private Session mailSession;
    
    @Override
    public void init() {
        Properties props = new Properties();
        props.put("mail.smtp.auth", "true");
        props.put("mail.smtp.starttls.enable", "true");
        props.put("mail.smtp.host", SMTP_HOST);
        props.put("mail.smtp.port", SMTP_PORT);
        
        mailSession = Session.getInstance(props, new Authenticator() {
            protected PasswordAuthentication getPasswordAuthentication() {
                return new PasswordAuthentication(EMAIL_USERNAME, EMAIL_PASSWORD);
            }
        });
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws IOException {
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        PrintWriter out = response.getWriter();
        JsonObject jsonResponse = new JsonObject();

        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        
        try {
            System.out.println("=== SavePrescriptionMobileServlet START ===");
            
            // Read JSON from request body
            StringBuilder sb = new StringBuilder();
            BufferedReader reader = request.getReader();
            String line;
            while ((line = reader.readLine()) != null) {
                sb.append(line);
            }
            
            String requestBody = sb.toString();
            System.out.println("Request Body: " + requestBody);

            // Parse JSON
            Gson gson = new Gson();
            JsonObject requestData = gson.fromJson(requestBody, JsonObject.class);

            if (requestData == null || !requestData.has("appointmentId")) {
                throw new Exception("Invalid request body. 'appointmentId' is required.");
            }

            int appointmentId = requestData.get("appointmentId").getAsInt();
            String prescriptionText = requestData.has("prescription") ? requestData.get("prescription").getAsString() : "";
            String diagnosis = requestData.has("diagnosis") ? requestData.get("diagnosis").getAsString() : "";
            String followUpDate = requestData.has("followUpDate") ? requestData.get("followUpDate").getAsString() : "";
            String advice = requestData.has("medicalAdvice") ? requestData.get("medicalAdvice").getAsString() : "";
            String status = requestData.has("status") ? requestData.get("status").getAsString() : "completed";
            
            // Get selected lab tests (if any)
            JsonArray selectedTests = requestData.has("selectedTests") ? requestData.getAsJsonArray("selectedTests") : null;
            
            System.out.println("Appointment ID: " + appointmentId);
            System.out.println("Prescription length: " + prescriptionText.length());
            System.out.println("Diagnosis: " + diagnosis);
            System.out.println("Follow-up Date: " + followUpDate);
            System.out.println("Advice: " + advice);
            System.out.println("Status: " + status);
            System.out.println("Selected tests: " + (selectedTests != null ? selectedTests.size() : 0));

            Class.forName("com.mysql.cj.jdbc.Driver");
            con = DriverManager.getConnection(DB_URL, DB_USER, DB_PASS);
            con.setAutoCommit(false);

            // Variables for email
            String patientEmail = "";
            String patientName = "";
            String doctorName = "";
            String doctorSpecialization = "";
            String doctorEmail = "";
            String hospitalName = "";
            String patientAge = "";
            String patientGender = "";
            String appointmentDate = "";
            int prescriptionId = 0;
            int doctorId = 0;
            int patientId = 0;
            int hospitalId = 0;
            List<String> testNames = new ArrayList<>();
            List<String> labNames = new ArrayList<>();
            Map<String, String> vitals = new HashMap<>();

            try {
                // Get appointment details
                ps = con.prepareStatement(
                        "SELECT doctor_id, patient_id, hospital_id, appointment_date FROM appointments WHERE id = ?");
                ps.setInt(1, appointmentId);
                rs = ps.executeQuery();

                if (rs.next()) {
                    doctorId = rs.getInt("doctor_id");
                    patientId = rs.getInt("patient_id");
                    hospitalId = rs.getInt("hospital_id");
                    appointmentDate = rs.getString("appointment_date");
                    System.out.println("Found appointment - Doctor: " + doctorId + ", Patient: " + patientId + ", Hospital: " + hospitalId);
                } else {
                    throw new Exception("Appointment not found with ID: " + appointmentId);
                }
                rs.close();
                ps.close();
                
                // Get patient details
                ps = con.prepareStatement(
                    "SELECT u.name, u.email, p.age, p.gender FROM users u " +
                    "JOIN patients p ON u.id = p.user_id WHERE p.id = ?");
                ps.setInt(1, patientId);
                rs = ps.executeQuery();
                if (rs.next()) {
                    patientName = rs.getString("name");
                    patientEmail = rs.getString("email");
                    patientAge = rs.getString("age");
                    patientGender = rs.getString("gender");
                }
                rs.close();
                ps.close();
                
                // Get doctor details
                ps = con.prepareStatement(
                    "SELECT name, specialization, email FROM doctors WHERE id = ?");
                ps.setInt(1, doctorId);
                rs = ps.executeQuery();
                if (rs.next()) {
                    doctorName = rs.getString("name");
                    doctorSpecialization = rs.getString("specialization");
                    doctorEmail = rs.getString("email");
                }
                rs.close();
                ps.close();
                
                // Get hospital details
                ps = con.prepareStatement("SELECT name FROM hospitals WHERE id = ?");
                ps.setInt(1, hospitalId);
                rs = ps.executeQuery();
                if (rs.next()) {
                    hospitalName = rs.getString("name");
                }
                rs.close();
                ps.close();
                
                // Get vitals from existing prescription
                ps = con.prepareStatement(
                    "SELECT age, blood_pressure, sugar_level, weight, height, " +
                    "temperature, respiratory_rate, pulse_rate FROM prescriptions " +
                    "WHERE appointment_id = ?");
                ps.setInt(1, appointmentId);
                rs = ps.executeQuery();
                if (rs.next()) {
                    if (rs.getString("blood_pressure") != null) vitals.put("blood_pressure", rs.getString("blood_pressure"));
                    if (rs.getString("sugar_level") != null) vitals.put("sugar_level", rs.getString("sugar_level"));
                    if (rs.getString("weight") != null) vitals.put("weight", rs.getString("weight"));
                    if (rs.getString("height") != null) vitals.put("height", rs.getString("height"));
                    if (rs.getString("temperature") != null) vitals.put("temperature", rs.getString("temperature"));
                    if (rs.getString("respiratory_rate") != null) vitals.put("respiratory_rate", rs.getString("respiratory_rate"));
                    if (rs.getString("pulse_rate") != null) vitals.put("pulse_rate", rs.getString("pulse_rate"));
                }
                rs.close();
                ps.close();

                // 1. Save or update prescription with additional fields
                ps = con.prepareStatement(
                        "SELECT id FROM prescriptions WHERE appointment_id = ?");
                ps.setInt(1, appointmentId);
                rs = ps.executeQuery();
                boolean exists = rs.next();
                
                if (exists) {
                    prescriptionId = rs.getInt("id");
                    rs.close();
                    ps.close();
                    
                    ps = con.prepareStatement(
                    	    "UPDATE prescriptions SET prescription = ?, diagnosis = ?, follow_up_date = ?, advice = ? WHERE appointment_id = ?");
                    	ps.setString(1, prescriptionText);
                    	ps.setString(2, diagnosis);
                    	// Handle follow_up_date - set NULL if empty string
                    	if (followUpDate != null && !followUpDate.trim().isEmpty()) {
                    	    ps.setString(3, followUpDate);
                    	} else {
                    	    ps.setNull(3, java.sql.Types.DATE);
                    	}
                    	ps.setString(4, advice);
                    	ps.setInt(5, appointmentId);
                    int updated = ps.executeUpdate();
                    System.out.println("Updated existing prescription, rows affected: " + updated);
                    ps.close();
                } else {
                    rs.close();
                    ps.close();
                    
                    ps = con.prepareStatement(
                    	    "INSERT INTO prescriptions (appointment_id, doctor_id, patient_id, hospital_id, prescription, diagnosis, follow_up_date, advice) "
                    	    + "VALUES (?, ?, ?, ?, ?, ?, ?, ?)", Statement.RETURN_GENERATED_KEYS);
                    	ps.setInt(1, appointmentId);
                    	ps.setInt(2, doctorId);
                    	ps.setInt(3, patientId);
                    	ps.setInt(4, hospitalId);
                    	ps.setString(5, prescriptionText);
                    	ps.setString(6, diagnosis);
                    	// Handle follow_up_date - set NULL if empty string
                    	if (followUpDate != null && !followUpDate.trim().isEmpty()) {
                    	    ps.setString(7, followUpDate);
                    	} else {
                    	    ps.setNull(7, java.sql.Types.DATE);
                    	}
                    	ps.setString(8, advice);
                    int inserted = ps.executeUpdate();
                    System.out.println("Inserted new prescription, rows affected: " + inserted);
                    
                    ResultSet generatedKeys = ps.getGeneratedKeys();
                    if (generatedKeys.next()) {
                        prescriptionId = generatedKeys.getInt(1);
                    }
                    generatedKeys.close();
                    ps.close();
                }

                // 2. Save lab requests if any
                if (selectedTests != null && selectedTests.size() > 0) {
                    System.out.println("Processing " + selectedTests.size() + " lab requests");
                    
                    // Get test names and lab info
                    for (int i = 0; i < selectedTests.size(); i++) {
                        int testId = selectedTests.get(i).getAsInt();
                        ps = con.prepareStatement(
                            "SELECT lt.test_name, l.name AS lab_name, lt.lab_id " +
                            "FROM lab_tests lt " +
                            "JOIN laboratories l ON lt.lab_id = l.id " +
                            "WHERE lt.id = ?");
                        ps.setInt(1, testId);
                        rs = ps.executeQuery();
                        if (rs.next()) {
                            testNames.add(rs.getString("test_name"));
                            String labName = rs.getString("lab_name");
                            if (!labNames.contains(labName)) {
                                labNames.add(labName);
                            }
                        }
                        rs.close();
                        ps.close();
                    }
                    
                    // Generate unique request ID
                    String requestId = "LAB-" + UUID.randomUUID().toString().substring(0, 8).toUpperCase();
                    
                    // Get lab_id from first test
                    int labId = 0;
                    if (selectedTests.size() > 0) {
                        int firstTestId = selectedTests.get(0).getAsInt();
                        ps = con.prepareStatement("SELECT lab_id FROM lab_tests WHERE id = ?");
                        ps.setInt(1, firstTestId);
                        rs = ps.executeQuery();
                        if (rs.next()) {
                            labId = rs.getInt("lab_id");
                        }
                        rs.close();
                        ps.close();
                    }
                    
                    String priority = "normal";
                    String instructions = "Lab tests requested by Dr. " + doctorName + " during appointment #" + appointmentId;
                    
                    // INSERT INTO lab_requests
                    String insertRequest = 
                        "INSERT INTO lab_requests " +
                        "(request_id, hospital_id, lab_id, patient_id, status, priority, instructions, created_by, requested_date) " +
                        "VALUES (?, ?, ?, ?, 'requested', ?, ?, ?, NOW())";
                    
                    ps = con.prepareStatement(insertRequest, Statement.RETURN_GENERATED_KEYS);
                    ps.setString(1, requestId);
                    ps.setInt(2, hospitalId);
                    ps.setInt(3, labId);
                    ps.setInt(4, patientId);
                    ps.setString(5, priority);
                    ps.setString(6, instructions);
                    ps.setInt(7, doctorId);
                    ps.executeUpdate();
                    
                    rs = ps.getGeneratedKeys();
                    int labRequestId = 0;
                    if (rs.next()) {
                        labRequestId = rs.getInt(1);
                    }
                    rs.close();
                    ps.close();
                    
                    System.out.println("Created lab request with ID: " + labRequestId + ", Request ID: " + requestId);
                    
                    // INSERT TESTS INTO lab_request_items
                    String insertItem = "INSERT INTO lab_request_items (lab_request_id, test_id) VALUES (?, ?)";
                    ps = con.prepareStatement(insertItem);
                    
                    for (int i = 0; i < selectedTests.size(); i++) {
                        int testId = selectedTests.get(i).getAsInt();
                        ps.setInt(1, labRequestId);
                        ps.setInt(2, testId);
                        ps.addBatch();
                        System.out.println("Added test ID: " + testId + " to batch");
                    }
                    
                    int[] batchResults = ps.executeBatch();
                    System.out.println("Inserted " + batchResults.length + " lab request items");
                    ps.close();
                }

                // 3. Update appointment status
                if (status != null && !status.isEmpty()) {
                    ps = con.prepareStatement(
                            "UPDATE appointments SET status = ? WHERE id = ?");
                    ps.setString(1, status);
                    ps.setInt(2, appointmentId);
                    int updated = ps.executeUpdate();
                    System.out.println("Updated appointment status, rows affected: " + updated);
                    ps.close();
                }

                con.commit();
                
                // Create final copies for thread
                final Connection finalCon = con;
                final int finalDoctorId = doctorId;
                final String finalPatientEmail = patientEmail;
                final String finalPatientName = patientName;
                final String finalDoctorName = doctorName;
                final String finalDoctorSpecialization = doctorSpecialization;
                final String finalDoctorEmail = doctorEmail;
                final String finalHospitalName = hospitalName;
                final String finalPrescriptionText = prescriptionText;
                final String finalDiagnosis = diagnosis;
                final String finalFollowUpDate = followUpDate;
                final String finalAdvice = advice;
                final List<String> finalTestNames = new ArrayList<>(testNames);
                final List<String> finalLabNames = new ArrayList<>(labNames);
                final Map<String, String> finalVitals = new HashMap<>(vitals);
                final int finalPrescriptionId = prescriptionId;
                final String finalPatientAge = patientAge;
                final String finalPatientGender = patientGender;
                final String finalAppointmentDate = appointmentDate;
                
                // Send emails in background thread
                new Thread(() -> {
                    try {
                        // Send email to patient
                        if (finalPatientEmail != null && !finalPatientEmail.isEmpty()) {
                            sendPatientAppointmentCompleteEmail(
                                finalPatientEmail, finalPatientName, finalDoctorName,
                                finalDoctorSpecialization, finalHospitalName, finalPrescriptionText,
                                finalDiagnosis, finalFollowUpDate, finalAdvice,
                                finalTestNames, finalLabNames, finalVitals, finalPrescriptionId
                            );
                        }
                        
                        // Send email to doctor
                        if (finalDoctorEmail != null && !finalDoctorEmail.isEmpty()) {
                            sendDoctorAppointmentSummaryEmail(
                                finalDoctorEmail, finalDoctorName, finalPatientName,
                                finalPatientAge, finalPatientGender, finalHospitalName,
                                finalPrescriptionText, finalDiagnosis, finalFollowUpDate,
                                finalTestNames, finalPrescriptionId
                            );
                        }
                        
                        System.out.println("Appointment completion emails sent successfully");
                    } catch (Exception e) {
                        System.err.println("Failed to send emails: " + e.getMessage());
                        e.printStackTrace();
                    }
                }).start();
                
                jsonResponse.addProperty("success", true);
                jsonResponse.addProperty("message", "Prescription and lab requests saved successfully.");
                jsonResponse.addProperty("prescriptionId", prescriptionId);
                System.out.println("Transaction committed successfully");

            } catch (Exception ex) {
                System.err.println("Error in transaction, rolling back...");
                ex.printStackTrace();
                if (con != null) {
                    try {
                        con.rollback();
                    } catch (Exception e) {
                        e.printStackTrace();
                    }
                }
                throw ex;
            }

        } catch (Exception e) {
            System.err.println("Error in servlet: " + e.getMessage());
            e.printStackTrace();
            jsonResponse.addProperty("success", false);
            jsonResponse.addProperty("message", e.getMessage());
        } finally {
            try {
                if (rs != null) rs.close();
                if (ps != null) ps.close();
                if (con != null) {
                    con.setAutoCommit(true);
                    con.close();
                    System.out.println("Database connection closed");
                }
            } catch (Exception e) {
                e.printStackTrace();
            }
        }

        out.print(jsonResponse.toString());
        System.out.println("Response: " + jsonResponse.toString());
        System.out.println("=== SavePrescriptionMobileServlet END ===");
    }
    
    private void sendPatientAppointmentCompleteEmail(String patientEmail, String patientName,
                                                     String doctorName, String specialization,
                                                     String hospitalName, String prescription,
                                                     String diagnosis, String followUpDate,
                                                     String advice, List<String> testNames,
                                                     List<String> labNames,
                                                     Map<String, String> vitals,
                                                     int prescriptionId) {
        try {
            Message message = new MimeMessage(mailSession);
            message.setFrom(new InternetAddress(EMAIL_USERNAME, "CareSuite Hospital"));
            message.setRecipients(Message.RecipientType.TO, InternetAddress.parse(patientEmail));
            message.setSubject("Appointment Completed - Medical Summary & Prescription");
            
            String htmlContent = createPatientEmailTemplate(
                patientName, doctorName, specialization, hospitalName,
                prescription, diagnosis, followUpDate, advice,
                testNames, labNames, vitals, prescriptionId
            );
            
            message.setContent(htmlContent, "text/html; charset=utf-8");
            Transport.send(message);
            System.out.println("Patient email sent to: " + patientEmail);
            
        } catch (Exception e) {
            System.err.println("Failed to send patient email: " + e.getMessage());
        }
    }
    
    private void sendDoctorAppointmentSummaryEmail(String doctorEmail, String doctorName,
                                                   String patientName, String age,
                                                   String gender, String hospitalName,
                                                   String prescription, String diagnosis,
                                                   String followUpDate, List<String> testNames,
                                                   int prescriptionId) {
        try {
            Message message = new MimeMessage(mailSession);
            message.setFrom(new InternetAddress(EMAIL_USERNAME, "CareSuite Hospital"));
            message.setRecipients(Message.RecipientType.TO, InternetAddress.parse(doctorEmail));
            message.setSubject("Appointment Summary - " + patientName);
            
            String htmlContent = createDoctorEmailTemplate(
                doctorName, patientName, age, gender, hospitalName,
                prescription, diagnosis, followUpDate, testNames, prescriptionId
            );
            
            message.setContent(htmlContent, "text/html; charset=utf-8");
            Transport.send(message);
            System.out.println("Doctor email sent to: " + doctorEmail);
            
        } catch (Exception e) {
            System.err.println("Failed to send doctor email: " + e.getMessage());
        }
    }
    
    private String createPatientEmailTemplate(String patientName, String doctorName,
                                             String specialization, String hospitalName,
                                             String prescription, String diagnosis,
                                             String followUpDate, String advice,
                                             List<String> testNames, List<String> labNames,
                                             Map<String, String> vitals, int prescriptionId) {
        
        StringBuilder labTestSection = new StringBuilder();
        if (!testNames.isEmpty()) {
            labTestSection.append("<div class=\"lab-section\" style=\"background: #fff3e6; border-radius: 10px; padding: 20px; margin: 20px 0; border-left: 4px solid #ff9800;\">")
                        .append("<h3 style=\"color: #e65100; margin-bottom: 15px;\">")
                        .append("🧪 Lab Tests Recommended</h3>")
                        .append("<p style=\"color: #bf360c; font-weight: 600; margin-bottom: 10px;\">")
                        .append("⚠️ IMPORTANT: Please complete these tests before your next visit</p>");
            
            labTestSection.append("<div style=\"background: white; padding: 15px; border-radius: 8px; margin: 15px 0;\">");
            for (String test : testNames) {
                labTestSection.append("<div style=\"display: flex; align-items: center; padding: 10px 0; border-bottom: 1px solid #ffccbc;\">")
                            .append("<span style=\"color: #4caf50; margin-right: 10px;\">✓</span>")
                            .append("<span style=\"font-weight: 500;\">").append(escapeHtml(test)).append("</span>")
                            .append("</div>");
            }
            labTestSection.append("</div>");
            
            if (!labNames.isEmpty()) {
                labTestSection.append("<div style=\"background: #e8f5e9; padding: 12px; border-radius: 6px; margin-top: 15px;\">")
                            .append("<p style=\"margin: 0; color: #2e7d32;\">")
                            .append("<strong>📍 Testing Location:</strong> ")
                            .append(escapeHtml(labNames.get(0)))
                            .append("</p></div>");
            }
            
            labTestSection.append("<div class=\"reminder\" style=\"background: #fce4ec; padding: 15px; border-radius: 8px; margin-top: 20px; border-left: 4px solid #e91e63;\">")
                        .append("<h4 style=\"color: #c2185b; margin-bottom: 10px;\">")
                        .append("🔔 Reminder</h4>")
                        .append("<ul style=\"margin: 0; padding-left: 20px; color: #880e4f;\">")
                        .append("<li>Complete tests within 3 days</li>")
                        .append("<li>Bring your ID and this email to the lab</li>")
                        .append("<li>Fasting required for 8-12 hours for blood tests</li>")
                        .append("<li>Results will be shared with your doctor</li>")
                        .append("</ul></div></div>");
        }
        
        StringBuilder vitalsSection = new StringBuilder();
        if (vitals != null && !vitals.isEmpty()) {
            vitalsSection.append("<div class=\"vitals-summary\" style=\"background: #e3f2fd; border-radius: 10px; padding: 20px; margin: 20px 0; border-left: 4px solid #2196f3;\">")
                        .append("<h3 style=\"color: #1565c0; margin-bottom: 15px;\">")
                        .append("❤️ Recorded Vital Signs</h3>")
                        .append("<div style=\"display: grid; grid-template-columns: repeat(auto-fit, minmax(200px, 1fr)); gap: 15px;\">");
            
            if (vitals.containsKey("blood_pressure") && vitals.get("blood_pressure") != null) {
                vitalsSection.append("<div style=\"background: white; padding: 15px; border-radius: 8px;\">")
                            .append("<div style=\"font-size: 14px; color: #666;\">Blood Pressure</div>")
                            .append("<div style=\"font-size: 18px; font-weight: 700; color: #2196f3;\">")
                            .append(escapeHtml(vitals.get("blood_pressure"))).append(" <small style=\"color: #999;\">mmHg</small></div></div>");
            }
            
            if (vitals.containsKey("sugar_level") && vitals.get("sugar_level") != null) {
                vitalsSection.append("<div style=\"background: white; padding: 15px; border-radius: 8px;\">")
                            .append("<div style=\"font-size: 14px; color: #666;\">Blood Sugar</div>")
                            .append("<div style=\"font-size: 18px; font-weight: 700; color: #2196f3;\">")
                            .append(escapeHtml(vitals.get("sugar_level"))).append(" <small style=\"color: #999;\">mg/dL</small></div></div>");
            }
            
            if (vitals.containsKey("weight") && vitals.get("weight") != null) {
                vitalsSection.append("<div style=\"background: white; padding: 15px; border-radius: 8px;\">")
                            .append("<div style=\"font-size: 14px; color: #666;\">Weight</div>")
                            .append("<div style=\"font-size: 18px; font-weight: 700; color: #2196f3;\">")
                            .append(escapeHtml(vitals.get("weight"))).append(" <small style=\"color: #999;\">kg</small></div></div>");
            }
            
            if (vitals.containsKey("height") && vitals.get("height") != null) {
                vitalsSection.append("<div style=\"background: white; padding: 15px; border-radius: 8px;\">")
                            .append("<div style=\"font-size: 14px; color: #666;\">Height</div>")
                            .append("<div style=\"font-size: 18px; font-weight: 700; color: #2196f3;\">")
                            .append(escapeHtml(vitals.get("height"))).append(" <small style=\"color: #999;\">cm</small></div></div>");
            }
            
            vitalsSection.append("</div></div>");
        }
        
        String followUpSection = "";
        if (followUpDate != null && !followUpDate.isEmpty()) {
            followUpSection = "<div class=\"followup-section\" style=\"background: #e8f5e9; border-radius: 10px; padding: 20px; margin: 20px 0; border-left: 4px solid #4caf50;\">" +
                            "<h3 style=\"color: #2e7d32; margin-bottom: 10px;\">" +
                            "📅 Follow-up Appointment</h3>" +
                            "<p style=\"margin: 0; font-size: 16px; color: #388e3c;\">" +
                            "<strong>Date:</strong> " + escapeHtml(followUpDate) + "</p>" +
                            "<p style=\"margin-top: 10px; color: #1b5e20;\">" +
                            "ℹ️ Please confirm your availability 2 days before the appointment</p>" +
                            "</div>";
        }
        
        String pharmacySection = "<div class=\"pharmacy-section\" style=\"background: #e8f5e9; border-radius: 10px; padding: 25px; margin: 25px 0; border-left: 4px solid #4CAF50;\">" +
                               "<h3 style=\"color: #2e7d32; margin-bottom: 15px; font-size: 22px;\">" +
                               "💊 Pharmacy Instructions</h3>" +
                               "<div style=\"background: white; padding: 20px; border-radius: 8px; margin-bottom: 20px;\">" +
                               "<div style=\"text-align: center; padding: 15px; background: linear-gradient(135deg, #4CAF50, #45a049); color: white; border-radius: 8px; margin-bottom: 20px;\">" +
                               "<h4 style=\"margin: 0 0 10px 0; font-size: 20px;\">" +
                               "🆔 Your Prescription ID</h4>" +
                               "<div style=\"font-size: 28px; font-weight: 800; letter-spacing: 3px; background: white; color: #4CAF50; " +
                               "padding: 10px 20px; border-radius: 8px; display: inline-block; margin: 10px 0;\">" +
                               "RX-" + String.format("%06d", prescriptionId) + "</div>" +
                               "<p style=\"margin: 10px 0 0 0; opacity: 0.9; font-size: 14px;\">Valid for 30 days from today</p>" +
                               "</div>" +
                               "<h4 style=\"color: #37474f; margin-bottom: 15px; font-size: 18px;\">" +
                               "🏪 How to Get Your Medicines</h4>" +
                               "<div style=\"display: flex; align-items: center; padding: 12px; background: #f8f9fa; border-radius: 6px; margin-bottom: 10px;\">" +
                               "<div style=\"background: #4CAF50; color: white; width: 30px; height: 30px; " +
                               "border-radius: 50%; display: flex; align-items: center; justify-content: center; margin-right: 15px;\">1</div>" +
                               "<div><strong>Visit any pharmacy:</strong> Show this email or mention your Prescription ID</div>" +
                               "</div>" +
                               "<div style=\"display: flex; align-items: center; padding: 12px; background: #f8f9fa; border-radius: 6px; margin-bottom: 10px;\">" +
                               "<div style=\"background: #4CAF50; color: white; width: 30px; height: 30px; " +
                               "border-radius: 50%; display: flex; align-items: center; justify-content: center; margin-right: 15px;\">2</div>" +
                               "<div><strong>Share your Prescription ID:</strong> Tell the pharmacist: <code style=\"background: #e0e0e0; padding: 2px 8px; border-radius: 4px; font-weight: bold;\">RX-" + String.format("%06d", prescriptionId) + "</code></div>" +
                               "</div>" +
                               "<div style=\"display: flex; align-items: center; padding: 12px; background: #f8f9fa; border-radius: 6px; margin-bottom: 10px;\">" +
                               "<div style=\"background: #4CAF50; color: white; width: 30px; height: 30px; " +
                               "border-radius: 50%; display: flex; align-items: center; justify-content: center; margin-right: 15px;\">3</div>" +
                               "<div><strong>Show your ID proof:</strong> Carry any government-issued photo ID</div>" +
                               "</div>" +
                               "<div style=\"display: flex; align-items: center; padding: 12px; background: #f8f9fa; border-radius: 6px;\">" +
                               "<div style=\"background: #4CAF50; color: white; width: 30px; height: 30px; " +
                               "border-radius: 50%; display: flex; align-items: center; justify-content: center; margin-right: 15px;\">4</div>" +
                               "<div><strong>Collect your medicines:</strong> Pharmacist will dispense as prescribed</div>" +
                               "</div>" +
                               "</div>" +
                               "<div style=\"background: #fff3cd; padding: 15px; border-radius: 8px; margin-top: 15px;\">" +
                               "<h5 style=\"color: #856404; margin-bottom: 10px;\">" +
                               "⚠️ Important Pharmacy Notes</h5>" +
                               "<ul style=\"margin: 0; padding-left: 20px; color: #664d03;\">" +
                               "<li>This prescription is valid for 30 days from today's date</li>" +
                               "<li>Keep a copy of this email for your records</li>" +
                               "<li>If you face any issues, call our pharmacy helpline: +1 (555) 987-6543</li>" +
                               "</ul></div></div>";
        
        return "<!DOCTYPE html>" +
               "<html lang=\"en\">" +
               "<head><meta charset=\"UTF-8\"><meta name=\"viewport\" content=\"width=device-width, initial-scale=1.0\">" +
               "<style>" +
               "body{font-family:'Segoe UI',Tahoma,Geneva,Verdana,sans-serif;line-height:1.6;color:#333;background:#f5f7fa;padding:20px;}" +
               ".container{max-width:700px;margin:0 auto;background:white;border-radius:15px;overflow:hidden;box-shadow:0 10px 30px rgba(0,0,0,0.1);}" +
               ".header{background:linear-gradient(135deg,#8CB369,#5B8C5A);color:white;padding:30px;text-align:center;}" +
               ".content{padding:30px;}" +
               "</style>" +
               "</head>" +
               "<body>" +
               "<div class=\"container\">" +
               "<div class=\"header\">" +
               "<h1>✓ Appointment Completed</h1>" +
               "<p>Your medical consultation has been successfully completed</p>" +
               "</div>" +
               "<div class=\"content\">" +
               "<p>Dear <strong>" + escapeHtml(patientName) + "</strong>,</p>" +
               "<p>Your appointment with <strong>Dr. " + escapeHtml(doctorName) + " (" + escapeHtml(specialization) + ")</strong> " +
               "at <strong>" + escapeHtml(hospitalName) + "</strong> has been completed. Here's your medical summary:</p>" +
               "<div style=\"background:#f8f9ff;border-radius:10px;padding:25px;margin:25px 0;border-left:4px solid #8CB369;\">" +
               "<h2 style=\"color:#8CB369;\">📋 Medical Summary</h2>" +
               "<div style=\"margin-bottom:20px;\">" +
               "<h3 style=\"color:#2c3e50;margin-bottom:10px;\">🩺 Diagnosis</h3>" +
               "<div style=\"background:white;padding:15px;border-radius:8px;border:1px solid #e0e0e0;\">" +
               "<p style=\"margin:0;color:#37474f;\">" + (diagnosis != null ? escapeHtml(diagnosis) : "No specific diagnosis recorded") + "</p>" +
               "</div></div>" +
               "<div style=\"margin-bottom:20px;\">" +
               "<h3 style=\"color:#2c3e50;margin-bottom:10px;\">💊 Prescription</h3>" +
               "<div style=\"background:white;padding:15px;border-radius:8px;border:1px solid #e0e0e0;font-family:'Courier New',monospace;\">" +
               "<pre style=\"margin:0;white-space:pre-wrap;color:#37474f;\">" + (prescription != null ? escapeHtml(prescription) : "No prescription provided") + "</pre>" +
               "</div></div>" +
               ((advice != null && !advice.isEmpty()) ? 
               "<div style=\"margin-bottom:20px;\">" +
               "<h3 style=\"color:#2c3e50;margin-bottom:10px;\">📝 Medical Advice</h3>" +
               "<div style=\"background:#e8f5e9;padding:15px;border-radius:8px;\">" +
               "<p style=\"margin:0;color:#2e7d32;\">" + escapeHtml(advice) + "</p>" +
               "</div></div>" : "") +
               "</div>" +
               vitalsSection.toString() +
               pharmacySection +
               labTestSection.toString() +
               followUpSection +
               "<div class=\"important-notes\" style=\"background:#fff3cd;border-radius:10px;padding:20px;margin:25px 0;border-left:4px solid #ffc107;\">" +
               "<h3 style=\"color:#856404;margin-bottom:15px;\">⚠️ Important Instructions</h3>" +
               "<ul style=\"margin:0;padding-left:20px;color:#664d03;\">" +
               "<li>Take medications as prescribed by the doctor</li>" +
               "<li>Follow the medical advice strictly</li>" +
               "<li>Keep your Prescription ID (RX-" + String.format("%06d", prescriptionId) + ") safe</li>" +
               "<li>Contact emergency services if condition worsens</li>" +
               "<li>Keep this email for future reference</li>" +
               "</ul></div>" +
               "</div>" +
               "<div style=\"background:#f8f9fa;padding:25px 30px;text-align:center;color:#666;border-top:1px solid #e0e0e0;\">" +
               "<p style=\"margin:0 0 10px 0;\"><strong>CareSuite Healthcare Management System</strong></p>" +
               "<p style=\"margin:0 0 15px 0;font-size:14px;\">For any queries, contact: 📧 support@caresuite.com | 📞 +1 (555) 123-4567</p>" +
               "<p style=\"margin:0;font-size:12px;color:#999;\">Prescription ID: RX-" + String.format("%06d", prescriptionId) + " | Valid until: " + 
               new java.text.SimpleDateFormat("dd MMM yyyy").format(new Date(System.currentTimeMillis() + 30L * 24 * 60 * 60 * 1000)) + "</p>" +
               "</div></div></body></html>";
    }
    
    private String createDoctorEmailTemplate(String doctorName, String patientName,
                                            String age, String gender, String hospitalName,
                                            String prescription, String diagnosis,
                                            String followUpDate, List<String> testNames,
                                            int prescriptionId) {
        
        StringBuilder labSection = new StringBuilder();
        if (!testNames.isEmpty()) {
            labSection.append("<div style=\"background: #e8f5e9; border-radius: 8px; padding: 15px; margin: 15px 0;\">")
                     .append("<p style=\"margin: 0; color: #2e7d32; font-weight: 600;\">")
                     .append("🧪 Lab Tests Prescribed: ")
                     .append(String.join(", ", testNames))
                     .append("</p></div>");
        }
        
        return "<!DOCTYPE html>" +
               "<html lang=\"en\">" +
               "<head><meta charset=\"UTF-8\"><meta name=\"viewport\" content=\"width=device-width, initial-scale=1.0\">" +
               "<style>" +
               "body{font-family:'Segoe UI',Tahoma,Geneva,Verdana,sans-serif;line-height:1.6;color:#333;background:#f5f7fa;padding:20px;}" +
               ".container{max-width:700px;margin:0 auto;background:white;border-radius:15px;overflow:hidden;box-shadow:0 10px 30px rgba(0,0,0,0.1);}" +
               ".header{background:linear-gradient(135deg,#4a6fa5,#2c5282);color:white;padding:30px;text-align:center;}" +
               ".content{padding:30px;}" +
               "</style>" +
               "</head>" +
               "<body>" +
               "<div class=\"container\">" +
               "<div class=\"header\">" +
               "<h1>👨‍⚕️ Appointment Summary</h1>" +
               "<p>Doctor's appointment completion confirmation</p>" +
               "</div>" +
               "<div class=\"content\">" +
               "<p>Dear <strong>Dr. " + escapeHtml(doctorName) + "</strong>,</p>" +
               "<p>You have successfully completed an appointment. Here are the details:</p>" +
               "<div class=\"patient-info\" style=\"background:#f0f7ff;border-radius:10px;padding:20px;margin:20px 0;\">" +
               "<h3 style=\"color:#2c5282;margin-bottom:15px;\">👤 Patient Information</h3>" +
               "<div style=\"display:grid;grid-template-columns:repeat(auto-fit,minmax(200px,1fr));gap:15px;\">" +
               "<div><strong>Patient:</strong> " + escapeHtml(patientName) + "</div>" +
               "<div><strong>Age/Gender:</strong> " + escapeHtml(age) + " / " + escapeHtml(gender) + "</div>" +
               "<div><strong>Hospital:</strong> " + escapeHtml(hospitalName) + "</div>" +
               "<div><strong>Prescription ID:</strong> RX-" + String.format("%06d", prescriptionId) + "</div>" +
               "<div><strong>Appointment Date:</strong> " + new java.sql.Date(System.currentTimeMillis()) + "</div>" +
               "</div></div>" +
               "<div class=\"prescription-summary\" style=\"margin:25px 0;\">" +
               "<h3 style=\"color:#2c3e50;margin-bottom:15px;\">💊 Prescription Summary</h3>" +
               "<div style=\"background:#f8f9fa;padding:15px;border-radius:8px;border:1px solid #e0e0e0;\">" +
               "<pre style=\"margin:0;white-space:pre-wrap;color:#37474f;font-size:14px;\">" +
               (prescription != null && prescription.length() > 200 ? escapeHtml(prescription.substring(0, 200)) + "..." : escapeHtml(prescription)) +
               "</pre></div>" +
               labSection.toString() +
               "</div>" +
               "<div style=\"margin:25px 0;\">" +
               "<h3 style=\"color:#2c3e50;margin-bottom:15px;\">🩺 Diagnosis</h3>" +
               "<div style=\"background:#e8f5e9;padding:15px;border-radius:8px;\">" +
               "<p style=\"margin:0;color:#2e7d32;\">" + (diagnosis != null ? escapeHtml(diagnosis) : "Diagnosis recorded") + "</p>" +
               "</div></div>" +
               ((followUpDate != null && !followUpDate.isEmpty()) ? 
               "<div style=\"background:#fff3e0;border-radius:8px;padding:15px;margin:20px 0;\">" +
               "<p style=\"margin:0;color:#e65100;\">" +
               "📅 <strong>Follow-up scheduled:</strong> " + escapeHtml(followUpDate) + "</p></div>" : "") +
               "<div style=\"text-align:center;margin-top:30px;padding-top:20px;border-top:1px solid #e0e0e0;\">" +
               "<p style=\"color:#666;font-size:14px;\">This appointment has been marked as completed in the system.</p>" +
               "<p style=\"color:#999;font-size:12px;margin-top:15px;\">Prescription ID: RX-" + String.format("%06d", prescriptionId) + " | Generated on: " + new java.util.Date() + "</p>" +
               "</div>" +
               "</div>" +
               "<div style=\"background:#f8f9fa;padding:25px 30px;text-align:center;color:#666;border-top:1px solid #e0e0e0;\">" +
               "<p style=\"margin:0 0 10px 0;\"><strong>CareSuite - Doctor Portal</strong></p>" +
               "<p style=\"margin:0;font-size:12px;color:#999;\">For support, contact: doctor-support@caresuite.com</p>" +
               "</div></div></body></html>";
    }
    
    private String escapeHtml(String input) {
        if (input == null) return "";
        return input.replace("&", "&amp;")
                    .replace("<", "&lt;")
                    .replace(">", "&gt;")
                    .replace("\"", "&quot;")
                    .replace("'", "&#39;");
    }
}