<%@ page import="java.sql.*" %>
<%@ page import="com.hospital.util.DBConnection" %>
<%
String testId = request.getParameter("testId");
String testName = request.getParameter("testName");
String category = request.getParameter("category");
String price = request.getParameter("price");
String unit = request.getParameter("unit");
String normalRange = request.getParameter("normalRange");
String description = request.getParameter("description");
String sampleType = request.getParameter("sampleType");
String turnaroundTime = request.getParameter("turnaroundTime");
int hospitalId = (Integer) session.getAttribute("hospitalId");

if (testName != null && category != null && price != null) {
    Connection conn = null;
    PreparedStatement pstmt = null;
    
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        conn = conn = DBConnection.getConnection();

        
        if (testId == null || testId.isEmpty()) {
            // Insert new test
            String insertQuery = "INSERT INTO lab_tests (test_name, category, price, unit, normal_range, " +
                                "description, sample_type, turnaround_time, hospital_id) " +
                                "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)";
            pstmt = conn.prepareStatement(insertQuery);
            pstmt.setString(1, testName);
            pstmt.setString(2, category);
            pstmt.setDouble(3, Double.parseDouble(price));
            pstmt.setString(4, unit);
            pstmt.setString(5, normalRange);
            pstmt.setString(6, description);
            pstmt.setString(7, sampleType);
            pstmt.setString(8, turnaroundTime);
            pstmt.setInt(9, hospitalId);
        } else {
            // Update existing test
            String updateQuery = "UPDATE lab_tests SET test_name=?, category=?, price=?, unit=?, " +
                                "normal_range=?, description=?, sample_type=?, turnaround_time=? " +
                                "WHERE id=? AND hospital_id=?";
            pstmt = conn.prepareStatement(updateQuery);
            pstmt.setString(1, testName);
            pstmt.setString(2, category);
            pstmt.setDouble(3, Double.parseDouble(price));
            pstmt.setString(4, unit);
            pstmt.setString(5, normalRange);
            pstmt.setString(6, description);
            pstmt.setString(7, sampleType);
            pstmt.setString(8, turnaroundTime);
            pstmt.setInt(9, Integer.parseInt(testId));
            pstmt.setInt(10, hospitalId);
        }
        
        int rowsAffected = pstmt.executeUpdate();
        
        if (rowsAffected > 0) {
            response.sendRedirect("testCatalog.jsp?success=1");
        } else {
            response.sendRedirect("testCatalog.jsp?error=1");
        }
        
    } catch (Exception e) {
        e.printStackTrace();
        response.sendRedirect("testCatalog.jsp?error=2");
    } finally {
        try { if (pstmt != null) pstmt.close(); } catch (Exception e) {}
        try { if (conn != null) conn.close(); } catch (Exception e) {}
    }
} else {
    response.sendRedirect("testCatalog.jsp?error=3");
}
%>