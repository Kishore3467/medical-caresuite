<%@ page import="java.sql.*, java.util.*, java.text.*" %>
<%@ page language="java" contentType="text/html; charset=UTF-8" %>
<%
int userId = (int) session.getAttribute("user_id");
String currentPage = request.getRequestURI();
String patientName = "";

try {
    Class.forName("com.mysql.cj.jdbc.Driver");
    Connection con = DriverManager.getConnection(
        "jdbc:mysql://findmyflat-db-poc.mysql.database.azure.com:3306/mediconnect" +
        "?useSSL=true&requireSSL=true&verifyServerCertificate=false&allowPublicKeyRetrieval=true",
        "fmfadmin",
        "@Azure#2025Db!"
    );

    // Get patient name
    PreparedStatement psPatient = con.prepareStatement("SELECT name FROM patients WHERE user_id=?");
    psPatient.setInt(1, userId);
    ResultSet rsPatient = psPatient.executeQuery();
    if(rsPatient.next()) {
        patientName = rsPatient.getString("name");
    }
    con.close();
} catch(Exception e) {
    e.printStackTrace();
}
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0, user-scalable=yes">
    <title>My Appointments | CareSuite</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
    <style>
        :root {
            --primary: #2e7d32;
            --primary-light: #4caf50;
            --primary-dark: #1b5e20;
            --medi-primary: #2e7d32;
            --medi-white: #ffffff;
            --medi-primary-light: #e9f5ef;
            --medi-primary-dark: #1e6b47;
            --medi-secondary: #f8f9fa;
            --medi-text: #1f2937;
            --medi-text-light: #6b7280;
            --medi-gray: #6c757d;
            --medi-light-gray: #e5e7eb;
            --medi-border: #e2e8f0;
            --medi-shadow: 0 4px 6px -1px rgb(0 0 0 / 0.1), 0 2px 4px -2px rgb(0 0 0 / 0.1);
            --medi-shadow-lg: 0 10px 15px -3px rgb(0 0 0 / 0.1), 0 4px 6px -4px rgb(0 0 0 / 0.1);
            --medi-radius: 1rem;
            --medi-transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
            --success: #10b981;
            --warning: #f59e0b;
            --danger: #ef4444;
        }

        body {
            font-family: 'Inter', system-ui, -apple-system, 'Segoe UI', sans-serif;
            background: linear-gradient(135deg, #f5f7fa 0%, #f0f2f5 100%);
            color: var(--medi-text);
            min-height: 100vh;
        }

        /* ============================================
           EDGE-TO-EDGE NAVBAR STYLES
        ============================================ */
        .medi-navbar {
            background: var(--medi-white);
            box-shadow: var(--medi-shadow);
            padding: 0.75rem 0;
            border-bottom: 3px solid var(--medi-primary);
            position: sticky;
            top: 0;
            z-index: 1030;
            margin: 0;
        }

        .medi-navbar .container-fluid {
            padding-left: 0;
            padding-right: 0;
            max-width: 100%;
            width: 100%;
        }

        .medi-logo {
            display: flex;
            align-items: center;
            text-decoration: none;
            margin-left: 1.5rem;
            transition: var(--medi-transition);
        }

        .medi-logo:hover {
            transform: scale(1.02);
        }

        .medi-logo-img {
            width: 48px;
            height: 48px;
            object-fit: contain;
            margin-right: 0.75rem;
        }

        .medi-logo-text {
            font-size: 1.5rem;
            font-weight: 800;
            letter-spacing: -0.5px;
            background: linear-gradient(135deg, var(--medi-primary), var(--medi-primary-dark));
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            background-clip: text;
        }

        .navbar-toggler {
            margin-right: 1.25rem;
            border: none;
            padding: 0.5rem;
        }

        .navbar-toggler:focus {
            box-shadow: none;
        }

        .navbar-toggler-icon {
            background-image: url("data:image/svg+xml,%3csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 30 30'%3e%3cpath stroke='rgba(46, 125, 50, 1)' stroke-linecap='round' stroke-miterlimit='10' stroke-width='2' d='M4 7h22M4 15h22M4 23h22'/%3e%3c/svg%3e");
        }

        .medi-nav-tabs {
            gap: 0.25rem;
        }

        .medi-nav-link {
            color: var(--medi-text-light) !important;
            font-weight: 600;
            padding: 0.6rem 1.2rem !important;
            border-radius: 12px !important;
            margin: 0 0.125rem;
            transition: var(--medi-transition);
            font-size: 0.9rem;
            position: relative;
        }

        .medi-nav-link i {
            font-size: 0.95rem;
            margin-right: 0.5rem;
        }

        .medi-nav-link:hover {
            background-color: var(--medi-primary-light) !important;
            color: var(--medi-primary) !important;
            transform: translateY(-2px);
        }

        .medi-nav-link.active {
            background: linear-gradient(135deg, var(--medi-primary), var(--medi-primary-dark)) !important;
            color: white !important;
            box-shadow: 0 4px 12px rgba(46, 125, 50, 0.3);
        }

        .medi-nav-link.active::after {
            content: '';
            position: absolute;
            bottom: -8px;
            left: 50%;
            transform: translateX(-50%);
            width: 30px;
            height: 3px;
            background: var(--medi-primary);
            border-radius: 3px;
        }

        .medi-user-toggle {
            display: flex;
            align-items: center;
            gap: 0.5rem;
            font-weight: 600;
            color: var(--medi-primary);
            padding: 0.5rem 1rem;
            border-radius: 40px;
            transition: var(--medi-transition);
            border: 2px solid var(--medi-primary-light);
            background: white;
            text-decoration: none;
            margin-right: 1.5rem;
        }

        .medi-user-toggle:hover {
            background-color: var(--medi-primary-light);
            color: var(--medi-primary-dark);
            border-color: var(--medi-primary);
        }

        .medi-user-menu {
            border: none;
            border-radius: 1rem;
            box-shadow: var(--medi-shadow-lg);
            padding: 0.5rem;
            min-width: 200px;
        }

        .medi-user-menu .dropdown-item {
            border-radius: 0.5rem;
            padding: 0.6rem 1rem;
            transition: var(--medi-transition);
        }

        .medi-user-menu .dropdown-item:hover {
            background-color: var(--medi-primary-light);
        }

        .medi-user-menu .logout-item {
            color: #dc2626;
        }

        .medi-user-menu .logout-item:hover {
            background-color: #fee2e2;
            color: #b91c1c;
        }

        /* Dashboard Header */
        .dashboard-header {
            background: linear-gradient(135deg, var(--primary), var(--primary-dark));
            color: white;
            padding: 2.5rem 0;
            margin-bottom: 2rem;
            position: relative;
            overflow: hidden;
        }

        .dashboard-header::before {
            content: '';
            position: absolute;
            top: -50%;
            right: -20%;
            width: 300px;
            height: 300px;
            background: radial-gradient(circle, rgba(255,255,255,0.1) 0%, transparent 70%);
            border-radius: 50%;
        }

        .glass-card {
            background: rgba(255, 255, 255, 0.98);
            border-radius: var(--medi-radius);
            border: 1px solid rgba(46, 125, 50, 0.1);
            box-shadow: var(--medi-shadow);
            transition: var(--medi-transition);
        }

        .glass-card:hover {
            transform: translateY(-5px);
            box-shadow: var(--medi-shadow-lg);
        }

        .stat-card {
            text-align: center;
            padding: 1.5rem;
            background: white;
            border-radius: var(--medi-radius);
            box-shadow: var(--medi-shadow);
            transition: var(--medi-transition);
            border-left: 4px solid var(--primary);
        }

        .stat-card:hover {
            transform: translateY(-5px);
            box-shadow: var(--medi-shadow-lg);
        }

        .stat-number {
            font-size: 2rem;
            font-weight: 800;
            color: var(--primary);
            margin-bottom: 0.5rem;
        }

        .stat-label {
            color: var(--medi-text-light);
            font-weight: 600;
            font-size: 0.85rem;
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }

        /* Appointment Cards */
        .appointment-card {
            border: none;
            border-radius: var(--medi-radius);
            margin-bottom: 1.5rem;
            transition: var(--medi-transition);
            background: white;
            box-shadow: var(--medi-shadow);
            overflow: hidden;
        }

        .appointment-card:hover {
            transform: translateY(-5px);
            box-shadow: var(--medi-shadow-lg);
        }

        .appointment-date {
            background: linear-gradient(135deg, var(--primary), var(--primary-dark));
            color: white;
            padding: 1rem;
        }

        .status-badge {
            padding: 0.35rem 0.85rem;
            border-radius: 50px;
            font-weight: 600;
            font-size: 0.75rem;
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }

        .status-pending { background: var(--warning); color: white; }
        .status-confirmed { background: var(--success); color: white; }
        .status-completed { background: var(--primary); color: white; }
        .status-cancelled { background: var(--danger); color: white; }

        /* Chart Containers */
        .chart-container {
            background: white;
            border-radius: var(--medi-radius);
            padding: 1.5rem;
            box-shadow: var(--medi-shadow);
            height: 100%;
        }

        /* Tabs */
        .nav-tabs-custom {
            border-bottom: 2px solid var(--medi-border);
            gap: 0.5rem;
        }

        .navv-link {
            padding: 0.75rem 1.5rem;
            font-weight: 600;
            color: var(--medi-text-light);
            border: none;
            background: none;
            border-radius: 8px;
            transition: var(--medi-transition);
            cursor: pointer;
        }

        .navv-link:hover {
            background: var(--medi-primary-light);
            color: var(--primary);
        }

        .navv-link.active {
            background: var(--primary);
            color: white;
        }

        /* Table Styles */
        .table-custom {
            background: white;
            border-radius: var(--medi-radius);
            overflow: hidden;
        }

        .table-custom thead {
            background: var(--medi-primary-light);
        }

        .table-custom th {
            font-weight: 700;
            color: var(--primary);
            border: none;
            padding: 1rem;
        }

        .table-custom td {
            padding: 1rem;
            vertical-align: middle;
        }

        /* Empty State */
        .empty-state {
            text-align: center;
            padding: 3rem;
            color: var(--medi-text-light);
        }

        .empty-state i {
            font-size: 4rem;
            margin-bottom: 1rem;
            opacity: 0.5;
            color: var(--primary);
        }

        /* Modal Styles */
        .modal-content {
            border: none;
            border-radius: 1.5rem;
            overflow: hidden;
        }

        .modal-header {
            background: linear-gradient(135deg, var(--primary), var(--primary-dark));
            color: white;
            border: none;
            padding: 1.25rem;
        }

        .modal-header .btn-close {
            filter: brightness(0) invert(1);
        }

        .detail-card {
            background: var(--medi-primary-light);
            border-radius: 1rem;
            padding: 1rem;
            margin-bottom: 1rem;
        }

        /* Buttons */
        .btn-primary {
            background: linear-gradient(135deg, var(--primary), var(--primary-dark));
            border: none;
            padding: 0.6rem 1.2rem;
            border-radius: 50px;
            font-weight: 600;
            transition: var(--medi-transition);
        }

        .btn-primary:hover {
            transform: translateY(-2px);
            box-shadow: 0 4px 12px rgba(46, 125, 50, 0.3);
        }

        .btn-outline-primary {
            border-color: var(--primary);
            color: var(--primary);
        }

        .btn-outline-primary:hover {
            background: var(--primary);
            border-color: var(--primary);
            color: white;
        }

        /* Footer */
        .medi-footer {
            background: white;
            padding: 1.5rem;
            text-align: center;
            color: var(--medi-text-light);
            border-top: 1px solid var(--medi-border);
            margin-top: 3rem;
        }

        /* Print Styles */
        @media print {
            .no-print {
                display: none !important;
            }
            body {
                background: white;
                padding: 0;
                margin: 0;
            }
            .modal {
                position: static !important;
                display: block !important;
            }
            .modal-dialog {
                max-width: 100% !important;
                margin: 0 !important;
            }
            .modal-content {
                box-shadow: none !important;
                border: none !important;
            }
            .detail-card {
                break-inside: avoid;
                page-break-inside: avoid;
            }
        }

        /* Responsive */
        @media (max-width: 768px) {
            .medi-nav-link {
                padding: 0.5rem 1rem !important;
                font-size: 0.85rem;
            }
            .medi-logo-text {
                font-size: 1.2rem;
            }
            .medi-logo-img {
                width: 40px;
                height: 40px;
            }
            .stat-number {
                font-size: 1.5rem;
            }
            .navv-link {
                padding: 0.5rem 1rem;
                font-size: 0.85rem;
            }
        }

        @media (max-width: 576px) {
            .medi-navbar .navbar-collapse {
                padding: 1rem;
                background: white;
                border-top: 1px solid var(--medi-border);
            }
            .medi-nav-tabs {
                width: 100%;
            }
            .medi-user-toggle {
                margin: 0.5rem 0;
                justify-content: center;
            }
        }

        /* Animations */
        @keyframes fadeInUp {
            from {
                opacity: 0;
                transform: translateY(20px);
            }
            to {
                opacity: 1;
                transform: translateY(0);
            }
        }

        .fade-in-up {
            animation: fadeInUp 0.5s ease-out;
        }
    </style>
</head>
<body>

<!-- Navigation - Edge to Edge -->
<nav class="navbar navbar-expand-lg medi-navbar">
    <div class="container-fluid px-0">
        <a class="medi-logo" href="PatientDashboard.jsp">
            <img src="uploads/caresuite_logo.png" class="medi-logo-img" alt="CareSuite Logo" 
                 onerror="this.onerror=null; this.src='https://via.placeholder.com/48x48?text=CS'">
            <div class="medi-logo-text">CareSuite</div>
        </a>
        
        <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#navbarNav">
            <span class="navbar-toggler-icon"></span>
        </button>
        
        <div class="collapse navbar-collapse" id="navbarNav">
            <ul class="navbar-nav mx-auto medi-nav-tabs">
                <li class="nav-item">
                    <a class="nav-link medi-nav-link" href="PatientDashboard.jsp">
                        <i class="fas fa-home me-1"></i>Dashboard
                    </a>
                </li>
                <li class="nav-item">
                    <a class="nav-link medi-nav-link" href="Bookappointment.jsp">
                        <i class="fas fa-calendar-plus me-1"></i>Book Appointment
                    </a>
                </li>
                <li class="nav-item">
                    <a class="nav-link medi-nav-link active" href="MyAppointments.jsp">
                        <i class="fas fa-list-alt me-1"></i>My Appointments
                    </a>
                </li>
                <li class="nav-item">
                    <a class="nav-link medi-nav-link" href="MyReports.jsp">
                        <i class="fas fa-file-medical me-1"></i>Medical Reports
                    </a>
                </li>
                <li class="nav-item">
                    <a class="nav-link medi-nav-link" href="My_lab_reports.jsp">
                        <i class="fas fa-flask me-1"></i>Lab Reports
                    </a>
                </li>
            </ul>

            <div class="dropdown medi-user-dropdown">
                <a class="medi-user-toggle dropdown-toggle" href="#" id="userDropdown" data-bs-toggle="dropdown">
                    <i class="fas fa-user-circle me-1"></i>
                    <span><%= patientName %></span>
                </a>
                <ul class="dropdown-menu medi-user-menu dropdown-menu-end">
                    <li>
                        <a class="dropdown-item" href="PatientEditProfile.jsp">
                            <i class="fas fa-user-edit me-2 text-success"></i> My Profile
                        </a>
                    </li>
                    <li>
                        <a class="dropdown-item" href="change-password.jsp">
                            <i class="fas fa-key me-2 text-warning"></i> Change Password
                        </a>
                    </li>
                    <li><hr class="dropdown-divider"></li>
                    <li>
                        <a class="dropdown-item logout-item" href="logout.jsp">
                            <i class="fas fa-sign-out-alt me-2"></i> Logout
                        </a>
                    </li>
                </ul>
            </div>
        </div>
    </div>
</nav>

<!-- Header -->
<div class="dashboard-header">
    <div class="container">
        <div class="row align-items-center">
            <div class="col-md-8">
                <h1 class="display-4 fw-bold mb-3">My Appointments</h1>
                <p class="lead mb-0 opacity-90">Manage and track all your medical appointments in one place</p>
            </div>
            <div class="col-md-4 text-md-end mt-3 mt-md-0">
                <div class="glass-card d-inline-block p-3">
                    <i class="fas fa-stethoscope fa-2x me-3" style="color: var(--primary);"></i>
                    <div class="d-inline-block text-start" style="color: var(--primary);">
                        <strong>Patient Portal</strong>
                        <div class="small">Comprehensive Appointment Management</div>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>

<%
// Database connection and data retrieval
if(session == null || session.getAttribute("user_id") == null || !"patient".equals(session.getAttribute("role"))) {
    response.sendRedirect("login.jsp");
    return;
}

int patient_ID = 0;
Connection conn = null;
PreparedStatement ps = null;
ResultSet rs = null;

// Statistics
int totalAppointments = 0;
int pendingCount = 0;
int confirmedCount = 0;
int completedCount = 0;
int cancelledCount = 0;

// Appointment lists
List<Map<String, String>> upcomingAppointments = new ArrayList<>();
List<Map<String, String>> pastAppointments = new ArrayList<>();
List<Map<String, String>> allAppointments = new ArrayList<>();

try {
    Class.forName("com.mysql.cj.jdbc.Driver");
    conn = DriverManager.getConnection(
        "jdbc:mysql://findmyflat-db-poc.mysql.database.azure.com:3306/mediconnect" +
        "?useSSL=true&requireSSL=true&verifyServerCertificate=false&allowPublicKeyRetrieval=true",
        "fmfadmin",
        "@Azure#2025Db!"
    );

    // Get patient ID
    PreparedStatement psPatient = conn.prepareStatement("SELECT id, name FROM patients WHERE user_id=?");
    psPatient.setInt(1, userId);
    ResultSet rsPatient = psPatient.executeQuery();
    if(rsPatient.next()) {
        patient_ID = rsPatient.getInt("id");
    }
    rsPatient.close();
    psPatient.close();

    // Get statistics
    String countSql = "SELECT status, COUNT(*) as count FROM appointments WHERE patient_id = ? GROUP BY status";
    ps = conn.prepareStatement(countSql);
    ps.setInt(1, patient_ID);
    rs = ps.executeQuery();
    
    while (rs.next()) {
        String status = rs.getString("status");
        int count = rs.getInt("count");
        totalAppointments += count;
        
        switch(status) {
            case "pending": pendingCount = count; break;
            case "confirmed": confirmedCount = count; break;
            case "completed": completedCount = count; break;
            case "cancelled": cancelledCount = count; break;
        }
    }
    rs.close();
    ps.close();

    // Get detailed appointments with all necessary fields
    String sql = "SELECT a.id, a.appointment_date, a.appointment_time, a.status, a.notes, " +
                "d.name AS doctor_name, d.specialization, d.email AS doctor_email, d.contact AS doctor_contact, " +
                "d.experience_years, d.qualification, d.consultation_fee, " +
                "h.name AS hospital_name, h.location AS hospital_address, h.phone AS hospital_phone, " +
                "pr.prescription AS prescription_text, pr.diagnosis," +
                "pr.age, pr.weight, pr.height, pr.blood_pressure, pr.sugar_level, pr.bmi, pr.temperature " +
                "FROM appointments a " +
                "JOIN doctors d ON a.doctor_id = d.id " +
                "JOIN hospitals h ON a.hospital_id = h.id " +
                "LEFT JOIN prescriptions pr ON a.id = pr.appointment_id " +
                "WHERE a.patient_id = ? " +
                "ORDER BY a.appointment_date DESC, a.appointment_time DESC";

    ps = conn.prepareStatement(sql);
    ps.setInt(1, patient_ID);
    rs = ps.executeQuery();

    SimpleDateFormat dateFormat = new SimpleDateFormat("yyyy-MM-dd");
    java.util.Date today = new java.util.Date();

    while (rs.next()) {
        Map<String, String> appointment = new HashMap<>();
        appointment.put("id", String.valueOf(rs.getInt("id")));
        appointment.put("date", rs.getString("appointment_date"));
        appointment.put("time", rs.getString("appointment_time") != null ? rs.getString("appointment_time") : "Time TBD");
        appointment.put("status", rs.getString("status"));
        appointment.put("doctor", rs.getString("doctor_name"));
        appointment.put("doctor_email", rs.getString("doctor_email"));
        appointment.put("doctor_contact", rs.getString("doctor_contact"));
        appointment.put("specialization", rs.getString("specialization"));
        appointment.put("qualification", rs.getString("qualification"));
        appointment.put("experience", String.valueOf(rs.getInt("experience_years")));
        appointment.put("fee", String.valueOf(rs.getDouble("consultation_fee")));
        appointment.put("hospital", rs.getString("hospital_name"));
        appointment.put("location", rs.getString("hospital_address"));
        appointment.put("hospital_phone", rs.getString("hospital_phone"));
        appointment.put("notes", rs.getString("notes") != null ? rs.getString("notes") : "");
        appointment.put("prescription", rs.getString("prescription_text") != null ? rs.getString("prescription_text") : "");
        appointment.put("diagnosis", rs.getString("diagnosis") != null ? rs.getString("diagnosis") : "");
        appointment.put("age", rs.getString("age") != null ? rs.getString("age") : "");
        appointment.put("weight", rs.getString("weight") != null ? rs.getString("weight") : "");
        appointment.put("height", rs.getString("height") != null ? rs.getString("height") : "");
        appointment.put("bp", rs.getString("blood_pressure") != null ? rs.getString("blood_pressure") : "");
        appointment.put("sugar", rs.getString("sugar_level") != null ? rs.getString("sugar_level") : "");
        appointment.put("bmi", rs.getString("bmi") != null ? rs.getString("bmi") : "");
        appointment.put("temperature", rs.getString("temperature") != null ? rs.getString("temperature") : "");
        
        allAppointments.add(appointment);
        
        // Categorize appointments
        java.util.Date appointmentDate = dateFormat.parse(rs.getString("appointment_date"));
        String status = rs.getString("status");
        
        if (!appointmentDate.before(today) && !status.equals("cancelled") && !status.equals("completed")) {
            upcomingAppointments.add(appointment);
        } else if (appointmentDate.before(today) || status.equals("completed") || status.equals("cancelled")) {
            pastAppointments.add(appointment);
        }
    }
%>

<div class="container fade-in-up">
    <!-- Statistics Cards -->
    <div class="row mb-5">
        <div class="col-md-3 mb-4">
            <div class="stat-card">
                <div class="stat-number"><%= totalAppointments %></div>
                <div class="stat-label">Total Appointments</div>
                <i class="fas fa-calendar-alt mt-3" style="color: var(--primary); font-size: 1.5rem;"></i>
            </div>
        </div>
        <div class="col-md-3 mb-4">
            <div class="stat-card">
                <div class="stat-number"><%= pendingCount + confirmedCount %></div>
                <div class="stat-label">Active</div>
                <i class="fas fa-clock mt-3" style="color: var(--warning); font-size: 1.5rem;"></i>
            </div>
        </div>
        <div class="col-md-3 mb-4">
            <div class="stat-card">
                <div class="stat-number"><%= completedCount %></div>
                <div class="stat-label">Completed</div>
                <i class="fas fa-check-circle mt-3" style="color: var(--success); font-size: 1.5rem;"></i>
            </div>
        </div>
        <div class="col-md-3 mb-4">
            <div class="stat-card">
                <div class="stat-number"><%= cancelledCount %></div>
                <div class="stat-label">Cancelled</div>
                <i class="fas fa-times-circle mt-3" style="color: var(--danger); font-size: 1.5rem;"></i>
            </div>
        </div>
    </div>

    <!-- Charts Section -->
    <div class="row mb-5">
        <div class="col-md-6 mb-4">
            <div class="chart-container">
                <h5 class="fw-bold mb-4">
                    <i class="fas fa-chart-pie me-2" style="color: var(--primary);"></i>
                    Appointment Distribution
                </h5>
                <canvas id="statusChart" height="250"></canvas>
            </div>
        </div>
        <div class="col-md-6 mb-4">
            <div class="chart-container">
                <h5 class="fw-bold mb-4">
                    <i class="fas fa-chart-bar me-2" style="color: var(--primary);"></i>
                    Appointment Overview
                </h5>
                <canvas id="overviewChart" height="250"></canvas>
            </div>
        </div>
    </div>

    <!-- Appointments Section -->
    <div class="glass-card p-4">
        <!-- Tabs -->
        <ul class="nav nav-tabs-custom mb-4" id="appointmentsTab" role="tablist">
            <li class="nav-item" role="presentation">
                <button class="navv-link active" id="upcoming-tab" data-bs-toggle="tab" data-bs-target="#upcoming" type="button" role="tab">
                    <i class="fas fa-clock me-2"></i>Upcoming (<%= upcomingAppointments.size() %>)
                </button>
            </li>
            <li class="nav-item" role="presentation">
                <button class="navv-link" id="past-tab" data-bs-toggle="tab" data-bs-target="#past" type="button" role="tab">
                    <i class="fas fa-history me-2"></i>Past (<%= pastAppointments.size() %>)
                </button>
            </li>
            <li class="nav-item" role="presentation">
                <button class="navv-link" id="all-tab" data-bs-toggle="tab" data-bs-target="#all" type="button" role="tab">
                    <i class="fas fa-list me-2"></i>All (<%= allAppointments.size() %>)
                </button>
            </li>
        </ul>

        <!-- Tab Content -->
        <div class="tab-content" id="appointmentsTabContent">
            <!-- Upcoming Appointments -->
            <div class="tab-pane fade show active" id="upcoming" role="tabpanel">
                <% if (upcomingAppointments.isEmpty()) { %>
                    <div class="empty-state">
                        <i class="fas fa-calendar-plus"></i>
                        <h5 class="fw-bold mb-3">No Upcoming Appointments</h5>
                        <p class="mb-4">You don't have any upcoming appointments scheduled.</p>
                        <a href="Bookappointment.jsp" class="btn btn-primary">
                            <i class="fas fa-calendar-plus me-2"></i>Book New Appointment
                        </a>
                    </div>
                <% } else { %>
                    <div class="row">
                        <% for (Map<String, String> appointment : upcomingAppointments) { 
                            String statusClass = appointment.get("status");
                        %>
                        <div class="col-lg-6 mb-4">
                            <div class="appointment-card">
                                <div class="appointment-date">
                                    <div class="d-flex justify-content-between align-items-center">
                                        <div>
                                            <h6 class="mb-0 fw-bold">
                                                <i class="fas fa-calendar-day me-2"></i>
                                                <%= new SimpleDateFormat("EEEE, MMM dd, yyyy").format(new SimpleDateFormat("yyyy-MM-dd").parse(appointment.get("date"))) %>
                                            </h6>
                                            <small class="mt-1 d-block">
                                                <i class="fas fa-clock me-1"></i><%= appointment.get("time") %>
                                            </small>
                                        </div>
                                        <span class="status-badge status-<%= statusClass %>">
                                            <%= statusClass.toUpperCase() %>
                                        </span>
                                    </div>
                                </div>
                                <div class="p-3">
                                    <div class="mb-2">
                                        <strong><i class="fas fa-user-md me-2" style="color: var(--primary);"></i>Dr. <%= appointment.get("doctor") %></strong>
                                        <br><small class="text-muted"><%= appointment.get("specialization") %></small>
                                    </div>
                                    <div class="mb-2">
                                        <i class="fas fa-hospital me-2" style="color: var(--primary);"></i><%= appointment.get("hospital") %>
                                        <br><small class="text-muted"><%= appointment.get("location") %></small>
                                    </div>
                                    <div class="d-flex justify-content-between align-items-center mt-3">
                                        <small class="text-muted">ID: #<%= appointment.get("id") %></small>
                                        <button class="btn btn-sm btn-outline-primary" onclick='viewAppointmentDetails(<%= convertToJson(appointment) %>)'>
                                            <i class="fas fa-eye me-1"></i>View Details
                                        </button>
                                    </div>
                                </div>
                            </div>
                        </div>
                        <% } %>
                    </div>
                <% } %>
            </div>

            <!-- Past Appointments -->
            <div class="tab-pane fade" id="past" role="tabpanel">
                <% if (pastAppointments.isEmpty()) { %>
                    <div class="empty-state">
                        <i class="fas fa-history"></i>
                        <h5 class="fw-bold mb-3">No Past Appointments</h5>
                        <p>You haven't had any appointments yet.</p>
                    </div>
                <% } else { %>
                    <div class="row">
                        <% for (Map<String, String> appointment : pastAppointments) { 
                            String statusClass = appointment.get("status");
                        %>
                        <div class="col-lg-6 mb-4">
                            <div class="appointment-card">
                                <div class="appointment-date">
                                    <div class="d-flex justify-content-between align-items-center">
                                        <div>
                                            <h6 class="mb-0 fw-bold">
                                                <i class="fas fa-calendar-day me-2"></i>
                                                <%= new SimpleDateFormat("MMM dd, yyyy").format(new SimpleDateFormat("yyyy-MM-dd").parse(appointment.get("date"))) %>
                                            </h6>
                                            <small class="mt-1 d-block">
                                                <i class="fas fa-clock me-1"></i><%= appointment.get("time") %>
                                            </small>
                                        </div>
                                        <span class="status-badge status-<%= statusClass %>">
                                            <%= statusClass.toUpperCase() %>
                                        </span>
                                    </div>
                                </div>
                                <div class="p-3">
                                    <div class="mb-2">
                                        <strong><i class="fas fa-user-md me-2" style="color: var(--primary);"></i>Dr. <%= appointment.get("doctor") %></strong>
                                        <br><small class="text-muted"><%= appointment.get("specialization") %></small>
                                    </div>
                                    <div class="mb-2">
                                        <i class="fas fa-hospital me-2" style="color: var(--primary);"></i><%= appointment.get("hospital") %>
                                    </div>
                                    <div class="d-flex justify-content-between align-items-center mt-3">
                                        <small class="text-muted">ID: #<%= appointment.get("id") %></small>
                                        <button class="btn btn-sm btn-outline-primary" onclick='viewAppointmentDetails(<%= convertToJson(appointment) %>)'>
                                            <i class="fas fa-eye me-1"></i>View Details
                                        </button>
                                    </div>
                                </div>
                            </div>
                        </div>
                        <% } %>
                    </div>
                <% } %>
            </div>

            <!-- All Appointments Table -->
            <div class="tab-pane fade" id="all" role="tabpanel">
                <% if (allAppointments.isEmpty()) { %>
                    <div class="empty-state">
                        <i class="fas fa-calendar-times"></i>
                        <h5 class="fw-bold mb-3">No Appointments Found</h5>
                        <p class="mb-4">You haven't booked any appointments yet.</p>
                        <a href="Bookappointment.jsp" class="btn btn-primary">
                            <i class="fas fa-calendar-plus me-2"></i>Book Your First Appointment
                        </a>
                    </div>
                <% } else { %>
                    <div class="table-responsive">
                        <table class="table table-custom">
                            <thead>
                                <tr>
                                    <th>Date & Time</th>
                                    <th>Doctor</th>
                                    <th>Specialization</th>
                                    <th>Hospital</th>
                                    <th>Status</th>
                                    <th>Action</th>
                                </tr>
                            </thead>
                            <tbody>
                                <% for (Map<String, String> appointment : allAppointments) { %>
                                <tr>
                                    <td>
                                        <strong><%= new SimpleDateFormat("MMM dd, yyyy").format(new SimpleDateFormat("yyyy-MM-dd").parse(appointment.get("date"))) %></strong>
                                        <br><small class="text-muted"><%= appointment.get("time") %></small>
                                    </td>
                                    <td>Dr. <%= appointment.get("doctor") %></td>
                                    <td><%= appointment.get("specialization") %></td>
                                    <td><%= appointment.get("hospital") %></td>
                                    <td>
                                        <span class="status-badge status-<%= appointment.get("status") %>">
                                            <%= appointment.get("status").toUpperCase() %>
                                        </span>
                                    </td>
                                    <td>
                                        <button class="btn btn-sm btn-outline-primary" onclick='viewAppointmentDetails(<%= convertToJson(appointment) %>)'>
                                            <i class="fas fa-eye"></i>
                                        </button>
                                    </td>
                                </tr>
                                <% } %>
                            </tbody>
                        </table>
                    </div>
                <% } %>
            </div>
        </div>
    </div>
</div>

<!-- Appointment Details Modal -->
<div class="modal fade" id="appointmentDetailsModal" tabindex="-1">
    <div class="modal-dialog modal-lg modal-dialog-centered">
        <div class="modal-content">
            <div class="modal-header">
                <h5 class="modal-title">
                    <i class="fas fa-calendar-check me-2"></i>Appointment Details
                </h5>
                <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
            </div>
            <div class="modal-body" id="appointmentDetailsContent">
                <!-- Content loaded dynamically -->
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">
                    <i class="fas fa-times me-1"></i>Close
                </button>
                <button type="button" class="btn btn-primary" onclick="printAppointmentDetails()">
                    <i class="fas fa-print me-1"></i>Print Details
                </button>
            </div>
        </div>
    </div>
</div>

<%
    } catch (Exception e) {
        out.println("<div class='container mt-4'><div class='alert alert-danger'>Error loading appointments: " + e.getMessage() + "</div></div>");
        e.printStackTrace();
    } finally {
        if (rs != null) try { rs.close(); } catch(Exception e) {}
        if (ps != null) try { ps.close(); } catch(Exception e) {}
        if (conn != null) try { conn.close(); } catch(Exception e) {}
    }
%>

<!-- Footer -->
<footer class="medi-footer">
    <div class="container">
        <p class="mb-0">
            <i class="fas fa-heartbeat me-1" style="color: var(--primary);"></i>
            &copy; 2025 CareSuite. Providing compassionate healthcare solutions.
        </p>
    </div>
</footer>

<script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/js/bootstrap.bundle.min.js"></script>

<script>
    // Initialize Charts
    document.addEventListener('DOMContentLoaded', function() {
        // Status Distribution Chart
        const statusCtx = document.getElementById('statusChart').getContext('2d');
        new Chart(statusCtx, {
            type: 'doughnut',
            data: {
                labels: ['Pending', 'Confirmed', 'Completed', 'Cancelled'],
                datasets: [{
                    data: [<%= pendingCount %>, <%= confirmedCount %>, <%= completedCount %>, <%= cancelledCount %>],
                    backgroundColor: ['#f59e0b', '#10b981', '#2e7d32', '#ef4444'],
                    borderWidth: 2,
                    borderColor: '#fff',
                    hoverOffset: 15
                }]
            },
            options: {
                responsive: true,
                maintainAspectRatio: true,
                plugins: {
                    legend: {
                        position: 'bottom',
                        labels: { padding: 15, usePointStyle: true, font: { size: 12 } }
                    },
                    tooltip: { backgroundColor: '#1f2937', titleFont: { size: 13 }, bodyFont: { size: 12 } }
                },
                cutout: '60%'
            }
        });

        // Overview Chart
        const overviewCtx = document.getElementById('overviewChart').getContext('2d');
        new Chart(overviewCtx, {
            type: 'bar',
            data: {
                labels: ['Total', 'Upcoming', 'Past'],
                datasets: [{
                    label: 'Appointments',
                    data: [<%= totalAppointments %>, <%= upcomingAppointments.size() %>, <%= pastAppointments.size() %>],
                    backgroundColor: ['#2e7d32', '#10b981', '#f59e0b'],
                    borderRadius: 8,
                    barPercentage: 0.6
                }]
            },
            options: {
                responsive: true,
                maintainAspectRatio: true,
                scales: {
                    y: { beginAtZero: true, ticks: { stepSize: 1, font: { size: 12 } }, grid: { color: '#e5e7eb' } },
                    x: { ticks: { font: { size: 12 } }, grid: { display: false } }
                },
                plugins: { legend: { display: false }, tooltip: { backgroundColor: '#1f2937' } }
            }
        });
    });

    // View Appointment Details Function
    function viewAppointmentDetails(appointment) {
        const formattedDate = new Date(appointment.date).toLocaleDateString('en-US', {
            weekday: 'long', year: 'numeric', month: 'long', day: 'numeric'
        });
        
        let statusBadgeClass = '', statusIcon = '';
        switch(appointment.status.toLowerCase()) {
            case 'pending': statusBadgeClass = 'bg-warning'; statusIcon = 'fa-clock'; break;
            case 'confirmed': statusBadgeClass = 'bg-success'; statusIcon = 'fa-check-circle'; break;
            case 'completed': statusBadgeClass = 'bg-primary'; statusIcon = 'fa-check-double'; break;
            case 'cancelled': statusBadgeClass = 'bg-danger'; statusIcon = 'fa-times-circle'; break;
            default: statusBadgeClass = 'bg-secondary'; statusIcon = 'fa-question-circle';
        }
        
        let detailsHtml = '';
        detailsHtml += '<div class="container-fluid p-0" id="printableArea">';
        detailsHtml += '<div class="alert ' + statusBadgeClass + ' text-white mb-4">';
        detailsHtml += '<i class="fas ' + statusIcon + ' me-2"></i>';
        detailsHtml += '<strong>Status: ' + appointment.status.toUpperCase() + '</strong>';
        detailsHtml += '</div>';
        
        detailsHtml += '<div class="row">';
        detailsHtml += '<div class="col-md-6 mb-3">';
        detailsHtml += '<div class="detail-card">';
        detailsHtml += '<h6 class="fw-bold mb-3"><i class="fas fa-info-circle me-2"></i>Appointment Information</h6>';
        detailsHtml += '<table class="table table-sm table-borderless mb-0">';
        detailsHtml += '<tr><td width="40%"><strong>Appointment ID:</strong></td><td>#' + escapeHtml(appointment.id) + '</td></tr>';
        detailsHtml += '<tr><td><strong>Date:</strong></td><td><i class="fas fa-calendar-alt me-1"></i>' + formattedDate + '</td></tr>';
        detailsHtml += '<tr><td><strong>Time:</strong></td><td><i class="fas fa-clock me-1"></i>' + escapeHtml(appointment.time) + '</td></tr>';
        
        if(appointment.notes && appointment.notes !== 'null' && appointment.notes !== '') {
            detailsHtml += '<tr><td><strong>Notes:</strong></td><td>' + escapeHtml(appointment.notes) + '</td></tr>';
        }
        
        detailsHtml += '</table></div></div>';
        
        detailsHtml += '<div class="col-md-6 mb-3">';
        detailsHtml += '<div class="detail-card">';
        detailsHtml += '<h6 class="fw-bold mb-3"><i class="fas fa-user-md me-2"></i>Doctor Information</h6>';
        detailsHtml += '<table class="table table-sm table-borderless mb-0">';
        detailsHtml += '<tr><td width="40%"><strong>Name:</strong></td><td>Dr. ' + escapeHtml(appointment.doctor) + '</td></tr>';
        detailsHtml += '<tr><td><strong>Specialization:</strong></td><td>' + escapeHtml(appointment.specialization) + '</td></tr>';
        detailsHtml += '<tr><td><strong>Qualification:</strong></td><td>' + (appointment.qualification && appointment.qualification !== 'null' ? escapeHtml(appointment.qualification) : 'N/A') + '</td></tr>';
        detailsHtml += '<tr><td><strong>Experience:</strong></td><td>' + (appointment.experience && appointment.experience !== 'null' ? appointment.experience : 'N/A') + ' years</td></tr>';
        detailsHtml += '<tr><td><strong>Consultation Fee:</strong></td><td>₹' + (appointment.fee && appointment.fee !== 'null' ? appointment.fee : '500') + '</td></tr>';
        detailsHtml += '</table></div></div>';
        detailsHtml += '</div>';
        
        detailsHtml += '<div class="row">';
        detailsHtml += '<div class="col-md-6 mb-3">';
        detailsHtml += '<div class="detail-card">';
        detailsHtml += '<h6 class="fw-bold mb-3"><i class="fas fa-hospital me-2"></i>Hospital Information</h6>';
        detailsHtml += '<table class="table table-sm table-borderless mb-0">';
        detailsHtml += '<tr><td width="40%"><strong>Name:</strong></td><td>' + escapeHtml(appointment.hospital) + '</td></tr>';
        
        let fullAddress = appointment.location || '';
        if(fullAddress) detailsHtml += '<tr><td><strong>Address:</strong></td><td>' + escapeHtml(fullAddress) + '</td></tr>';
        
        detailsHtml += '<tr><td><strong>Phone:</strong></td><td>' + (appointment.hospital_phone && appointment.hospital_phone !== 'null' ? escapeHtml(appointment.hospital_phone) : 'N/A') + '</td></tr>';
        detailsHtml += '</table></div></div>';
        
        detailsHtml += '<div class="col-md-6 mb-3">';
        detailsHtml += '<div class="detail-card">';
        detailsHtml += '<h6 class="fw-bold mb-3"><i class="fas fa-heartbeat me-2"></i>Vital Signs</h6>';
        detailsHtml += '<table class="table table-sm table-borderless mb-0">';
        
        if(appointment.bp && appointment.bp !== 'null' && appointment.bp !== '') {
            detailsHtml += '<tr><td width="40%"><strong>Blood Pressure:</strong></td><td>' + escapeHtml(appointment.bp) + ' mmHg</td></tr>';
        }
        if(appointment.sugar && appointment.sugar !== 'null' && appointment.sugar !== '') {
            detailsHtml += '<tr><td><strong>Blood Sugar:</strong></td><td>' + escapeHtml(appointment.sugar) + ' mg/dL</td></tr>';
        }
        if(appointment.weight && appointment.weight !== 'null' && appointment.weight !== '') {
            detailsHtml += '<tr><td><strong>Weight:</strong></td><td>' + escapeHtml(appointment.weight) + ' kg</td></tr>';
        }
        if(appointment.height && appointment.height !== 'null' && appointment.height !== '') {
            detailsHtml += '<tr><td><strong>Height:</strong></td><td>' + escapeHtml(appointment.height) + ' cm</td></tr>';
        }
        if(appointment.bmi && appointment.bmi !== 'null' && appointment.bmi !== '') {
            detailsHtml += '<tr><td><strong>BMI:</strong></td><td>' + escapeHtml(appointment.bmi) + '</td></tr>';
        }
        if(appointment.temperature && appointment.temperature !== 'null' && appointment.temperature !== '') {
            detailsHtml += '<tr><td><strong>Temperature:</strong></td><td>' + escapeHtml(appointment.temperature) + ' °F</td></tr>';
        }
        
        if(!appointment.bp && !appointment.sugar && !appointment.weight && !appointment.height) {
            detailsHtml += '<tr><td colspan="2" class="text-muted">No vital signs recorded yet.</td></tr>';
        }
        
        detailsHtml += '</table></div></div>';
        detailsHtml += '</div>';
        
        detailsHtml += '<div class="row">';
        detailsHtml += '<div class="col-12 mb-3">';
        detailsHtml += '<div class="detail-card">';
        detailsHtml += '<h6 class="fw-bold mb-3"><i class="fas fa-diagnoses me-2"></i>Diagnosis</h6>';
        detailsHtml += '<p class="mb-0">' + (appointment.diagnosis && appointment.diagnosis !== 'null' ? escapeHtml(appointment.diagnosis) : 'No diagnosis recorded yet.') + '</p>';
        detailsHtml += '</div></div></div>';
        
        detailsHtml += '<div class="row">';
        detailsHtml += '<div class="col-12 mb-3">';
        detailsHtml += '<div class="detail-card">';
        detailsHtml += '<h6 class="fw-bold mb-3"><i class="fas fa-prescription me-2"></i>Prescription</h6>';
        detailsHtml += '<p class="mb-0" style="white-space: pre-wrap;">' + (appointment.prescription && appointment.prescription !== 'null' ? escapeHtml(appointment.prescription) : 'No prescription available.') + '</p>';
        detailsHtml += '</div></div></div>';
        
        detailsHtml += '<div class="row mt-4">';
        detailsHtml += '<div class="col-12 text-center">';
        detailsHtml += '<hr>';
        detailsHtml += '<p class="text-muted small">';
        detailsHtml += '<i class="fas fa-heartbeat me-1"></i> This is an electronically generated document. ';
        detailsHtml += 'Generated on: ' + new Date().toLocaleString();
        detailsHtml += '</p>';
        detailsHtml += '</div></div>';
        
        detailsHtml += '</div>';
        
        document.getElementById('appointmentDetailsContent').innerHTML = detailsHtml;
        const modal = new bootstrap.Modal(document.getElementById('appointmentDetailsModal'));
        modal.show();
    }

    // FIXED PRINT FUNCTION - Works correctly
    function printAppointmentDetails() {
        const modalContent = document.getElementById('appointmentDetailsContent');
        if(!modalContent) {
            alert('No content to print');
            return;
        }
        
        const printWindow = window.open('', '_blank', 'width=900,height=700,scrollbars=yes,resizable=yes');
        if(!printWindow) {
            alert('Please allow popups to print');
            return;
        }
        
        const currentDate = new Date().toLocaleString();
        const contentHtml = modalContent.innerHTML;
        
        printWindow.document.write('<!DOCTYPE html>');
        printWindow.document.write('<html>');
        printWindow.document.write('<head>');
        printWindow.document.write('<title>Appointment Details - CareSuite</title>');
        printWindow.document.write('<meta charset="UTF-8">');
        printWindow.document.write('<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/css/bootstrap.min.css" rel="stylesheet">');
        printWindow.document.write('<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">');
        printWindow.document.write('<style>');
        printWindow.document.write(`
            body { 
                font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif; 
                padding: 30px; 
                background: white;
                color: #333;
            }
            .print-header {
                text-align: center;
                margin-bottom: 30px;
                padding-bottom: 20px;
                border-bottom: 3px solid #2e7d32;
            }
            .print-header h1 {
                color: #2e7d32;
                font-size: 28px;
                margin-bottom: 5px;
            }
            .print-header p {
                color: #666;
                margin: 0;
            }
            .print-footer {
                text-align: center;
                margin-top: 40px;
                padding-top: 20px;
                border-top: 1px solid #ddd;
                font-size: 12px;
                color: #666;
            }
            .detail-card {
                background: #f8f9fa;
                border-radius: 8px;
                padding: 15px;
                margin-bottom: 20px;
                border-left: 4px solid #2e7d32;
            }
            .detail-card h6 {
                color: #2e7d32;
                font-weight: bold;
                margin-bottom: 15px;
            }
            .alert {
                padding: 12px;
                border-radius: 8px;
                margin-bottom: 20px;
            }
            .bg-warning { background: #f59e0b; color: white; }
            .bg-success { background: #10b981; color: white; }
            .bg-primary { background: #2e7d32; color: white; }
            .bg-danger { background: #ef4444; color: white; }
            table {
                width: 100%;
                margin-bottom: 0;
            }
            td {
                padding: 6px 0;
            }
            td:first-child {
                width: 40%;
                font-weight: 600;
            }
            @media print {
                body { padding: 20px; margin: 0; }
                .detail-card { break-inside: avoid; page-break-inside: avoid; }
                .btn { display: none; }
            }
        `);
        printWindow.document.write('</style>');
        printWindow.document.write('</head>');
        printWindow.document.write('<body>');
        
        printWindow.document.write('<div class="print-header">');
        printWindow.document.write('<h1><i class="fas fa-hospital-user"></i> CareSuite</h1>');
        printWindow.document.write('<p>Healthcare Management System</p>');
        printWindow.document.write('<p class="text-muted">Appointment Details - Printed on ' + currentDate + '</p>');
        printWindow.document.write('</div>');
        
        printWindow.document.write('<div class="print-content">');
        printWindow.document.write(contentHtml);
        printWindow.document.write('</div>');
        
        printWindow.document.write('<div class="print-footer">');
        printWindow.document.write('<p><i class="fas fa-heartbeat me-1"></i> This is an electronically generated document from CareSuite.</p>');
        printWindow.document.write('<p>For any queries, please contact your healthcare provider.</p>');
        printWindow.document.write('</div>');
        
        printWindow.document.write('</body>');
        printWindow.document.write('</html>');
        printWindow.document.close();
        
        printWindow.onload = function() {
            setTimeout(function() {
                printWindow.print();
            }, 500);
        };
    }

    // Helper function to escape HTML to prevent XSS
    function escapeHtml(text) {
        if(!text) return '';
        const div = document.createElement('div');
        div.textContent = text;
        return div.innerHTML;
    }
</script>

<%!
// Helper function to convert appointment map to JSON string
String convertToJson(Map<String, String> appointment) {
    StringBuilder json = new StringBuilder();
    json.append("{");
    json.append("\"id\":\"").append(escapeJson(appointment.get("id"))).append("\",");
    json.append("\"date\":\"").append(escapeJson(appointment.get("date"))).append("\",");
    json.append("\"time\":\"").append(escapeJson(appointment.get("time"))).append("\",");
    json.append("\"status\":\"").append(escapeJson(appointment.get("status"))).append("\",");
    json.append("\"doctor\":\"").append(escapeJson(appointment.get("doctor"))).append("\",");
    json.append("\"doctor_email\":\"").append(escapeJson(appointment.get("doctor_email"))).append("\",");
    json.append("\"doctor_contact\":\"").append(escapeJson(appointment.get("doctor_contact"))).append("\",");
    json.append("\"specialization\":\"").append(escapeJson(appointment.get("specialization"))).append("\",");
    json.append("\"qualification\":\"").append(escapeJson(appointment.get("qualification"))).append("\",");
    json.append("\"experience\":\"").append(escapeJson(appointment.get("experience"))).append("\",");
    json.append("\"fee\":\"").append(escapeJson(appointment.get("fee"))).append("\",");
    json.append("\"hospital\":\"").append(escapeJson(appointment.get("hospital"))).append("\",");
    json.append("\"location\":\"").append(escapeJson(appointment.get("location"))).append("\",");
    json.append("\"hospital_phone\":\"").append(escapeJson(appointment.get("hospital_phone"))).append("\",");
    json.append("\"notes\":\"").append(escapeJson(appointment.get("notes"))).append("\",");
    json.append("\"prescription\":\"").append(escapeJson(appointment.get("prescription"))).append("\",");
    json.append("\"diagnosis\":\"").append(escapeJson(appointment.get("diagnosis"))).append("\",");
    json.append("\"bp\":\"").append(escapeJson(appointment.get("bp"))).append("\",");
    json.append("\"sugar\":\"").append(escapeJson(appointment.get("sugar"))).append("\",");
    json.append("\"weight\":\"").append(escapeJson(appointment.get("weight"))).append("\",");
    json.append("\"height\":\"").append(escapeJson(appointment.get("height"))).append("\",");
    json.append("\"bmi\":\"").append(escapeJson(appointment.get("bmi"))).append("\",");
    json.append("\"temperature\":\"").append(escapeJson(appointment.get("temperature"))).append("\"");
    json.append("}");
    return json.toString();
}

// Helper function to escape special characters for JSON
String escapeJson(String value) {
    if (value == null) return "";
    return value.replace("\\", "\\\\")
                .replace("\"", "\\\"")
                .replace("\n", "\\n")
                .replace("\r", "\\r")
                .replace("\t", "\\t");
}
%>
</body>
</html>