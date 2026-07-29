package com.hospital.controller;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.text.SimpleDateFormat;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import com.hospital.util.DBConnection;
import org.json.JSONArray;
import org.json.JSONObject;

@WebServlet("/ViewLabRequestDetailsServlet")
public class ViewLabRequestDetailsServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");

        JSONObject json = new JSONObject();
        HttpSession session = request.getSession(false);

        if (session == null ||
            session.getAttribute("hospital_id") == null ||
            session.getAttribute("lab_id") == null) {

            json.put("success", false);
            json.put("message", "Session expired");
            response.getWriter().write(json.toString());
            return;
        }

        int hospitalId = (Integer) session.getAttribute("hospital_id");
        int labId = (Integer) session.getAttribute("lab_id");

        String requestCode = request.getParameter("id"); // LAB-XXXX

        if (requestCode == null || requestCode.trim().isEmpty()) {
            json.put("success", false);
            json.put("message", "Invalid request id");
            response.getWriter().write(json.toString());
            return;
        }

        try (Connection con = DBConnection.getConnection()) {

            SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss");

            /* ---------- Request header ---------- */
            PreparedStatement ps = con.prepareStatement(
                "SELECT lr.id, lr.request_id, lr.status, lr.priority, " +
                "lr.instructions, lr.requested_date, " +
                "COALESCE(p.name, 'Walk-in Patient') AS patient_name " +
                "FROM lab_requests lr " +
                "LEFT JOIN patients p ON lr.patient_id = p.id " +
                "WHERE lr.request_id = ? AND lr.hospital_id = ? AND lr.lab_id = ?"
            );
            ps.setString(1, requestCode);
            ps.setInt(2, hospitalId);
            ps.setInt(3, labId);

            ResultSet rs = ps.executeQuery();

            if (!rs.next()) {
                json.put("success", false);
                json.put("message", "Lab request not found");
                response.getWriter().write(json.toString());
                return;
            }

            int labRequestId = rs.getInt("id");

            JSONObject requestObj = new JSONObject();
            requestObj.put("request_id", rs.getString("request_id"));
            requestObj.put("patient_name", rs.getString("patient_name"));
            requestObj.put("status", rs.getString("status"));
            requestObj.put("priority", rs.getString("priority"));
            requestObj.put(
                "requested_date",
                rs.getTimestamp("requested_date") != null
                    ? sdf.format(rs.getTimestamp("requested_date"))
                    : ""
            );

            rs.close();
            ps.close();

            /* ---------- Tests ---------- */
            ps = con.prepareStatement(
                "SELECT lt.test_name, lri.status, lri.result_value, " +
                "lri.remarks, lt.price " +
                "FROM lab_request_items lri " +
                "JOIN lab_tests lt ON lri.test_id = lt.id " +
                "WHERE lri.lab_request_id = ? " +
                "ORDER BY lt.test_name"
            );
            ps.setInt(1, labRequestId);
            rs = ps.executeQuery();

            JSONArray tests = new JSONArray();
            while (rs.next()) {
                JSONObject t = new JSONObject();
                t.put("test_name", rs.getString("test_name"));
                t.put("status", rs.getString("status"));
                t.put("result_value", rs.getString("result_value"));
                t.put("remarks", rs.getString("remarks"));
                t.put("price", rs.getDouble("price"));
                tests.put(t);
            }

            rs.close();
            ps.close();

            /* ---------- Images ---------- */
            ps = con.prepareStatement(
                "SELECT id, image_name, uploaded_at " +
                "FROM lab_report_images " +
                "WHERE lab_request_id = ? " +
                "ORDER BY uploaded_at DESC"
            );
            ps.setInt(1, labRequestId);
            rs = ps.executeQuery();

            JSONArray images = new JSONArray();
            while (rs.next()) {
                JSONObject img = new JSONObject();
                img.put("id", rs.getInt("id"));
                img.put("image_name", rs.getString("image_name"));
                img.put(
                    "uploaded_at",
                    rs.getTimestamp("uploaded_at") != null
                        ? sdf.format(rs.getTimestamp("uploaded_at"))
                        : ""
                );
                images.put(img);
            }

            json.put("success", true);
            json.put("request", requestObj);
            json.put("tests", tests);
            json.put("images", images);

        } catch (Exception e) {
            e.printStackTrace();
            json.put("success", false);
            json.put("message", "Server error");
        }

        response.getWriter().write(json.toString());
    }
}
