<%-- apply_leave.jsp --%>
<%@ page import="java.sql.*, java.util.*, java.text.SimpleDateFormat" %>
<%@ page contentType="application/json;charset=UTF-8" language="java" %>

<%
    // Set response content type to JSON
    response.setContentType("application/json");
    response.setCharacterEncoding("UTF-8");
    
    // Get parameters from request
    String doctorIdStr = request.getParameter("doctor_id");
    String leaveDate = request.getParameter("leave_date");
    String leaveType = request.getParameter("leave_type");
    String reason = request.getParameter("reason");
    String startTime = request.getParameter("start_time");
    String endTime = request.getParameter("end_time");
    
    // Validate required parameters
    boolean isValid = true;
    String errorMessage = "";
    
    if (doctorIdStr == null || doctorIdStr.isEmpty()) {
        isValid = false;
        errorMessage = "Doctor ID is required";
    } else if (leaveDate == null || leaveDate.isEmpty()) {
        isValid = false;
        errorMessage = "Leave date is required";
    } else if (leaveType == null || leaveType.isEmpty()) {
        isValid = false;
        errorMessage = "Leave type is required";
    } else if (reason == null || reason.isEmpty()) {
        isValid = false;
        errorMessage = "Reason is required";
    }
    
    // Validate date is not in the past
    if (isValid) {
        try {
            SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd");
            java.util.Date selectedDate = sdf.parse(leaveDate);
            java.util.Date today = new java.util.Date();
            
            // Remove time part for comparison
            today = sdf.parse(sdf.format(today));
            
            if (selectedDate.before(today)) {
                isValid = false;
                errorMessage = "Cannot apply leave for past dates";
            }
            
            // Check if date is at least 3 days in advance for non-emergency leaves
            Calendar cal = Calendar.getInstance();
            cal.setTime(today);
            cal.add(Calendar.DAY_OF_MONTH, 3);
            java.util.Date minDate = cal.getTime();
            
            if (!reason.toLowerCase().contains("emergency") && 
                !reason.toLowerCase().contains("urgent") &&
                selectedDate.before(minDate)) {
                isValid = false;
                errorMessage = "Non-emergency leaves must be applied at least 3 days in advance";
            }
        } catch (Exception e) {
            isValid = false;
            errorMessage = "Invalid date format";
        }
    }
    
    // For custom hours, validate time fields
    if (isValid && "custom".equals(leaveType)) {
        if (startTime == null || startTime.isEmpty() || endTime == null || endTime.isEmpty()) {
            isValid = false;
            errorMessage = "Start time and end time are required for custom hours";
        } else if (startTime.compareTo(endTime) >= 0) {
            isValid = false;
            errorMessage = "Start time must be before end time";
        }
    }
    
    // For half day, set default times if not provided
    if (isValid && leaveType.startsWith("half_day")) {
        if (startTime == null || startTime.isEmpty() || endTime == null || endTime.isEmpty()) {
            if ("half_day_morning".equals(leaveType)) {
                startTime = "09:00";
                endTime = "13:00";
            } else if ("half_day_afternoon".equals(leaveType)) {
                startTime = "13:00";
                endTime = "17:00";
            }
        }
    }
    
    // For full day, set null times
    if (isValid && "full_day".equals(leaveType)) {
        startTime = null;
        endTime = null;
    }
    
    // Database connection parameters
    String url = "jdbc:mysql://findmyflat-db-poc.mysql.database.azure.com:3306/mediconnect" +
                "?useSSL=true&requireSSL=true&verifyServerCertificate=false&allowPublicKeyRetrieval=true";
    String username = "fmfadmin";
    String password = "@Azure#2025Db!";
    
    Connection conn = null;
    PreparedStatement pstmt = null;
    ResultSet rs = null;
    
    JSONObject jsonResponse = new JSONObject();
    
    if (!isValid) {
        jsonResponse.put("success", false);
        jsonResponse.put("message", errorMessage);
        out.print(jsonResponse.toString());
        return;
    }
    
    try {
        int doctorId = Integer.parseInt(doctorIdStr);
        
        // Load MySQL driver
        Class.forName("com.mysql.cj.jdbc.Driver");
        conn = DriverManager.getConnection(url, username, password);
        
        // Check if doctor already has a leave on this date
        String checkQuery = "SELECT id FROM doctor_leaves WHERE doctor_id = ? AND leave_date = ? AND status != 'cancelled'";
        pstmt = conn.prepareStatement(checkQuery);
        pstmt.setInt(1, doctorId);
        pstmt.setString(2, leaveDate);
        rs = pstmt.executeQuery();
        
        if (rs.next()) {
            jsonResponse.put("success", false);
            jsonResponse.put("message", "You already have a leave request for this date");
            out.print(jsonResponse.toString());
            return;
        }
        rs.close();
        pstmt.close();
        
        // Check if doctor has appointments on this date
        String appointmentQuery = "SELECT COUNT(*) as appointment_count FROM appointments " +
                                "WHERE doctor_id = ? AND appointment_date = ? " +
                                "AND status IN ('confirmed', 'pending', 'scheduled')";
        pstmt = conn.prepareStatement(appointmentQuery);
        pstmt.setInt(1, doctorId);
        pstmt.setString(2, leaveDate);
        rs = pstmt.executeQuery();
        
        int appointmentCount = 0;
        if (rs.next()) {
            appointmentCount = rs.getInt("appointment_count");
        }
        rs.close();
        pstmt.close();
        
        if (appointmentCount > 0) {
            // Notify about appointments that need to be rescheduled
            jsonResponse.put("success", false);
            jsonResponse.put("message", "You have " + appointmentCount + " appointment(s) scheduled on this date. " +
                                       "Please reschedule them before applying for leave.");
            jsonResponse.put("appointmentCount", appointmentCount);
            out.print(jsonResponse.toString());
            return;
        }
        
        // Insert leave application
        String insertQuery = "INSERT INTO doctor_leaves " +
                           "(doctor_id, leave_date, leave_type, start_time, end_time, reason, status, applied_date) " +
                           "VALUES (?, ?, ?, ?, ?, ?, 'pending', NOW())";
        
        pstmt = conn.prepareStatement(insertQuery);
        pstmt.setInt(1, doctorId);
        pstmt.setString(2, leaveDate);
        pstmt.setString(3, leaveType);
        
        if (startTime != null && !startTime.isEmpty()) {
            pstmt.setString(4, startTime + ":00");
        } else {
            pstmt.setNull(4, Types.VARCHAR);
        }
        
        if (endTime != null && !endTime.isEmpty()) {
            pstmt.setString(5, endTime + ":00");
        } else {
            pstmt.setNull(5, Types.VARCHAR);
        }
        
        pstmt.setString(6, reason);
        
        int rowsAffected = pstmt.executeUpdate();
        
        if (rowsAffected > 0) {
            jsonResponse.put("success", true);
            jsonResponse.put("message", "Leave application submitted successfully!");
            
            // Get the inserted leave ID
            String getLeaveIdQuery = "SELECT LAST_INSERT_ID() as leave_id";
            Statement stmt = conn.createStatement();
            rs = stmt.executeQuery(getLeaveIdQuery);
            if (rs.next()) {
                jsonResponse.put("leaveId", rs.getInt("leave_id"));
            }
            rs.close();
            stmt.close();
            
            // Check if it's an emergency leave (send notification)
            boolean isEmergency = reason.toLowerCase().contains("emergency") || 
                                  reason.toLowerCase().contains("urgent");
            if (isEmergency) {
                jsonResponse.put("emergency", true);
                
                // Send notification to admin (in real implementation, this would be async)
                String notifyQuery = "INSERT INTO notifications " +
                                   "(user_id, user_type, title, message, type, status, created_at) " +
                                   "VALUES (0, 'admin', 'Emergency Leave Request', " +
                                   "'Doctor ID: " + doctorId + " has applied for emergency leave on " + leaveDate + "', " +
                                   "'urgent', 'unread', NOW())";
                
                Statement notifyStmt = conn.createStatement();
                notifyStmt.executeUpdate(notifyQuery);
                notifyStmt.close();
            }
            
        } else {
            jsonResponse.put("success", false);
            jsonResponse.put("message", "Failed to submit leave application");
        }
        
    } catch (NumberFormatException e) {
        jsonResponse.put("success", false);
        jsonResponse.put("message", "Invalid doctor ID format");
    } catch (SQLException e) {
        e.printStackTrace();
        jsonResponse.put("success", false);
        jsonResponse.put("message", "Database error: " + e.getMessage());
    } catch (ClassNotFoundException e) {
        jsonResponse.put("success", false);
        jsonResponse.put("message", "Database driver error");
    } catch (Exception e) {
        e.printStackTrace();
        jsonResponse.put("success", false);
        jsonResponse.put("message", "Unexpected error: " + e.getMessage());
    } finally {
        // Clean up resources
        if (rs != null) try { rs.close(); } catch (SQLException e) {}
        if (pstmt != null) try { pstmt.close(); } catch (SQLException e) {}
        if (conn != null) try { conn.close(); } catch (SQLException e) {}
        
        out.print(jsonResponse.toString());
    }
