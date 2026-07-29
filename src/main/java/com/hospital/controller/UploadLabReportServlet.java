package com.hospital.controller;

import java.io.IOException;
import java.io.InputStream;
import java.io.UnsupportedEncodingException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.HashMap;
import java.util.Map;
import java.util.Properties;

import javax.servlet.ServletException;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import javax.servlet.http.Part;

import org.json.JSONObject;

import com.hospital.util.DBConnection;

import jakarta.mail.*;
import jakarta.mail.internet.*;

@WebServlet("/UploadLabReportServlet")
@MultipartConfig(
    fileSizeThreshold = 1024 * 1024,   // 1 MB
    maxFileSize = 1024 * 1024 * 10,     // 10 MB
    maxRequestSize = 1024 * 1024 * 20   // 20 MB
)
public class UploadLabReportServlet extends HttpServlet {
    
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

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        response.setContentType("application/json");
        JSONObject result = new JSONObject();

        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            HttpSession session = request.getSession(false);
            if (session == null || session.getAttribute("user_id") == null) {
                result.put("success", false);
                result.put("message", "Session expired");
                response.getWriter().print(result);
                return;
            }

            int uploadedBy = (Integer) session.getAttribute("user_id");
            int labRequestId = Integer.parseInt(request.getParameter("lab_request_id"));

            Part filePart = request.getPart("report_file");
            if (filePart == null || filePart.getSize() == 0) {
                throw new Exception("No report file uploaded");
            }

            InputStream fileStream = filePart.getInputStream();
            String fileName = filePart.getSubmittedFileName();

            Map<String, String> requestDetails = null;
            
            con = DBConnection.getConnection();
            
            try {
                requestDetails = getLabRequestDetails(con, labRequestId);
            } catch (Exception e) {
                System.err.println("Could not get request details: " + e.getMessage());
            }

            con.setAutoCommit(false);

            ps = con.prepareStatement(
                "INSERT INTO lab_report_images (lab_request_id, image_data, image_name, uploaded_by) VALUES (?,?,?,?)"
            );
            ps.setInt(1, labRequestId);
            ps.setBlob(2, fileStream);
            ps.setString(3, fileName);
            ps.setInt(4, uploadedBy);
            ps.executeUpdate();
            ps.close();

            ps = con.prepareStatement("UPDATE lab_requests SET status='completed' WHERE id=?");
            ps.setInt(1, labRequestId);
            ps.executeUpdate();

            con.commit();

            if (requestDetails != null && requestDetails.get("patient_email") != null) {
                final Map<String, String> finalDetails = requestDetails;
                final String finalFileName = fileName;
                final int finalLabRequestId = labRequestId;
                
                new Thread(() -> {
                    try {
                        sendReportUploadEmail(finalDetails, finalFileName, finalLabRequestId);
                        System.out.println("✅ Report upload email sent to: " + finalDetails.get("patient_email"));
                    } catch (Exception e) {
                        System.err.println("❌ Failed to send email: " + e.getMessage());
                    }
                }).start();
            }

