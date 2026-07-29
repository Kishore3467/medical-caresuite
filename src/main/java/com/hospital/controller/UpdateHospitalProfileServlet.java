package com.hospital.controller;

import com.hospital.util.DBConnection;
import javax.servlet.*;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.*;
import java.sql.*;

@WebServlet("/UpdateHospitalProfileServlet")
@MultipartConfig
public class UpdateHospitalProfileServlet extends HttpServlet {

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("hospital_id") == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        int hospitalId = (int) session.getAttribute("hospital_id");

        // Get form parameters (NOW THEY WILL WORK)
        String name = request.getParameter("name");
        String odsCode = request.getParameter("ods_code");
        String location = request.getParameter("location");
        String specialization = request.getParameter("specialization");
        String orgType = request.getParameter("organisation_type");
        String phone = request.getParameter("phone");
        String email = request.getParameter("official_email");
        String description = request.getParameter("description");

        System.out.println("===== UpdateHospitalProfileServlet DEBUG =====");
        System.out.println("name              : " + name);
        System.out.println("ods_code          : " + odsCode);
        System.out.println("location          : " + location);
        System.out.println("specialization    : " + specialization);
        System.out.println("organisation_type : " + orgType);
        System.out.println("phone             : " + phone);
        System.out.println("official_email    : " + email);
        System.out.println("description       : " + description);
        System.out.println("============================================");

        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(
                 "UPDATE hospitals SET " +
                 "name = ?, ods_code = ?, location = ?, specialization = ?, " +
                 "organisation_type = ?, phone = ?, official_email = ?, description = ? " +
                 "WHERE id = ?"
             )) {

            ps.setString(1, name);
            ps.setString(2, odsCode);
            ps.setString(3, location);
            ps.setString(4, specialization);
            ps.setString(5, orgType);
            ps.setString(6, phone);
            ps.setString(7, email);
            ps.setString(8, description);
            ps.setInt(9, hospitalId);

            int rows = ps.executeUpdate();

            PrintWriter out = response.getWriter();
            if (rows > 0) {
                session.setAttribute("hospitalName", name);
                out.print("{\"success\":true}");
            } else {
                out.print("{\"success\":false,\"message\":\"No rows updated\"}");
            }

        } catch (Exception e) {
            e.printStackTrace();
            response.getWriter()
                    .print("{\"success\":false,\"message\":\"" + e.getMessage() + "\"}");
        }
    }
}
