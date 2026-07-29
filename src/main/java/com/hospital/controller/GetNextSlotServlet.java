package com.hospital.controller;

import java.io.IOException;
import java.io.PrintWriter;
import java.sql.*;
import java.util.Calendar;

import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

@WebServlet("/GetNextSlotServlet")
public class GetNextSlotServlet extends HttpServlet {

    private static final int SLOT_MINUTES = 10;

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws IOException {

        resp.setContentType("application/json");
        PrintWriter out = resp.getWriter();

        String doctorIdParam = req.getParameter("doctor_id");
        String dateParam = req.getParameter("date");

        if (doctorIdParam == null || dateParam == null) {
            out.print("{\"status\":\"error\",\"message\":\"Missing parameters\"}");
            return;
        }

        int doctorId = Integer.parseInt(doctorIdParam);
        Date appointmentDate = Date.valueOf(dateParam);

        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            con = DriverManager.getConnection(
                "jdbc:mysql://findmyflat-db-poc.mysql.database.azure.com:3306/mediconnect" +
                "?useSSL=true&requireSSL=true&verifyServerCertificate=false&allowPublicKeyRetrieval=true",
                "fmfadmin",
                "@Azure#2025Db!"
            );

            /* =========================
               1️⃣ Get Doctor Slot Window
            ========================= */
            ps = con.prepareStatement(
                "SELECT start_time, end_time FROM doctor_slots WHERE doctor_id=?"
            );
            ps.setInt(1, doctorId);
            rs = ps.executeQuery();

            if (!rs.next()) {
                out.print("{\"status\":\"error\",\"message\":\"Doctor schedule not found\"}");
                return;
            }

            Time startTime = rs.getTime("start_time");
            Time endTime = rs.getTime("end_time");

            rs.close();
            ps.close();

            /* =========================
               2️⃣ Get Last Appointment
            ========================= */
            ps = con.prepareStatement(
                "SELECT appointment_time FROM appointments " +
                "WHERE doctor_id=? AND appointment_date=? " +
                "ORDER BY appointment_time DESC LIMIT 1"
            );
            ps.setInt(1, doctorId);
            ps.setDate(2, appointmentDate);
            rs = ps.executeQuery();

            Time nextSlot;

            if (rs.next()) {
                Calendar cal = Calendar.getInstance();
                cal.setTime(rs.getTime("appointment_time"));
                cal.add(Calendar.MINUTE, SLOT_MINUTES);
                nextSlot = new Time(cal.getTimeInMillis());
            } else {
                nextSlot = startTime;
            }

            /* =========================
               3️⃣ End-Time Validation
            ========================= */
            if (nextSlot.after(endTime)) {
                out.print("{\"status\":\"error\",\"message\":\"No slots available for selected date\"}");
                return;
            }

            /* =========================
               4️⃣ Success JSON
            ========================= */
            out.print(
                "{ \"status\":\"ok\", " +
                "\"db\":\"" + nextSlot + "\", " +
                "\"display\":\"" + formatTime(nextSlot) + "\" }"
            );

        } catch (Exception e) {
            e.printStackTrace();
            out.print("{\"status\":\"error\",\"message\":\"Server error\"}");
        } finally {
            try { if (rs != null) rs.close(); } catch (Exception ignored) {}
            try { if (ps != null) ps.close(); } catch (Exception ignored) {}
            try { if (con != null) con.close(); } catch (Exception ignored) {}
        }
    }

    /* =========================
       Helper: Format HH:mm AM/PM
    ========================= */
    private String formatTime(Time time) {
        Calendar cal = Calendar.getInstance();
        cal.setTime(time);

        int hour = cal.get(Calendar.HOUR);
        if (hour == 0) hour = 12;

        int minute = cal.get(Calendar.MINUTE);
        String ampm = cal.get(Calendar.AM_PM) == Calendar.AM ? "AM" : "PM";

        return String.format("%02d:%02d %s", hour, minute, ampm);
    }
}
