package com.hospital.controller;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.io.PrintWriter;
import java.sql.*;
import java.time.LocalDate;
import java.time.temporal.ChronoUnit;
import java.util.*;

@WebServlet("/GetDoctorAvailabilityServlet")
public class GetDoctorAvailabilityServlet extends HttpServlet {

    private static final String DB_URL =
        "jdbc:mysql://findmyflat-db-poc.mysql.database.azure.com:3306/mediconnect" +
        "?useSSL=true&requireSSL=true&verifyServerCertificate=false&allowPublicKeyRetrieval=true";

    private static final String DB_USER = "fmfadmin";
    private static final String DB_PASS = "@Azure#2025Db!";

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");

        PrintWriter out = response.getWriter();

        String doctorIdParam = request.getParameter("doctorId");
        String hospitalIdParam = request.getParameter("hospitalId");

        if (doctorIdParam == null || hospitalIdParam == null) {
            out.print("{}");
            return;
        }

        int doctorId = Integer.parseInt(doctorIdParam);
        int hospitalId = Integer.parseInt(hospitalIdParam);

        Connection conn = null;

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            conn = DriverManager.getConnection(DB_URL, DB_USER, DB_PASS);

            /* ---------------------------------------------------
             * 1️⃣ GET DOCTOR WORKING HOURS
             * --------------------------------------------------- */
            Time startTime = null;
            Time endTime = null;

            PreparedStatement ps = conn.prepareStatement(
                "SELECT start_time, end_time FROM doctor_slots WHERE doctor_id=? AND hospital_id=?"
            );
            ps.setInt(1, doctorId);
            ps.setInt(2, hospitalId);

            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                startTime = rs.getTime("start_time");
                endTime = rs.getTime("end_time");
            }
            rs.close();
            ps.close();

            if (startTime == null || endTime == null) {
                out.print("{}");
                return;
            }

            long totalMinutes =
                ChronoUnit.MINUTES.between(startTime.toLocalTime(), endTime.toLocalTime());

            int totalSlots = (int) (totalMinutes / 10); // 10-minute slots

            /* ---------------------------------------------------
             * 2️⃣ GET BOOKINGS COUNT PER DATE
             * --------------------------------------------------- */
            Map<LocalDate, Integer> bookedMap = new HashMap<>();

            ps = conn.prepareStatement(
                "SELECT appointment_date, COUNT(*) AS booked " +
                "FROM appointments " +
                "WHERE doctor_id=? AND hospital_id=? " +
                "AND status IN ('pending','confirmed') " +
                "GROUP BY appointment_date"
            );
            ps.setInt(1, doctorId);
            ps.setInt(2, hospitalId);

            rs = ps.executeQuery();
            while (rs.next()) {
                bookedMap.put(
                    rs.getDate("appointment_date").toLocalDate(),
                    rs.getInt("booked")
                );
            }
            rs.close();
            ps.close();

            /* ---------------------------------------------------
             * 3️⃣ GET DOCTOR LEAVE DATES
             * --------------------------------------------------- */
            Set<LocalDate> leaveDates = new HashSet<>();

            ps = conn.prepareStatement(
                "SELECT leave_date FROM doctor_leaves " +
                "WHERE doctor_id=? AND hospital_id=? AND status='approved'"
            );
            ps.setInt(1, doctorId);
            ps.setInt(2, hospitalId);

            rs = ps.executeQuery();
            while (rs.next()) {
                leaveDates.add(rs.getDate("leave_date").toLocalDate());
            }
            rs.close();
            ps.close();

            /* ---------------------------------------------------
             * 4️⃣ BUILD JSON FOR NEXT 30 DAYS
             * --------------------------------------------------- */
            LocalDate today = LocalDate.now();
            LocalDate endDate = today.plusDays(30);

            StringBuilder json = new StringBuilder();
            json.append("{");

            boolean first = true;

            for (LocalDate date = today; !date.isAfter(endDate); date = date.plusDays(1)) {

                if (!first) json.append(",");
                first = false;

                json.append("\"").append(date).append("\":");

                if (leaveDates.contains(date)) {
                    json.append("{\"status\":\"LEAVE\"}");
                    continue;
                }

                int booked = bookedMap.getOrDefault(date, 0);

                String status;
                if (booked >= totalSlots) {
                    status = "FULL";
                } else if (booked >= totalSlots * 0.7) {
                    status = "LIMITED";
                } else {
                    status = "AVAILABLE";
                }

                json.append("{")
                    .append("\"status\":\"").append(status).append("\",")
                    .append("\"booked\":").append(booked).append(",")
                    .append("\"total\":").append(totalSlots)
                    .append("}");
            }

            json.append("}");

            out.print(json.toString());

        } catch (Exception e) {
            e.printStackTrace();
            out.print("{}");
        } finally {
            try { if (conn != null) conn.close(); } catch (Exception ignored) {}
        }
    }
}