            result.put("success", true);
            result.put("message", "Report uploaded successfully");

        } catch (Exception e) {
            try { if (con != null) con.rollback(); } catch (Exception ignored) {}
            e.printStackTrace();
            result.put("success", false);
            result.put("message", e.getMessage());
        } finally {
            try { if (rs != null) rs.close(); } catch (Exception ignored) {}
            try { if (ps != null) ps.close(); } catch (Exception ignored) {}
            try { if (con != null) con.close(); } catch (Exception ignored) {}
        }

        response.getWriter().print(result.toString());
    }

    private Map<String, String> getLabRequestDetails(Connection con, int labRequestId) throws Exception {
        String query = "SELECT lr.request_id, p.name AS patient_name, p.email, " +
                      "GROUP_CONCAT(lt.test_name SEPARATOR ', ') AS tests " +
                      "FROM lab_requests lr " +
                      "JOIN patients p ON lr.patient_id = p.id " +
                      "LEFT JOIN lab_request_items lri ON lri.lab_request_id = lr.id " +
                      "LEFT JOIN lab_tests lt ON lt.id = lri.test_id " +
                      "WHERE lr.id = ? GROUP BY lr.id";

        PreparedStatement ps = con.prepareStatement(query);
        ps.setInt(1, labRequestId);
        ResultSet rs = ps.executeQuery();

        Map<String, String> details = null;
        if (rs.next()) {
            details = new HashMap<>();
            details.put("request_id", rs.getString("request_id"));
            details.put("patient_name", rs.getString("patient_name"));
            details.put("patient_email", rs.getString("email"));
            details.put("tests", rs.getString("tests"));
        }
        rs.close();
        ps.close();
        return details;
    }

    private void sendReportUploadEmail(Map<String, String> requestDetails, 
                                      String fileName, 
                                      int labRequestId) throws MessagingException, UnsupportedEncodingException {
        
        String patientEmail = requestDetails.get("patient_email");
        String patientName = requestDetails.get("patient_name");
        String requestId = requestDetails.get("request_id");
        
        if (patientEmail == null || patientEmail.isEmpty()) {
            System.out.println("No email found for patient: " + patientName);
            return;
        }

        Message message = new MimeMessage(mailSession);
        message.setFrom(new InternetAddress(EMAIL_USERNAME, "CareSuite Healthcare"));
        message.setRecipients(Message.RecipientType.TO, InternetAddress.parse(patientEmail));
        message.setSubject("Lab Report Ready - " + requestId + " - CareSuite");
        message.setContent(createReportUploadEmailTemplate(patientName, requestId, fileName, 
                           requestDetails.get("tests"), labRequestId), "text/html; charset=utf-8");
        
        Transport.send(message);
    }

    private String createReportUploadEmailTemplate(String patientName, String requestId,
                                                  String fileName, String tests, int labRequestId) {
        
        String currentDate = new java.text.SimpleDateFormat("dd MMMM yyyy").format(new java.util.Date());
        
        return "<!DOCTYPE html>" +
               "<html lang=\"en\">" +
               "<head>" +
               "    <meta charset=\"UTF-8\">" +
               "    <meta name=\"viewport\" content=\"width=device-width, initial-scale=1.0\">" +
               "    <title>Lab Report Ready - CareSuite</title>" +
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
               "        .request-details { border: 1px solid #e0e0e0; border-radius: 12px; padding: 25px; margin-bottom: 30px; }" +
               "        .detail-row { display: flex; padding: 12px 0; border-bottom: 1px solid #f0f0f0; }" +
               "        .detail-label { width: 120px; font-weight: 600; color: #111111; font-size: 14px; }" +
               "        .detail-value { flex: 1; color: #333333; font-size: 14px; }" +
               "        .tests-box { background: #f8f9ff; border-radius: 12px; padding: 20px; margin: 20px 0; border-left: 4px solid #2196f3; }" +
               "        .file-box { background: #e8f5e9; border-radius: 12px; padding: 20px; margin: 20px 0; border-left: 4px solid #4caf50; text-align: center; }" +
               "        .file-name { font-size: 18px; font-weight: 600; color: #2e7d32; margin: 10px 0; }" +
               "        .warning-box { border: 1px solid #e0e0e0; border-radius: 4px; padding: 20px 25px; display: flex; align-items: center; margin-bottom: 30px; }" +
               "        .warning-icon { margin-right: 20px; }" +
               "        .warning-text { font-size: 11px; color: #111111; line-height: 1.5; }" +
               "        .view-btn { display: inline-block; background-color: #2e7d32; color: white; text-decoration: none; padding: 12px 30px; border-radius: 6px; font-weight: 600; margin-top: 10px; }" +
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
               "            <div class=\"message\">" +
               "                Your laboratory test report has been successfully processed and is now ready for you to view." +
               "            </div>" +
               "            <div class=\"action-box\">" +
               "                <div class=\"action-title\">LAB REPORT STATUS</div>" +
               "                <div class=\"status-blocks\">" +
               "                    <div class=\"status-char\">R</div><div class=\"status-char\">E</div>" +
               "                    <div class=\"status-char\">A</div><div class=\"status-char\">D</div>" +
               "                    <div class=\"status-char\">Y</div>" +
               "                </div>" +
               "                <div class=\"action-subtext\">Report <span>Ready</span> for Download</div>" +
               "            </div>" +
               "            <div class=\"request-details\">" +
               "                <h3 style=\"color: #2e7d32; margin-bottom: 15px;\">📋 Report Details</h3>" +
               "                <div class=\"detail-row\"><div class=\"detail-label\">Request ID:</div><div class=\"detail-value\"><strong>" + escapeHtml(requestId) + "</strong></div></div>" +
               "                <div class=\"detail-row\"><div class=\"detail-label\">Uploaded On:</div><div class=\"detail-value\">" + escapeHtml(currentDate) + "</div></div>" +
               "                <div class=\"detail-row\"><div class=\"detail-label\">File Name:</div><div class=\"detail-value\">" + escapeHtml(fileName) + "</div></div>" +
               "            </div>" +
               "            <div class=\"tests-box\">" +
               "                <h4 style=\"color: #1565c0; margin-bottom: 10px;\">🧪 Tests Performed</h4>" +
               "                <p style=\"margin: 0;\">" + (tests != null ? escapeHtml(tests) : "Various laboratory tests") + "</p>" +
               "            </div>" +
               "            <div class=\"file-box\">" +
               "                <h4 style=\"color: #2e7d32; margin-bottom: 10px;\">📄 Report File</h4>" +
               "                <div class=\"file-name\">📎 " + escapeHtml(fileName) + "</div>" +
               "                <p style=\"color: #666; margin-top: 10px;\">Your lab report has been uploaded to our secure system.</p>" +
               "            </div>" +
               "            <div style=\"text-align: center; margin: 30px 0;\">" +
               "                <a href=\"http://localhost:8080/MediConnect/view-lab-report.jsp?id=" + labRequestId + "\" class=\"view-btn\">📄 View Lab Report</a>" +
               "            </div>" +
               "            <div class=\"warning-box\">" +
               "                <div class=\"warning-icon\"><img src=\"https://img.icons8.com/color/48/000000/error--v1.png\" alt=\"Info\" width=\"30\"></div>" +
               "                <div class=\"warning-text\">" +
               "                    💡 Important: Your report has been shared with your doctor. Please schedule a follow-up appointment to discuss your results." +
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
    
    private String escapeHtml(String text) {
        if (text == null) return "";
        return text.replace("&", "&amp;")
                   .replace("<", "&lt;")
                   .replace(">", "&gt;")
                   .replace("\"", "&quot;")
                   .replace("'", "&#39;");
    }
}