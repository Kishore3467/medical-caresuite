package com.hospital.mobile;

import java.io.IOException;
import java.io.PrintWriter;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Date;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import com.google.gson.Gson;

@WebServlet("/api/mobile/doctor/appointments")
public class DoctorAppointmentsMobileServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        PrintWriter out = response.getWriter();
        Map<String, Object> jsonResponse = new HashMap<>();

        // In a real mobile app, you would validate a token instead of a session
        // For this example, we'll expect user_id as a parameter or from a token
        String userIdStr = request.getParameter("userId");
        if (userIdStr == null || userIdStr.isEmpty()) {
            jsonResponse.put("success", false);
            jsonResponse.put("message", "User ID is required");
            out.print(new Gson().toJson(jsonResponse));
            return;
        }

        int userId = Integer.parseInt(userIdStr);
        int doctorId = 0;

        String filter = request.getParameter("filter");
        String search = request.getParameter("search");
        String statusFilter = request.getParameter("status");
        String dateFilter = request.getParameter("date");

        if (filter == null)
            filter = "upcoming";
        if (search == null)
            search = "";
        if (statusFilter == null)
            statusFilter = "all";
        if (dateFilter == null)
            dateFilter = "";

        List<Map<String, String>> appointments = new ArrayList<>();
        Map<String, Integer> stats = new HashMap<>();
        stats.put("upcoming", 0);
        stats.put("today", 0);
        stats.put("pending", 0);
        stats.put("completed", 0);

        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            con = DriverManager.getConnection(
                    "jdbc:mysql://findmyflat-db-poc.mysql.database.azure.com:3306/mediconnect" +
                            "?useSSL=true&requireSSL=true&verifyServerCertificate=false&allowPublicKeyRetrieval=true",
                    "fmfadmin",
                    "@Azure#2025Db!");

            // Fetch doctor info based on user_id
            ps = con.prepareStatement(
                    "SELECT d.id, d.name, d.specialization, h.name AS hospital_name " +
                            "FROM doctors d " +
                            "JOIN hospitals h ON d.hospital_id = h.id " +
                            "WHERE d.user_id = ?");
            ps.setInt(1, userId);
            rs = ps.executeQuery();

            if (rs.next()) {
                doctorId = rs.getInt("id");

                // Add doctor info to response
                Map<String, String> doctorInfo = new HashMap<>();
                doctorInfo.put("id", String.valueOf(doctorId));
                doctorInfo.put("name", rs.getString("name"));
                doctorInfo.put("specialization", rs.getString("specialization"));
                doctorInfo.put("hospital_name", rs.getString("hospital_name"));
                jsonResponse.put("doctorInfo", doctorInfo);
            } else {
                jsonResponse.put("success", false);
                jsonResponse.put("message", "Doctor profile not found for this user");
                out.print(new Gson().toJson(jsonResponse));
                return;
            }
            rs.close();
            ps.close();

            // Build query for appointments
            StringBuilder query = new StringBuilder(
                    "SELECT a.id, a.appointment_date, a.appointment_time, a.status, " +
                            "p.id as patient_id, p.name AS patient_name, p.email AS patient_email, " +
                            "p.contact AS patient_phone, h.name AS hospital_name, h.location AS hospital_address, " +
                            "p.gender, p.age, p.blood_group, " +
                            "pr.id AS prescription_id, pr.prescription, pr.diagnosis, pr.follow_up_date, pr.advice, " +
                            "pr.blood_pressure, pr.sugar_level, pr.weight, pr.height, pr.temperature, " +
                            "pr.respiratory_rate, pr.pulse_rate, pr.notes " +
                            "FROM appointments a " +
                            "JOIN patients p ON a.patient_id = p.id " +
                            "JOIN hospitals h ON a.hospital_id = h.id " +
                            "LEFT JOIN prescriptions pr ON a.id = pr.appointment_id " +
                            "WHERE a.doctor_id = ?");

            List<String> conditions = new ArrayList<>();
            List<Object> parameters = new ArrayList<>();
            parameters.add(doctorId);

            // Apply status filter
            if (!"all".equals(statusFilter) && !statusFilter.isEmpty()) {
                conditions.add("a.status = ?");
                parameters.add(statusFilter);
            }

            // Apply date filter
            if (dateFilter != null && !dateFilter.isEmpty()) {
                conditions.add("DATE(a.appointment_date) = ?");
                parameters.add(dateFilter);
            }

            // Apply search filter
            if (search != null && !search.isEmpty()) {
                conditions.add("(p.name LIKE ? OR p.email LIKE ? OR p.contact LIKE ?)");
                parameters.add("%" + search + "%");
                parameters.add("%" + search + "%");
                parameters.add("%" + search + "%");
            }

            // Apply time-based filters
            Date today = new Date();
            SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd");
            String todayStr = sdf.format(today);

            if ("today".equals(filter)) {
                conditions.add("DATE(a.appointment_date) = ?");
                parameters.add(todayStr);
            } else if ("upcoming".equals(filter)) {
                conditions.add("(a.status = 'pending' OR a.status = 'confirmed') AND a.appointment_date >= ?");
                parameters.add(todayStr);
            } else if ("pending".equals(filter)) {
                conditions.add("a.status = 'pending'");
            } else if ("completed".equals(filter)) {
                conditions.add("a.status = 'completed'");
            } else if ("cancelled".equals(filter)) {
                conditions.add("a.status = 'cancelled'");
            }

            // Add conditions to query
            if (!conditions.isEmpty()) {
                query.append(" AND ").append(String.join(" AND ", conditions));
            }

            // Order by appointment date
            query.append(" ORDER BY a.appointment_date ASC, a.appointment_time ASC");

            ps = con.prepareStatement(query.toString());
            for (int i = 0; i < parameters.size(); i++) {
                ps.setObject(i + 1, parameters.get(i));
            }

            rs = ps.executeQuery();

            while (rs.next()) {
                Map<String, String> appointment = new HashMap<>();
                appointment.put("id", rs.getString("id"));
                appointment.put("patient_id", rs.getString("patient_id"));
                appointment.put("patient_name", rs.getString("patient_name"));
                appointment.put("patient_email", rs.getString("patient_email"));
                appointment.put("patient_phone", rs.getString("patient_phone"));
                appointment.put("appointment_date", rs.getString("appointment_date"));
                appointment.put("appointment_time", rs.getString("appointment_time"));
                appointment.put("status", rs.getString("status"));
                appointment.put("hospital_name", rs.getString("hospital_name"));
                appointment.put("hospital_address", rs.getString("hospital_address"));
                appointment.put("gender", rs.getString("gender"));
                appointment.put("age", rs.getString("age"));
                appointment.put("blood_group", rs.getString("blood_group"));

                // Prescription details
                appointment.put("prescription_id", rs.getString("prescription_id"));
                appointment.put("prescription", rs.getString("prescription"));
                appointment.put("diagnosis", rs.getString("diagnosis"));
                appointment.put("follow_up_date", rs.getString("follow_up_date"));
                appointment.put("advice", rs.getString("advice"));
                appointment.put("blood_pressure", rs.getString("blood_pressure"));
                appointment.put("sugar_level", rs.getString("sugar_level"));
                appointment.put("weight", rs.getString("weight"));
                appointment.put("height", rs.getString("height"));
                appointment.put("temperature", rs.getString("temperature"));
                appointment.put("respiratory_rate", rs.getString("respiratory_rate"));
                appointment.put("pulse_rate", rs.getString("pulse_rate"));
                appointment.put("prescription_notes", rs.getString("notes"));

                appointments.add(appointment);

                // Calculate statistics
                String status = rs.getString("status").toLowerCase();
                String apptDate = rs.getString("appointment_date");

                if (("pending".equals(status) || "confirmed".equals(status)) &&
                        apptDate.compareTo(todayStr) >= 0) {
                    stats.put("upcoming", stats.get("upcoming") + 1);
                }

                if (todayStr.equals(apptDate)) {
                    stats.put("today", stats.get("today") + 1);
                }

                if ("pending".equals(status)) {
                    stats.put("pending", stats.get("pending") + 1);
                }

                if ("completed".equals(status)) {
                    stats.put("completed", stats.get("completed") + 1);
                }
            }

            jsonResponse.put("success", true);
            jsonResponse.put("stats", stats);
            jsonResponse.put("appointments", appointments);

        } catch (Exception e) {
            e.printStackTrace();
            jsonResponse.put("success", false);
            jsonResponse.put("message", "Error loading appointments: " + e.getMessage());
        } finally {
            if (rs != null)
                try {
                    rs.close();
                } catch (SQLException e) {
                }
            if (ps != null)
                try {
                    ps.close();
                } catch (SQLException e) {
                }
            if (con != null)
                try {
                    con.close();
                } catch (SQLException e) {
                }
        }

        out.print(new Gson().toJson(jsonResponse));
        out.flush();
    }
}
