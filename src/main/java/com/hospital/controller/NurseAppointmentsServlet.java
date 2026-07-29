package com.hospital.controller;

import java.io.IOException;
import java.sql.*;
import java.util.*;
import javax.servlet.*;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/NurseAppointments")
public class NurseAppointmentsServlet extends HttpServlet {

	private static final String URL = 
		    "jdbc:mysql://findmyflat-db-poc.mysql.database.azure.com:3306/mediconnect"
		  + "?useSSL=true"
		  + "&requireSSL=true"
		  + "&verifyServerCertificate=false"
		  + "&allowPublicKeyRetrieval=true";

		private static final String USER = "fmfadmin";
		private static final String PASS = "@Azure#2025Db!";
		
		


    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
    	
    	System.out.println("Trying Azure DB connection...");
    	Connection conn;
		try {
			conn = DriverManager.getConnection(URL, USER, PASS);
		} catch (SQLException e) {
			// TODO Auto-generated catch block
			e.printStackTrace();
		}
    	System.out.println("✔ Azure DB Connected successfully!");


        System.out.println("===== NurseAppointmentsServlet Called =====");
        
        HttpSession session = request.getSession(false);

        if (session == null) {
            System.out.println("❌ Session is NULL");
            response.sendRedirect("login.jsp?error=noSession");
            return;
        }

        Object hospObj = session.getAttribute("hospitalId");
        System.out.println("📌 Session hospitalId = " + hospObj);

        if (hospObj == null) {
            System.out.println("❌ hospitalId not found in session");
            response.sendRedirect("login.jsp?error=hospitalMissing");
            return;
        }

        int hospitalId;
        try {
            hospitalId =1;
        } catch (Exception ex) {
            System.out.println("❌ Invalid hospitalId in session");
            response.sendRedirect("login.jsp?error=hospitalInvalid");
            return;
        }

        List<Map<String, Object>> appointments = new ArrayList<>();

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
             conn = DriverManager.getConnection(URL, USER, PASS);

            System.out.println("✔ DB Connected Successfully");

            String sql = "SELECT a.id AS appointment_id, a.appointment_date, a.appointment_time, a.status, "
                    + "p.name AS patient_name, p.contact AS patient_contact, p.gender AS patient_gender, "
                    + "d.name AS doctor_name, d.specialization "
                    + "FROM appointments a "
                    + "JOIN patients p ON a.patient_id = p.id "
                    + "JOIN doctors d ON a.doctor_id = d.id "
                    + "WHERE a.hospital_id = ? "
                    + "AND a.appointment_date >= CURDATE() "
                    + "ORDER BY a.appointment_date ASC, a.appointment_time ASC";

            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setInt(1, hospitalId);

            System.out.println("📌 SQL Executing with hospitalId = " + hospitalId);

            ResultSet rs = ps.executeQuery();

            while (rs.next()) {
                Map<String, Object> row = new HashMap<>();
                row.put("appointment_id", rs.getInt("appointment_id"));
                row.put("patient_name", rs.getString("patient_name"));
                row.put("patient_contact", rs.getString("patient_contact"));
                row.put("patient_gender", rs.getString("patient_gender"));
                row.put("doctor_name", rs.getString("doctor_name"));
                row.put("specialization", rs.getString("specialization"));
                row.put("appointment_date", rs.getString("appointment_date"));
                row.put("appointment_time", rs.getString("appointment_time"));
                row.put("status", rs.getString("status"));

                appointments.add(row);
            }

            System.out.println("📌 Appointments Loaded: " + appointments.size());

            rs.close();
            ps.close();
            conn.close();
        } 
        catch (Exception e) {
            System.out.println("❌ ERROR:");
            e.printStackTrace();
            request.setAttribute("errorMsg", e.getMessage());
        }

        request.setAttribute("appointments", appointments);
        request.getRequestDispatcher("nurse_appointments.jsp").forward(request, response);
    }
}