%>

<%!
    // Simple JSON object implementation for JSP
    public class JSONObject {
        private Map<String, Object> map = new LinkedHashMap<>();
        
        public void put(String key, Object value) {
            map.put(key, value);
        }
        
        public String toString() {
            StringBuilder sb = new StringBuilder();
            sb.append("{");
            boolean first = true;
            for (Map.Entry<String, Object> entry : map.entrySet()) {
                if (!first) {
                    sb.append(",");
                }
                sb.append("\"").append(escape(entry.getKey())).append("\":");
                Object value = entry.getValue();
                if (value == null) {
                    sb.append("null");
                } else if (value instanceof String) {
                    sb.append("\"").append(escape(value.toString())).append("\"");
                } else if (value instanceof Boolean || value instanceof Number) {
                    sb.append(value);
                } else {
                    sb.append("\"").append(escape(value.toString())).append("\"");
                }
                first = false;
            }
            sb.append("}");
            return sb.toString();
        }
        
        private String escape(String str) {
            if (str == null) return "";
            return str.replace("\\", "\\\\")
                      .replace("\"", "\\\"")
                      .replace("\b", "\\b")
                      .replace("\f", "\\f")
                      .replace("\n", "\\n")
                      .replace("\r", "\\r")
                      .replace("\t", "\\t");
        }
    }
%>