<%@ page language="java" contentType="text/html; charset=UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ page import="javax.servlet.http.HttpSession" %>
<%@ page import="java.util.*" %>
<%@ page import="java.text.SimpleDateFormat" %>

<%
// Session validation
if(session == null || session.getAttribute("user_id") == null || !"doctor".equals(session.getAttribute("role"))) {
    response.sendRedirect("login.jsp");
    return;
}

int userId = 0;
int doctorId = 0;
String errorMessage = null;
String successMessage = null;

try {
    userId = Integer.parseInt(session.getAttribute("user_id").toString());
} catch (Exception e) {
    response.sendRedirect("login.jsp");
    return;
}

// Initialize doctor data
Map<String, String> doctorData = new HashMap<>();
doctorData.put("name", "");
doctorData.put("email", "");
doctorData.put("specialization", "");
doctorData.put("gender", "Male");
doctorData.put("contact", "");
doctorData.put("hospital_id", "");
doctorData.put("hospital_name", "");
doctorData.put("license_number", "");
doctorData.put("license_authority", "");
doctorData.put("qualification", "");
doctorData.put("experience_years", "0");
doctorData.put("consultation_fee", "0.00");
doctorData.put("available_online", "1");
doctorData.put("profile_status", "pending");

// Store slots data
List<Map<String, String>> doctorSlots = new ArrayList<>();
List<Map<String, String>> hospitals = new ArrayList<>();

// Specializations for dropdown
List<String> specializations = Arrays.asList(
    "Cardiology", "Neurology", "Pediatrics", "Orthopedic", "Dermatology", 
    "General Physician", "General Medicine", "Psychiatry", "Orthopedics",
    "Radiology", "Plastic Surgery", "Oncology", "skincare", "neurologist"
);

Connection con = null;
PreparedStatement ps = null;
ResultSet rs = null;

