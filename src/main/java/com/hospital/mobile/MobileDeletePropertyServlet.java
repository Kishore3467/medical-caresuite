// MobileDeletePropertyServlet.java
package com.hospital.mobile;

import com.hospital.util.DBConnection;
import org.json.JSONObject;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.BufferedReader;
import java.io.IOException;
import java.io.PrintWriter;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.SQLException;

@WebServlet("/mobile/delete-property")
public class MobileDeletePropertyServlet extends HttpServlet {
    
    private static final long serialVersionUID = 1L;
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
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
        
        // Read JSON body
        StringBuilder sb = new StringBuilder();
        String line;
        try (BufferedReader reader = request.getReader()) {
            while ((line = reader.readLine()) != null) {
                sb.append(line);
            }
        }
        
        JSONObject requestBody = new JSONObject(sb.toString());
        int propertyId = requestBody.getInt("propertyId");
        int agentId = requestBody.getInt("agentId");
        
        Connection conn = null;
        PreparedStatement ps = null;
        
        try {
            conn = DBConnection.getConnection();
            conn.setAutoCommit(false);
            
            // Verify property belongs to agent
            String verifySql = "SELECT property_id FROM houses WHERE property_id = ? AND agent_id = ?";
            PreparedStatement verifyPs = conn.prepareStatement(verifySql);
            verifyPs.setInt(1, propertyId);
            verifyPs.setInt(2, agentId);
            var rs = verifyPs.executeQuery();
            
            if (!rs.next()) {
                responseJson.put("success", false);
                responseJson.put("error", "unauthorized");
                out.print(responseJson.toString());
                return;
            }
            rs.close();
            verifyPs.close();
            
            // Delete property images first (foreign key constraint)
            String deleteImagesSql = "DELETE FROM house_images WHERE property_id = ?";
            ps = conn.prepareStatement(deleteImagesSql);
            ps.setInt(1, propertyId);
            ps.executeUpdate();
            ps.close();
            
            // Delete property interests
            String deleteInterestsSql = "DELETE FROM property_interests WHERE property_id = ?";
            ps = conn.prepareStatement(deleteInterestsSql);
            ps.setInt(1, propertyId);
            ps.executeUpdate();
            ps.close();
            
            // Delete property
            String deletePropertySql = "DELETE FROM houses WHERE property_id = ?";
            ps = conn.prepareStatement(deletePropertySql);
            ps.setInt(1, propertyId);
            int rowsDeleted = ps.executeUpdate();
            
            if (rowsDeleted > 0) {
                // Update usage tracker (decrement used properties)
                String updateUsageSql = "UPDATE usage_tracker SET used_properties = used_properties - 1 WHERE agent_id = ?";
                PreparedStatement updatePs = conn.prepareStatement(updateUsageSql);
                updatePs.setInt(1, agentId);
                updatePs.executeUpdate();
                updatePs.close();
                
                conn.commit();
                responseJson.put("success", true);
                responseJson.put("message", "Property deleted successfully");
            } else {
                conn.rollback();
                responseJson.put("success", false);
                responseJson.put("error", "Failed to delete property");
            }
            
            out.print(responseJson.toString());
            
        } catch (SQLException e) {
            e.printStackTrace();
            try {
                if (conn != null) conn.rollback();
            } catch (SQLException rollbackEx) {
                rollbackEx.printStackTrace();
            }
            responseJson.put("success", false);
            responseJson.put("error", "Database error: " + e.getMessage());
            out.print(responseJson.toString());
        } finally {
            try {
                if (ps != null) ps.close();
                if (conn != null) conn.close();
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
    }
}