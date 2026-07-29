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

@WebServlet("/api/mobile/hospital/dashboard")
public class HospitalDashboardApi extends HttpServlet {

  protected void doGet(HttpServletRequest request, HttpServletResponse response)
      throws IOException {

    response.setContentType("application/json");
    response.setCharacterEncoding("UTF-8");

    PrintWriter out = response.getWriter();

    JSONObject result = new JSONObject();

    try {

      int hospitalId = Integer.parseInt(request.getParameter("hospital_id"));

      Connection conn = DBConnection.getConnection();

      // -------- Hospital Info --------
      PreparedStatement ps = conn.prepareStatement(
          "SELECT name, description, specialization FROM hospitals WHERE id=?");
      ps.setInt(1, hospitalId);

      ResultSet rs = ps.executeQuery();

      if (rs.next()) {

        JSONObject hospital = new JSONObject();
        hospital.put("name", rs.getString("name"));
        hospital.put("description", rs.getString("description"));
        hospital.put("specialization", rs.getString("specialization"));

        result.put("hospital", hospital);
      }

      rs.close();
      ps.close();

      // -------- Counts --------
      result.put("doctorCount", getCount(conn, "doctors", hospitalId));
      result.put("nurseCount", getCount(conn, "nurses", hospitalId));
      result.put("receptionistCount", getCount(conn, "receptionists", hospitalId));
      result.put("appointmentCount", getCount(conn, "appointments", hospitalId));

      // -------- Subscription --------
      ps = conn.prepareStatement(
          "SELECT plan_name, plan_code, end_date FROM hospital_subscriptions " +
          "WHERE hospital_id=? AND status='ACTIVE' ORDER BY id DESC LIMIT 1");

      ps.setInt(1, hospitalId);

      rs = ps.executeQuery();

      if (rs.next()) {

        JSONObject sub = new JSONObject();

        sub.put("planName", rs.getString("plan_name"));
        sub.put("planCode", rs.getString("plan_code"));

        java.time.LocalDateTime end = rs.getTimestamp("end_date").toLocalDateTime();
        java.time.LocalDateTime now = java.time.LocalDateTime.now();

        long daysLeft = java.time.Duration.between(now, end).toDays();

        sub.put("daysLeft", daysLeft);

        result.put("subscription", sub);
      }

      rs.close();
      ps.close();

      // -------- Recent Appointments --------
      ps = conn.prepareStatement(
          "SELECT a.id, a.appointment_date, a.status, " +
          "p.name AS patient_name, d.name AS doctor_name " +
          "FROM appointments a " +
          "JOIN patients p ON a.patient_id = p.id " +
          "JOIN doctors d ON a.doctor_id = d.id " +
          "WHERE a.hospital_id=? " +
          "ORDER BY a.appointment_date DESC LIMIT 5");

      ps.setInt(1, hospitalId);

      rs = ps.executeQuery();

      JSONArray appointments = new JSONArray();

      while (rs.next()) {

        JSONObject appt = new JSONObject();

        appt.put("id", rs.getInt("id"));
        appt.put("patient", rs.getString("patient_name"));
        appt.put("doctor", rs.getString("doctor_name"));
        appt.put("date", rs.getDate("appointment_date").toString());
        appt.put("status", rs.getString("status"));

        appointments.put(appt);
      }

      result.put("recentAppointments", appointments);

      rs.close();
      ps.close();

      result.put("success", true);

      out.print(result.toString());

      conn.close();

    } catch (Exception e) {

      JSONObject error = new JSONObject();
      error.put("success", false);
      error.put("message", "Server error");

      out.print(error.toString());

      e.printStackTrace();
    }
  }

  private int getCount(Connection conn, String table, int hospitalId) throws Exception {

    PreparedStatement ps = conn.prepareStatement(
        "SELECT COUNT(*) FROM " + table + " WHERE hospital_id=?");

    ps.setInt(1, hospitalId);

    ResultSet rs = ps.executeQuery();

    int count = 0;

    if (rs.next()) {
      count = rs.getInt(1);
    }

    rs.close();
    ps.close();

    return count;
  }
}