// MobileExportPropertiesServlet.java (CSV version - no POI)
package com.hospital.mobile;

import com.hospital.util.DBConnection;
import org.json.JSONObject;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.File;
import java.io.FileWriter;
import java.io.IOException;
import java.io.PrintWriter;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.text.SimpleDateFormat;
import java.util.Date;

@WebServlet("/mobile/export-properties")
public class MobileExportPropertiesServlet extends HttpServlet {
    
    private static final long serialVersionUID = 1L;
    private static final String EXPORT_DIR = "exports";
    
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
            
            // Get agent name
            String agentSql = "SELECT username FROM users WHERE id = ?";
            PreparedStatement agentPs = conn.prepareStatement(agentSql);
            agentPs.setInt(1, agentId);
            ResultSet agentRs = agentPs.executeQuery();
            String agentName = "";
            if (agentRs.next()) {
                agentName = agentRs.getString("username").replaceAll("[^a-zA-Z0-9]", "_");
            }
            agentRs.close();
            agentPs.close();
            
            // Get properties with all details
            String sql = "SELECT h.property_id, h.title, h.description, h.address, h.postcode, h.location, " +
                        "h.landlord, h.property_type, h.bedrooms, h.bathrooms, h.price, h.price_per_week, " +
                        "h.type, h.date_advertised, h.property_status, h.parking, h.furnished, h.garden, " +
                        "h.pets_allowed, h.lift, h.is_student_offer, h.student_discount_percentage, " +
                        "h.let_available, h.deposit_amount, h.min_tenancy, " +
                        "(SELECT COUNT(*) FROM property_interests WHERE property_id = h.property_id) as total_interests " +
                        "FROM houses h WHERE h.agent_id = ? ORDER BY h.date_advertised DESC";
            
            ps = conn.prepareStatement(sql);
            ps.setInt(1, agentId);
            rs = ps.executeQuery();
            
            // Create exports directory if not exists
            String uploadPath = getServletContext().getRealPath("") + File.separator + EXPORT_DIR;
            File uploadDir = new File(uploadPath);
            if (!uploadDir.exists()) {
                uploadDir.mkdirs();
            }
            
            // Generate filename
            String timestamp = new SimpleDateFormat("yyyyMMdd_HHmmss").format(new Date());
            String filename = "properties_" + agentName + "_" + timestamp + ".csv";
            String filePath = uploadPath + File.separator + filename;
            
            // Write CSV file
            try (FileWriter writer = new FileWriter(filePath)) {
                // Write CSV header
                writer.append("Property ID,Title,Description,Address,Postcode,Location,Landlord,Property Type,")
                      .append("Bedrooms,Bathrooms,Price (£),Price Per Week (£),Type,Date Advertised,Status,")
                      .append("Parking,Furnished,Garden,Pets Allowed,Lift,Student Offer,Student Discount %,")
                      .append("Let Available,Deposit Amount (£),Min Tenancy (Months),Total Interests\n");
                
                SimpleDateFormat dateFormat = new SimpleDateFormat("dd-MM-yyyy");
                
                // Write data rows
                while (rs.next()) {
                    writer.append(String.valueOf(rs.getInt("property_id"))).append(",");
                    writer.append(escapeCsv(rs.getString("title"))).append(",");
                    writer.append(escapeCsv(rs.getString("description"))).append(",");
                    writer.append(escapeCsv(rs.getString("address"))).append(",");
                    writer.append(escapeCsv(rs.getString("postcode"))).append(",");
                    writer.append(escapeCsv(rs.getString("location"))).append(",");
                    writer.append(escapeCsv(rs.getString("landlord"))).append(",");
                    writer.append(escapeCsv(rs.getString("property_type"))).append(",");
                    writer.append(String.valueOf(rs.getInt("bedrooms"))).append(",");
                    writer.append(String.valueOf(rs.getInt("bathrooms"))).append(",");
                    writer.append(String.valueOf(rs.getDouble("price"))).append(",");
                    writer.append(String.valueOf(rs.getDouble("price_per_week"))).append(",");
                    writer.append(escapeCsv(rs.getString("type"))).append(",");
                    writer.append(rs.getTimestamp("date_advertised") != null ? 
                        dateFormat.format(rs.getTimestamp("date_advertised")) : "").append(",");
                    writer.append(escapeCsv(rs.getString("property_status"))).append(",");
                    writer.append(escapeCsv(rs.getString("parking"))).append(",");
                    writer.append(rs.getBoolean("furnished") ? "Yes" : "No").append(",");
                    writer.append(rs.getBoolean("garden") ? "Yes" : "No").append(",");
                    writer.append(escapeCsv(rs.getString("pets_allowed"))).append(",");
                    writer.append(escapeCsv(rs.getString("lift"))).append(",");
                    writer.append(rs.getBoolean("is_student_offer") ? "Yes" : "No").append(",");
                    writer.append(String.valueOf(rs.getInt("student_discount_percentage"))).append(",");
                    writer.append(rs.getDate("let_available") != null ? dateFormat.format(rs.getDate("let_available")) : "").append(",");
                    writer.append(rs.getString("deposit_amount") != null ? rs.getString("deposit_amount") : "0").append(",");
                    writer.append(String.valueOf(rs.getInt("min_tenancy"))).append(",");
                    writer.append(String.valueOf(rs.getInt("total_interests"))).append("\n");
                }
            }
            
            // Return download URL
            String fileUrl = request.getContextPath() + "/" + EXPORT_DIR + "/" + filename;
            responseJson.put("success", true);
            responseJson.put("fileUrl", fileUrl);
            responseJson.put("message", "Export completed successfully");
            
            out.print(responseJson.toString());
            
        } catch (SQLException e) {
            e.printStackTrace();
            responseJson.put("success", false);
            responseJson.put("error", "Database error: " + e.getMessage());
            out.print(responseJson.toString());
        } catch (Exception e) {
            e.printStackTrace();
            responseJson.put("success", false);
            responseJson.put("error", "Export failed: " + e.getMessage());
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
    
    private String escapeCsv(String value) {
        if (value == null) return "";
        
        // If value contains comma, quotes, or newlines, wrap in quotes
        if (value.contains(",") || value.contains("\"") || value.contains("\n")) {
            // Replace double quotes with two double quotes
            value = value.replace("\"", "\"\"");
            return "\"" + value + "\"";
        }
        return value;
    }
}