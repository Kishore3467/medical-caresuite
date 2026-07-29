package com.hospital.mobile;

import javax.servlet.*;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;
import java.sql.*;
import org.json.JSONArray;
import org.json.JSONObject;
import java.util.Base64;

@WebServlet("/api/mobile/patient/*")
public class PatientMobileServlet extends HttpServlet {

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        response.setContentType("application/json");
        String pathInfo = request.getPathInfo();
        JSONObject result = new JSONObject();

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            Connection con = DriverManager.getConnection(
                "jdbc:mysql://findmyflat-db-poc.mysql.database.azure.com:3306/mediconnect" +
                "?useSSL=true&requireSSL=true&verifyServerCertificate=false",
                "fmfadmin",
                "@Azure#2025Db!"
            );

            if (pathInfo == null || pathInfo.equals("/")) {
                result.put("success", false);
                result.put("message", "Invalid endpoint");
            } else if (pathInfo.equals("/hospitals")) {
                // Get hospitals list with pagination and filters
                handleGetHospitals(request, response, con);
                return;
            } else if (pathInfo.matches("/hospitals/\\d+/doctors")) {
                // Get doctors for specific hospital
                String[] parts = pathInfo.split("/");
                int hospitalId = Integer.parseInt(parts[2]);
                handleGetHospitalDoctors(request, response, con, hospitalId);
                return;
            } else if (pathInfo.equals("/trending-doctors")) {
                handleGetTrendingDoctors(request, response, con);
                return;
            } else if (pathInfo.equals("/filter-options")) {
                handleGetFilterOptions(request, response, con);
                return;
            } else {
                result.put("success", false);
                result.put("message", "Endpoint not found");
            }

