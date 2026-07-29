package com.hospital.controller;

import java.io.IOException;
import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;



@WebServlet("/StockServlet")
public class StockServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession();
        String action = request.getParameter("action");
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            conn = DriverManager.getConnection(
                "jdbc:mysql://findmyflat-db-poc.mysql.database.azure.com:3306/mediconnect?useSSL=true&requireSSL=false", 
                "fmfadmin", 
                "@Azure#2025Db!"
            );
            
            if ("add".equals(action)) {
                // Add new stock
                int medicineId = Integer.parseInt(request.getParameter("medicine_id"));
                String batchNo = request.getParameter("batch_no").trim().toUpperCase();
                int quantity = Integer.parseInt(request.getParameter("quantity"));
                
                // Validate quantity
                if (quantity <= 0) {
                    throw new Exception("Quantity must be greater than 0");
                }
                
                // Check if batch already exists for this medicine
                String checkSql = "SELECT stock_id, quantity FROM medicine_stock WHERE medicine_id = ? AND batch_no = ?";
                pstmt = conn.prepareStatement(checkSql);
                pstmt.setInt(1, medicineId);
                pstmt.setString(2, batchNo);
                rs = pstmt.executeQuery();
                
                if (rs.next()) {
                    // Update existing batch
                    int existingQty = rs.getInt("quantity");
                    int stockId = rs.getInt("stock_id");
                    
                    String updateSql = "UPDATE medicine_stock SET quantity = ?, last_updated = CURRENT_TIMESTAMP WHERE stock_id = ?";
                    pstmt = conn.prepareStatement(updateSql);
                    pstmt.setInt(1, existingQty + quantity);
                    pstmt.setInt(2, stockId);
                    pstmt.executeUpdate();
                    
                    // Log the activity
                    logStockActivity(conn, session, "ADD_TO_EXISTING", medicineId, quantity, batchNo);
                    
                    request.setAttribute("success", "Added " + quantity + " units to existing batch: " + batchNo);
                } else {
                    // Insert new batch
                    String insertSql = "INSERT INTO medicine_stock (medicine_id, batch_no, quantity) VALUES (?, ?, ?)";
                    pstmt = conn.prepareStatement(insertSql);
                    pstmt.setInt(1, medicineId);
                    pstmt.setString(2, batchNo);
                    pstmt.setInt(3, quantity);
                    pstmt.executeUpdate();
                    
                    // Log the activity
                    logStockActivity(conn, session, "NEW_BATCH", medicineId, quantity, batchNo);
                    
                    request.setAttribute("success", "New stock batch created successfully: " + batchNo);
                }
                
            } else if ("update".equals(action)) {
                // Update existing stock
                int stockId = Integer.parseInt(request.getParameter("stock_id"));
                int medicineId = Integer.parseInt(request.getParameter("medicine_id"));
                String batchNo = request.getParameter("batch_no").trim().toUpperCase();
                int quantity = Integer.parseInt(request.getParameter("quantity"));
                
                // Validate quantity
                if (quantity <= 0) {
                    throw new Exception("Quantity must be greater than 0");
                }
                
                // Get old values for logging
                String oldValuesSql = "SELECT batch_no, quantity FROM medicine_stock WHERE stock_id = ?";
                pstmt = conn.prepareStatement(oldValuesSql);
                pstmt.setInt(1, stockId);
                rs = pstmt.executeQuery();
                
                String oldBatchNo = "";
                int oldQuantity = 0;
                if (rs.next()) {
                    oldBatchNo = rs.getString("batch_no");
                    oldQuantity = rs.getInt("quantity");
                }
                
                // Update stock
                String updateSql = "UPDATE medicine_stock SET medicine_id = ?, batch_no = ?, quantity = ?, last_updated = CURRENT_TIMESTAMP WHERE stock_id = ?";
                pstmt = conn.prepareStatement(updateSql);
                pstmt.setInt(1, medicineId);
                pstmt.setString(2, batchNo);
                pstmt.setInt(3, quantity);
                pstmt.setInt(4, stockId);
                pstmt.executeUpdate();
                
                // Log the activity
                logStockActivity(conn, session, "UPDATE", medicineId, quantity - oldQuantity, batchNo);
                
                request.setAttribute("success", "Stock updated successfully");
                
            } else if ("add_existing".equals(action)) {
                // Add quantity to existing medicine
                int medicineId = Integer.parseInt(request.getParameter("medicine_id"));
                int addQuantity = Integer.parseInt(request.getParameter("add_quantity"));
                String batchNo = request.getParameter("batch_no") != null ? 
                                request.getParameter("batch_no").trim().toUpperCase() : "";
                
                // Validate quantity
                if (addQuantity <= 0) {
                    throw new Exception("Quantity must be greater than 0");
                }
                
                if (batchNo.isEmpty()) {
                    // Add to first available batch
                    String findBatchSql = "SELECT stock_id, batch_no, quantity FROM medicine_stock WHERE medicine_id = ? ORDER BY last_updated DESC LIMIT 1";
                    pstmt = conn.prepareStatement(findBatchSql);
                    pstmt.setInt(1, medicineId);
                    rs = pstmt.executeQuery();
                    
                    if (rs.next()) {
                        int stockId = rs.getInt("stock_id");
                        int existingQty = rs.getInt("quantity");
                        String existingBatch = rs.getString("batch_no");
                        
                        String updateSql = "UPDATE medicine_stock SET quantity = ?, last_updated = CURRENT_TIMESTAMP WHERE stock_id = ?";
                        pstmt = conn.prepareStatement(updateSql);
                        pstmt.setInt(1, existingQty + addQuantity);
                        pstmt.setInt(2, stockId);
                        pstmt.executeUpdate();
                        
                        // Log the activity
                        logStockActivity(conn, session, "ADD_QUANTITY", medicineId, addQuantity, existingBatch);
                        
                        request.setAttribute("success", "Added " + addQuantity + " units to batch: " + existingBatch);
                    } else {
                        request.setAttribute("error", "No existing batch found for this medicine. Please create a new batch.");
                    }
                } else {
                    // Check if batch exists
                    String checkSql = "SELECT stock_id, quantity FROM medicine_stock WHERE medicine_id = ? AND batch_no = ?";
                    pstmt = conn.prepareStatement(checkSql);
                    pstmt.setInt(1, medicineId);
                    pstmt.setString(2, batchNo);
                    rs = pstmt.executeQuery();
                    
                    if (rs.next()) {
                        // Update existing batch
                        int stockId = rs.getInt("stock_id");
                        int existingQty = rs.getInt("quantity");
                        
                        String updateSql = "UPDATE medicine_stock SET quantity = ?, last_updated = CURRENT_TIMESTAMP WHERE stock_id = ?";
                        pstmt = conn.prepareStatement(updateSql);
                        pstmt.setInt(1, existingQty + addQuantity);
                        pstmt.setInt(2, stockId);
                        pstmt.executeUpdate();
                        
                        // Log the activity
                        logStockActivity(conn, session, "ADD_QUANTITY", medicineId, addQuantity, batchNo);
                        
                        request.setAttribute("success", "Added " + addQuantity + " units to batch: " + batchNo);
                    } else {
                        // Create new batch
                        String insertSql = "INSERT INTO medicine_stock (medicine_id, batch_no, quantity) VALUES (?, ?, ?)";
                        pstmt = conn.prepareStatement(insertSql);
                        pstmt.setInt(1, medicineId);
                        pstmt.setString(2, batchNo);
                        pstmt.setInt(3, addQuantity);
                        pstmt.executeUpdate();
                        
                        // Log the activity
                        logStockActivity(conn, session, "NEW_BATCH", medicineId, addQuantity, batchNo);
                        
                        request.setAttribute("success", "Created new batch with " + addQuantity + " units");
                    }
                }
            }
            
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "Error: " + e.getMessage());
        } finally {
            try { if (rs != null) rs.close(); } catch (Exception e) {}
            try { if (pstmt != null) pstmt.close(); } catch (Exception e) {}
            try { if (conn != null) conn.close(); } catch (Exception e) {}
        }
        
        request.getRequestDispatcher("pharmacy_dashboard.jsp").forward(request, response);
    }
    
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession();
        String action = request.getParameter("action");
        
        if ("delete".equals(action)) {
            int stockId = Integer.parseInt(request.getParameter("stock_id"));
            Connection conn = null;
            PreparedStatement pstmt = null;
            
            try {
                Class.forName("com.mysql.cj.jdbc.Driver");
                conn = DriverManager.getConnection(
                		  "jdbc:mysql://findmyflat-db-poc.mysql.database.azure.com:3306/mediconnect?useSSL=true&requireSSL=false",
                		  "fmfadmin",
                		  "@Azure#2025Db!"
                		);

                
                // Get medicine info before deleting for logging
                String infoSql = "SELECT m.medicine_name, ms.medicine_id, ms.batch_no, ms.quantity " +
                                "FROM medicine_stock ms " +
                                "JOIN medicines m ON ms.medicine_id = m.medicine_id " +
                                "WHERE ms.stock_id = ?";
                pstmt = conn.prepareStatement(infoSql);
                pstmt.setInt(1, stockId);
                ResultSet rs = pstmt.executeQuery();
                
                String medicineName = "";
                int medicineId = 0;
                String batchNo = "";
                int quantity = 0;
                
                if (rs.next()) {
                    medicineName = rs.getString("medicine_name");
                    medicineId = rs.getInt("medicine_id");
                    batchNo = rs.getString("batch_no");
                    quantity = rs.getInt("quantity");
                }
                rs.close();
                
                // Delete the stock
                String deleteSql = "DELETE FROM medicine_stock WHERE stock_id = ?";
                pstmt = conn.prepareStatement(deleteSql);
                pstmt.setInt(1, stockId);
                int rowsAffected = pstmt.executeUpdate();
                
                if (rowsAffected > 0) {
                    // Log the activity
                    logStockActivity(conn, session, "DELETE", medicineId, -quantity, batchNo);
                    
                    request.setAttribute("success", "Stock deleted successfully: " + medicineName + " (Batch: " + batchNo + ")");
                } else {
                    request.setAttribute("error", "Stock not found or already deleted");
                }
                
            } catch (Exception e) {
                e.printStackTrace();
                request.setAttribute("error", "Error deleting stock: " + e.getMessage());
            } finally {
                try { if (pstmt != null) pstmt.close(); } catch (Exception e) {}
                try { if (conn != null) conn.close(); } catch (Exception e) {}
            }
            
            request.getRequestDispatcher("pharmacy_dashboard.jsp").forward(request, response);
        }
    }
    
    private void logStockActivity(Connection conn, HttpSession session, String action, 
                                  int medicineId, int quantity, String batchNo) throws Exception {
        
        Integer pharmacistId = (Integer) session.getAttribute("pharmacist_id");
        String pharmacistName = (String) session.getAttribute("name");
        
        if (pharmacistId == null) return;
        
        String activity = "";
        switch (action) {
            case "NEW_BATCH":
                activity = pharmacistName + " added new batch: " + batchNo + " (" + quantity + " units)";
                break;
            case "ADD_TO_EXISTING":
                activity = pharmacistName + " added " + quantity + " units to batch: " + batchNo;
                break;
            case "UPDATE":
                activity = pharmacistName + " updated batch: " + batchNo;
                break;
            case "ADD_QUANTITY":
                activity = pharmacistName + " added " + quantity + " units to batch: " + batchNo;
                break;
            case "DELETE":
                activity = pharmacistName + " deleted batch: " + batchNo + " (" + (-quantity) + " units)";
                break;
        }
        
        // Insert into activity log (you need to create this table)
        String logSql = "INSERT INTO stock_activity_log (pharmacist_id, medicine_id, activity, timestamp) " +
                       "VALUES (?, ?, ?, NOW())";
        PreparedStatement pstmt = conn.prepareStatement(logSql);
        pstmt.setInt(1, pharmacistId);
        pstmt.setInt(2, medicineId);
        pstmt.setString(3, activity);
        pstmt.executeUpdate();
        pstmt.close();
    }
}