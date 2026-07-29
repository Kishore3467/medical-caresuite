// MobileMyPropertiesServlet.java
package com.hospital.mobile;

import com.hospital.util.DBConnection;
import org.json.JSONArray;
import org.json.JSONObject;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.io.PrintWriter;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

@WebServlet("/mobile/my-properties")
public class MobileMyPropertiesServlet extends HttpServlet {
    
    private static final long serialVersionUID = 1L;
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        PrintWriter out = response.getWriter();
        JSONObject responseJson = new JSONObject();
        
        // Session validation
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("email") == null) {
            responseJson.put("success", false);
            responseJson.put("error", "session_expired");
            out.print(responseJson.toString());
            return;
        }
        
        String agentIdParam = request.getParameter("agentId");
        if (agentIdParam == null || agentIdParam.isEmpty()) {
            responseJson.put("success", false);
            responseJson.put("error", "Agent ID required");
            out.print(responseJson.toString());
            return;
        }
        
        int agentId;
        try {
            agentId = Integer.parseInt(agentIdParam);
        } catch (NumberFormatException e) {
            responseJson.put("success", false);
            responseJson.put("error", "Invalid Agent ID");
            out.print(responseJson.toString());
            return;
        }
        
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        
        try {
            conn = DBConnection.getConnection();
            
            // Get total count
            String countSql = "SELECT COUNT(*) as total FROM houses WHERE agent_id = ?";
            PreparedStatement countPs = conn.prepareStatement(countSql);
            countPs.setInt(1, agentId);
            ResultSet countRs = countPs.executeQuery();
            int totalCount = 0;
            if (countRs.next()) {
                totalCount = countRs.getInt("total");
            }
            countRs.close();
            countPs.close();
            
            // Get monthly count
            String monthlySql = "SELECT COUNT(*) AS monthly FROM houses WHERE agent_id = ? " +
                               "AND MONTH(date_advertised) = MONTH(CURDATE()) " +
                               "AND YEAR(date_advertised) = YEAR(CURDATE())";
            PreparedStatement monthlyPs = conn.prepareStatement(monthlySql);
            monthlyPs.setInt(1, agentId);
            ResultSet monthlyRs = monthlyPs.executeQuery();
            int monthlyCount = 0;
            if (monthlyRs.next()) {
                monthlyCount = monthlyRs.getInt("monthly");
            }
            monthlyRs.close();
            monthlyPs.close();
            
            // Get properties
            String sql = "SELECT h.property_id, h.address, h.postcode, h.map_url, h.date_advertised, h.property_status, " +
                        "(SELECT image_id FROM house_images WHERE property_id = h.property_id ORDER BY is_cover DESC, uploaded_at ASC LIMIT 1) as first_image_id, " +
                        "(SELECT COUNT(*) FROM property_interests WHERE property_id = h.property_id AND status != 'rejected') as request_count " +
                        "FROM houses h " +
                        "WHERE h.agent_id = ? " +
                        "ORDER BY FIELD(h.property_status, 'available', 'sold'), h.date_advertised DESC";
            
            ps = conn.prepareStatement(sql);
            ps.setInt(1, agentId);
            rs = ps.executeQuery();
            
            JSONArray propertiesArray = new JSONArray();
            
            while (rs.next()) {
                JSONObject property = new JSONObject();
                property.put("property_id", rs.getInt("property_id"));
                property.put("address", rs.getString("address"));
                property.put("postcode", rs.getString("postcode"));
                property.put("map_url", rs.getString("map_url"));
                property.put("date_advertised", rs.getTimestamp("date_advertised").toString());
                property.put("property_status", rs.getString("property_status"));
                property.put("first_image_id", rs.getInt("first_image_id"));
                property.put("request_count", rs.getInt("request_count"));
                propertiesArray.put(property);
            }
            
            responseJson.put("success", true);
            responseJson.put("properties", propertiesArray);
            responseJson.put("totalCount", totalCount);
            responseJson.put("monthlyCount", monthlyCount);
            
            out.print(responseJson.toString());
            
        } catch (SQLException e) {
            e.printStackTrace();
            responseJson.put("success", false);
            responseJson.put("error", "Database error: " + e.getMessage());
            out.print(responseJson.toString());
        } finally {
            try {
                if (rs != null) rs.close();
                if (ps != null) ps.close();
                if (conn != null) conn.close();
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
    }
}