// NurseApi.java
package com.hospital.mobile;

import java.io.IOException;
import java.io.PrintWriter;
import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.Properties;

import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import org.json.JSONArray;
import org.json.JSONObject;

import com.hospital.util.DBConnection;

import jakarta.mail.Authenticator;
import jakarta.mail.Message;
import jakarta.mail.PasswordAuthentication;
import jakarta.mail.Session;
import jakarta.mail.Transport;
import jakarta.mail.internet.InternetAddress;
import jakarta.mail.internet.MimeMessage;

@WebServlet("/api/mobile/nurse")
public class NurseApi extends HttpServlet {
    
    private static final long serialVersionUID = 1L;
    
    // Email configuration
    private static final String SMTP_HOST = "smtp.gmail.com";
    private static final String SMTP_PORT = "587";
    private static final String EMAIL_USERNAME = "devopstrioglobal@gmail.com";
    private static final String EMAIL_PASSWORD = "mdki ibrw zbas essn";
    
    private Session mailSession;
    
    @Override
    public void init() {
        // Initialize email session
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

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        response.setContentType("application/json");
        PrintWriter out = response.getWriter();
        
        String action = request.getParameter("action");
        System.out.println("NurseApi doGet called with action: " + action);

        try {
            if ("details".equals(action)) {
                getNurseDetails(request, out);
            } else if ("doctors".equals(action)) {
                getDoctors(request, out);
            } else if ("appointments".equals(action)) {
                getAppointments(request, out);
            } else if ("patients".equals(action)) {
                getPatients(request, out);
            }else if ("profile".equals(action)) {
                getProfile(request, out);
            } else {
                JSONObject error = new JSONObject();
                error.put("success", false);
                error.put("message", "Invalid action: " + action);
                out.print(error.toString());
            }
        } catch (Exception e) {
            e.printStackTrace();
            JSONObject error = new JSONObject();
            error.put("success", false);
            error.put("message", "Server error: " + e.getMessage());
            out.print(error.toString());
        }
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        response.setContentType("application/json");
        PrintWriter out = response.getWriter();
        
        String action = request.getParameter("action");
        System.out.println("NurseApi doPost called with action: " + action);

        try {
            if ("saveVitals".equals(action)) {
                saveVitals(request, out);
            } else if ("updateAppointmentStatus".equals(action)) {
                updateAppointmentStatus(request, out);
            } else {
                JSONObject error = new JSONObject();
                error.put("success", false);
                error.put("message", "Invalid action: " + action);
                out.print(error.toString());
            }
        } catch (Exception e) {
            e.printStackTrace();
            JSONObject error = new JSONObject();
            error.put("success", false);
            error.put("message", "Server error: " + e.getMessage());
            out.print(error.toString());
        }
    }

    /*
     ===========================
     NURSE DETAILS
     ===========================
     */

    private void getNurseDetails(HttpServletRequest request, PrintWriter out) throws Exception {
        int userId = Integer.parseInt(request.getParameter("userId"));
        System.out.println("Getting nurse details for userId: " + userId);

        Connection conn = DBConnection.getConnection();
        PreparedStatement ps = conn.prepareStatement(
            "SELECT n.id, n.name, n.hospital_id, h.name AS hospital_name " +
            "FROM nurses n " +
            "JOIN hospitals h ON n.hospital_id = h.id " +
            "WHERE n.user_id=?"
        );
        ps.setInt(1, userId);
        ResultSet rs = ps.executeQuery();

        JSONObject result = new JSONObject();
        if (rs.next()) {
            result.put("success", true);
            result.put("name", rs.getString("name"));
            result.put("hospitalId", rs.getInt("hospital_id"));
            result.put("hospitalName", rs.getString("hospital_name"));
            result.put("nurseId", rs.getInt("id"));
            System.out.println("Nurse found: " + rs.getString("name"));
        } else {
            result.put("success", false);
            result.put("message", "Nurse not found for userId: " + userId);
            System.out.println("No nurse found for userId: " + userId);
        }

        out.print(result.toString());

        rs.close();
        ps.close();
        conn.close();
    }

    /*
     ===========================
     DOCTORS LIST
     ===========================
     */

