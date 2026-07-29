package com.hospital.controller;

import java.io.*;
import java.sql.*;
import javax.servlet.*;
import javax.servlet.http.*;
import javax.servlet.annotation.*;
import org.json.JSONArray;
import org.json.JSONObject;

@WebServlet("/GetDoctorsServlet")
public class GetDoctorsServlet extends HttpServlet {
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws IOException {
        response.setContentType("application/json");
        PrintWriter out = response.getWriter();
        JSONArray doctors = new JSONArray();

        try {
            int hospitalId = Integer.parseInt(request.getParameter("hospital_id"));
            Class.forName("com.mysql.cj.jdbc.Driver");
            Connection con = DriverManager.getConnection(
            	    "jdbc:mysql://findmyflat-db-poc.mysql.database.azure.com:3306/mediconnect" +
            	    "?useSSL=true&requireSSL=true&verifyServerCertificate=false&allowPublicKeyRetrieval=true",
            	    "fmfadmin",
            	    "@Azure#2025Db!"
            	);
            PreparedStatement ps = con.prepareStatement("SELECT id, name FROM doctors WHERE hospital_id=?");
            ps.setInt(1, hospitalId);
            ResultSet rs = ps.executeQuery();

            while(rs.next()) {
                JSONObject doc = new JSONObject();
                doc.put("id", rs.getInt("id"));
                doc.put("name", rs.getString("name"));
                doctors.put(doc);
            }
            con.close();
        } catch(Exception e) {
            e.printStackTrace();
        }
        out.print(doctors.toString());
    }
}
