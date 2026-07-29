package com.hospital.controller;


import java.io.*;
import java.sql.*;
import javax.servlet.*;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import org.json.JSONArray;
import org.json.JSONObject;
import com.hospital.util.DBConnection;

@WebServlet("/GetPatientReportsServlet")
public class GetPatientReportsServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");

        JSONArray reports = new JSONArray();

        System.out.println("🟢 [DEBUG] GetPatientReportsServlet HIT");

        String appointmentIdStr = request.getParameter("appointmentId");
        System.out.println("🟢 appointmentId = " + appointmentIdStr);

        if (appointmentIdStr == null) {
            response.getWriter().write("[]");
            return;
        }

        int appointmentId = Integer.parseInt(appointmentIdStr);

        try (Connection con = DBConnection.getConnection()) {

            /* -------------------------------------------------
             * 1️⃣ OFFLINE UPLOADED REPORTS
             * ------------------------------------------------- */
            String offlineSql =
                "SELECT id, image_name, uploaded_at " +
                "FROM prescription_images WHERE appointment_id = ?";

            try (PreparedStatement ps = con.prepareStatement(offlineSql)) {
                ps.setInt(1, appointmentId);
                ResultSet rs = ps.executeQuery();

                while (rs.next()) {
                    int reportId = rs.getInt("id");
                    String fileName = rs.getString("image_name");

                    JSONObject obj = new JSONObject();
                    obj.put("id", reportId);
                    obj.put("imageName", fileName);
                    obj.put("uploadDate", rs.getTimestamp("uploaded_at").toString());
                    obj.put("source", "OFFLINE");

                    reports.put(obj);

                    // 🔍 DEBUG
                    System.out.println(
                        "📄 [OFFLINE REPORT] appointmentId=" + appointmentId +
                        ", reportId=" + reportId +
                        ", file=" + fileName
                    );
                }
            }

            /* -------------------------------------------------
             * 2️⃣ ATTACHED LAB REPORTS (CareSuite)
             * ------------------------------------------------- */
            String labSql =
                "SELECT lri.id, lri.image_name, lri.uploaded_at " +
                "FROM appointment_lab_reports alr " +
                "JOIN lab_report_images lri ON alr.lab_report_id = lri.id " +
                "WHERE alr.appointment_id = ?";

            try (PreparedStatement ps = con.prepareStatement(labSql)) {
                ps.setInt(1, appointmentId);
                ResultSet rs = ps.executeQuery();

                while (rs.next()) {
                    int reportId = rs.getInt("id");
                    String fileName = rs.getString("image_name");

                    JSONObject obj = new JSONObject();
                    obj.put("id", reportId);
                    obj.put("imageName", fileName);
                    obj.put("uploadDate", rs.getTimestamp("uploaded_at").toString());
                    obj.put("source", "LAB");

                    reports.put(obj);

                    // 🔍 DEBUG
                    System.out.println(
                        "🧪 [LAB REPORT] appointmentId=" + appointmentId +
                        ", reportId=" + reportId +
                        ", file=" + fileName
                    );
                }
            }

            // 🔍 FINAL JSON DEBUG
            System.out.println("🟢 FINAL JSON RESPONSE => " + reports.toString());

        } catch (Exception e) {
            e.printStackTrace();
        }

        response.getWriter().write(reports.toString());
    }
}
