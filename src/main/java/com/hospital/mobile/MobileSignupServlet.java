package com.hospital.mobile;

import java.io.*;
import java.sql.*;
import java.util.*;
import java.util.concurrent.*;

import javax.servlet.*;
import javax.servlet.annotation.*;
import javax.servlet.http.*;
import javax.servlet.http.Part;

import com.google.gson.*;
import com.hospital.util.DBConnection;

import jakarta.mail.*;
import jakarta.mail.internet.*;

@WebServlet("/api/mobile/signup")
@MultipartConfig(
    maxFileSize = 5 * 1024 * 1024,
    maxRequestSize = 10 * 1024 * 1024,
    fileSizeThreshold = 1024 * 1024
)
public class MobileSignupServlet extends HttpServlet {
    
    private static final long serialVersionUID = 1L;
    
    // Email configuration
    private static final String SMTP_HOST = "smtp.gmail.com";
    private static final String SMTP_PORT = "587";
    private static final String EMAIL_USERNAME = "devopstrioglobal@gmail.com";
    private static final String EMAIL_PASSWORD = "mdki ibrw zbas essn";
    
    private Session mailSession;
    private Gson gson = new Gson();
    private final ExecutorService emailExecutor = Executors.newSingleThreadExecutor();
    
    // Response wrapper class
    private static class ApiResponse {
        private boolean success;
        private String message;
        private Object data;
        private String error;
        
        public ApiResponse(boolean success, String message) {
            this.success = success;
            this.message = message;
        }
        
        public ApiResponse(boolean success, String message, Object data) {
            this.success = success;
            this.message = message;
            this.data = data;
        }
        
        public boolean isSuccess() { return success; }
        public String getMessage() { return message; }
        public Object getData() { return data; }
        public String getError() { return error; }
        public void setError(String error) { this.error = error; }
    }
    
    // Registration data class
    private static class RegistrationData {
        private String role;
        private String name;
        private String email;
        private String password;
        private String contact;
        private String gender;
        private String blood_group;
        private Integer age;
        private String hospitalName;
        private String phone;
        private String official_email;
        private String ods_code;
        private String organisation_type;
        private String addressLine;
        private String city;
        private String state;
        private String country;
        private String pincode;
        private String specialization;
        private String location;
        private Double latitude;
        private Double longitude;
        
        // Getters and setters
        public String getRole() { return role; }
        public void setRole(String role) { this.role = role; }
        public String getName() { return name; }
        public void setName(String name) { this.name = name; }
        public String getEmail() { return email; }
        public void setEmail(String email) { this.email = email; }
        public String getPassword() { return password; }
        public void setPassword(String password) { this.password = password; }
        public String getContact() { return contact; }
        public void setContact(String contact) { this.contact = contact; }
        public String getGender() { return gender; }
        public void setGender(String gender) { this.gender = gender; }
        public String getBloodGroup() { return blood_group; }
        public void setBloodGroup(String blood_group) { this.blood_group = blood_group; }
        public Integer getAge() { return age; }
        public void setAge(Integer age) { this.age = age; }
        public String getHospitalName() { return hospitalName; }
        public void setHospitalName(String hospitalName) { this.hospitalName = hospitalName; }
        public String getPhone() { return phone; }
        public void setPhone(String phone) { this.phone = phone; }
        public String getOfficialEmail() { return official_email; }
        public void setOfficialEmail(String official_email) { this.official_email = official_email; }
        public String getOdsCode() { return ods_code; }
        public void setOdsCode(String ods_code) { this.ods_code = ods_code; }
        public String getOrganisationType() { return organisation_type; }
        public void setOrganisationType(String organisation_type) { this.organisation_type = organisation_type; }
        public String getAddressLine() { return addressLine; }
        public void setAddressLine(String addressLine) { this.addressLine = addressLine; }
        public String getCity() { return city; }
        public void setCity(String city) { this.city = city; }
        public String getState() { return state; }
        public void setState(String state) { this.state = state; }
        public String getCountry() { return country; }
        public void setCountry(String country) { this.country = country; }
        public String getPincode() { return pincode; }
        public void setPincode(String pincode) { this.pincode = pincode; }
        public String getSpecialization() { return specialization; }
        public void setSpecialization(String specialization) { this.specialization = specialization; }
        public String getLocation() { return location; }
        public void setLocation(String location) { this.location = location; }
        public Double getLatitude() { return latitude; }
        public void setLatitude(Double latitude) { this.latitude = latitude; }

