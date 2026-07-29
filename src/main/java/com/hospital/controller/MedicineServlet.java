package com.hospital.controller;

import java.io.IOException;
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

@WebServlet("/MedicineServlet")
public class MedicineServlet extends HttpServlet {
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
                // Get form parameters
                int pharmacyId = Integer.parseInt(request.getParameter("pharmacy_id"));
                String medicineName = request.getParameter("medicine_name");
                String category = request.getParameter("category");
                String manufacturer = request.getParameter("manufacturer");
                String genericName = request.getParameter("generic_name");
                double price = Double.parseDouble(request.getParameter("price"));
                String expiryDate = request.getParameter("expiry_date");
                String status = request.getParameter("status");
                String dosageForm = request.getParameter("dosage_form");
                String storage = request.getParameter("storage");
                String prescriptionRequired = request.getParameter("prescription_required");
                String description = request.getParameter("description");
                
                
                // Check if medicine already exists
                String checkSql = "SELECT medicine_id FROM medicines WHERE pharmacy_id = ? AND medicine_name = ? AND manufacturer = ?";
                pstmt = conn.prepareStatement(checkSql);
                pstmt.setInt(1, pharmacyId);
                pstmt.setString(2, medicineName);
                pstmt.setString(3, manufacturer);
                rs = pstmt.executeQuery();
                
                if (rs.next()) {
                    request.setAttribute("error", "Medicine already exists in your pharmacy: " + medicineName + " by " + manufacturer);
                    request.getRequestDispatcher("add_medicine.jsp").forward(request, response);
                    return;
                }
                
                // Insert medicine
                String insertSql = "INSERT INTO medicines (pharmacy_id, medicine_name, category, manufacturer, " +
                                  "generic_name, price, expiry_date, status, dosage_form, storage_instructions, " +
                                  "prescription_required, description, pack_quantity, created_at) " +
                                  "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, NOW())";
                
                pstmt = conn.prepareStatement(insertSql, PreparedStatement.RETURN_GENERATED_KEYS);
                pstmt.setInt(1, pharmacyId);
                pstmt.setString(2, medicineName);
                pstmt.setString(3, category);
                pstmt.setString(4, manufacturer);
                pstmt.setString(5, genericName);
                pstmt.setDouble(6, price);
                pstmt.setString(7, expiryDate);
                pstmt.setString(8, status);
                pstmt.setString(9, dosageForm);
                pstmt.setString(10, storage);
                pstmt.setString(11, prescriptionRequired);
                pstmt.setString(12, description);
                Integer packQuantity = null;
                if (request.getParameter("pack_quantity") != null &&
                    !request.getParameter("pack_quantity").isEmpty()) {
                    packQuantity = Integer.parseInt(request.getParameter("pack_quantity"));
                }
                pstmt.setObject(13, packQuantity);

                
                int rowsAffected = pstmt.executeUpdate();
                
                if (rowsAffected > 0) {
                    // Get the generated medicine_id
                    rs = pstmt.getGeneratedKeys();
                    int medicineId = 0;
                    if (rs.next()) {
                        medicineId = rs.getInt(1);
                    }
                    
                    // Add initial stock if provided
                    String initialStock = request.getParameter("initial_stock");
                    String batchNo = request.getParameter("batch_no");
                    
                    if (initialStock != null && !initialStock.trim().isEmpty() && 
                        Integer.parseInt(initialStock) > 0) {
                        
                        if (batchNo == null || batchNo.trim().isEmpty()) {
                            // Generate default batch number
                            batchNo = "INIT-" + System.currentTimeMillis();
                        }
                        
                        String stockSql = "INSERT INTO medicine_stock (medicine_id, batch_no, quantity) VALUES (?, ?, ?)";
                        pstmt = conn.prepareStatement(stockSql);
                        pstmt.setInt(1, medicineId);
                        pstmt.setString(2, batchNo);
                        pstmt.setInt(3, Integer.parseInt(initialStock));
                        pstmt.executeUpdate();
                        
                        // Log activity
                        logMedicineActivity(conn, session, "CREATE_WITH_STOCK", medicineId, 
                                           medicineName + " created with initial stock of " + initialStock + " units");
                        
                        request.setAttribute("success", "Medicine '" + medicineName + "' added successfully with initial stock of " + initialStock + " units.");
                    } else {
                        // Log activity without stock
                        logMedicineActivity(conn, session, "CREATE", medicineId, 
                                           medicineName + " added to inventory");
                        
                        request.setAttribute("success", "Medicine '" + medicineName + "' added successfully. You can add stock from the stock management page.");
                    }
                    
                    // Check if "Save & Add Another" was clicked
                    String saveAndAdd = request.getParameter("save_and_add");
                    if ("true".equals(saveAndAdd)) {
                        response.sendRedirect("add_medicine.jsp?success=added");
                        return;
                    }
                    
                } else {
                    request.setAttribute("error", "Failed to add medicine. Please try again.");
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
        
        request.getRequestDispatcher("add_medicine.jsp").forward(request, response);
    }
    
    private void logMedicineActivity(Connection conn, HttpSession session, String action, 
                                     int medicineId, String description) throws Exception {
        
        Integer pharmacistId = (Integer) session.getAttribute("pharmacist_id");
        if (pharmacistId == null) return;
        
       
    }
}