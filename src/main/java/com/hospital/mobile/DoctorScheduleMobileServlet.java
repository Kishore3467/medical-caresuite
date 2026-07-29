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
import java.util.Calendar;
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

@WebServlet("/api/mobile/doctor/schedule")
public class DoctorScheduleMobileServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    String url = "jdbc:mysql://findmyflat-db-poc.mysql.database.azure.com:3306/mediconnect?useSSL=true&requireSSL=true&verifyServerCertificate=false&allowPublicKeyRetrieval=true";
    String username = "fmfadmin";
    String password = "@Azure#2025Db!";

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        PrintWriter out = response.getWriter();
        Map<String, Object> jsonResponse = new HashMap<>();

        String userIdStr = request.getParameter("userId");
        if (userIdStr == null || userIdStr.isEmpty()) {
            jsonResponse.put("success", false);
            jsonResponse.put("message", "userId is required");
            out.print(new Gson().toJson(jsonResponse));
            return;
        }

        int doctorId = Integer.parseInt(userIdStr);
        String selectedDate = request.getParameter("date");
        if (selectedDate == null || selectedDate.isEmpty()) {
            selectedDate = new java.sql.Date(System.currentTimeMillis()).toString();
        }

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
        } catch (Exception e) {
        }

        try (Connection conn = DriverManager.getConnection(url, username, password)) {
            // Doctor Details
            Map<String, Object> doctorInfo = new HashMap<>();
            String doctorQuery = "SELECT d.name, d.specialization, h.name as hospital_name " +
                    "FROM doctors d JOIN hospitals h ON d.hospital_id = h.id WHERE d.id = ?";
            try (PreparedStatement pstmt = conn.prepareStatement(doctorQuery)) {
                pstmt.setInt(1, doctorId);
                try (ResultSet rs = pstmt.executeQuery()) {
                    if (rs.next()) {
                        doctorInfo.put("name", rs.getString("name"));
                        doctorInfo.put("specialization", rs.getString("specialization"));
                        doctorInfo.put("hospitalName", rs.getString("hospital_name"));
                    }
                }
            }
            jsonResponse.put("doctorInfo", doctorInfo);

            // Check Leave
            boolean isOnLeave = false;
            Map<String, String> leaveInfo = new HashMap<>();
            String leaveQuery = "SELECT * FROM doctor_leaves WHERE doctor_id = ? AND leave_date = ? AND status = 'approved'";
            try (PreparedStatement pstmt = conn.prepareStatement(leaveQuery)) {
                pstmt.setInt(1, doctorId);
                pstmt.setString(2, selectedDate);
                try (ResultSet rs = pstmt.executeQuery()) {
                    if (rs.next()) {
                        isOnLeave = true;
                        leaveInfo.put("type", rs.getString("leave_type"));
                        leaveInfo.put("reason", rs.getString("reason"));
                        leaveInfo.put("status", rs.getString("status"));
                    }
                }
            }
            jsonResponse.put("isOnLeave", isOnLeave);
            jsonResponse.put("leaveInfo", leaveInfo);

            // Regular Schedule
            String regularStartTimeStr = null;
            String regularEndTimeStr = null;
            Map<String, String> scheduleInfo = new HashMap<>();
            String slotQuery = "SELECT * FROM doctor_slots WHERE doctor_id = ?";
            try (PreparedStatement pstmt = conn.prepareStatement(slotQuery)) {
                pstmt.setInt(1, doctorId);
                try (ResultSet rs = pstmt.executeQuery()) {
                    if (rs.next()) {
                        regularStartTimeStr = rs.getString("start_time");
                        regularEndTimeStr = rs.getString("end_time");
                        scheduleInfo.put("startTime", regularStartTimeStr);
                        scheduleInfo.put("endTime", regularEndTimeStr);
                    }
                }
            }
            jsonResponse.put("scheduleInfo", scheduleInfo);

            List<Map<String, Object>> appointments = new ArrayList<>();
            List<Map<String, Object>> availableSlots = new ArrayList<>();

            if (!isOnLeave && regularStartTimeStr != null) {
                String appointmentQuery = "SELECT a.*, p.name as patient_name " +
                        "FROM appointments a JOIN patients p ON a.patient_id = p.id " +
                        "WHERE a.doctor_id = ? AND a.appointment_date = ? " +
                        "AND a.status IN ('confirmed', 'pending', 'scheduled') ORDER BY a.appointment_time";
                try (PreparedStatement pstmt = conn.prepareStatement(appointmentQuery)) {
                    pstmt.setInt(1, doctorId);
                    pstmt.setString(2, selectedDate);
                    try (ResultSet rs = pstmt.executeQuery()) {
                        while (rs.next()) {
                            Map<String, Object> appointment = new HashMap<>();
                            appointment.put("id", rs.getString("id"));
                            appointment.put("patient_name", rs.getString("patient_name"));
                            appointment.put("patient_id", rs.getString("patient_id"));
                            appointment.put("appointment_time", rs.getString("appointment_time"));
                            appointment.put("status", rs.getString("status"));
                            appointment.put("patient_arrived", rs.getString("patient_arrived"));
                            appointment.put("reason", rs.getString("reason"));
                            appointment.put("priority", rs.getString("priority"));
                            appointments.add(appointment);
                        }
                    }
                }

                availableSlots = generateAvailableSlots(conn, doctorId, selectedDate, regularStartTimeStr,
                        regularEndTimeStr, 10);
            }
            jsonResponse.put("appointments", appointments);
            jsonResponse.put("availableSlots", availableSlots);

            // Leave Calendar
            List<Map<String, String>> leaveCalendar = new ArrayList<>();
            SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd");
            Calendar cal = Calendar.getInstance();
            cal.setTime(sdf.parse(selectedDate));
            int year = cal.get(Calendar.YEAR);
            int month = cal.get(Calendar.MONTH) + 1;
            String startDate = String.format("%d-%02d-01", year, month);
            String endDate = String.format("%d-%02d-%d", year, month, cal.getActualMaximum(Calendar.DAY_OF_MONTH));

            String calendarQuery = "SELECT * FROM doctor_leaves WHERE doctor_id = ? AND leave_date BETWEEN ? AND ? ORDER BY leave_date";
            try (PreparedStatement pstmt = conn.prepareStatement(calendarQuery)) {
                pstmt.setInt(1, doctorId);
                pstmt.setString(2, startDate);
                pstmt.setString(3, endDate);
                try (ResultSet rs = pstmt.executeQuery()) {
                    while (rs.next()) {
                        Map<String, String> leave = new HashMap<>();
                        leave.put("date", rs.getString("leave_date"));
                        leave.put("type", rs.getString("leave_type"));
                        leave.put("reason", rs.getString("reason"));
                        leave.put("status", rs.getString("status"));
                        leaveCalendar.add(leave);
                    }
                }
            }
            jsonResponse.put("leaveCalendar", leaveCalendar);

            // Quick Stats
            Map<String, Object> stats = new HashMap<>();
            stats.put("totalAppointments", appointments.size());
            stats.put("patientsArrived",
                    appointments.stream().filter(a -> "1".equals(a.get("patient_arrived"))).count());
            stats.put("availableSlotsCount", availableSlots.stream().filter(s -> (Boolean) s.get("available")).count());
            stats.put("leaveDaysCount", leaveCalendar.size());
            jsonResponse.put("stats", stats);

            jsonResponse.put("success", true);
            jsonResponse.put("selectedDate", selectedDate);

        } catch (Exception e) {
            e.printStackTrace();
            jsonResponse.put("success", false);
            jsonResponse.put("message", "Database error: " + e.getMessage());
        }

        out.print(new Gson().toJson(jsonResponse));
    }

    private List<Map<String, Object>> generateAvailableSlots(Connection conn, int doctorId, String date,
            String startTime, String endTime, int intervalMinutes) {
        List<Map<String, Object>> slots = new ArrayList<>();
        List<String> bookedTimes = new ArrayList<>();

        String bookedQuery = "SELECT appointment_time FROM appointments WHERE doctor_id = ? AND appointment_date = ? AND status IN ('confirmed', 'pending')";
        try (PreparedStatement pstmt = conn.prepareStatement(bookedQuery)) {
            pstmt.setInt(1, doctorId);
            pstmt.setString(2, date);
            try (ResultSet rs = pstmt.executeQuery()) {
                while (rs.next()) {
                    bookedTimes.add(rs.getString("appointment_time"));
                }
            }
        } catch (SQLException e) {
        }

        try {
            SimpleDateFormat timeFormat = new SimpleDateFormat("HH:mm:ss");
            Date start = timeFormat.parse(startTime);
            Date end = timeFormat.parse(endTime);
            Calendar cal = Calendar.getInstance();
            cal.setTime(start);

            while (cal.getTime().before(end)) {
                String slotTime = timeFormat.format(cal.getTime());
                boolean isBooked = bookedTimes.contains(slotTime);
                Map<String, Object> slot = new HashMap<>();
                slot.put("time", slotTime);
                slot.put("available", !isBooked);
                slot.put("display", slotTime.substring(0, 5));
                slots.add(slot);
                cal.add(Calendar.MINUTE, intervalMinutes);
            }
        } catch (Exception e) {
        }

        return slots;
    }
}
