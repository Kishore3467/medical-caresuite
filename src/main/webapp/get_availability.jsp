<%@ page import="java.sql.*, org.json.*, java.text.SimpleDateFormat" %>
<%
    response.setContentType("application/json");
    
    String searchTerm = request.getParameter("term");
    
    JSONObject result = new JSONObject();
    JSONArray available = new JSONArray();
    JSONArray notAvailable = new JSONArray();
    
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        Connection conn = DriverManager.getConnection(
            "jdbc:mysql://findmyflat-db-poc.mysql.database.azure.com:3306/mediconnect" +
            "?useSSL=true&requireSSL=true&verifyServerCertificate=false&allowPublicKeyRetrieval=true",
            "fmfadmin",
            "@Azure#2025Db!"
        );
        
        // Get available stocks
        String sql = "SELECT m.medicine_id, m.medicine_name, m.price, " +
                    "COALESCE(s.quantity, 0) as stock, m.expiry_date " +
                    "FROM medicines m " +
                    "LEFT JOIN medicine_stock s ON m.medicine_id = s.medicine_id " +
                    "WHERE m.status = 'ACTIVE' AND m.medicine_name LIKE ? " +
                    "ORDER BY s.quantity DESC, m.expiry_date";
        
        PreparedStatement pstmt = conn.prepareStatement(sql);
        pstmt.setString(1, "%" + searchTerm + "%");
        ResultSet rs = pstmt.executeQuery();
        
        while (rs.next()) {
            JSONObject item = new JSONObject();
            item.put("code", rs.getInt("medicine_id"));
            item.put("name", rs.getString("medicine_name"));
            item.put("rate", rs.getDouble("price"));
            item.put("stock", rs.getInt("stock"));
            
            Date expiry = rs.getDate("expiry_date");
            if (expiry != null) {
                SimpleDateFormat sdf = new SimpleDateFormat("MM/dd/yy");
                item.put("expiry", sdf.format(expiry));
            } else {
                item.put("expiry", "N/A");
            }
            
            available.put(item);
        }
        rs.close();
        pstmt.close();
        
        // Get not available (example data)
        if (searchTerm.toLowerCase().contains("zithrox")) {
            String[][] notAvailData = {
                {"Azithromycin 200.0 mg/5ml Suspension", "Zithrox 15ml Syrup"},
                {"Azithromycin 250.0 mg Tab", "Zithrox 250mg Tablets"},
                {"Azithromycin 500.0 mg Tab", "Zithrox 500mg tablet"}
            };
            
            for (String[] data : notAvailData) {
                JSONObject item = new JSONObject();
                item.put("generic", data[0]);
                item.put("name", data[1]);
                notAvailable.put(item);
            }
        }
        
        result.put("available", available);
        result.put("notAvailable", notAvailable);
        
        conn.close();
    } catch (Exception e) {
        result.put("error", e.getMessage());
    }
    
    out.print(result.toString());
%>