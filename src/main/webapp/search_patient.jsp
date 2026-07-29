<%@ page import="java.sql.*, org.json.*" %>
<%
    response.setContentType("application/json");
    
    String searchTerm = request.getParameter("term");
    if (searchTerm == null || searchTerm.trim().isEmpty()) {
        out.print("{\"patients\": []}");
        return;
    }
    
    JSONObject result = new JSONObject();
    JSONArray patients = new JSONArray();
    
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        Connection conn = DriverManager.getConnection(
            "jdbc:mysql://findmyflat-db-poc.mysql.database.azure.com:3306/mediconnect" +
            "?useSSL=true&requireSSL=true&verifyServerCertificate=false&allowPublicKeyRetrieval=true",
            "fmfadmin",
            "@Azure#2025Db!"
        );
        
        String sql = "SELECT id, name, age, gender, contact FROM patients " +
                    "WHERE name LIKE ? OR contact LIKE ? OR id LIKE ? " +
                    "LIMIT 10";
        
        PreparedStatement pstmt = conn.prepareStatement(sql);
        String likeTerm = "%" + searchTerm + "%";
        pstmt.setString(1, likeTerm);
        pstmt.setString(2, likeTerm);
        pstmt.setString(3, likeTerm);
        
        ResultSet rs = pstmt.executeQuery();
        
        while (rs.next()) {
            JSONObject patient = new JSONObject();
            patient.put("id", rs.getInt("id"));
            patient.put("name", rs.getString("name"));
            patient.put("age", rs.getInt("age"));
            patient.put("gender", rs.getString("gender"));
            patient.put("contact", rs.getString("contact"));
            patients.put(patient);
        }
        
        rs.close();
        pstmt.close();
        conn.close();
        
        result.put("patients", patients);
    } catch (Exception e) {
        result.put("error", e.getMessage());
    }
    
    out.print(result.toString());
%>