package com.hospital.controller;

import java.io.*;
import java.sql.*;
import java.text.SimpleDateFormat;
import java.util.*;

import jakarta.mail.*;
import jakarta.mail.internet.*;
import javax.servlet.*;
import javax.servlet.http.*;
import javax.servlet.annotation.*;
import org.json.JSONObject;

@WebServlet("/LeaveServlet")
@MultipartConfig
public class LeaveServlet extends HttpServlet {

    /* ===================== CONFIG ===================== */

    private static final String URL =
            "jdbc:mysql://findmyflat-db-poc.mysql.database.azure.com:3306/mediconnect" +
            "?useSSL=true&requireSSL=true&verifyServerCertificate=false&allowPublicKeyRetrieval=true";

    private static final String USERNAME = "fmfadmin";
    private static final String PASSWORD = "@Azure#2025Db!";

    private static final String EMAIL_HOST = "smtp.gmail.com";
    private static final String EMAIL_PORT = "587";
    private static final String EMAIL_USERNAME = "devopstrioglobal@gmail.com";
    private static final String EMAIL_PASSWORD = "mdki ibrw zbas essn";

    /* ===================== ENTRY ===================== */

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        response.setContentType("application/json");
        PrintWriter out = response.getWriter();
        JSONObject json = new JSONObject();

        String action = request.getParameter("action");
        log("🔔 LeaveServlet invoked | action = " + action);

        try {
            switch (action) {
                case "apply_leave":
                    applyLeave(request, json);
                    break;
                case "approve_leave":
                    approveLeave(request, json);
                    break;
                case "cancel_leave":
                    cancelLeave(request, json);
                    break;
                case "cancel_approved_leave":
                    cancelApprovedLeave(request, json);
                    break;
                default:
                    json.put("success", false);
                    json.put("message", "Invalid action");
                    log("❌ Invalid action received");
            }
        } catch (Exception e) {
            json.put("success", false);
            json.put("message", "Server error");
            log("🔥 EXCEPTION: " + e.getMessage());
            e.printStackTrace();
        }

