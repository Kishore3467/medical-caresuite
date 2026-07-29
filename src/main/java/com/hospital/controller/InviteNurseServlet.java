package com.hospital.controller;

import java.io.IOException;
import java.io.InputStream;
import java.sql.*;
import javax.servlet.ServletException;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import javax.servlet.http.Part;

import java.util.Properties;
import jakarta.mail.*;
import jakarta.mail.internet.*;

import com.hospital.util.DBConnection;

@MultipartConfig(maxFileSize = 5 * 1024 * 1024) // 5MB
@WebServlet("/InviteNurseServlet")
public class InviteNurseServlet extends HttpServlet {

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        String name = request.getParameter("name");
        String email = request.getParameter("email");
        String phone = request.getParameter("phone");
        String qualification = request.getParameter("qualification");
        String designation = request.getParameter("designation");
        String address = request.getParameter("address");
        String dobStr = request.getParameter("dob");

        int experienceYears = Integer.parseInt(
                request.getParameter("experience_years") == null ? "0" : request.getParameter("experience_years")
        );
        
        String shift = request.getParameter("shift");

        Time startTime;
        Time endTime;

        switch (shift) {
            case "MORNING":
                startTime = Time.valueOf("06:00:00");
                endTime   = Time.valueOf("14:00:00");
                break;

            case "EVENING":
                startTime = Time.valueOf("14:00:00");
                endTime   = Time.valueOf("22:00:00");
                break;

            case "NIGHT":
                startTime = Time.valueOf("22:00:00");
                endTime   = Time.valueOf("06:00:00");
                break;

            default:
                throw new ServletException("Invalid shift selected");
        }
        
        int hospitalId = Integer.parseInt(request.getParameter("hospital_id"));

        Part imagePart = request.getPart("profile_image");
        InputStream imageStream = (imagePart != null && imagePart.getSize() > 0)
                ? imagePart.getInputStream()
                : null;

        Date dob = (dobStr != null && !dobStr.isEmpty())
                ? Date.valueOf(dobStr)
                : null;

        String defaultPassword = "temp123";

        Connection con = null;
        PreparedStatement psUser = null;
        PreparedStatement psNurse = null;
        PreparedStatement psShift = null;
        ResultSet rs = null;

