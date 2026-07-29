package com.hospital.controller;

import java.io.IOException;
import java.sql.*;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.util.Properties;
import java.util.logging.Logger;
import java.util.logging.Level;

import jakarta.mail.*;
import jakarta.mail.internet.*;

import com.hospital.util.DBConnection;

@WebServlet("/InviteStaffServlet")
public class InviteStaffServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private static final Logger logger = Logger.getLogger(InviteStaffServlet.class.getName());

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        response.setContentType("text/html;charset=UTF-8");

        logger.info("=== InviteStaffServlet Started ===");
        
        String role = request.getParameter("role"); // doctor, nurse, receptionist
        String doctorMode = request.getParameter("doctor_mode"); // new | existing

        String name = request.getParameter("name");
        String email = request.getParameter("email");
        String phone = request.getParameter("phone");
        String specialization = request.getParameter("specialization");
        String department = request.getParameter("department");
        String qualification = request.getParameter("qualification");

        int hospitalId = Integer.parseInt(request.getParameter("hospital_id"));

        String consultationFeeStr = request.getParameter("consultation_fee");
        String availableOnlineStr = request.getParameter("available_online");
        String startTimeStr = request.getParameter("start_time");
        String endTimeStr = request.getParameter("end_time");

        logger.info("Request Parameters:");
        logger.info("  role: " + role);
        logger.info("  doctorMode: " + doctorMode);
        logger.info("  name: " + name);
        logger.info("  email: " + email);
        logger.info("  phone: " + phone);
        logger.info("  hospitalId: " + hospitalId);
        logger.info("  start_time: " + startTimeStr);
        logger.info("  end_time: " + endTimeStr);

        double consultationFee = 0.0;
        if (consultationFeeStr != null && !consultationFeeStr.isEmpty()) {
            consultationFee = Double.parseDouble(consultationFeeStr);
            logger.info("  consultation_fee: " + consultationFee);
        }

        boolean availableOnline = "1".equals(availableOnlineStr);
        logger.info("  available_online: " + availableOnline);
        
        String defaultPassword = "temp123";

        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            con = DBConnection.getConnection();
            logger.info("Database connection established");

            /* =========================================================
               EXISTING DOCTOR FLOW (NO users / doctors INSERT)
               ========================================================= */
            if ("doctor".equalsIgnoreCase(role) &&
                "existing".equalsIgnoreCase(doctorMode)) {

                logger.info("=== EXISTING DOCTOR FLOW STARTED ===");
                
                int doctorId = Integer.parseInt(request.getParameter("doctor_id"));
                logger.info("Existing Doctor ID: " + doctorId);

                // VALIDATE time parameters for existing doctor
                if (startTimeStr == null || startTimeStr.trim().isEmpty() ||
                    endTimeStr == null || endTimeStr.trim().isEmpty()) {
                    logger.severe("start_time or end_time is missing for existing doctor");
                    response.sendRedirect("HospitalDashboard.jsp?error=MissingTimeSlots");
                    return;
                }

                // 1. Validate doctor exists
                logger.info("Validating if doctor exists in doctors table...");
                ps = con.prepareStatement("SELECT id, name, email FROM doctors WHERE id=?");
                ps.setInt(1, doctorId);
                rs = ps.executeQuery();
                if (!rs.next()) {
                    logger.warning("Doctor with ID " + doctorId + " not found in doctors table");
                    response.sendRedirect("HospitalDashboard.jsp?error=InvalidDoctorId");
                    return;
                }
                String doctorName = rs.getString("name");
                String doctorEmail = rs.getString("email");
                logger.info("Doctor found: ID=" + doctorId + ", Name=" + doctorName + ", Email=" + doctorEmail);
                rs.close();
                ps.close();

                // 2. Check mapping already exists
                logger.info("Checking if doctor-hospital mapping already exists...");
                ps = con.prepareStatement(
                    "SELECT 1 FROM doctor_hospital_mapping WHERE doctor_id=? AND hospital_id=?");
                ps.setInt(1, doctorId);
                ps.setInt(2, hospitalId);
                rs = ps.executeQuery();

                if (!rs.next()) {
                    logger.info("No existing mapping found. Creating new mapping...");
                    
                    // Insert mapping
                    ps.close();
                    logger.info("Inserting into doctor_hospital_mapping: doctor_id=" + doctorId + ", hospital_id=" + hospitalId);
                    ps = con.prepareStatement(
                        "INSERT INTO doctor_hospital_mapping (doctor_id, hospital_id, is_primary) VALUES (?, ?, 0)");
                    ps.setInt(1, doctorId);
                    ps.setInt(2, hospitalId);
                    int mappingResult = ps.executeUpdate();
                    logger.info("doctor_hospital_mapping insert result: " + mappingResult + " row(s) affected");
                    ps.close();

                    // Insert slot - NOW WITH VALIDATION
                    logger.info("Inserting doctor slot: start_time=" + startTimeStr + ", end_time=" + endTimeStr);
                    
                    // Add debug for time parsing
                    try {
                        Time startTime = Time.valueOf(startTimeStr + ":00");
                        Time endTime = Time.valueOf(endTimeStr + ":00");
                        logger.info("Parsed start_time: " + startTime);
                        logger.info("Parsed end_time: " + endTime);
                        
                        ps = con.prepareStatement(
                            "INSERT INTO doctor_slots (doctor_id, hospital_id, start_time, end_time) VALUES (?, ?, ?, ?)");
                        ps.setInt(1, doctorId);
                        ps.setInt(2, hospitalId);
                        ps.setTime(3, startTime);
                        ps.setTime(4, endTime);
                        int slotResult = ps.executeUpdate();
                        logger.info("doctor_slots insert result: " + slotResult + " row(s) affected");
                        ps.close();
                    } catch (IllegalArgumentException e) {
                        logger.severe("Time format error: " + e.getMessage());
                        logger.severe("startTimeStr='" + startTimeStr + "', endTimeStr='" + endTimeStr + "'");
                        throw new IllegalArgumentException("Invalid time format. Expected HH:mm:ss format. Got: start=" + startTimeStr + ", end=" + endTimeStr);
                    }
                    
                    logger.info("Existing doctor successfully assigned to hospital");
                } else {
                    logger.info("Mapping already exists for doctor_id=" + doctorId + " and hospital_id=" + hospitalId);
                    rs.close();
                    ps.close();
                }

                logger.info("=== EXISTING DOCTOR FLOW COMPLETED SUCCESSFULLY ===");
                response.sendRedirect("HospitalDashboard.jsp?msg=DoctorAssigned");
                return;
            }

            /* =========================================================
               NEW USER CREATION (DOCTOR / NURSE / RECEPTIONIST)
               ========================================================= */
            
            logger.info("=== NEW STAFF CREATION FLOW STARTED ===");
            logger.info("Role: " + role);

            // For new doctor, validate time parameters
            if ("doctor".equalsIgnoreCase(role)) {
                if (startTimeStr == null || startTimeStr.trim().isEmpty() ||
                    endTimeStr == null || endTimeStr.trim().isEmpty()) {
                    logger.severe("start_time or end_time is missing for new doctor");
                    response.sendRedirect("HospitalDashboard.jsp?error=MissingTimeSlots");
                    return;
                }
            }

            // 1. Insert into users
            logger.info("Inserting into users table: name=" + name + ", email=" + email + ", role=" + role);
            ps = con.prepareStatement(
                "INSERT INTO users (name, email, password, role, status) VALUES (?, ?, ?, ?, ?)",
                Statement.RETURN_GENERATED_KEYS);
            ps.setString(1, name);
            ps.setString(2, email);
            ps.setString(3, defaultPassword);
            ps.setString(4, role);
            ps.setString(5, "active");
            int userInsertResult = ps.executeUpdate();
            logger.info("users insert result: " + userInsertResult + " row(s) affected");

            rs = ps.getGeneratedKeys();
            if (!rs.next()) {
                logger.severe("User creation failed - no generated keys returned");
                throw new SQLException("User creation failed");
            }
            int userId = rs.getInt(1);
            logger.info("Generated user_id: " + userId);
            rs.close();
            ps.close();

            /* ================= EMAIL ================= */
            logger.info("Attempting to send welcome email to: " + email);
            try {
                Properties props = new Properties();
                props.put("mail.smtp.host", "smtp.gmail.com");
                props.put("mail.smtp.port", "587");
                props.put("mail.smtp.auth", "true");
                props.put("mail.smtp.starttls.enable", "true");

                Session mailSession = Session.getInstance(props,
                    new Authenticator() {
                        protected PasswordAuthentication getPasswordAuthentication() {
                            return new PasswordAuthentication(
                                "devopstrioglobal@gmail.com",
                                "mdki ibrw zbas essn"
                            );
                        }
                    });

                Message message = new MimeMessage(mailSession);
                message.setFrom(new InternetAddress("devopstrioglobal@gmail.com"));
                message.setRecipients(
                    Message.RecipientType.TO,
                    InternetAddress.parse(email));
                message.setSubject("Welcome to MediConnect – Login Details");

                message.setContent("""
                    <h2>Welcome %s</h2>
                    <p>Email: %s</p>
                    <p>Password: %s</p>
                    """.formatted(name, email, defaultPassword),
                    "text/html; charset=UTF-8");

                Transport.send(message);
                logger.info("Welcome email sent successfully to: " + email);
            } catch (Exception e) {
                logger.log(Level.WARNING, "Failed to send email to: " + email, e);
                e.printStackTrace();
            }

            /* =========================================================
               ROLE-SPECIFIC INSERTS
               ========================================================= */

            if ("doctor".equalsIgnoreCase(role)) {
                logger.info("=== NEW DOCTOR CREATION FLOW ===");
                
                // Insert doctor
                logger.info("Inserting into doctors table...");
                ps = con.prepareStatement(
                    "INSERT INTO doctors " +
                    "(name, email, specialization, qualification, contact, hospital_id, user_id, consultation_fee, available_online, profile_status) " +
                    "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, 'pending')",
                    Statement.RETURN_GENERATED_KEYS);

                ps.setString(1, name);
                ps.setString(2, email);
                ps.setString(3, specialization);
                ps.setString(4, qualification);
                ps.setString(5, phone);
                ps.setInt(6, hospitalId);
                ps.setInt(7, userId);
                ps.setDouble(8, consultationFee);
                ps.setBoolean(9, availableOnline);
                
                logger.info("Doctor details:");
                logger.info("  name: " + name);
                logger.info("  email: " + email);
                logger.info("  specialization: " + specialization);
                logger.info("  qualification: " + qualification);
                logger.info("  contact: " + phone);
                logger.info("  hospital_id: " + hospitalId);
                logger.info("  user_id: " + userId);
                logger.info("  consultation_fee: " + consultationFee);
                logger.info("  available_online: " + availableOnline);
                
                int doctorInsertResult = ps.executeUpdate();
                logger.info("doctors insert result: " + doctorInsertResult + " row(s) affected");

                rs = ps.getGeneratedKeys();
                if (!rs.next()) {
                    logger.severe("Doctor creation failed - no generated keys");
                    throw new SQLException("Doctor creation failed");
                }
                int doctorId = rs.getInt(1);
                logger.info("Generated doctor_id: " + doctorId);
                rs.close();
                ps.close();

                // Insert mapping (PRIMARY)
                logger.info("Inserting primary doctor-hospital mapping...");
                ps = con.prepareStatement(
                    "INSERT INTO doctor_hospital_mapping (doctor_id, hospital_id, is_primary) VALUES (?, ?, 1)");
                ps.setInt(1, doctorId);
                ps.setInt(2, hospitalId);
                int mappingResult = ps.executeUpdate();
                logger.info("doctor_hospital_mapping insert result: " + mappingResult + " row(s) affected");
                ps.close();

                // Insert slot with validation
                logger.info("Inserting doctor slot for new doctor...");
                try {
                    Time startTime = Time.valueOf(startTimeStr + ":00");
                    Time endTime = Time.valueOf(endTimeStr + ":00");
                    
                    ps = con.prepareStatement(
                        "INSERT INTO doctor_slots (doctor_id, hospital_id, start_time, end_time) VALUES (?, ?, ?, ?)");
                    ps.setInt(1, doctorId);
                    ps.setInt(2, hospitalId);
                    ps.setTime(3, startTime);
                    ps.setTime(4, endTime);
                    int slotResult = ps.executeUpdate();
                    logger.info("doctor_slots insert result: " + slotResult + " row(s) affected");
                    ps.close();
                } catch (IllegalArgumentException e) {
                    logger.severe("Time format error for new doctor: " + e.getMessage());
                    throw new IllegalArgumentException("Invalid time format. Expected HH:mm:ss format");
                }
                
                logger.info("New doctor created successfully with ID: " + doctorId);

            } else if ("nurse".equalsIgnoreCase(role)) {
                logger.info("=== NEW NURSE CREATION FLOW ===");
                
                logger.info("Inserting into nurses table...");
                ps = con.prepareStatement(
                    "INSERT INTO nurses (name, email, phone, designation, hospital_id, user_id, profile_status) " +
                    "VALUES (?, ?, ?, ?, ?, ?, 'pending')");
                ps.setString(1, name);
                ps.setString(2, email);
                ps.setString(3, phone);
                ps.setString(4, department);
                ps.setInt(5, hospitalId);
                ps.setInt(6, userId);
                
                logger.info("Nurse details:");
                logger.info("  name: " + name);
                logger.info("  email: " + email);
                logger.info("  phone: " + phone);
                logger.info("  designation/department: " + department);
                logger.info("  hospital_id: " + hospitalId);
                logger.info("  user_id: " + userId);
                
                int nurseInsertResult = ps.executeUpdate();
                logger.info("nurses insert result: " + nurseInsertResult + " row(s) affected");
                ps.close();
                
                logger.info("New nurse created successfully");

            } else if ("receptionist".equalsIgnoreCase(role)) {
                logger.info("=== NEW RECEPTIONIST CREATION FLOW ===");
                
                logger.info("Inserting into receptionists table...");
                ps = con.prepareStatement(
                    "INSERT INTO receptionists (name, email, hospital_id, user_id) VALUES (?, ?, ?, ?)");
                ps.setString(1, name);
                ps.setString(2, email);
                ps.setInt(3, hospitalId);
                ps.setInt(4, userId);
                
                logger.info("Receptionist details:");
                logger.info("  name: " + name);
                logger.info("  email: " + email);
                logger.info("  hospital_id: " + hospitalId);
                logger.info("  user_id: " + userId);
                
                int receptionistInsertResult = ps.executeUpdate();
                logger.info("receptionists insert result: " + receptionistInsertResult + " row(s) affected");
                ps.close();
                
                logger.info("New receptionist created successfully");
            }

            logger.info("=== NEW STAFF CREATION FLOW COMPLETED SUCCESSFULLY ===");
            response.sendRedirect("HospitalDashboard.jsp?msg=StaffAdded");

        } catch (Exception e) {
            logger.log(Level.SEVERE, "Exception occurred in InviteStaffServlet", e);
            e.printStackTrace();
            response.sendRedirect("HospitalDashboard.jsp?error=OperationFailed&details=" + e.getMessage());
        } finally {
            logger.info("Cleaning up database resources...");
            try { if (rs != null) rs.close(); logger.info("ResultSet closed"); } catch (Exception e) { logger.warning("Error closing ResultSet: " + e.getMessage()); }
            try { if (ps != null) ps.close(); logger.info("PreparedStatement closed"); } catch (Exception e) { logger.warning("Error closing PreparedStatement: " + e.getMessage()); }
            try { if (con != null) con.close(); logger.info("Connection closed"); } catch (Exception e) { logger.warning("Error closing Connection: " + e.getMessage()); }
            logger.info("=== InviteStaffServlet Finished ===");
        }
    }
}