        out.print(json.toString());
        out.flush();
    }

    /* ===================== APPLY LEAVE ===================== */

    private void applyLeave(HttpServletRequest req, JSONObject json) throws Exception {

        HttpSession session = req.getSession(false);
        Integer doctorId = (Integer) session.getAttribute("doctor_id");
        Integer hospitalId = (Integer) session.getAttribute("hospital_id");

        log("➡ APPLY LEAVE | doctorId=" + doctorId + ", hospitalId=" + hospitalId);

        if (doctorId == null || hospitalId == null) {
            json.put("success", false);
            json.put("message", "Session expired");
            log("❌ Session expired");
            return;
        }

        String leaveDate = req.getParameter("leave_date");
        String leaveType = req.getParameter("leave_type");
        String reason = req.getParameter("reason");

        try (Connection con = DriverManager.getConnection(URL, USERNAME, PASSWORD)) {

            PreparedStatement check = con.prepareStatement(
                "SELECT id FROM doctor_leaves WHERE doctor_id=? AND leave_date=? AND status IN ('pending','approved')");
            check.setInt(1, doctorId);
            check.setString(2, leaveDate);

            if (check.executeQuery().next()) {
                json.put("success", false);
                json.put("message", "Leave already exists");
                log("⚠ Duplicate leave blocked");
                return;
            }

            PreparedStatement ins = con.prepareStatement(
                "INSERT INTO doctor_leaves (doctor_id, hospital_id, leave_date, leave_type, reason, status) " +
                "VALUES (?,?,?,?,?, 'pending')");
            ins.setInt(1, doctorId);
            ins.setInt(2, hospitalId);
            ins.setString(3, leaveDate);
            ins.setString(4, leaveType);
            ins.setString(5, reason);
            ins.executeUpdate();

            log("✅ Leave applied | date=" + leaveDate);
            json.put("success", true);
            json.put("message", "Leave applied successfully");
        }
    }

    /* ===================== APPROVE LEAVE ===================== */

    private void approveLeave(HttpServletRequest req, JSONObject json) throws Exception {

        int leaveId = Integer.parseInt(req.getParameter("leave_id"));
        log("➡ APPROVE LEAVE | leaveId=" + leaveId);

        try (Connection con = DriverManager.getConnection(URL, USERNAME, PASSWORD)) {

            PreparedStatement up = con.prepareStatement(
                "UPDATE doctor_leaves SET status='approved', updated_at=NOW() WHERE id=?");
            up.setInt(1, leaveId);

            if (up.executeUpdate() == 0) {
                json.put("success", false);
                json.put("message", "Leave not found");
                log("❌ Leave not found");
                return;
            }

            PreparedStatement sel = con.prepareStatement(
                "SELECT doctor_id, leave_date, reason, d.name as doctor_name, h.name as hospital_name " +
                "FROM doctor_leaves dl " +
                "JOIN doctors d ON dl.doctor_id = d.id " +
                "JOIN hospitals h ON dl.hospital_id = h.id " +
                "WHERE dl.id=?");
            sel.setInt(1, leaveId);

            ResultSet rs = sel.executeQuery();
            rs.next();

            int doctorId = rs.getInt("doctor_id");
            String leaveDate = rs.getString("leave_date");
            String reason = rs.getString("reason");
            String doctorName = rs.getString("doctor_name");
            String hospitalName = rs.getString("hospital_name");

            log("✅ Leave approved | doctorId=" + doctorId + ", date=" + leaveDate);

            notifyPatients(con, doctorId, leaveDate, reason, doctorName, hospitalName);

            json.put("success", true);
            json.put("message", "Leave approved successfully");
        }
    }

    /* ===================== NOTIFY PATIENTS ===================== */

    private void notifyPatients(Connection con, int doctorId, String leaveDate, String reason,
                                String doctorName, String hospitalName) throws Exception {

        log("📢 Checking appointments | doctorId=" + doctorId + ", date=" + leaveDate);

        PreparedStatement ps = con.prepareStatement(
            "SELECT a.id, p.email, p.name FROM appointments a " +
            "JOIN patients p ON p.id=a.patient_id " +
            "WHERE a.doctor_id=? AND a.appointment_date=? " +
            "AND a.status IN ('pending','confirmed')");
        ps.setInt(1, doctorId);
        ps.setString(2, leaveDate);

        ResultSet rs = ps.executeQuery();
        int count = 0;

        while (rs.next()) {
            int apptId = rs.getInt("id");
            String email = rs.getString("email");
            String patientName = rs.getString("name");

            log("✉ Sending email → " + email);
            sendCancellationEmail(email, patientName, doctorName, leaveDate, reason, hospitalName);

            PreparedStatement upd = con.prepareStatement(
                "UPDATE appointments SET status='cancelled', cancellation_reason='Doctor on leave' WHERE id=?");
            upd.setInt(1, apptId);
            upd.executeUpdate();

            log("❌ Appointment cancelled | id=" + apptId);
            count++;
        }

        log("📊 Total appointments affected = " + count);
    }

    /* ===================== CANCELLATION EMAIL TEMPLATE ===================== */

    private void sendCancellationEmail(String patientEmail, String patientName, 
                                      String doctorName, String appointmentDate,
                                      String cancelReason, String hospitalName) {
        try {
            String formattedDate = formatDate(appointmentDate);
            String subject = "Appointment Cancelled - Doctor on Leave - CareSuite";
            String htmlBody = getCancellationEmailTemplate(patientName, doctorName, formattedDate, cancelReason, hospitalName);
            
            Properties props = new Properties();
            props.put("mail.smtp.host", EMAIL_HOST);
            props.put("mail.smtp.port", EMAIL_PORT);
            props.put("mail.smtp.auth", "true");
            props.put("mail.smtp.starttls.enable", "true");
            props.put("mail.smtp.ssl.protocols", "TLSv1.2");
            
            Session session = Session.getInstance(props, new Authenticator() {
                @Override
                protected PasswordAuthentication getPasswordAuthentication() {
                    return new PasswordAuthentication(EMAIL_USERNAME, EMAIL_PASSWORD);
                }
            });
            
            Message message = new MimeMessage(session);
            message.setFrom(new InternetAddress(EMAIL_USERNAME, "CareSuite Healthcare"));
            message.setRecipients(Message.RecipientType.TO, InternetAddress.parse(patientEmail));
            message.setSubject(subject);
            message.setContent(htmlBody, "text/html; charset=utf-8");
            
            new Thread(() -> {
                try {
                    Transport.send(message);
                    System.out.println("✅ Cancellation email sent successfully to: " + patientEmail);
                } catch (MessagingException e) {
                    System.err.println("❌ Failed to send cancellation email: " + e.getMessage());
                }
            }).start();
            
        } catch (Exception e) {
            System.err.println("Error preparing cancellation email: " + e.getMessage());
        }
    }

    private String getCancellationEmailTemplate(String patientName, String doctorName, 
                                               String appointmentDate, String cancelReason, 
                                               String hospitalName) {
        return "<!DOCTYPE html>" +
               "<html lang=\"en\">" +
               "<head>" +
               "    <meta charset=\"UTF-8\">" +
               "    <meta name=\"viewport\" content=\"width=device-width, initial-scale=1.0\">" +
               "    <title>Appointment Cancelled - CareSuite</title>" +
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
               "        .status-char { border: 1px solid #dc3545; padding: 10px 15px; font-size: 24px; color: #dc3545; border-radius: 2px; text-transform: uppercase; }" +
               "        .action-subtext { font-size: 11px; color: #111111; }" +
               "        .action-subtext span { color: #dc3545; font-weight: 600; }" +
               "        .appointment-details { border: 1px solid #e0e0e0; border-radius: 12px; padding: 25px; margin-bottom: 30px; }" +
               "        .detail-row { display: flex; padding: 12px 0; border-bottom: 1px solid #f0f0f0; }" +
               "        .detail-label { width: 120px; font-weight: 600; color: #111111; font-size: 14px; }" +
               "        .detail-value { flex: 1; color: #333333; font-size: 14px; }" +
               "        .reason-box { margin-top: 20px; padding: 15px; background-color: #fff3e0; border-left: 4px solid #ff9800; border-radius: 4px; }" +
               "        .reason-text { font-size: 13px; color: #111111; line-height: 1.5; }" +
               "        .warning-box { border: 1px solid #e0e0e0; border-radius: 4px; padding: 20px 25px; display: flex; align-items: center; margin-bottom: 30px; }" +
               "        .warning-icon { margin-right: 20px; }" +
               "        .warning-text { font-size: 11px; color: #111111; line-height: 1.5; }" +
               "        .reschedule-btn { display: inline-block; background-color: #2e7d32; color: white; text-decoration: none; padding: 12px 30px; border-radius: 6px; font-weight: 600; margin-top: 10px; }" +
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
               "                Your appointment has been cancelled as the doctor is on leave. Please find the cancellation details below." +
               "            </div>" +
               "            <div class=\"action-box\">" +
               "                <div class=\"action-title\">APPOINTMENT STATUS</div>" +
               "                <div class=\"status-blocks\">" +
               "                    <div class=\"status-char\">C</div><div class=\"status-char\">A</div><div class=\"status-char\">N</div>" +
               "                    <div class=\"status-char\">C</div><div class=\"status-char\">E</div><div class=\"status-char\">L</div>" +
               "                    <div class=\"status-char\">L</div><div class=\"status-char\">E</div><div class=\"status-char\">D</div>" +
               "                </div>" +
               "                <div class=\"action-subtext\">Appointment Has Been <span>Cancelled</span> Successfully</div>" +
               "            </div>" +
               "            <div class=\"appointment-details\">" +
               "                <div class=\"detail-row\"><div class=\"detail-label\">👨‍⚕️ Doctor:</div><div class=\"detail-value\">Dr. " + escapeHtml(doctorName) + "</div></div>" +
               "                <div class=\"detail-row\"><div class=\"detail-label\">📅 Date:</div><div class=\"detail-value\">" + escapeHtml(appointmentDate) + "</div></div>" +
               "                <div class=\"detail-row\"><div class=\"detail-label\">🏨 Hospital:</div><div class=\"detail-value\">" + escapeHtml(hospitalName) + "</div></div>" +
               "                <div class=\"reason-box\"><div class=\"reason-text\"><strong>📝 Cancellation Reason:</strong><br>Doctor on leave: " + (cancelReason != null ? escapeHtml(cancelReason) : "Not specified") + "</div></div>" +
               "            </div>" +
               "            <div style=\"text-align: center; margin-bottom: 30px;\">" +
               "                <a href=\"http://localhost:8080/MediConnect/Bookappointment.jsp\" class=\"reschedule-btn\">📅 Book New Appointment</a>" +
               "            </div>" +
               "            <div class=\"warning-box\">" +
               "                <div class=\"warning-icon\"><img src=\"https://img.icons8.com/color/48/000000/error--v1.png\" alt=\"Warning\" width=\"30\"></div>" +
               "                <div class=\"warning-text\">Need Assistance? Contact Our Support Team At support@caresuite.com<br>We're Here To Help You With Any Questions About Your Appointment.</div>" +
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

    /* ===================== CANCEL LEAVE ===================== */

    private void cancelLeave(HttpServletRequest req, JSONObject json) throws Exception {

        int leaveId = Integer.parseInt(req.getParameter("leave_id"));
        int doctorId = Integer.parseInt(req.getParameter("doctor_id"));

        log("➡ CANCEL LEAVE | leaveId=" + leaveId);

        try (Connection con = DriverManager.getConnection(URL, USERNAME, PASSWORD)) {

            PreparedStatement ps = con.prepareStatement(
                "UPDATE doctor_leaves SET status='cancelled' WHERE id=? AND doctor_id=? AND status='pending'");
            ps.setInt(1, leaveId);
            ps.setInt(2, doctorId);

            if (ps.executeUpdate() > 0) {
                json.put("success", true);
                json.put("message", "Leave cancelled");
                log("✅ Leave cancelled");
            } else {
                json.put("success", false);
                json.put("message", "Cannot cancel leave");
                log("❌ Cancel failed");
            }
        }
    }

    private void cancelApprovedLeave(HttpServletRequest req, JSONObject json) throws Exception {

        int doctorId = Integer.parseInt(req.getParameter("doctor_id"));
        String leaveDate = req.getParameter("leave_date");

        log("➡ CANCEL APPROVED LEAVE | doctorId=" + doctorId + ", date=" + leaveDate);

        try (Connection con = DriverManager.getConnection(URL, USERNAME, PASSWORD)) {

            PreparedStatement ps = con.prepareStatement(
                "UPDATE doctor_leaves SET status='cancelled' WHERE doctor_id=? AND leave_date=? AND status='approved'");
            ps.setInt(1, doctorId);
            ps.setString(2, leaveDate);

            json.put("success", ps.executeUpdate() > 0);
            json.put("message", "Approved leave cancelled");
            log("✅ Approved leave cancelled");
        }
    }

    /* ===================== HELPER METHODS ===================== */

    private String formatDate(String dateStr) {
        try {
            SimpleDateFormat inputFormat = new SimpleDateFormat("yyyy-MM-dd");
            SimpleDateFormat outputFormat = new SimpleDateFormat("EEEE, MMMM d, yyyy");
            java.util.Date date = inputFormat.parse(dateStr);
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