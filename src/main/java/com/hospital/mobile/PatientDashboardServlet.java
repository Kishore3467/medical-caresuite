package com.hospital.mobile;


import javax.servlet.*;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;
import java.sql.*;
import org.json.JSONArray;
import org.json.JSONObject;

@WebServlet("/api/mobile/patient/dashboard")
public class PatientDashboardServlet extends HttpServlet {

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        response.setContentType("application/json");
        JSONObject result = new JSONObject();

        String userIdStr = request.getParameter("userId");
        if (userIdStr == null) {
            result.put("success", false);
            result.put("message", "User ID required");
            response.getWriter().write(result.toString());
            return;
        }

        int userId = Integer.parseInt(userIdStr);

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            Connection con = DriverManager.getConnection(
                "jdbc:mysql://findmyflat-db-poc.mysql.database.azure.com:3306/mediconnect" +
                "?useSSL=true&requireSSL=true&verifyServerCertificate=false",
                "fmfadmin",
                "@Azure#2025Db!"
            );

            // 🔹 Get patient
            PreparedStatement psPatient =
                con.prepareStatement("SELECT id,name FROM patients WHERE user_id=?");
            psPatient.setInt(1, userId);
            ResultSet rsPatient = psPatient.executeQuery();

            if (!rsPatient.next()) {
                result.put("success", false);
                result.put("message", "Patient not found");
                response.getWriter().write(result.toString());
                return;
            }

            int patientId = rsPatient.getInt("id");
            result.put("patientName", rsPatient.getString("name"));

            // 🔹 Appointments
            PreparedStatement ps = con.prepareStatement(
            	    "SELECT " +
            	    "  a.id AS appointment_id, " +
            	    "  a.appointment_date, " +
            	    "  a.status, " +
            	    "  a.patient_arrived, " +

            	    "  d.id AS doctor_id, " +
            	    "  d.name AS doctor_name, " +
            	    "  d.email AS doctor_email, " +
            	    "  d.specialization AS doctor_specialization, " +

            	    "  h.name AS hospital_name, " +
            	    "  h.location AS hospital_address, " +

            	    "  MAX(pr.prescription) AS prescription, " +
            	    "  MAX(pr.age) AS age, " +
            	    "  MAX(pr.weight) AS weight, " +
            	    "  MAX(pr.height) AS height, " +
            	    "  MAX(pr.blood_pressure) AS blood_pressure, " +
            	    "  MAX(pr.sugar_level) AS sugar_level, " +
            	    "  MAX(pr.bmi) AS bmi " +

            	    "FROM appointments a " +
            	    "JOIN doctors d ON a.doctor_id = d.id " +
            	    "JOIN hospitals h ON a.hospital_id = h.id " +
            	    "LEFT JOIN prescriptions pr ON a.id = pr.appointment_id " +
            	    "WHERE a.patient_id = ? " +
            	    "GROUP BY a.id " +
            	    "ORDER BY a.appointment_date ASC"
            	);

            	ps.setInt(1, patientId);
            	ResultSet rs = ps.executeQuery();

            JSONArray appointments = new JSONArray();

            while (rs.next()) {
                JSONObject ap = new JSONObject();

                // ✅ ALWAYS use appointment_id as id
                ap.put("id", rs.getInt("appointment_id"));

                ap.put("appointmentDate",
                        rs.getTimestamp("appointment_date").toString());
                ap.put("status", rs.getString("status"));
                ap.put("patientArrived", rs.getInt("patient_arrived"));

                ap.put("doctorId", rs.getInt("doctor_id"));
                ap.put("doctorName", rs.getString("doctor_name"));
                ap.put("doctorEmail", rs.getString("doctor_email"));
                ap.put("specialization", rs.getString("doctor_specialization"));

                ap.put("hospitalName", rs.getString("hospital_name"));
                ap.put("hospitalAddress", rs.getString("hospital_address"));

                ap.put("prescription", rs.getString("prescription"));
                ap.put("vitalAge", rs.getObject("age"));
                ap.put("weight", rs.getObject("weight"));
                ap.put("height", rs.getObject("height"));
                ap.put("bloodPressure", rs.getString("blood_pressure"));
                ap.put("sugarLevel", rs.getString("sugar_level"));
                ap.put("bmi", rs.getObject("bmi"));

                appointments.put(ap);
            }
            result.put("success", true);
            result.put("appointments", appointments);

            con.close();
        } catch (Exception e) {
            e.printStackTrace();
            result.put("success", false);
            result.put("message", "Server error");
        }

        response.getWriter().write(result.toString());
    }
}