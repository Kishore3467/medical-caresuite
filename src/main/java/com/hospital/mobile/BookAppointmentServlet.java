package com.hospital.mobile;

import java.io.IOException;
import java.io.PrintWriter;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Statement;
import java.sql.Time;
import java.util.Calendar;
import java.util.Properties;

import jakarta.mail.*;
import jakarta.mail.internet.*;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

@WebServlet("/api/mobile/patient/book-appointment")
public class BookAppointmentServlet extends HttpServlet {
    
    // Email configuration
    private static final String SMTP_HOST = "smtp.gmail.com";
    private static final String SMTP_PORT = "587";
    private static final String EMAIL_USERNAME = "devopstrioglobal@gmail.com";
    private static final String EMAIL_PASSWORD = "mdki ibrw zbas essn";

    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        response.setContentType("application/json");
        PrintWriter out = response.getWriter();

        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            int doctorId = Integer.parseInt(request.getParameter("doctorId"));
            int hospitalId = Integer.parseInt(request.getParameter("hospitalId"));
            int userId = Integer.parseInt(request.getParameter("userId"));
            String appointmentDate = request.getParameter("appointmentDate");
            
            System.out.println("=== BOOK APPOINTMENT HIT ===");
            System.out.println("Doctor ID: " + doctorId);
            System.out.println("Hospital ID: " + hospitalId);
            System.out.println("User ID: " + userId);
            System.out.println("Date: " + appointmentDate);

            Class.forName("com.mysql.cj.jdbc.Driver");
            conn = DriverManager.getConnection(
                "jdbc:mysql://findmyflat-db-poc.mysql.database.azure.com:3306/mediconnect?useSSL=true",
                "fmfadmin",
                "@Azure#2025Db!"
            );

            // Get patient_id
            ps = conn.prepareStatement("SELECT id FROM patients WHERE user_id=?");
            ps.setInt(1, userId);
            rs = ps.executeQuery();
            int patientId = 0;
            if (rs.next()) {
                patientId = rs.getInt("id");
            }
            rs.close(); 
            ps.close();
            
            // Get patient email and name from users table
            ps = conn.prepareStatement("SELECT name, email FROM users WHERE id=?");
            ps.setInt(1, userId);
            rs = ps.executeQuery();
            String patientName = "";
            String patientEmail = "";
            if (rs.next()) {
                patientName = rs.getString("name");
                patientEmail = rs.getString("email");
            }
            rs.close(); 
            ps.close();

            // Get slot start time
            ps = conn.prepareStatement("SELECT start_time FROM doctor_slots WHERE doctor_id=? AND hospital_id=?");
            ps.setInt(1, doctorId);
            ps.setInt(2, hospitalId);
            rs = ps.executeQuery();
            Time startTime = null;
            if (rs.next()) {
                startTime = rs.getTime("start_time");
            }
            rs.close(); 
            ps.close();
            
            // Get doctor name, specialization and hospital name
            String doctorName = "";
            String specialization = "";
            String hospitalName = "";
            
            ps = conn.prepareStatement("SELECT name, specialization FROM doctors WHERE id=?");
            ps.setInt(1, doctorId);
            rs = ps.executeQuery();
            if (rs.next()) {
                doctorName = rs.getString("name");
                specialization = rs.getString("specialization");
            }
            rs.close();
            ps.close();
            
            ps = conn.prepareStatement("SELECT name FROM hospitals WHERE id=?");
            ps.setInt(1, hospitalId);
            rs = ps.executeQuery();
            if (rs.next()) {
                hospitalName = rs.getString("name");
            }
            rs.close();
            ps.close();

            // Calculate next available time slot (every 10 minutes)
            Time newAppointmentTime = startTime;
            ps = conn.prepareStatement(
                "SELECT appointment_time FROM appointments WHERE doctor_id=? AND hospital_id=? AND appointment_date=? ORDER BY appointment_time DESC LIMIT 1");
            ps.setInt(1, doctorId);
            ps.setInt(2, hospitalId);
            ps.setString(3, appointmentDate);
            rs = ps.executeQuery();
            
