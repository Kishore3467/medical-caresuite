package com.hospital.mobile;

import java.io.IOException;
import java.io.PrintWriter;
import java.sql.*;
import java.sql.Date;
import java.util.*;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import com.google.gson.Gson;
import com.google.gson.JsonObject;
import com.google.gson.JsonArray;
import com.hospital.util.DBConnection;

@WebServlet("/HospitalDashboardMobileServlet")
public class HospitalDashboardMobileServlet extends HttpServlet {
    
    private static final long serialVersionUID = 1L;
    private Gson gson = new Gson();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        PrintWriter out = response.getWriter();

        String hospitalId = request.getParameter("hospitalId");
        String action = request.getParameter("action");

        if (hospitalId == null || hospitalId.isEmpty()) {
            sendError(response, "Hospital ID is required");
            return;
        }

        int hId = Integer.parseInt(hospitalId);

        try {
            switch (action) {
                case "getStats":
                    handleGetStats(hId, out);
                    break;
                case "getDoctors":
                    handleGetDoctors(hId, out);
                    break;
                case "getNurses":
                    handleGetNurses(hId, out);
                    break;
                case "getReceptionists":
                    handleGetReceptionists(hId, out);
                    break;
                case "getPharmacists":
                    handleGetPharmacists(hId, out);
                    break;
                case "getPharmacies":
                    handleGetPharmacies(hId, out);
                    break;
                case "getMedicines":
                    handleGetMedicines(hId, out);
                    break;
                case "getLabs":
                    handleGetLabs(hId, out);
                    break;
                case "getLabStaff":
                    handleGetLabStaff(hId, out);
                    break;
                case "getLabTests":
                    handleGetLabTests(hId, out);
                    break;
                case "getLabRequests":
                    handleGetLabRequests(hId, out);
                    break;
                case "getRooms":
                    handleGetRooms(hId, out);
                    break;
                case "getAppointments":
                    handleGetAppointments(hId, out);
                    break;
                case "getLeaveRequests":
                    handleGetLeaveRequests(hId, out);
                    break;
                case "getSubscription":
                    handleGetSubscription(hId, out);
                    break;
                case "getHospital":
                    handleGetHospital(hId, out);
                    break;
                case "getSupportStaff":
                    handleGetSupportStaff(hId, out);
                    break;
                case "getRecentActivities":
                    handleGetRecentActivities(hId, out);
                    break;
                default:
                    sendError(response, "Invalid action");
            }
        } catch (Exception e) {
            e.printStackTrace();
            sendError(response, "Server error: " + e.getMessage());
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        PrintWriter out = response.getWriter();

        String action = request.getParameter("action");
        String hospitalId = request.getParameter("hospitalId");

        if (hospitalId == null || hospitalId.isEmpty()) {
            sendError(response, "Hospital ID is required");
            return;
        }

        int hId = Integer.parseInt(hospitalId);

        try {
            switch (action) {
                case "addStaff":
                    handleAddStaff(request, hId, out);
                    break;
                case "addPharmacy":
                    handleAddPharmacy(request, hId, out);
                    break;
                case "addLab":
                    handleAddLab(request, hId, out);
                    break;
                case "addLabTest":
                    handleAddLabTest(request, hId, out);
                    break;
                case "addRoom":
                    handleAddRoom(request, hId, out);
                    break;
                case "addAppointment":
                    handleAddAppointment(request, hId, out);
                    break;
                case "processLeave":
                    handleProcessLeave(request, out);
                    break;
                case "updateLabRequest":
                    handleUpdateLabRequest(request, out);
                    break;
                case "updateAppointment":
                    handleUpdateAppointment(request, out);
                    break;
                case "updateRoom":
                    handleUpdateRoom(request, out);
                    break;
                case "addSupportStaff":
                    handleAddSupportStaff(request, hId, out);
                    break;
                case "updateSupportStaff":
                    handleUpdateSupportStaff(request, out);
                    break;
                case "deleteSupportStaff":
                    handleDeleteSupportStaff(request, out);
                    break;
                case "updateHospital":
                    handleUpdateHospital(request, hId, out);
                    break;
                default:
                    sendError(response, "Invalid action");
            }
        } catch (Exception e) {
            e.printStackTrace();
            sendError(response, "Server error: " + e.getMessage());
        }
    }

    private void handleGetStats(int hospitalId, PrintWriter out) {
        JsonObject stats = new JsonObject();
        
        try (Connection con = DBConnection.getConnection()) {
            // Doctor count
            String sql = "SELECT COUNT(*) as count FROM doctors WHERE hospital_id = ?";
            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setInt(1, hospitalId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) stats.addProperty("totalDoctors", rs.getInt("count"));
                }
            }

