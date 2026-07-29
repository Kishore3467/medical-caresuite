package com.hospital.controller;

import java.io.*;
import javax.servlet.*;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.sql.*;
import java.math.BigDecimal;
import java.util.Properties;
import jakarta.mail.*;
import jakarta.mail.internet.*;
import java.text.SimpleDateFormat;
import java.util.Date;

import com.hospital.util.*;

@WebServlet("/SaveVitalsServlet")
public class SaveVitalsServlet extends HttpServlet {
    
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

        String appointmentId = request.getParameter("appointmentId");
        String doctorId = request.getParameter("doctorId");
        String patientId = request.getParameter("patientId");
        String hospitalId = request.getParameter("hospitalId");

        String age = request.getParameter("age");
        String bloodPressure = request.getParameter("blood_pressure");
        String sugarLevel = request.getParameter("sugar_level");
        String weight = request.getParameter("weight");
        String height = request.getParameter("height");
        
        String temperature = request.getParameter("temperature");
        String respiratoryRate = request.getParameter("respiratory_rate");
        String pulseRate = request.getParameter("pulse_rate");
        String notes = request.getParameter("notes");

        if (appointmentId == null || doctorId == null || patientId == null || hospitalId == null ||
            age == null || weight == null || height == null) {

            response.sendRedirect("NurseDashboard.jsp?error=missing_data");
            return;
        }

        Connection conn = null;
        String patientEmail = "";
        String patientName = "";
        String doctorName = "";
        String hospitalName = "";
        String appointmentDate = "";

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            conn = DBConnection.getConnection();

            String patientQuery = "SELECT u.email, u.name, d.name AS doctor_name, " +
                                 "h.name AS hospital_name, a.appointment_date " +
                                 "FROM users u " +
                                 "JOIN patients p ON u.id = p.user_id " +
                                 "JOIN appointments a ON p.id = a.patient_id " +
                                 "JOIN doctors d ON a.doctor_id = d.id " +
                                 "JOIN hospitals h ON a.hospital_id = h.id " +
                                 "WHERE a.id = ?";
            
            try (PreparedStatement psPatient = conn.prepareStatement(patientQuery)) {
                psPatient.setInt(1, Integer.parseInt(appointmentId));
                ResultSet rs = psPatient.executeQuery();
                
                if (rs.next()) {
                    patientEmail = rs.getString("email");
                    patientName = rs.getString("name");
                    doctorName = rs.getString("doctor_name");
                    hospitalName = rs.getString("hospital_name");
                    appointmentDate = rs.getString("appointment_date");
                }
                rs.close();
            }

            conn.setAutoCommit(false);

            String insertSQL = "INSERT INTO prescriptions " +
                    "(appointment_id, doctor_id, patient_id, age, hospital_id, " +
                    "prescription, blood_pressure, sugar_level, weight, height, " +
                    "temperature, respiratory_rate, pulse_rate, notes) " +
                    "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";

            try (PreparedStatement ps = conn.prepareStatement(insertSQL)) {
                ps.setInt(1, Integer.parseInt(appointmentId));
                ps.setInt(2, Integer.parseInt(doctorId));
                ps.setInt(3, Integer.parseInt(patientId));
                ps.setInt(4, Integer.parseInt(age));
                ps.setInt(5, Integer.parseInt(hospitalId));
                ps.setString(6, "");
                ps.setString(7, bloodPressure);
                ps.setString(8, sugarLevel);
                ps.setBigDecimal(9, new BigDecimal(weight));
                ps.setBigDecimal(10, new BigDecimal(height));

                if (temperature != null && !temperature.isEmpty())
                    ps.setBigDecimal(11, new BigDecimal(temperature));
                else
                    ps.setNull(11, Types.DECIMAL);

                if (respiratoryRate != null && !respiratoryRate.isEmpty())
                    ps.setInt(12, Integer.parseInt(respiratoryRate));
                else
                    ps.setNull(12, Types.INTEGER);

                if (pulseRate != null && !pulseRate.isEmpty())
                    ps.setInt(13, Integer.parseInt(pulseRate));
                else
                    ps.setNull(13, Types.INTEGER);

                ps.setString(14, notes);
                ps.executeUpdate();
            }

