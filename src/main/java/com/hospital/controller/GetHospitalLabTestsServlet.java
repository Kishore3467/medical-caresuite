package com.hospital.controller;

import java.io.IOException;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import org.json.JSONArray;
import org.json.JSONObject;

@WebServlet("/GetHospitalLabTestsServlet")
public class GetHospitalLabTestsServlet extends HttpServlet {

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");

        JSONArray testsArray = new JSONArray();
        int hospitalId = Integer.parseInt(request.getParameter("hospitalId"));

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            Connection con = DriverManager.getConnection(
                "jdbc:mysql://findmyflat-db-poc.mysql.database.azure.com:3306/mediconnect" +
                "?useSSL=true&requireSSL=true&verifyServerCertificate=false&allowPublicKeyRetrieval=true",
                "fmfadmin",
                "@Azure#2025Db!"
            );

            String sql =
            	    "SELECT id, test_name, price " +
            	    "FROM lab_tests " +
            	    "WHERE hospital_id = ? AND status = 'active'";


            PreparedStatement ps = con.prepareStatement(sql);
            ps.setInt(1, hospitalId);
            ResultSet rs = ps.executeQuery();

            while (rs.next()) {
            	JSONObject obj = new JSONObject();
            	obj.put("id", rs.getInt("id"));
            	obj.put("testName", rs.getString("test_name")); // ✅ change
            	obj.put("price", rs.getDouble("price"));
            	testsArray.put(obj);

            }

            rs.close();
            ps.close();
            con.close();

        } catch (Exception e) {
            e.printStackTrace();
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
        }

        response.getWriter().print(testsArray.toString());
    }
}