    private void getDoctors(HttpServletRequest request, PrintWriter out) throws Exception {
        int hospitalId = Integer.parseInt(request.getParameter("hospitalId"));
        System.out.println("Getting doctors for hospitalId: " + hospitalId);

        Connection conn = DBConnection.getConnection();
        PreparedStatement ps = conn.prepareStatement(
            "SELECT id, name, specialization FROM doctors WHERE hospital_id=? ORDER BY name"
        );
        ps.setInt(1, hospitalId);
        ResultSet rs = ps.executeQuery();

        JSONArray doctors = new JSONArray();
        while (rs.next()) {
            JSONObject d = new JSONObject();
            d.put("id", rs.getInt("id"));
            d.put("name", rs.getString("name"));
            d.put("specialization", rs.getString("specialization"));
            doctors.put(d);
        }

        JSONObject result = new JSONObject();
        result.put("success", true);
        result.put("doctors", doctors);
        result.put("count", doctors.length());

        out.print(result.toString());

        rs.close();
        ps.close();
        conn.close();
    }

    /*
     ===========================
     PATIENT LIST
     ===========================
     */

    /*
 ===========================
 PATIENT LIST
 ===========================
*/

private void getPatients(HttpServletRequest request, PrintWriter out) throws Exception {

    int hospitalId = Integer.parseInt(request.getParameter("hospitalId"));
    System.out.println("Getting patients for hospitalId: " + hospitalId);

    Connection conn = DBConnection.getConnection();

    PreparedStatement ps = conn.prepareStatement(
        "SELECT DISTINCT p.id, p.name, p.gender, p.age, p.contact, p.email, p.blood_group " +
        "FROM patients p " +
        "JOIN appointments a ON p.id = a.patient_id " +
        "WHERE a.hospital_id = ? " +
        "ORDER BY p.id DESC"
    );

    ps.setInt(1, hospitalId);

    ResultSet rs = ps.executeQuery();

    JSONArray patients = new JSONArray();

    while (rs.next()) {

        JSONObject p = new JSONObject();

        p.put("id", rs.getInt("id"));
        p.put("name", rs.getString("name"));
        p.put("gender", rs.getString("gender"));
        p.put("age", rs.getInt("age"));
        p.put("contact", rs.getString("contact"));
        p.put("email", rs.getString("email"));
        p.put("blood_group", rs.getString("blood_group"));

        patients.put(p);
    }

    JSONObject result = new JSONObject();
    result.put("success", true);
    result.put("patients", patients);

    out.print(result.toString());

    rs.close();
    ps.close();
    conn.close();
}

    /*
     ===========================
     APPOINTMENTS WITH VITALS
     ===========================
     */