try {
    Class.forName("com.mysql.cj.jdbc.Driver");
    con = DriverManager.getConnection(
        "jdbc:mysql://findmyflat-db-poc.mysql.database.azure.com:3306/mediconnect" +
        "?useSSL=true&requireSSL=true&verifyServerCertificate=false&allowPublicKeyRetrieval=true",
        "fmfadmin",
        "@Azure#2025Db!"
    );

    // First, get doctor_id from doctors table
    ps = con.prepareStatement("SELECT id FROM doctors WHERE user_id = ?");
    ps.setInt(1, userId);
    rs = ps.executeQuery();
    if (rs.next()) {
        doctorId = rs.getInt("id");
    } else {
        errorMessage = "Doctor profile not found!";
        // Create a basic doctor entry if not exists
        ps = con.prepareStatement(
            "INSERT INTO doctors (user_id, name, specialization, profile_status) " +
            "SELECT id, name, 'General Physician', 'pending' FROM users WHERE id = ?",
            Statement.RETURN_GENERATED_KEYS
        );
        ps.setInt(1, userId);
        ps.executeUpdate();
        rs = ps.getGeneratedKeys();
        if (rs.next()) {
            doctorId = rs.getInt(1);
        }
    }
    if (rs != null) rs.close();
    if (ps != null) ps.close();

    // Check if form was submitted
    if ("POST".equalsIgnoreCase(request.getMethod())) {
        // Get form data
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
        
        // Parse numeric values safely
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
        
        // Update doctor information
        ps = con.prepareStatement(
            "UPDATE doctors SET " +
            "name = ?, contact = ?, gender = ?, specialization = ?, " +
            "qualification = ?, experience_years = ?, consultation_fee = ?, " +
            "license_number = ?, license_authority = ?, " +
            "available_online = ?, profile_status = ? " +
            "WHERE user_id = ?"
        );
        
        ps.setString(1, name != null ? name : "");
        ps.setString(2, contact != null ? contact : "");
        ps.setString(3, gender != null ? gender : "Male");
        ps.setString(4, specialization != null ? specialization : "");
        ps.setString(5, qualification != null ? qualification : "");
        ps.setInt(6, experienceYears);
        ps.setDouble(7, consultationFee);
        ps.setString(8, licenseNumber != null ? licenseNumber : "");
        ps.setString(9, licenseAuthority != null ? licenseAuthority : "");
        ps.setInt(10, "1".equals(availableOnline) ? 1 : 0);
        ps.setString(11, profileStatus != null ? profileStatus : "pending");
        ps.setInt(12, userId);
        
        int rowsUpdated = ps.executeUpdate();
        if (rowsUpdated > 0) {
            successMessage = "Profile updated successfully!";
        }
        if (ps != null) ps.close();
        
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
    }

    // Fetch doctor information
    ps = con.prepareStatement(
        "SELECT d.*, u.email " +
        "FROM doctors d " +
        "JOIN users u ON d.user_id = u.id " +
        "WHERE d.user_id = ?"
    );
    ps.setInt(1, userId);
    rs = ps.executeQuery();
    
    if (rs.next()) {
        doctorId = rs.getInt("id");
        doctorData.put("name", rs.getString("name") != null ? rs.getString("name") : "");
        doctorData.put("email", rs.getString("email") != null ? rs.getString("email") : "");
        doctorData.put("specialization", rs.getString("specialization") != null ? rs.getString("specialization") : "");
        doctorData.put("gender", rs.getString("gender") != null ? rs.getString("gender") : "Male");
        doctorData.put("contact", rs.getString("contact") != null ? rs.getString("contact") : "");
        doctorData.put("hospital_id", rs.getString("hospital_id") != null ? rs.getString("hospital_id") : "");
        doctorData.put("license_number", rs.getString("license_number") != null ? rs.getString("license_number") : "");
        doctorData.put("license_authority", rs.getString("license_authority") != null ? rs.getString("license_authority") : "");
        doctorData.put("qualification", rs.getString("qualification") != null ? rs.getString("qualification") : "");
        doctorData.put("experience_years", rs.getString("experience_years") != null ? rs.getString("experience_years") : "0");
        doctorData.put("consultation_fee", rs.getString("consultation_fee") != null ? rs.getString("consultation_fee") : "0.00");
        doctorData.put("available_online", rs.getString("available_online") != null ? rs.getString("available_online") : "1");
        doctorData.put("profile_status", rs.getString("profile_status") != null ? rs.getString("profile_status") : "pending");
    }
    if (rs != null) rs.close();
    if (ps != null) ps.close();

    // Fetch doctor slots
    if (doctorId > 0) {
        ps = con.prepareStatement(
            "SELECT ds.*, h.name as hospital_name " +
            "FROM doctor_slots ds " +
            "LEFT JOIN hospitals h ON ds.hospital_id = h.id " +
            "WHERE ds.doctor_id = ? ORDER BY start_time"
        );
        ps.setInt(1, doctorId);
        rs = ps.executeQuery();
        
        while (rs.next()) {
            Map<String, String> slot = new HashMap<>();
            slot.put("id", rs.getString("id"));
            slot.put("hospital_id", rs.getString("hospital_id"));
            slot.put("hospital_name", rs.getString("hospital_name") != null ? rs.getString("hospital_name") : "Not Assigned");
            slot.put("start_time", rs.getString("start_time"));
            slot.put("end_time", rs.getString("end_time"));
            doctorSlots.add(slot);
        }
        if (rs != null) rs.close();
        if (ps != null) ps.close();
    }

    // Fetch hospitals for dropdown
    ps = con.prepareStatement("SELECT id, name FROM hospitals ORDER BY name");
    rs = ps.executeQuery();
    
    while (rs.next()) {
        Map<String, String> hospital = new HashMap<>();
        hospital.put("id", rs.getString("id"));
        hospital.put("name", rs.getString("name"));
        hospitals.add(hospital);
    }

} catch (Exception e) {
    e.printStackTrace();
    errorMessage = "Error loading data: " + e.getMessage();
} finally {
    try { if (rs != null) rs.close(); } catch (SQLException e) {}
    try { if (ps != null) ps.close(); } catch (SQLException e) {}
    try { if (con != null) con.close(); } catch (SQLException e) {}
}
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Edit Profile | Doctor Dashboard</title>
    
    <!-- Bootstrap CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/css/bootstrap.min.css" rel="stylesheet">
    <!-- Font Awesome -->
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    
    <style>
        :root {
    /* Primary Medical Green */
    --primary-color: #2e7d32;
    --primary-dark: #1b5e20;
    --primary-light: #4caf50;

    /* Secondary & Info */
    --secondary-color: #26a69a;   /* Teal */
    --info-color: #29b6f6;        /* Accent blue */

    /* Neutrals */
    --light-gray: #f8f9fa;
    --medium-gray: #e9ecef;
    --dark-gray: #495057;
    --text-dark: #212529;

    /* Status Colors */
    --warning-color: #ffc107;
    --danger-color: #f44336;

    /* UI Shape */
    --card-radius: 16px;

    /* Elevation (green-tinted, medical UI) */
    --shadow: 0 2px 10px rgba(46, 125, 50, 0.08);
    --shadow-lg: 0 4px 20px rgba(46, 125, 50, 0.12);

    /* Motion */
    --transition: all 0.3s ease;
}

        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        body {
            font-family: 'Inter', -apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif;
            background: linear-gradient(135deg, #f0fdf4 0%, #f8fafc 100%);
            color: var(--text-dark);
            line-height: 1.6;
            min-height: 100vh;
        }

        /* Dashboard Layout */
        .dashboard-container {
            display: flex;
            min-height: 100vh;
        }

        /* Sidebar - Green Theme */
        .sidebar {
            width: 280px;
            background: linear-gradient(180deg, var(--primary-dark) 0%, var(--primary-color) 100%);
            color: white;
            padding: 2rem 0;
            position: fixed;
            height: 100vh;
            z-index: 1000;
            box-shadow: var(--shadow-lg);
            transition: var(--transition);
        }

        .sidebar-header {
            padding: 0 2rem 2rem;
            border-bottom: 1px solid rgba(255, 255, 255, 0.15);
        }

        .brand {
            display: flex;
            align-items: center;
            gap: 12px;
            font-weight: 700;
            font-size: 1.5rem;
        }

        .brand-icon {
            background: rgba(255, 255, 255, 0.25);
            width: 48px;
            height: 48px;
            border-radius: 12px;
            display: flex;
            align-items: center;
            justify-content: center;
            backdrop-filter: blur(10px);
        }

        .doctor-profile {
            padding: 2rem;
            text-align: center;
            border-bottom: 1px solid rgba(255, 255, 255, 0.15);
        }

        .doctor-avatar {
            width: 100px;
            height: 100px;
            border-radius: 50%;
            background: linear-gradient(135deg, rgba(255, 255, 255, 0.25), rgba(255, 255, 255, 0.15));
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 2.5rem;
            margin: 0 auto 1.5rem;
            border: 4px solid rgba(255, 255, 255, 0.3);
            backdrop-filter: blur(10px);
            box-shadow: 0 8px 32px rgba(0, 0, 0, 0.1);
        }

        .nav-menu {
            list-style: none;
            padding: 1rem 0;
        }

        .nav-item {
            margin-bottom: 0.5rem;
        }

        .nav-link {
            display: flex;
            align-items: center;
            gap: 15px;
            padding: 1rem 2rem;
            color: rgba(255, 255, 255, 0.9);
            text-decoration: none;
            border-radius: 12px;
            margin: 0 1rem;
            transition: var(--transition);
            position: relative;
            overflow: hidden;
        }

        .nav-link:hover {
            background: rgba(255, 255, 255, 0.15);
            color: white;
            transform: translateX(5px);
        }

        .nav-link.active {
            background: rgba(255, 255, 255, 0.2);
            color: white;
            box-shadow: 0 4px 12px rgba(0, 0, 0, 0.1);
        }

        .nav-link.active::before {
            content: '';
            position: absolute;
            left: 0;
            top: 0;
            height: 100%;
            width: 4px;
            background: white;
            border-radius: 0 4px 4px 0;
        }

        .nav-icon {
            width: 24px;
            text-align: center;
            font-size: 1.1rem;
        }

        /* Main Content */
        .main-content {
            flex: 1;
            margin-left: 280px;
            padding: 2rem;
            min-height: 100vh;
        }

        /* Top Header */
        .top-header {
            background: white;
            border-radius: var(--card-radius);
            padding: 1.5rem 2rem;
            margin-bottom: 2rem;
            box-shadow: var(--shadow-lg);
            display: flex;
            justify-content: space-between;
            align-items: center;
            flex-wrap: wrap;
            gap: 1rem;
            border-left: 6px solid var(--primary-color);
        }

        .welcome-section h1 {
            font-size: 1.875rem;
            font-weight: 700;
            color: var(--primary-dark);
            margin-bottom: 0.5rem;
        }

        .welcome-section p {
            color: var(--dark-gray);
            margin-bottom: 0;
            font-size: 1.1rem;
        }

        /* Form Styles */
        .profile-form-container {
            background: white;
            border-radius: var(--card-radius);
            padding: 2.5rem;
            box-shadow: var(--shadow-lg);
            margin-bottom: 2rem;
        }

        .form-section {
            margin-bottom: 3rem;
        }

        .section-title {
            color: var(--primary-dark);
            font-weight: 700;
            margin-bottom: 1.5rem;
            padding-bottom: 0.75rem;
            border-bottom: 2px solid var(--primary-light);
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .section-title i {
            color: var(--primary-color);
            font-size: 1.2rem;
        }

        .form-group {
            margin-bottom: 1.5rem;
        }

        .form-label {
            font-weight: 600;
            color: var(--text-dark);
            margin-bottom: 0.5rem;
            display: flex;
            align-items: center;
            gap: 5px;
        }

        .form-label i {
            color: var(--primary-color);
            font-size: 0.9rem;
        }

        .form-control, .form-select {
            padding: 0.75rem 1rem;
            border: 2px solid var(--medium-gray);
            border-radius: 12px;
            font-size: 0.95rem;
            transition: var(--transition);
            background: white;
        }

        .form-control:focus, .form-select:focus {
            outline: none;
            border-color: var(--primary-color);
            box-shadow: 0 0 0 3px var(--primary-light);
        }

        .form-control[readonly] {
            background-color: var(--light-gray);
            cursor: not-allowed;
        }

        .form-text {
            font-size: 0.875rem;
            color: var(--dark-gray);
            margin-top: 0.25rem;
        }

        /* Slots Management */
        .slots-container {
            border: 2px dashed var(--medium-gray);
            border-radius: var(--card-radius);
            padding: 1.5rem;
            background: var(--light-gray);
        }

        .slot-card {
            background: white;
            border-radius: 12px;
            padding: 1rem 1.5rem;
            margin-bottom: 1rem;
            box-shadow: var(--shadow);
            transition: var(--transition);
        }

        .slot-card:hover {
            transform: translateY(-2px);
            box-shadow: var(--shadow-lg);
        }

        .slot-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 1rem;
        }

        .slot-time {
            font-weight: 600;
            color: var(--primary-dark);
            font-size: 1.1rem;
        }

        .slot-hospital {
            color: var(--dark-gray);
            font-size: 0.9rem;
        }

        .btn-remove-slot {
            color: var(--danger-color);
            background: none;
            border: none;
            font-size: 1.2rem;
            cursor: pointer;
            transition: var(--transition);
        }

        .btn-remove-slot:hover {
            transform: scale(1.1);
        }

        /* Add Slot Button */
        .btn-add-slot {
            background: var(--primary-light);
            color: var(--primary-color);
            border: 2px dashed var(--primary-color);
            border-radius: 12px;
            padding: 1.5rem;
            text-align: center;
            cursor: pointer;
            transition: var(--transition);
            font-weight: 600;
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 10px;
            margin-top: 1rem;
        }

        .btn-add-slot:hover {
            background: var(--primary-color);
            color: white;
            transform: translateY(-2px);
        }

        /* Action Buttons */
        .action-buttons {
            display: flex;
            gap: 1rem;
            justify-content: flex-end;
            padding-top: 2rem;
            border-top: 1px solid var(--medium-gray);
        }

        .btn-save {
            background: linear-gradient(135deg, var(--primary-color), var(--primary-dark));
            color: white;
            border: none;
            border-radius: 12px;
            padding: 0.75rem 2rem;
            font-weight: 600;
            transition: var(--transition);
        }

        .btn-save:hover {
            transform: translateY(-2px);
            box-shadow: 0 10px 20px rgba(16, 185, 129, 0.3);
        }

        .btn-cancel {
            background: white;
            color: var(--dark-gray);
            border: 2px solid var(--medium-gray);
            border-radius: 12px;
            padding: 0.75rem 2rem;
            font-weight: 600;
            transition: var(--transition);
        }

        .btn-cancel:hover {
            background: var(--light-gray);
            transform: translateY(-2px);
        }

        /* Responsive Design */
        @media (max-width: 768px) {
            .sidebar {
                width: 80px;
                padding: 1rem 0;
            }
            
            .sidebar .brand-text,
            .sidebar .nav-text,
            .sidebar .doctor-profile {
                display: none;
            }
            
            .sidebar .brand-icon {
                width: 40px;
                height: 40px;
            }
            
            .main-content {
                margin-left: 80px;
                padding: 1rem;
            }
            
            .top-header {
                padding: 1.25rem 1.5rem;
            }
            
            .profile-form-container {
                padding: 1.5rem;
            }
            
            .action-buttons {
                flex-direction: column;
            }
        }

        @media (max-width: 576px) {
            .slot-card {
                padding: 1rem;
            }
            
            .slot-header {
                flex-direction: column;
                align-items: flex-start;
                gap: 0.5rem;
            }
            
            .form-row {
                flex-direction: column;
            }
        }

        /* Custom Checkbox */
        .form-check-input:checked {
            background-color: var(--primary-color);
            border-color: var(--primary-color);
        }

        /* Time Input Group */
        .time-input-group {
            display: flex;
            align-items: center;
            gap: 1rem;
        }

        .time-separator {
            font-weight: bold;
            color: var(--dark-gray);
        }

        /* Validation States */
        .is-invalid {
            border-color: var(--danger-color) !important;
        }

        .invalid-feedback {
            color: var(--danger-color);
            font-size: 0.875rem;
            margin-top: 0.25rem;
        }

        /* Success Alert */
        .alert-success {
            background: var(--primary-light);
            color: var(--primary-dark);
            border: none;
            border-radius: var(--card-radius);
            border-left: 4px solid var(--primary-color);
        }

        /* Custom Scrollbar */
        ::-webkit-scrollbar {
            width: 8px;
            height: 8px;
        }

        ::-webkit-scrollbar-track {
            background: var(--light-gray);
            border-radius: 4px;
        }

        ::-webkit-scrollbar-thumb {
            background: var(--primary-color);
            border-radius: 4px;
        }

        ::-webkit-scrollbar-thumb:hover {
            background: var(--primary-dark);
        }
    </style>
</head>
<body>
    <div class="dashboard-container">
        <!-- Sidebar -->
        <div class="sidebar">
            <div class="sidebar-header">
                <div class="brand">
                    <div class="br">
                         <img src="uploads/logo.png" alt="CareSuite Logo" style="width: 40px; height: 40px; object-fit: contain;border-radius: 50%;">
                    </div>
                    <span class="brand-text">CareSuite</span>
                </div>
            </div>
            
            <div class="doctor-profile">
                <div class="doctor-avatar">
                    <i class="fas fa-user-md"></i>
                </div>
                <h6 class="mb-2 fw-bold">Dr. <%= doctorData.get("name") %></h6>
                <p class="small mb-0 opacity-90"><i class="fas fa-star me-1"></i> <%= doctorData.get("specialization") %></p>
            </div>
            
            <ul class="nav-menu">
                <li class="nav-item">
                    <a href="doctorDashboard.jsp" class="nav-link ">
                        <i class="fas fa-calendar-check nav-icon"></i>
                        <span class="nav-text">Dashboard</span>
                    </a>
                </li>
                <li class="nav-item">
                    <a href="#" class="nav-link ">
                        <i class="fas fa-calendar-day nav-icon"></i>
                        <span class="nav-text">My Appointments</span>
                    </a>
                </li>
                <li class="nav-item">
                    <a href="doctor-patients.jsp" class="nav-link">
                        <i class="fas fa-user-injured nav-icon"></i>
                        <span class="nav-text">My Patients</span>
                    </a>
                </li>
                <li class="nav-item">
                    <a href="doctor-prescriptions.jsp" class="nav-link">
                        <i class="fas fa-prescription-bottle-medical nav-icon"></i>
                        <span class="nav-text">Prescriptions</span>
                    </a>
                </li>
                <li class="nav-item">
                    <a href="doctors_shedule.jsp" class="nav-link">
                        <i class="fas fa-calendar-alt nav-icon"></i>
                        <span class="nav-text">Schedule</span>
                    </a>
                </li>
                <li class="nav-item">
                    <a href="doctors_profile.jsp" class="nav-link active">
                        <i class="fas fa-user-circle nav-icon"></i>
                        <span class="nav-text">Profile</span>
                    </a>
                </li>
                <li class="nav-item mt-4 pt-3 border-top border-white-10 mx-3">
                    <a href="logout.jsp" class="nav-link">
                        <i class="fas fa-sign-out-alt nav-icon"></i>
                        <span class="nav-text">Logout</span>
                    </a>
                </li>
            </ul>
        </div>

        <!-- Main Content -->
        <div class="main-content">
            <!-- Top Header -->
            <div class="top-header">
                <div class="welcome-section">
                    <h1><i class="fas fa-user-edit me-2 text-primary"></i>Edit Profile</h1>
                    <p><i class="fas fa-user-md me-1"></i> Update your professional information and schedule</p>
                </div>
                
            </div>

            <!-- Messages -->
            <% if (errorMessage != null) { %>
                <div class="alert alert-danger alert-dismissible fade show" role="alert" style="border-radius: var(--card-radius); margin-bottom: 1.5rem;">
                    <i class="fas fa-exclamation-triangle me-2"></i>
                    <%= errorMessage %>
                    <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                </div>
            <% } %>
            
            <% if (successMessage != null) { %>
                <div class="alert alert-success alert-dismissible fade show" role="alert" style="border-radius: var(--card-radius); margin-bottom: 1.5rem;">
                    <i class="fas fa-check-circle me-2"></i>
                    <%= successMessage %>
                    <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                </div>
            <% } %>

            <!-- Profile Form -->
            <form method="POST" action="UpdateDoctorProfileServlet" class="profile-form-container" id="profileForm">
                <!-- Hidden field for deleted slots -->
                <input type="hidden" name="deleted_slots" id="deletedSlots">
                
                <!-- Personal Information Section -->
                <div class="form-section">
                    <h3 class="section-title">
                        <i class="fas fa-user-md"></i> Personal Information
                    </h3>
                    
                    <div class="row">
                        <div class="col-md-6">
                            <div class="form-group">
                                <label class="form-label">
                                    <i class="fas fa-signature"></i> Full Name
                                </label>
                                <input type="text" class="form-control" name="name" 
                                       value="<%= doctorData.get("name") %>" required>
                            </div>
                        </div>
                        
                        <div class="col-md-6">
                            <div class="form-group">
                                <label class="form-label">
                                    <i class="fas fa-envelope"></i> Email Address
                                </label>
                                <input type="email" class="form-control" 
                                       value="<%= doctorData.get("email") %>" readonly>
                                <small class="form-text">Email cannot be changed. Contact admin for email updates.</small>
                            </div>
                        </div>
                    </div>
                    
                    <div class="row">
                        <div class="col-md-6">
                            <div class="form-group">
                                <label class="form-label">
                                    <i class="fas fa-phone"></i> Contact Number
                                </label>
                                <input type="tel" class="form-control" name="contact" 
                                       value="<%= doctorData.get("contact") %>" 
                                       placeholder="e.g., +91 9876543210">
                            </div>
                        </div>
                        
                        <div class="col-md-6">
                            <div class="form-group">
                                <label class="form-label">
                                    <i class="fas fa-venus-mars"></i> Gender
                                </label>
                                <select class="form-select" name="gender">
                                    <option value="Male" <%= "Male".equals(doctorData.get("gender")) ? "selected" : "" %>>Male</option>
                                    <option value="Female" <%= "Female".equals(doctorData.get("gender")) ? "selected" : "" %>>Female</option>
                                    <option value="Other" <%= "Other".equals(doctorData.get("gender")) ? "selected" : "" %>>Other</option>
                                    <option value="Prefer not to say" <%= "Prefer not to say".equals(doctorData.get("gender")) ? "selected" : "" %>>Prefer not to say</option>
                                </select>
                            </div>
                        </div>
                    </div>
                </div>

                <!-- Professional Information Section -->
                <div class="form-section">
                    <h3 class="section-title">
                        <i class="fas fa-briefcase-medical"></i> Professional Information
                    </h3>
                    
                    <div class="row">
                        <div class="col-md-6">
                            <div class="form-group">
                                <label class="form-label">
                                    <i class="fas fa-stethoscope"></i> Specialization
                                </label>
                                <select class="form-select" name="specialization" required>
                                    <option value="">Select Specialization</option>
                                    <% for (String spec : specializations) { %>
                                        <option value="<%= spec %>" 
                                                <%= spec.equals(doctorData.get("specialization")) ? "selected" : "" %>>
                                            <%= spec %>
                                        </option>
                                    <% } %>
                                </select>
                            </div>
                        </div>
                        
                        <div class="col-md-6">
                            <div class="form-group">
                                <label class="form-label">
                                    <i class="fas fa-graduation-cap"></i> Qualification
                                </label>
                                <input type="text" class="form-control" name="qualification" 
                                       value="<%= doctorData.get("qualification") %>" 
                                       placeholder="e.g., MBBS, MD (Dermatology)">
                            </div>
                        </div>
                    </div>
                    
                    <div class="row">
                        <div class="col-md-6">
                            <div class="form-group">
                                <label class="form-label">
                                    <i class="fas fa-calendar-alt"></i> Years of Experience
                                </label>
                                <input type="number" class="form-control" name="experience_years" 
                                       value="<%= doctorData.get("experience_years") %>" min="0" max="50">
                            </div>
                        </div>
                        
                        <div class="col-md-6">
                            <div class="form-group">
                                <label class="form-label">
                                    <i class="fas fa-rupee-sign"></i> Consultation Fee (₹)
                                </label>
                                <input type="number" class="form-control" name="consultation_fee" 
                                       value="<%= doctorData.get("consultation_fee") %>" min="0" step="50">
                            </div>
                        </div>
                    </div>
                    
                    <div class="row">
                        <div class="col-md-6">
                            <div class="form-group">
                                <label class="form-label">
                                    <i class="fas fa-id-card"></i> Medical License Number
                                </label>
                                <input type="text" class="form-control" name="license_number" 
                                       value="<%= doctorData.get("license_number") %>" 
                                       placeholder="Enter your medical license number">
                            </div>
                        </div>
                        
                        <div class="col-md-6">
                            <div class="form-group">
                                <label class="form-label">
                                    <i class="fas fa-landmark"></i> License Authority
                                </label>
                                <input type="text" class="form-control" name="license_authority" 
                                       value="<%= doctorData.get("license_authority") %>" 
                                       placeholder="e.g., MCI, State Medical Council">
                            </div>
                        </div>
                    </div>
                </div>

                <!-- Schedule Slots Section -->
                <div class="form-section">
                    <h3 class="section-title">
                        <i class="fas fa-clock"></i> Consultation Schedule
                    </h3>
                    
                    <div class="form-group">
                        <label class="form-label">
                            <i class="fas fa-video"></i> Available for Online Consultation
                        </label>
                        <div class="form-check form-switch">
                            <input class="form-check-input" type="checkbox" role="switch" 
                                   name="available_online" value="1" 
                                   <%= "1".equals(doctorData.get("available_online")) ? "checked" : "" %>>
                            <label class="form-check-label">Enable online video consultations</label>
                        </div>
                    </div>
                    
                    <div class="form-group">
                        <label class="form-label">
                            <i class="fas fa-calendar-day"></i> Consultation Slots
                        </label>
                        <div class="slots-container" id="slotsContainer">
                            <% 
                            int slotCounter = 0;
                            for (Map<String, String> slot : doctorSlots) { 
                                slotCounter++;
                            %>
                            <div class="slot-card" data-slot-id="<%= slot.get("id") %>">
                                <div class="slot-header">
                                    <div>
                                        <span class="slot-time">
                                            Slot <%= slotCounter %>
                                        </span>
                                        <div class="slot-hospital">
                                            <i class="fas fa-hospital"></i> <%= slot.get("hospital_name") %>
                                        </div>
                                    </div>
                                    <button type="button" class="btn-remove-slot" onclick="removeSlot('<%= slot.get("id") %>', this)">
                                        <i class="fas fa-trash"></i>
                                    </button>
                                </div>
                                <div class="row">
                                    <input type="hidden" name="slot_id" value="<%= slot.get("id") %>">
                                    
                                    <div class="col-md-4">
                                        <div class="form-group">
                                            <label class="form-label small">Hospital</label>
                                            <input type="text" class="form-control" name="Hospitalname" 
                                                   value=" <%= slot.get("hospital_name") %>" readonly>
                                        </div>
                                    </div>
                                    
                                    <div class="col-md-4">
                                        <div class="form-group">
                                            <label class="form-label small">Start Time</label>
                                            <input type="time" class="form-control" name="start_time" 
                                                   value="<%= slot.get("start_time") %>" required>
                                        </div>
                                    </div>
                                    
                                    <div class="col-md-4">
                                        <div class="form-group">
                                            <label class="form-label small">End Time</label>
                                            <input type="time" class="form-control" name="end_time" 
                                                   value="<%= slot.get("end_time") %>" required>
                                        </div>
                                    </div>
                                </div>
                            </div>
                            <% } %>
                            
                            <!-- New Slot Template (hidden) -->
                            
                        </div>
                        
                        
                    </div>
                </div>

                <!-- Profile Status Section -->
                <div class="form-section">
                    <h3 class="section-title">
                        <i class="fas fa-user-check"></i> Profile Status
                    </h3>
                    
                    <div class="form-group">
                        <label class="form-label">
                            <i class="fas fa-toggle-on"></i> Profile Status
                        </label>
                        <select class="form-select" name="profile_status">
                            <option value="pending" <%= "pending".equals(doctorData.get("profile_status")) ? "selected" : "" %>>Pending Approval</option>
                            <option value="active" <%= "active".equals(doctorData.get("profile_status")) ? "selected" : "" %>>Active</option>
                            <option value="inactive" <%= "inactive".equals(doctorData.get("profile_status")) ? "selected" : "" %>>Inactive</option>
                            <option value="verified" <%= "verified".equals(doctorData.get("profile_status")) ? "selected" : "" %>>Verified</option>
                        </select>
                        <small class="form-text">Set your profile visibility status. "Verified" requires admin approval.</small>
                    </div>
                </div>

                <!-- Action Buttons -->
                <div class="action-buttons">
                    <button type="button" class="btn btn-cancel" onclick="window.location.href='doctor-profile.jsp'">
                        <i class="fas fa-times"></i> Cancel
                    </button>
                    <button type="submit" class="btn btn-save">
                        <i class="fas fa-save"></i> Save Changes
                    </button>
                </div>
            </form>
        </div>
    </div>

    <!-- Scripts -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/js/bootstrap.bundle.min.js"></script>
    <script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
    
    <script>
        // Array to store deleted slot IDs
        let deletedSlots = [];
        
        // Function to remove an existing slot
        function removeSlot(slotId, button) {
            if (confirm('Are you sure you want to remove this time slot?')) {
                // Add to deleted slots array
                if (slotId && slotId != 'new') {
                    deletedSlots.push(slotId);
                    document.getElementById('deletedSlots').value = deletedSlots.join(',');
                }
                
                // Remove from DOM
                const slotCard = button.closest('.slot-card');
                slotCard.remove();
                
                updateSlotNumbers();
            }
        }
        
        // Function to remove a new slot (not yet saved)
        function removeNewSlot(button) {
            const slotCard = button.closest('.slot-card');
            slotCard.remove();
            updateSlotNumbers();
        }
        
        // Function to add a new slot
        function addNewSlot() {
            const container = document.getElementById('slotsContainer');
            const template = document.getElementById('newSlotTemplate');
            const newSlot = template.cloneNode(true);
            
            newSlot.classList.remove('d-none');
            newSlot.removeAttribute('id');
            
            // Insert before the add button
            const addButton = document.querySelector('.btn-add-slot');
            container.insertBefore(newSlot, addButton);
            
            updateSlotNumbers();
        }
        
        // Function to update slot numbers
        function updateSlotNumbers() {
            const slotCards = document.querySelectorAll('.slot-card:not(#newSlotTemplate)');
            slotCards.forEach((card, index) => {
                const timeSpan = card.querySelector('.slot-time');
                if (timeSpan) {
                    const startTime = card.querySelector('[name="start_time"]').value;
                    const endTime = card.querySelector('[name="end_time"]').value;
                    
                    if (startTime && endTime) {
                        timeSpan.textContent = 'Slot ' + (index + 1) + ': ' + startTime + ' - ' + endTime;
                    } else {
                        timeSpan.textContent = 'Slot ' + (index + 1);
                    }
                    
                    // Update hospital name display
                    const hospitalSelect = card.querySelector('[name="hospital_id"]');
                    const hospitalDisplay = card.querySelector('.slot-hospital');
                    if (hospitalSelect && hospitalDisplay) {
                        const selectedOption = hospitalSelect.options[hospitalSelect.selectedIndex];
                        if (selectedOption.textContent) {
                            hospitalDisplay.innerHTML = '<i class="fas fa-hospital"></i> ' + selectedOption.textContent;
                        }
                    }
                }
            });
        }
        
        // Add event listeners for time changes
        document.addEventListener('change', function(e) {
            if (e.target.name == 'start_time' || e.target.name == 'end_time' || e.target.name == 'hospital_id') {
                updateSlotNumbers();
            }
        });
        
        // Form validation
        document.getElementById('profileForm').addEventListener('submit', function(e) {
            let isValid = true;
            const requiredFields = this.querySelectorAll('[required]');
            
            requiredFields.forEach(function(field) {
                if (!field.value.trim()) {
                    field.classList.add('is-invalid');
                    isValid = false;
                } else {
                    field.classList.remove('is-invalid');
                }
            });
            
            // Validate time slots
            const startTimes = this.querySelectorAll('[name="start_time"]');
            const endTimes = this.querySelectorAll('[name="end_time"]');
            
            for (let i = 0; i < startTimes.length; i++) {
                const startTime = startTimes[i].value;
                const endTime = endTimes[i].value;
                
                if (startTime && endTime) {
                    if (startTime >= endTime) {
                        alert('End time must be after start time for all slots!');
                        isValid = false;
                        break;
                    }
                }
            }
            
            if (!isValid) {
                e.preventDefault();
                alert('Please fill in all required fields correctly.');
            }
        });
        
        // Initialize slot numbers
        document.addEventListener('DOMContentLoaded', function() {
            updateSlotNumbers();
        });
    </script>
</body>
</html>