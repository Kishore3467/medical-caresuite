<%@ page import="java.sql.*" %>
<%
// Check authentication
if(session == null || session.getAttribute("user_id") == null || !"doctor".equals(session.getAttribute("role"))) {
    response.sendRedirect("login.jsp");
    return;
}

int userId = (int) session.getAttribute("user_id");
String success = "false";
String message = "";

try {
    String name = request.getParameter("name");
    String email = request.getParameter("email");
    String contact = request.getParameter("contact");
    String gender = request.getParameter("gender");
    String specialization = request.getParameter("specialization");
    String qualification = request.getParameter("qualification");
    int experienceYears = Integer.parseInt(request.getParameter("experience_years"));
    double consultationFee = Double.parseDouble(request.getParameter("consultation_fee"));
    String licenseNumber = request.getParameter("license_number");
    String licenseAuthority = request.getParameter("license_authority");
    boolean availableOnline = request.getParameter("available_online") != null;
    
    Class.forName("com.mysql.cj.jdbc.Driver");
    Connection conn = DriverManager.getConnection(
        "jdbc:mysql://findmyflat-db-poc.mysql.database.azure.com:3306/mediconnect" +
        "?useSSL=true&requireSSL=true&verifyServerCertificate=false&allowPublicKeyRetrieval=true",
        "fmfadmin",
        "@Azure#2025Db!"
    );
    
    String sql = "UPDATE doctors SET " +
                 "name = ?, email = ?, contact = ?, gender = ?, " +
                 "specialization = ?, qualification = ?, experience_years = ?, " +
                 "consultation_fee = ?, license_number = ?, license_authority = ?, " +
                 "available_online = ? WHERE user_id = ?";
    
    PreparedStatement ps = conn.prepareStatement(sql);
    ps.setString(1, name);
    ps.setString(2, email);
    ps.setString(3, contact);
    ps.setString(4, gender);
    ps.setString(5, specialization);
    ps.setString(6, qualification);
    ps.setInt(7, experienceYears);
    ps.setDouble(8, consultationFee);
    ps.setString(9, licenseNumber);
    ps.setString(10, licenseAuthority);
    ps.setBoolean(11, availableOnline);
    ps.setInt(12, userId);
    
    int rowsAffected = ps.executeUpdate();
    
    if (rowsAffected > 0) {
        success = "true";
        message = "Profile updated successfully!";
    } else {
        message = "No changes were made.";
    }
    
    ps.close();
    conn.close();
    
} catch (Exception e) {
    message = "Error: " + e.getMessage();
    e.printStackTrace();
}

response.sendRedirect("doctor-profile.jsp?success=" + success + "&message=" + java.net.URLEncoder.encode(message, "UTF-8"));
%>