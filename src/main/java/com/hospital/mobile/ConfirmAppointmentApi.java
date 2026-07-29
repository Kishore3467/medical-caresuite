package com.hospital.mobile;

import java.io.IOException;
import java.io.PrintWriter;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import org.json.JSONObject;

@WebServlet("/api/mobile/patient/confirm-appointment")
public class ConfirmAppointmentApi extends HttpServlet {

  protected void doGet(HttpServletRequest request, HttpServletResponse response)
      throws IOException {

    response.setContentType("application/json");
    PrintWriter out = response.getWriter();

    int doctorId = Integer.parseInt(request.getParameter("doctorId"));
    int hospitalId = Integer.parseInt(request.getParameter("hospitalId"));
    int userId = Integer.parseInt(request.getParameter("userId"));

    Connection conn = null;

    try {
      Class.forName("com.mysql.cj.jdbc.Driver");
      conn = DriverManager.getConnection(
        "jdbc:mysql://findmyflat-db-poc.mysql.database.azure.com:3306/mediconnect",
        "fmfadmin",
        "@Azure#2025Db!"
      );

      // ---- Patient ----
      PreparedStatement ps = conn.prepareStatement(
        "SELECT p.id, u.name, u.email, p.contact FROM patients p JOIN users u ON p.user_id=u.id WHERE p.user_id=?"
      );
      ps.setInt(1, userId);
      ResultSet rs = ps.executeQuery();
      rs.next();

      JSONObject patient = new JSONObject();
      patient.put("id", rs.getInt("id"));
      patient.put("name", rs.getString("name"));
      patient.put("email", rs.getString("email"));
      patient.put("phone", rs.getString("contact"));

      // ---- Doctor ----
      ps = conn.prepareStatement(
        "SELECT name,specialization,consultation_fee,email FROM doctors WHERE id=?"
      );
      ps.setInt(1, doctorId);
      rs = ps.executeQuery();
      rs.next();

      JSONObject doctor = new JSONObject();
      doctor.put("id", doctorId);
      doctor.put("name", rs.getString("name"));
      doctor.put("specialization", rs.getString("specialization"));
      doctor.put("email", rs.getString("email"));
      doctor.put("consultationFee", rs.getBigDecimal("consultation_fee"));

      // ---- Slot ----
      ps = conn.prepareStatement(
        "SELECT start_time,end_time FROM doctor_slots WHERE doctor_id=? AND hospital_id=?"
      );
      ps.setInt(1, doctorId);
      ps.setInt(2, hospitalId);
      rs = ps.executeQuery();
      rs.next();

      doctor.put("startTime", rs.getTime("start_time").toString());
      doctor.put("endTime", rs.getTime("end_time").toString());

      // ---- Hospital ----
      ps = conn.prepareStatement("SELECT name FROM hospitals WHERE id=?");
      ps.setInt(1, hospitalId);
      rs = ps.executeQuery();
      rs.next();

      JSONObject hospital = new JSONObject();
      hospital.put("id", hospitalId);
      hospital.put("name", rs.getString("name"));

      // ---- FINAL RESPONSE ----
      JSONObject json = new JSONObject();
      json.put("success", true);
      json.put("patient", patient);
      json.put("doctor", doctor);
      json.put("hospital", hospital);

      out.print(json.toString());

    } catch (Exception e) {
      out.print("{\"success\":false,\"message\":\"Server error\"}");
      e.printStackTrace();
    }
  }
}