package com.hospital.controller;

import java.io.BufferedReader;
import java.io.IOException;
import java.io.UnsupportedEncodingException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.HashMap;
import java.util.Map;
import java.util.Properties;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import org.json.JSONObject;

import com.hospital.util.DBConnection;

import jakarta.mail.*;
import jakarta.mail.internet.*;

@WebServlet("/UpdateLabRequestStatusServlet")
public class UpdateLabRequestStatusServlet extends HttpServlet {
    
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

        response.setContentType("application/json");
        JSONObject result = new JSONObject();

        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            StringBuilder sb = new StringBuilder();
            BufferedReader reader = request.getReader();
            String line;
            while ((line = reader.readLine()) != null) {
                sb.append(line);
            }

            JSONObject body = new JSONObject(sb.toString());

            String requestId = body.getString("request_id");
            String newStatus = body.getString("new_status").trim().toLowerCase();
            String remarks = body.optString("remarks", "");
            int updatedBy = body.getInt("updated_by");

            if (!newStatus.matches("requested|sample_collected|processing|completed")) {
                result.put("success", false);
                result.put("message", "Invalid status value");
                response.getWriter().print(result.toString());
                return;
            }

            String itemStatus;
            switch (newStatus) {
                case "processing":
                    itemStatus = "processing";
                    break;
                case "completed":
                    itemStatus = "completed";
                    break;
                default:
                    itemStatus = "pending";
            }

            con = DBConnection.getConnection();
            con.setAutoCommit(false);

            String patientEmail = null;
            String patientName = null;
            String tests = null;
            
            try {
                String query = "SELECT p.email, p.name AS patient_name, " +
                              "GROUP_CONCAT(lt.test_name SEPARATOR ', ') AS tests " +
                              "FROM lab_requests lr " +
                              "JOIN patients p ON lr.patient_id = p.id " +
                              "JOIN lab_request_items lri ON lri.lab_request_id = lr.id " +
                              "JOIN lab_tests lt ON lt.id = lri.test_id " +
                              "WHERE lr.request_id = ? GROUP BY p.email, p.name";

                ps = con.prepareStatement(query);
                ps.setString(1, requestId);
                rs = ps.executeQuery();

                if (rs.next()) {
                    patientEmail = rs.getString("email");
                    patientName = rs.getString("patient_name");
                    tests = rs.getString("tests");
                }
                rs.close();
                ps.close();
            } catch (Exception e) {
                System.err.println("Could not get patient details for email: " + e.getMessage());
            }

            ps = con.prepareStatement(
                "UPDATE lab_requests SET status=?, updated_at=NOW() WHERE request_id=?"
            );
            ps.setString(1, newStatus);
            ps.setString(2, requestId);
            ps.executeUpdate();
            ps.close();

            ps = con.prepareStatement(
                "UPDATE lab_request_items " +
                "SET status=?, remarks=?, updated_at=NOW() " +
                "WHERE lab_request_id = (SELECT id FROM lab_requests WHERE request_id=?)"
            );
            ps.setString(1, itemStatus);
            ps.setString(2, remarks);
            ps.setString(3, requestId);
            ps.executeUpdate();

            con.commit();

            if (patientEmail != null && !patientEmail.isEmpty()) {
                final String finalPatientEmail = patientEmail;
                final String finalPatientName = patientName != null ? patientName : "Patient";
                final String finalRequestId = requestId;
                final String finalNewStatus = newStatus;
                final String finalRemarks = remarks;
                final String finalTests = tests != null ? tests : "Lab Tests";
                
                new Thread(() -> {
                    try {
                        sendLabStatusEmail(
                            finalPatientEmail,
                            finalPatientName,
                            finalRequestId,
                            finalNewStatus,
                            finalRemarks,
                            finalTests
                        );
                        System.out.println("✅ Lab status email sent to: " + finalPatientEmail);
                    } catch (Exception e) {
                        System.err.println("❌ Failed to send email: " + e.getMessage());
                    }
                }).start();
            }