            if (rs.next()) {
                Time lastTime = rs.getTime("appointment_time");
                Calendar cal = Calendar.getInstance();
                cal.setTime(lastTime);
                cal.add(Calendar.MINUTE, 10);
                newAppointmentTime = new Time(cal.getTimeInMillis());
            }
            rs.close();
            ps.close();

            // Insert appointment
            ps = conn.prepareStatement(
                "INSERT INTO appointments (patient_id, doctor_id, hospital_id, appointment_date, appointment_time, status) VALUES (?, ?, ?, ?, ?, 'pending')",
                Statement.RETURN_GENERATED_KEYS);

            ps.setInt(1, patientId);
            ps.setInt(2, doctorId);
            ps.setInt(3, hospitalId);
            ps.setString(4, appointmentDate);
            ps.setTime(5, newAppointmentTime);
            ps.executeUpdate();
            
            // Get generated appointment ID
            ResultSet generatedKeys = ps.getGeneratedKeys();
            int appointmentId = 0;
            if (generatedKeys.next()) {
                appointmentId = generatedKeys.getInt(1);
            }
            generatedKeys.close();
            ps.close();
            
            // Setup mail session
            Properties props = new Properties();
            props.put("mail.smtp.auth", "true");
            props.put("mail.smtp.starttls.enable", "true");
            props.put("mail.smtp.host", SMTP_HOST);
            props.put("mail.smtp.port", SMTP_PORT);
            
            Session mailSession = Session.getInstance(props, new Authenticator() {
                protected PasswordAuthentication getPasswordAuthentication() {
                    return new PasswordAuthentication(EMAIL_USERNAME, EMAIL_PASSWORD);
                }
            });
            
            // Send HTML email to patient
            if (patientEmail != null && !patientEmail.isEmpty()) {
                sendPatientEmail(mailSession, patientEmail, patientName, doctorName, 
                                specialization, appointmentDate, newAppointmentTime.toString(), 
                                hospitalName, appointmentId);
            }
            
            // Send HTML email to doctor
            String doctorEmail = getDoctorEmail(conn, doctorId);
            if (doctorEmail != null && !doctorEmail.isEmpty()) {
                sendDoctorEmail(mailSession, doctorEmail, doctorName, patientName, 
                               appointmentDate, newAppointmentTime.toString(), hospitalName, 
                               patientEmail, appointmentId);
            }

