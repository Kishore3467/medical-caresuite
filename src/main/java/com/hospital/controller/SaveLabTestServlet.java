package com.hospital.controller;

import java.io.IOException;
import java.io.PrintWriter;
import java.sql.Connection;
import java.sql.PreparedStatement;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import com.hospital.util.DBConnection;
import org.json.JSONObject;

@WebServlet("/SaveLabTestServlet")
public class SaveLabTestServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        if (session == null ||
            session.getAttribute("hospital_id") == null ||
            session.getAttribute("lab_id") == null) {

            response.sendRedirect("login.jsp");
            return;
        }

        int hospitalId = (Integer) session.getAttribute("hospital_id");
        int labId = (Integer) session.getAttribute("lab_id");

        String testId = request.getParameter("testId");
        String testName = request.getParameter("testName");
        String category = request.getParameter("category");
        String priceStr = request.getParameter("price");
        String unit = request.getParameter("unit");
        String normalRange = request.getParameter("normalRange");
        String description = request.getParameter("description");
        String sampleType = request.getParameter("sampleType");
        String turnaroundTime = request.getParameter("turnaroundTime");
        String status = request.getParameter("status");

        if (priceStr == null || priceStr.trim().isEmpty()) {
            response.sendRedirect("lab_testlist.jsp?msg=price_required");
            return;
        }

        double price = Double.parseDouble(priceStr);

        try (Connection con = DBConnection.getConnection()) {

            if (testId == null || testId.isEmpty()) {

                String sql = "INSERT INTO lab_tests " +
                        "(hospital_id, lab_id, test_name, category, price, unit, normal_range, description, sample_type, turnaround_time, status) " +
                        "VALUES (?,?,?,?,?,?,?,?,?,?,?)";

                try (PreparedStatement ps = con.prepareStatement(sql)) {
                    ps.setInt(1, hospitalId);
                    ps.setInt(2, labId);
                    ps.setString(3, testName);
                    ps.setString(4, category);
                    ps.setDouble(5, price);
                    ps.setString(6, unit);
                    ps.setString(7, normalRange);
                    ps.setString(8, description);
                    ps.setString(9, sampleType);
                    ps.setString(10, turnaroundTime);
                    ps.setString(11, status);
                    ps.executeUpdate();
                }

            } else {

                String sql = "UPDATE lab_tests SET test_name=?, category=?, price=?, unit=?, normal_range=?, description=?, sample_type=?, turnaround_time=?, status=? " +
                        "WHERE id=? AND hospital_id=? AND lab_id=?";

                try (PreparedStatement ps = con.prepareStatement(sql)) {
                    ps.setString(1, testName);
                    ps.setString(2, category);
                    ps.setDouble(3, price);
                    ps.setString(4, unit);
                    ps.setString(5, normalRange);
                    ps.setString(6, description);
                    ps.setString(7, sampleType);
                    ps.setString(8, turnaroundTime);
                    ps.setString(9, status);
                    ps.setInt(10, Integer.parseInt(testId));
                    ps.setInt(11, hospitalId);
                    ps.setInt(12, labId);
                    ps.executeUpdate();
                }
            }

            response.sendRedirect("lab_testlist.jsp?msg=success");

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("lab_testlist.jsp?msg=error");
        }
    }
}
