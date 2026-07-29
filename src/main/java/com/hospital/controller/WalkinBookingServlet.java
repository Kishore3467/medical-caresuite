package com.hospital.controller;

import java.io.IOException;
import java.sql.*;
import java.util.Calendar;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

@WebServlet("/WalkinBookingServlet")
public class WalkinBookingServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        req.setCharacterEncoding("UTF-8");

        /* =========================
           READ FORM DATA
        ========================= */
        String patientName = req.getParameter("patient_name");
        String mobile = req.getParameter("mobile");
        String ageParam = req.getParameter("age");
        String gender = req.getParameter("gender");
        String reason = req.getParameter("reason");

        int doctorId = Integer.parseInt(req.getParameter("doctor_id"));
        int hospitalId = Integer.parseInt(req.getParameter("hospital_id"));
        Date appointmentDate = Date.valueOf(req.getParameter("appointment_date"));

        Integer age = (ageParam != null && !ageParam.trim().isEmpty())
                ? Integer.parseInt(ageParam)
                : null;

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
               1️⃣ FIND OR CREATE OFFLINE USER + PATIENT
            ========================= */
            int patientId = 0;
            int userId = 0;

            // Check existing patient by mobile
            ps = con.prepareStatement(
                "SELECT id, user_id FROM patients WHERE contact = ? LIMIT 1"
            );
            ps.setString(1, mobile);
            rs = ps.executeQuery();

            if (rs.next()) {
                patientId = rs.getInt("id");
                userId = rs.getInt("user_id");
            }

            rs.close();
            ps.close();

            // Create OFFLINE user & patient if not exists
            if (patientId == 0) {

                // Create user (OFFLINE)
                ps = con.prepareStatement(
                    "INSERT INTO users (name, role, status, registration_type) " +
                    "VALUES (?, 'patient', 'active', 'offline')",
                    Statement.RETURN_GENERATED_KEYS
                );
                ps.setString(1, patientName);
                ps.executeUpdate();

                ResultSet keys = ps.getGeneratedKeys();
                if (keys.next()) {
                    userId = keys.getInt(1);
                }
                keys.close();
                ps.close();

                // Create patient
                ps = con.prepareStatement(
                    "INSERT INTO patients (name, contact, age, gender, user_id) " +
                    "VALUES (?, ?, ?, ?, ?)",
                    Statement.RETURN_GENERATED_KEYS
                );
                ps.setString(1, patientName);
                ps.setString(2, mobile);

                if (age != null) ps.setInt(3, age);
                else ps.setNull(3, Types.INTEGER);

                ps.setString(4, gender);
                ps.setInt(5, userId);
                ps.executeUpdate();

                keys = ps.getGeneratedKeys();
                if (keys.next()) {
                    patientId = keys.getInt(1);
                }
                keys.close();
                ps.close();
            }

            /* =========================
               2️⃣ GET DOCTOR SLOT
            ========================= */
            Time startTime = null;
            Time endTime = null;

            ps = con.prepareStatement(
                "SELECT start_time, end_time FROM doctor_slots WHERE doctor_id=? AND hospital_id=?"
            );
            ps.setInt(1, doctorId);
            ps.setInt(2, hospitalId);
            rs = ps.executeQuery();

            if (!rs.next()) {
                throw new Exception("Doctor slot not configured");
            }

            startTime = rs.getTime("start_time");
            endTime = rs.getTime("end_time");

            rs.close();
            ps.close();

            /* =========================
               3️⃣ CALCULATE NEXT SLOT
            ========================= */
            Time appointmentTime;

            ps = con.prepareStatement(
                "SELECT appointment_time FROM appointments " +
                "WHERE doctor_id=? AND hospital_id=? AND appointment_date=? " +
                "ORDER BY appointment_time DESC LIMIT 1"
            );
            ps.setInt(1, doctorId);
            ps.setInt(2, hospitalId);
            ps.setDate(3, appointmentDate);
            rs = ps.executeQuery();

            if (rs.next()) {
                Calendar cal = Calendar.getInstance();
                cal.setTime(rs.getTime("appointment_time"));
                cal.add(Calendar.MINUTE, 10);
                appointmentTime = new Time(cal.getTimeInMillis());
            } else {
                appointmentTime = startTime;
            }

            rs.close();
            ps.close();

            if (appointmentTime.after(endTime)) {
                throw new Exception("No available slots for selected date");
            }

            /* =========================
               4️⃣ INSERT APPOINTMENT
            ========================= */
            ps = con.prepareStatement(
                "INSERT INTO appointments " +
                "(patient_id, doctor_id, hospital_id, appointment_date, appointment_time, status, patient_arrived, reason) " +
                "VALUES (?, ?, ?, ?, ?, 'pending', 1, ?)",
                Statement.RETURN_GENERATED_KEYS
            );
            ps.setInt(1, patientId);
            ps.setInt(2, doctorId);
            ps.setInt(3, hospitalId);
            ps.setDate(4, appointmentDate);
            ps.setTime(5, appointmentTime);
            ps.setString(6, reason);
            ps.executeUpdate();

            ResultSet keys = ps.getGeneratedKeys();
            int appointmentId = 0;
            if (keys.next()) {
                appointmentId = keys.getInt(1);
            }
            keys.close();
            ps.close();

            /* =========================
               5️⃣ REDIRECT SUCCESS
            ========================= */
            resp.sendRedirect("walkin_success.jsp?appointmentId=" + appointmentId);

        } catch (Exception e) {
            e.printStackTrace();
            resp.sendError(
                HttpServletResponse.SC_INTERNAL_SERVER_ERROR,
                e.getMessage()
            );
        } finally {
            try { if (rs != null) rs.close(); } catch (Exception ignored) {}
            try { if (ps != null) ps.close(); } catch (Exception ignored) {}
            try { if (con != null) con.close(); } catch (Exception ignored) {}
        }
    }
}