            // Nurse count
            sql = "SELECT COUNT(*) as count FROM nurses WHERE hospital_id = ?";
            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setInt(1, hospitalId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) stats.addProperty("totalNurses", rs.getInt("count"));
                }
            }

            // Receptionist count
            sql = "SELECT COUNT(*) as count FROM receptionists WHERE hospital_id = ?";
            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setInt(1, hospitalId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) stats.addProperty("totalReceptionists", rs.getInt("count"));
                }
            }

            // Pharmacy count
            sql = "SELECT COUNT(*) as count FROM pharmacies WHERE hospital_id = ? AND status='active'";
            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setInt(1, hospitalId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) stats.addProperty("totalPharmacies", rs.getInt("count"));
                }
            }
         // Support Staff count
            sql = "SELECT COUNT(*) as count FROM support_staff WHERE hospital_id = ?";
            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setInt(1, hospitalId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) stats.addProperty("totalSupportStaff", rs.getInt("count"));
                }
            }

            // Lab count
            sql = "SELECT COUNT(*) as count FROM laboratories WHERE hospital_id = ? AND status='active'";
            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setInt(1, hospitalId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) stats.addProperty("totalLabs", rs.getInt("count"));
                }
            }

            // Room stats
            sql = "SELECT COUNT(*) as total_rooms, SUM(bed_count) as total_beds FROM rooms WHERE hospital_id = ?";
            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setInt(1, hospitalId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        stats.addProperty("totalRooms", rs.getInt("total_rooms"));
                        stats.addProperty("totalBeds", rs.getInt("total_beds"));
                        
                        // Calculate occupancy rate (occupied rooms)
                        int totalRooms = rs.getInt("total_rooms");
                        if (totalRooms > 0) {
                            String occSql = "SELECT COUNT(*) as occupied FROM rooms WHERE hospital_id = ? AND is_active = 0";
                            try (PreparedStatement occPs = con.prepareStatement(occSql)) {
                                occPs.setInt(1, hospitalId);
                                try (ResultSet occRs = occPs.executeQuery()) {
                                    if (occRs.next()) {
                                        int occupied = occRs.getInt("occupied");
                                        double occupancyRate = (double) occupied / totalRooms * 100;
                                        stats.addProperty("occupancyRate", Math.round(occupancyRate * 100.0) / 100.0);
                                    }
                                }
                            }
                        }
                    }
                }
            }

            // Today's appointments
            sql = "SELECT COUNT(*) as count FROM appointments WHERE hospital_id = ? AND DATE(appointment_date) = CURDATE()";
            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setInt(1, hospitalId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) stats.addProperty("todayAppointments", rs.getInt("count"));
                }
            }

            // Pending appointments
            sql = "SELECT COUNT(*) as count FROM appointments WHERE hospital_id = ? AND status = 'pending'";
            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setInt(1, hospitalId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) stats.addProperty("pendingAppointments", rs.getInt("count"));
                }
            }

            // Revenue (consultation fees from completed appointments)
            sql = "SELECT SUM(consultation_fee) as total_revenue FROM appointments " +
                  "WHERE hospital_id = ? AND status = 'completed' AND MONTH(appointment_date) = MONTH(CURDATE())";
            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setInt(1, hospitalId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) stats.addProperty("totalRevenue", rs.getDouble("total_revenue") != 0 ? rs.getDouble("total_revenue") : 0);
                }
            }

            // Low stock items
            sql = "SELECT COUNT(*) as count FROM medicine_stock s " +
                  "JOIN medicines m ON s.medicine_id = m.medicine_id " +
                  "JOIN pharmacies p ON m.pharmacy_id = p.id " +
                  "WHERE p.hospital_id = ? AND s.quantity < 20";
            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setInt(1, hospitalId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) stats.addProperty("lowStockItems", rs.getInt("count"));
                }
            }

            // Pending lab tests
            sql = "SELECT COUNT(*) as count FROM lab_request_items lri " +
                  "JOIN lab_requests lr ON lri.lab_request_id = lr.id " +
                  "WHERE lr.hospital_id = ? AND lri.status = 'pending'";
            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setInt(1, hospitalId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) stats.addProperty("pendingLabTests", rs.getInt("count"));
                }
            }

            // Pending leaves
            sql = "SELECT COUNT(*) as count FROM doctor_leaves WHERE hospital_id = ? AND status = 'pending'";
            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setInt(1, hospitalId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) stats.addProperty("pendingLeaves", rs.getInt("count"));
                }
            }

            JsonObject response = new JsonObject();
            response.addProperty("success", true);
            response.add("stats", stats);
            out.print(gson.toJson(response));

        } catch (SQLException e) {
            e.printStackTrace();
            sendError(out, "Database error: " + e.getMessage());
        }
    }

    private void handleGetDoctors(int hospitalId, PrintWriter out) {
        List<Map<String, Object>> doctors = new ArrayList<>();
        
        try (Connection con = DBConnection.getConnection()) {
            String sql = "SELECT d.*, u.status as user_status FROM doctors d " +
                        "LEFT JOIN users u ON d.user_id = u.id " +
                        "WHERE d.hospital_id = ?";
            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setInt(1, hospitalId);
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        Map<String, Object> doctor = new HashMap<>();
                        doctor.put("id", rs.getInt("id"));
                        doctor.put("name", rs.getString("name"));
                        doctor.put("email", rs.getString("email"));
                        doctor.put("phone", rs.getString("contact"));
                        doctor.put("specialization", rs.getString("specialization"));
                        doctor.put("qualification", rs.getString("qualification"));
                        doctor.put("experienceYears", rs.getInt("experience_years"));
                        doctor.put("consultationFee", rs.getDouble("consultation_fee"));
                        doctor.put("licenseNumber", rs.getString("license_number"));
                        doctor.put("availableOnline", rs.getBoolean("available_online"));
                        doctor.put("profileStatus", rs.getString("profile_status"));
                        doctor.put("role", "doctor");
                        doctor.put("status", rs.getString("user_status") != null ? rs.getString("user_status") : "active");
                        doctors.add(doctor);
                    }
                }
            }
            
            JsonObject response = new JsonObject();
            response.addProperty("success", true);
            response.add("doctors", gson.toJsonTree(doctors));
            out.print(gson.toJson(response));
            
        } catch (SQLException e) {
            e.printStackTrace();
            sendError(out, "Database error: " + e.getMessage());
        }
    }

    private void handleGetNurses(int hospitalId, PrintWriter out) {
        List<Map<String, Object>> nurses = new ArrayList<>();
        
        try (Connection con = DBConnection.getConnection()) {
            String sql = "SELECT n.*, u.status as user_status FROM nurses n " +
                        "LEFT JOIN users u ON n.user_id = u.id " +
                        "WHERE n.hospital_id = ?";
            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setInt(1, hospitalId);
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        Map<String, Object> nurse = new HashMap<>();
                        nurse.put("id", rs.getInt("id"));
                        nurse.put("name", rs.getString("name"));
                        nurse.put("email", rs.getString("email"));
                        nurse.put("phone", rs.getString("phone"));
                        nurse.put("qualification", rs.getString("qualification"));
                        nurse.put("department", rs.getString("designation"));
                        nurse.put("experienceYears", rs.getInt("experience_years"));
                        nurse.put("profileStatus", rs.getString("profile_status"));
                        nurse.put("role", "nurse");
                        nurse.put("status", rs.getString("user_status") != null ? rs.getString("user_status") : "active");
                        nurses.add(nurse);
                    }
                }
            }
            
            JsonObject response = new JsonObject();
            response.addProperty("success", true);
            response.add("nurses", gson.toJsonTree(nurses));
            out.print(gson.toJson(response));
            
        } catch (SQLException e) {
            e.printStackTrace();
            sendError(out, "Database error: " + e.getMessage());
        }
    }

    private void handleGetReceptionists(int hospitalId, PrintWriter out) {
        List<Map<String, Object>> receptionists = new ArrayList<>();
        
        try (Connection con = DBConnection.getConnection()) {
            String sql = "SELECT r.*, u.status as user_status FROM receptionists r " +
                        "LEFT JOIN users u ON r.user_id = u.id " +
                        "WHERE r.hospital_id = ?";
            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setInt(1, hospitalId);
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        Map<String, Object> rec = new HashMap<>();
                        rec.put("id", rs.getInt("id"));
                        rec.put("name", rs.getString("name"));
                        rec.put("email", rs.getString("email"));
                        rec.put("phone", rs.getString("phone"));
                        rec.put("qualification", rs.getString("qualification"));
                        rec.put("experienceYears", rs.getInt("experience_years"));
                        rec.put("startTime", rs.getTime("start_time") != null ? rs.getTime("start_time").toString() : "09:00");
                        rec.put("endTime", rs.getTime("end_time") != null ? rs.getTime("end_time").toString() : "17:00");
                        rec.put("profileStatus", rs.getString("profile_status"));
                        rec.put("role", "receptionist");
                        rec.put("status", rs.getString("user_status") != null ? rs.getString("user_status") : "active");
                        receptionists.add(rec);
                    }
                }
            }
            
            JsonObject response = new JsonObject();
            response.addProperty("success", true);
            response.add("receptionists", gson.toJsonTree(receptionists));
            out.print(gson.toJson(response));
            
        } catch (SQLException e) {
            e.printStackTrace();
            sendError(out, "Database error: " + e.getMessage());
        }
    }

    private void handleGetPharmacists(int hospitalId, PrintWriter out) {
        List<Map<String, Object>> pharmacists = new ArrayList<>();
        
        try (Connection con = DBConnection.getConnection()) {
            String sql = "SELECT p.*, ph.name as pharmacy_name, u.status as user_status " +
                        "FROM pharmacists p " +
                        "LEFT JOIN pharmacies ph ON p.pharmacy_id = ph.id " +
                        "LEFT JOIN users u ON p.user_id = u.id " +
                        "WHERE p.hospital_id = ?";
            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setInt(1, hospitalId);
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        Map<String, Object> pharm = new HashMap<>();
                        pharm.put("id", rs.getInt("id"));
                        pharm.put("name", rs.getString("name"));
                        pharm.put("email", rs.getString("email"));
                        pharm.put("phone", rs.getString("phone"));
                        pharm.put("licenseNumber", rs.getString("license_number"));
                        pharm.put("pharmacyId", rs.getInt("pharmacy_id"));
                        pharm.put("pharmacyName", rs.getString("pharmacy_name"));
                        pharm.put("profileStatus", rs.getString("profile_status"));
                        pharm.put("role", "pharmacist");
                        pharm.put("status", rs.getString("user_status") != null ? rs.getString("user_status") : "active");
                        pharmacists.add(pharm);
                    }
                }
            }
            
            JsonObject response = new JsonObject();
            response.addProperty("success", true);
            response.add("pharmacists", gson.toJsonTree(pharmacists));
            out.print(gson.toJson(response));
            
        } catch (SQLException e) {
            e.printStackTrace();
            sendError(out, "Database error: " + e.getMessage());
        }
    }

    private void handleGetPharmacies(int hospitalId, PrintWriter out) {
        List<Map<String, Object>> pharmacies = new ArrayList<>();
        
        try (Connection con = DBConnection.getConnection()) {
            String sql = "SELECT * FROM pharmacies WHERE hospital_id = ?";
            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setInt(1, hospitalId);
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        Map<String, Object> pharm = new HashMap<>();
                        pharm.put("id", rs.getInt("id"));
                        pharm.put("name", rs.getString("name"));
                        pharm.put("location", rs.getString("location"));
                        pharm.put("status", rs.getString("status"));
                        pharmacies.add(pharm);
                    }
                }
            }
            
            JsonObject response = new JsonObject();
            response.addProperty("success", true);
            response.add("pharmacies", gson.toJsonTree(pharmacies));
            out.print(gson.toJson(response));
            
        } catch (SQLException e) {
            e.printStackTrace();
            sendError(out, "Database error: " + e.getMessage());
        }
    }

    private void handleGetMedicines(int hospitalId, PrintWriter out) {
        List<Map<String, Object>> medicines = new ArrayList<>();
        
        try (Connection con = DBConnection.getConnection()) {
            String sql = "SELECT m.*, s.batch_no, s.quantity, p.name as pharmacy_name " +
                        "FROM medicines m " +
                        "LEFT JOIN medicine_stock s ON m.medicine_id = s.medicine_id " +
                        "JOIN pharmacies p ON m.pharmacy_id = p.id " +
                        "WHERE p.hospital_id = ? AND m.status = 'ACTIVE'";
            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setInt(1, hospitalId);
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        Map<String, Object> med = new HashMap<>();
                        med.put("id", rs.getInt("medicine_id"));
                        med.put("name", rs.getString("medicine_name"));
                        med.put("category", rs.getString("category"));
                        med.put("price", rs.getDouble("price"));
                        med.put("batchNo", rs.getString("batch_no"));
                        med.put("stock", rs.getInt("quantity") != 0 ? rs.getInt("quantity") : 0);
                        med.put("pharmacyId", rs.getInt("pharmacy_id"));
                        med.put("pharmacyName", rs.getString("pharmacy_name"));
                        med.put("manufacturer", rs.getString("manufacturer"));
                        med.put("expiryDate", rs.getDate("expiry_date") != null ? rs.getDate("expiry_date").toString() : null);
                        medicines.add(med);
                    }
                }
            }
            
            JsonObject response = new JsonObject();
            response.addProperty("success", true);
            response.add("medicines", gson.toJsonTree(medicines));
            out.print(gson.toJson(response));
            
        } catch (SQLException e) {
            e.printStackTrace();
            sendError(out, "Database error: " + e.getMessage());
        }
    }
 // ==================== SUPPORT STAFF METHODS ====================

    /**
     * Get all support staff for a hospital
     */
    private void handleGetSupportStaff(int hospitalId, PrintWriter out) {
        List<Map<String, Object>> staffList = new ArrayList<>();
        int total = 0;
        int active = 0;
        int onDuty = 0;
        int offDuty = 0;
        
        try (Connection con = DBConnection.getConnection()) {
            String sql = "SELECT id, name, phone, staff_type, department, shift, status, " +
                        "created_at " +
                        "FROM support_staff WHERE hospital_id = ? ORDER BY name";
            
            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setInt(1, hospitalId);
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        Map<String, Object> staff = new HashMap<>();
                        staff.put("id", rs.getInt("id"));
                        staff.put("name", rs.getString("name"));
                        staff.put("phone", rs.getString("phone"));
                        staff.put("staffType", rs.getString("staff_type"));
                        staff.put("department", rs.getString("department"));
                        staff.put("shift", rs.getString("shift"));
                        staff.put("status", rs.getString("status"));
                        staff.put("createdAt", rs.getTimestamp("created_at") != null ? 
                                   rs.getTimestamp("created_at").toString() : null);
                        
                        staffList.add(staff);
                        total++;
                        
                        String status = rs.getString("status");
                        if ("active".equalsIgnoreCase(status)) {
                            active++;
                            onDuty++;
                        } else if ("off_duty".equalsIgnoreCase(status)) {
                            offDuty++;
                        }
                    }
                }
            }
            
            Map<String, Object> stats = new HashMap<>();
            stats.put("total", total);
            stats.put("active", active);
            stats.put("onDuty", onDuty);
            stats.put("offDuty", offDuty);
            
            JsonObject response = new JsonObject();
            response.addProperty("success", true);
            response.add("staff", gson.toJsonTree(staffList));
            response.add("stats", gson.toJsonTree(stats));
            out.print(gson.toJson(response));
            
        } catch (SQLException e) {
            e.printStackTrace();
            sendError(out, "Database error: " + e.getMessage());
        }
    }

    /**
     * Add new support staff
     */
    private void handleAddSupportStaff(HttpServletRequest request, int hospitalId, PrintWriter out) {
        String name = request.getParameter("name");
        String phone = request.getParameter("phone");
        String staffType = request.getParameter("staffType");
        String department = request.getParameter("department");
        String shift = request.getParameter("shift");
     
        // Validate required fields
        if (name == null || name.trim().isEmpty()) {
            sendError(out, "Name is required");
            return;
        }
        
        if (phone == null || phone.trim().isEmpty()) {
            sendError(out, "Phone number is required");
            return;
        }
        
        if (staffType == null || staffType.trim().isEmpty()) {
            sendError(out, "Staff type is required");
            return;
        }
        
        try (Connection con = DBConnection.getConnection()) {
            String sql = "INSERT INTO support_staff (hospital_id, name, phone, staff_type, " +
                        "department, shift, status) " +
                        "VALUES (?, ?, ?, ?, ?, ?, 'active')";
            
            try (PreparedStatement ps = con.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
                ps.setInt(1, hospitalId);
                ps.setString(2, name);
                ps.setString(3, phone);
                ps.setString(4, staffType);
                ps.setString(5, department);
                ps.setString(6, shift);
                
                int rowsAffected = ps.executeUpdate();
                
                if (rowsAffected > 0) {
                    ResultSet generatedKeys = ps.getGeneratedKeys();
                    int staffId = 0;
                    if (generatedKeys.next()) {
                        staffId = generatedKeys.getInt(1);
                    }
                    
                    JsonObject response = new JsonObject();
                    response.addProperty("success", true);
                    response.addProperty("message", "Support staff added successfully");
                    response.addProperty("staffId", staffId);
                    out.print(gson.toJson(response));
                } else {
                    sendError(out, "Failed to add support staff");
                }
            }
            
        } catch (SQLException e) {
            e.printStackTrace();
            sendError(out, "Database error: " + e.getMessage());
        }
    }

    /**
     * Update support staff status or details
     */
    private void handleUpdateSupportStaff(HttpServletRequest request, PrintWriter out) {
        String staffIdParam = request.getParameter("staffId");
        String status = request.getParameter("status");
        String name = request.getParameter("name");
        String phone = request.getParameter("phone");
        String staffType = request.getParameter("staffType");
        String department = request.getParameter("department");
        String shift = request.getParameter("shift");
        String address = request.getParameter("address");
        String emergencyContact = request.getParameter("emergencyContact");
        String emergencyPhone = request.getParameter("emergencyPhone");
        String dob = request.getParameter("dob");
        
        if (staffIdParam == null || staffIdParam.isEmpty()) {
            sendError(out, "Staff ID is required");
            return;
        }
        
        int staffId = Integer.parseInt(staffIdParam);
        
        try (Connection con = DBConnection.getConnection()) {
            // Build dynamic update query based on provided parameters
            List<String> updates = new ArrayList<>();
            List<Object> params = new ArrayList<>();
            
            if (status != null && !status.isEmpty()) {
                updates.add("status = ?");
                params.add(status);
            }
            if (name != null && !name.isEmpty()) {
                updates.add("name = ?");
                params.add(name);
            }
            if (phone != null && !phone.isEmpty()) {
                updates.add("phone = ?");
                params.add(phone);
            }
            if (staffType != null && !staffType.isEmpty()) {
                updates.add("staff_type = ?");
                params.add(staffType);
            }
            if (department != null) {
                updates.add("department = ?");
                params.add(department);
            }
            if (shift != null) {
                updates.add("shift = ?");
                params.add(shift);
            }
            if (address != null) {
                updates.add("address = ?");
                params.add(address);
            }
            if (emergencyContact != null) {
                updates.add("emergency_contact = ?");
                params.add(emergencyContact);
            }
            if (emergencyPhone != null) {
                updates.add("emergency_phone = ?");
                params.add(emergencyPhone);
            }
            if (dob != null) {
                updates.add("dob = ?");
                params.add(dob);
            }
            
            if (updates.isEmpty()) {
                sendError(out, "No fields to update");
                return;
            }
            
            String sql = "UPDATE support_staff SET " + String.join(", ", updates) + 
                        ", updated_at = CURRENT_TIMESTAMP WHERE id = ?";
            params.add(staffId);
            
            try (PreparedStatement ps = con.prepareStatement(sql)) {
                for (int i = 0; i < params.size(); i++) {
                    ps.setObject(i + 1, params.get(i));
                }
                
                int rowsAffected = ps.executeUpdate();
                
                if (rowsAffected > 0) {
                    JsonObject response = new JsonObject();
                    response.addProperty("success", true);
                    response.addProperty("message", "Support staff updated successfully");
                    out.print(gson.toJson(response));
                } else {
                    sendError(out, "Staff not found or no changes made");
                }
            }
            
        } catch (SQLException e) {
            e.printStackTrace();
            sendError(out, "Database error: " + e.getMessage());
        }
    }

    /**
     * Delete support staff (soft delete - mark as inactive)
     */
    private void handleDeleteSupportStaff(HttpServletRequest request, PrintWriter out) {
        String staffIdParam = request.getParameter("staffId");
        
        if (staffIdParam == null || staffIdParam.isEmpty()) {
            sendError(out, "Staff ID is required");
            return;
        }
        
        int staffId = Integer.parseInt(staffIdParam);
        
        try (Connection con = DBConnection.getConnection()) {
            // Soft delete - set status to inactive
            String sql = "UPDATE support_staff SET status = 'inactive', updated_at = CURRENT_TIMESTAMP WHERE id = ?";
            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setInt(1, staffId);
                int rowsAffected = ps.executeUpdate();
                
                if (rowsAffected > 0) {
                    JsonObject response = new JsonObject();
                    response.addProperty("success", true);
                    response.addProperty("message", "Support staff deleted successfully");
                    out.print(gson.toJson(response));
                } else {
                    sendError(out, "Staff not found");
                }
            }
            
        } catch (SQLException e) {
            e.printStackTrace();
            sendError(out, "Database error: " + e.getMessage());
        }
    }

    private void handleGetLabs(int hospitalId, PrintWriter out) {
        List<Map<String, Object>> labs = new ArrayList<>();
        
        try (Connection con = DBConnection.getConnection()) {
            String sql = "SELECT * FROM laboratories WHERE hospital_id = ?";
            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setInt(1, hospitalId);
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        Map<String, Object> lab = new HashMap<>();
                        lab.put("id", rs.getInt("id"));
                        lab.put("name", rs.getString("name"));
                        lab.put("phone", rs.getString("phone"));
                        lab.put("status", rs.getString("status"));
                        labs.add(lab);
                    }
                }
            }
            
            JsonObject response = new JsonObject();
            response.addProperty("success", true);
            response.add("labs", gson.toJsonTree(labs));
            out.print(gson.toJson(response));
            
        } catch (SQLException e) {
            e.printStackTrace();
            sendError(out, "Database error: " + e.getMessage());
        }
    }

    private void handleGetLabStaff(int hospitalId, PrintWriter out) {
        List<Map<String, Object>> labStaff = new ArrayList<>();
        
        try (Connection con = DBConnection.getConnection()) {
            String sql = "SELECT ls.*, l.name as lab_name, u.status as user_status " +
                        "FROM lab_staff ls " +
                        "LEFT JOIN laboratories l ON ls.lab_id = l.id " +
                        "LEFT JOIN users u ON ls.user_id = u.id " +
                        "WHERE ls.hospital_id = ?";
            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setInt(1, hospitalId);
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        Map<String, Object> staff = new HashMap<>();
                        staff.put("id", rs.getInt("id"));
                        staff.put("name", rs.getString("name"));
                        staff.put("email", rs.getString("email"));
                        staff.put("phone", rs.getString("phone"));
                        staff.put("specialization", rs.getString("designation"));
                        staff.put("labId", rs.getInt("lab_id"));
                        staff.put("labName", rs.getString("lab_name"));
                        staff.put("role", "labStaff");
                        staff.put("status", rs.getString("user_status") != null ? rs.getString("user_status") : "active");
                        labStaff.add(staff);
                    }
                }
            }
            
            JsonObject response = new JsonObject();
            response.addProperty("success", true);
            response.add("labStaff", gson.toJsonTree(labStaff));
            out.print(gson.toJson(response));
            
        } catch (SQLException e) {
            e.printStackTrace();
            sendError(out, "Database error: " + e.getMessage());
        }
    }

    private void handleGetLabTests(int hospitalId, PrintWriter out) {
        List<Map<String, Object>> labTests = new ArrayList<>();
        
        try (Connection con = DBConnection.getConnection()) {
            String sql = "SELECT lt.*, l.name as lab_name " +
                        "FROM lab_tests lt " +
                        "JOIN laboratories l ON lt.lab_id = l.id " +
                        "WHERE l.hospital_id = ? AND lt.status = 'active'";
            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setInt(1, hospitalId);
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        Map<String, Object> test = new HashMap<>();
                        test.put("id", rs.getInt("id"));
                        test.put("testName", rs.getString("test_name"));
                        test.put("category", rs.getString("category"));
                        test.put("price", rs.getDouble("price"));
                        test.put("labId", rs.getInt("lab_id"));
                        test.put("labName", rs.getString("lab_name"));
                        test.put("normalRange", rs.getString("normal_range"));
                        test.put("unit", rs.getString("unit"));
                        test.put("sampleType", rs.getString("sample_type"));
                        test.put("turnaroundTime", rs.getString("turnaround_time"));
                        labTests.add(test);
                    }
                }
            }
            
            JsonObject response = new JsonObject();
            response.addProperty("success", true);
            response.add("labTests", gson.toJsonTree(labTests));
            out.print(gson.toJson(response));
            
        } catch (SQLException e) {
            e.printStackTrace();
            sendError(out, "Database error: " + e.getMessage());
        }
    }

    private void handleGetLabRequests(int hospitalId, PrintWriter out) {
        List<Map<String, Object>> labRequests = new ArrayList<>();
        
        try (Connection con = DBConnection.getConnection()) {
            String sql = "SELECT lr.id, lr.request_id, lr.status, lr.requested_date, " +
                        "p.name as patient_name, l.name as lab_name, GROUP_CONCAT(lt.test_name) as test_names " +
                        "FROM lab_requests lr " +
                        "JOIN patients p ON lr.patient_id = p.id " +
                        "JOIN laboratories l ON lr.lab_id = l.id " +
                        "JOIN lab_request_items lri ON lr.id = lri.lab_request_id " +
                        "JOIN lab_tests lt ON lri.test_id = lt.id " +
                        "WHERE lr.hospital_id = ? " +
                        "GROUP BY lr.id " +
                        "ORDER BY lr.requested_date DESC LIMIT 50";
            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setInt(1, hospitalId);
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        Map<String, Object> request = new HashMap<>();
                        request.put("id", rs.getInt("id"));
                        request.put("requestId", rs.getString("request_id"));
                        request.put("patientName", rs.getString("patient_name"));
                        request.put("labName", rs.getString("lab_name"));
                        request.put("testName", rs.getString("test_names"));
                        request.put("status", rs.getString("status"));
                        request.put("requestedDate", rs.getTimestamp("requested_date") != null ? 
                                rs.getTimestamp("requested_date").toString() : null);
                        labRequests.add(request);
                    }
                }
            }
            
            JsonObject response = new JsonObject();
            response.addProperty("success", true);
            response.add("labRequests", gson.toJsonTree(labRequests));
            out.print(gson.toJson(response));
            
        } catch (SQLException e) {
            e.printStackTrace();
            sendError(out, "Database error: " + e.getMessage());
        }
    }

    private void handleGetRooms(int hospitalId, PrintWriter out) {
        List<Map<String, Object>> rooms = new ArrayList<>();
        
        try (Connection con = DBConnection.getConnection()) {
            String sql = "SELECT * FROM rooms WHERE hospital_id = ?";
            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setInt(1, hospitalId);
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        Map<String, Object> room = new HashMap<>();
                        room.put("roomNumber", rs.getString("room_number"));
                        room.put("roomType", rs.getString("room_type"));
                        room.put("floor", rs.getString("floor"));
                        room.put("bedCount", rs.getInt("bed_count"));
                        room.put("chargePerDay", rs.getDouble("charge_per_day"));
                        room.put("isActive", rs.getBoolean("is_active"));
                        room.put("status", rs.getBoolean("is_active") ? "available" : "occupied");
                        rooms.add(room);
                    }
                }
            }
            
            JsonObject response = new JsonObject();
            response.addProperty("success", true);
            response.add("rooms", gson.toJsonTree(rooms));
            out.print(gson.toJson(response));
            
        } catch (SQLException e) {
            e.printStackTrace();
            sendError(out, "Database error: " + e.getMessage());
        }
    }

    private void handleGetAppointments(int hospitalId, PrintWriter out) {
        List<Map<String, Object>> appointments = new ArrayList<>();
        
        try (Connection con = DBConnection.getConnection()) {
            String sql = "SELECT a.*, p.name as patient_name, d.name as doctor_name " +
                        "FROM appointments a " +
                        "JOIN patients p ON a.patient_id = p.id " +
                        "JOIN doctors d ON a.doctor_id = d.id " +
                        "WHERE a.hospital_id = ? " +
                        "ORDER BY a.appointment_date DESC, a.appointment_time DESC " +
                        "LIMIT 100";
            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setInt(1, hospitalId);
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        Map<String, Object> apt = new HashMap<>();
                        apt.put("id", rs.getInt("id"));
                        apt.put("patientName", rs.getString("patient_name"));
                        apt.put("doctorName", rs.getString("doctor_name"));
                        apt.put("appointmentDate", rs.getDate("appointment_date") != null ? 
                                rs.getDate("appointment_date").toString() : null);
                        apt.put("appointmentTime", rs.getTime("appointment_time") != null ? 
                                rs.getTime("appointment_time").toString().substring(0, 5) : null);
                        apt.put("status", rs.getString("status"));
                        apt.put("reason", rs.getString("reason"));
                        apt.put("consultationFee", rs.getDouble("consultation_fee"));
                        apt.put("paymentStatus", rs.getString("payment_status"));
                        appointments.add(apt);
                    }
                }
            }
            
            JsonObject response = new JsonObject();
            response.addProperty("success", true);
            response.add("appointments", gson.toJsonTree(appointments));
            out.print(gson.toJson(response));
            
        } catch (SQLException e) {
            e.printStackTrace();
            sendError(out, "Database error: " + e.getMessage());
        }
    }

    private void handleGetLeaveRequests(int hospitalId, PrintWriter out) {
        List<Map<String, Object>> leaves = new ArrayList<>();
        
        try (Connection con = DBConnection.getConnection()) {
            String sql = "SELECT dl.*, d.name as doctor_name, " +
                        "(SELECT COUNT(*) FROM appointments WHERE doctor_id = d.id AND status = 'pending' AND DATE(appointment_date) = dl.leave_date) as pending_count " +
                        "FROM doctor_leaves dl " +
                        "JOIN doctors d ON dl.doctor_id = d.id " +
                        "WHERE dl.hospital_id = ? " +
                        "ORDER BY dl.created_at DESC";
            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setInt(1, hospitalId);
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        Map<String, Object> leave = new HashMap<>();
                        leave.put("id", rs.getInt("id"));
                        leave.put("doctorId", rs.getInt("doctor_id"));
                        leave.put("doctorName", rs.getString("doctor_name"));
                        leave.put("leaveDate", rs.getDate("leave_date") != null ? 
                                rs.getDate("leave_date").toString() : null);
                        leave.put("leaveType", rs.getString("leave_type"));
                        leave.put("reason", rs.getString("reason"));
                        leave.put("status", rs.getString("status"));
                        leave.put("pendingAppointments", rs.getInt("pending_count"));
                        leaves.add(leave);
                    }
                }
            }
            
            JsonObject response = new JsonObject();
            response.addProperty("success", true);
            response.add("leaves", gson.toJsonTree(leaves));
            out.print(gson.toJson(response));
            
        } catch (SQLException e) {
            e.printStackTrace();
            sendError(out, "Database error: " + e.getMessage());
        }
    }

    private void handleGetSubscription(int hospitalId, PrintWriter out) {
        try (Connection con = DBConnection.getConnection()) {
            String sql = "SELECT plan_name, plan_code, end_date, status, " +
                        "DATEDIFF(end_date, CURDATE()) as days_remaining " +
                        "FROM hospital_subscriptions " +
                        "WHERE hospital_id = ? AND status = 'ACTIVE' " +
                        "ORDER BY id DESC LIMIT 1";
            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setInt(1, hospitalId);
                try (ResultSet rs = ps.executeQuery()) {
                    JsonObject response = new JsonObject();
                    response.addProperty("success", true);
                    
                    if (rs.next()) {
                        JsonObject sub = new JsonObject();
                        sub.addProperty("planName", rs.getString("plan_name"));
                        sub.addProperty("planCode", rs.getString("plan_code"));
                        sub.addProperty("endDate", rs.getTimestamp("end_date") != null ? 
                                rs.getTimestamp("end_date").toString() : null);
                        sub.addProperty("daysRemaining", rs.getInt("days_remaining"));
                        sub.addProperty("status", rs.getString("status").toLowerCase());
                        response.add("subscription", sub);
                    } else {
                        response.add("subscription", null);
                    }
                    
                    out.print(gson.toJson(response));
                }
            }
            
        } catch (SQLException e) {
            e.printStackTrace();
            sendError(out, "Database error: " + e.getMessage());
        }
    }

    private void handleGetHospital(int hospitalId, PrintWriter out) {
        try (Connection con = DBConnection.getConnection()) {
            String sql = "SELECT * FROM hospitals WHERE id = ?";
            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setInt(1, hospitalId);
                try (ResultSet rs = ps.executeQuery()) {
                    JsonObject response = new JsonObject();
                    response.addProperty("success", true);
                    
                    if (rs.next()) {
                        JsonObject hospital = new JsonObject();
                        hospital.addProperty("id", rs.getInt("id"));
                        hospital.addProperty("name", rs.getString("name"));
                        hospital.addProperty("odsCode", rs.getString("ods_code"));
                        hospital.addProperty("location", rs.getString("location"));
                        hospital.addProperty("phone", rs.getString("phone"));
                        hospital.addProperty("email", rs.getString("official_email"));
                        hospital.addProperty("description", rs.getString("description"));
                        hospital.addProperty("verificationStatus", rs.getString("verification_status"));
                        response.add("hospital", hospital);
                    }
                    
                    out.print(gson.toJson(response));
                }
            }
            
        } catch (SQLException e) {
            e.printStackTrace();
            sendError(out, "Database error: " + e.getMessage());
        }
    }

    private void handleGetRecentActivities(int hospitalId, PrintWriter out) {
        List<Map<String, Object>> activities = new ArrayList<>();
        
        try (Connection con = DBConnection.getConnection()) {
            // Recent appointments
            String sql = "SELECT CONCAT('New appointment with ', p.name) as description, " +
                        "'calendar' as icon, 'recent' as time " +
                        "FROM appointments a " +
                        "JOIN patients p ON a.patient_id = p.id " +
                        "WHERE a.hospital_id = ? " +
                        "ORDER BY a.updated_at DESC LIMIT 3";
            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setInt(1, hospitalId);
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        Map<String, Object> activity = new HashMap<>();
                        activity.put("description", rs.getString("description"));
                        activity.put("icon", "calendar-check");
                        activity.put("time", "Just now");
                        activities.add(activity);
                    }
                }
            }
            
            // Recent lab requests
            sql = "SELECT CONCAT('Lab request for ', p.name) as description, " +
                  "'flask' as icon, 'recent' as time " +
                  "FROM lab_requests lr " +
                  "JOIN patients p ON lr.patient_id = p.id " +
                  "WHERE lr.hospital_id = ? " +
                  "ORDER BY lr.updated_at DESC LIMIT 3";
            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setInt(1, hospitalId);
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        Map<String, Object> activity = new HashMap<>();
                        activity.put("description", rs.getString("description"));
                        activity.put("icon", "flask");
                        activity.put("time", "Just now");
                        activities.add(activity);
                    }
                }
            }
            
            JsonObject response = new JsonObject();
            response.addProperty("success", true);
            response.add("activities", gson.toJsonTree(activities));
            out.print(gson.toJson(response));
            
        } catch (SQLException e) {
            e.printStackTrace();
            sendError(out, "Database error: " + e.getMessage());
        }
    }

    private void handleAddStaff(HttpServletRequest request, int hospitalId, PrintWriter out) {
        String role = request.getParameter("role");
        String mode = request.getParameter("mode");
        
        Connection con = null;
        try {
            con = DBConnection.getConnection();
            con.setAutoCommit(false);
            
            if ("existing".equals(mode)) {
                int staffId = Integer.parseInt(request.getParameter("id"));
                
                // Update hospital_id based on role
                String sql = "";
                switch (role) {
                    case "doctor":
                        sql = "UPDATE doctors SET hospital_id = ? WHERE id = ?";
                        break;
                    case "nurse":
                        sql = "UPDATE nurses SET hospital_id = ? WHERE id = ?";
                        break;
                    case "receptionist":
                        sql = "UPDATE receptionists SET hospital_id = ? WHERE id = ?";
                        break;
                    case "pharmacist":
                        sql = "UPDATE pharmacists SET hospital_id = ? WHERE id = ?";
                        break;
                    case "labStaff":
                        sql = "UPDATE lab_staff SET hospital_id = ? WHERE id = ?";
                        break;
                }
                
                if (!sql.isEmpty()) {
                    try (PreparedStatement ps = con.prepareStatement(sql)) {
                        ps.setInt(1, hospitalId);
                        ps.setInt(2, staffId);
                        ps.executeUpdate();
                    }
                }
                
                con.commit();
                
                JsonObject response = new JsonObject();
                response.addProperty("success", true);
                response.addProperty("message", role + " assigned successfully");
                out.print(gson.toJson(response));
                
            } else {
                // Create new user
                String name = request.getParameter("name");
                String email = request.getParameter("email");
                String phone = request.getParameter("phone");
                
                // Insert user
                int userId;
                String userSql = "INSERT INTO users (name, email, password, role, status) VALUES (?, ?, ?, ?, 'active')";
                try (PreparedStatement ps = con.prepareStatement(userSql, Statement.RETURN_GENERATED_KEYS)) {
                    ps.setString(1, name);
                    ps.setString(2, email);
                    ps.setString(3, "temp123"); // Default password
                    ps.setString(4, role);
                    ps.executeUpdate();
                    
                    try (ResultSet rs = ps.getGeneratedKeys()) {
                        if (!rs.next()) throw new SQLException("User ID not generated");
                        userId = rs.getInt(1);
                    }
                }
                
                // Insert role-specific data
                switch (role) {
                    case "doctor":
                        String doctorSql = "INSERT INTO doctors (name, email, contact, specialization, qualification, " +
                                         "consultation_fee, hospital_id, user_id, experience_years, license_number, profile_status) " +
                                         "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 'approved')";
                        try (PreparedStatement ps = con.prepareStatement(doctorSql)) {
                            ps.setString(1, name);
                            ps.setString(2, email);
                            ps.setString(3, phone);
                            ps.setString(4, request.getParameter("specialization"));
                            ps.setString(5, request.getParameter("qualification"));
                            ps.setDouble(6, Double.parseDouble(request.getParameter("consultationFee")));
                            ps.setInt(7, hospitalId);
                            ps.setInt(8, userId);
                            ps.setInt(9, Integer.parseInt(request.getParameter("experienceYears")));
                            ps.setString(10, request.getParameter("licenseNumber"));
                            ps.executeUpdate();
                        }
                        
                        // Add time slot
                        String slotSql = "INSERT INTO doctor_slots (doctor_id, hospital_id, start_time, end_time) " +
                                       "VALUES ((SELECT id FROM doctors WHERE user_id = ?), ?, ?, ?)";
                        try (PreparedStatement ps = con.prepareStatement(slotSql)) {
                            ps.setInt(1, userId);
                            ps.setInt(2, hospitalId);
                            ps.setTime(3, Time.valueOf(request.getParameter("startTime") + ":00"));
                            ps.setTime(4, Time.valueOf(request.getParameter("endTime") + ":00"));
                            ps.executeUpdate();
                        }
                        break;
                        
                    case "nurse":
                        String nurseSql = "INSERT INTO nurses (name, email, phone, qualification, designation, " +
                                        "experience_years, hospital_id, user_id, profile_status) " +
                                        "VALUES (?, ?, ?, ?, ?, ?, ?, ?, 'approved')";
                        try (PreparedStatement ps = con.prepareStatement(nurseSql)) {
                            ps.setString(1, name);
                            ps.setString(2, email);
                            ps.setString(3, phone);
                            ps.setString(4, request.getParameter("qualification"));
                            ps.setString(5, request.getParameter("department"));
                            ps.setInt(6, Integer.parseInt(request.getParameter("experienceYears")));
                            ps.setInt(7, hospitalId);
                            ps.setInt(8, userId);
                            ps.executeUpdate();
                        }
                        break;
                        
                    case "receptionist":
                        String recSql = "INSERT INTO receptionists (name, email, phone, qualification, " +
                                       "experience_years, start_time, end_time, hospital_id, user_id, profile_status) " +
                                       "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, 'approved')";
                        try (PreparedStatement ps = con.prepareStatement(recSql)) {
                            ps.setString(1, name);
                            ps.setString(2, email);
                            ps.setString(3, phone);
                            ps.setString(4, request.getParameter("qualification"));
                            ps.setInt(5, Integer.parseInt(request.getParameter("experienceYears")));
                            ps.setTime(6, Time.valueOf(request.getParameter("startTime") + ":00"));
                            ps.setTime(7, Time.valueOf(request.getParameter("endTime") + ":00"));
                            ps.setInt(8, hospitalId);
                            ps.setInt(9, userId);
                            ps.executeUpdate();
                        }
                        break;
                        
                    case "pharmacist":
                        int pharmacyId = Integer.parseInt(request.getParameter("pharmacyId"));
                        String pharmSql = "INSERT INTO pharmacists (name, email, phone, license_number, pharmacy_id, " +
                                        "hospital_id, user_id, profile_status) " +
                                        "VALUES (?, ?, ?, ?, ?, ?, ?, 'approved')";
                        try (PreparedStatement ps = con.prepareStatement(pharmSql)) {
                            ps.setString(1, name);
                            ps.setString(2, email);
                            ps.setString(3, phone);
                            ps.setString(4, request.getParameter("licenseNumber"));
                            ps.setInt(5, pharmacyId);
                            ps.setInt(6, hospitalId);
                            ps.setInt(7, userId);
                            ps.executeUpdate();
                        }
                        break;
                        
                    case "labStaff":
                        int labId = Integer.parseInt(request.getParameter("labId"));
                        String labStaffSql = "INSERT INTO lab_staff (name, email, phone, designation, lab_id, " +
                                           "hospital_id, user_id, status) " +
                                           "VALUES (?, ?, ?, ?, ?, ?, ?, 'active')";
                        try (PreparedStatement ps = con.prepareStatement(labStaffSql)) {
                            ps.setString(1, name);
                            ps.setString(2, email);
                            ps.setString(3, phone);
                            ps.setString(4, request.getParameter("specialization"));
                            ps.setInt(5, labId);
                            ps.setInt(6, hospitalId);
                            ps.setInt(7, userId);
                            ps.executeUpdate();
                        }
                        break;
                }
                
                con.commit();
                
                JsonObject response = new JsonObject();
                response.addProperty("success", true);
                response.addProperty("message", role + " added successfully");
                out.print(gson.toJson(response));
            }
            
        } catch (Exception e) {
            if (con != null) {
                try {
                    con.rollback();
                } catch (SQLException ex) {
                    ex.printStackTrace();
                }
            }
            e.printStackTrace();
            sendError(out, "Database error: " + e.getMessage());
        } finally {
            if (con != null) {
                try {
                    con.close();
                } catch (SQLException e) {
                    e.printStackTrace();
                }
            }
        }
    }

    private void handleAddPharmacy(HttpServletRequest request, int hospitalId, PrintWriter out) {
        try (Connection con = DBConnection.getConnection()) {
            String sql = "INSERT INTO pharmacies (hospital_id, name, location, status) " +
                        "VALUES (?, ?, ?, 'active')";
            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setInt(1, hospitalId);
                ps.setString(2, request.getParameter("name"));
                ps.setString(3, request.getParameter("location"));
                ps.executeUpdate();
            }
            
            JsonObject response = new JsonObject();
            response.addProperty("success", true);
            response.addProperty("message", "Pharmacy added successfully");
            out.print(gson.toJson(response));
            
        } catch (SQLException e) {
            e.printStackTrace();
            sendError(out, "Database error: " + e.getMessage());
        }
    }

    private void handleAddLab(HttpServletRequest request, int hospitalId, PrintWriter out) {
        try (Connection con = DBConnection.getConnection()) {
            String sql = "INSERT INTO laboratories (hospital_id, name, phone, status) " +
                        "VALUES (?, ?, ?, 'active')";
            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setInt(1, hospitalId);
                ps.setString(2, request.getParameter("name"));
                ps.setString(3, request.getParameter("phone"));
                ps.executeUpdate();
            }
            
            JsonObject response = new JsonObject();
            response.addProperty("success", true);
            response.addProperty("message", "Laboratory added successfully");
            out.print(gson.toJson(response));
            
        } catch (SQLException e) {
            e.printStackTrace();
            sendError(out, "Database error: " + e.getMessage());
        }
    }

    private void handleAddLabTest(HttpServletRequest request, int hospitalId, PrintWriter out) {
        try (Connection con = DBConnection.getConnection()) {
            String sql = "INSERT INTO lab_tests (lab_id, test_name, category, price, hospital_id, status) " +
                        "VALUES (?, ?, ?, ?, ?, 'active')";
            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setInt(1, Integer.parseInt(request.getParameter("labId")));
                ps.setString(2, request.getParameter("testName"));
                ps.setString(3, request.getParameter("category"));
                ps.setDouble(4, Double.parseDouble(request.getParameter("price")));
                ps.setInt(5, hospitalId);
                ps.executeUpdate();
            }
            
            JsonObject response = new JsonObject();
            response.addProperty("success", true);
            response.addProperty("message", "Lab test added successfully");
            out.print(gson.toJson(response));
            
        } catch (SQLException e) {
            e.printStackTrace();
            sendError(out, "Database error: " + e.getMessage());
        }
    }

    private void handleAddRoom(HttpServletRequest request, int hospitalId, PrintWriter out) {
        try (Connection con = DBConnection.getConnection()) {
            // Check if room number exists
            String checkSql = "SELECT room_id FROM rooms WHERE hospital_id = ? AND room_number = ?";
            try (PreparedStatement checkPs = con.prepareStatement(checkSql)) {
                checkPs.setInt(1, hospitalId);
                checkPs.setString(2, request.getParameter("roomNumber"));
                try (ResultSet rs = checkPs.executeQuery()) {
                    if (rs.next()) {
                        JsonObject response = new JsonObject();
                        response.addProperty("success", false);
                        response.addProperty("message", "Room number already exists");
                        out.print(gson.toJson(response));
                        return;
                    }
                }
            }
            
            String sql = "INSERT INTO rooms (hospital_id, room_number, room_type, floor, bed_count, charge_per_day, is_active) " +
                        "VALUES (?, ?, ?, ?, ?, ?, ?)";
            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setInt(1, hospitalId);
                ps.setString(2, request.getParameter("roomNumber"));
                ps.setString(3, request.getParameter("roomType"));
                ps.setString(4, request.getParameter("floor"));
                ps.setInt(5, Integer.parseInt(request.getParameter("bedCount")));
                ps.setDouble(6, Double.parseDouble(request.getParameter("chargePerDay")));
                ps.setBoolean(7, Boolean.parseBoolean(request.getParameter("isActive")));
                ps.executeUpdate();
            }
            
            JsonObject response = new JsonObject();
            response.addProperty("success", true);
            response.addProperty("message", "Room added successfully");
            out.print(gson.toJson(response));
            
        } catch (SQLException e) {
            e.printStackTrace();
            sendError(out, "Database error: " + e.getMessage());
        }
    }

    private void handleAddAppointment(HttpServletRequest request, int hospitalId, PrintWriter out) {
        try (Connection con = DBConnection.getConnection()) {
            // Get or create patient
            int patientId;
            String patientSql = "SELECT id FROM patients WHERE name = ? AND contact = ?";
            try (PreparedStatement ps = con.prepareStatement(patientSql)) {
                ps.setString(1, request.getParameter("patientName"));
                ps.setString(2, request.getParameter("patientPhone"));
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        patientId = rs.getInt("id");
                    } else {
                        // Create new patient
                        String insertPatientSql = "INSERT INTO patients (name, contact) VALUES (?, ?)";
                        try (PreparedStatement insertPs = con.prepareStatement(insertPatientSql, Statement.RETURN_GENERATED_KEYS)) {
                            insertPs.setString(1, request.getParameter("patientName"));
                            insertPs.setString(2, request.getParameter("patientPhone"));
                            insertPs.executeUpdate();
                            
                            try (ResultSet generatedRs = insertPs.getGeneratedKeys()) {
                                generatedRs.next();
                                patientId = generatedRs.getInt(1);
                            }
                        }
                    }
                }
            }
            
            // Get doctor's consultation fee
            double consultationFee = 0;
            String feeSql = "SELECT consultation_fee FROM doctors WHERE id = ?";
            try (PreparedStatement ps = con.prepareStatement(feeSql)) {
                ps.setInt(1, Integer.parseInt(request.getParameter("doctorId")));
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        consultationFee = rs.getDouble("consultation_fee");
                    }
                }
            }
            
            // Create appointment
            String sql = "INSERT INTO appointments (patient_id, doctor_id, hospital_id, appointment_date, " +
                        "appointment_time, reason, status, consultation_fee, payment_status) " +
                        "VALUES (?, ?, ?, ?, ?, ?, 'pending', ?, 'pending')";
            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setInt(1, patientId);
                ps.setInt(2, Integer.parseInt(request.getParameter("doctorId")));
                ps.setInt(3, hospitalId);
                ps.setDate(4, Date.valueOf(request.getParameter("date")));
                ps.setTime(5, Time.valueOf(request.getParameter("time") + ":00"));
                ps.setString(6, request.getParameter("reason"));
                ps.setDouble(7, consultationFee);
                ps.executeUpdate();
            }
            
            JsonObject response = new JsonObject();
            response.addProperty("success", true);
            response.addProperty("message", "Appointment scheduled successfully");
            out.print(gson.toJson(response));
            
        } catch (SQLException e) {
            e.printStackTrace();
            sendError(out, "Database error: " + e.getMessage());
        }
    }

    private void handleProcessLeave(HttpServletRequest request, PrintWriter out) {
        int leaveId = Integer.parseInt(request.getParameter("leaveId"));
        String action = request.getParameter("action");
        String reason = request.getParameter("reason");
        
        try (Connection con = DBConnection.getConnection()) {
            String sql = "UPDATE doctor_leaves SET status = ?, updated_at = NOW() WHERE id = ?";
            if (reason != null && !reason.isEmpty()) {
                sql = "UPDATE doctor_leaves SET status = ?, rejection_reason = ?, updated_at = NOW() WHERE id = ?";
            }
            
            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setString(1, action.equals("approve") ? "approved" : "rejected");
                if (reason != null && !reason.isEmpty()) {
                    ps.setString(2, reason);
                    ps.setInt(3, leaveId);
                } else {
                    ps.setInt(2, leaveId);
                }
                ps.executeUpdate();
            }
            
            JsonObject response = new JsonObject();
            response.addProperty("success", true);
            response.addProperty("message", "Leave " + (action.equals("approve") ? "approved" : "rejected") + " successfully");
            out.print(gson.toJson(response));
            
        } catch (SQLException e) {
            e.printStackTrace();
            sendError(out, "Database error: " + e.getMessage());
        }
    }

    private void handleUpdateLabRequest(HttpServletRequest request, PrintWriter out) {
        int requestId = Integer.parseInt(request.getParameter("requestId"));
        String status = request.getParameter("status");
        String result = request.getParameter("result");
        
        try (Connection con = DBConnection.getConnection()) {
            String sql = "UPDATE lab_request_items SET status = ?, result_value = ?, updated_at = NOW() " +
                        "WHERE lab_request_id = ?";
            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setString(1, status);
                ps.setString(2, result);
                ps.setInt(3, requestId);
                ps.executeUpdate();
            }
            
            // Update main lab request status if all items are completed
            if ("completed".equals(status)) {
                String checkSql = "SELECT COUNT(*) as pending FROM lab_request_items " +
                                 "WHERE lab_request_id = ? AND status != 'completed'";
                try (PreparedStatement checkPs = con.prepareStatement(checkSql)) {
                    checkPs.setInt(1, requestId);
                    try (ResultSet rs = checkPs.executeQuery()) {
                        if (rs.next() && rs.getInt("pending") == 0) {
                            String updateMainSql = "UPDATE lab_requests SET status = 'completed', updated_at = NOW() WHERE id = ?";
                            try (PreparedStatement updatePs = con.prepareStatement(updateMainSql)) {
                                updatePs.setInt(1, requestId);
                                updatePs.executeUpdate();
                            }
                        }
                    }
                }
            }
            
            JsonObject response = new JsonObject();
            response.addProperty("success", true);
            response.addProperty("message", "Lab request updated successfully");
            out.print(gson.toJson(response));
            
        } catch (SQLException e) {
            e.printStackTrace();
            sendError(out, "Database error: " + e.getMessage());
        }
    }

    private void handleUpdateAppointment(HttpServletRequest request, PrintWriter out) {
        int appointmentId = Integer.parseInt(request.getParameter("appointmentId"));
        String status = request.getParameter("status");
        
        try (Connection con = DBConnection.getConnection()) {
            String sql = "UPDATE appointments SET status = ?, updated_at = NOW() WHERE id = ?";
            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setString(1, status);
                ps.setInt(2, appointmentId);
                ps.executeUpdate();
            }
            
            JsonObject response = new JsonObject();
            response.addProperty("success", true);
            response.addProperty("message", "Appointment " + status + " successfully");
            out.print(gson.toJson(response));
            
        } catch (SQLException e) {
            e.printStackTrace();
            sendError(out, "Database error: " + e.getMessage());
        }
    }

    private void handleUpdateRoom(HttpServletRequest request, PrintWriter out) {
        String roomNumber = request.getParameter("roomNumber");
        boolean isActive = Boolean.parseBoolean(request.getParameter("isActive"));
        String status = request.getParameter("status");
        
        try (Connection con = DBConnection.getConnection()) {
            String sql = "UPDATE rooms SET is_active = ? WHERE room_number = ?";
            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setBoolean(1, isActive);
                ps.setString(2, roomNumber);
                ps.executeUpdate();
            }
            
            JsonObject response = new JsonObject();
            response.addProperty("success", true);
            response.addProperty("message", "Room updated successfully");
            out.print(gson.toJson(response));
            
        } catch (SQLException e) {
            e.printStackTrace();
            sendError(out, "Database error: " + e.getMessage());
        }
    }

    private void handleUpdateHospital(HttpServletRequest request, int hospitalId, PrintWriter out) {
        try (Connection con = DBConnection.getConnection()) {
            String sql = "UPDATE hospitals SET name = ?, ods_code = ?, phone = ?, " +
                        "official_email = ?, location = ?, description = ? WHERE id = ?";
            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setString(1, request.getParameter("name"));
                ps.setString(2, request.getParameter("odsCode"));
                ps.setString(3, request.getParameter("phone"));
                ps.setString(4, request.getParameter("email"));
                ps.setString(5, request.getParameter("location"));
                ps.setString(6, request.getParameter("description"));
                ps.setInt(7, hospitalId);
                ps.executeUpdate();
            }
            
            JsonObject response = new JsonObject();
            response.addProperty("success", true);
            response.addProperty("message", "Hospital profile updated successfully");
            out.print(gson.toJson(response));
            
        } catch (SQLException e) {
            e.printStackTrace();
            sendError(out, "Database error: " + e.getMessage());
        }
    }

    private void sendError(HttpServletResponse response, String message) throws IOException {
        JsonObject error = new JsonObject();
        error.addProperty("success", false);
        error.addProperty("message", message);
        response.getWriter().print(gson.toJson(error));
    }

    private void sendError(PrintWriter out, String message) {
        JsonObject error = new JsonObject();
        error.addProperty("success", false);
        error.addProperty("message", message);
        out.print(gson.toJson(error));
    }
}