package com.hospital.mobile;

import java.io.IOException;
import java.io.PrintWriter;
import java.sql.*;
import java.text.SimpleDateFormat;
import java.util.*;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import org.json.JSONArray;
import org.json.JSONObject;

import com.hospital.util.DBConnection;

@WebServlet("/api/mobile/room/*")
public class RoomAllocationApi extends HttpServlet {

    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        PrintWriter out = response.getWriter();
        JSONObject result = new JSONObject();
        
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        
        try {
            String userIdStr = request.getParameter("userId");
            String action = request.getParameter("action");
            
            System.out.println("GET Request - Action: " + action + ", UserId: " + userIdStr);
            
            if (userIdStr == null || userIdStr.isEmpty()) {
                result.put("success", false);
                result.put("message", "User ID is required");
                out.print(result.toString());
                return;
            }
            
            int userId = Integer.parseInt(userIdStr);
            
            // Handle receptionistInfo action
            if ("receptionistInfo".equals(action)) {
                conn = DBConnection.getConnection();
                
                // Fix: Check actual column names in your users table
                String userQuery = "SELECT u.id, u.name, u.role, " +
                        "h.id AS hospital_id, h.name AS hospital_name " +
                        "FROM users u " +
                        "LEFT JOIN hospitals h ON h.admin_id = (SELECT admin_id FROM hospitals LIMIT 1) " +
                        "WHERE u.id = ?";                
                ps = conn.prepareStatement(userQuery);
                ps.setInt(1, userId);
                rs = ps.executeQuery();
                
                if (rs.next()) {
                    result.put("success", true);
                    result.put("receptionistName", rs.getString("name") != null ? rs.getString("name") : "Receptionist");
                    result.put("hospitalName", rs.getString("hospital_name") != null ? rs.getString("hospital_name") : "Hospital");
                    result.put("hospitalId", rs.getInt("hospital_id"));
                    result.put("userId", userId);
                } else {
                    result.put("success", false);
                    result.put("message", "User not found");
                }
                
                out.print(result.toString());
                return;
            }
            
            // For other actions, need hospitalId
            String hospitalIdStr = request.getParameter("hospitalId");
            if (hospitalIdStr == null || hospitalIdStr.isEmpty()) {
                result.put("success", false);
                result.put("message", "Hospital ID is required");
                out.print(result.toString());
                return;
            }
            
            int hospitalId = Integer.parseInt(hospitalIdStr);
            
            // Route to appropriate action
            switch(action) {
                case "dashboard":
                    getDashboardData(conn, hospitalId, out);
                    break;
                case "rooms":
                    getRooms(conn, hospitalId, out);
                    break;
                case "currentBookings":
                    getCurrentBookings(conn, hospitalId, out);
                    break;
                case "recentCheckouts":
                    getRecentCheckouts(conn, hospitalId, out);
                    break;
                case "availablePatients":
                    getAvailablePatients(conn, hospitalId, out);
                    break;
                case "bookingDetails":
                    int allocationId = Integer.parseInt(request.getParameter("allocationId"));
                    getBookingDetails(conn, allocationId, out);
                    break;
                default:
                    result.put("success", false);
                    result.put("message", "Invalid action: " + action);
                    out.print(result.toString());
            }
            
        } catch (Exception e) {
            e.printStackTrace();
            result.put("success", false);
            result.put("message", "Server error: " + e.getMessage());
            out.print(result.toString());
        } finally {
            closeResources(rs, ps, conn);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        PrintWriter out = response.getWriter();
        JSONObject result = new JSONObject();
        
        try {
            String action = request.getParameter("action");
            String userIdStr = request.getParameter("userId");
            
            System.out.println("POST Request - Action: " + action + ", UserId: " + userIdStr);
            
            if (userIdStr == null || userIdStr.isEmpty()) {
                result.put("success", false);
                result.put("message", "User ID is required");
                out.print(result.toString());
                return;
            }
            
            int userId = Integer.parseInt(userIdStr);
            
            // Route to appropriate POST action
            switch(action) {
                case "bookRoom":
                    bookRoom(request, userId, out);
                    break;
                case "checkout":
                    checkoutPatient(request, userId, out);
                    break;
                case "markCleaning":
                    updateBookingStatus(request, "CLEANING", out);
                    break;
                case "markOccupied":
                    updateBookingStatus(request, "OCCUPIED", out);
                    break;
                default:
                    result.put("success", false);
                    result.put("message", "Invalid action: " + action);
                    out.print(result.toString());
            }
            
        } catch (Exception e) {
            e.printStackTrace();
            result.put("success", false);
            result.put("message", "Server error: " + e.getMessage());
            out.print(result.toString());
        }
    }