        try {
            con = DBConnection.getConnection();
            con.setAutoCommit(false);

            // 1️⃣ Create user
            String userSql =
                "INSERT INTO users (name, email, password, role, status) VALUES (?, ?, ?, 'nurse', 'active')";

            psUser = con.prepareStatement(userSql, Statement.RETURN_GENERATED_KEYS);
            psUser.setString(1, name);
            psUser.setString(2, email);
            psUser.setString(3, defaultPassword);
            psUser.executeUpdate();

            rs = psUser.getGeneratedKeys();
            if (!rs.next()) throw new SQLException("User ID not generated");
            int userId = rs.getInt(1);
            rs.close();

            // 2️⃣ Insert nurse
            String nurseSql =
                "INSERT INTO nurses " +
                "(name, email, phone, dob, address, profile_image, qualification, designation, experience_years, hospital_id, user_id, profile_status) " +
                "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 'pending')";

            psNurse = con.prepareStatement(nurseSql, Statement.RETURN_GENERATED_KEYS);
            psNurse.setString(1, name);
            psNurse.setString(2, email);
            psNurse.setString(3, phone);
            psNurse.setDate(4, dob);
            psNurse.setString(5, address);

            if (imageStream != null) {
                psNurse.setBlob(6, imageStream);
            } else {
                psNurse.setNull(6, Types.BLOB);
            }

            psNurse.setString(7, qualification);
            psNurse.setString(8, designation);
            psNurse.setInt(9, experienceYears);
            psNurse.setInt(10, hospitalId);
            psNurse.setInt(11, userId);

            psNurse.executeUpdate();

            rs = psNurse.getGeneratedKeys();
            if (!rs.next()) throw new SQLException("Nurse ID not generated");
            int nurseId = rs.getInt(1);
            rs.close();

            // 3️⃣ Insert nurse shift
            String shiftSql =
                "INSERT INTO nurse_shifts (nurse_id, hospital_id, start_time, end_time) VALUES (?, ?, ?, ?)";

            psShift = con.prepareStatement(shiftSql);
            psShift.setInt(1, nurseId);
            psShift.setInt(2, hospitalId);
            psShift.setTime(3, startTime);
            psShift.setTime(4, endTime);

            psShift.executeUpdate();

            con.commit();
            
            // ---------------- EMAIL NOTIFICATION (NURSE) ----------------
            try {
                String host = "smtp.gmail.com";
                String port = "587";
                final String fromEmail = "devopstrioglobal@gmail.com";
                final String fromPass  = "mdki ibrw zbas essn";

                Properties props = new Properties();
                props.put("mail.smtp.host", host);
                props.put("mail.smtp.port", port);
                props.put("mail.smtp.auth", "true");
                props.put("mail.smtp.starttls.enable", "true");

                Session mailSession = Session.getInstance(props, new Authenticator() {
                    @Override
                    protected PasswordAuthentication getPasswordAuthentication() {
                        return new PasswordAuthentication(fromEmail, fromPass);
                    }
                });

                Message message = new MimeMessage(mailSession);
                message.setFrom(new InternetAddress(fromEmail, "CareSuite Healthcare"));
                message.setRecipients(Message.RecipientType.TO, InternetAddress.parse(email));
                message.setSubject("Welcome to CareSuite – Nurse Login Details");

                String htmlContent = getNurseWelcomeEmailTemplate(name, email, defaultPassword, shift);
                message.setContent(htmlContent, "text/html; charset=UTF-8");
                
                Transport.send(message);
                System.out.println("✅ Welcome email sent to nurse: " + email);

            } catch (Exception mailEx) {
                System.err.println("❌ Failed to send email: " + mailEx.getMessage());
                mailEx.printStackTrace();
            }

            response.sendRedirect("HospitalDashboard.jsp?msg=NurseAdded");

        } catch (Exception e) {
            try { if (con != null) con.rollback(); } catch (Exception ignored) {}
            e.printStackTrace();
            response.sendRedirect("HospitalDashboard.jsp?error=NurseAddFailed");
        } finally {
            try { if (rs != null) rs.close(); } catch (Exception ignored) {}
            try { if (psUser != null) psUser.close(); } catch (Exception ignored) {}
            try { if (psNurse != null) psNurse.close(); } catch (Exception ignored) {}
            try { if (psShift != null) psShift.close(); } catch (Exception ignored) {}
            try { if (con != null) con.close(); } catch (Exception ignored) {}
        }
    }
    
    private String getNurseWelcomeEmailTemplate(String name, String email, String password, String shift) {
        return "<!DOCTYPE html>" +
               "<html lang=\"en\">" +
               "<head>" +
               "    <meta charset=\"UTF-8\">" +
               "    <meta name=\"viewport\" content=\"width=device-width, initial-scale=1.0\">" +
               "    <title>Welcome to CareSuite - Nurse Login Details</title>" +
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
               "        .credentials-box { border: 1px solid #e0e0e0; border-radius: 12px; padding: 25px; margin-bottom: 30px; }" +
               "        .detail-row { display: flex; padding: 12px 0; border-bottom: 1px solid #f0f0f0; }" +
               "        .detail-label { width: 140px; font-weight: 600; color: #111111; font-size: 14px; }" +
               "        .detail-value { flex: 1; color: #333333; font-size: 14px; }" +
               "        .warning-box { border: 1px solid #e0e0e0; border-radius: 4px; padding: 20px 25px; display: flex; align-items: center; margin-bottom: 30px; }" +
               "        .warning-icon { margin-right: 20px; }" +
               "        .warning-text { font-size: 11px; color: #111111; line-height: 1.5; }" +
               "        .login-btn { display: inline-block; background-color: #2e7d32; color: white; text-decoration: none; padding: 12px 30px; border-radius: 6px; font-weight: 600; margin-top: 10px; }" +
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
               "            <div class=\"greeting\">Hello " + escapeHtml(name) + ",</div>" +
               "            <div class=\"message\">" +
               "                You have been successfully onboarded to CareSuite Healthcare System in the role of <strong>Nurse</strong>." +
               "            </div>" +
               "            <div class=\"action-box\">" +
               "                <div class=\"action-title\">ACCOUNT STATUS</div>" +
               "                <div class=\"status-blocks\">" +
               "                    <div class=\"status-char\">A</div><div class=\"status-char\">C</div><div class=\"status-char\">T</div>" +
               "                    <div class=\"status-char\">I</div><div class=\"status-char\">V</div><div class=\"status-char\">E</div>" +
               "                </div>" +
               "                <div class=\"action-subtext\">Account Has Been <span>Created</span> Successfully</div>" +
               "            </div>" +
               "            <div class=\"credentials-box\">" +
               "                <div class=\"detail-row\"><div class=\"detail-label\">📧 Email:</div><div class=\"detail-value\">" + escapeHtml(email) + "</div></div>" +
               "                <div class=\"detail-row\"><div class=\"detail-label\">🔐 Temporary Password:</div><div class=\"detail-value\"><strong>" + escapeHtml(password) + "</strong></div></div>" +
               "                <div class=\"detail-row\"><div class=\"detail-label\">⏰ Assigned Shift:</div><div class=\"detail-value\">" + escapeHtml(shift) + "</div></div>" +
               "            </div>" +
               "            <div style=\"text-align: center; margin-bottom: 30px;\">" +
               "                <a href=\"http://localhost:8080/MediConnect/login.jsp\" class=\"login-btn\">🔑 Login to Your Account</a>" +
               "            </div>" +
               "            <div class=\"warning-box\">" +
               "                <div class=\"warning-icon\"><img src=\"https://img.icons8.com/color/48/000000/error--v1.png\" alt=\"Warning\" width=\"30\"></div>" +
               "                <div class=\"warning-text\">⚠ Please change your password immediately after first login for security purposes. Never share your credentials with anyone.</div>" +
               "            </div>" +
               "        </div>" +
               "        <div class=\"footer\">" +
               "            <div class=\"footer-links\">" +
               "                <a href=\"#\">Privacy Policy</a>" +
               "                <a href=\"#\">Terms of Service</a>" +
               "                <a href=\"#\">Cookie Policy</a>" +
               "            </div>" +
               "            <div class=\"footer-links\" style=\"margin-top: 10px;\">" +
               "                <a href=\"#\">GDPR Compliance</a>" +
               "                <a href=\"#\">Disclaimer</a>" +
               "            </div>" +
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