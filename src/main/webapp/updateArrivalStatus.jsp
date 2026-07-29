<%@ page import="java.sql.*, org.json.JSONObject" %>
<%@ page contentType="application/json;charset=UTF-8" %>

<%
Connection con = null;
JSONObject json = new JSONObject();

try {
    // ✅ Read parameters from AJAX
    int appointmentId = Integer.parseInt(request.getParameter("appointment_id"));
    boolean arrived = Boolean.parseBoolean(request.getParameter("patient_arrived"));

    // ✅ Connect to MySQL
    Class.forName("com.mysql.cj.jdbc.Driver");
    con = DriverManager.getConnection(
    	    "jdbc:mysql://findmyflat-db-poc.mysql.database.azure.com:3306/mediconnect" +
    	    "?useSSL=true&requireSSL=true&verifyServerCertificate=false&allowPublicKeyRetrieval=true",
    	    "fmfadmin",
    	    "@Azure#2025Db!"
    	);


    // ✅ Update the record
    PreparedStatement ps = con.prepareStatement("UPDATE appointments SET patient_arrived = ? WHERE id = ?");
    ps.setBoolean(1, arrived);
    ps.setInt(2, appointmentId);

    int rows = ps.executeUpdate();

    if (rows > 0) {
        json.put("success", true);
        json.put("message", "Patient marked as arrived successfully");
    } else {
        json.put("success", false);
        json.put("message", "Appointment not found");
    }

} catch (Exception e) {
    json.put("success", false);
    json.put("message", e.getMessage());
} finally {
    try { if (con != null) con.close(); } catch (Exception ignore) {}
}

out.print(json.toString());
%>