    /**
     * Get dashboard statistics
     */
    private void getDashboardData(Connection conn, int hospitalId, PrintWriter out) throws SQLException {
        JSONObject result = new JSONObject();
        JSONObject stats = new JSONObject();
        
        conn = DBConnection.getConnection();
        
        String sql =
        		"SELECT " +
        		"COALESCE(SUM(r.bed_count),0) AS total_beds, " +
        		"COALESCE(COUNT(CASE WHEN ra.status='OCCUPIED' THEN 1 END),0) AS occupied_beds, " +
        		"COALESCE(COUNT(CASE WHEN ra.status='CLEANING' THEN 1 END),0) AS cleaning_beds, " +
        		"COALESCE(SUM(CASE WHEN ra.status='OCCUPIED' THEN r.charge_per_day ELSE 0 END),0) AS daily_revenue " +
        		"FROM rooms r " +
        		"LEFT JOIN room_allocation ra " +
        		"ON r.room_id = ra.room_id AND ra.vacated_at IS NULL " +
        		"WHERE r.hospital_id = ?";
        
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, hospitalId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    int totalBeds = rs.getInt("total_beds");
                    int occupiedBeds = rs.getInt("occupied_beds");
                    int cleaningBeds = rs.getInt("cleaning_beds");
                    int availableBeds = totalBeds - occupiedBeds - cleaningBeds;
                    double dailyRevenue = rs.getDouble("daily_revenue");
                    
                    stats.put("totalBeds", totalBeds);
                    stats.put("occupiedBeds", occupiedBeds);
                    stats.put("availableBeds", availableBeds < 0 ? 0 : availableBeds);
                    stats.put("cleaningBeds", cleaningBeds);
                    stats.put("dailyRevenue", dailyRevenue);
                    
                    // Calculate percentages
                    double occupancyRate = totalBeds > 0 ? (occupiedBeds * 100.0) / totalBeds : 0;
                    double availabilityRate = totalBeds > 0 ? (availableBeds * 100.0) / totalBeds : 0;
                    double cleaningRate = totalBeds > 0 ? (cleaningBeds * 100.0) / totalBeds : 0;
                    
                    stats.put("occupancyRate", Math.round(occupancyRate * 10) / 10.0);
                    stats.put("availabilityRate", Math.round(availabilityRate * 10) / 10.0);
                    stats.put("cleaningRate", Math.round(cleaningRate * 10) / 10.0);
                }
            }
        }
        
        result.put("success", true);
        result.put("stats", stats);
        out.print(result.toString());
    }

    /**
     * Get all rooms with their current status
     */
    private void getRooms(Connection conn, int hospitalId, PrintWriter out) throws SQLException {
        JSONObject result = new JSONObject();
        JSONArray rooms = new JSONArray();
        
        conn = DBConnection.getConnection();
        
        String sql = "SELECT r.*, " +
                    "COALESCE(COUNT(ra.room_id), 0) as occupied_beds, " +
                    "COALESCE(SUM(CASE WHEN ra.status = 'CLEANING' THEN 1 ELSE 0 END), 0) as cleaning_beds " +
                    "FROM rooms r " +
                    "LEFT JOIN room_allocation ra ON r.room_id = ra.room_id AND ra.vacated_at IS NULL " +
                    "WHERE r.hospital_id = ? AND r.is_active = 1 " +
                    "GROUP BY r.room_id " +
                    "ORDER BY r.room_type, r.room_number";
        
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, hospitalId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    JSONObject room = new JSONObject();
                    int bedCount = rs.getInt("bed_count");
                    int occupied = rs.getInt("occupied_beds");
                    int cleaning = rs.getInt("cleaning_beds");
                    int available = bedCount - occupied - cleaning;
                    
                    room.put("roomId", rs.getInt("room_id"));
                    room.put("roomNumber", rs.getString("room_number"));
                    room.put("roomType", rs.getString("room_type"));
                    room.put("floor", rs.getString("floor"));
                    room.put("bedCount", bedCount);
                    room.put("availableBeds", Math.max(0, available));
                    room.put("occupiedBeds", occupied);
                    room.put("cleaningBeds", cleaning);
                    room.put("chargePerDay", rs.getDouble("charge_per_day"));
                    
                    // Determine room status
                    if (occupied >= bedCount) {
                        room.put("status", "FULL");
                    } else if (occupied > 0) {
                        room.put("status", "PARTIAL");
                    } else {
                        room.put("status", "AVAILABLE");
                    }
                    
                    rooms.put(room);
                }
            }
        }
        
        result.put("success", true);
        result.put("rooms", rooms);
        out.print(result.toString());
    }

    /**
     * Get current active bookings
     */
    private void getCurrentBookings(Connection conn, int hospitalId, PrintWriter out) throws SQLException {
        JSONObject result = new JSONObject();
        JSONArray bookings = new JSONArray();
        
        conn = DBConnection.getConnection();
        
        String sql = "SELECT ra.*, r.room_number, r.room_type, r.floor, r.charge_per_day, " +
                    "p.name as patient_name, p.age, p.gender, p.contact, " +
                    "u.name as handled_by_name " +
                    "FROM room_allocation ra " +
                    "JOIN rooms r ON ra.room_id = r.room_id " +
                    "JOIN patients p ON ra.patient_id = p.id " +
                    "LEFT JOIN users u ON ra.handled_by = u.id " +
                    "WHERE r.hospital_id = ? AND ra.vacated_at IS NULL " +
                    "ORDER BY ra.assigned_at DESC";
        
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, hospitalId);
            try (ResultSet rs = ps.executeQuery()) {
                SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss");
                
                while (rs.next()) {
                    JSONObject booking = new JSONObject();
                    booking.put("allocationId", rs.getInt("allocation_id"));
                    booking.put("roomId", rs.getInt("room_id"));
                    booking.put("roomNumber", rs.getString("room_number"));
                    booking.put("roomType", rs.getString("room_type"));
                    booking.put("floor", rs.getString("floor"));
                    booking.put("bedNumber", rs.getInt("bed_number"));
                    booking.put("chargePerDay", rs.getDouble("charge_per_day"));
                    booking.put("patientId", rs.getInt("patient_id"));
                    booking.put("patientName", rs.getString("patient_name"));
                    booking.put("age", rs.getInt("age"));
                    booking.put("gender", rs.getString("gender"));
                    booking.put("contact", rs.getString("contact"));
                    booking.put("assignedAt", rs.getTimestamp("assigned_at") != null ? 
                        sdf.format(rs.getTimestamp("assigned_at")) : null);
                    booking.put("status", rs.getString("status"));
                    booking.put("handledBy", rs.getString("handled_by_name"));
                    
                    bookings.put(booking);
                }
            }
        }
        
        result.put("success", true);
        result.put("bookings", bookings);
        out.print(result.toString());
    }

    /**
     * Get recent checkouts (last 7 days)
     */
    private void getRecentCheckouts(Connection conn, int hospitalId, PrintWriter out) throws SQLException {
        JSONObject result = new JSONObject();
        JSONArray checkouts = new JSONArray();
        
        conn = DBConnection.getConnection();
        
        String sql = "SELECT ra.*, r.room_number, r.room_type, " +
                    "p.name as patient_name, p.age, p.gender " +
                    "FROM room_allocation ra " +
                    "JOIN rooms r ON ra.room_id = r.room_id " +
                    "JOIN patients p ON ra.patient_id = p.id " +
                    "WHERE r.hospital_id = ? AND ra.vacated_at IS NOT NULL " +
                    "AND ra.vacated_at >= DATE_SUB(NOW(), INTERVAL 7 DAY) " +
                    "ORDER BY ra.vacated_at DESC LIMIT 20";
        
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, hospitalId);
            try (ResultSet rs = ps.executeQuery()) {
                SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss");
                
                while (rs.next()) {
                    JSONObject checkout = new JSONObject();
                    checkout.put("allocationId", rs.getInt("allocation_id"));
                    checkout.put("roomNumber", rs.getString("room_number"));
                    checkout.put("roomType", rs.getString("room_type"));
                    checkout.put("bedNumber", rs.getInt("bed_number"));
                    checkout.put("patientName", rs.getString("patient_name"));
                    checkout.put("age", rs.getInt("age"));
                    checkout.put("gender", rs.getString("gender"));
                    checkout.put("assignedAt", rs.getTimestamp("assigned_at") != null ? 
                        sdf.format(rs.getTimestamp("assigned_at")) : null);
                    checkout.put("vacatedAt", rs.getTimestamp("vacated_at") != null ? 
                        sdf.format(rs.getTimestamp("vacated_at")) : null);
                    
                    checkouts.put(checkout);
                }
            }
        }
        
        result.put("success", true);
        result.put("checkouts", checkouts);
        out.print(result.toString());
    }

    /**
     * Get patients not currently allocated to any room
     */
    private void getAvailablePatients(Connection conn, int hospitalId, PrintWriter out) throws SQLException {
        JSONObject result = new JSONObject();
        JSONArray patients = new JSONArray();
        
        conn = DBConnection.getConnection();
        
        String sql = "SELECT id, name, age, gender, contact, email " +
                    "FROM patients " +
                    "WHERE id NOT IN ( " +
                    "  SELECT DISTINCT patient_id FROM room_allocation WHERE vacated_at IS NULL " +
                    ") " +
                    "ORDER BY name";
        
        try (PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            
            while (rs.next()) {
                JSONObject patient = new JSONObject();
                patient.put("id", rs.getInt("id"));
                patient.put("name", rs.getString("name"));
                patient.put("age", rs.getInt("age"));
                patient.put("gender", rs.getString("gender"));
                patient.put("contact", rs.getString("contact"));
                patient.put("email", rs.getString("email") != null ? rs.getString("email") : "");
                patients.put(patient);
            }
        }
        
        result.put("success", true);
        result.put("patients", patients);
        out.print(result.toString());
    }

    /**
     * Get detailed booking information
     */
    private void getBookingDetails(Connection conn, int allocationId, PrintWriter out) throws SQLException {
        JSONObject result = new JSONObject();
        
        conn = DBConnection.getConnection();
        
        String sql = "SELECT ra.*, r.room_number, r.room_type, r.floor, r.charge_per_day, " +
                    "p.name as patient_name, p.age, p.gender, p.contact, p.email, " +
                    "u.name as handled_by_name " +
                    "FROM room_allocation ra " +
                    "JOIN rooms r ON ra.room_id = r.room_id " +
                    "JOIN patients p ON ra.patient_id = p.id " +
                    "LEFT JOIN users u ON ra.handled_by = u.id " +
                    "WHERE ra.allocation_id = ?";
        
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, allocationId);
            try (ResultSet rs = ps.executeQuery()) {
                SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd'T'HH:mm");
                
                if (rs.next()) {
                    result.put("success", true);
                    result.put("allocationId", rs.getInt("allocation_id"));
                    result.put("roomId", rs.getInt("room_id"));
                    result.put("roomNumber", rs.getString("room_number"));
                    result.put("roomType", rs.getString("room_type"));
                    result.put("floor", rs.getString("floor"));
                    result.put("bedNumber", rs.getInt("bed_number"));
                    result.put("chargePerDay", rs.getDouble("charge_per_day"));
                    result.put("patientId", rs.getInt("patient_id"));
                    result.put("patientName", rs.getString("patient_name"));
                    result.put("age", rs.getInt("age"));
                    result.put("gender", rs.getString("gender"));
                    result.put("contact", rs.getString("contact"));
                    result.put("email", rs.getString("email"));
                    result.put("assignedAt", rs.getTimestamp("assigned_at") != null ? 
                        sdf.format(rs.getTimestamp("assigned_at")) : null);
                    result.put("status", rs.getString("status"));
                    result.put("handledBy", rs.getString("handled_by_name"));
                } else {
                    result.put("success", false);
                    result.put("message", "Booking not found");
                }
            }
        }
        
        out.print(result.toString());
    }

    /**
     * Book a room for a patient
     */
    private void bookRoom(HttpServletRequest request, int userId, PrintWriter out) throws Exception {
        JSONObject result = new JSONObject();
        Connection conn = null;
        
        try {
            int roomId = Integer.parseInt(request.getParameter("roomId"));
            int bedNumber = Integer.parseInt(request.getParameter("bedNumber"));
            int patientId = Integer.parseInt(request.getParameter("patientId"));
            int handledBy = userId;
            String paymentMethod = request.getParameter("paymentMethod");
            
            conn = DBConnection.getConnection();
            conn.setAutoCommit(false);
            
            // Lock the bed to prevent double booking
            String lockSql = "SELECT allocation_id FROM room_allocation " +
                            "WHERE room_id = ? AND bed_number = ? AND vacated_at IS NULL FOR UPDATE";
            try (PreparedStatement lockPs = conn.prepareStatement(lockSql)) {
                lockPs.setInt(1, roomId);
                lockPs.setInt(2, bedNumber);
                try (ResultSet rs = lockPs.executeQuery()) {
                    if (rs.next()) {
                        conn.rollback();
                        result.put("success", false);
                        result.put("message", "Bed is already occupied");
                        out.print(result.toString());
                        return;
                    }
                }
            }
            
            // Insert new allocation
            String insertSql = "INSERT INTO room_allocation " +
                              "(room_id, bed_number, patient_id, status, handled_by, assigned_at) " +
                              "VALUES (?, ?, ?, 'OCCUPIED', ?, NOW())";
            
            try (PreparedStatement insertPs = conn.prepareStatement(insertSql, Statement.RETURN_GENERATED_KEYS)) {
                insertPs.setInt(1, roomId);
                insertPs.setInt(2, bedNumber);
                insertPs.setInt(3, patientId);
                insertPs.setInt(4, handledBy);
                
                int affected = insertPs.executeUpdate();
                
                if (affected > 0) {
                    try (ResultSet keys = insertPs.getGeneratedKeys()) {
                        if (keys.next()) {
                            int allocationId = keys.getInt(1);
                            
                            // Update room status if needed
                            updateRoomStatus(conn, roomId);
                            
                            conn.commit();
                            
                            result.put("success", true);
                            result.put("message", "Room booked successfully");
                            result.put("allocationId", allocationId);
                        }
                    }
                } else {
                    conn.rollback();
                    result.put("success", false);
                    result.put("message", "Failed to book room");
                }
            }
            
        } catch (Exception e) {
            if (conn != null) {
                try {
                    conn.rollback();
                } catch (SQLException ex) {
                    ex.printStackTrace();
                }
            }
            throw e;
        } finally {
            if (conn != null) {
                try {
                    conn.setAutoCommit(true);
                    conn.close();
                } catch (SQLException e) {
                    e.printStackTrace();
                }
            }
        }
        
        out.print(result.toString());
    }

    /**
     * Checkout a patient and generate bill
     */
    private void checkoutPatient(HttpServletRequest request, int userId, PrintWriter out) throws Exception {
        JSONObject result = new JSONObject();
        Connection conn = null;
        
        try {
            int allocationId = Integer.parseInt(request.getParameter("allocationId"));
            String checkoutDateStr = request.getParameter("checkoutDate");
            double discountPercent = Double.parseDouble(request.getParameter("discountPercent"));
            double taxPercent = Double.parseDouble(request.getParameter("taxPercent"));
            String paymentMethod = request.getParameter("paymentMethod");
            String notes = request.getParameter("notes");
            
            conn = DBConnection.getConnection();
            conn.setAutoCommit(false);
            
            // Get allocation details
            String selectSql = "SELECT ra.*, r.charge_per_day, r.room_id, p.id as patient_id, " +
                              "p.name as patient_name, r.room_number, r.room_type " +
                              "FROM room_allocation ra " +
                              "JOIN rooms r ON ra.room_id = r.room_id " +
                              "JOIN patients p ON ra.patient_id = p.id " +
                              "WHERE ra.allocation_id = ? AND ra.vacated_at IS NULL FOR UPDATE";
            
            Timestamp assignedAt = null;
            double chargePerDay = 0;
            int roomId = 0;
            int patientId = 0;
            String patientName = "";
            String roomNumber = "";
            String roomType = "";
            
            try (PreparedStatement selectPs = conn.prepareStatement(selectSql)) {
                selectPs.setInt(1, allocationId);
                try (ResultSet rs = selectPs.executeQuery()) {
                    if (!rs.next()) {
                        conn.rollback();
                        result.put("success", false);
                        result.put("message", "Booking not found or already checked out");
                        out.print(result.toString());
                        return;
                    }
                    
                    assignedAt = rs.getTimestamp("assigned_at");
                    chargePerDay = rs.getDouble("charge_per_day");
                    roomId = rs.getInt("room_id");
                    patientId = rs.getInt("patient_id");
                    patientName = rs.getString("patient_name");
                    roomNumber = rs.getString("room_number");
                    roomType = rs.getString("room_type");
                }
            }
            
            // Parse checkout date
            SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd'T'HH:mm");
            java.util.Date parsedDate = sdf.parse(checkoutDateStr);
            Timestamp checkoutDate = new Timestamp(parsedDate.getTime());
            
            // Calculate days stayed
            long diffMillis = checkoutDate.getTime() - assignedAt.getTime();
            long days = diffMillis / (1000 * 60 * 60 * 24);
            if (diffMillis % (1000 * 60 * 60 * 24) > 0) {
                days++;
            }
            if (days < 1) days = 1;
            
            // Calculate billing amounts
            double subtotal = chargePerDay * days;
            double discountAmount = subtotal * (discountPercent / 100);
            double taxableAmount = subtotal - discountAmount;
            double taxAmount = taxableAmount * (taxPercent / 100);
            double totalAmount = taxableAmount + taxAmount;
            
            // Update allocation
            String updateSql =
            	    "UPDATE room_allocation SET " +
            	    "vacated_at = ?, " +
            	    "status = 'CHECKED_OUT' " +
            	    "WHERE allocation_id = ?";
            
            try (PreparedStatement updatePs = conn.prepareStatement(updateSql)) {
            	updatePs.setTimestamp(1, checkoutDate);
            	updatePs.setInt(2, allocationId);
            	updatePs.executeUpdate();
            }
            
            // Insert into billing table
            String billingSql = "INSERT INTO room_transactions " +
                               "(allocation_id, patient_id, room_id, check_in_date, check_out_date, " +
                               "total_days, daily_rate, subtotal, tax_percent, tax_amount, " +
                               "discount_percent, discount_amount, total_amount, payment_method, " +
                               "transaction_notes, handled_by, payment_status) " +
                               "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 'PAID')";
            
            try (PreparedStatement billingPs = conn.prepareStatement(billingSql)) {
                billingPs.setInt(1, allocationId);
                billingPs.setInt(2, patientId);
                billingPs.setInt(3, roomId);
                billingPs.setTimestamp(4, assignedAt);
                billingPs.setTimestamp(5, checkoutDate);
                billingPs.setLong(6, days);
                billingPs.setDouble(7, chargePerDay);
                billingPs.setDouble(8, subtotal);
                billingPs.setDouble(9, taxPercent);
                billingPs.setDouble(10, taxAmount);
                billingPs.setDouble(11, discountPercent);
                billingPs.setDouble(12, discountAmount);
                billingPs.setDouble(13, totalAmount);
                billingPs.setString(14, paymentMethod);
                billingPs.setString(15, notes);
                billingPs.setInt(16, userId);
                billingPs.executeUpdate();
            }
            
            // Update room status
            updateRoomStatus(conn, roomId);
            
            conn.commit();
            
            // Prepare response
            result.put("success", true);
            result.put("message", "Checkout completed successfully");
            result.put("totalAmount", totalAmount);
            result.put("subtotal", subtotal);
            result.put("taxAmount", taxAmount);
            result.put("discountAmount", discountAmount);
            result.put("days", days);
            result.put("patientName", patientName);
            result.put("roomNumber", roomNumber);
            result.put("roomType", roomType);
            
        } catch (Exception e) {
            if (conn != null) {
                try {
                    conn.rollback();
                } catch (SQLException ex) {
                    ex.printStackTrace();
                }
            }
            throw e;
        } finally {
            if (conn != null) {
                try {
                    conn.setAutoCommit(true);
                    conn.close();
                } catch (SQLException e) {
                    e.printStackTrace();
                }
            }
        }
        
        out.print(result.toString());
    }

    /**
     * Update booking status (CLEANING/OCCUPIED)
     */
    private void updateBookingStatus(HttpServletRequest request, String status, PrintWriter out) throws Exception {
        JSONObject result = new JSONObject();
        
        int allocationId = Integer.parseInt(request.getParameter("allocationId"));
        
        String sql = "UPDATE room_allocation SET status = ? WHERE allocation_id = ?";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            ps.setString(1, status);
            ps.setInt(2, allocationId);
            
            int updated = ps.executeUpdate();
            
            if (updated > 0) {
                // Get room_id to update room status
                String roomSql = "SELECT room_id FROM room_allocation WHERE allocation_id = ?";
                try (PreparedStatement roomPs = conn.prepareStatement(roomSql)) {
                    roomPs.setInt(1, allocationId);
                    try (ResultSet rs = roomPs.executeQuery()) {
                        if (rs.next()) {
                            updateRoomStatus(conn, rs.getInt("room_id"));
                        }
                    }
                }
                
                result.put("success", true);
                result.put("message", "Status updated to " + status);
            } else {
                result.put("success", false);
                result.put("message", "Failed to update status");
            }
        }
        
        out.print(result.toString());
    }

    /**
     * Update room active status based on allocations
     */
    private void updateRoomStatus(Connection conn, int roomId) throws SQLException {
        
        
        
    }

    /**
     * Close database resources
     */
    private void closeResources(ResultSet rs, PreparedStatement ps, Connection conn) {
        try {
            if (rs != null) rs.close();
            if (ps != null) ps.close();
            if (conn != null) conn.close();
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }
}