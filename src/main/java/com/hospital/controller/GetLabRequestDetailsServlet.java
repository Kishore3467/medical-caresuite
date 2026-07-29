package com.hospital.controller;

import java.io.IOException;
import java.io.PrintWriter;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import com.google.gson.Gson;
import com.google.gson.GsonBuilder;
import com.hospital.util.DBConnection;

@WebServlet("/GetLabRequestDetailsServlet")
public class GetLabRequestDetailsServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private Gson gson = new GsonBuilder().setDateFormat("yyyy-MM-dd HH:mm:ss").create();

    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        PrintWriter out = response.getWriter();
        
        Map<String, Object> result = new HashMap<>();
        
        try {
            String idParam = request.getParameter("id");
            String hospitalIdParam = request.getParameter("hospital_id");
            
            if (idParam == null || idParam.trim().isEmpty()) {
                result.put("success", false);
                result.put("message", "Request ID is required");
                out.print(gson.toJson(result));
                return;
            }
            
            int requestId = Integer.parseInt(idParam);
            
            Connection conn = null;
            PreparedStatement pstmt = null;
            ResultSet rs = null;
            
            try {
                conn = DBConnection.getConnection();
                
                // Fetch main request details with patient and lab info
                String query = "SELECT lr.id, lr.request_id, lr.patient_id, lr.lab_id, " +
                              "lr.status, lr.priority, lr.requested_date, " +
                              "lr.instructions, lr.created_by, " +
                              "p.name as patient_name, " +
                              "l.name as lab_name " +
                              "FROM lab_requests lr " +
                              "LEFT JOIN patients p ON lr.patient_id = p.id " +
                              "LEFT JOIN laboratories l ON lr.lab_id = l.id " +
                              "WHERE lr.id = ?";
                
                pstmt = conn.prepareStatement(query);
                pstmt.setInt(1, requestId);
                rs = pstmt.executeQuery();
                
                if (rs.next()) {
                    Map<String, Object> details = new HashMap<>();
                    details.put("id", rs.getInt("id"));
                    details.put("request_id", rs.getString("request_id"));
                    details.put("patient_id", rs.getInt("patient_id"));
                    details.put("patient_name", rs.getString("patient_name") != null ? 
                               rs.getString("patient_name") : "Walk-in Patient");
                    details.put("lab_id", rs.getInt("lab_id"));
                    details.put("lab_name", rs.getString("lab_name") != null ? 
                               rs.getString("lab_name") : "Laboratory");
                    details.put("status", rs.getString("status"));
                    details.put("priority", rs.getString("priority"));
                    
                    // Format date
                    SimpleDateFormat sdf = new SimpleDateFormat("MMM dd, yyyy HH:mm");
                    if (rs.getTimestamp("requested_date") != null) {
                        details.put("requested_date", sdf.format(rs.getTimestamp("requested_date")));
                    } else {
                        details.put("requested_date", "");
                    }
                    
                    details.put("instructions", rs.getString("instructions") != null ? 
                               rs.getString("instructions") : "");
                    
                    // Get requested by name from lab_staff or users
                    int createdBy = rs.getInt("created_by");
                    String requestedByName = getRequesterName(conn, createdBy);
                    details.put("requested_by", requestedByName);
                    
                    // Fetch tests for this request from lab_request_items
                    List<Map<String, Object>> tests = new ArrayList<>();
                    String testsQuery = "SELECT lri.id, lt.test_name, lt.price, " +
                                       "lri.status as test_status, lri.result_value, lri.remarks " +
                                       "FROM lab_request_items lri " +
                                       "JOIN lab_tests lt ON lri.test_id = lt.id " +
                                       "WHERE lri.lab_request_id = ?";
                    
                    PreparedStatement pstmt2 = conn.prepareStatement(testsQuery);
                    pstmt2.setInt(1, requestId);
                    ResultSet rs2 = pstmt2.executeQuery();
                    
                    double totalAmount = 0;
                    while (rs2.next()) {
                        Map<String, Object> test = new HashMap<>();
                        test.put("id", rs2.getInt("id"));
                        test.put("test_name", rs2.getString("test_name"));
                        test.put("price", rs2.getDouble("price"));
                        test.put("status", rs2.getString("test_status"));
                        test.put("result_value", rs2.getString("result_value"));
                        test.put("remarks", rs2.getString("remarks"));
                        tests.add(test);
                        totalAmount += rs2.getDouble("price");
                    }
                    rs2.close();
                    pstmt2.close();
                    
                    details.put("tests", tests);
                    details.put("total_amount", totalAmount);
                    
                    // Create timeline from request dates and test statuses
                    List<Map<String, Object>> timeline = new ArrayList<>();
                    
                    // Add request creation event
                    Map<String, Object> createdEvent = new HashMap<>();
                    createdEvent.put("status", "requested");
                    createdEvent.put("remarks", "Lab request created");
                    if (rs.getTimestamp("requested_date") != null) {
                        createdEvent.put("date", sdf.format(rs.getTimestamp("requested_date")));
                    } else {
                        createdEvent.put("date", "");
                    }
                    timeline.add(createdEvent);
                    
                    // Add sample collected event if any test has status beyond pending
                    boolean hasSampleCollected = false;
                    boolean hasProcessing = false;
                    boolean hasCompleted = false;
                    
                    for (Map<String, Object> test : tests) {
                        String testStatus = (String) test.get("status");
                        if ("processing".equals(testStatus)) {
                            hasProcessing = true;
                        } else if ("completed".equals(testStatus)) {
                            hasCompleted = true;
                        }
                    }
                    
                    // Check if any test is processing or completed to infer sample collected
                    if (hasProcessing || hasCompleted) {
                        Map<String, Object> collectedEvent = new HashMap<>();
                        collectedEvent.put("status", "sample_collected");
                        collectedEvent.put("remarks", "Sample collected and sent for processing");
                        collectedEvent.put("date", getLatestTestUpdateDate(conn, requestId, sdf));
                        timeline.add(collectedEvent);
                        hasSampleCollected = true;
                    }
                    
                    // Add processing event
                    if (hasProcessing) {
                        Map<String, Object> processingEvent = new HashMap<>();
                        processingEvent.put("status", "processing");
                        processingEvent.put("remarks", "Tests are being processed");
                        processingEvent.put("date", getLatestTestUpdateDate(conn, requestId, sdf));
                        timeline.add(processingEvent);
                    }
                    
                    // Add completed event if all tests are completed
                    if (hasCompleted && allTestsCompleted(conn, requestId)) {
                        Map<String, Object> completedEvent = new HashMap<>();
                        completedEvent.put("status", "completed");
                        completedEvent.put("remarks", "All tests completed");
                        completedEvent.put("date", getLatestTestCompletionDate(conn, requestId, sdf));
                        timeline.add(completedEvent);
                    }
                    
                    // If status is completed but we don't have timeline entry, add it
                    if ("completed".equals(rs.getString("status")) && !hasCompleted) {
                        Map<String, Object> completedEvent = new HashMap<>();
                        completedEvent.put("status", "completed");
                        completedEvent.put("remarks", "Request marked as completed");
                        completedEvent.put("date", sdf.format(rs.getTimestamp("requested_date")));
                        timeline.add(completedEvent);
                    }
                    
                    details.put("timeline", timeline);
                    
                    result.put("success", true);
                    result.put("details", details);
                    
                } else {
                    result.put("success", false);
                    result.put("message", "Request not found");
                }
                
            } catch (SQLException e) {
                e.printStackTrace();
                result.put("success", false);
                result.put("message", "Database error: " + e.getMessage());
            } finally {
                try { if (rs != null) rs.close(); } catch (Exception e) {}
                try { if (pstmt != null) pstmt.close(); } catch (Exception e) {}
                try { if (conn != null) conn.close(); } catch (Exception e) {}
            }
            
        } catch (NumberFormatException e) {
            result.put("success", false);
            result.put("message", "Invalid request ID format");
        } catch (Exception e) {
            e.printStackTrace();
            result.put("success", false);
            result.put("message", "Server error: " + e.getMessage());
        }
        
        out.print(gson.toJson(result));
        out.flush();
    }
    
    private String getRequesterName(Connection conn, int userId) {
        String name = "System";
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        
        try {
            // Try to get from lab_staff first
            String query = "SELECT name FROM lab_staff WHERE user_id = ?";
            pstmt = conn.prepareStatement(query);
            pstmt.setInt(1, userId);
            rs = pstmt.executeQuery();
            
            if (rs.next()) {
                name = rs.getString("name");
            } else {
                // Try from doctors table
                rs.close();
                pstmt.close();
                query = "SELECT name FROM doctors WHERE user_id = ?";
                pstmt = conn.prepareStatement(query);
                pstmt.setInt(1, userId);
                rs = pstmt.executeQuery();
                
                if (rs.next()) {
                    name = rs.getString("name");
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            try { if (rs != null) rs.close(); } catch (Exception e) {}
            try { if (pstmt != null) pstmt.close(); } catch (Exception e) {}
        }
        
        return name;
    }
    
    private String getLatestTestUpdateDate(Connection conn, int requestId, SimpleDateFormat sdf) {
        String latestDate = "";
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        
        try {
            String query = "SELECT MAX(updated_at) as latest_date FROM lab_request_items " +
                          "WHERE lab_request_id = ?";
            pstmt = conn.prepareStatement(query);
            pstmt.setInt(1, requestId);
            rs = pstmt.executeQuery();
            
            if (rs.next() && rs.getTimestamp("latest_date") != null) {
                latestDate = sdf.format(rs.getTimestamp("latest_date"));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            try { if (rs != null) rs.close(); } catch (Exception e) {}
            try { if (pstmt != null) pstmt.close(); } catch (Exception e) {}
        }
        
        return latestDate;
    }
    
    private String getLatestTestCompletionDate(Connection conn, int requestId, SimpleDateFormat sdf) {
        String latestDate = "";
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        
        try {
            String query = "SELECT MAX(updated_at) as latest_date FROM lab_request_items " +
                          "WHERE lab_request_id = ? AND status = 'completed'";
            pstmt = conn.prepareStatement(query);
            pstmt.setInt(1, requestId);
            rs = pstmt.executeQuery();
            
            if (rs.next() && rs.getTimestamp("latest_date") != null) {
                latestDate = sdf.format(rs.getTimestamp("latest_date"));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            try { if (rs != null) rs.close(); } catch (Exception e) {}
            try { if (pstmt != null) pstmt.close(); } catch (Exception e) {}
        }
        
        return latestDate;
    }
    
    private boolean allTestsCompleted(Connection conn, int requestId) {
        boolean allCompleted = true;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        
        try {
            String query = "SELECT COUNT(*) as pending_count FROM lab_request_items " +
                          "WHERE lab_request_id = ? AND status IN ('pending', 'processing')";
            pstmt = conn.prepareStatement(query);
            pstmt.setInt(1, requestId);
            rs = pstmt.executeQuery();
            
            if (rs.next() && rs.getInt("pending_count") > 0) {
                allCompleted = false;
            }
        } catch (SQLException e) {
            e.printStackTrace();
            allCompleted = false;
        } finally {
            try { if (rs != null) rs.close(); } catch (Exception e) {}
            try { if (pstmt != null) pstmt.close(); } catch (Exception e) {}
        }
        
        return allCompleted;
    }
}