    private void getAppointments(HttpServletRequest request, PrintWriter out) throws Exception {
        int hospitalId = Integer.parseInt(request.getParameter("hospitalId"));
        String doctorParam = request.getParameter("doctorId");
        
        System.out.println("Getting appointments for hospitalId: " + hospitalId + ", doctorId: " + doctorParam);

        Connection conn = DBConnection.getConnection();

        String sql = 
            "SELECT a.id, a.appointment_date, a.appointment_time, a.status, a.patient_arrived, " +
            "p.id AS patient_id, " +
            "COALESCE(p.name, wp.patient_name) AS patientName, " +
            "p.contact AS patientPhone, " +
            "d.id AS doctorId, " +
            "d.name AS doctorName, " +
            "d.specialization, " +
            "h.name AS hospitalName, " +
            "h.location AS hospitalAddress, " +
            "pr.prescription, " +
            "pr.age, pr.blood_pressure, pr.sugar_level, pr.weight, pr.height, " +
            "pr.temperature, pr.respiratory_rate, pr.pulse_rate, pr.notes " +
            "FROM appointments a " +
            "LEFT JOIN patients p ON a.patient_id = p.id " +
            "LEFT JOIN walkin_patients wp ON a.id = wp.appointment_id " +
            "JOIN doctors d ON a.doctor_id = d.id " +
            "JOIN hospitals h ON a.hospital_id = h.id " +
            "LEFT JOIN prescriptions pr ON a.id = pr.appointment_id " +
            "WHERE a.hospital_id=?";

        if (doctorParam != null && !doctorParam.equals("0") && !doctorParam.isEmpty()) {
            sql += " AND a.doctor_id=?";
        }

        sql += " ORDER BY a.appointment_date DESC, a.appointment_time DESC";

        PreparedStatement ps = conn.prepareStatement(sql);
        ps.setInt(1, hospitalId);

        if (doctorParam != null && !doctorParam.equals("0") && !doctorParam.isEmpty()) {
            ps.setInt(2, Integer.parseInt(doctorParam));
        }

        ResultSet rs = ps.executeQuery();

        JSONArray appointments = new JSONArray();

        while (rs.next()) {
            JSONObject app = new JSONObject();
            app.put("id", rs.getInt("id"));
            app.put("title", rs.getString("patientName") + " with Dr. " + rs.getString("doctorName"));

            String date = rs.getDate("appointment_date").toString();
            app.put("start", date);

            JSONObject props = new JSONObject();
            props.put("patientName", rs.getString("patientName"));
            props.put("patientId", rs.getInt("patient_id"));
            props.put("patientPhone", rs.getString("patientPhone"));
            props.put("doctorName", rs.getString("doctorName"));
            props.put("doctorId", rs.getInt("doctorId"));
            props.put("specialty", rs.getString("specialization"));
            props.put("status", rs.getString("status"));
            props.put("patientArrived", rs.getInt("patient_arrived") == 1);
            props.put("hospitalName", rs.getString("hospitalName"));
            props.put("hospitalAddress", rs.getString("hospitalAddress"));
            props.put("prescription", rs.getString("prescription"));
            props.put("appointmentTime", rs.getString("appointment_time"));

            // Add vitals data if available
            if (rs.getObject("age") != null) {
                props.put("age", rs.getInt("age"));
                props.put("bloodPressure", rs.getString("blood_pressure"));
                props.put("sugarLevel", rs.getString("sugar_level"));
                props.put("weight", rs.getBigDecimal("weight"));
                props.put("height", rs.getBigDecimal("height"));
                props.put("temperature", rs.getBigDecimal("temperature"));
                props.put("respiratoryRate", rs.getInt("respiratory_rate"));
                props.put("pulseRate", rs.getInt("pulse_rate"));
                props.put("notes", rs.getString("notes"));
            }

            app.put("extendedProps", props);
            appointments.put(app);
        }

        JSONObject result = new JSONObject();
        result.put("success", true);
        result.put("appointments", appointments);
        result.put("count", appointments.length());

        out.print(result.toString());

        rs.close();
        ps.close();
        conn.close();
    }

    /*
     ===========================
     SAVE VITALS
     ===========================
     */

