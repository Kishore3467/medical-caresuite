package com.hospital.controller;

import com.hospital.util.DBConnection;
import org.json.JSONObject;
import javax.servlet.*;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.*;
import java.sql.*;
import java.time.*;
import java.time.temporal.ChronoUnit;
import java.text.SimpleDateFormat;

@WebServlet("/CheckoutServlet")
public class CheckoutServlet extends HttpServlet {
    
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        response.setContentType("application/json");
        PrintWriter out = response.getWriter();
        JSONObject jsonResponse = new JSONObject();
        
        HttpSession session = request.getSession();
        Integer receptionistId = (Integer) session.getAttribute("user_id");
        Integer hospitalId = (Integer) session.getAttribute("hospital_id");
        
        if (receptionistId == null || hospitalId == null) {
            jsonResponse.put("success", false);
            jsonResponse.put("message", "Session expired. Please login again.");
            out.print(jsonResponse.toString());
            return;
        }
        
        String allocationId = request.getParameter("allocation_id");
        String discountPercent = request.getParameter("discount_percent");
        String taxPercent = request.getParameter("tax_percent");
        String paymentMethod = request.getParameter("payment_method");
        String paymentReference = request.getParameter("payment_reference");
        String notes = request.getParameter("notes");
        String checkOutDateStr = request.getParameter("checkout_date");
        
        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        
        try {
            con = DBConnection.getConnection();
            con.setAutoCommit(false); // Start transaction
            
            // 1. Get allocation details with patient and room info
            String allocationQuery = 
                "SELECT ra.*, r.charge_per_day, r.room_number, r.room_type, " +
                "p.name as patient_name, p.id as patient_id, p.age, p.gender, p.contact, " +
                "p.email, u.name as handled_by_name " +
                "FROM room_allocation ra " +
                "JOIN rooms r ON ra.room_id = r.room_id " +
                "JOIN patients p ON ra.patient_id = p.id " +
                "LEFT JOIN users u ON ra.handled_by = u.id " +
                "WHERE ra.allocation_id = ? AND ra.vacated_at IS NULL " +
                "AND r.hospital_id = ?";
            
            ps = con.prepareStatement(allocationQuery);
            ps.setInt(1, Integer.parseInt(allocationId));
            ps.setInt(2, hospitalId);
            rs = ps.executeQuery();
            
            if (!rs.next()) {
                jsonResponse.put("success", false);
                jsonResponse.put("message", "Invalid allocation or already checked out");
                out.print(jsonResponse.toString());
                return;
            }
            
            // Get allocation details
            Timestamp checkIn = rs.getTimestamp("assigned_at");
            double dailyRate = rs.getDouble("charge_per_day");
            int patientId = rs.getInt("patient_id");
            int roomId = rs.getInt("room_id");
            String patientName = rs.getString("patient_name");
            String roomNumber = rs.getString("room_number");
            String roomType = rs.getString("room_type");
            
            rs.close();
            ps.close();
            
            // Parse check-out date
            SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd'T'HH:mm");
            java.util.Date checkOutUtilDate = sdf.parse(checkOutDateStr);
            Timestamp checkOut = new Timestamp(checkOutUtilDate.getTime());
            
            // Calculate total days (rounded up)
            long diffHours = ChronoUnit.HOURS.between(
                checkIn.toLocalDateTime(), checkOut.toLocalDateTime()
            );
            int totalDays = (int) Math.ceil(diffHours / 24.0);
            if (totalDays < 1) totalDays = 1;
            
            // Calculate billing
            double subtotal = dailyRate * totalDays;
            double discount = Double.parseDouble(discountPercent);
            double discountAmount = subtotal * (discount / 100);
            double tax = Double.parseDouble(taxPercent);
            double taxableAmount = subtotal - discountAmount;
            double taxAmount = taxableAmount * (tax / 100);
            double totalAmount = taxableAmount + taxAmount;
            
            // 2. Insert into room_transactions
            String transactionQuery = 
                "INSERT INTO room_transactions (" +
                "allocation_id, patient_id, room_id, check_in_date, check_out_date, " +
                "total_days, daily_rate, subtotal, tax_percent, tax_amount, " +
                "discount_percent, discount_amount, total_amount, payment_status, " +
                "payment_method, payment_reference, transaction_notes, handled_by) " +
                "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
            
            ps = con.prepareStatement(transactionQuery, Statement.RETURN_GENERATED_KEYS);
            ps.setInt(1, Integer.parseInt(allocationId));
            ps.setInt(2, patientId);
            ps.setInt(3, roomId);
            ps.setTimestamp(4, checkIn);
            ps.setTimestamp(5, checkOut);
            ps.setInt(6, totalDays);
            ps.setDouble(7, dailyRate);
            ps.setDouble(8, subtotal);
            ps.setDouble(9, tax);
            ps.setDouble(10, taxAmount);
            ps.setDouble(11, discount);
            ps.setDouble(12, discountAmount);
            ps.setDouble(13, totalAmount);
            ps.setString(14, "PAID");
            ps.setString(15, paymentMethod);
            ps.setString(16, paymentReference);
            ps.setString(17, notes);
            ps.setInt(18, receptionistId);
            
            int affectedRows = ps.executeUpdate();
            
            if (affectedRows == 0) {
                con.rollback();
                jsonResponse.put("success", false);
                jsonResponse.put("message", "Failed to create transaction");
                out.print(jsonResponse.toString());
                return;
            }
            
            // Get generated transaction ID
            int transactionId = 0;
            rs = ps.getGeneratedKeys();
            if (rs.next()) {
                transactionId = rs.getInt(1);
            }
            rs.close();
            ps.close();
            
            // 3. Update room_allocation to mark as vacated
            String updateAllocationQuery = 
                "UPDATE room_allocation SET vacated_at = ?, status = 'CHECKED_OUT' " +
                "WHERE allocation_id = ?";
            
            ps = con.prepareStatement(updateAllocationQuery);
            ps.setTimestamp(1, checkOut);
            ps.setInt(2, Integer.parseInt(allocationId));
            ps.executeUpdate();
            ps.close();
            
            // 4. Update room status if all beds are vacated
            String roomStatusQuery = 
                "UPDATE rooms r " +
                "SET is_active = CASE " +
                "    WHEN (SELECT COUNT(*) FROM room_allocation ra " +
                "           WHERE ra.room_id = r.room_id AND ra.vacated_at IS NULL) = 0 " +
                "    THEN 1 ELSE 0 END " +
                "WHERE r.room_id = ?";
            
            ps = con.prepareStatement(roomStatusQuery);
            ps.setInt(1, roomId);
            ps.executeUpdate();
            
            con.commit(); // Commit transaction
            
            // Prepare success response
            jsonResponse.put("success", true);
            jsonResponse.put("message", "Checkout completed successfully");
            jsonResponse.put("transaction_id", transactionId);
            jsonResponse.put("patient_name", patientName);
            jsonResponse.put("room_number", roomNumber);
            jsonResponse.put("room_type", roomType);
            jsonResponse.put("check_in", checkIn.toString());
            jsonResponse.put("check_out", checkOut.toString());
            jsonResponse.put("total_days", totalDays);
            jsonResponse.put("daily_rate", dailyRate);
            jsonResponse.put("subtotal", subtotal);
            jsonResponse.put("tax_percent", tax);
            jsonResponse.put("tax_amount", taxAmount);
            jsonResponse.put("discount_percent", discount);
            jsonResponse.put("discount_amount", discountAmount);
            jsonResponse.put("total_amount", totalAmount);
            jsonResponse.put("payment_method", paymentMethod);
            
            out.print(jsonResponse.toString());
            
        } catch (Exception e) {
            try {
                if (con != null) con.rollback();
            } catch (SQLException ex) {
                ex.printStackTrace();
            }
            e.printStackTrace();
            jsonResponse.put("success", false);
            jsonResponse.put("message", "Error: " + e.getMessage());
            out.print(jsonResponse.toString());
        } finally {
            try {
                if (rs != null) rs.close();
                if (ps != null) ps.close();
                if (con != null) {
                    con.setAutoCommit(true);
                    con.close();
                }
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
    }
}