        public Double getLongitude() { return longitude; }
        public void setLongitude(Double longitude) { this.longitude = longitude; }
    }
    
    @Override
    public void init() throws ServletException {
        super.init();
        // Initialize email session
        Properties props = new Properties();
        props.put("mail.smtp.auth", "true");
        props.put("mail.smtp.starttls.enable", "true");
        props.put("mail.smtp.host", SMTP_HOST);
        props.put("mail.smtp.port", SMTP_PORT);
        props.put("mail.smtp.timeout", "5000");
        props.put("mail.smtp.connectiontimeout", "5000");
        
        mailSession = Session.getInstance(props, new jakarta.mail.Authenticator() {
            protected PasswordAuthentication getPasswordAuthentication() {
                return new PasswordAuthentication(EMAIL_USERNAME, EMAIL_PASSWORD);
            }
        });
    }
    
    @Override
    public void destroy() {
        emailExecutor.shutdown();
        try {
            if (!emailExecutor.awaitTermination(5, TimeUnit.SECONDS)) {
                emailExecutor.shutdownNow();
            }
        } catch (InterruptedException e) {
            emailExecutor.shutdownNow();
        }
        super.destroy();
    }
    
    @Override
    protected void doOptions(HttpServletRequest request, HttpServletResponse response) {
        setCorsHeaders(response);
        response.setStatus(HttpServletResponse.SC_OK);
    }
    
    private void setCorsHeaders(HttpServletResponse response) {
        response.setHeader("Access-Control-Allow-Origin", "*");
        response.setHeader("Access-Control-Allow-Methods", "POST, GET, OPTIONS");
        response.setHeader("Access-Control-Allow-Headers", "Content-Type, Authorization");
        response.setHeader("Access-Control-Allow-Credentials", "true");
        response.setHeader("Access-Control-Max-Age", "3600");
    }
    
    private void sendJsonResponse(HttpServletResponse response, int statusCode, ApiResponse apiResponse) throws IOException {
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        response.setStatus(statusCode);
        response.getWriter().write(gson.toJson(apiResponse));
    }
    
    private void sendJsonResponse(HttpServletResponse response, int statusCode, boolean success, String message) throws IOException {
        sendJsonResponse(response, statusCode, new ApiResponse(success, message));
    }
    
    private void sendJsonResponse(HttpServletResponse response, int statusCode, boolean success, String message, Object data) throws IOException {
        sendJsonResponse(response, statusCode, new ApiResponse(success, message, data));
    }
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        setCorsHeaders(response);
        
        String contentType = request.getContentType();
        