    private void saveVitals(HttpServletRequest request, PrintWriter out) throws Exception {
        System.out.println("=== saveVitals called ===");
        
        // Get parameters
        int appointmentId = Integer.parseInt(request.getParameter("appointmentId"));
        int patientId = Integer.parseInt(request.getParameter("patientId"));
        int doctorId = Integer.parseInt(request.getParameter("doctorId"));
        int hospitalId = Integer.parseInt(request.getParameter("hospitalId"));
        
        int age = Integer.parseInt(request.getParameter("age"));
        String bloodPressure = request.getParameter("bloodPressure");
        String sugarLevel = request.getParameter("sugarLevel");
        BigDecimal weight = new BigDecimal(request.getParameter("weight"));
        BigDecimal height = new BigDecimal(request.getParameter("height"));
        
        String temperatureStr = request.getParameter("temperature");
        String respiratoryRateStr = request.getParameter("respiratoryRate");
        String pulseRateStr = request.getParameter("pulseRate");
        String notes = request.getParameter("notes");

        System.out.println("Saving vitals for appointmentId: " + appointmentId);
        System.out.println("PatientId: " + patientId + ", DoctorId: " + doctorId);

        Connection conn = null;
        String patientEmail = "";
        String patientName = "";
        String doctorName = "";
        String hospitalName = "";
        String appointmentDate = "";

        try {
            conn = DBConnection.getConnection();
            
            // Get patient and appointment details for email
            String patientQuery = "SELECT u.email, p.name AS patient_name, " +
                                 "d.name AS doctor_name, h.name AS hospital_name, " +
                                 "DATE_FORMAT(a.appointment_date, '%Y-%m-%d') as appointment_date " +
                                 "FROM users u " +
                                 "JOIN patients p ON u.id = p.user_id " +
                                 "JOIN appointments a ON p.id = a.patient_id " +
                                 "JOIN doctors d ON a.doctor_id = d.id " +
                                 "JOIN hospitals h ON a.hospital_id = h.id " +
                                 "WHERE a.id = ?";
            
            PreparedStatement psPatient = conn.prepareStatement(patientQuery);
            psPatient.setInt(1, appointmentId);
            ResultSet rsPatient = psPatient.executeQuery();
            
            if (rsPatient.next()) {
                patientEmail = rsPatient.getString("email");
                patientName = rsPatient.getString("patient_name");
                doctorName = rsPatient.getString("doctor_name");
                hospitalName = rsPatient.getString("hospital_name");
                appointmentDate = rsPatient.getString("appointment_date");
            }
            rsPatient.close();
            psPatient.close();

            conn.setAutoCommit(false);

            // Check if prescription already exists
            String checkSQL = "SELECT id FROM prescriptions WHERE appointment_id=?";
            PreparedStatement psCheck = conn.prepareStatement(checkSQL);
            psCheck.setInt(1, appointmentId);
            ResultSet rsCheck = psCheck.executeQuery();

            if (rsCheck.next()) {
                // Update existing prescription
                String updateSQL = 
                    "UPDATE prescriptions SET age=?, blood_pressure=?, sugar_level=?, " +
                    "weight=?, height=?, temperature=?, respiratory_rate=?, pulse_rate=?, notes=? " +
                    "WHERE appointment_id=?";
                
                PreparedStatement psUpdate = conn.prepareStatement(updateSQL);
                psUpdate.setInt(1, age);
                psUpdate.setString(2, bloodPressure);
                psUpdate.setString(3, sugarLevel);
                psUpdate.setBigDecimal(4, weight);
                psUpdate.setBigDecimal(5, height);
                
                if (temperatureStr != null && !temperatureStr.isEmpty()) {
                    psUpdate.setBigDecimal(6, new BigDecimal(temperatureStr));
                } else {
                    psUpdate.setNull(6, java.sql.Types.DECIMAL);
                }
                
                if (respiratoryRateStr != null && !respiratoryRateStr.isEmpty()) {
                    psUpdate.setInt(7, Integer.parseInt(respiratoryRateStr));
                } else {
                    psUpdate.setNull(7, java.sql.Types.INTEGER);
                }
                
                if (pulseRateStr != null && !pulseRateStr.isEmpty()) {
                    psUpdate.setInt(8, Integer.parseInt(pulseRateStr));
                } else {
                    psUpdate.setNull(8, java.sql.Types.INTEGER);
                }
                
                psUpdate.setString(9, notes);
                psUpdate.setInt(10, appointmentId);
                
                psUpdate.executeUpdate();
                psUpdate.close();
                
                System.out.println("Updated existing prescription");
            } else {
                // Insert new prescription
                String insertSQL = 
                    "INSERT INTO prescriptions " +
                    "(appointment_id, doctor_id, patient_id, age, hospital_id, prescription, " +
                    "blood_pressure, sugar_level, weight, height, " +
                    "temperature, respiratory_rate, pulse_rate, notes) " +
                    "VALUES (?, ?, ?, ?, ?, '', ?, ?, ?, ?, ?, ?, ?, ?)";

                PreparedStatement psInsert = conn.prepareStatement(insertSQL);
                psInsert.setInt(1, appointmentId);
                psInsert.setInt(2, doctorId);
                psInsert.setInt(3, patientId);
                psInsert.setInt(4, age);
                psInsert.setInt(5, hospitalId);
                psInsert.setString(6, bloodPressure);
                psInsert.setString(7, sugarLevel);
                psInsert.setBigDecimal(8, weight);
                psInsert.setBigDecimal(9, height);

                if (temperatureStr != null && !temperatureStr.isEmpty()) {
                    psInsert.setBigDecimal(10, new BigDecimal(temperatureStr));
                } else {
                    psInsert.setNull(10, java.sql.Types.DECIMAL);
                }

                if (respiratoryRateStr != null && !respiratoryRateStr.isEmpty()) {
                    psInsert.setInt(11, Integer.parseInt(respiratoryRateStr));
                } else {
                    psInsert.setNull(11, java.sql.Types.INTEGER);
                }

                if (pulseRateStr != null && !pulseRateStr.isEmpty()) {
                    psInsert.setInt(12, Integer.parseInt(pulseRateStr));
                } else {
                    psInsert.setNull(12, java.sql.Types.INTEGER);
                }

                psInsert.setString(13, notes);
                
                psInsert.executeUpdate();
                psInsert.close();
                
                System.out.println("Inserted new prescription");
            }

            rsCheck.close();
            psCheck.close();

            // Update appointment status to 'confirmed'
            PreparedStatement psUpdate = conn.prepareStatement(
                "UPDATE appointments SET status='confirmed', patient_arrived=1 WHERE id=?"
            );
            psUpdate.setInt(1, appointmentId);
            psUpdate.executeUpdate();
            psUpdate.close();

            conn.commit();
            
            // Send beautiful HTML email notification
            if (patientEmail != null && !patientEmail.isEmpty()) {
                sendVitalsEmail(patientEmail, patientName, doctorName, hospitalName, 
                               appointmentDate, String.valueOf(age), bloodPressure, 
                               sugarLevel, weight.toString(), height.toString(), 
                               temperatureStr, respiratoryRateStr, pulseRateStr, notes);
            }

            JSONObject result = new JSONObject();
            result.put("success", true);
            result.put("message", "Vitals saved successfully");
            result.put("appointmentId", appointmentId);
            result.put("status", "confirmed");
            result.put("patientEmailSent", !patientEmail.isEmpty());

            out.print(result.toString());

        } catch (Exception e) {
            if (conn != null) {
                try {
                    conn.rollback();
                } catch (Exception ex) {
                    ex.printStackTrace();
                }
            }
            e.printStackTrace();
            throw e;
        } finally {
            if (conn != null) {
                conn.setAutoCommit(true);
                conn.close();
            }
        }
    }
    private void getProfile(HttpServletRequest request, PrintWriter out) throws Exception {

        int userId = Integer.parseInt(request.getParameter("userId"));
        System.out.println("Fetching nurse profile for userId: " + userId);

        Connection conn = DBConnection.getConnection();

        String sql =
            "SELECT n.id, n.name, n.email, n.phone, n.dob, n.address, " +
            "n.profile_image, n.qualification, n.experience_years, " +
            "h.id AS hospital_id, h.name AS hospital_name " +
            "FROM nurses n " +
            "JOIN hospitals h ON n.hospital_id = h.id " +
            "WHERE n.user_id = ?";

        PreparedStatement ps = conn.prepareStatement(sql);
        ps.setInt(1, userId);

        ResultSet rs = ps.executeQuery();

        JSONObject result = new JSONObject();

        if (rs.next()) {

            result.put("success", true);
            result.put("id", rs.getInt("id"));
            result.put("name", rs.getString("name"));
            result.put("email", rs.getString("email"));
            result.put("phone", rs.getString("phone"));
            result.put("dob", rs.getString("dob"));
            result.put("address", rs.getString("address"));
            result.put("hospitalId", rs.getInt("hospital_id"));
            result.put("hospitalName", rs.getString("hospital_name"));
            result.put("qualification", rs.getString("qualification"));
            result.put("experience", rs.getInt("experience_years"));

            byte[] imageBytes = rs.getBytes("profile_image");

            if (imageBytes != null) {
                String base64 = java.util.Base64.getEncoder().encodeToString(imageBytes);
                result.put("profileImage", "data:image/jpeg;base64," + base64);
            } else {
                result.put("profileImage", JSONObject.NULL);
            }

        } else {

            result.put("success", false);
            result.put("message", "Nurse profile not found");

        }

        out.print(result.toString());

        rs.close();
        ps.close();
        conn.close();
    }

