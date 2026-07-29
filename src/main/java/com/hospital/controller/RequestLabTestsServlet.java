package com.hospital.controller;

import java.io.IOException;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.time.LocalDate;
import java.time.format.DateTimeFormatter;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

@WebServlet("/RequestLabTestsServlet")
public class RequestLabTestsServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        response.setContentType("text/plain");

        String[] tests = request.getParameterValues("tests[]");

        if (tests == null || tests.length == 0) {
            response.getWriter().print("no_tests");
            return;
        }

        int hospitalId = Integer.parseInt(request.getParameter("hospital_id"));
        int patientId  = Integer.parseInt(request.getParameter("patient_id"));
        int doctorId   = Integer.parseInt(request.getParameter("doctor_id"));

        Connection con = null;
        PreparedStatement ps = null;

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            con = DriverManager.getConnection(
                "jdbc:mysql://findmyflat-db-poc.mysql.database.azure.com:3306/mediconnect" +
                "?useSSL=true&requireSSL=true&verifyServerCertificate=false&allowPublicKeyRetrieval=true",
                "fmfadmin",
                "@Azure#2025Db!"
            );

            String sql =
                "INSERT INTO lab_requests " +
                "(request_id, hospital_id, lab_id, patient_id, status, priority, created_by) " +
                "VALUES (?, ?, ?, ?, 'requested', 'normal', ?)";

            ps = con.prepareStatement(sql);

            // Date part for business request id
            String datePart = LocalDate.now()
                    .format(DateTimeFormatter.BASIC_ISO_DATE);

            for (String testId : tests) {

                // Example: LAB-20260121-123456789
                String requestId = "LAB-" + datePart + "-" + System.nanoTime();

                ps.setString(1, requestId);
                ps.setInt(2, hospitalId);
                ps.setInt(3, Integer.parseInt(testId));
                ps.setInt(4, patientId);
                ps.setInt(5, doctorId);

                ps.addBatch();
            }

            ps.executeBatch();

            response.getWriter().print("success");

        } catch (Exception e) {
            e.printStackTrace();
            response.getWriter().print("error");
        } finally {
            try { if (ps != null) ps.close(); } catch (Exception ignored) {}
            try { if (con != null) con.close(); } catch (Exception ignored) {}
        }
    }
}
