package com.hospital.mobile;

import java.io.*;
import java.sql.*;
import java.util.*;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import com.google.gson.Gson;

@WebServlet("/api/mobile/patient/lab-reports")
public class MobileLabReportsServlet extends HttpServlet {
    
    private static final long serialVersionUID = 1L;
    private static final String DB_URL = "jdbc:mysql://findmyflat-db-poc.mysql.database.azure.com:3306/mediconnect?useSSL=true&requireSSL=true&verifyServerCertificate=false&allowPublicKeyRetrieval=true";
    private static final String DB_USER = "fmfadmin";
    private static final String DB_PASSWORD = "@Azure#2025Db!";
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        
        String patientIdParam = request.getParameter("patientId");
        String dateFrom = request.getParameter("dateFrom");
        String dateTo = request.getParameter("dateTo");
        String statusFilter = request.getParameter("status");
        
        if (patientIdParam == null || patientIdParam.trim().isEmpty()) {
            sendErrorResponse(response, "Patient ID is required");
            return;
        }
        
        int patientId = Integer.parseInt(patientIdParam);
        
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            conn = DriverManager.getConnection(DB_URL, DB_USER, DB_PASSWORD);
            
            // Build query for lab requests using patient_id from patients table
            StringBuilder query = new StringBuilder(
                "SELECT lr.*, h.name as hospital_name, lab.name as lab_name, " +
                "d.name as doctor_name, " +
                "(SELECT COUNT(*) FROM lab_request_items lri WHERE lri.lab_request_id = lr.id) as total_tests, " +
                "(SELECT COUNT(*) FROM lab_request_items lri WHERE lri.lab_request_id = lr.id AND lri.status = 'completed') as completed_tests " +
                "FROM lab_requests lr " +
                "JOIN hospitals h ON lr.hospital_id = h.id " +
                "JOIN laboratories lab ON lr.lab_id = lab.id " +
                "LEFT JOIN doctors d ON lr.created_by = d.id " +
                "WHERE lr.patient_id = ? "
            );
            
            List<Object> params = new ArrayList<>();
            params.add(patientId);
            
            if (dateFrom != null && !dateFrom.isEmpty()) {
                query.append(" AND DATE(lr.requested_date) >= ?");
                params.add(dateFrom);
            }
            
            if (dateTo != null && !dateTo.isEmpty()) {
                query.append(" AND DATE(lr.requested_date) <= ?");
                params.add(dateTo);
            }
            
            if (statusFilter != null && !statusFilter.isEmpty()) {
                query.append(" AND lr.status = ?");
                params.add(statusFilter);
            }
            
            query.append(" ORDER BY lr.requested_date DESC");
            
            ps = conn.prepareStatement(query.toString());
            for (int i = 0; i < params.size(); i++) {
                ps.setObject(i + 1, params.get(i));
            }
            
            rs = ps.executeQuery();
            
            List<Map<String, Object>> reports = new ArrayList<>();
            int totalRequests = 0;
            int completedTests = 0;
            int pendingTests = 0;
            int urgentTests = 0;
            
            while (rs.next()) {
                totalRequests++;
                
                int completedCount = rs.getInt("completed_tests");
                int totalCount = rs.getInt("total_tests");
                
                completedTests += completedCount;
                pendingTests += (totalCount - completedCount);
                
                String priority = rs.getString("priority");
                if ("urgent".equals(priority) || "stat".equals(priority)) {
                    urgentTests++;
                }
                
                Map<String, Object> report = new HashMap<>();
                report.put("id", rs.getInt("id"));
                report.put("request_id", rs.getString("request_id"));
                report.put("status", rs.getString("status"));
                report.put("priority", priority);
                report.put("requested_date", rs.getTimestamp("requested_date").toString());
                report.put("hospital_name", rs.getString("hospital_name"));
                report.put("lab_name", rs.getString("lab_name"));
                report.put("doctor_name", rs.getString("doctor_name"));
                report.put("instructions", rs.getString("instructions"));
                report.put("total_tests", totalCount);
                report.put("completed_tests", completedCount);
                
                // Get tests for this request
                List<Map<String, Object>> tests = new ArrayList<>();
                PreparedStatement psTests = conn.prepareStatement(
                    "SELECT lri.*, lt.test_name, lt.category, lt.unit, lt.normal_range, lt.sample_type " +
                    "FROM lab_request_items lri " +
                    "JOIN lab_tests lt ON lri.test_id = lt.id " +
                    "WHERE lri.lab_request_id = ? " +
                    "ORDER BY lt.test_name"
                );
                psTests.setInt(1, rs.getInt("id"));
                ResultSet rsTests = psTests.executeQuery();
                
                while (rsTests.next()) {
                    Map<String, Object> test = new HashMap<>();
                    test.put("id", rsTests.getInt("id"));
                    test.put("test_name", rsTests.getString("test_name"));
                    test.put("category", rsTests.getString("category"));
                    test.put("unit", rsTests.getString("unit"));
                    test.put("normal_range", rsTests.getString("normal_range"));
                    test.put("sample_type", rsTests.getString("sample_type"));
                    test.put("result_value", rsTests.getString("result_value"));
                    test.put("status", rsTests.getString("status"));
                    test.put("remarks", rsTests.getString("remarks"));
                    tests.add(test);
                }
                rsTests.close();
                psTests.close();
                
                report.put("tests", tests);
                
                // Get images for this request
                List<Map<String, Object>> images = new ArrayList<>();
                PreparedStatement psImages = conn.prepareStatement(
                    "SELECT id, image_name, uploaded_at FROM lab_report_images WHERE lab_request_id = ? ORDER BY uploaded_at DESC"
                );
                psImages.setInt(1, rs.getInt("id"));
                ResultSet rsImages = psImages.executeQuery();
                
                while (rsImages.next()) {
                    Map<String, Object> image = new HashMap<>();
                    image.put("id", rsImages.getInt("id"));
                    image.put("image_name", rsImages.getString("image_name"));
                    image.put("uploaded_at", rsImages.getTimestamp("uploaded_at").toString());
                    images.add(image);
                }
                rsImages.close();
                psImages.close();
                
                report.put("images", images);
                reports.add(report);
            }
            
            // Prepare response
            Map<String, Object> responseMap = new HashMap<>();
            responseMap.put("success", true);
            responseMap.put("reports", reports);
            
            Map<String, Object> stats = new HashMap<>();
            stats.put("totalRequests", totalRequests);
            stats.put("completedTests", completedTests);
            stats.put("pendingTests", pendingTests);
            stats.put("urgentTests", urgentTests);
            responseMap.put("stats", stats);
            
            Gson gson = new Gson();
            String jsonResponse = gson.toJson(responseMap);
            response.getWriter().write(jsonResponse);
            
        } catch (Exception e) {
            e.printStackTrace();
            sendErrorResponse(response, "Error loading lab reports: " + e.getMessage());
        } finally {
            try { if (rs != null) rs.close(); } catch (Exception e) {}
            try { if (ps != null) ps.close(); } catch (Exception e) {}
            try { if (conn != null) conn.close(); } catch (Exception e) {}
        }
    }
    
    private void sendErrorResponse(HttpServletResponse response, String message) throws IOException {
        response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
        Map<String, Object> errorMap = new HashMap<>();
        errorMap.put("success", false);
        errorMap.put("message", message);
        Gson gson = new Gson();
        response.getWriter().write(gson.toJson(errorMap));
    }
}