            out.print("{\"success\": true, \"message\": \"Appointment booked successfully\", \"appointmentId\": " + appointmentId + "}");

        } catch (Exception e) {
            e.printStackTrace();
            out.print("{\"success\": false, \"message\": \"" + e.getMessage() + "\"}");
        } finally {
            try { if (rs != null) rs.close(); } catch (Exception ignored) {}
            try { if (ps != null) ps.close(); } catch (Exception ignored) {}
            try { if (conn != null) conn.close(); } catch (Exception ignored) {}
        }
    }
    
    private String getDoctorEmail(Connection conn, int doctorId) {
        String email = null;
        try (PreparedStatement ps = conn.prepareStatement("SELECT email FROM doctors WHERE id=?")) {
            ps.setInt(1, doctorId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    email = rs.getString("email");
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return email;
    }
    
    private void sendPatientEmail(Session session, String toEmail, String patientName, 
                                   String doctorName, String specialization, 
                                   String appointmentDate, String bookedSlot, 
                                   String hospitalName, int appointmentId) {
        try {
            Message message = new MimeMessage(session);
            message.setFrom(new InternetAddress(EMAIL_USERNAME, "CareSuite Healthcare"));
            message.setRecipients(Message.RecipientType.TO, InternetAddress.parse(toEmail));
            message.setSubject("Appointment Confirmed with Dr. " + doctorName + " - CareSuite");

            String htmlContent = createPatientEmailTemplate(
                patientName, doctorName, specialization, appointmentDate, 
                bookedSlot, hospitalName, appointmentId
            );

            message.setContent(htmlContent, "text/html; charset=utf-8");
            Transport.send(message);
            System.out.println("Patient email sent to: " + toEmail);
            
        } catch (Exception e) {
            System.err.println("Failed to send patient email: " + e.getMessage());
        }
    }
    
    private void sendDoctorEmail(Session session, String toEmail, String doctorName, 
                                  String patientName, String appointmentDate, 
                                  String bookedSlot, String hospitalName, 
                                  String patientEmail, int appointmentId) {
        try {
            Message message = new MimeMessage(session);
            message.setFrom(new InternetAddress(EMAIL_USERNAME, "CareSuite Healthcare"));
            message.setRecipients(Message.RecipientType.TO, InternetAddress.parse(toEmail));
            message.setSubject("New Appointment: " + patientName + " - " + appointmentDate);

            String htmlContent = createDoctorEmailTemplate(
                doctorName, patientName, appointmentDate, bookedSlot, 
                hospitalName, patientEmail, appointmentId
            );

            message.setContent(htmlContent, "text/html; charset=utf-8");
            Transport.send(message);
            System.out.println("Doctor email sent to: " + toEmail);
            
        } catch (Exception e) {
            System.err.println("Failed to send doctor email: " + e.getMessage());
        }
    }
    
    private String createPatientEmailTemplate(String patientName, String doctorName, 
                                               String specialization, String appointmentDate,
                                               String bookedSlot, String hospitalName, 
                                               int appointmentId) {
        return "<!DOCTYPE html>" +
               "<html lang=\"en\">" +
               "<head>" +
               "    <meta charset=\"UTF-8\">" +
               "    <meta name=\"viewport\" content=\"width=device-width, initial-scale=1.0\">" +
               "    <title>Appointment Confirmation</title>" +
               "    <style>" +
               "        * { margin: 0; padding: 0; box-sizing: border-box; }" +
               "        body { font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif; line-height: 1.6; color: #111827; background-color: #F9FAFB; }" +
               "        .email-container { max-width: 600px; margin: 0 auto; background: #FFFFFF; border-radius: 12px; overflow: hidden; box-shadow: 0 4px 20px rgba(0, 0, 0, 0.1); }" +
               "        .header { background: linear-gradient(135deg, #8CB369 0%, #5B8C5A 100%); color: #FFFFFF; padding: 40px 30px; text-align: center; }" +
               "        .logo { font-size: 28px; font-weight: 700; margin-bottom: 15px; }" +
               "        .greeting { font-size: 24px; margin: 20px 0 10px; }" +
               "        .content { padding: 40px 30px; }" +
               "        .confirmation-message { font-size: 18px; color: #111827; margin-bottom: 30px; font-weight: 500; }" +
               "        .appointment-card { background: #F9FAFB; border-radius: 10px; padding: 25px; margin: 25px 0; border-left: 4px solid #8CB369; }" +
               "        .detail-row { display: flex; margin-bottom: 15px; padding-bottom: 15px; border-bottom: 1px solid #E5E7EB; }" +
               "        .detail-label { font-weight: 600; color: #111827; min-width: 150px; }" +
               "        .detail-value { color: #6B7280; }" +
               "        .status-badge { display: inline-block; padding: 8px 16px; background: #E8F5E9; color: #2E7D32; border-radius: 20px; font-weight: 600; font-size: 14px; }" +
               "        .instructions { background: #E8F5E9; padding: 20px; border-radius: 10px; margin: 25px 0; }" +
               "        .instructions h3 { color: #2E7D32; margin-bottom: 15px; }" +
               "        .instructions ul { list-style: none; padding-left: 0; }" +
               "        .instructions li { padding: 8px 0; padding-left: 30px; position: relative; }" +
               "        .instructions li:before { content: '✓'; position: absolute; left: 0; color: #8CB369; font-weight: bold; }" +
               "        .footer { background: #F9FAFB; padding: 25px 30px; text-align: center; color: #6B7280; border-top: 1px solid #E5E7EB; }" +
               "        .contact-info { margin-top: 15px; font-size: 14px; }" +
               "        .appointment-id { background: #f0f0f0; padding: 10px; border-radius: 8px; text-align: center; margin-top: 20px; font-size: 14px; }" +
               "        @media (max-width: 600px) { .content { padding: 25px 20px; } .detail-row { flex-direction: column; } .detail-label { margin-bottom: 5px; } }" +
               "    </style>" +
               "</head>" +
               "<body>" +
               "    <div class=\"email-container\">" +
               "        <div class=\"header\">" +
               "            <div class=\"logo\">🏥 CareSuite</div>" +
               "            <div class=\"greeting\">Appointment Confirmed!</div>" +
               "        </div>" +
               "        <div class=\"content\">" +
               "            <div class=\"confirmation-message\">" +
               "                Dear " + patientName + ",<br>" +
               "                Your appointment has been successfully booked with Dr. " + doctorName + "." +
               "            </div>" +
               "            <div class=\"appointment-card\">" +
               "                <div class=\"detail-row\"><div class=\"detail-label\">Doctor:</div><div class=\"detail-value\">Dr. " + doctorName + " (" + specialization + ")</div></div>" +
               "                <div class=\"detail-row\"><div class=\"detail-label\">Date & Time:</div><div class=\"detail-value\">" + appointmentDate + " at " + bookedSlot + "</div></div>" +
               "                <div class=\"detail-row\"><div class=\"detail-label\">Hospital:</div><div class=\"detail-value\">" + hospitalName + "</div></div>" +
               "                <div class=\"detail-row\"><div class=\"detail-label\">Status:</div><div class=\"detail-value\"><span class=\"status-badge\">Confirmed</span></div></div>" +
               "            </div>" +
               "            <div class=\"instructions\">" +
               "                <h3>📋 Important Instructions:</h3>" +
               "                <ul>" +
               "                    <li>Please arrive 15 minutes before your appointment time</li>" +
               "                    <li>Bring your ID and any previous medical records</li>" +
               "                    <li>Carry your health insurance card if applicable</li>" +
               "                    <li>Inform us if you need to cancel or reschedule</li>" +
               "                </ul>" +
               "            </div>" +
               "            <div class=\"appointment-id\">" +
               "                <strong>Appointment ID:</strong> APT" + String.format("%08d", appointmentId) + "<br>" +
               "                <small>Please quote this ID for any inquiries</small>" +
               "            </div>" +
               "        </div>" +
               "        <div class=\"footer\">" +
               "            <p>Thank you for choosing CareSuite for your healthcare needs.</p>" +
               "            <div class=\"contact-info\">" +
               "                <p>📧 support@caresuite.com | 📞 +1 (555) 123-4567</p>" +
               "            </div>" +
               "            <p style=\"margin-top: 15px; font-size: 12px; color: #9CA3AF;\">This is an automated message. Please do not reply.</p>" +
               "        </div>" +
               "    </div>" +
               "</body>" +
               "</html>";
    }
    
    private String createDoctorEmailTemplate(String doctorName, String patientName, 
                                               String appointmentDate, String bookedSlot,
                                               String hospitalName, String patientEmail, 
                                               int appointmentId) {
        return "<!DOCTYPE html>" +
               "<html lang=\"en\">" +
               "<head>" +
               "    <meta charset=\"UTF-8\">" +
               "    <meta name=\"viewport\" content=\"width=device-width, initial-scale=1.0\">" +
               "    <title>New Appointment Notification</title>" +
               "    <style>" +
               "        * { margin: 0; padding: 0; box-sizing: border-box; }" +
               "        body { font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif; line-height: 1.6; color: #111827; background-color: #F9FAFB; }" +
               "        .email-container { max-width: 600px; margin: 0 auto; background: #FFFFFF; border-radius: 12px; overflow: hidden; box-shadow: 0 4px 20px rgba(0, 0, 0, 0.1); }" +
               "        .header { background: linear-gradient(135deg, #8CB369 0%, #5B8C5A 100%); color: #FFFFFF; padding: 40px 30px; text-align: center; }" +
               "        .logo { font-size: 28px; font-weight: 700; margin-bottom: 15px; }" +
               "        .greeting { font-size: 24px; margin: 20px 0 10px; }" +
               "        .content { padding: 40px 30px; }" +
               "        .notification-message { font-size: 18px; color: #111827; margin-bottom: 30px; font-weight: 500; }" +
               "        .appointment-card { background: #F9FAFB; border-radius: 10px; padding: 25px; margin: 25px 0; border-left: 4px solid #8CB369; }" +
               "        .detail-row { display: flex; margin-bottom: 15px; padding-bottom: 15px; border-bottom: 1px solid #E5E7EB; }" +
               "        .detail-label { font-weight: 600; color: #111827; min-width: 150px; }" +
               "        .detail-value { color: #6B7280; }" +
               "        .patient-info { background: #E8F5E9; padding: 20px; border-radius: 10px; margin: 25px 0; }" +
               "        .footer { background: #F9FAFB; padding: 25px 30px; text-align: center; color: #6B7280; border-top: 1px solid #E5E7EB; }" +
               "        .appointment-id { background: #f0f0f0; padding: 10px; border-radius: 8px; text-align: center; margin-top: 20px; font-size: 14px; }" +
               "        @media (max-width: 600px) { .content { padding: 25px 20px; } .detail-row { flex-direction: column; } }" +
               "    </style>" +
               "</head>" +
               "<body>" +
               "    <div class=\"email-container\">" +
               "        <div class=\"header\">" +
               "            <div class=\"logo\">👨‍⚕️ CareSuite</div>" +
               "            <div class=\"greeting\">New Appointment Scheduled</div>" +
               "        </div>" +
               "        <div class=\"content\">" +
               "            <div class=\"notification-message\">" +
               "                Dear Dr. " + doctorName + ",<br>" +
               "                A new appointment has been scheduled for you." +
               "            </div>" +
               "            <div class=\"appointment-card\">" +
               "                <div class=\"detail-row\"><div class=\"detail-label\">Patient:</div><div class=\"detail-value\">" + patientName + "</div></div>" +
               "                <div class=\"detail-row\"><div class=\"detail-label\">Date & Time:</div><div class=\"detail-value\">" + appointmentDate + " at " + bookedSlot + "</div></div>" +
               "                <div class=\"detail-row\"><div class=\"detail-label\">Hospital:</div><div class=\"detail-value\">" + hospitalName + "</div></div>" +
               "                <div class=\"detail-row\"><div class=\"detail-label\">Patient Email:</div><div class=\"detail-value\">" + patientEmail + "</div></div>" +
               "                <div class=\"detail-row\"><div class=\"detail-label\">Status:</div><div class=\"detail-value\">Pending Confirmation</div></div>" +
               "            </div>" +
               "            <div class=\"patient-info\">" +
               "                <h3>📅 Appointment Reminder</h3>" +
               "                <p>Please make sure to update your schedule and prepare any necessary documents for this appointment.</p>" +
               "            </div>" +
               "            <div class=\"appointment-id\">" +
               "                <strong>Appointment ID:</strong> APT" + String.format("%08d", appointmentId) +
               "            </div>" +
               "        </div>" +
               "        <div class=\"footer\">" +
               "            <p>CareSuite Healthcare Management System</p>" +
               "            <div class=\"contact-info\">" +
               "                <p>📧 support@caresuite.com | 📞 +1 (555) 123-4567</p>" +
               "            </div>" +
               "        </div>" +
               "    </div>" +
               "</body>" +
               "</html>";
    }
}