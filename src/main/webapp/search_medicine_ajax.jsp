<%@ page import="java.sql.*, org.json.*" %>
<%
    response.setContentType("application/json");
    
    String searchTerm = request.getParameter("term");
    String category = request.getParameter("category");
    
    JSONObject result = new JSONObject();
    JSONArray medicines = new JSONArray();
    
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        Connection conn = DriverManager.getConnection(
            "jdbc:mysql://findmyflat-db-poc.mysql.database.azure.com:3306/mediconnect" +
            "?useSSL=true&requireSSL=true&verifyServerCertificate=false&allowPublicKeyRetrieval=true",
            "fmfadmin",
            "@Azure#2025Db!"
        );
        
        StringBuilder sql = new StringBuilder(
            "SELECT m.medicine_id, m.medicine_name, m.category, m.price, " +
            "COALESCE(s.quantity, 0) as stock " +
            "FROM medicines m " +
            "LEFT JOIN medicine_stock s ON m.medicine_id = s.medicine_id " +
            "WHERE m.status = 'ACTIVE' ");
        
        if (searchTerm != null && !searchTerm.trim().isEmpty()) {
            sql.append("AND m.medicine_name LIKE ? ");
        }
        
        if (category != null && !category.trim().isEmpty()) {
            sql.append("AND m.category = ? ");
        }
        
        sql.append("ORDER BY m.medicine_name LIMIT 15");
        
        PreparedStatement pstmt = conn.prepareStatement(sql.toString());
        int paramIndex = 1;
        
        if (searchTerm != null && !searchTerm.trim().isEmpty()) {
            pstmt.setString(paramIndex++, "%" + searchTerm + "%");
        }
        
        if (category != null && !category.trim().isEmpty()) {
            pstmt.setString(paramIndex++, category);
        }
        
        ResultSet rs = pstmt.executeQuery();
        
        while (rs.next()) {
            JSONObject medicine = new JSONObject();
            medicine.put("id", rs.getInt("medicine_id"));
            medicine.put("name", rs.getString("medicine_name"));
            medicine.put("category", rs.getString("category"));
            medicine.put("price", rs.getDouble("price"));
            medicine.put("stock", rs.getInt("stock"));
            medicines.put(medicine);
        }
        
        rs.close();
        pstmt.close();
        conn.close();
        
        result.put("medicines", medicines);
    } catch (Exception e) {
        result.put("error", e.getMessage());
    }
    
    out.print(result.toString());
%>