            result.put("success", true);
            result.put("message", "Status updated successfully");

        } catch (Exception e) {
            try { if (con != null) con.rollback(); } catch (Exception ignored) {}
            e.printStackTrace();
            result.put("success", false);
            result.put("message", "Failed to update status");
        } finally {
            try { if (rs != null) rs.close(); } catch (Exception ignored) {}
            try { if (ps != null) ps.close(); } catch (Exception ignored) {}
            try { if (con != null) con.close(); } catch (Exception ignored) {}
        }

        response.getWriter().print(result.toString());
    }

    private void sendLabStatusEmail(String patientEmail, String patientName, 
                                   String requestId, String newStatus, 
                                   String remarks, String tests) throws MessagingException, UnsupportedEncodingException {
        
        String formattedStatus = formatStatus(newStatus);
        String statusColor;
        String statusIcon;
        
        switch (newStatus) {
            case "sample_collected":
                statusColor = "#ff9800";
                statusIcon = "🧪";
                break;
            case "processing":
                statusColor = "#2196f3";
                statusIcon = "🔬";
                break;
            case "completed":
                statusColor = "#4caf50";
                statusIcon = "✅";
                break;
            default:
                statusColor = "#9c27b0";
                statusIcon = "📄";
        }
        
        Message message = new MimeMessage(mailSession);
        message.setFrom(new InternetAddress(EMAIL_USERNAME, "CareSuite Healthcare"));
        message.setRecipients(Message.RecipientType.TO, InternetAddress.parse(patientEmail));
        message.setSubject("Lab Request Status Update - " + requestId + " - CareSuite");
        message.setContent(createEmailTemplate(patientName, requestId, formattedStatus, 
                                               remarks, tests, statusColor, statusIcon, newStatus), 
                          "text/html; charset=utf-8");
        
        Transport.send(message);
    }

    private String formatStatus(String status) {
        switch (status) {
            case "requested": return "Requested";
            case "sample_collected": return "Sample Collected";
            case "processing": return "Processing";
            case "completed": return "Completed";
            default: return status;
        }
    }

    private String createEmailTemplate(String patientName, String requestId, String status,
                                     String remarks, String tests, String statusColor,
                                     String statusIcon, String newStatus) {
        
        String statusMessage = "";
        String nextSteps = "";
        
        switch (newStatus) {
            case "sample_collected":
                statusMessage = "Your lab samples have been successfully collected and are now ready for processing.";
                nextSteps = "Your samples will now be sent to the laboratory for analysis. Processing typically begins within 24 hours.";
                break;
            case "processing":
                statusMessage = "Your lab tests are currently being processed in our laboratory.";
                nextSteps = "Analysis is underway. Results are usually available within 24-48 hours from when processing began.";
                break;
            case "completed":
                statusMessage = "Your lab test results are now ready!";
                nextSteps = "Results have been processed and are available. Please contact your doctor to discuss the results.";
                break;
            default:
                statusMessage = "Your lab request status has been updated.";
                nextSteps = "You will receive further updates as your request progresses through the system.";
        }
        
        String remarksSection = "";
        if (remarks != null && !remarks.trim().isEmpty()) {
            remarksSection = 
                "<div style=\"background: #fff3e0; border-radius: 12px; padding: 20px; margin: 20px 0; border-left: 4px solid #ff9800;\">" +
                "<h4 style=\"color: #e65100; margin-bottom: 10px;\">📝 Remarks</h4>" +
                "<p style=\"margin: 0; color: #111;\">" + escapeHtml(remarks) + "</p>" +
                "</div>";
        }
        
        return "<!DOCTYPE html>" +
               "<html lang=\"en\">" +
               "<head>" +
               "    <meta charset=\"UTF-8\">" +
               "    <meta name=\"viewport\" content=\"width=device-width, initial-scale=1.0\">" +
               "    <title>Lab Request Status Update - CareSuite</title>" +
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
               "        .status-char { border: 1px solid " + statusColor + "; padding: 10px 15px; font-size: 24px; color: " + statusColor + "; border-radius: 2px; text-transform: uppercase; }" +
               "        .action-subtext { font-size: 11px; color: #111111; }" +
               "        .action-subtext span { color: " + statusColor + "; font-weight: 600; }" +
               "        .request-details { border: 1px solid #e0e0e0; border-radius: 12px; padding: 25px; margin-bottom: 30px; }" +
               "        .detail-row { display: flex; padding: 12px 0; border-bottom: 1px solid #f0f0f0; }" +
               "        .detail-label { width: 120px; font-weight: 600; color: #111111; font-size: 14px; }" +
               "        .detail-value { flex: 1; color: #333333; font-size: 14px; }" +
               "        .tests-box { background: #f8f9ff; border-radius: 12px; padding: 20px; margin: 20px 0; border-left: 4px solid #2196f3; }" +
               "        .next-steps-box { background: #e8f5e9; border-radius: 12px; padding: 20px; margin: 20px 0; border-left: 4px solid #4caf50; }" +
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
               "        @media (max-width: 600px) { .status-char { padding: 5px 10px; font-size: 18px; } .detail-label { width: 100px; font-size: 12px; } .detail-value { font-size: 12px; } }" +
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
               "            <div class=\"message\">" + escapeHtml(statusMessage) + "</div>" +
               "            <div class=\"action-box\">" +
               "                <div class=\"action-title\">LAB REQUEST STATUS</div>" +
               "                <div class=\"status-blocks\">" +
               getStatusBlocks(newStatus, statusColor) +
               "                </div>" +
               "                <div class=\"action-subtext\">Status: <span>" + escapeHtml(status) + "</span></div>" +
               "            </div>" +
               "            <div class=\"request-details\">" +
               "                <h3 style=\"color: #2e7d32; margin-bottom: 15px;\">📋 Request Details</h3>" +
               "                <div class=\"detail-row\"><div class=\"detail-label\">Request ID:</div><div class=\"detail-value\"><strong>" + escapeHtml(requestId) + "</strong></div></div>" +
               "                <div class=\"detail-row\"><div class=\"detail-label\">Status:</div><div class=\"detail-value\" style=\"color: " + statusColor + "; font-weight: 600;\">" + escapeHtml(status) + "</div></div>" +
               "            </div>" +
               "            <div class=\"tests-box\">" +
               "                <h4 style=\"color: #1565c0; margin-bottom: 10px;\">🧪 Tests Requested</h4>" +
               "                <p style=\"margin: 0;\">" + escapeHtml(tests) + "</p>" +
               "            </div>" +
               remarksSection +
               "            <div class=\"next-steps-box\">" +
               "                <h4 style=\"color: #2e7d32; margin-bottom: 10px;\">📌 Next Steps</h4>" +
               "                <p style=\"margin: 0;\">" + escapeHtml(nextSteps) + "</p>" +
               "            </div>" +
               "            <div class=\"warning-box\">" +
               "                <div class=\"warning-icon\"><img src=\"https://img.icons8.com/color/48/000000/error--v1.png\" alt=\"Info\" width=\"30\"></div>" +
               "                <div class=\"warning-text\">" +
               "                    💡 Need Assistance? Contact our lab department at lab@caresuite.com or call +1 (555) 123-4567" +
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
    
    private String getStatusBlocks(String newStatus, String statusColor) {
        String statusWord = "";
        switch (newStatus) {
            case "sample_collected":
                statusWord = "COLLECTED";
                break;
            case "processing":
                statusWord = "PROCESSING";
                break;
            case "completed":
                statusWord = "COMPLETED";
                break;
            default:
                statusWord = "REQUESTED";
        }
        
        StringBuilder blocks = new StringBuilder();
        for (char c : statusWord.toCharArray()) {
            blocks.append("<div class=\"status-char\" style=\"border-color: " + statusColor + "; color: " + statusColor + ";\">")
                  .append(c).append("</div>");
        }
        return blocks.toString();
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