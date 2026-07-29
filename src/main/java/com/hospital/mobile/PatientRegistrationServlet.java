package com.hospital.mobile;

import java.io.IOException;
import java.io.PrintWriter;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Statement;

import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import org.json.JSONObject;

import com.hospital.util.DBConnection;

@WebServlet("/api/mobile/patient")
public class PatientRegistrationServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        response.setContentType("application/json");
        PrintWriter out = response.getWriter();

        String action = request.getParameter("action");

        try {

            if ("receptionistInfo".equals(action)) {
                getReceptionistInfo(request, out);
            } else {
                JSONObject error = new JSONObject();
                error.put("success", false);
                error.put("message", "Invalid action");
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

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        response.setContentType("application/json");
        PrintWriter out = response.getWriter();

        String action = request.getParameter("action");
        System.out.println("doPost called with action: " + action);

        try {
            if ("register".equals(action)) {
                registerPatient(request, out);
            } else {
                JSONObject error = new JSONObject();
                error.put("success", false);
                error.put("message", "Invalid action: " + action);
                out.print(error.toString());
            }
        } catch (Exception e) {
            System.out.println("ERROR in doPost: " + e.getMessage());
            e.printStackTrace();

            JSONObject error = new JSONObject();
            error.put("success", false);
            error.put("message", "Server error: " + e.getMessage());
            out.print(error.toString());
        } finally {
            out.flush();
        }
    }

    /*
     * ===========================
     * GET RECEPTIONIST INFO
     * ===========================
     */

    private void getReceptionistInfo(HttpServletRequest request, PrintWriter out) throws Exception {

        int userId = Integer.parseInt(request.getParameter("userId"));
        System.out.println("getReceptionistInfo called for userId: " + userId);

        Connection conn = DBConnection.getConnection();

        PreparedStatement ps = conn.prepareStatement(
            "SELECT r.name, r.hospital_id, h.name AS hospital_name " +
            "FROM receptionists r " +
            "JOIN hospitals h ON r.hospital_id = h.id " +
            "WHERE r.user_id=?");

        ps.setInt(1, userId);

        ResultSet rs = ps.executeQuery();

        JSONObject result = new JSONObject();

        if (rs.next()) {
            result.put("success", true);
            result.put("receptionistName", rs.getString("name"));
            result.put("hospitalId", rs.getInt("hospital_id"));
            result.put("hospitalName", rs.getString("hospital_name"));
            System.out.println("Receptionist found: " + rs.getString("name"));
        } else {
            result.put("success", false);
            result.put("message", "Receptionist not found");
            System.out.println("Receptionist not found for userId: " + userId);
        }

        out.print(result.toString());

        rs.close();
        ps.close();
        conn.close();
    }

    /*
     * ===========================
     * REGISTER PATIENT
     * ===========================
     */

    private void registerPatient(HttpServletRequest request, PrintWriter out) throws Exception {
        System.out.println("=== registerPatient called ===");

        JSONObject result = new JSONObject();
        Connection conn = null;
        PreparedStatement psUser = null;
        PreparedStatement psPatient = null;
        ResultSet rs = null;

        try {
            // Get parameters
            String name = request.getParameter("name");
            String gender = request.getParameter("gender");
            String ageStr = request.getParameter("age");
            String contact = request.getParameter("contact");
            String bloodGroup = request.getParameter("bloodGroup");
            String email = request.getParameter("email");
            int hospitalId = Integer.parseInt(request.getParameter("hospitalId"));

            System.out.println("Registering patient: " + name);
            System.out.println("Hospital ID: " + hospitalId);

            conn = DBConnection.getConnection();
            conn.setAutoCommit(false); // Start transaction

            // Step 1: Insert into users table
            psUser = conn.prepareStatement(
                "INSERT INTO users(name, email, password, role, status) VALUES (?, ?, 'hospital@123', 'patient', 'active')",
                Statement.RETURN_GENERATED_KEYS);

            psUser.setString(1, name);
            if (email != null && !email.trim().isEmpty()) {
                psUser.setString(2, email);
            } else {
                psUser.setNull(2, java.sql.Types.VARCHAR);
            }

            int userInserted = psUser.executeUpdate();
            System.out.println("User inserted: " + userInserted);

            // Get generated user ID
            rs = psUser.getGeneratedKeys();
            int generatedUserId = 0;
            if (rs.next()) {
                generatedUserId = rs.getInt(1);
            }
            System.out.println("Generated user ID: " + generatedUserId);

            // Step 2: Insert into patients table
            psPatient = conn.prepareStatement(
                "INSERT INTO patients(user_id, name, email, contact, blood_group, gender, age) " +
                "VALUES (?, ?, ?, ?, ?, ?, ?)");

            psPatient.setInt(1, generatedUserId);
            psPatient.setString(2, name);
            if (email != null && !email.trim().isEmpty()) {
                psPatient.setString(3, email);
            } else {
                psPatient.setNull(3, java.sql.Types.VARCHAR);
            }
            psPatient.setString(4, contact);
            if (bloodGroup != null && !bloodGroup.trim().isEmpty()) {
                psPatient.setString(5, bloodGroup);
            } else {
                psPatient.setNull(5, java.sql.Types.VARCHAR);
            }
            psPatient.setString(6, gender);
            psPatient.setInt(7, Integer.parseInt(ageStr));
           

            int patientInserted = psPatient.executeUpdate();
            System.out.println("Patient inserted: " + patientInserted);

            // Commit transaction
            conn.commit();

            result.put("success", true);
            result.put("message", "Patient registered successfully!");
            result.put("patientId", generatedUserId);
            System.out.println("Registration successful - patientId: " + generatedUserId);

        } catch (Exception e) {
            // Rollback on error
            if (conn != null) {
                try {
                    conn.rollback();
                    System.out.println("Transaction rolled back due to error");
                } catch (Exception rollbackEx) {
                    rollbackEx.printStackTrace();
                }
            }

            System.out.println("ERROR in registerPatient: " + e.getMessage());
            e.printStackTrace();
            result.put("success", false);
            result.put("message", "Registration failed: " + e.getMessage());

        } finally {
            // Close resources
            if (rs != null) try { rs.close(); } catch (Exception e) {}
            if (psUser != null) try { psUser.close(); } catch (Exception e) {}
            if (psPatient != null) try { psPatient.close(); } catch (Exception e) {}
            if (conn != null) try { conn.close(); } catch (Exception e) {}
        }

        out.print(result.toString());
        out.flush();
        System.out.println("Response written to client");
    }
}