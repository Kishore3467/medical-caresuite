<%@ page language="java" contentType="text/html; charset=UTF-8" %>
<%@ page import="java.sql.*, java.util.*, java.text.*" %>
<%@ page import="javax.servlet.http.HttpSession" %>

<%
// Validate doctor login
if(session == null || session.getAttribute("user_id") == null || !"doctor".equals(session.getAttribute("role"))) {
    response.sendRedirect("login.jsp");
    return;
}

int doctorId = 0;
int userId = 0;
String doctorName = "";
String doctorEmail = "";
String doctorSpecialty = "";
String doctorGender = "";
String doctorContact = "";
String hospitalName = "";
String licenseNumber = "";
String licenseAuthority = "";
String qualification = "";
String errorMessage = null;

// Profile details
int hospitalId = 0;
int experienceYears = 0;
double consultationFee = 0.0;
boolean licenseVerified = false;
boolean availableOnline = true;
String profileStatus = "pending";

// Additional stats
int totalPatients = 0;
int totalAppointments = 0;
int completedAppointments = 0;
double totalEarnings = 0.0;

Connection conn = null;
PreparedStatement ps = null;
ResultSet rs = null;

try {
    userId = (int) session.getAttribute("user_id");
} catch (Exception e) {
    response.sendRedirect("login.jsp");
    return;
}

