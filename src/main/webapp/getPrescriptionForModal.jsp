<%@ page import="java.sql.*, java.text.*, java.math.*, org.json.*" %>
<%@ page contentType="application/json" language="java" %>
<%
    response.setContentType("application/json");
    
    int prescriptionId = Integer.parseInt(request.getParameter("prescription_id"));
    
    Connection conn = null;
    PreparedStatement ps = null;
    ResultSet rs = null;
    
    JSONObject responseJson = new JSONObject();
    
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        conn = DriverManager.getConnection(
            "jdbc:mysql://findmyflat-db-poc.mysql.database.azure.com:3306/mediconnect" +
            "?useSSL=true&requireSSL=true&verifyServerCertificate=false&allowPublicKeyRetrieval=true",
            "fmfadmin",
            "@Azure#2025Db!"
        );
        
        String sql = 
            "SELECT p.*, " +
            "pt.name AS patient_name, pt.gender AS patient_gender, pt.age AS patient_age, " +
            "pt.contact AS patient_contact, pt.email AS patient_email, pt.blood_group, " +
            "d.name AS doctor_name, d.specialization, " +
            "a.appointment_date, a.appointment_time " +
            "FROM prescriptions p " +
            "JOIN patients pt ON p.patient_id = pt.id " +
            "JOIN doctors d ON p.doctor_id = d.id " +
            "JOIN appointments a ON p.appointment_id = a.id " +
            "WHERE p.id = ?";
            
        ps = conn.prepareStatement(sql);
        ps.setInt(1, prescriptionId);
        rs = ps.executeQuery();
        
        if (rs.next()) {
            JSONObject prescription = new JSONObject();
            
            prescription.put("id", rs.getInt("id"));
            prescription.put("appointment_id", rs.getInt("appointment_id"));
            prescription.put("created_at", rs.getTimestamp("created_at").toString());
            prescription.put("prescription", rs.getString("prescription"));
            prescription.put("blood_pressure", rs.getString("blood_pressure"));
            prescription.put("sugar_level", rs.getString("sugar_level"));
            prescription.put("weight", rs.getBigDecimal("weight"));
            prescription.put("height", rs.getBigDecimal("height"));
            prescription.put("bmi", rs.getBigDecimal("bmi"));
            
            prescription.put("patient_id", rs.getInt("patient_id"));
            prescription.put("patient_name", rs.getString("patient_name"));
            prescription.put("patient_gender", rs.getString("patient_gender"));
            prescription.put("patient_age", rs.getInt("patient_age"));
            prescription.put("patient_contact", rs.getString("patient_contact"));
            prescription.put("patient_email", rs.getString("patient_email"));
            prescription.put("blood_group", rs.getString("blood_group"));
            
            prescription.put("doctor_id", rs.getInt("doctor_id"));
            prescription.put("doctor_name", rs.getString("doctor_name"));
            prescription.put("specialization", rs.getString("specialization"));
            prescription.put("appointment_date", rs.getDate("appointment_date").toString());
            
            if (rs.getTime("appointment_time") != null) {
                prescription.put("appointment_time", rs.getTime("appointment_time").toString());
            }
            
            responseJson.put("success", true);
            responseJson.put("prescription", prescription);
        } else {
            responseJson.put("success", false);
            responseJson.put("message", "Prescription not found");
        }
        
    } catch (Exception e) {
        e.printStackTrace();
        responseJson.put("success", false);
        responseJson.put("message", "Database error: " + e.getMessage());
    } finally {
        if (rs != null) try { rs.close(); } catch (Exception ignored) {}
        if (ps != null) try { ps.close(); } catch (Exception ignored) {}
        if (conn != null) try { conn.close(); } catch (Exception ignored) {}
    }
    
    out.print(responseJson.toString());
%>