        try {
            if (contentType != null && contentType.toLowerCase().contains("multipart/form-data")) {
                handleMultipartSignup(request, response);
            } else {
                handleJsonSignup(request, response);
            }
        } catch (Exception e) {
            e.printStackTrace();
            sendJsonResponse(response, HttpServletResponse.SC_INTERNAL_SERVER_ERROR, false, 
                "Registration failed: " + e.getMessage());
        }
    }
    
    private void handleJsonSignup(HttpServletRequest request, HttpServletResponse response) 
            throws IOException {
        
        try {
            BufferedReader reader = request.getReader();
            RegistrationData data = gson.fromJson(reader, RegistrationData.class);
            
            if (data == null) {
                sendJsonResponse(response, HttpServletResponse.SC_BAD_REQUEST, false, 
                    "Invalid request data");
                return;
            }
            
            processRegistration(data, null, response);
            
        } catch (JsonSyntaxException e) {
            sendJsonResponse(response, HttpServletResponse.SC_BAD_REQUEST, false, 
                "Invalid JSON format");
        }
    }
    
    private void handleMultipartSignup(HttpServletRequest request, HttpServletResponse response) 
            throws IOException, ServletException {
        
        RegistrationData data = new RegistrationData();
        
        // Get form fields
        data.setRole(request.getParameter("role"));
        data.setName(request.getParameter("name"));
        data.setEmail(request.getParameter("email"));
        data.setPassword(request.getParameter("password"));
        data.setContact(request.getParameter("contact"));
        data.setGender(request.getParameter("gender"));
        data.setBloodGroup(request.getParameter("blood_group"));
        
        
        String ageStr = request.getParameter("age");
        if (ageStr != null && !ageStr.isEmpty()) {
            try {
                data.setAge(Integer.parseInt(ageStr));
            } catch (NumberFormatException e) {
                // Ignore invalid age
            }
        }
        
        
        
        // Hospital fields
        data.setHospitalName(request.getParameter("hospitalName"));
        data.setPhone(request.getParameter("phone"));
        data.setOfficialEmail(request.getParameter("official_email"));
        data.setOdsCode(request.getParameter("ods_code"));
        data.setOrganisationType(request.getParameter("organisation_type"));
        data.setAddressLine(request.getParameter("addressLine"));
        data.setCity(request.getParameter("city"));
        data.setState(request.getParameter("state"));
        data.setCountry(request.getParameter("country"));
        data.setPincode(request.getParameter("pincode"));
        data.setSpecialization(request.getParameter("specialization"));
        data.setLocation(request.getParameter("location"));
        String lat = request.getParameter("latitude");
        String lng = request.getParameter("longitude");
        
        if (lat != null && !lat.isEmpty()) {
            data.setLatitude(Double.parseDouble(lat));
        }

        if (lng != null && !lng.isEmpty()) {
            data.setLongitude(Double.parseDouble(lng));
        }
        
        Part filePart = request.getPart("imageFile");
        
        processRegistration(data, filePart, response);
    }
    
    private void processRegistration(RegistrationData data, Part filePart, HttpServletResponse response) 
            throws IOException {
        
        // Validate required fields
        if (data.getRole() == null || data.getName() == null || data.getEmail() == null || data.getPassword() == null) {
            sendJsonResponse(response, HttpServletResponse.SC_BAD_REQUEST, false, 
                "Missing required fields: name, email, password and role are required");
            return;
        }
        
        // Validate role
        if (!"patient".equalsIgnoreCase(data.getRole()) && !"hospital".equalsIgnoreCase(data.getRole())) {
            sendJsonResponse(response, HttpServletResponse.SC_BAD_REQUEST, false, 
                "Invalid role. Must be 'patient' or 'hospital'");
            return;
        }
        
        // Validate email format
        if (!isValidEmail(data.getEmail())) {
            sendJsonResponse(response, HttpServletResponse.SC_BAD_REQUEST, false, 
                "Invalid email format");
            return;
        }
        
        // Validate password strength
        if (data.getPassword().length() < 8) {
            sendJsonResponse(response, HttpServletResponse.SC_BAD_REQUEST, false, 
                "Password must be at least 8 characters long");
            return;
        }
        
        Connection con = null;
        
        try {
            con = DBConnection.getConnection();
            con.setAutoCommit(false);
            
            // Check if email already exists
            if (isEmailExists(con, data.getEmail())) {
                sendJsonResponse(response, HttpServletResponse.SC_CONFLICT, false, 
                    "Email already registered");
                return;
            }
            
            int userId = insertUser(con, data);
            
            Map<String, Object> responseData = new HashMap<>();
            responseData.put("userId", userId);
            
            if ("patient".equalsIgnoreCase(data.getRole())) {
                handlePatientRegistration(con, data, userId, responseData);
            } else {
                handleHospitalRegistration(con, data, filePart, userId, responseData);
            }
            
            con.commit();
            
            // Send email asynchronously
            sendRegistrationEmailAsync(data.getEmail(), data.getName(), 
                "patient".equalsIgnoreCase(data.getRole()) ? "Patient" : "Hospital Administrator");
            
            sendJsonResponse(response, HttpServletResponse.SC_CREATED, true, 
                "Registration successful", responseData);
            
        } catch (SQLIntegrityConstraintViolationException e) {
            try { if (con != null) con.rollback(); } catch (SQLException ex) {}
            sendJsonResponse(response, HttpServletResponse.SC_CONFLICT, false, 
                "Email already registered");
            
        } catch (Exception e) {
            try { if (con != null) con.rollback(); } catch (SQLException ex) {}
            e.printStackTrace();
            sendJsonResponse(response, HttpServletResponse.SC_INTERNAL_SERVER_ERROR, false, 
                "Registration failed: " + e.getMessage());
            
        } finally {
            try { if (con != null) con.close(); } catch (SQLException e) {}
        }
    }
    
    private int insertUser(Connection con, RegistrationData data) throws SQLException {
        String sql = "INSERT INTO users (name, email, password, role, status) VALUES (?, ?, ?, ?, 'active')";
        
        try (PreparedStatement ps = con.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setString(1, data.getName());
            ps.setString(2, data.getEmail());
            ps.setString(3, data.getPassword());
            ps.setString(4, data.getRole());
            ps.executeUpdate();
            
            try (ResultSet rs = ps.getGeneratedKeys()) {
                if (rs.next()) {
                    return rs.getInt(1);
                }
                throw new SQLException("Failed to get generated user ID");
            }
        }
    }
    
    private void handlePatientRegistration(Connection con, RegistrationData data, int userId, 
            Map<String, Object> responseData) throws SQLException {
        
        String sql = "INSERT INTO patients (name, email, contact, blood_group, gender, age, user_id) " +
                     "VALUES (?, ?, ?, ?, ?, ?, ?)";
        
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, data.getName());
            ps.setString(2, data.getEmail());
            ps.setString(3, data.getContact());
            ps.setString(4, data.getBloodGroup());
            ps.setString(5, data.getGender());
            
            if (data.getAge() != null) {
                ps.setInt(6, data.getAge());
            } else {
                ps.setNull(6, Types.INTEGER);
            }
            
            ps.setInt(7, userId);
            ps.executeUpdate();
        }
        
        responseData.put("role", "patient");
        responseData.put("redirect", "/login");
    }
    
    private void handleHospitalRegistration(Connection con, RegistrationData data, Part filePart, 
            int userId, Map<String, Object> responseData) throws SQLException, IOException {
        
        // Generate location from address fields if not provided
        String location = data.getLocation();
        if (location == null || location.isEmpty()) {
            location = String.format("%s, %s, %s, %s - %s",
                nullToEmpty(data.getAddressLine()),
                nullToEmpty(data.getCity()),
                nullToEmpty(data.getState()),
                nullToEmpty(data.getCountry()),
                nullToEmpty(data.getPincode())
            );
        }
        
        String sql = "INSERT INTO hospitals " +
        		"(name, ods_code, location, latitude, longitude, specialization, organisation_type, phone, official_email, image, admin_id, verification_status) " +
        		"VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 'PENDING')";
        
        try (PreparedStatement ps = con.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            

        	ps.setString(1, data.getHospitalName() != null ? data.getHospitalName() : data.getName());
        	ps.setString(2, data.getOdsCode());
        	ps.setString(3, location);
        	ps.setObject(4, data.getLatitude());
        	ps.setObject(5, data.getLongitude());
        	ps.setString(6, data.getSpecialization());
        	ps.setString(7, data.getOrganisationType());
        	ps.setString(8, data.getPhone() != null ? data.getPhone() : data.getContact());
        	ps.setString(9, data.getOfficialEmail() != null ? data.getOfficialEmail() : data.getEmail());
            
            if (filePart != null && filePart.getSize() > 0) {
                try (InputStream is = filePart.getInputStream()) {
                    ps.setBinaryStream(10, is, (int) filePart.getSize());
                }
            } else {
                ps.setNull(10, Types.BLOB);
            }
            
            ps.setInt(11, userId);
            ps.executeUpdate();
            
            try (ResultSet rs = ps.getGeneratedKeys()) {
                if (rs.next()) {
                    int hospitalId = rs.getInt(1);
                    responseData.put("hospitalId", hospitalId);
                }
            }
        }
        
        responseData.put("role", "hospital");
        responseData.put("verificationStatus", "PENDING");
        responseData.put("redirect", "/plans");
    }
    
    private boolean isEmailExists(Connection con, String email) throws SQLException {
        String sql = "SELECT COUNT(*) FROM users WHERE email = ?";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, email);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() && rs.getInt(1) > 0;
            }
        }
    }
    
    private boolean isValidEmail(String email) {
        if (email == null || email.isEmpty()) return false;
        String emailRegex = "^[a-zA-Z0-9_+&*-]+(?:\\.[a-zA-Z0-9_+&*-]+)*@(?:[a-zA-Z0-9-]+\\.)+[a-zA-Z]{2,7}$";
        return email.matches(emailRegex);
    }
    
    private String nullToEmpty(String str) {
        return str != null ? str : "";
    }
    
    private void sendRegistrationEmailAsync(String toEmail, String name, String role) {
        emailExecutor.submit(() -> {
            try {
                Message message = new MimeMessage(mailSession);
                message.setFrom(new InternetAddress(EMAIL_USERNAME, "CareSuite Hospital"));
                message.setRecipients(Message.RecipientType.TO, InternetAddress.parse(toEmail));
                message.setSubject("Welcome to CareSuite - Registration Successful!");
                message.setContent(getEmailTemplate(name, role), "text/html; charset=utf-8");
                
                Transport.send(message);
                System.out.println("Registration email sent to: " + toEmail);
            } catch (Exception e) {
                System.err.println("Failed to send email to " + toEmail + ": " + e.getMessage());
            }
        });
    }
    
    private String getEmailTemplate(String name, String role) {
        return "<!DOCTYPE html>" +
               "<html>" +
               "<head>" +
               "<meta charset='UTF-8'>" +
               "<style>" +
               "body { font-family: 'Segoe UI', sans-serif; background: #f5f7fa; padding: 20px; }" +
               ".container { max-width: 600px; margin: 0 auto; background: white; border-radius: 16px; overflow: hidden; box-shadow: 0 4px 12px rgba(46,125,50,0.1); }" +
               ".header { background: linear-gradient(135deg, #2e7d32, #1b5e20); color: white; padding: 30px 20px; text-align: center; }" +
               ".logo { font-size: 28px; font-weight: 700; margin-bottom: 10px; }" +
               ".logo span { color: #8bc34a; }" +
               ".content { padding: 40px 30px; }" +
               ".greeting { font-size: 20px; color: #1b5e20; margin-bottom: 25px; font-weight: 600; }" +
               ".message { font-size: 16px; color: #455a64; margin-bottom: 20px; line-height: 1.8; }" +
               ".details-box { background: #e8f5e9; border-left: 4px solid #2e7d32; padding: 20px; margin: 25px 0; border-radius: 0 8px 8px 0; }" +
               ".footer { background: #f8f9fa; padding: 25px 30px; text-align: center; color: #666; border-top: 1px solid #e0e0e0; }" +
               ".cta-button { display: inline-block; background: #2e7d32; color: white; padding: 14px 32px; text-decoration: none; border-radius: 8px; font-weight: 600; margin: 20px 0; }" +
               "</style>" +
               "</head>" +
               "<body>" +
               "<div class='container'>" +
               "<div class='header'>" +
               "<div class='logo'>Care<span>Suite</span></div>" +
               "<div>Welcome to Our Healthcare Family!</div>" +
               "</div>" +
               "<div class='content'>" +
               "<div class='greeting'>Hello " + name + "!</div>" +
               "<div class='message'>Congratulations! Your registration as a <strong>" + role + "</strong> on CareSuite has been successfully completed.</div>" +
               "<div class='details-box'>" +
               "<div><strong>Account Type:</strong> " + role + "</div>" +
               "<div><strong>Registration Status:</strong> ✓ Active</div>" +
               "</div>" +
               "<div style='text-align: center;'>" +
               "<a href='https://caresuite.app/login' class='cta-button'>Login to Your Dashboard</a>" +
               "</div>" +
               "</div>" +
               "<div class='footer'>" +
               "<p>Thank you for choosing CareSuite.</p>" +
               "<p>📧 support@caresuite.com</p>" +
               "</div>" +
               "</div>" +
               "</body>" +
               "</html>";
    }
}