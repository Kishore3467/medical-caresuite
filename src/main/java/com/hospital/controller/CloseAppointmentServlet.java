package com.hospital.controller;

import java.io.IOException;
import java.io.UnsupportedEncodingException;
import java.sql.*;
import java.util.*;
import java.util.Date;

import jakarta.mail.*;
import jakarta.mail.internet.*;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/CloseAppointmentServlet")
public class CloseAppointmentServlet extends HttpServlet {
    
    // Email configuration
    private static final String SMTP_HOST = "smtp.gmail.com";
    private static final String SMTP_PORT = "587";
    private static final String EMAIL_USERNAME = "devopstrioglobal@gmail.com";
    private static final String EMAIL_PASSWORD = "mdki ibrw zbas essn";
    
    private Session mailSession;
    
    @Override
    public void init() throws ServletException {
        super.init();
        Properties props = new Properties();
        props.put("mail.smtp.auth", "true");
        props.put("mail.smtp.starttls.enable", "true");
        props.put("mail.smtp.host", SMTP_HOST);
        props.put("mail.smtp.port", SMTP_PORT);
        
        mailSession = Session.getInstance(props, new jakarta.mail.Authenticator() {
            protected PasswordAuthentication getPasswordAuthentication() {
                return new PasswordAuthentication(EMAIL_USERNAME, EMAIL_PASSWORD);
            }
        });
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            int appointmentId = Integer.parseInt(request.getParameter("appointment_id"));
            int doctorId = Integer.parseInt(request.getParameter("doctor_id"));
            int patientId = Integer.parseInt(request.getParameter("patient_id"));
            int hospitalId = Integer.parseInt(request.getParameter("hospital_id"));
            String prescriptionText = request.getParameter("prescription");
            String selectedTests = request.getParameter("selected_tests");
            String diagnosis = request.getParameter("diagnosis");
            String followUpDate = request.getParameter("follow_up_date");
            String advice = request.getParameter("medical_advice");

            Class.forName("com.mysql.cj.jdbc.Driver");
            con = DriverManager.getConnection(
                "jdbc:mysql://findmyflat-db-poc.mysql.database.azure.com:3306/mediconnect" +
                "?useSSL=true&requireSSL=true&verifyServerCertificate=false&allowPublicKeyRetrieval=true",
                "fmfadmin",
                "@Azure#2025Db!"
            );

            Map<String, String> patientInfo = getPatientDetails(con, patientId);
            Map<String, String> doctorInfo = getDoctorDetails(con, doctorId);
            Map<String, String> hospitalInfo = getHospitalDetails(con, hospitalId);
            
            con.setAutoCommit(false);
            int prescriptionId = 0;

            String checkSql = "SELECT id FROM prescriptions WHERE appointment_id = ?";
            ps = con.prepareStatement(checkSql);
            ps.setInt(1, appointmentId);
            rs = ps.executeQuery();

            if (rs.next()) {
                prescriptionId = rs.getInt("id");
                String updateSql = "UPDATE prescriptions SET prescription=?, doctor_id=?, patient_id=?, " +
                                  "hospital_id=?, diagnosis=?, follow_up_date=?, advice=? WHERE appointment_id=?";
                ps = con.prepareStatement(updateSql);
                ps.setString(1, prescriptionText);
                ps.setInt(2, doctorId);
                ps.setInt(3, patientId);
                ps.setInt(4, hospitalId);
                ps.setString(5, diagnosis);
                ps.setString(6, followUpDate);
                ps.setString(7, advice);
                ps.setInt(8, appointmentId);
                ps.executeUpdate();
            } else {
                String insertSql = "INSERT INTO prescriptions (appointment_id, doctor_id, patient_id, hospital_id, " +
                                  "prescription, diagnosis, follow_up_date, advice) VALUES (?, ?, ?, ?, ?, ?, ?, ?)";
                ps = con.prepareStatement(insertSql, Statement.RETURN_GENERATED_KEYS);
                ps.setInt(1, appointmentId);
                ps.setInt(2, doctorId);
                ps.setInt(3, patientId);
                ps.setInt(4, hospitalId);
                ps.setString(5, prescriptionText);
                ps.setString(6, diagnosis);
                ps.setString(7, followUpDate);
                ps.setString(8, advice);
                ps.executeUpdate();
                
                ResultSet generatedKeys = ps.getGeneratedKeys();
                if (generatedKeys.next()) {
                    prescriptionId = generatedKeys.getInt(1);
                }
                generatedKeys.close();
            }

            List<String> testNames = new ArrayList<>();
            List<String> labNames = new ArrayList<>();

            if (selectedTests != null && !selectedTests.trim().isEmpty()) {
                String[] testIds = selectedTests.split(",");
                int labId = 0;
                
                PreparedStatement psLab = con.prepareStatement(
                    "SELECT lt.lab_id, lt.test_name, l.name AS lab_name " +
                    "FROM lab_tests lt " +
                    "JOIN laboratories l ON lt.lab_id = l.id " +
                    "WHERE lt.id = ?"
                );
                psLab.setInt(1, Integer.parseInt(testIds[0]));
                ResultSet rsLab = psLab.executeQuery();
                if (rsLab.next()) {
                    labId = rsLab.getInt("lab_id");
                    labNames.add(rsLab.getString("lab_name"));
                }
                rsLab.close();
                psLab.close();

                for (String testId : testIds) {
                    psLab = con.prepareStatement("SELECT test_name FROM lab_tests WHERE id = ?");
                    psLab.setInt(1, Integer.parseInt(testId));
                    rsLab = psLab.executeQuery();
                    if (rsLab.next()) {
                        testNames.add(rsLab.getString("test_name"));
                    }
                    rsLab.close();
                    psLab.close();
                }

                PreparedStatement psReq = con.prepareStatement(
                    "INSERT INTO lab_requests (request_id, hospital_id, lab_id, patient_id, created_by) " +
                    "VALUES (?, ?, ?, ?, ?)",
                    Statement.RETURN_GENERATED_KEYS
                );
                String requestId = "LAB-" + System.currentTimeMillis();
                psReq.setString(1, requestId);
                psReq.setInt(2, hospitalId);
                psReq.setInt(3, labId);
                psReq.setInt(4, patientId);
                psReq.setInt(5, doctorId);
                psReq.executeUpdate();

                ResultSet rsKey = psReq.getGeneratedKeys();
                int labRequestId = 0;
                if (rsKey.next()) {
                    labRequestId = rsKey.getInt(1);
                }
                rsKey.close();
                psReq.close();

                PreparedStatement psItem = con.prepareStatement(
                    "INSERT INTO lab_request_items (lab_request_id, test_id) VALUES (?, ?)"
                );
                for (String testId : testIds) {
                    psItem.setInt(1, labRequestId);
                    psItem.setInt(2, Integer.parseInt(testId));
                    psItem.addBatch();
                }
                psItem.executeBatch();
                psItem.close();
            }

            String statusSql = "UPDATE appointments SET status='completed' WHERE id=?";
            ps = con.prepareStatement(statusSql);
            ps.setInt(1, appointmentId);
            ps.executeUpdate();

            con.commit();

            final int finalPrescriptionId = prescriptionId;
            final List<String> finalTestNames = testNames;
            final List<String> finalLabNames = labNames;
            
            new Thread(() -> {
                try {
                    sendPatientAppointmentCompleteEmail(
                        patientInfo.get("email"), patientInfo.get("name"),
                        doctorInfo.get("name"), doctorInfo.get("specialization"),
                        hospitalInfo.get("name"), prescriptionText, diagnosis,
                        followUpDate, advice, finalTestNames, finalLabNames, finalPrescriptionId
                    );
                    
                    sendDoctorAppointmentSummaryEmail(
                        doctorInfo.get("email"), doctorInfo.get("name"),
                        patientInfo.get("name"), patientInfo.get("age"),
                        patientInfo.get("gender"), hospitalInfo.get("name"),
                        prescriptionText, diagnosis, followUpDate, finalTestNames, finalPrescriptionId
                    );
                    
                    System.out.println("Appointment completion emails sent successfully");
                } catch (Exception e) {
                    System.err.println("Failed to send emails: " + e.getMessage());
                }
            }).start();

            response.sendRedirect("doctorDashboard.jsp?msg=Appointment closed successfully&email_sent=true");

        } catch (Exception e) {
            try { if (con != null) con.rollback(); } catch (SQLException ignored) {}
            e.printStackTrace();
            response.sendRedirect("doctorDashboard.jsp?error=Failed to close appointment: " + e.getMessage());
        } finally {
            try { if (rs != null) rs.close(); } catch (Exception ignored) {}
            try { if (ps != null) ps.close(); } catch (Exception ignored) {}
            try { if (con != null) con.close(); } catch (Exception ignored) {}
        }
    }
    
    private Map<String, String> getPatientDetails(Connection con, int patientId) throws SQLException {
        Map<String, String> details = new HashMap<>();
        String query = "SELECT u.name, u.email, p.age, p.gender FROM users u " +
                      "JOIN patients p ON u.id = p.user_id WHERE p.id = ?";
        try (PreparedStatement ps = con.prepareStatement(query)) {
            ps.setInt(1, patientId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    details.put("name", rs.getString("name"));
                    details.put("email", rs.getString("email"));
                    details.put("age", rs.getString("age"));
                    details.put("gender", rs.getString("gender"));
                }
            }
        }
        return details;
    }
    
    private Map<String, String> getDoctorDetails(Connection con, int doctorId) throws SQLException {
        Map<String, String> details = new HashMap<>();
        String query = "SELECT name, email, specialization FROM doctors WHERE id = ?";
        try (PreparedStatement ps = con.prepareStatement(query)) {
            ps.setInt(1, doctorId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    details.put("name", rs.getString("name"));
                    details.put("email", rs.getString("email"));
                    details.put("specialization", rs.getString("specialization"));
                }
            }
        }
        return details;
    }
    
    private Map<String, String> getHospitalDetails(Connection con, int hospitalId) throws SQLException {
        Map<String, String> details = new HashMap<>();
        String query = "SELECT name FROM hospitals WHERE id = ?";
        try (PreparedStatement ps = con.prepareStatement(query)) {
            ps.setInt(1, hospitalId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    details.put("name", rs.getString("name"));
                }
            }
        }
        return details;
    }
    
    private void sendPatientAppointmentCompleteEmail(String patientEmail, String patientName,
                                                     String doctorName, String specialization,
                                                     String hospitalName, String prescription,
                                                     String diagnosis, String followUpDate,
                                                     String advice, List<String> testNames,
                                                     List<String> labNames,
                                                     int prescriptionId) throws MessagingException {
        
        Message message = new MimeMessage(mailSession);
        try {
			message.setFrom(new InternetAddress(EMAIL_USERNAME, "CareSuite Healthcare"));
		} catch (UnsupportedEncodingException | MessagingException e) {
			// TODO Auto-generated catch block
			e.printStackTrace();
		}
        message.setRecipients(Message.RecipientType.TO, InternetAddress.parse(patientEmail));
        message.setSubject("Appointment Completed - Medical Summary & Prescription");
        
        String htmlContent = createPatientEmailTemplate(
            patientName, doctorName, specialization, hospitalName,
            prescription, diagnosis, followUpDate, advice,
            testNames, labNames, prescriptionId
        );
        
        message.setContent(htmlContent, "text/html; charset=utf-8");
        Transport.send(message);
    }
    
    private void sendDoctorAppointmentSummaryEmail(String doctorEmail, String doctorName,
                                                   String patientName, String age,
                                                   String gender, String hospitalName,
                                                   String prescription, String diagnosis,
                                                   String followUpDate, List<String> testNames,
                                                   int prescriptionId) throws MessagingException {
        
        Message message = new MimeMessage(mailSession);
        try {
			message.setFrom(new InternetAddress(EMAIL_USERNAME, "CareSuite Healthcare"));
		} catch (UnsupportedEncodingException | MessagingException e) {
			// TODO Auto-generated catch block
			e.printStackTrace();
		}
        message.setRecipients(Message.RecipientType.TO, InternetAddress.parse(doctorEmail));
        message.setSubject("Appointment Summary - " + patientName);
        
        String htmlContent = createDoctorEmailTemplate(
            doctorName, patientName, age, gender, hospitalName,
            prescription, diagnosis, followUpDate, testNames, prescriptionId
        );
        
        message.setContent(htmlContent, "text/html; charset=utf-8");
        Transport.send(message);
    }
    
    private String createPatientEmailTemplate(String patientName, String doctorName,
                                             String specialization, String hospitalName,
                                             String prescription, String diagnosis,
                                             String followUpDate, String advice,
                                             List<String> testNames, List<String> labNames,
                                             int prescriptionId) {
        
        StringBuilder labTestSection = new StringBuilder();
        if (!testNames.isEmpty()) {
            labTestSection.append("<div style=\"background: #fff3e0; border-radius: 12px; padding: 20px; margin: 20px 0; border-left: 4px solid #ff9800;\">")
                        .append("<h3 style=\"color: #e65100; margin-bottom: 15px;\">🧪 Lab Tests Recommended</h3>");
            
            for (String test : testNames) {
                labTestSection.append("<div style=\"display: flex; align-items: center; padding: 8px 0;\">")
                            .append("<span style=\"color: #4caf50; margin-right: 10px;\">✓</span>")
                            .append("<span>").append(escapeHtml(test)).append("</span>")
                            .append("</div>");
            }
            
            if (!labNames.isEmpty()) {
                labTestSection.append("<div style=\"background: #e8f5e9; padding: 12px; border-radius: 8px; margin-top: 15px;\">")
                            .append("<p style=\"margin: 0; color: #2e7d32;\">")
                            .append("<strong>📍 Testing Location:</strong> ").append(escapeHtml(labNames.get(0)))
                            .append("</p></div>");
            }
            labTestSection.append("</div>");
        }
        
        String followUpSection = "";
        if (followUpDate != null && !followUpDate.isEmpty()) {
            followUpSection = "<div style=\"background: #e8f5e9; border-radius: 12px; padding: 20px; margin: 20px 0; border-left: 4px solid #4caf50;\">" +
                            "<h3 style=\"color: #2e7d32; margin-bottom: 10px;\">📅 Follow-up Appointment</h3>" +
                            "<p style=\"margin: 0; font-size: 16px;\"><strong>Date:</strong> " + escapeHtml(followUpDate) + "</p>" +
                            "</div>";
        }
        
        String pharmacySection = "<div style=\"background: #e8f5e9; border-radius: 12px; padding: 25px; margin: 25px 0; border-left: 4px solid #4caf50;\">" +
                               "<h3 style=\"color: #2e7d32; margin-bottom: 15px;\">💊 Pharmacy Instructions</h3>" +
                               "<div style=\"background: white; padding: 20px; border-radius: 8px; margin-bottom: 20px;\">" +
                               "<div style=\"text-align: center; padding: 15px; background: linear-gradient(135deg, #4caf50, #2e7d32); color: white; border-radius: 8px; margin-bottom: 20px;\">" +
                               "<h4 style=\"margin: 0 0 10px 0;\">Your Prescription ID</h4>" +
                               "<div style=\"font-size: 28px; font-weight: 800; letter-spacing: 3px; background: white; color: #4caf50; " +
                               "padding: 10px 20px; border-radius: 8px; display: inline-block;\">" +
                               "RX-" + String.format("%06d", prescriptionId) + "</div>" +
                               "</div>" +
                               "<div style=\"display: flex; align-items: center; padding: 10px 0;\"><div style=\"background: #4caf50; color: white; width: 28px; height: 28px; " +
                               "border-radius: 50%; display: inline-flex; align-items: center; justify-content: center; margin-right: 15px;\">1</div>" +
                               "<div>Visit any pharmacy with this Prescription ID</div></div>" +
                               "<div style=\"display: flex; align-items: center; padding: 10px 0;\"><div style=\"background: #4caf50; color: white; width: 28px; height: 28px; " +
                               "border-radius: 50%; display: inline-flex; align-items: center; justify-content: center; margin-right: 15px;\">2</div>" +
                               "<div>Share ID: <strong>RX-" + String.format("%06d", prescriptionId) + "</strong></div></div>" +
                               "<div style=\"display: flex; align-items: center; padding: 10px 0;\"><div style=\"background: #4caf50; color: white; width: 28px; height: 28px; " +
                               "border-radius: 50%; display: inline-flex; align-items: center; justify-content: center; margin-right: 15px;\">3</div>" +
                               "<div>Show valid ID proof and collect medicines</div></div>" +
                               "</div></div>";
        
        return "<!DOCTYPE html>" +
               "<html lang=\"en\">" +
               "<head><meta charset=\"UTF-8\"><meta name=\"viewport\" content=\"width=device-width, initial-scale=1.0\">" +
               "<title>Appointment Completed - CareSuite</title></head>" +
               "<body style=\"font-family: 'Segoe UI', Arial, sans-serif; line-height: 1.6; color: #111; background: #ffffff; margin: 0; padding: 20px;\">" +
               "<div style=\"max-width: 650px; margin: 0 auto; background: #ffffff;\">" +
               
               "<div style=\"padding: 20px 25px; display: flex; align-items: center; gap: 12px;\">" +
               "<img src=\"https://caresuite.devopstrio.co.uk/uploads/caresuite_logo.png\" alt=\"CareSuite\" style=\"max-height: 40px;\">" +
               "<span style=\"font-size: 20px; font-weight: 700; color: #2e7d32;\">CareSuite</span>" +
               "</div>" +
               
               "<div><img src=\"https://caresuite.devopstrio.co.uk/uploads/banner.png\" alt=\"CareSuite Banner\" style=\"width: 100%; height: auto; display: block;\"></div>" +
               
               "<div style=\"padding: 35px 25px;\">" +
               "<div style=\"font-size: 16px; margin-bottom: 20px;\">Hello " + escapeHtml(patientName) + ",</div>" +
               "<div style=\"font-size: 16px; margin-bottom: 35px; line-height: 1.6;\">" +
               "Your appointment with <strong>Dr. " + escapeHtml(doctorName) + " (" + escapeHtml(specialization) + ")</strong> " +
               "at <strong>" + escapeHtml(hospitalName) + "</strong> has been successfully completed.</div>" +
               
               "<div style=\"border: 1px solid #e0e0e0; border-radius: 12px; padding: 35px 20px; margin-bottom: 40px; text-align: center;\">" +
               "<div style=\"font-size: 12px; text-transform: uppercase; color: #111; margin-bottom: 25px;\">APPOINTMENT STATUS</div>" +
               "<div style=\"display: flex; justify-content: center; gap: 10px; margin-bottom: 20px; flex-wrap: wrap;\">" +
               "<div style=\"border: 1px solid #2e7d32; padding: 10px 15px; font-size: 24px; color: #2e7d32; border-radius: 2px;\">C</div>" +
               "<div style=\"border: 1px solid #2e7d32; padding: 10px 15px; font-size: 24px; color: #2e7d32; border-radius: 2px;\">O</div>" +
               "<div style=\"border: 1px solid #2e7d32; padding: 10px 15px; font-size: 24px; color: #2e7d32; border-radius: 2px;\">M</div>" +
               "<div style=\"border: 1px solid #2e7d32; padding: 10px 15px; font-size: 24px; color: #2e7d32; border-radius: 2px;\">P</div>" +
               "<div style=\"border: 1px solid #2e7d32; padding: 10px 15px; font-size: 24px; color: #2e7d32; border-radius: 2px;\">L</div>" +
               "<div style=\"border: 1px solid #2e7d32; padding: 10px 15px; font-size: 24px; color: #2e7d32; border-radius: 2px;\">E</div>" +
               "<div style=\"border: 1px solid #2e7d32; padding: 10px 15px; font-size: 24px; color: #2e7d32; border-radius: 2px;\">T</div>" +
               "<div style=\"border: 1px solid #2e7d32; padding: 10px 15px; font-size: 24px; color: #2e7d32; border-radius: 2px;\">E</div>" +
               "<div style=\"border: 1px solid #2e7d32; padding: 10px 15px; font-size: 24px; color: #2e7d32; border-radius: 2px;\">D</div>" +
               "</div>" +
               "<div style=\"font-size: 11px;\">Appointment <span style=\"color: #2e7d32; font-weight: 600;\">Completed</span> Successfully</div>" +
               "</div>" +
               
               "<div style=\"border: 1px solid #e0e0e0; border-radius: 12px; padding: 25px; margin-bottom: 30px;\">" +
               "<h3 style=\"color: #2e7d32; margin-bottom: 20px;\">📋 Medical Summary</h3>" +
               "<div style=\"padding: 12px 0; border-bottom: 1px solid #f0f0f0;\"><strong>🩺 Diagnosis:</strong><br>" + (diagnosis != null ? escapeHtml(diagnosis) : "No specific diagnosis recorded") + "</div>" +
               "<div style=\"padding: 12px 0; border-bottom: 1px solid #f0f0f0;\"><strong>💊 Prescription:</strong><br><pre style=\"white-space: pre-wrap; font-family: monospace; margin: 0;\">" + (prescription != null ? escapeHtml(prescription) : "No prescription provided") + "</pre></div>" +
               (advice != null && !advice.isEmpty() ? "<div style=\"padding: 12px 0;\"><strong>💡 Medical Advice:</strong><br>" + escapeHtml(advice) + "</div>" : "") +
               "</div>" +
               
               pharmacySection +
               labTestSection.toString() +
               followUpSection +
               
               "<div style=\"border: 1px solid #e0e0e0; border-radius: 4px; padding: 20px 25px; display: flex; align-items: center; margin-bottom: 30px;\">" +
               "<div style=\"margin-right: 20px;\"><img src=\"https://img.icons8.com/color/48/000000/error--v1.png\" alt=\"Warning\" width=\"30\"></div>" +
               "<div style=\"font-size: 11px; line-height: 1.5;\">" +
               "⚠ Important: Take medications as prescribed. Keep your Prescription ID (RX-" + String.format("%06d", prescriptionId) + ") safe. " +
               "Contact emergency services if condition worsens.</div>" +
               "</div>" +
               "</div>" +
               
               "<div style=\"padding: 40px 25px 30px; text-align: center; border-top: 1px solid #f0f0f0;\">" +
               "<div style=\"margin-bottom: 12px;\"><a href=\"#\" style=\"color: #111; text-decoration: none; font-size: 12px; margin: 0 8px; border-bottom: 1px solid #666;\">Privacy Policy</a>" +
               "<a href=\"#\" style=\"color: #111; text-decoration: none; font-size: 12px; margin: 0 8px; border-bottom: 1px solid #666;\">Terms of Service</a>" +
               "<a href=\"#\" style=\"color: #111; text-decoration: none; font-size: 12px; margin: 0 8px; border-bottom: 1px solid #666;\">Cookie Policy</a></div>" +
               "<div class=\"social-icons\" style=\"margin: 25px 0;\">" +
               "<a href=\"https://linkedin.com/company/caresuite\" target=\"_blank\" style=\"display: inline-block; margin: 0 8px;\"><img src=\"https://img.icons8.com/fluency/48/linkedin.png\" alt=\"LinkedIn\" style=\"width: 28px; height: 28px;\"></a>" +
               "<a href=\"https://facebook.com/caresuite\" target=\"_blank\" style=\"display: inline-block; margin: 0 8px;\"><img src=\"https://img.icons8.com/fluency/48/facebook-new.png\" alt=\"Facebook\" style=\"width: 28px; height: 28px;\"></a>" +
               "<a href=\"https://instagram.com/caresuite\" target=\"_blank\" style=\"display: inline-block; margin: 0 8px;\"><img src=\"https://img.icons8.com/fluency/48/instagram-new.png\" alt=\"Instagram\" style=\"width: 28px; height: 28px;\"></a>" +
               "<a href=\"https://youtube.com/caresuite\" target=\"_blank\" style=\"display: inline-block; margin: 0 8px;\"><img src=\"https://img.icons8.com/color/48/youtube-play.png\" alt=\"YouTube\" style=\"width: 28px; height: 28px;\"></a>" +
               "</div>" +
               "<div style=\"color: #111; font-size: 11px; line-height: 1.6; margin-bottom: 20px;\">Copyright 2026 Devopstrio Ltd. All rights reserved.<br>128, City Road, London, EC1V 2NX, United Kingdom</div>" +
               "</div>" +
               "<div style=\"background-color: #388e3c; color: white; text-align: center; padding: 12px; font-size: 10px; font-weight: 600;\">© 2026 Devopstrio. All rights reserved.</div>" +
               "</div></body></html>";
    }
    
    private String createDoctorEmailTemplate(String doctorName, String patientName,
                                            String age, String gender, String hospitalName,
                                            String prescription, String diagnosis,
                                            String followUpDate, List<String> testNames,
                                            int prescriptionId) {
        
        StringBuilder labSection = new StringBuilder();
        if (!testNames.isEmpty()) {
            labSection.append("<div style=\"background: #e8f5e9; border-radius: 8px; padding: 15px; margin: 15px 0;\">")
                     .append("<p style=\"margin: 0; color: #2e7d32;\">🧪 Lab Tests Prescribed: " + String.join(", ", testNames) + "</p>")
                     .append("</div>");
        }
        
        return "<!DOCTYPE html>" +
               "<html lang=\"en\">" +
               "<head><meta charset=\"UTF-8\"><meta name=\"viewport\" content=\"width=device-width, initial-scale=1.0\">" +
               "<title>Appointment Summary - CareSuite</title></head>" +
               "<body style=\"font-family: 'Segoe UI', Arial, sans-serif; line-height: 1.6; color: #111; background: #ffffff; margin: 0; padding: 20px;\">" +
               "<div style=\"max-width: 650px; margin: 0 auto; background: #ffffff;\">" +
               
               "<div style=\"padding: 20px 25px; display: flex; align-items: center; gap: 12px;\">" +
               "<img src=\"https://caresuite.devopstrio.co.uk/uploads/caresuite_logo.png\" alt=\"CareSuite\" style=\"max-height: 40px;\">" +
               "<span style=\"font-size: 20px; font-weight: 700; color: #2e7d32;\">CareSuite</span>" +
               "</div>" +
               
               "<div><img src=\"https://caresuite.devopstrio.co.uk/uploads/banner.png\" alt=\"CareSuite Banner\" style=\"width: 100%; height: auto; display: block;\"></div>" +
               
               "<div style=\"padding: 35px 25px;\">" +
               "<div style=\"font-size: 16px; margin-bottom: 20px;\">Hello Dr. " + escapeHtml(doctorName) + ",</div>" +
               "<div style=\"font-size: 16px; margin-bottom: 35px; line-height: 1.6;\">" +
               "You have successfully completed an appointment with <strong>" + escapeHtml(patientName) + "</strong>.</div>" +
               
               "<div style=\"border: 1px solid #e0e0e0; border-radius: 12px; padding: 25px; margin-bottom: 30px;\">" +
               "<h3 style=\"color: #2e7d32; margin-bottom: 20px;\">👤 Patient Information</h3>" +
               "<div style=\"padding: 8px 0;\"><strong>Patient:</strong> " + escapeHtml(patientName) + "</div>" +
               "<div style=\"padding: 8px 0;\"><strong>Age/Gender:</strong> " + escapeHtml(age) + " / " + escapeHtml(gender) + "</div>" +
               "<div style=\"padding: 8px 0;\"><strong>Hospital:</strong> " + escapeHtml(hospitalName) + "</div>" +
               "<div style=\"padding: 8px 0;\"><strong>Prescription ID:</strong> RX-" + String.format("%06d", prescriptionId) + "</div>" +
               "</div>" +
               
               "<div style=\"border: 1px solid #e0e0e0; border-radius: 12px; padding: 25px; margin-bottom: 30px;\">" +
               "<h3 style=\"color: #2e7d32; margin-bottom: 20px;\">💊 Prescription Summary</h3>" +
               "<div style=\"padding: 12px 0; border-bottom: 1px solid #f0f0f0;\"><strong>Diagnosis:</strong><br>" + (diagnosis != null ? escapeHtml(diagnosis) : "Not specified") + "</div>" +
               "<div style=\"padding: 12px 0;\"><strong>Prescription:</strong><br><pre style=\"white-space: pre-wrap; margin: 0;\">" + (prescription != null ? escapeHtml(prescription) : "Not specified") + "</pre></div>" +
               labSection.toString() +
               (followUpDate != null && !followUpDate.isEmpty() ? "<div style=\"padding: 12px 0; background: #fff3e0; border-radius: 8px;\"><strong>📅 Follow-up:</strong> " + escapeHtml(followUpDate) + "</div>" : "") +
               "</div>" +
               "</div>" +
               
               "<div style=\"padding: 40px 25px 30px; text-align: center; border-top: 1px solid #f0f0f0;\">" +
               "<div class=\"social-icons\" style=\"margin: 25px 0;\">" +
               "<a href=\"https://linkedin.com/company/caresuite\" target=\"_blank\"><img src=\"https://img.icons8.com/fluency/48/linkedin.png\" alt=\"LinkedIn\" style=\"width: 28px; height: 28px; margin: 0 8px;\"></a>" +
               "<a href=\"https://facebook.com/caresuite\" target=\"_blank\"><img src=\"https://img.icons8.com/fluency/48/facebook-new.png\" alt=\"Facebook\" style=\"width: 28px; height: 28px; margin: 0 8px;\"></a>" +
               "<a href=\"https://instagram.com/caresuite\" target=\"_blank\"><img src=\"https://img.icons8.com/fluency/48/instagram-new.png\" alt=\"Instagram\" style=\"width: 28px; height: 28px; margin: 0 8px;\"></a>" +
               "<a href=\"https://youtube.com/caresuite\" target=\"_blank\"><img src=\"https://img.icons8.com/color/48/youtube-play.png\" alt=\"YouTube\" style=\"width: 28px; height: 28px; margin: 0 8px;\"></a>" +
               "</div>" +
               "<div style=\"color: #111; font-size: 11px;\">Copyright 2026 Devopstrio Ltd. All rights reserved.</div>" +
               "</div>" +
               "<div style=\"background-color: #388e3c; color: white; text-align: center; padding: 12px; font-size: 10px;\">© 2026 Devopstrio. All rights reserved.</div>" +
               "</div></body></html>";
    }
    
    private String escapeHtml(String text) {
        if (text == null) return "";
        return text.replace("&", "&amp;")
                   .replace("<", "&lt;")
                   .replace(">", "&gt;")
                   .replace("\"", "&quot;")
                   .replace("'", "&#39;");
    }
}