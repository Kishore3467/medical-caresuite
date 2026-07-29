package com.hospital.controller;



import java.io.IOException;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet("/UpdateDoctorProfileServlet")
public class UpdateDoctorProfileServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    
    // Database connection details
    private static final String DB_URL = "jdbc:mysql://findmyflat-db-poc.mysql.database.azure.com:3306/mediconnect" +
            "?useSSL=true&requireSSL=true&verifyServerCertificate=false&allowPublicKeyRetrieval=true";
    private static final String DB_USER = "fmfadmin";
    private static final String DB_PASSWORD = "@Azure#2025Db!";
    
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession(false);
        
        // Session validation
        if (session == null || session.getAttribute("user_id") == null || 
            !"doctor".equals(session.getAttribute("role"))) {
            response.sendRedirect("login.jsp");
            return;
        }
        
        int userId = 0;
        int doctorId = 0;
        boolean success = false;
        String errorMessage = null;
        String successMessage = null;
        
        try {
            userId = Integer.parseInt(session.getAttribute("user_id").toString());
        } catch (Exception e) {
            response.sendRedirect("login.jsp");
            return;
        }
        
        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        
        try {
            // Load MySQL driver
            Class.forName("com.mysql.cj.jdbc.Driver");
            con = DriverManager.getConnection(DB_URL, DB_USER, DB_PASSWORD);
            
            // Get doctor_id
            ps = con.prepareStatement("SELECT id FROM doctors WHERE user_id = ?");
            ps.setInt(1, userId);
            rs = ps.executeQuery();
            if (rs.next()) {
                doctorId = rs.getInt("id");
            }
            rs.close();
            ps.close();
            
            if (doctorId == 0) {
                errorMessage = "Doctor profile not found!";
                request.setAttribute("errorMessage", errorMessage);
                request.getRequestDispatcher("doctors_profile.jsp").forward(request, response);
                return;
            }
            
            // Get form parameters
            String name = request.getParameter("name");
            String contact = request.getParameter("contact");
            String gender = request.getParameter("gender");
            String specialization = request.getParameter("specialization");
            String qualification = request.getParameter("qualification");
            String experienceYearsStr = request.getParameter("experience_years");
            String consultationFeeStr = request.getParameter("consultation_fee");
            String licenseNumber = request.getParameter("license_number");
            String licenseAuthority = request.getParameter("license_authority");
            String availableOnline = request.getParameter("available_online");
            String profileStatus = request.getParameter("profile_status");
            
            // Parse numeric values with validation
            int experienceYears = 0;
            double consultationFee = 0.0;
            
            try {
                if (experienceYearsStr != null && !experienceYearsStr.trim().isEmpty()) {
                    experienceYears = Integer.parseInt(experienceYearsStr);
                }
            } catch (NumberFormatException e) {
                experienceYears = 0;
            }
            
            try {
                if (consultationFeeStr != null && !consultationFeeStr.trim().isEmpty()) {
                    consultationFee = Double.parseDouble(consultationFeeStr);
                }
            } catch (NumberFormatException e) {
                consultationFee = 0.0;
            }
            
            // Validate required fields
            if (name == null || name.trim().isEmpty() || 
                specialization == null || specialization.trim().isEmpty()) {
                errorMessage = "Name and Specialization are required fields!";
                request.setAttribute("errorMessage", errorMessage);
                request.getRequestDispatcher("doctors_profile.jsp").forward(request, response);
                return;
            }
            
            // Start transaction
            con.setAutoCommit(false);
            
            try {
                // Update doctor information
                ps = con.prepareStatement(
                    "UPDATE doctors SET " +
                    "name = ?, contact = ?, gender = ?, specialization = ?, " +
                    "qualification = ?, experience_years = ?, consultation_fee = ?, " +
                    "license_number = ?, license_authority = ?, " +
                    "available_online = ?, profile_status = ?, updated_at = NOW() " +
                    "WHERE user_id = ?"
                );
                
                ps.setString(1, name != null ? name.trim() : "");
                ps.setString(2, contact != null ? contact.trim() : "");
                ps.setString(3, gender != null ? gender.trim() : "Male");
                ps.setString(4, specialization != null ? specialization.trim() : "");
                ps.setString(5, qualification != null ? qualification.trim() : "");
                ps.setInt(6, experienceYears);
                ps.setDouble(7, consultationFee);
                ps.setString(8, licenseNumber != null ? licenseNumber.trim() : "");
                ps.setString(9, licenseAuthority != null ? licenseAuthority.trim() : "");
                ps.setInt(10, "1".equals(availableOnline) ? 1 : 0);
                ps.setString(11, profileStatus != null ? profileStatus.trim() : "pending");
                ps.setInt(12, userId);
                
                int rowsUpdated = ps.executeUpdate();
                ps.close();
                
                if (rowsUpdated > 0) {
                    success = true;
                    successMessage = "Profile updated successfully!";
                }
                
                // Handle slots updates
                String[] slotIds = request.getParameterValues("slot_id");
                String[] startTimes = request.getParameterValues("start_time");
                String[] endTimes = request.getParameterValues("end_time");
                String[] hospitalIds = request.getParameterValues("hospital_id");
                
                if (slotIds != null && startTimes != null && endTimes != null && hospitalIds != null) {
                    for (int i = 0; i < slotIds.length; i++) {
                        String slotId = slotIds[i];
                        String startTime = startTimes[i];
                        String endTime = endTimes[i];
                        String hosId = hospitalIds[i];
                        
                        // Validate time slot
                        if (startTime != null && endTime != null && 
                            startTime.compareTo(endTime) >= 0) {
                            throw new ServletException("End time must be after start time for slot " + (i + 1));
                        }
                        
                        if ("new".equals(slotId)) {
                            // Insert new slot
                            ps = con.prepareStatement(
                                "INSERT INTO doctor_slots (doctor_id, hospital_id, start_time, end_time) " +
                                "VALUES (?, ?, ?, ?)"
                            );
                            ps.setInt(1, doctorId);
                            ps.setInt(2, Integer.parseInt(hosId));
                            ps.setString(3, startTime);
                            ps.setString(4, endTime);
                            ps.executeUpdate();
                            ps.close();
                        } else {
                            // Update existing slot
                            ps = con.prepareStatement(
                                "UPDATE doctor_slots SET start_time = ?, end_time = ?, hospital_id = ? " +
                                "WHERE id = ? AND doctor_id = ?"
                            );
                            ps.setString(1, startTime);
                            ps.setString(2, endTime);
                            ps.setInt(3, Integer.parseInt(hosId));
                            ps.setInt(4, Integer.parseInt(slotId));
                            ps.setInt(5, doctorId);
                            ps.executeUpdate();
                            ps.close();
                        }
                    }
                }
                
                // Handle deleted slots
                String deletedSlotsParam = request.getParameter("deleted_slots");
                if (deletedSlotsParam != null && !deletedSlotsParam.trim().isEmpty()) {
                    String[] deletedIds = deletedSlotsParam.split(",");
                    for (String id : deletedIds) {
                        if (!id.trim().isEmpty()) {
                            try {
                                ps = con.prepareStatement(
                                    "DELETE FROM doctor_slots WHERE id = ? AND doctor_id = ?"
                                );
                                ps.setInt(1, Integer.parseInt(id.trim()));
                                ps.setInt(2, doctorId);
                                ps.executeUpdate();
                                ps.close();
                            } catch (NumberFormatException e) {
                                // Skip invalid IDs
                            }
                        }
                    }
                }
                
                // Commit transaction
                con.commit();
                
            } catch (Exception e) {
                // Rollback transaction on error
                con.rollback();
                throw e;
            } finally {
                con.setAutoCommit(true);
            }
            
        } catch (ClassNotFoundException e) {
            e.printStackTrace();
            errorMessage = "Database driver not found!";
        } catch (SQLException e) {
            e.printStackTrace();
            errorMessage = "Database error: " + e.getMessage();
        } catch (NumberFormatException e) {
            e.printStackTrace();
            errorMessage = "Invalid number format in form data!";
        } catch (Exception e) {
            e.printStackTrace();
            errorMessage = "Error updating profile: " + e.getMessage();
        } finally {
            // Close resources
            try { if (rs != null) rs.close(); } catch (SQLException e) {}
            try { if (ps != null) ps.close(); } catch (SQLException e) {}
            try { if (con != null) con.close(); } catch (SQLException e) {}
            
            // Set messages in session
            if (successMessage != null) {
                session.setAttribute("successMessage", successMessage);
            }
            if (errorMessage != null) {
                session.setAttribute("errorMessage", errorMessage);
            }
            
            // Redirect to edit profile page
            response.sendRedirect("doctors_profile.jsp");
        }
    }
}