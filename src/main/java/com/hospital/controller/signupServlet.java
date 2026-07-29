package com.hospital.controller;

import java.io.*;
import javax.servlet.*;
import javax.servlet.annotation.*;
import javax.servlet.http.*;
import javax.servlet.http.Part;

import java.sql.*;
import java.util.Properties;
import jakarta.mail.*;
import jakarta.mail.internet.*;
import com.hospital.util.DBConnection;

@WebServlet("/signupServlet")
@MultipartConfig(maxFileSize = 5 * 1024 * 1024)
public class signupServlet extends HttpServlet {
    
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

        String role = request.getParameter("role");
        String name = request.getParameter("name");
        String email = request.getParameter("email");
        String password = request.getParameter("password");
        String contact = request.getParameter("contact");
        String gender = request.getParameter("gender");
        String bloodGroup = request.getParameter("blood_group");
        String ageStr = request.getParameter("age");
        
        Integer age = null;
        if (ageStr != null && !ageStr.isEmpty()) {
            age = Integer.parseInt(ageStr);
        }

        try (Connection con = DBConnection.getConnection()) {

            con.setAutoCommit(false);

            int userId;
            String userRole = "";

            // 1️⃣ Insert into users table
            String insertUserSQL =
                "INSERT INTO users (name, email, password, role, status) VALUES (?, ?, ?, ?, 'active')";

            try (PreparedStatement psUser =
                     con.prepareStatement(insertUserSQL, Statement.RETURN_GENERATED_KEYS)) {

                psUser.setString(1, name);
                psUser.setString(2, email);
                psUser.setString(3, password);
                psUser.setString(4, role);
                psUser.executeUpdate();

                try (ResultSet rs = psUser.getGeneratedKeys()) {
                    if (!rs.next()) {
                        throw new SQLException("Failed to generate user ID");
                    }
                    userId = rs.getInt(1);
                }
            }

            // 2️⃣ Patient role
            if ("patient".equalsIgnoreCase(role)) {
                userRole = "Patient";
                String insertPatientSQL =
                    "INSERT INTO patients (name, email, contact, blood_group, gender, age, user_id) " +
                    "VALUES (?, ?, ?, ?, ?, ?, ?)";

                try (PreparedStatement psPatient = con.prepareStatement(insertPatientSQL)) {
                    psPatient.setString(1, name);
                    psPatient.setString(2, email);
                    psPatient.setString(3, contact);
                    psPatient.setString(4, bloodGroup);
                    psPatient.setString(5, gender);

                    if (age != null) {
                        psPatient.setInt(6, age);
                    } else {
                        psPatient.setNull(6, Types.INTEGER);
                    }

                    psPatient.setInt(7, userId);
                    psPatient.executeUpdate();
                }
                
                con.commit();
                sendRegistrationEmail(email, name, userRole, null);
                response.sendRedirect("login.jsp?registered=true");
            }
            // 3️⃣ Hospital role
            else if ("hospital".equalsIgnoreCase(role)) {
                userRole = "Hospital Administrator";
                
                String hospitalName = request.getParameter("hospitalName");
                String location = request.getParameter("location");
                String latitude = request.getParameter("latitude");
                String longitude = request.getParameter("longitude");
                String specialization = request.getParameter("specialization");
                String odsCode = request.getParameter("ods_code");
                String organisationType = request.getParameter("organisation_type");
                String phone = request.getParameter("phone");
                String officialEmail = request.getParameter("official_email");

                Part filePart = request.getPart("imageFile");
                InputStream imageStream =
                        (filePart != null && filePart.getSize() > 0)
                                ? filePart.getInputStream()
                                : null;

                String insertHospitalSQL =
                    "INSERT INTO hospitals " +
                    "(name, ods_code, location, latitude, longitude, specialization, organisation_type, phone, official_email, image, admin_id, verification_status) " +
                    "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 'PENDING')";

                try (PreparedStatement psHospital = con.prepareStatement(insertHospitalSQL, Statement.RETURN_GENERATED_KEYS)) {

                    psHospital.setString(1, hospitalName);
                    psHospital.setString(2, odsCode);
                    psHospital.setString(3, location);
                    psHospital.setDouble(4, Double.parseDouble(latitude));
                    psHospital.setDouble(5, Double.parseDouble(longitude));
                    psHospital.setString(6, specialization);
                    psHospital.setString(7, organisationType);
                    psHospital.setString(8, phone);
                    psHospital.setString(9, officialEmail);

                    if (imageStream != null) {
                        psHospital.setBlob(10, imageStream);
                    } else {
                        psHospital.setNull(10, Types.BLOB);
                    }

                    psHospital.setInt(11, userId);
                    psHospital.executeUpdate();
                    
                    try (ResultSet generatedKeys = psHospital.getGeneratedKeys()) {
                        if (generatedKeys.next()) {
                            int hospitalId = generatedKeys.getInt(1);
                            
                            con.commit();
                            sendRegistrationEmail(email, name, userRole, hospitalName);
                            
                            HttpSession session = request.getSession();
                            session.setAttribute("user_id", userId);
                            session.setAttribute("hospital_id", hospitalId);
                            session.setAttribute("userId", userId);
                            session.setAttribute("name", name);
                            session.setAttribute("role", role);
                            session.setAttribute("email", email);
                            session.setAttribute("hasActivePlan", false);
                            session.setAttribute("hospitalStatus", "PENDING");
                            
                            response.sendRedirect("plans.jsp");
                            return;
                        } else {
                            throw new SQLException("Failed to get hospital ID");
                        }
                    }
                }
            }

        } catch (SQLIntegrityConstraintViolationException e) {
            request.setAttribute("error", "Email already registered!");
            request.getRequestDispatcher("signup.jsp").forward(request, response);

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("error.jsp");
        }
    }
   
    private void sendRegistrationEmail(String toEmail, String name, String role, String hospitalName) {
        try {
            Message message = new MimeMessage(mailSession);
            message.setFrom(new InternetAddress(EMAIL_USERNAME, "CareSuite Hospital"));
            message.setRecipients(Message.RecipientType.TO, InternetAddress.parse(toEmail));
            message.setSubject("Welcome to CareSuite - Registration Successful!");
            
            String htmlContent = getEmailTemplate(name, role, hospitalName);
            message.setContent(htmlContent, "text/html; charset=utf-8");
            
            new Thread(() -> {
                try {
                    Transport.send(message);
                    System.out.println("Registration email sent successfully to: " + toEmail);
                } catch (MessagingException e) {
                    System.err.println("Failed to send email to " + toEmail + ": " + e.getMessage());
                }
            }).start();
            
        } catch (Exception e) {
            System.err.println("Error preparing email: " + e.getMessage());
        }
    }
    
    private String getEmailTemplate(String name, String role, String hospitalName) {
        String roleDisplay = role != null ? role : "Member";
        String hospitalDisplay = hospitalName != null ? " for " + hospitalName : "";
        
        return "<!DOCTYPE html>" +
               "<html lang=\"en\">" +
               "<head>" +
               "    <meta charset=\"UTF-8\">" +
               "    <meta name=\"viewport\" content=\"width=device-width, initial-scale=1.0\">" +
               "    <title>Welcome to CareSuite</title>" +
               "    <style>" +
               "        * {" +
               "            margin: 0;" +
               "            padding: 0;" +
               "            box-sizing: border-box;" +
               "            font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, Helvetica, Arial, sans-serif;" +
               "        }" +
               "        body {" +
               "            background-color: #ffffff;" +
               "            color: #111111;" +
               "        }" +
               "        .email-container {" +
               "            max-width: 650px;" +
               "            margin: 0 auto;" +
               "            background: #ffffff;" +
               "        }" +
               "        .logo-section {" +
               "            padding: 20px 25px;" +
               "            display: flex;" +
               "            align-items: center;" +
               "            gap: 12px;" +
               "        }" +
               "        .logo-section img {" +
               "            max-height: 40px;" +
               "        }" +
               "        .logo-text {" +
               "            font-size: 20px;" +
               "            font-weight: 700;" +
               "            color: #2e7d32;" +
               "            letter-spacing: -0.5px;" +
               "        }" +
               "        .banner-section img {" +
               "            width: 100%;" +
               "            height: auto;" +
               "            display: block;" +
               "            border: none;" +
               "        }" +
               "        .content {" +
               "            padding: 35px 25px;" +
               "        }" +
               "        .greeting {" +
               "            font-size: 16px;" +
               "            color: #111111;" +
               "            margin-bottom: 20px;" +
               "        }" +
               "        .message {" +
               "            font-size: 16px;" +
               "            color: #111111;" +
               "            margin-bottom: 35px;" +
               "            line-height: 1.6;" +
               "            text-transform: capitalize;" +
               "        }" +
               "        .action-box {" +
               "            border: 1px solid #e0e0e0;" +
               "            border-radius: 12px;" +
               "            padding: 35px 20px;" +
               "            margin-bottom: 40px;" +
               "            text-align: center;" +
               "        }" +
               "        .action-title {" +
               "            font-size: 12px;" +
               "            text-transform: uppercase;" +
               "            color: #111111;" +
               "            margin-bottom: 25px;" +
               "            letter-spacing: 0.5px;" +
               "        }" +
               "        .role-blocks {" +
               "            display: flex;" +
               "            justify-content: center;" +
               "            gap: 10px;" +
               "            margin-bottom: 20px;" +
               "        }" +
               "        .role-char {" +
               "            border: 1px solid #666666;" +
               "            padding: 10px 15px;" +
               "            font-size: 24px;" +
               "            color: #111111;" +
               "            border-radius: 2px;" +
               "            text-transform: uppercase;" +
               "        }" +
               "        .action-subtext {" +
               "            font-size: 11px;" +
               "            color: #111111;" +
               "        }" +
               "        .action-subtext span {" +
               "            color: #2e7d32;" +
               "            font-weight: 600;" +
               "        }" +
               "        .warning-box {" +
               "            border: 1px solid #e0e0e0;" +
               "            border-radius: 4px;" +
               "            padding: 20px 25px;" +
               "            display: flex;" +
               "            align-items: center;" +
               "        }" +
               "        .warning-icon {" +
               "            margin-right: 20px;" +
               "        }" +
               "        .warning-text {" +
               "            font-size: 11px;" +
               "            color: #111111;" +
               "            line-height: 1.5;" +
               "        }" +
               "        .footer {" +
               "            padding: 40px 25px 30px;" +
               "            text-align: center;" +
               "            border-top: 1px solid #f0f0f0;" +
               "        }" +
               "        .footer-links {" +
               "            margin-bottom: 12px;" +
               "        }" +
               "        .footer-links a {" +
               "            color: #111111;" +
               "            text-decoration: none;" +
               "            font-size: 12px;" +
               "            margin: 0 8px;" +
               "            border-bottom: 1px solid #666666;" +
               "            padding-bottom: 1px;" +
               "        }" +
               "        .social-icons {" +
               "            margin: 25px 0;" +
               "        }" +
               "        .social-icons a {" +
               "            display: inline-block;" +
               "            width: 36px;" +
               "            height: 36px;" +
               "            line-height: 34px;" +
               "            border: 1px solid #4caf50;" +
               "            border-radius: 50%;" +
               "            margin: 0 8px;" +
               "            color: #4caf50;" +
               "            text-decoration: none;" +
               "            font-size: 14px;" +
               "        }" +
               "        .copyright {" +
               "            color: #111111;" +
               "            font-size: 11px;" +
               "            line-height: 1.6;" +
               "            margin-bottom: 20px;" +
               "        }" +
               "        .bottom-bar {" +
               "            background-color: #388e3c;" +
               "            color: white;" +
               "            text-align: center;" +
               "            padding: 12px;" +
               "            font-size: 10px;" +
               "            font-weight: 600;" +
               "        }" +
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
               "                A Successful Registration Was Detected On Your CareSuite Account. Welcome To Our Healthcare Family As A " + escapeHtml(roleDisplay) + escapeHtml(hospitalDisplay) + ". Please Use The Portal Below To Validate Your Account. Your Registration Is Complete And Can Now Be Used." +
               "            </div>" +
               "            <div class=\"action-box\">" +
               "                <div class=\"action-title\">YOUR ACCOUNT STATUS</div>" +
               "                <div class=\"role-blocks\">" +
               "                    <div class=\"role-char\">A</div>" +
               "                    <div class=\"role-char\">C</div>" +
               "                    <div class=\"role-char\">T</div>" +
               "                    <div class=\"role-char\">I</div>" +
               "                    <div class=\"role-char\">V</div>" +
               "                    <div class=\"role-char\">E</div>" +
               "                </div>" +
               "                <div class=\"action-subtext\">Account Is <span>Ready</span> - Login Now</div>" +
               "            </div>" +
               "            <div class=\"warning-box\">" +
               "                <div class=\"warning-icon\">" +
               "                    <img src=\"https://img.icons8.com/color/48/000000/error--v1.png\" alt=\"Warning\" width=\"30\">" + 
               "                </div>" +
               "                <div class=\"warning-text\">" +
               "                    If You Did Not Attempt To Register, Please Ignore This Email And Secure<br>" +
               "                    Your Account Immediately. Never Share Your Credentials With Anyone<br>" +
               "                    CareSuite Will Never Ask For It." +
               "                </div>" +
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
               "                <a href=\"#\">in</a>" +
               "                <a href=\"#\">f</a>" +
               "                <a href=\"#\">ig</a>" +
               "                <a href=\"#\">yt</a>" +
               "            </div>" +
               "            <div class=\"copyright\">" +
               "                Copyright 2026 Devopstrio Ltd. All rights reserved.<br>" +
               "                We are located at 128, City Road, London, EC1V 2NX<br>" +
               "                United Kingdom" +
               "            </div>" +
               "        </div>" +
               "        <div class=\"bottom-bar\">" +
               "            © 2026 Devopstrio. All rights reserved." +
               "        </div>" +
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