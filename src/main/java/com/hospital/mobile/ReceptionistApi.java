package com.hospital.mobile;

import java.io.IOException;
import java.io.PrintWriter;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import org.json.JSONArray;
import org.json.JSONObject;

import com.hospital.util.DBConnection;

@WebServlet("/api/mobile/receptionist")
public class ReceptionistApi extends HttpServlet {

  protected void doGet(HttpServletRequest request, HttpServletResponse response)
      throws IOException {

    response.setContentType("application/json");
    PrintWriter out = response.getWriter();

    String action = request.getParameter("action");

    try {

      if ("details".equals(action)) {
        getReceptionistDetails(request, out);
      }
      
      else if ("getProfile".equals(action)) {
        getReceptionistProfile(request, out);
      }

      else if ("doctors".equals(action)) {
        getDoctors(request, out);
      }

      else if ("appointments".equals(action)) {
        getAppointments(request, out);
      }

      else if ("patients".equals(action)) {
        getPatients(request, out);
      }

      else {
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

  private void getAppointments(HttpServletRequest request, PrintWriter out) throws Exception {

	    int hospitalId = Integer.parseInt(request.getParameter("hospitalId"));
	    String doctorParam = request.getParameter("doctorId");

	    Connection conn = DBConnection.getConnection();

	    String sql =
	        "SELECT a.id, a.appointment_date, a.appointment_time, a.status, a.patient_arrived," +
	        " p.name AS patientName," +
	        " d.name AS doctorName," +
	        " d.specialization," +
	        " d.id AS doctorId," +
	        " h.name AS hospitalName," +
	        " h.location AS hospitalAddress," +
	        " pr.prescription " +
	        "FROM appointments a " +
	        "JOIN patients p ON a.patient_id = p.id " +
	        "JOIN doctors d ON a.doctor_id = d.id " +
	        "JOIN hospitals h ON a.hospital_id = h.id " +
	        "LEFT JOIN prescriptions pr ON a.id = pr.appointment_id " +
	        "WHERE a.hospital_id=?";

	    if (doctorParam != null && !doctorParam.equals("0")) {
	        sql += " AND a.doctor_id=?";
	    }

	    sql += " ORDER BY a.appointment_date DESC, a.appointment_time DESC";

	    PreparedStatement ps = conn.prepareStatement(sql);

	    ps.setInt(1, hospitalId);

	    if (doctorParam != null && !doctorParam.equals("0")) {
	        ps.setInt(2, Integer.parseInt(doctorParam));
	    }

	    ResultSet rs = ps.executeQuery();

	    JSONArray appointments = new JSONArray();

	    while (rs.next()) {

	        JSONObject app = new JSONObject();

	        app.put("id", rs.getInt("id"));
	        app.put("title",
	            rs.getString("patientName") + " with Dr. " + rs.getString("doctorName"));

	        String date = rs.getDate("appointment_date").toString();
	        app.put("start", date);

	        JSONObject props = new JSONObject();

	        props.put("patientName", rs.getString("patientName"));
	        props.put("doctorName", rs.getString("doctorName"));
	        props.put("doctorId", rs.getInt("doctorId"));
	        props.put("specialty", rs.getString("specialization"));
	        props.put("status", rs.getString("status"));
	        props.put("patientArrived", rs.getInt("patient_arrived") == 1);
	        props.put("hospitalName", rs.getString("hospitalName"));
	        props.put("hospitalAddress", rs.getString("hospitalAddress"));
	        props.put("prescription", rs.getString("prescription"));
	        props.put("appointmentTime", rs.getString("appointment_time"));

	        app.put("extendedProps", props);

	        appointments.put(app);
	    }

	    JSONObject result = new JSONObject();
	    result.put("success", true);
	    result.put("appointments", appointments);

	    out.print(result.toString());

	    rs.close();
	    ps.close();
	    conn.close();
	}

  protected void doPost(HttpServletRequest request, HttpServletResponse response)
		    throws IOException {
		    
		    response.setContentType("application/json");
		    PrintWriter out = response.getWriter();
		    
		    String action = request.getParameter("action");
		    System.out.println("doPost called with action: " + action);
		    
		    try {
		        if ("markArrived".equals(action)) {
		            markPatientArrived(request, out);
		        } else if ("createAppointment".equals(action)) {
		            createAppointment(request, out);
		        } else if ("updateProfile".equals(action)) {
		            updateReceptionistProfile(request, out);
		        } else if ("changePassword".equals(action)) {
		            changePassword(request, out);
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
  ===========================
  RECEPTIONIST DETAILS (Basic)
  ===========================
  */

  private void getReceptionistDetails(HttpServletRequest request, PrintWriter out) throws Exception {

    int userId = Integer.parseInt(request.getParameter("userId"));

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
      result.put("name", rs.getString("name"));
      result.put("hospitalId", rs.getInt("hospital_id"));
      result.put("hospitalName", rs.getString("hospital_name"));

    } else {

      result.put("success", false);
      result.put("message", "Receptionist not found");
    }

    out.print(result.toString());

    rs.close();
    ps.close();
    conn.close();
  }

  /*
  ===========================
  GET COMPLETE RECEPTIONIST PROFILE
  ===========================
  */

  private void getReceptionistProfile(HttpServletRequest request, PrintWriter out) throws Exception {

    int userId = Integer.parseInt(request.getParameter("userId"));

    Connection conn = DBConnection.getConnection();

    PreparedStatement ps = conn.prepareStatement(
        "SELECT r.id, r.name, r.email, r.phone, r.hospital_id, " +
        "h.name AS hospital_name, r.start_time, r.end_time, r.profile_status, " +
        "r.qualification, r.experience_years, r.address, r.profile_image, " +
        "r.user_id " +
        "FROM receptionists r " +
        "JOIN hospitals h ON r.hospital_id = h.id " +
        "WHERE r.user_id=?");

    ps.setInt(1, userId);

    ResultSet rs = ps.executeQuery();

    JSONObject result = new JSONObject();

    if (rs.next()) {
      JSONObject profile = new JSONObject();
      
      profile.put("id", rs.getInt("id"));
      profile.put("name", rs.getString("name"));
      profile.put("email", rs.getString("email"));
      profile.put("phone", rs.getString("phone"));
      profile.put("hospitalId", rs.getInt("hospital_id"));
      profile.put("hospitalName", rs.getString("hospital_name"));
      profile.put("startTime", rs.getString("start_time"));
      profile.put("endTime", rs.getString("end_time"));
      profile.put("profileStatus", rs.getString("profile_status"));
      profile.put("qualification", rs.getString("qualification"));
      profile.put("experienceYears", rs.getInt("experience_years"));
      profile.put("address", rs.getString("address"));
      
      // Handle BLOB image
      java.sql.Blob blob = rs.getBlob("profile_image");
      if (blob != null) {
        byte[] imageBytes = blob.getBytes(1, (int) blob.length());
        String base64Image = java.util.Base64.getEncoder().encodeToString(imageBytes);
        profile.put("profileImage", "data:image/jpeg;base64," + base64Image);
      } else {
        profile.put("profileImage", JSONObject.NULL);
      }
      
      profile.put("userId", rs.getInt("user_id"));

      result.put("success", true);
      result.put("profile", profile);

    } else {

      result.put("success", false);
      result.put("message", "Receptionist profile not found");
    }

    out.print(result.toString());

    rs.close();
    ps.close();
    conn.close();
  }

  /*
  ===========================
  UPDATE RECEPTIONIST PROFILE
  ===========================
  */

  private void updateReceptionistProfile(HttpServletRequest request, PrintWriter out) throws Exception {

    int userId = Integer.parseInt(request.getParameter("userId"));
    String name = request.getParameter("name");
    String email = request.getParameter("email");
    String phone = request.getParameter("phone");
    String startTime = request.getParameter("startTime");
    String endTime = request.getParameter("endTime");
    String qualification = request.getParameter("qualification");
    int experienceYears = Integer.parseInt(request.getParameter("experienceYears"));
    String address = request.getParameter("address");
    String profileImage = request.getParameter("profileImage");

    Connection conn = DBConnection.getConnection();
    
    String sql = "UPDATE receptionists SET name=?, email=?, phone=?, start_time=?, " +
                 "end_time=?, qualification=?, experience_years=?, address=? ";
    
    if (profileImage != null && !profileImage.isEmpty()) {
        sql += ", profile_image=? ";
    }
    
    sql += " WHERE user_id=?";

    PreparedStatement ps = conn.prepareStatement(sql);
    
    ps.setString(1, name);
    ps.setString(2, email);
    ps.setString(3, phone);
    ps.setString(4, startTime);
    ps.setString(5, endTime);
    ps.setString(6, qualification);
    ps.setInt(7, experienceYears);
    ps.setString(8, address);
    
    int paramIndex = 9;
    
    if (profileImage != null && !profileImage.isEmpty()) {
        // Handle base64 image
        if (profileImage.startsWith("data:image")) {
            String base64Data = profileImage.split(",")[1];
            byte[] imageBytes = java.util.Base64.getDecoder().decode(base64Data);
            java.sql.Blob blob = conn.createBlob();
            blob.setBytes(1, imageBytes);
            ps.setBlob(paramIndex++, blob);
        }
    }
    
    ps.setInt(paramIndex, userId);

    int updated = ps.executeUpdate();

    JSONObject result = new JSONObject();
    
    if (updated > 0) {
      result.put("success", true);
      result.put("message", "Profile updated successfully");
    } else {
      result.put("success", false);
      result.put("message", "Failed to update profile");
    }

    out.print(result.toString());

    ps.close();
    conn.close();
  }

  /*
  ===========================
  CHANGE PASSWORD
  ===========================
  */

  private void changePassword(HttpServletRequest request, PrintWriter out) throws Exception {

    int userId = Integer.parseInt(request.getParameter("userId"));
    String oldPassword = request.getParameter("oldPassword");
    String newPassword = request.getParameter("newPassword");
    String confirmPassword = request.getParameter("confirmPassword");

    JSONObject result = new JSONObject();

    if (!newPassword.equals(confirmPassword)) {
      result.put("success", false);
      result.put("message", "New passwords do not match");
      out.print(result.toString());
      return;
    }

    if (newPassword.length() < 6) {
      result.put("success", false);
      result.put("message", "Password must be at least 6 characters");
      out.print(result.toString());
      return;
    }

    Connection conn = DBConnection.getConnection();

    // First verify old password
    PreparedStatement verifyPs = conn.prepareStatement(
        "SELECT password FROM users WHERE id=?");
    verifyPs.setInt(1, userId);
    ResultSet rs = verifyPs.executeQuery();

    if (rs.next()) {
      String storedPassword = rs.getString("password");
      
      // Verify old password (assuming plain text - you should use hashing in production)
      if (!storedPassword.equals(oldPassword)) {
        result.put("success", false);
        result.put("message", "Current password is incorrect");
        out.print(result.toString());
        
        rs.close();
        verifyPs.close();
        conn.close();
        return;
      }
    } else {
      result.put("success", false);
      result.put("message", "User not found");
      out.print(result.toString());
      
      rs.close();
      verifyPs.close();
      conn.close();
      return;
    }

    // Update password
    PreparedStatement updatePs = conn.prepareStatement(
        "UPDATE users SET password=? WHERE id=?");
    updatePs.setString(1, newPassword);
    updatePs.setInt(2, userId);

    int updated = updatePs.executeUpdate();

    if (updated > 0) {
      result.put("success", true);
      result.put("message", "Password changed successfully");
    } else {
      result.put("success", false);
      result.put("message", "Failed to change password");
    }

    out.print(result.toString());

    rs.close();
    verifyPs.close();
    updatePs.close();
    conn.close();
  }

  /*
  ===========================
  DOCTORS LIST
  ===========================
  */

  private void getDoctors(HttpServletRequest request, PrintWriter out) throws Exception {

    int hospitalId = Integer.parseInt(request.getParameter("hospitalId"));

    Connection conn = DBConnection.getConnection();

    PreparedStatement ps = conn.prepareStatement(
        "SELECT id,name,specialization FROM doctors WHERE hospital_id=? ORDER BY name");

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

  private void getPatients(HttpServletRequest request, PrintWriter out) throws Exception {

    int hospitalId = Integer.parseInt(request.getParameter("hospitalId"));

    Connection conn = DBConnection.getConnection();

    PreparedStatement ps = conn.prepareStatement(
        "SELECT id,name,contact FROM patients WHERE hospital_id=? ORDER BY name");

    ps.setInt(1, hospitalId);

    ResultSet rs = ps.executeQuery();

    JSONArray patients = new JSONArray();

    while (rs.next()) {

      JSONObject p = new JSONObject();

      p.put("id", rs.getInt("id"));
      p.put("name", rs.getString("name"));
      p.put("contact", rs.getString("contact"));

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
  MARK PATIENT ARRIVED
  ===========================
  */

  private void markPatientArrived(HttpServletRequest request, PrintWriter out) throws Exception {
      System.out.println("=== markPatientArrived called ===");
      
      JSONObject result = new JSONObject();
      
      try {
          int appointmentId = Integer.parseInt(request.getParameter("appointmentId"));
          System.out.println("Appointment ID: " + appointmentId);
          
          Connection conn = DBConnection.getConnection();
          System.out.println("Database connection obtained");
          
          String sql = "UPDATE appointments SET patient_arrived=1 WHERE id=?";
          PreparedStatement ps = conn.prepareStatement(sql);
          ps.setInt(1, appointmentId);
          
          int updatedCount = ps.executeUpdate();
          System.out.println("Rows updated: " + updatedCount);
          
          if (updatedCount > 0) {
              result.put("success", true);
              result.put("message", "Patient marked as arrived successfully");
              result.put("appointmentId", appointmentId);
              System.out.println("Success - returning: " + result.toString());
          } else {
              result.put("success", false);
              result.put("message", "Appointment not found or already marked");
              System.out.println("No rows updated - appointment might not exist");
          }
          
          ps.close();
          conn.close();
          
      } catch (Exception e) {
          System.out.println("ERROR in markPatientArrived: " + e.getMessage());
          e.printStackTrace();
          result.put("success", false);
          result.put("message", "Server error: " + e.getMessage());
      }
      
      // Ensure we always write something
      out.print(result.toString());
      out.flush(); // Force flush
      System.out.println("Response written to client");
  }

  /*
  ===========================
  CREATE APPOINTMENT
  ===========================
  */

  private void createAppointment(HttpServletRequest request, PrintWriter out) throws Exception {

    int patientId = Integer.parseInt(request.getParameter("patientId"));
    int doctorId = Integer.parseInt(request.getParameter("doctorId"));
    int hospitalId = Integer.parseInt(request.getParameter("hospitalId"));

    String date = request.getParameter("appointmentDate");
    String time = request.getParameter("appointmentTime");

    Connection conn = DBConnection.getConnection();

    PreparedStatement ps = conn.prepareStatement(
        "INSERT INTO appointments(patient_id,doctor_id,hospital_id,appointment_date,appointment_time,status) " +
        "VALUES(?,?,?,?,?,'pending')");

    ps.setInt(1, patientId);
    ps.setInt(2, doctorId);
    ps.setInt(3, hospitalId);
    ps.setString(4, date);
    ps.setString(5, time);

    ps.executeUpdate();

    JSONObject result = new JSONObject();
    result.put("success", true);

    out.print(result.toString());

    ps.close();
    conn.close();
  }
}