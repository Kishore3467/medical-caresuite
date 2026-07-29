package com.hospital.controller;

import java.io.IOException;
import java.sql.*;
import java.text.SimpleDateFormat;
import java.util.Date;
import java.util.Properties;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

import com.hospital.util.DBConnection;

import jakarta.mail.*;
import jakarta.mail.internet.*;

@WebServlet("/UpdateLeaveStatusServlet")
public class UpdateLeaveStatusServlet extends HttpServlet {

    /* ================= EMAIL CONFIG ================= */
    private static final String EMAIL_HOST = "smtp.gmail.com";
    private static final String EMAIL_PORT = "587";
    private static final String EMAIL_USERNAME = "devopstrioglobal@gmail.com";
    private static final String EMAIL_PASSWORD = "mdki ibrw zbas essn";
    private static final String CARE_SUITE_URL = "http://localhost:8080/MediConnect"; // Update with your URL

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        int leaveId = Integer.parseInt(request.getParameter("leave_id"));
        String status = request.getParameter("status");
        String rejectionReason = request.getParameter("rejection_reason");

        System.out.println("🔔 UpdateLeaveStatusServlet | leaveId=" + leaveId + ", status=" + status);

        try (Connection con = DBConnection.getConnection()) {

            /* ================= 1. UPDATE LEAVE ================= */
            PreparedStatement ps;
            if ("rejected".equals(status) && rejectionReason != null && !rejectionReason.isEmpty()) {
                ps = con.prepareStatement(
                    "UPDATE doctor_leaves " +
                    "SET status=?, updated_at=NOW(), " +
                    "reason = CONCAT(reason, ' (Rejected: ', ?, ')') " +
                    "WHERE id=?"
                );
                ps.setString(1, status);
                ps.setString(2, rejectionReason);
                ps.setInt(3, leaveId);
            } else {
                ps = con.prepareStatement(
                    "UPDATE doctor_leaves SET status=?, updated_at=NOW() WHERE id=?"
                );
                ps.setString(1, status);
                ps.setInt(2, leaveId);
            }

            if (ps.executeUpdate() == 0) {
                response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                return;
            }

            /* ================= 2. IF APPROVED → HANDLE PATIENTS ================= */
            if ("approved".equals(status)) {
                handleApprovedLeave(con, leaveId);
            }

            response.setStatus(HttpServletResponse.SC_OK);

        } catch (Exception e) {
            e.printStackTrace();
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
        }
    }

    private void handleApprovedLeave(Connection con, int leaveId) throws SQLException {
        // Get leave details
        PreparedStatement leavePs = con.prepareStatement(
            "SELECT dl.doctor_id, dl.leave_date, dl.reason as leave_reason, " +
            "d.name as doctor_name, d.specialization " +
            "FROM doctor_leaves dl " +
            "JOIN doctors d ON dl.doctor_id = d.id " +
            "WHERE dl.id=?"
        );
        leavePs.setInt(1, leaveId);

        ResultSet leaveRs = leavePs.executeQuery();
        if (!leaveRs.next()) {
            return;
        }

        int doctorId = leaveRs.getInt("doctor_id");
        String leaveDate = leaveRs.getString("leave_date");
        String leaveReason = leaveRs.getString("leave_reason");
        String doctorName = leaveRs.getString("doctor_name");
        String specialization = leaveRs.getString("specialization");

        System.out.println("📅 Leave approved | doctorId=" + doctorId + ", date=" + leaveDate);

        // Get affected appointments
        PreparedStatement apptPs = con.prepareStatement(
            "SELECT a.id, a.appointment_date, a.status, " +
            "p.email, p.name as patient_name, " +
            "h.name as hospital_name " +
            "FROM appointments a " +
            "JOIN patients p ON p.id = a.patient_id " +
            "JOIN doctors d ON d.id = a.doctor_id " +
            "JOIN hospitals h ON h.id = a.hospital_id " +
            "WHERE a.doctor_id=? AND DATE(a.appointment_date)=? " +
            "AND a.status IN ('pending','confirmed','scheduled')"
        );
        apptPs.setInt(1, doctorId);
        apptPs.setString(2, leaveDate);

        ResultSet rs = apptPs.executeQuery();
        int affected = 0;

        while (rs.next()) {
            int appointmentId = rs.getInt("id");
            String appointmentDateTime = rs.getString("appointment_date");
            String appointmentStatus = rs.getString("status");
            String patientEmail = rs.getString("email");
            String patientName = rs.getString("patient_name");
            String hospitalName = rs.getString("hospital_name");

            // Cancel appointment
            PreparedStatement upd = con.prepareStatement(
                "UPDATE appointments SET status='cancelled', " +
                "cancellation_reason='Doctor on leave', updated_at=NOW() WHERE id=?"
            );
            upd.setInt(1, appointmentId);
            upd.executeUpdate();

            // Send email notification
            try {
                sendPatientEmailTemplate(patientEmail, patientName, leaveDate, 
                                       appointmentDateTime, doctorName, specialization,
                                       leaveReason, hospitalName);
                System.out.println("✅ Email sent to: " + patientEmail);
                
                // Optional: Send SMS notification
                
                
            } catch (Exception e) {
                System.err.println("❌ Failed to send email to " + patientEmail + ": " + e.getMessage());
            }

            affected++;
        }

        System.out.println("📊 Total appointments cancelled = " + affected);
    }

    /* ================= BEAUTIFUL EMAIL TEMPLATE ================= */
    private void sendPatientEmailTemplate(String toEmail, String patientName, 
                                        String leaveDate, String appointmentDateTime,
                                        String doctorName, String specialization,
                                        String leaveReason, String hospitalName) throws Exception {

        // Format dates for better display
        String formattedLeaveDate = formatDate(leaveDate);
        String formattedAppointmentDate = formatDateTime(appointmentDateTime);
        String currentDate = formatDate(new SimpleDateFormat("yyyy-MM-dd").format(new Date()));

        String subject = "🚨 Important: Your Appointment Has Been Cancelled - CareSuite";

        // Create HTML email template
        String htmlBody = createEmailTemplate(patientName, formattedLeaveDate, 
                                            formattedAppointmentDate, doctorName,
                                            specialization, leaveReason, hospitalName,
                                            currentDate);

        // Create plain text version for email clients that don't support HTML
        String plainText = createPlainTextEmail(patientName, formattedLeaveDate,
                                               formattedAppointmentDate, doctorName,
                                               specialization, leaveReason, hospitalName);

        // Send email
        sendEmail(toEmail, subject, htmlBody, plainText);
    }

    private String createEmailTemplate(String patientName, String leaveDate,
                                     String appointmentDateTime, String doctorName,
                                     String specialization, String leaveReason,
                                     String hospitalName, String currentDate) {

        return "<!DOCTYPE html>" +
               "<html lang=\"en\">" +
               "<head>" +
               "    <meta charset=\"UTF-8\">" +
               "    <meta name=\"viewport\" content=\"width=device-width, initial-scale=1.0\">" +
               "    <title>Appointment Cancellation - CareSuite</title>" +
               "    <style>" +
               "        * { margin: 0; padding: 0; box-sizing: border-box; }" +
               "        body { font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif; line-height: 1.6; color: #333; background: #f8fafc; }" +
               "        .container { max-width: 600px; margin: 0 auto; background: white; border-radius: 12px; overflow: hidden; box-shadow: 0 10px 30px rgba(0,0,0,0.1); }" +
               "        .header { background: linear-gradient(135deg, #2E7D32, #1e6b47); color: white; padding: 30px; text-align: center; }" +
               "        .header h1 { font-size: 28px; margin-bottom: 10px; font-weight: 700; }" +
               "        .header p { font-size: 16px; opacity: 0.9; }" +
               "        .content { padding: 40px; }" +
               "        .alert-box { background: linear-gradient(135deg, #ff4444, #ff6b6b); color: white; padding: 25px; border-radius: 10px; margin-bottom: 30px; text-align: center; box-shadow: 0 5px 15px rgba(255, 68, 68, 0.3); }" +
               "        .alert-box h2 { font-size: 24px; margin-bottom: 10px; font-weight: 700; }" +
               "        .alert-box p { font-size: 16px; opacity: 0.95; }" +
               "        .info-box { background: #f8f9fa; border-radius: 10px; padding: 25px; margin: 25px 0; border-left: 5px solid #2E7D32; }" +
               "        .info-box h3 { color: #2E7D32; margin-bottom: 15px; font-size: 20px; font-weight: 600; }" +
               "        .info-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 15px; margin-top: 15px; }" +
               "        .info-item { padding: 12px; background: white; border-radius: 8px; border: 1px solid #e9ecef; }" +
               "        .info-label { font-weight: 600; color: #495057; font-size: 14px; margin-bottom: 5px; }" +
               "        .info-value { color: #212529; font-size: 16px; font-weight: 500; }" +
               "        .cta-box { text-align: center; margin: 35px 0; padding: 30px; background: linear-gradient(135deg, #e9f5ef, #d4edda); border-radius: 10px; border: 2px solid #c3e6cb; }" +
               "        .cta-button { display: inline-block; background: linear-gradient(135deg, #2E7D32, #4caf50); color: white; padding: 16px 40px; text-decoration: none; border-radius: 50px; font-weight: 700; font-size: 18px; box-shadow: 0 6px 20px rgba(46, 125, 50, 0.3); transition: all 0.3s ease; border: none; cursor: pointer; }" +
               "        .cta-button:hover { transform: translateY(-3px); box-shadow: 0 8px 25px rgba(46, 125, 50, 0.4); background: linear-gradient(135deg, #1e6b47, #2E7D32); }" +
               "        .options-grid { display: grid; grid-template-columns: repeat(2, 1fr); gap: 20px; margin: 30px 0; }" +
               "        .option-card { background: white; border-radius: 10px; padding: 20px; border: 2px solid #e9ecef; transition: all 0.3s ease; }" +
               "        .option-card:hover { border-color: #2E7D32; transform: translateY(-5px); box-shadow: 0 10px 20px rgba(0,0,0,0.1); }" +
               "        .option-icon { font-size: 32px; margin-bottom: 15px; color: #2E7D32; }" +
               "        .option-title { font-weight: 600; color: #2E7D32; margin-bottom: 10px; font-size: 18px; }" +
               "        .footer { text-align: center; padding: 30px; background: #2c3e50; color: white; border-radius: 0 0 12px 12px; }" +
               "        .footer p { margin: 8px 0; font-size: 14px; opacity: 0.8; }" +
               "        .cancelled-stamp { position: relative; display: inline-block; padding: 8px 25px; background: linear-gradient(135deg, #ff4444, #dc3545); color: white; border-radius: 5px; font-weight: 700; font-size: 16px; text-transform: uppercase; letter-spacing: 2px; transform: rotate(-5deg); box-shadow: 0 4px 12px rgba(220, 53, 69, 0.3); margin: 20px 0; }" +
               "        .urgency-note { background: #fff3cd; border: 2px solid #ffeaa7; border-radius: 8px; padding: 20px; margin: 25px 0; text-align: center; color: #856404; }" +
               "        .urgency-note strong { color: #d32f2f; }" +
               "        .cancellation-reason { background: #ffe5e5; border-radius: 8px; padding: 20px; margin: 20px 0; border-left: 5px solid #ff4444; }" +
               "        @media (max-width: 600px) {" +
               "            .info-grid, .options-grid { grid-template-columns: 1fr; }" +
               "            .content { padding: 20px; }" +
               "            .header { padding: 20px; }" +
               "        }" +
               "    </style>" +
               "</head>" +
               "<body>" +
               "    <div class=\"container\">" +
               "        <div class=\"header\">" +
               "            <h1>🏥 CareSuite Healthcare</h1>" +
               "            <p>Compassionate Healthcare Solutions</p>" +
               "        </div>" +
               "        " +
               "        <div class=\"content\">" +
               "            <div class=\"alert-box\">" +
               "                <h2>🚨 APPOINTMENT CANCELLED</h2>" +
               "                <p>Important Notice Regarding Your Upcoming Appointment</p>" +
               "            </div>" +
               "            " +
               "            <h2 style=\"color: #2E7D32; margin-bottom: 20px;\">Dear " + patientName + ",</h2>" +
               "            " +
               "            <div class=\"cancelled-stamp\">CANCELLED</div>" +
               "            " +
               "            <p style=\"font-size: 18px; margin-bottom: 25px; color: #555;\">" +
               "                We regret to inform you that your scheduled appointment has been cancelled due to unforeseen circumstances." +
               "            </p>" +
               "            " +
               "            <div class=\"info-box\">" +
               "                <h3>📋 Appointment Details</h3>" +
               "                <div class=\"info-grid\">" +
               "                    <div class=\"info-item\">" +
               "                        <div class=\"info-label\">Appointment Date & Time</div>" +
               "                        <div class=\"info-value\">" + appointmentDateTime + "</div>" +
               "                    </div>" +
               "                    <div class=\"info-item\">" +
               "                        <div class=\"info-label\">Doctor</div>" +
               "                        <div class=\"info-value\">Dr. " + doctorName + "</div>" +
               "                    </div>" +
               "                    <div class=\"info-item\">" +
               "                        <div class=\"info-label\">Specialization</div>" +
               "                        <div class=\"info-value\">" + specialization + "</div>" +
               "                    </div>" +
               "                    <div class=\"info-item\">" +
               "                        <div class=\"info-label\">Hospital</div>" +
               "                        <div class=\"info-value\">" + hospitalName + "</div>" +
               "                    </div>" +
               "                </div>" +
               "            </div>" +
               "            " +
               "            <div class=\"cancellation-reason\">" +
               "                <h3 style=\"color: #ff4444; margin-bottom: 10px;\">❌ Reason for Cancellation</h3>" +
               "                <p style=\"font-size: 16px; color: #333;\">" +
               "                    <strong>Dr. " + doctorName + "</strong> will be unavailable on " + leaveDate + " due to: <br>" +
               "                    <strong>" + leaveReason + "</strong>" +
               "                </p>" +
               "            </div>" +
               "            " +
               "            <div class=\"urgency-note\">" +
               "                <strong>⚠️ IMPORTANT:</strong> Your health is our priority. Please reschedule your appointment at your earliest convenience." +
               "            </div>" +
               "            " +
               "            <div class=\"cta-box\">" +
               "                <h3 style=\"color: #2E7D32; margin-bottom: 20px; font-size: 22px;\">Book a New Appointment</h3>" +
               "                <p style=\"margin-bottom: 25px; color: #555;\">" +
               "                    We have multiple slots available! Book your new appointment now to continue your healthcare journey." +
               "                </p>" +
               "                <a href=\"" + CARE_SUITE_URL + "/Bookappointment.jsp\" class=\"cta-button\">" +
               "                    📅 BOOK NEW APPOINTMENT" +
               "                </a>" +
               "            </div>" +
               "            " +
               "            <h3 style=\"color: #2E7D32; margin: 30px 0 20px; font-size: 22px;\">🔄 Alternative Options</h3>" +
               "            <div class=\"options-grid\">" +
               "                <div class=\"option-card\">" +
               "                    <div class=\"option-icon\">👨‍⚕️</div>" +
               "                    <div class=\"option-title\">Same Doctor</div>" +
               "                    <p>Check availability for other dates with Dr. " + doctorName + "</p>" +
               "                </div>" +
               "                <div class=\"option-card\">" +
               "                    <div class=\"option-icon\">🏥</div>" +
               "                    <div class=\"option-title\">Other Specialists</div>" +
               "                    <p>Consult with other doctors in the same specialization</p>" +
               "                </div>" +
               "                <div class=\"option-card\">" +
               "                    <div class=\"option-icon\">📹</div>" +
               "                    <div class=\"option-title\">Video Consultation</div>" +
               "                    <p>Remote consultation from the comfort of your home</p>" +
               "                </div>" +
               "                <div class=\"option-card\">" +
               "                    <div class=\"option-icon\">🚨</div>" +
               "                    <div class=\"option-title\">Urgent Care</div>" +
               "                    <p>Emergency services available 24/7</p>" +
               "                </div>" +
               "            </div>" +
               "            " +
               "            <div style=\"background: #f8f9fa; border-radius: 10px; padding: 25px; margin: 30px 0; border: 2px solid #e9ecef;\">" +
               "                <h3 style=\"color: #2E7D32; margin-bottom: 15px;\">📞 Need Assistance?</h3>" +
               "                <div style=\"display: grid; grid-template-columns: repeat(auto-fit, minmax(200px, 1fr)); gap: 15px;\">" +
               "                    <div>" +
               "                        <strong style=\"color: #2E7D32;\">Customer Support:</strong><br>" +
               "                        📞 +1-800-CARE-SUITE<br>" +
               "                        📧 support@caresuite.com" +
               "                    </div>" +
               "                    <div>" +
               "                        <strong style=\"color: #2E7D32;\">Hospital Contact:</strong><br>" +
               "                        🏥 " + hospitalName + "<br>" +
               "                        📞 +91-XXXXXX-XXXX" +
               "                    </div>" +
               "                </div>" +
               "            </div>" +
               "            " +
               "            <p style=\"text-align: center; margin-top: 30px; color: #666; font-size: 14px;\">" +
               "                <strong>We sincerely apologize for any inconvenience caused.</strong><br>" +
               "                Your health and satisfaction are our top priorities." +
               "            </p>" +
               "        </div>" +
               "        " +
               "        <div class=\"footer\">" +
               "            <p>© 2023 CareSuite Healthcare. All rights reserved.</p>" +
               "            <p>This is an automated notification. Please do not reply to this email.</p>" +
               "            <p>" + currentDate + "</p>" +
               "        </div>" +
               "    </div>" +
               "</body>" +
               "</html>";

    }

    private String createPlainTextEmail(String patientName, String leaveDate,
                                      String appointmentDateTime, String doctorName,
                                      String specialization, String leaveReason,
                                      String hospitalName) {

        return "IMPORTANT: APPOINTMENT CANCELLED\n" +
               "==================================\n\n" +
               "Dear " + patientName + ",\n\n" +
               "We regret to inform you that your scheduled appointment has been cancelled.\n\n" +
               "APPOINTMENT DETAILS:\n" +
               "---------------------\n" +
               "Date & Time: " + appointmentDateTime + "\n" +
               "Doctor: Dr. " + doctorName + "\n" +
               "Specialization: " + specialization + "\n" +
               "Hospital: " + hospitalName + "\n\n" +
               "REASON FOR CANCELLATION:\n" +
               "------------------------\n" +
               "Dr. " + doctorName + " will be unavailable on " + leaveDate + "\n" +
               "Reason: " + leaveReason + "\n\n" +
               "NEXT STEPS:\n" +
               "-----------\n" +
               "1. Your appointment has been automatically cancelled\n" +
               "2. Please book a new appointment at your convenience\n" +
               "3. Multiple slots are available with:\n" +
               "   - Same doctor on other dates\n" +
               "   - Other specialists in same field\n" +
               "   - Video consultation options\n\n" +
               "BOOK NEW APPOINTMENT:\n" +
               "---------------------\n" +
               "Visit: " + CARE_SUITE_URL + "/Bookappointment.jsp\n\n" +
               "CONTACT INFORMATION:\n" +
               "-------------------\n" +
               "Customer Support: +1-800-CARE-SUITE\n" +
               "Email: support@caresuite.com\n" +
               "Hospital: " + hospitalName + "\n\n" +
               "We sincerely apologize for any inconvenience caused.\n" +
               "Your health and satisfaction are our top priorities.\n\n" +
               "Best regards,\n" +
               "CareSuite Healthcare Team\n" +
               "© 2023 CareSuite Healthcare. All rights reserved.";
    }

    private void sendEmail(String toEmail, String subject, String htmlBody, String plainText) throws Exception {
        Properties props = new Properties();
        props.put("mail.smtp.host", EMAIL_HOST);
        props.put("mail.smtp.port", EMAIL_PORT);
        props.put("mail.smtp.auth", "true");
        props.put("mail.smtp.starttls.enable", "true");
        props.put("mail.smtp.ssl.trust", EMAIL_HOST);

        Session session = Session.getInstance(props,
            new Authenticator() {
                protected PasswordAuthentication getPasswordAuthentication() {
                    return new PasswordAuthentication(EMAIL_USERNAME, EMAIL_PASSWORD);
                }
            });

        try {
            Message message = new MimeMessage(session);
            message.setFrom(new InternetAddress(EMAIL_USERNAME, "CareSuite Healthcare"));
            message.setRecipients(Message.RecipientType.TO, InternetAddress.parse(toEmail));
            message.setSubject(subject);
            message.setSentDate(new Date());

            // Create multipart message for HTML and plain text
            MimeMultipart multipart = new MimeMultipart("alternative");

            // Plain text part
            MimeBodyPart textPart = new MimeBodyPart();
            textPart.setText(plainText, "utf-8");

            // HTML part
            MimeBodyPart htmlPart = new MimeBodyPart();
            htmlPart.setContent(htmlBody, "text/html; charset=utf-8");

            // Add parts to multipart
            multipart.addBodyPart(textPart);
            multipart.addBodyPart(htmlPart);

            // Set multipart as message content
            message.setContent(multipart);

            // Send message
            Transport.send(message);
            System.out.println("✅ Professional email sent successfully to: " + toEmail);

        } catch (MessagingException e) {
            System.err.println("❌ Failed to send email: " + e.getMessage());
            throw e;
        }
    }

    private void sendSMSNotification(String phoneNumber, String patientName, 
                                   String leaveDate, String doctorName) {
        // Optional: Implement SMS notification
        // You can integrate with Twilio, Nexmo, AWS SNS, etc.
        if (phoneNumber != null && !phoneNumber.isEmpty()) {
            try {
                String smsBody = "CareSuite Alert: Your appt with Dr." + doctorName + 
                               " on " + leaveDate + " is cancelled. Book new slot: " + 
                               CARE_SUITE_URL + "/Bookappointment.jsp";
                System.out.println("📱 SMS would be sent to " + phoneNumber + ": " + smsBody);
                // Uncomment and implement your SMS service:
                // sendSMSViaService(phoneNumber, smsBody);
            } catch (Exception e) {
                System.err.println("❌ SMS sending failed: " + e.getMessage());
            }
        }
    }

    private String formatDate(String dateStr) {
        try {
            SimpleDateFormat inputFormat = new SimpleDateFormat("yyyy-MM-dd");
            SimpleDateFormat outputFormat = new SimpleDateFormat("EEEE, MMMM d, yyyy");
            return outputFormat.format(inputFormat.parse(dateStr));
        } catch (Exception e) {
            return dateStr;
        }
    }

    private String formatDateTime(String dateTimeStr) {
        try {
            SimpleDateFormat inputFormat = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss");
            SimpleDateFormat outputFormat = new SimpleDateFormat("EEEE, MMMM d, yyyy 'at' hh:mm a");
            return outputFormat.format(inputFormat.parse(dateTimeStr));
        } catch (Exception e) {
            return dateTimeStr;
        }
    }
}