try {
    Class.forName("com.mysql.cj.jdbc.Driver");
    conn = DriverManager.getConnection(
        "jdbc:mysql://findmyflat-db-poc.mysql.database.azure.com:3306/mediconnect" +
        "?useSSL=true&requireSSL=true&verifyServerCertificate=false&allowPublicKeyRetrieval=true",
        "fmfadmin",
        "@Azure#2025Db!"
    );

    // Get doctor profile information
    String doctorSql = 
        "SELECT d.*, h.name AS hospital_name " +
        "FROM doctors d " +
        "LEFT JOIN hospitals h ON d.hospital_id = h.id " +
        "WHERE d.user_id = ?";
    
    ps = conn.prepareStatement(doctorSql);
    ps.setInt(1, userId);
    rs = ps.executeQuery();

    if (rs.next()) {
        doctorId = rs.getInt("id");
        doctorName = rs.getString("name");
        doctorEmail = rs.getString("email");
        doctorSpecialty = rs.getString("specialization");
        doctorGender = rs.getString("gender");
        doctorContact = rs.getString("contact");
        hospitalId = rs.getInt("hospital_id");
        hospitalName = rs.getString("hospital_name");
        licenseNumber = rs.getString("license_number");
        licenseAuthority = rs.getString("license_authority");
        licenseVerified = rs.getBoolean("license_verified");
        qualification = rs.getString("qualification");
        experienceYears = rs.getInt("experience_years");
        consultationFee = rs.getDouble("consultation_fee");
        availableOnline = rs.getBoolean("available_online");
        profileStatus = rs.getString("profile_status");
    }
    rs.close();
    ps.close();

    if (doctorId > 0) {
        // Get statistics
        // Total patients
        String patientSql = 
            "SELECT COUNT(DISTINCT patient_id) as total_patients " +
            "FROM appointments " +
            "WHERE doctor_id = ?";
        
        ps = conn.prepareStatement(patientSql);
        ps.setInt(1, doctorId);
        rs = ps.executeQuery();
        if (rs.next()) {
            totalPatients = rs.getInt("total_patients");
        }
        rs.close();
        ps.close();

        // Appointments stats
        String appointmentSql = 
            "SELECT " +
            "COUNT(*) as total_appointments, " +
            "COUNT(CASE WHEN status = 'completed' THEN 1 END) as completed_appointments, " +
            "SUM(CASE WHEN status = 'completed' THEN ? ELSE 0 END) as total_earnings " +
            "FROM appointments " +
            "WHERE doctor_id = ?";
        
        ps = conn.prepareStatement(appointmentSql);
        ps.setDouble(1, consultationFee);
        ps.setInt(2, doctorId);
        rs = ps.executeQuery();
        if (rs.next()) {
            totalAppointments = rs.getInt("total_appointments");
            completedAppointments = rs.getInt("completed_appointments");
            totalEarnings = rs.getDouble("total_earnings");
        }
        rs.close();
        ps.close();
    }

} catch (Exception e) {
    errorMessage = "Database Error: " + e.getMessage();
    e.printStackTrace();
} finally {
    if (rs != null) try { rs.close(); } catch (Exception ignored) {}
    if (ps != null) try { ps.close(); } catch (Exception ignored) {}
    if (conn != null) try { conn.close(); } catch (Exception ignored) {}
}
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>My Profile | Doctor Dashboard</title>
    
    <!-- Bootstrap CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/css/bootstrap.min.css" rel="stylesheet">
    <!-- Font Awesome -->
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <!-- Bootstrap Icons -->
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.10.0/font/bootstrap-icons.css">
    
    <style>
        :root {
            --primary-color: #10B981;
            --primary-dark: #059669;
            --primary-light: #D1FAE5;
            --secondary-color: #1E40AF;
            --light-gray: #F9FAFB;
            --medium-gray: #E5E7EB;
            --dark-gray: #6B7280;
            --text-dark: #111827;
            --warning-color: #F59E0B;
            --danger-color: #EF4444;
            --info-color: #3B82F6;
            --success-color: #22C55E;
            --card-radius: 16px;
            --shadow: 0 4px 6px -1px rgba(0, 0, 0, 0.1), 0 2px 4px -1px rgba(0, 0, 0, 0.06);
            --shadow-lg: 0 20px 25px -5px rgba(0, 0, 0, 0.1), 0 10px 10px -5px rgba(0, 0, 0, 0.04);
            --transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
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

        .header-actions {
            display: flex;
            gap: 1rem;
            align-items: center;
        }

        /* Profile Container */
        .profile-container {
            display: grid;
            grid-template-columns: 300px 1fr;
            gap: 2rem;
        }

        @media (max-width: 992px) {
            .profile-container {
                grid-template-columns: 1fr;
            }
        }

        /* Profile Sidebar */
        .profile-sidebar {
            background: white;
            border-radius: var(--card-radius);
            padding: 2rem;
            box-shadow: var(--shadow-lg);
            height: fit-content;
            position: sticky;
            top: 2rem;
        }

        .profile-avatar-large {
            width: 150px;
            height: 150px;
            border-radius: 50%;
            background: linear-gradient(135deg, var(--primary-color), var(--primary-dark));
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 3.5rem;
            color: white;
            margin: 0 auto 1.5rem;
            position: relative;
            border: 6px solid var(--primary-light);
            box-shadow: var(--shadow);
        }

        .profile-avatar-large .avatar-change {
            position: absolute;
            bottom: 10px;
            right: 10px;
            background: white;
            width: 40px;
            height: 40px;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            color: var(--primary-color);
            cursor: pointer;
            border: 2px solid var(--primary-light);
            transition: var(--transition);
        }

        .profile-avatar-large .avatar-change:hover {
            background: var(--primary-light);
            transform: scale(1.1);
        }

        .profile-stats {
            display: grid;
            grid-template-columns: repeat(2, 1fr);
            gap: 1rem;
            margin: 2rem 0;
        }

        .profile-stat-item {
            text-align: center;
            padding: 1rem;
            background: var(--light-gray);
            border-radius: var(--card-radius);
            transition: var(--transition);
        }

        .profile-stat-item:hover {
            transform: translateY(-3px);
            box-shadow: var(--shadow);
        }

        .profile-stat-value {
            font-size: 1.5rem;
            font-weight: 700;
            color: var(--primary-dark);
            margin-bottom: 0.25rem;
        }

        .profile-stat-label {
            font-size: 0.875rem;
            color: var(--dark-gray);
            font-weight: 500;
        }

        /* Status Badge */
        .status-badge {
            display: inline-block;
            padding: 0.5rem 1rem;
            border-radius: 20px;
            font-size: 0.75rem;
            font-weight: 700;
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }

        .status-pending { background: #FEF3C7; color: #92400E; }
        .status-approved { background: #D1FAE5; color: #065F46; }
        .status-suspended { background: #FEE2E2; color: #991B1B; }

        /* Profile Cards */
        .profile-card {
            background: white;
            border-radius: var(--card-radius);
            padding: 1.5rem;
            margin-bottom: 1.5rem;
            box-shadow: var(--shadow);
            border-left: 4px solid var(--primary-color);
            transition: var(--transition);
        }

        .profile-card:hover {
            transform: translateY(-3px);
            box-shadow: var(--shadow-lg);
        }

        .profile-card-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 1.5rem;
            padding-bottom: 1rem;
            border-bottom: 2px solid var(--light-gray);
        }

        .profile-card-title {
            font-size: 1.25rem;
            font-weight: 600;
            color: var(--primary-dark);
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .profile-card-title i {
            color: var(--primary-color);
        }

        /* Info Grid */
        .info-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
            gap: 1.5rem;
        }

        .info-item {
            padding: 0.5rem 0;
        }

        .info-label {
            font-size: 0.875rem;
            color: var(--dark-gray);
            font-weight: 500;
            margin-bottom: 0.25rem;
        }

        .info-value {
            font-size: 1rem;
            font-weight: 600;
            color: var(--text-dark);
        }

        .info-value.empty {
            color: var(--dark-gray);
            font-style: italic;
        }

        /* Online Status */
        .online-status {
            display: inline-flex;
            align-items: center;
            gap: 0.5rem;
            padding: 0.5rem 1rem;
            border-radius: 20px;
            font-weight: 500;
        }

        .online-status.online {
            background: #D1FAE5;
            color: #065F46;
        }

        .online-status.offline {
            background: #FEE2E2;
            color: #991B1B;
        }

        .status-dot {
            width: 8px;
            height: 8px;
            border-radius: 50%;
            display: inline-block;
        }

        .status-dot.online {
            background: #10B981;
            box-shadow: 0 0 0 2px rgba(16, 185, 129, 0.2);
        }

        .status-dot.offline {
            background: #EF4444;
            box-shadow: 0 0 0 2px rgba(239, 68, 68, 0.2);
        }

        /* License Verification */
        .license-verified {
            display: inline-flex;
            align-items: center;
            gap: 0.5rem;
            padding: 0.5rem 1rem;
            border-radius: 20px;
            font-weight: 500;
        }

        .license-verified.true {
            background: #D1FAE5;
            color: #065F46;
        }

        .license-verified.false {
            background: #FEF3C7;
            color: #92400E;
        }

        /* Progress Bar */
        .profile-completion {
            margin-top: 1.5rem;
        }

        .progress-label {
            display: flex;
            justify-content: space-between;
            margin-bottom: 0.5rem;
        }

        .progress-percent {
            font-weight: 600;
            color: var(--primary-color);
        }

        .progress {
            height: 8px;
            background: var(--light-gray);
            border-radius: 4px;
            overflow: hidden;
        }

        .progress-bar {
            background: linear-gradient(90deg, var(--primary-color), var(--primary-dark));
            height: 100%;
            border-radius: 4px;
            transition: width 0.6s ease;
        }

        /* Action Buttons */
        .action-buttons {
            display: flex;
            gap: 0.75rem;
            flex-wrap: wrap;
        }

        .btn-action {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            padding: 0.75rem 1.25rem;
            border-radius: 8px;
            font-weight: 500;
            border: none;
            cursor: pointer;
            transition: var(--transition);
        }

        .btn-action:hover {
            transform: translateY(-2px);
            box-shadow: var(--shadow);
        }

        .btn-edit {
            background: var(--primary-light);
            color: var(--primary-color);
        }

        .btn-edit:hover {
            background: var(--primary-color);
            color: white;
        }

        .btn-settings {
            background: #E0F2FE;
            color: #0284C7;
        }

        .btn-settings:hover {
            background: #0284C7;
            color: white;
        }

        /* Edit Modal */
        .modal-content {
            border-radius: var(--card-radius);
            border: none;
            box-shadow: var(--shadow-lg);
        }

        .modal-header {
            background: linear-gradient(135deg, var(--primary-color), var(--primary-dark));
            color: white;
            border-radius: var(--card-radius) var(--card-radius) 0 0;
            padding: 1.5rem 2rem;
            border-bottom: none;
        }

        .modal-title {
            font-weight: 700;
            display: flex;
            align-items: center;
            gap: 10px;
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
            
            .profile-container {
                gap: 1rem;
            }
            
            .info-grid {
                grid-template-columns: 1fr;
            }
            
            .profile-stats {
                grid-template-columns: 1fr;
            }
        }

        /* Custom Scrollbar */
        ::-webkit-scrollbar {
            width: 8px;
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

        /* Animations */
        @keyframes fadeIn {
            from { opacity: 0; transform: translateY(10px); }
            to { opacity: 1; transform: translateY(0); }
        }

        .fade-in {
            animation: fadeIn 0.5s ease-out;
        }

        /* Quick Stats */
        .quick-stats {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(150px, 1fr));
            gap: 1rem;
            margin-bottom: 2rem;
        }

        .quick-stat {
            background: white;
            border-radius: var(--card-radius);
            padding: 1.5rem;
            text-align: center;
            box-shadow: var(--shadow);
            transition: var(--transition);
        }

        .quick-stat:hover {
            transform: translateY(-5px);
            box-shadow: var(--shadow-lg);
        }

        .quick-stat.patients { border-top: 4px solid var(--primary-color); }
        .quick-stat.appointments { border-top: 4px solid var(--info-color); }
        .quick-stat.completed { border-top: 4px solid var(--success-color); }
        .quick-stat.earnings { border-top: 4px solid var(--warning-color); }

        .quick-stat-value {
            font-size: 2rem;
            font-weight: 700;
            color: var(--text-dark);
            margin-bottom: 0.25rem;
        }

        .quick-stat-label {
            font-size: 0.875rem;
            color: var(--dark-gray);
            font-weight: 500;
        }

        /* Profile Status Alert */
        .profile-status-alert {
            background: linear-gradient(135deg, #FEF3C7, #FDE68A);
            border: 2px solid #F59E0B;
            border-radius: var(--card-radius);
            padding: 1.5rem;
            margin-bottom: 2rem;
            display: flex;
            align-items: center;
            gap: 1rem;
        }

        .profile-status-alert i {
            font-size: 1.5rem;
            color: #D97706;
        }

        .profile-status-alert.approved {
            background: linear-gradient(135deg, #D1FAE5, #A7F3D0);
            border-color: #10B981;
        }

        .profile-status-alert.approved i {
            color: #059669;
        }

        .profile-status-alert.suspended {
            background: linear-gradient(135deg, #FEE2E2, #FECACA);
            border-color: #EF4444;
        }

        .profile-status-alert.suspended i {
            color: #DC2626;
        }
    </style>
</head>
<body>
    <div class="dashboard-container">
        <!-- Sidebar -->
        <div class="sidebar">
            <div class="sidebar-header">
                <div class="brand">
                    <div class="brand-icon">
                        <i class="fas fa-stethoscope"></i>
                    </div>
                    <span class="brand-text">CareSuite</span>
                </div>
            </div>
            
            <div class="doctor-profile">
                <div class="doctor-avatar">
                    <i class="fas fa-user-md"></i>
                </div>
                <h6 class="mb-2 fw-bold">Dr. <%= doctorName %></h6>
                <p class="small mb-0 opacity-90"><i class="fas fa-star me-1"></i> <%= doctorSpecialty %></p>
                <p class="small mt-2 mb-0 opacity-75">
                    <i class="fas fa-hospital me-1"></i> <%= hospitalName %>
                </p>
            </div>
            
            <ul class="nav-menu">
                <li class="nav-item">
                    <a href="doctor-dashboard.jsp" class="nav-link">
                        <i class="fas fa-home nav-icon"></i>
                        <span class="nav-text">Dashboard</span>
                    </a>
                </li>
                <li class="nav-item">
                    <a href="doctor-appointments.jsp" class="nav-link">
                        <i class="fas fa-calendar-day nav-icon"></i>
                        <span class="nav-text">Appointments</span>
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
                    <a href="doctor-schedule.jsp" class="nav-link">
                        <i class="fas fa-calendar-alt nav-icon"></i>
                        <span class="nav-text">Schedule</span>
                    </a>
                </li>
                <li class="nav-item">
                    <a href="doctor-profile.jsp" class="nav-link active">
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
            <div class="top-header fade-in">
                <div class="welcome-section">
                    <h1><i class="fas fa-user-circle me-2 text-primary"></i>My Profile</h1>
                    <p><i class="fas fa-user-md me-1"></i> Manage your professional profile and settings</p>
                </div>
                <div class="header-actions">
                    <button class="btn btn-outline-secondary" onclick="window.print()">
                        <i class="fas fa-print me-1"></i> Print Profile
                    </button>
                    <button class="btn btn-primary" onclick="showEditModal()">
                        <i class="fas fa-edit me-1"></i> Edit Profile
                    </button>
                </div>
            </div>

            <!-- Error Alert -->
            <% if (errorMessage != null) { %>
                <div class="alert alert-danger alert-dismissible fade show" role="alert" style="border-radius: var(--card-radius);">
                    <i class="fas fa-exclamation-triangle me-2"></i>
                    <%= errorMessage %>
                    <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                </div>
            <% } %>

            <!-- Profile Status Alert -->
            <div class="profile-status-alert <%= profileStatus %> fade-in">
                <i class="fas fa-<%= "approved".equals(profileStatus) ? "check-circle" : "pending".equals(profileStatus) ? "clock" : "exclamation-triangle" %>"></i>
                <div>
                    <h6 class="mb-1">Profile Status: <span class="text-uppercase"><%= profileStatus %></span></h6>
                    <p class="mb-0 small">
                        <% if ("pending".equals(profileStatus)) { %>
                        Your profile is under review. Please complete all required information for faster approval.
                        <% } else if ("approved".equals(profileStatus)) { %>
                        Your profile has been approved! You can now accept appointments and provide consultations.
                        <% } else { %>
                        Your profile has been suspended. Please contact admin for more information.
                        <% } %>
                    </p>
                </div>
            </div>

            <!-- Quick Stats -->
            <div class="quick-stats fade-in">
                <div class="quick-stat patients">
                    <div class="quick-stat-value"><%= totalPatients %></div>
                    <div class="quick-stat-label">Total Patients</div>
                </div>
                <div class="quick-stat appointments">
                    <div class="quick-stat-value"><%= totalAppointments %></div>
                    <div class="quick-stat-label">Total Appointments</div>
                </div>
                <div class="quick-stat completed">
                    <div class="quick-stat-value"><%= completedAppointments %></div>
                    <div class="quick-stat-label">Completed</div>
                </div>
                <div class="quick-stat earnings">
                    <div class="quick-stat-value">$<%= String.format("%.2f", totalEarnings) %></div>
                    <div class="quick-stat-label">Total Earnings</div>
                </div>
            </div>

            <div class="profile-container fade-in">
                <!-- Profile Sidebar -->
                <div class="profile-sidebar">
                    <div class="profile-avatar-large">
                        <i class="fas fa-user-md"></i>
                        <div class="avatar-change" onclick="changeProfilePicture()">
                            <i class="fas fa-camera"></i>
                        </div>
                    </div>
                    
                    <h3 class="text-center mb-2">Dr. <%= doctorName %></h3>
                    <p class="text-center text-muted mb-3"><%= doctorSpecialty %></p>
                    
                    <!-- Status Indicators -->
                    <div class="d-flex flex-column gap-2 mb-3">
                        <div class="online-status <%= availableOnline ? "online" : "offline" %>">
                            <span class="status-dot <%= availableOnline ? "online" : "offline" %>"></span>
                            <%= availableOnline ? "Available Online" : "Offline" %>
                        </div>
                        <div class="license-verified <%= licenseVerified ? "true" : "false" %>">
                            <i class="fas fa-<%= licenseVerified ? "check-circle" : "clock" %>"></i>
                            <%= licenseVerified ? "License Verified" : "License Pending" %>
                        </div>
                        <div class="status-badge status-<%= profileStatus %>">
                            <%= profileStatus.toUpperCase() %>
                        </div>
                    </div>
                    
                    <!-- Profile Stats -->
                    <div class="profile-stats">
                        <div class="profile-stat-item">
                            <div class="profile-stat-value"><%= experienceYears %></div>
                            <div class="profile-stat-label">Years Experience</div>
                        </div>
                        <div class="profile-stat-item">
                            <div class="profile-stat-value">$<%= String.format("%.0f", consultationFee) %></div>
                            <div class="profile-stat-label">Consultation Fee</div>
                        </div>
                    </div>
                    
                    <!-- Profile Completion -->
                    <div class="profile-completion">
                        <div class="progress-label">
                            <span>Profile Completion</span>
                            <span class="progress-percent">75%</span>
                        </div>
                        <div class="progress">
                            <div class="progress-bar" style="width: 75%"></div>
                        </div>
                    </div>
                    
                    <!-- Action Buttons -->
                    <div class="action-buttons mt-3">
                        <button class="btn-action btn-edit w-100" onclick="showEditModal()">
                            <i class="fas fa-edit"></i> Edit Profile
                        </button>
                        <button class="btn-action btn-settings w-100" onclick="window.location.href='doctor-settings.jsp'">
                            <i class="fas fa-cog"></i> Settings
                        </button>
                    </div>
                </div>

                <!-- Profile Details -->
                <div class="profile-details">
                    <!-- Personal Information -->
                    <div class="profile-card">
                        <div class="profile-card-header">
                            <h5 class="profile-card-title">
                                <i class="fas fa-user"></i> Personal Information
                            </h5>
                            <button class="btn btn-sm btn-outline-primary" onclick="editSection('personal')">
                                <i class="fas fa-edit"></i> Edit
                            </button>
                        </div>
                        
                        <div class="info-grid">
                            <div class="info-item">
                                <div class="info-label">Full Name</div>
                                <div class="info-value">Dr. <%= doctorName %></div>
                            </div>
                            <div class="info-item">
                                <div class="info-label">Email Address</div>
                                <div class="info-value"><%= doctorEmail %></div>
                            </div>
                            <div class="info-item">
                                <div class="info-label">Contact Number</div>
                                <div class="info-value"><%= doctorContact != null ? doctorContact : "<span class='empty'>Not provided</span>" %></div>
                            </div>
                            <div class="info-item">
                                <div class="info-label">Gender</div>
                                <div class="info-value"><%= doctorGender != null ? doctorGender : "<span class='empty'>Not specified</span>" %></div>
                            </div>
                        </div>
                    </div>

                    <!-- Professional Information -->
                    <div class="profile-card">
                        <div class="profile-card-header">
                            <h5 class="profile-card-title">
                                <i class="fas fa-briefcase"></i> Professional Information
                            </h5>
                            <button class="btn btn-sm btn-outline-primary" onclick="editSection('professional')">
                                <i class="fas fa-edit"></i> Edit
                            </button>
                        </div>
                        
                        <div class="info-grid">
                            <div class="info-item">
                                <div class="info-label">Specialization</div>
                                <div class="info-value"><%= doctorSpecialty %></div>
                            </div>
                            <div class="info-item">
                                <div class="info-label">Hospital</div>
                                <div class="info-value"><%= hospitalName != null ? hospitalName : "<span class='empty'>Not assigned</span>" %></div>
                            </div>
                            <div class="info-item">
                                <div class="info-label">Experience</div>
                                <div class="info-value"><%= experienceYears %> years</div>
                            </div>
                            <div class="info-item">
                                <div class="info-label">Consultation Fee</div>
                                <div class="info-value">$<%= String.format("%.2f", consultationFee) %></div>
                            </div>
                            <div class="info-item">
                                <div class="info-label">Qualification</div>
                                <div class="info-value"><%= qualification != null ? qualification : "<span class='empty'>Not provided</span>" %></div>
                            </div>
                            <div class="info-item">
                                <div class="info-label">Available Online</div>
                                <div class="info-value">
                                    <span class="online-status <%= availableOnline ? "online" : "offline" %>">
                                        <span class="status-dot <%= availableOnline ? "online" : "offline" %>"></span>
                                        <%= availableOnline ? "Yes" : "No" %>
                                    </span>
                                </div>
                            </div>
                        </div>
                    </div>

                    <!-- License Information -->
                    <div class="profile-card">
                        <div class="profile-card-header">
                            <h5 class="profile-card-title">
                                <i class="fas fa-id-card"></i> License Information
                            </h5>
                            <button class="btn btn-sm btn-outline-primary" onclick="editSection('license')">
                                <i class="fas fa-edit"></i> Edit
                            </button>
                        </div>
                        
                        <div class="info-grid">
                            <div class="info-item">
                                <div class="info-label">License Number</div>
                                <div class="info-value"><%= licenseNumber != null ? licenseNumber : "<span class='empty'>Not provided</span>" %></div>
                            </div>
                            <div class="info-item">
                                <div class="info-label">Issuing Authority</div>
                                <div class="info-value"><%= licenseAuthority != null ? licenseAuthority : "<span class='empty'>Not provided</span>" %></div>
                            </div>
                            <div class="info-item">
                                <div class="info-label">Verification Status</div>
                                <div class="info-value">
                                    <span class="license-verified <%= licenseVerified ? "true" : "false" %>">
                                        <i class="fas fa-<%= licenseVerified ? "check-circle" : "clock" %>"></i>
                                        <%= licenseVerified ? "Verified" : "Pending Verification" %>
                                    </span>
                                </div>
                            </div>
                        </div>
                    </div>

                    <!-- Account Settings -->
                    <div class="profile-card">
                        <div class="profile-card-header">
                            <h5 class="profile-card-title">
                                <i class="fas fa-shield-alt"></i> Account Security
                            </h5>
                            <button class="btn btn-sm btn-outline-primary" onclick="window.location.href='doctor-settings.jsp?tab=security'">
                                <i class="fas fa-cog"></i> Manage
                            </button>
                        </div>
                        
                        <div class="info-grid">
                            <div class="info-item">
                                <div class="info-label">Account Status</div>
                                <div class="info-value">
                                    <span class="status-badge status-<%= profileStatus %>">
                                        <%= profileStatus.toUpperCase() %>
                                    </span>
                                </div>
                            </div>
                            <div class="info-item">
                                <div class="info-label">Last Login</div>
                                <div class="info-value">Today, 10:30 AM</div>
                            </div>
                            <div class="info-item">
                                <div class="info-label">Two-Factor Auth</div>
                                <div class="info-value">
                                    <span class="badge bg-secondary">Not Enabled</span>
                                </div>
                            </div>
                            <div class="info-item">
                                <div class="info-label">Password</div>
                                <div class="info-value">
                                    <button class="btn btn-sm btn-outline-secondary" onclick="changePassword()">
                                        <i class="fas fa-key"></i> Change Password
                                    </button>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <!-- Edit Profile Modal -->
    <div class="modal fade" id="editProfileModal" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered modal-lg">
            <div class="modal-content">
                <div class="modal-header">
                    <h5 class="modal-title">
                        <i class="fas fa-edit me-2"></i>Edit Profile
                    </h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                </div>
                <form id="profileForm" method="POST" action="update-doctor-profile.jsp">
                    <div class="modal-body">
                        <div class="row g-3">
                            <div class="col-md-6">
                                <label class="form-label">Full Name</label>
                                <input type="text" class="form-control" name="name" value="<%= doctorName %>" required>
                            </div>
                            <div class="col-md-6">
                                <label class="form-label">Email</label>
                                <input type="email" class="form-control" name="email" value="<%= doctorEmail %>" required>
                            </div>
                            <div class="col-md-6">
                                <label class="form-label">Contact Number</label>
                                <input type="tel" class="form-control" name="contact" value="<%= doctorContact %>">
                            </div>
                            <div class="col-md-6">
                                <label class="form-label">Gender</label>
                                <select class="form-select" name="gender">
                                    <option value="">Select Gender</option>
                                    <option value="Male" <%= "Male".equals(doctorGender) ? "selected" : "" %>>Male</option>
                                    <option value="Female" <%= "Female".equals(doctorGender) ? "selected" : "" %>>Female</option>
                                    <option value="Other" <%= "Other".equals(doctorGender) ? "selected" : "" %>>Other</option>
                                </select>
                            </div>
                            <div class="col-md-6">
                                <label class="form-label">Specialization</label>
                                <input type="text" class="form-control" name="specialization" value="<%= doctorSpecialty %>" required>
                            </div>
                            <div class="col-md-6">
                                <label class="form-label">Qualification</label>
                                <input type="text" class="form-control" name="qualification" value="<%= qualification %>">
                            </div>
                            <div class="col-md-6">
                                <label class="form-label">Years of Experience</label>
                                <input type="number" class="form-control" name="experience_years" value="<%= experienceYears %>" min="0">
                            </div>
                            <div class="col-md-6">
                                <label class="form-label">Consultation Fee ($)</label>
                                <input type="number" step="0.01" class="form-control" name="consultation_fee" value="<%= consultationFee %>" min="0">
                            </div>
                            <div class="col-md-6">
                                <label class="form-label">License Number</label>
                                <input type="text" class="form-control" name="license_number" value="<%= licenseNumber %>">
                            </div>
                            <div class="col-md-6">
                                <label class="form-label">License Authority</label>
                                <input type="text" class="form-control" name="license_authority" value="<%= licenseAuthority %>">
                            </div>
                            <div class="col-12">
                                <div class="form-check">
                                    <input class="form-check-input" type="checkbox" name="available_online" id="availableOnline" <%= availableOnline ? "checked" : "" %>>
                                    <label class="form-check-label" for="availableOnline">
                                        Available for Online Consultations
                                    </label>
                                </div>
                            </div>
                        </div>
                    </div>
                    <div class="modal-footer">
                        <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cancel</button>
                        <button type="submit" class="btn btn-primary">Save Changes</button>
                    </div>
                </form>
            </div>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        function showEditModal() {
            const modal = new bootstrap.Modal(document.getElementById('editProfileModal'));
            modal.show();
        }

        function editSection(section) {
            showEditModal();
            // You can add logic to scroll to specific section in the form
        }

        function changeProfilePicture() {
            alert('Profile picture change feature coming soon!');
        }

        function changePassword() {
            window.location.href = 'change-password.jsp';
        }

        // Calculate profile completion percentage
        function calculateProfileCompletion() {
            let completed = 0;
            const fields = [
                '<%= doctorName %>', '<%= doctorEmail %>', '<%= doctorSpecialty %>',
                '<%= qualification %>', '<%= licenseNumber %>', '<%= doctorContact %>'
            ];
            
            fields.forEach(field => {
                if (field && field !== 'null' && field !== 'Not Provided' && field !== 'PENDING') {
                    completed++;
                }
            });
            
            return Math.round((completed / fields.length) * 100);
        }

        // Update profile completion on page load
        document.addEventListener('DOMContentLoaded', function() {
            const completion = calculateProfileCompletion();
            const progressBar = document.querySelector('.progress-bar');
            const progressPercent = document.querySelector('.progress-percent');
            
            if (progressBar && progressPercent) {
                progressBar.style.width = completion + '%';
                progressPercent.textContent = completion + '%';
            }
        });

        // Form submission handling
        document.getElementById('profileForm').addEventListener('submit', function(e) {
            e.preventDefault();
            const formData = new FormData(this);
            
            // Show loading state
            const submitBtn = this.querySelector('button[type="submit"]');
            const originalText = submitBtn.innerHTML;
            submitBtn.innerHTML = '<i class="fas fa-spinner fa-spin"></i> Saving...';
            submitBtn.disabled = true;
            
            fetch(this.action, {
                method: 'POST',
                body: formData
            })
            .then(response => response.text())
            .then(data => {
                if (data.includes('success')) {
                    alert('Profile updated successfully!');
                    location.reload();
                } else {
                    alert('Error updating profile. Please try again.');
                }
            })
            .catch(error => {
                alert('Network error. Please try again.');
            })
            .finally(() => {
                submitBtn.innerHTML = originalText;
                submitBtn.disabled = false;
            });
        });
    </script>
</body>
</html>