            con.close();
            response.getWriter().write(result.toString());

        } catch (Exception e) {
            e.printStackTrace();
            JSONObject error = new JSONObject();
            error.put("success", false);
            error.put("message", "Server error");
            response.getWriter().write(error.toString());
        }
    }

    private void handleGetHospitals(HttpServletRequest request, HttpServletResponse response, Connection con) 
            throws SQLException, IOException {
        
        JSONObject result = new JSONObject();
        
        // Pagination parameters
        int pageNumber = 1;
        int pageSize = 10;
        try {
            pageNumber = Integer.parseInt(request.getParameter("page"));
        } catch (Exception e) {
            pageNumber = 1;
        }
        try {
            pageSize = Integer.parseInt(request.getParameter("pageSize"));
        } catch (Exception e) {
            pageSize = 10;
        }
        
        // Filter parameters
        String searchQuery = request.getParameter("search");
        String specializationFilter = request.getParameter("specialization");
        String locationFilter = request.getParameter("location");
        
        int offset = (pageNumber - 1) * pageSize;
        
        // Build count query
        StringBuilder countQuery = new StringBuilder(
            "SELECT COUNT(*) as total FROM hospitals WHERE 1=1"
        );
        if (searchQuery != null && !searchQuery.trim().isEmpty()) {
            countQuery.append(" AND (name LIKE ? OR specialization LIKE ? OR location LIKE ? OR description LIKE ?)");
        }
        if (specializationFilter != null && !specializationFilter.isEmpty()) {
            countQuery.append(" AND specialization = ?");
        }
        if (locationFilter != null && !locationFilter.isEmpty()) {
            countQuery.append(" AND location = ?");
        }
        
        PreparedStatement psCount = con.prepareStatement(countQuery.toString());
        int paramIndex = 1;
        
        if (searchQuery != null && !searchQuery.trim().isEmpty()) {
            String searchPattern = "%" + searchQuery + "%";
            psCount.setString(paramIndex++, searchPattern);
            psCount.setString(paramIndex++, searchPattern);
            psCount.setString(paramIndex++, searchPattern);
            psCount.setString(paramIndex++, searchPattern);
        }
        if (specializationFilter != null && !specializationFilter.isEmpty()) {
            psCount.setString(paramIndex++, specializationFilter);
        }
        if (locationFilter != null && !locationFilter.isEmpty()) {
            psCount.setString(paramIndex++, locationFilter);
        }
        
        ResultSet rsCount = psCount.executeQuery();
        int totalHospitals = 0;
        if (rsCount.next()) {
            totalHospitals = rsCount.getInt("total");
        }
        rsCount.close();
        psCount.close();
        
        // Build hospital query - FIXED: Added latitude and longitude
        StringBuilder hospitalQuery = new StringBuilder(
            "SELECT id, name, location, specialization, description, phone, image, " +
            "latitude, longitude, " + // ← FIXED: Added these fields
            "(SELECT COUNT(*) FROM doctors d JOIN doctor_hospital_mapping dhm ON d.id = dhm.doctor_id WHERE dhm.hospital_id = h.id) as doctor_count " +
            "FROM hospitals h WHERE 1=1"
        );
        
        if (searchQuery != null && !searchQuery.trim().isEmpty()) {
            hospitalQuery.append(" AND (name LIKE ? OR specialization LIKE ? OR location LIKE ? OR description LIKE ?)");
        }
        if (specializationFilter != null && !specializationFilter.isEmpty()) {
            hospitalQuery.append(" AND specialization = ?");
        }
        if (locationFilter != null && !locationFilter.isEmpty()) {
            hospitalQuery.append(" AND location = ?");
        }
        
        hospitalQuery.append(" ORDER BY name LIMIT ? OFFSET ?");
        
        PreparedStatement psHospitals = con.prepareStatement(hospitalQuery.toString());
        paramIndex = 1;
        
        if (searchQuery != null && !searchQuery.trim().isEmpty()) {
            String searchPattern = "%" + searchQuery + "%";
            psHospitals.setString(paramIndex++, searchPattern);
            psHospitals.setString(paramIndex++, searchPattern);
            psHospitals.setString(paramIndex++, searchPattern);
            psHospitals.setString(paramIndex++, searchPattern);
        }
        if (specializationFilter != null && !specializationFilter.isEmpty()) {
            psHospitals.setString(paramIndex++, specializationFilter);
        }
        if (locationFilter != null && !locationFilter.isEmpty()) {
            psHospitals.setString(paramIndex++, locationFilter);
        }
        
        psHospitals.setInt(paramIndex++, pageSize);
        psHospitals.setInt(paramIndex++, offset);
        
        ResultSet rsHospitals = psHospitals.executeQuery();
        
        JSONArray hospitalsArray = new JSONArray();
        
        while (rsHospitals.next()) {
            JSONObject hospital = new JSONObject();
            hospital.put("id", rsHospitals.getInt("id"));
            hospital.put("name", rsHospitals.getString("name"));
            hospital.put("location", rsHospitals.getString("location"));
            hospital.put("specialization", rsHospitals.getString("specialization"));
            hospital.put("description", rsHospitals.getString("description"));
            hospital.put("phone", rsHospitals.getString("phone"));
            hospital.put("doctorCount", rsHospitals.getInt("doctor_count"));
            hospital.put("rating", 4.8); // Default rating
            
            // FIXED: Added latitude and longitude
            hospital.put("latitude", rsHospitals.getDouble("latitude"));
            hospital.put("longitude", rsHospitals.getDouble("longitude"));
            
            // Handle image
            byte[] imageBytes = rsHospitals.getBytes("image");
            if (imageBytes != null && imageBytes.length > 0) {
                String base64Image = Base64.getEncoder().encodeToString(imageBytes);
                hospital.put("image", "data:image/jpeg;base64," + base64Image);
            }
            
            hospitalsArray.put(hospital);
        }
        
        rsHospitals.close();
        psHospitals.close();
        
        int totalPages = (int) Math.ceil((double) totalHospitals / pageSize);
        
        result.put("success", true);
        result.put("hospitals", hospitalsArray);
        result.put("total", totalHospitals);
        result.put("totalPages", totalPages);
        result.put("currentPage", pageNumber);
        
        response.getWriter().write(result.toString());
    }

    private void handleGetHospitalDoctors(HttpServletRequest request, HttpServletResponse response, 
                                          Connection con, int hospitalId) throws SQLException, IOException {
        
        JSONObject result = new JSONObject();
        
        // Get hospital info
        PreparedStatement psHospital = con.prepareStatement(
            "SELECT name, location, specialization, description, phone, image FROM hospitals WHERE id = ?"
        );
        psHospital.setInt(1, hospitalId);
        ResultSet rsHospital = psHospital.executeQuery();
        
        if (rsHospital.next()) {
            JSONObject hospitalInfo = new JSONObject();
            hospitalInfo.put("id", hospitalId);
            hospitalInfo.put("name", rsHospital.getString("name"));
            hospitalInfo.put("location", rsHospital.getString("location"));
            hospitalInfo.put("specialization", rsHospital.getString("specialization"));
            hospitalInfo.put("description", rsHospital.getString("description"));
            hospitalInfo.put("phone", rsHospital.getString("phone"));
            
            byte[] imageBytes = rsHospital.getBytes("image");
            if (imageBytes != null && imageBytes.length > 0) {
                String base64Image = Base64.getEncoder().encodeToString(imageBytes);
                hospitalInfo.put("image", "data:image/jpeg;base64," + base64Image);
            }
            
            result.put("hospital", hospitalInfo);
        }
        rsHospital.close();
        psHospital.close();
        
        // Get doctors for this hospital
        String doctorQuery =
            "SELECT DISTINCT " +
            " d.id, d.name, d.email, d.specialization, d.gender, d.contact, " +
            " h.id as hospital_id, h.name as hospital_name " +
            "FROM doctor_hospital_mapping dhm " +
            "JOIN doctors d ON dhm.doctor_id = d.id " +
            "JOIN hospitals h ON dhm.hospital_id = h.id " +
            "WHERE dhm.hospital_id = ? AND dhm.status = 'active' " +
            "ORDER BY d.name";
        
        PreparedStatement psDoctors = con.prepareStatement(doctorQuery);
        psDoctors.setInt(1, hospitalId);
        ResultSet rsDoctors = psDoctors.executeQuery();
        
        JSONArray doctorsArray = new JSONArray();
        
        while (rsDoctors.next()) {
            JSONObject doctor = new JSONObject();
            doctor.put("id", rsDoctors.getInt("id"));
            doctor.put("name", rsDoctors.getString("name"));
            doctor.put("email", rsDoctors.getString("email"));
            doctor.put("specialization", rsDoctors.getString("specialization"));
            doctor.put("gender", rsDoctors.getString("gender"));
            doctor.put("contact", rsDoctors.getString("contact"));
            doctor.put("hospital_id", rsDoctors.getInt("hospital_id"));
            doctor.put("hospital_name", rsDoctors.getString("hospital_name"));
            doctor.put("rating", 4.8);
            
            doctorsArray.put(doctor);
        }
        
        rsDoctors.close();
        psDoctors.close();
        
        result.put("success", true);
        result.put("doctors", doctorsArray);
        
        response.getWriter().write(result.toString());
    }

    private void handleGetTrendingDoctors(HttpServletRequest request, HttpServletResponse response, 
                                          Connection con) throws SQLException, IOException {
        
        JSONObject result = new JSONObject();
        
        String query =
            "SELECT d.id, d.name, d.email, d.specialization, d.gender, d.contact, " +
            "d.hospital_id, h.name AS hospital_name " +
            "FROM doctors d " +
            "JOIN hospitals h ON d.hospital_id = h.id " +
            "ORDER BY RAND() LIMIT 5";
        
        PreparedStatement psDoctors = con.prepareStatement(query);
        ResultSet rsDoctors = psDoctors.executeQuery();
        
        JSONArray doctorsArray = new JSONArray();
        
        while (rsDoctors.next()) {
            JSONObject doctor = new JSONObject();
            doctor.put("id", rsDoctors.getInt("id"));
            doctor.put("name", rsDoctors.getString("name"));
            doctor.put("email", rsDoctors.getString("email"));
            doctor.put("specialization", rsDoctors.getString("specialization"));
            doctor.put("gender", rsDoctors.getString("gender"));
            doctor.put("contact", rsDoctors.getString("contact"));
            doctor.put("hospital_id", rsDoctors.getInt("hospital_id"));
            doctor.put("hospital_name", rsDoctors.getString("hospital_name"));
            doctor.put("rating", 4.9);
            
            doctorsArray.put(doctor);
        }
        
        rsDoctors.close();
        psDoctors.close();
        
        result.put("success", true);
        result.put("doctors", doctorsArray);
        
        response.getWriter().write(result.toString());
    }

    private void handleGetFilterOptions(HttpServletRequest request, HttpServletResponse response, 
                                        Connection con) throws SQLException, IOException {
        
        JSONObject result = new JSONObject();
        
        // Get distinct locations
        PreparedStatement psLoc = con.prepareStatement(
            "SELECT DISTINCT location FROM hospitals WHERE location IS NOT NULL ORDER BY location"
        );
        ResultSet rsLoc = psLoc.executeQuery();
        
        JSONArray locationsArray = new JSONArray();
        while (rsLoc.next()) {
            locationsArray.put(rsLoc.getString("location"));
        }
        rsLoc.close();
        psLoc.close();
        
        // Get distinct specializations
        PreparedStatement psSpec = con.prepareStatement(
            "SELECT DISTINCT specialization FROM hospitals WHERE specialization IS NOT NULL ORDER BY specialization"
        );
        ResultSet rsSpec = psSpec.executeQuery();
        
        JSONArray specializationsArray = new JSONArray();
        while (rsSpec.next()) {
            specializationsArray.put(rsSpec.getString("specialization"));
        }
        rsSpec.close();
        psSpec.close();
        
        result.put("success", true);
        result.put("locations", locationsArray);
        result.put("specializations", specializationsArray);
        
        response.getWriter().write(result.toString());
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // Handle POST requests if needed
    }
}