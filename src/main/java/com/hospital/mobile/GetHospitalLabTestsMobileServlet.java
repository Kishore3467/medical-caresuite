package com.hospital.mobile;

import java.io.IOException;
import java.io.PrintWriter;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import com.google.gson.Gson;
import com.google.gson.JsonArray;
import com.google.gson.JsonObject;

@WebServlet("/api/mobile/doctor/get-lab-tests")
public class GetHospitalLabTestsMobileServlet extends HttpServlet {

    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws IOException {
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        PrintWriter out = response.getWriter();
        
        try {
            String hospitalIdParam = request.getParameter("hospitalId");
            if (hospitalIdParam == null || hospitalIdParam.isEmpty()) {
                // Return empty array instead of error
                out.print("[]");
                return;
            }
            
            int hospitalId = Integer.parseInt(hospitalIdParam);
            
            Class.forName("com.mysql.cj.jdbc.Driver");
            Connection con = DriverManager.getConnection(
                    "jdbc:mysql://findmyflat-db-poc.mysql.database.azure.com:3306/mediconnect?useSSL=true",
                    "fmfadmin",
                    "@Azure#2025Db!");
            
            // Check if lab_tests table exists and has data for this hospital
            String checkSql = "SELECT COUNT(*) as count FROM lab_tests WHERE hospital_id = ? AND status = 'active'";
            PreparedStatement checkPs = con.prepareStatement(checkSql);
            checkPs.setInt(1, hospitalId);
            ResultSet checkRs = checkPs.executeQuery();
            
            int testCount = 0;
            if (checkRs.next()) {
                testCount = checkRs.getInt("count");
            }
            checkRs.close();
            checkPs.close();
            
            if (testCount == 0) {
                // No tests available, return empty array
                con.close();
                out.print("[]");
                return;
            }
            
            // Get lab tests available at this hospital
            String sql = "SELECT id, test_name, price, category, description " +
                        "FROM lab_tests " +
                        "WHERE hospital_id = ? AND status = 'active' " +
                        "ORDER BY category, test_name";
            
            PreparedStatement ps = con.prepareStatement(sql);
            ps.setInt(1, hospitalId);
            ResultSet rs = ps.executeQuery();
            
            JsonArray testsArray = new JsonArray();
            
            while (rs.next()) {
                JsonObject test = new JsonObject();
                test.addProperty("id", rs.getInt("id"));
                test.addProperty("testName", rs.getString("test_name"));
                test.addProperty("price", rs.getDouble("price"));
                test.addProperty("category", rs.getString("category") != null ? rs.getString("category") : "General");
                test.addProperty("description", rs.getString("description") != null ? rs.getString("description") : "");
                testsArray.add(test);
            }
            
            rs.close();
            ps.close();
            con.close();
            
            response.setStatus(HttpServletResponse.SC_OK);
            out.print(testsArray.toString());
            
        } catch (Exception e) {
            e.printStackTrace();
            // Return empty array on error instead of error object
            out.print("[]");
        }
    }
}