            try (PreparedStatement ps = conn.prepareStatement("UPDATE appointments SET status = 'confirmed' WHERE id = ?")) {
                ps.setInt(1, Integer.parseInt(appointmentId));
                ps.executeUpdate();
            }

            conn.commit();
            
            if (!patientEmail.isEmpty()) {
                sendVitalsEmail(patientEmail, patientName, doctorName, hospitalName, 
                               appointmentDate, age, bloodPressure, sugarLevel, 
                               weight, height, temperature, respiratoryRate, 
                               pulseRate, notes);
            }

            response.sendRedirect("NurseDashboard.jsp?msg=Vitals+saved+successfully&email_sent=true");

        } catch (Exception e) {
            try { if (conn != null) conn.rollback(); } catch (Exception ignored) {}
            request.setAttribute("error", "Failed to save vitals: " + e.getMessage());
            request.getRequestDispatcher("NurseDashboard.jsp").forward(request, response);
            
        } finally {
            try { if (conn != null) conn.close(); } catch (Exception ignored) {}
        }
    }
    
    private void sendVitalsEmail(String patientEmail, String patientName, String doctorName, 
                                String hospitalName, String appointmentDate, String age, 
                                String bloodPressure, String sugarLevel, String weight, 
                                String height, String temperature, String respiratoryRate, 
                                String pulseRate, String notes) {
        
        new Thread(() -> {
            try {
                String formattedDate = formatDate(appointmentDate);
                Message message = new MimeMessage(mailSession);
                message.setFrom(new InternetAddress(EMAIL_USERNAME, "CareSuite Healthcare"));
                message.setRecipients(Message.RecipientType.TO, InternetAddress.parse(patientEmail));
                message.setSubject("Vitals Recorded - CareSuite Healthcare");
                
                String htmlContent = createVitalsEmailTemplate(
                    patientName, doctorName, hospitalName, formattedDate,
                    age, bloodPressure, sugarLevel, weight, height,
                    temperature, respiratoryRate, pulseRate, notes
                );
                
                message.setContent(htmlContent, "text/html; charset=utf-8");
                Transport.send(message);
                
                System.out.println("✅ Vitals email sent successfully to: " + patientEmail);
                
            } catch (Exception e) {
                System.err.println("❌ Failed to send vitals email: " + e.getMessage());
            }
        }).start();
    }
    
    private String createVitalsEmailTemplate(String patientName, String doctorName, 
                                            String hospitalName, String appointmentDate,
                                            String age, String bloodPressure, String sugarLevel, 
                                            String weight, String height, String temperature,
                                            String respiratoryRate, String pulseRate, String notes) {
        
        return "<!DOCTYPE html>" +
               "<html lang=\"en\">" +
               "<head>" +
               "    <meta charset=\"UTF-8\">" +
               "    <meta name=\"viewport\" content=\"width=device-width, initial-scale=1.0\">" +
               "    <title>Vitals Recorded - CareSuite</title>" +
               "    <style>" +
               "        * { margin: 0; padding: 0; box-sizing: border-box; font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, Helvetica, Arial, sans-serif; }" +
               "        body { background-color: #ffffff; color: #111111; }" +
               "        .email-container { max-width: 650px; margin: 0 auto; background: #ffffff; }" +
               "        .logo-section { padding: 20px 25px; display: flex; align-items: center; gap: 12px; }" +
               "        .logo-section img { max-height: 40px; }" +
               "        .logo-text { font-size: 20px; font-weight: 700; color: #2e7d32; letter-spacing: -0.5px; }" +
               "        .banner-section img { width: 100%; height: auto; display: block; border: none; }" +
               "        .content { padding: 35px 25px; }" +
               "        .greeting { font-size: 16px; color: #111111; margin-bottom: 20px; }" +
               "        .message { font-size: 16px; color: #111111; margin-bottom: 35px; line-height: 1.6; }" +
               "        .action-box { border: 1px solid #e0e0e0; border-radius: 12px; padding: 35px 20px; margin-bottom: 40px; text-align: center; }" +
               "        .action-title { font-size: 12px; text-transform: uppercase; color: #111111; margin-bottom: 25px; letter-spacing: 0.5px; }" +
               "        .status-blocks { display: flex; justify-content: center; gap: 10px; margin-bottom: 20px; flex-wrap: wrap; }" +
               "        .status-char { border: 1px solid #2e7d32; padding: 10px 15px; font-size: 24px; color: #2e7d32; border-radius: 2px; text-transform: uppercase; }" +
               "        .action-subtext { font-size: 11px; color: #111111; }" +
               "        .action-subtext span { color: #2e7d32; font-weight: 600; }" +
               "        .appointment-details { border: 1px solid #e0e0e0; border-radius: 12px; padding: 25px; margin-bottom: 30px; }" +
               "        .detail-row { display: flex; padding: 12px 0; border-bottom: 1px solid #f0f0f0; }" +
               "        .detail-label { width: 120px; font-weight: 600; color: #111111; font-size: 14px; }" +
               "        .detail-value { flex: 1; color: #333333; font-size: 14px; }" +
               "        .vitals-grid { display: grid; grid-template-columns: repeat(2, 1fr); gap: 15px; margin: 20px 0; }" +
               "        .vital-card { background: #f8f9ff; border-radius: 8px; padding: 15px; border: 1px solid #e0e0e0; }" +
               "        .vital-label { font-size: 12px; color: #666; margin-bottom: 5px; }" +
               "        .vital-value { font-size: 20px; font-weight: 700; color: #2e7d32; }" +
               "        .vital-unit { font-size: 12px; color: #999; margin-left: 5px; }" +
               "        .normal-range { font-size: 10px; color: #28a745; margin-top: 5px; }" +
               "        .notes-box { background: #fff3e0; border-radius: 12px; padding: 20px; margin: 20px 0; border-left: 4px solid #ff9800; }" +
               "        .warning-box { border: 1px solid #e0e0e0; border-radius: 4px; padding: 20px 25px; display: flex; align-items: center; margin-bottom: 30px; }" +
               "        .warning-icon { margin-right: 20px; }" +
               "        .warning-text { font-size: 11px; color: #111111; line-height: 1.5; }" +
               "        .footer { padding: 40px 25px 30px; text-align: center; border-top: 1px solid #f0f0f0; }" +
               "        .footer-links { margin-bottom: 12px; }" +
               "        .footer-links a { color: #111111; text-decoration: none; font-size: 12px; margin: 0 8px; border-bottom: 1px solid #666666; padding-bottom: 1px; }" +
               "        .social-icons { margin: 25px 0; }" +
               "        .social-icons a { display: inline-block; margin: 0 8px; text-decoration: none; }" +
               "        .social-icon { width: 28px; height: 28px; vertical-align: middle; }" +
               "        .copyright { color: #111111; font-size: 11px; line-height: 1.6; margin-bottom: 20px; }" +
               "        .bottom-bar { background-color: #388e3c; color: white; text-align: center; padding: 12px; font-size: 10px; font-weight: 600; }" +
               "        @media (max-width: 600px) { .status-char { padding: 5px 10px; font-size: 18px; } .detail-label { width: 100px; font-size: 12px; } .detail-value { font-size: 12px; } .vitals-grid { grid-template-columns: 1fr; } }" +
               "    </style>" +
               "</head>" +
               "<body>" +
               "    <div class=\"email-container\">" +
               "        <div class=\"logo-section\">" +
               "            <img src=\"https://caresuite.devopstrio.co.uk/uploads/caresuite_logo.png\" alt=\"CareSuite\">" +
               "            <span class=\"logo-text\">CareSuite</span>" +
               "        </div>" +
               "        <div class=\"banner-section\">" +
               "            <img src=\"https://caresuite.devopstrio.co.uk/uploads/banner.png\" alt=\"CareSuite Banner\">" +
               "        </div>" +
               "        <div class=\"content\">" +
               "            <div class=\"greeting\">Hello " + escapeHtml(patientName) + ",</div>" +
               "            <div class=\"message\">" +
               "                Your vital signs have been successfully recorded by our nursing staff. " +
               "                The doctor will review these before your consultation." +
               "            </div>" +
               "            <div class=\"action-box\">" +
               "                <div class=\"action-title\">VITALS STATUS</div>" +
               "                <div class=\"status-blocks\">" +
               "                    <div class=\"status-char\">R</div><div class=\"status-char\">E</div>" +
               "                    <div class=\"status-char\">C</div><div class=\"status-char\">O</div>" +
               "                    <div class=\"status-char\">R</div><div class=\"status-char\">D</div>" +
               "                    <div class=\"status-char\">E</div><div class=\"status-char\">D</div>" +
               "                </div>" +
               "                <div class=\"action-subtext\">Vitals <span>Successfully Recorded</span></div>" +
               "            </div>" +
               "            <div class=\"appointment-details\">" +
               "                <h3 style=\"color: #2e7d32; margin-bottom: 15px;\">📋 Appointment Details</h3>" +
               "                <div class=\"detail-row\"><div class=\"detail-label\">👨‍⚕️ Doctor:</div><div class=\"detail-value\">Dr. " + escapeHtml(doctorName) + "</div></div>" +
               "                <div class=\"detail-row\"><div class=\"detail-label\">🏨 Hospital:</div><div class=\"detail-value\">" + escapeHtml(hospitalName) + "</div></div>" +
               "                <div class=\"detail-row\"><div class=\"detail-label\">📅 Date:</div><div class=\"detail-value\">" + escapeHtml(appointmentDate) + "</div></div>" +
               "                <div class=\"detail-row\"><div class=\"detail-label\">🎂 Age:</div><div class=\"detail-value\">" + escapeHtml(age) + " years</div></div>" +
               "            </div>" +
               "            <div class=\"vitals-section\">" +
               "                <h3 style=\"color: #2e7d32; margin-bottom: 15px;\">💓 Recorded Vital Signs</h3>" +
               "                <div class=\"vitals-grid\">" +
               "                    <div class=\"vital-card\"><div class=\"vital-label\">Blood Pressure</div><div class=\"vital-value\">" + (bloodPressure != null && !bloodPressure.isEmpty() ? escapeHtml(bloodPressure) : "Not recorded") + " <span class=\"vital-unit\">mmHg</span></div><div class=\"normal-range\">Normal: 120/80 mmHg</div></div>" +
               "                    <div class=\"vital-card\"><div class=\"vital-label\">Blood Sugar</div><div class=\"vital-value\">" + (sugarLevel != null && !sugarLevel.isEmpty() ? escapeHtml(sugarLevel) : "Not recorded") + " <span class=\"vital-unit\">mg/dL</span></div><div class=\"normal-range\">Fasting: 70-100 mg/dL</div></div>" +
               "                    <div class=\"vital-card\"><div class=\"vital-label\">Weight</div><div class=\"vital-value\">" + escapeHtml(weight) + " <span class=\"vital-unit\">kg</span></div></div>" +
               "                    <div class=\"vital-card\"><div class=\"vital-label\">Height</div><div class=\"vital-value\">" + escapeHtml(height) + " <span class=\"vital-unit\">cm</span></div></div>" +
               ((temperature != null && !temperature.isEmpty()) ? 
               "                    <div class=\"vital-card\"><div class=\"vital-label\">Temperature</div><div class=\"vital-value\">" + escapeHtml(temperature) + " <span class=\"vital-unit\">°C</span></div><div class=\"normal-range\">Normal: 36.5-37.5°C</div></div>" : "") +
               ((respiratoryRate != null && !respiratoryRate.isEmpty()) ? 
               "                    <div class=\"vital-card\"><div class=\"vital-label\">Respiratory Rate</div><div class=\"vital-value\">" + escapeHtml(respiratoryRate) + " <span class=\"vital-unit\">breaths/min</span></div><div class=\"normal-range\">Normal: 12-20 breaths/min</div></div>" : "") +
               ((pulseRate != null && !pulseRate.isEmpty()) ? 
               "                    <div class=\"vital-card\"><div class=\"vital-label\">Pulse Rate</div><div class=\"vital-value\">" + escapeHtml(pulseRate) + " <span class=\"vital-unit\">bpm</span></div><div class=\"normal-range\">Normal: 60-100 bpm</div></div>" : "") +
               "                </div>" +
               "            </div>" +
               ((notes != null && !notes.isEmpty()) ? 
               "            <div class=\"notes-box\">" +
               "                <h4 style=\"color: #e65100; margin-bottom: 10px;\">📝 Nurse's Notes</h4>" +
               "                <p style=\"color: #111; margin: 0;\">" + escapeHtml(notes) + "</p>" +
               "            </div>" : "") +
               "            <div class=\"warning-box\">" +
               "                <div class=\"warning-icon\"><img src=\"https://img.icons8.com/color/48/000000/error--v1.png\" alt=\"Info\" width=\"30\"></div>" +
               "                <div class=\"warning-text\">" +
               "                    ℹ️ Next Steps: The doctor will review your vitals and provide diagnosis and prescription. " +
               "                    You will receive another email with medical advice after doctor consultation." +
               "                </div>" +
               "            </div>" +
               "        </div>" +
               "        <div class=\"footer\">" +
               "            <div class=\"footer-links\"><a href=\"#\">Privacy Policy</a><a href=\"#\">Terms of Service</a><a href=\"#\">Cookie Policy</a></div>" +
               "            <div class=\"footer-links\" style=\"margin-top: 10px;\"><a href=\"#\">GDPR Compliance</a><a href=\"#\">Disclaimer</a></div>" +
               "            <div class=\"social-icons\">" +
               "                <a href=\"https://linkedin.com/company/caresuite\" target=\"_blank\"><img src=\"https://img.icons8.com/fluency/48/linkedin.png\" alt=\"LinkedIn\" class=\"social-icon\"></a>" +
               "                <a href=\"https://facebook.com/caresuite\" target=\"_blank\"><img src=\"https://img.icons8.com/fluency/48/facebook-new.png\" alt=\"Facebook\" class=\"social-icon\"></a>" +
               "                <a href=\"https://instagram.com/caresuite\" target=\"_blank\"><img src=\"https://img.icons8.com/fluency/48/instagram-new.png\" alt=\"Instagram\" class=\"social-icon\"></a>" +
               "                <a href=\"https://youtube.com/caresuite\" target=\"_blank\"><img src=\"https://img.icons8.com/color/48/youtube-play.png\" alt=\"YouTube\" class=\"social-icon\"></a>" +
               "            </div>" +
               "            <div class=\"copyright\">Copyright 2026 Devopstrio Ltd. All rights reserved.<br>We are located at 128, City Road, London, EC1V 2NX<br>United Kingdom</div>" +
               "        </div>" +
               "        <div class=\"bottom-bar\">© 2026 Devopstrio. All rights reserved.</div>" +
               "    </div>" +
               "</body>" +
               "</html>";
    }
    
    private String formatDate(String dateStr) {
        try {
            SimpleDateFormat inputFormat = new SimpleDateFormat("yyyy-MM-dd");
            SimpleDateFormat outputFormat = new SimpleDateFormat("EEEE, MMMM d, yyyy");
            Date date = inputFormat.parse(dateStr);
            return outputFormat.format(date);
        } catch (Exception e) {
            return dateStr;
        }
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