    /*
     ===========================
     UPDATE APPOINTMENT STATUS
     ===========================
     */

    private void updateAppointmentStatus(HttpServletRequest request, PrintWriter out) throws Exception {
        int appointmentId = Integer.parseInt(request.getParameter("appointmentId"));
        String status = request.getParameter("status");
        
        System.out.println("Updating appointment status: " + appointmentId + " to " + status);

        Connection conn = DBConnection.getConnection();
        PreparedStatement ps = conn.prepareStatement(
            "UPDATE appointments SET status=? WHERE id=?"
        );
        ps.setString(1, status);
        ps.setInt(2, appointmentId);
        
        int updated = ps.executeUpdate();

        JSONObject result = new JSONObject();
        if (updated > 0) {
            result.put("success", true);
            result.put("message", "Status updated successfully");
        } else {
            result.put("success", false);
            result.put("message", "Appointment not found");
        }

        out.print(result.toString());

        ps.close();
        conn.close();
    }

    /*
     ===========================
     SEND VITALS EMAIL
     ===========================
     */

    private void sendVitalsEmail(String patientEmail, String patientName, String doctorName, 
            String hospitalName, String appointmentDate, String age, 
            String bloodPressure, String sugarLevel, String weight, 
            String height, String temperature, String respiratoryRate, 
            String pulseRate, String notes) {

new Thread(() -> {
try {
Message message = new MimeMessage(mailSession);
message.setFrom(new InternetAddress(EMAIL_USERNAME, "CareSuite Hospital"));
message.setRecipients(Message.RecipientType.TO, InternetAddress.parse(patientEmail));
message.setSubject("Vitals Recorded - Appointment with Dr. " + doctorName);

// Create beautiful HTML email content
String htmlContent = createVitalsEmailTemplate(
patientName, doctorName, hospitalName, appointmentDate,
age, bloodPressure, sugarLevel, weight, height,
temperature, respiratoryRate, pulseRate, notes
);

message.setContent(htmlContent, "text/html; charset=utf-8");
Transport.send(message);

System.out.println("Vitals email sent successfully to: " + patientEmail);

} catch (Exception e) {
System.err.println("Failed to send vitals email to " + patientEmail + ": " + e.getMessage());
e.printStackTrace();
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
"        * {" +
"            margin: 0;" +
"            padding: 0;" +
"            box-sizing: border-box;" +
"            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;" +
"        }" +
"        body {" +
"            background-color: #f5f7fa;" +
"            line-height: 1.6;" +
"            color: #333;" +
"            padding: 20px;" +
"        }" +
"        .email-container {" +
"            max-width: 600px;" +
"            margin: 0 auto;" +
"            background: white;" +
"            border-radius: 12px;" +
"            overflow: hidden;" +
"            box-shadow: 0 5px 15px rgba(0, 0, 0, 0.08);" +
"        }" +
"        .header {" +
"            background: linear-gradient(135deg, #8CB369, #5B8C5A);" +
"            color: white;" +
"            padding: 30px 20px;" +
"            text-align: center;" +
"        }" +
"        .logo {" +
"            font-size: 28px;" +
"            font-weight: 700;" +
"            margin-bottom: 10px;" +
"            letter-spacing: 1px;" +
"        }" +
"        .logo span {" +
"            color: #c5e1a5;" +
"        }" +
"        .title {" +
"            font-size: 22px;" +
"            margin: 15px 0 10px;" +
"        }" +
"        .content {" +
"            padding: 40px 30px;" +
"        }" +
"        .greeting {" +
"            font-size: 18px;" +
"            color: #2c3e50;" +
"            margin-bottom: 25px;" +
"            font-weight: 600;" +
"        }" +
"        .appointment-info {" +
"            background: #e8f5e9;" +
"            border-radius: 10px;" +
"            padding: 20px;" +
"            margin: 20px 0;" +
"            border-left: 4px solid #8CB369;" +
"        }" +
"        .info-row {" +
"            display: flex;" +
"            margin-bottom: 10px;" +
"            padding-bottom: 10px;" +
"            border-bottom: 1px solid rgba(139, 195, 74, 0.2);" +
"        }" +
"        .info-label {" +
"            font-weight: 600;" +
"            color: #2e7d32;" +
"            min-width: 160px;" +
"        }" +
"        .info-value {" +
"            color: #455a64;" +
"        }" +
"        .vitals-section {" +
"            margin: 30px 0;" +
"        }" +
"        .section-title {" +
"            color: #8CB369;" +
"            font-size: 20px;" +
"            margin-bottom: 20px;" +
"            font-weight: 600;" +
"            display: flex;" +
"            align-items: center;" +
"            gap: 10px;" +
"        }" +
"        .vitals-grid {" +
"            display: grid;" +
"            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));" +
"            gap: 15px;" +
"        }" +
"        .vital-card {" +
"            background: #f8f9ff;" +
"            border-radius: 8px;" +
"            padding: 15px;" +
"            border: 1px solid #e9ecef;" +
"            transition: transform 0.2s;" +
"        }" +
"        .vital-card:hover {" +
"            transform: translateY(-3px);" +
"            box-shadow: 0 4px 8px rgba(0, 0, 0, 0.1);" +
"        }" +
"        .vital-label {" +
"            font-size: 14px;" +
"            color: #6c757d;" +
"            margin-bottom: 5px;" +
"        }" +
"        .vital-value {" +
"            font-size: 20px;" +
"            font-weight: 700;" +
"            color: #8CB369;" +
"        }" +
"        .vital-unit {" +
"            font-size: 14px;" +
"            color: #adb5bd;" +
"            margin-left: 5px;" +
"        }" +
"        .normal-range {" +
"            font-size: 12px;" +
"            color: #28a745;" +
"            margin-top: 5px;" +
"        }" +
"        .notes-section {" +
"            background: #fff3cd;" +
"            border-radius: 8px;" +
"            padding: 20px;" +
"            margin: 25px 0;" +
"            border-left: 4px solid #ffc107;" +
"        }" +
"        .notes-title {" +
"            color: #856404;" +
"            font-weight: 600;" +
"            margin-bottom: 10px;" +
"            display: flex;" +
"            align-items: center;" +
"            gap: 8px;" +
"        }" +
"        .notes-content {" +
"            color: #664d03;" +
"            line-height: 1.6;" +
"        }" +
"        .next-steps {" +
"            background: #d1ecf1;" +
"            border-radius: 8px;" +
"            padding: 20px;" +
"            margin: 25px 0;" +
"            border-left: 4px solid #17a2b8;" +
"        }" +
"        .steps-title {" +
"            color: #0c5460;" +
"            font-weight: 600;" +
"            margin-bottom: 15px;" +
"        }" +
"        .steps-list {" +
"            list-style: none;" +
"            padding-left: 0;" +
"        }" +
"        .steps-list li {" +
"            padding: 8px 0 8px 30px;" +
"            position: relative;" +
"            color: #0c5460;" +
"        }" +
"        .steps-list li:before {" +
"            content: '→';" +
"            color: #17a2b8;" +
"            font-weight: bold;" +
"            position: absolute;" +
"            left: 0;" +
"        }" +
"        .footer {" +
"            background: #f8f9fa;" +
"            padding: 25px 30px;" +
"            text-align: center;" +
"            color: #666;" +
"            border-top: 1px solid #e0e0e0;" +
"        }" +
"        .contact-info {" +
"            margin-top: 15px;" +
"            font-size: 14px;" +
"        }" +
"        .disclaimer {" +
"            margin-top: 20px;" +
"            padding: 15px;" +
"            background: #f8f9fa;" +
"            border-radius: 8px;" +
"            border: 1px solid #e9ecef;" +
"            font-size: 12px;" +
"            color: #6c757d;" +
"        }" +
"        @media (max-width: 600px) {" +
"            .content { padding: 25px 20px; }" +
"            .info-row { flex-direction: column; }" +
"            .info-label { margin-bottom: 5px; }" +
"            .vitals-grid { grid-template-columns: 1fr; }" +
"        }" +
"    </style>" +
"</head>" +
"<body>" +
"    <div class=\"email-container\">" +
"        <div class=\"header\">" +
"            <div class=\"logo\">Care<span>Suite</span></div>" +
"            <div class=\"title\">Vitals Successfully Recorded</div>" +
"        </div>" +
"        <div class=\"content\">" +
"            <div class=\"greeting\">Hello " + escapeHtml(patientName) + "!</div>" +
"            <div class=\"appointment-info\">" +
"                <div class=\"info-row\">" +
"                    <div class=\"info-label\">Doctor:</div>" +
"                    <div class=\"info-value\">Dr. " + escapeHtml(doctorName) + "</div>" +
"                </div>" +
"                <div class=\"info-row\">" +
"                    <div class=\"info-label\">Hospital:</div>" +
"                    <div class=\"info-value\">" + escapeHtml(hospitalName) + "</div>" +
"                </div>" +
"                <div class=\"info-row\">" +
"                    <div class=\"info-label\">Appointment Date:</div>" +
"                    <div class=\"info-value\">" + escapeHtml(appointmentDate) + "</div>" +
"                </div>" +
"                <div class=\"info-row\">" +
"                    <div class=\"info-label\">Age:</div>" +
"                    <div class=\"info-value\">" + escapeHtml(age) + " years</div>" +
"                </div>" +
"            </div>" +
"            " +
"            <div class=\"vitals-section\">" +
"                <div class=\"section-title\">" +
"                    📊 Recorded Vital Signs" +
"                </div>" +
"                <div class=\"vitals-grid\">" +
"                    <div class=\"vital-card\">" +
"                        <div class=\"vital-label\">Blood Pressure</div>" +
"                        <div class=\"vital-value\">" + (bloodPressure != null && !bloodPressure.isEmpty() ? escapeHtml(bloodPressure) : "Not recorded") + " <span class=\"vital-unit\">mmHg</span></div>" +
"                        <div class=\"normal-range\">Normal: 120/80 mmHg</div>" +
"                    </div>" +
"                    <div class=\"vital-card\">" +
"                        <div class=\"vital-label\">Blood Sugar</div>" +
"                        <div class=\"vital-value\">" + (sugarLevel != null && !sugarLevel.isEmpty() ? escapeHtml(sugarLevel) : "Not recorded") + " <span class=\"vital-unit\">mg/dL</span></div>" +
"                        <div class=\"normal-range\">Fasting: 70-100 mg/dL</div>" +
"                    </div>" +
"                    <div class=\"vital-card\">" +
"                        <div class=\"vital-label\">Weight</div>" +
"                        <div class=\"vital-value\">" + escapeHtml(weight) + " <span class=\"vital-unit\">kg</span></div>" +
"                    </div>" +
"                    <div class=\"vital-card\">" +
"                        <div class=\"vital-label\">Height</div>" +
"                        <div class=\"vital-value\">" + escapeHtml(height) + " <span class=\"vital-unit\">cm</span></div>" +
"                    </div>" +
((temperature != null && !temperature.isEmpty()) ? 
"                    <div class=\"vital-card\">" +
"                        <div class=\"vital-label\">Temperature</div>" +
"                        <div class=\"vital-value\">" + escapeHtml(temperature) + " <span class=\"vital-unit\">°C</span></div>" +
"                        <div class=\"normal-range\">Normal: 36.5-37.5°C</div>" +
"                    </div>" : "") +
((pulseRate != null && !pulseRate.isEmpty()) ? 
"                    <div class=\"vital-card\">" +
"                        <div class=\"vital-label\">Pulse Rate</div>" +
"                        <div class=\"vital-value\">" + escapeHtml(pulseRate) + " <span class=\"vital-unit\">bpm</span></div>" +
"                        <div class=\"normal-range\">Normal: 60-100 bpm</div>" +
"                    </div>" : "") +
((respiratoryRate != null && !respiratoryRate.isEmpty()) ? 
"                    <div class=\"vital-card\">" +
"                        <div class=\"vital-label\">Respiratory Rate</div>" +
"                        <div class=\"vital-value\">" + escapeHtml(respiratoryRate) + " <span class=\"vital-unit\">breaths/min</span></div>" +
"                        <div class=\"normal-range\">Normal: 12-20 breaths/min</div>" +
"                    </div>" : "") +
"                </div>" +
"            </div>" +
"            " +
((notes != null && !notes.isEmpty()) ? 
"            <div class=\"notes-section\">" +
"                <div class=\"notes-title\">" +
"                    📝 Nurse's Notes" +
"                </div>" +
"                <div class=\"notes-content\">" + escapeHtml(notes) + "</div>" +
"            </div>" : "") +
"            " +
"            <div class=\"next-steps\">" +
"                <div class=\"steps-title\">Next Steps:</div>" +
"                <ul class=\"steps-list\">" +
"                    <li>Wait for the doctor to review your vitals</li>" +
"                    <li>Doctor will provide diagnosis and prescription</li>" +
"                    <li>You'll receive another email with medical advice</li>" +
"                    <li>Keep this record for future reference</li>" +
"                </ul>" +
"            </div>" +
"            " +
"            <div class=\"disclaimer\">" +
"                <strong>Important:</strong> This email contains your medical information. " +
"                Please keep it confidential. These vitals have been recorded by our nursing staff " +
"                and will be reviewed by the doctor. This is not a medical diagnosis." +
"            </div>" +
"        </div>" +
"        <div class=\"footer\">" +
"            <p>Thank you for choosing CareSuite for your healthcare needs.</p>" +
"            <div class=\"contact-info\">" +
"                <p>For any concerns, contact: 📧 support@caresuite.com | 📞 +1 (555) 123-4567</p>" +
"            </div>" +
"            <p style=\"margin-top: 15px; font-size: 12px; color: #999;\">" +
"                This is an automated message. Please do not reply to this email." +
"            </p>" +
"        </div>" +
"    </div>" +
"</body>" +
"</html>";
}

//Helper method to escape HTML special characters
private String escapeHtml(String input) {
if (input == null) return "";
return input.replace("&", "&amp;")
.replace("<", "&lt;")
.replace(">", "&gt;")
.replace("\"", "&quot;")
.replace("'", "&#39;");
}
}