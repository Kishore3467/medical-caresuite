<%@ page import="java.sql.*, java.util.*, java.text.*" %>
<%@ page import="com.hospital.util.DBConnection" %>

<%
    String role = (String) session.getAttribute("role");
    if (role == null || !role.equalsIgnoreCase("admin")) {
        response.sendRedirect("login.jsp?error=unauthorized");
        return;
    }
    
    String username = (String) session.getAttribute("username");
%>

<!DOCTYPE html>
<html>
<head>
    <title>Admin Dashboard - CareSuite</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
    
    <style>
        :root {
            /* Green Medical Theme */
            --primary-green: #2e7d32;
            --primary-green-light: #4caf50;
            --primary-green-dark: #1b5e20;
            --secondary-teal: #26a69a;
            --accent-blue: #29b6f6;
            --accent-orange: #ff9800;
            --danger-red: #f44336;
            --warning-yellow: #ffc107;
            
            /* Neutral Colors */
            --light-gray: #f8f9fa;
            --medium-gray: #e9ecef;
            --dark-gray: #495057;
            --text-dark: #212529;
            --text-light: #6c757d;
            --white: #ffffff;
            
            /* UI Elements */
            --card-radius: 12px;
            --btn-radius: 8px;
            --shadow-light: 0 2px 10px rgba(46, 125, 50, 0.08);
            --shadow-medium: 0 4px 20px rgba(46, 125, 50, 0.12);
            --shadow-dark: 0 8px 30px rgba(46, 125, 50, 0.15);
            --transition: all 0.3s ease;
        }

        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
            font-family: 'Segoe UI', 'Roboto', 'Helvetica Neue', Arial, sans-serif;
        }

        body {
            background-color: #f5f9f5;
            color: var(--text-dark);
            overflow-x: hidden;
            position: relative;
        }

        /* Watermark Icon */
        .watermark-icon {
            position: fixed;
            z-index: -1;
            opacity: 0.05;
            font-size: 300px;
            color: var(--primary-green);
            pointer-events: none;
        }

        .watermark-1 {
            top: 20%;
            left: 10%;
            transform: rotate(-15deg);
        }

        .watermark-2 {
            bottom: 20%;
            right: 10%;
            transform: rotate(15deg);
        }

        .watermark-3 {
            top: 50%;
            left: 50%;
            transform: translate(-50%, -50%) rotate(30deg);
            font-size: 200px;
        }

        /* Header Navigation */
        .main-header {
            background: linear-gradient(135deg, var(--primary-green), var(--primary-green-dark));
            color: white;
            box-shadow: var(--shadow-medium);
            position: fixed;
            top: 0;
            width: 100%;
            z-index: 1000;
        }

        .header-content {
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding: 1rem 2rem;
        }

        .logo-container {
            display: flex;
            align-items: center;
            gap: 1rem;
        }

        .logo {
            font-size: 2.2rem;
            background: rgba(255, 255, 255, 0.15);
            width: 50px;
            height: 50px;
            border-radius: 12px;
            display: flex;
            align-items: center;
            justify-content: center;
        }

        .hospital-info h1 {
            font-size: 1.5rem;
            font-weight: 700;
            margin-bottom: 0.2rem;
        }

        .hospital-info p {
            font-size: 0.9rem;
            opacity: 0.9;
        }

        /* Header User Profile (Different from sidebar) */
        .user-controls {
            display: flex;
            align-items: center;
            gap: 1.5rem;
        }

        .notification-bell {
            position: relative;
            font-size: 1.3rem;
            cursor: pointer;
        }

        .notification-badge {
            position: absolute;
            top: -8px;
            right: -8px;
            background: var(--danger-red);
            color: white;
            font-size: 0.7rem;
            width: 20px;
            height: 20px;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
        }

        /* Header User Profile Styling */
        .header-user-profile {
            display: flex;
            align-items: center;
            gap: 0.8rem;
            background: rgba(255, 255, 255, 0.1);
            padding: 0.6rem 1.2rem;
            border-radius: 50px;
            cursor: pointer;
            transition: var(--transition);
        }

        .header-user-profile:hover {
            background: rgba(255, 255, 255, 0.2);
        }

        .header-avatar {
            width: 40px;
            height: 40px;
            border-radius: 50%;
            background: var(--secondary-teal);
            display: flex;
            align-items: center;
            justify-content: center;
            font-weight: bold;
        }

        /* Sidebar Styling */
        .sidebar {
            background: linear-gradient(180deg, #2d7c31 0%, #1c5f21 100%);
            color: white;
            width: 280px;
            height: 100vh;
            position: fixed;
            left: 0;
            top: 0;
            overflow-y: auto;
            box-shadow: 2px 0 10px rgba(0, 0, 0, 0.1);
            z-index: 999;
        }

        .sidebar-header {
            padding: 1.5rem 1.5rem 1rem;
            border-bottom: 1px solid rgba(255, 255, 255, 0.1);
        }

        .brand {
            display: flex;
            align-items: center;
            gap: 12px;
        }

        .brand-icon {
            width: 40px;
            height: 40px;
            background: rgba(255, 255, 255, 0.1);
            border-radius: 10px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1.5rem;
        }

        .brand-text {
            font-size: 1.5rem;
            font-weight: 700;
            letter-spacing: 0.5px;
        }

        /* Sidebar Profile Styling (Different from header) */
        .sidebar-profile {
            padding: 1.5rem;
            text-align: center;
            border-bottom: 1px solid rgba(255, 255, 255, 0.1);
        }

        .sidebar-avatar {
            width: 80px;
            height: 80px;
            margin: 0 auto 1rem;
            background: rgba(255, 255, 255, 0.1);
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 2rem;
            border: 3px solid rgba(255, 255, 255, 0.2);
        }

        .sidebar-avatar img {
            width: 100%;
            height: 100%;
            border-radius: 50%;
            object-fit: cover;
        }

        .nav-menu {
            list-style: none;
            padding: 1rem 0;
            margin: 0;
        }

        .nav-item {
            margin: 0.25rem 0;
        }

        .nav-link {
            display: flex;
            align-items: center;
            padding: 0.85rem 1.5rem;
            color: rgba(255, 255, 255, 0.8);
            text-decoration: none;
            transition: all 0.3s ease;
            gap: 12px;
        }

        .nav-link:hover {
            background: rgba(255, 255, 255, 0.1);
            color: white;
            padding-left: 2rem;
        }

        .nav-link.active {
            background: rgba(255, 255, 255, 0.15);
            color: white;
            border-left: 4px solid #4dabf7;
        }

        .nav-icon {
            width: 20px;
            font-size: 1.1rem;
            text-align: center;
        }

        .nav-text {
            font-size: 0.95rem;
            font-weight: 500;
        }

        .border-white-10 {
            border-color: rgba(255, 255, 255, 0.1) !important;
        }

        .opacity-90 {
            opacity: 0.9;
        }

        .opacity-75 {
            opacity: 0.75;
        }

        .fw-bold {
            font-weight: 600 !important;
        }

        .small {
            font-size: 0.875rem;
        }

        /* Main Content */
        .main-content {
            margin-left: 280px;
            margin-top: 80px;
            padding: 2rem;
            min-height: calc(100vh - 80px);
            transition: var(--transition);
            position: relative;
            z-index: 1;
        }

        /* Dashboard Stats */
        .dashboard-stats {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(240px, 1fr));
            gap: 1.5rem;
            margin-bottom: 2rem;
        }

        .stat-card {
            background: var(--white);
            border-radius: var(--card-radius);
            padding: 1.5rem;
            box-shadow: var(--shadow-light);
            display: flex;
            align-items: center;
            gap: 1.5rem;
            transition: var(--transition);
            border-top: 4px solid var(--primary-green);
        }

        .stat-card:hover {
            transform: translateY(-5px);
            box-shadow: var(--shadow-medium);
        }

        .stat-icon {
            width: 60px;
            height: 60px;
            border-radius: 12px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1.8rem;
        }

        .stat-icon.hospital {
            background: rgba(46, 125, 50, 0.1);
            color: var(--primary-green);
        }

        .stat-icon.doctor {
            background: rgba(38, 166, 154, 0.1);
            color: var(--secondary-teal);
        }

        .stat-icon.patient {
            background: rgba(41, 182, 246, 0.1);
            color: var(--accent-blue);
        }

        .stat-icon.revenue {
            background: rgba(255, 152, 0, 0.1);
            color: var(--accent-orange);
        }

        .stat-info h3 {
            font-size: 1.8rem;
            font-weight: 700;
            margin-bottom: 0.2rem;
            color: var(--primary-green);
        }

        .stat-info p {
            color: var(--text-light);
            font-size: 0.9rem;
        }

        /* Charts Grid */
        .charts-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(400px, 1fr));
            gap: 1.5rem;
            margin-bottom: 2rem;
        }

        .chart-card {
            background: var(--white);
            border-radius: var(--card-radius);
            padding: 1.5rem;
            box-shadow: var(--shadow-light);
            transition: var(--transition);
        }

        .chart-card:hover {
            transform: translateY(-5px);
            box-shadow: var(--shadow-medium);
            border-color: var(--primary-green);
        }

        .chart-header {
            display: flex;
            align-items: center;
            justify-content: space-between;
            margin-bottom: 1.5rem;
        }

        .chart-title {
            font-size: 1.2rem;
            font-weight: 700;
            color: var(--primary-green);
            display: flex;
            align-items: center;
            gap: 0.8rem;
        }

        /* Table Cards */
        .table-card {
            background: var(--white);
            border-radius: var(--card-radius);
            padding: 1.5rem;
            box-shadow: var(--shadow-light);
            margin-bottom: 2rem;
        }

        .data-table {
            width: 100%;
            border-collapse: collapse;
        }

        .data-table thead {
            background: rgba(46, 125, 50, 0.08);
        }

        .data-table th {
            padding: 1.2rem 1rem;
            text-align: left;
            font-weight: 600;
            color: var(--primary-green);
            border-bottom: 2px solid #d1e7dd;
        }

        .data-table td {
            padding: 1rem;
            border-bottom: 1px solid var(--medium-gray);
        }

        .data-table tbody tr {
            transition: var(--transition);
        }

        .data-table tbody tr:hover {
            background: rgba(46, 125, 50, 0.05);
        }

        /* Status Badges */
        .status-badge {
            padding: 0.3rem 0.8rem;
            border-radius: 20px;
            font-size: 0.8rem;
            font-weight: 600;
            display: inline-block;
        }

        .badge-verified {
            background: rgba(46, 125, 50, 0.15);
            color: var(--primary-green);
        }

        .badge-pending {
            background: rgba(255, 193, 7, 0.15);
            color: #b38700;
        }

        .badge-rejected {
            background: rgba(244, 67, 54, 0.15);
            color: var(--danger-red);
        }

        /* Action buttons in table */
        .action-buttons {
            display: flex;
            gap: 5px;
        }

        .btn-action {
            width: 35px;
            height: 35px;
            border-radius: 8px;
            border: none;
            display: flex;
            align-items: center;
            justify-content: center;
            cursor: pointer;
            transition: all 0.3s;
        }

        .btn-view {
            background: rgba(46, 125, 50, 0.1);
            color: var(--primary-green);
        }

        .btn-edit {
            background: rgba(255, 152, 0, 0.1);
            color: var(--accent-orange);
        }

        .btn-verify {
            background: rgba(38, 166, 154, 0.1);
            color: var(--secondary-teal);
        }

        .btn-action:hover {
            transform: scale(1.1);
        }

        /* Responsive Design */
        @media (max-width: 992px) {
            .sidebar {
                width: 240px;
            }
            .main-content {
                margin-left: 240px;
            }
            .charts-grid {
                grid-template-columns: 1fr;
            }
        }

        @media (max-width: 768px) {
            .sidebar {
                transform: translateX(-100%);
                width: 280px;
                transition: transform 0.3s ease;
            }
            .sidebar.active {
                transform: translateX(0);
            }
            .main-content {
                margin-left: 0;
                padding: 1rem;
            }
            .header-content {
                padding: 1rem;
            }
            .hospital-info h1 {
                font-size: 1.2rem;
            }
            .menu-toggle {
                display: block !important;
            }
            .watermark-icon {
                display: none;
            }
        }

        /* Menu Toggle for Mobile */
        .menu-toggle {
            display: none;
            font-size: 1.5rem;
            background: none;
            border: none;
            color: white;
            cursor: pointer;
            width: 40px;
            height: 40px;
            display: flex;
            align-items: center;
            justify-content: center;
            border-radius: 8px;
            transition: var(--transition);
        }

        .menu-toggle:hover {
            background: rgba(255, 255, 255, 0.1);
        }

        /* Empty State */
        .empty-state {
            text-align: center;
            padding: 3rem;
            color: var(--text-light);
        }

        .empty-state i {
            font-size: 3rem;
            margin-bottom: 1rem;
            color: var(--medium-gray);
        }

        /* Section Headers */
        .section-header {
            margin-bottom: 2rem;
        }

        .section-header h2 {
            color: var(--primary-green);
            font-weight: 700;
            display: flex;
            align-items: center;
            gap: 0.8rem;
            margin-bottom: 0.5rem;
        }

        .section-header .text-muted {
            color: var(--text-light);
            font-size: 0.95rem;
        }

        /* Form Elements */
        .form-card {
            background: var(--white);
            border-radius: var(--card-radius);
            padding: 2rem;
            box-shadow: var(--shadow-light);
        }

        .form-title {
            color: var(--primary-green);
            margin-bottom: 1.5rem;
            padding-bottom: 1rem;
            border-bottom: 2px solid var(--medium-gray);
            display: flex;
            align-items: center;
            gap: 0.8rem;
        }

        .form-group {
            margin-bottom: 1.5rem;
        }

        .form-label {
            font-weight: 600;
            color: var(--dark-gray);
            margin-bottom: 0.5rem;
            display: block;
        }

        .form-control, .form-select {
            border: 1px solid #d1e7dd;
            border-radius: var(--btn-radius);
            padding: 0.8rem 1rem;
            font-size: 1rem;
            transition: var(--transition);
            width: 100%;
        }

        .form-control:focus, .form-select:focus {
            border-color: var(--primary-green);
            box-shadow: 0 0 0 0.25rem rgba(46, 125, 50, 0.25);
            outline: none;
        }

        .btn-CareSuite {
            background: linear-gradient(135deg, var(--primary-green), var(--primary-green-light));
            color: white;
            border: none;
            border-radius: var(--btn-radius);
            padding: 0.8rem 1.8rem;
            font-weight: 600;
            transition: var(--transition);
            display: inline-flex;
            align-items: center;
            gap: 0.5rem;
            cursor: pointer;
            text-decoration: none;
        }

        .btn-CareSuite:hover {
            background: linear-gradient(135deg, var(--primary-green-dark), var(--primary-green));
            transform: translateY(-2px);
            box-shadow: var(--shadow-medium);
            color: white;
        }

        /* Utility Classes */
        .mb-0 { margin-bottom: 0 !important; }
        .mb-2 { margin-bottom: 0.5rem !important; }
        .mb-3 { margin-bottom: 1rem !important; }
        .mt-2 { margin-top: 0.5rem !important; }
        .mt-3 { margin-top: 1rem !important; }
        .mt-4 { margin-top: 1.5rem !important; }
        .pt-3 { padding-top: 1rem !important; }
        .mx-3 { margin-left: 1rem !important; margin-right: 1rem !important; }
        .me-1 { margin-right: 0.25rem !important; }
        .me-2 { margin-right: 0.5rem !important; }
        .ms-1 { margin-left: 0.25rem !important; }
        .text-success { color: var(--primary-green) !important; }
        .text-muted { color: var(--text-light) !important; }
        .btn-sm { padding: 0.5rem 1rem; font-size: 0.875rem; }
        .d-flex { display: flex !important; }
        .justify-content-between { justify-content: space-between !important; }
        .align-items-center { align-items: center !important; }
        .table-responsive { overflow-x: auto; }
        .content-section { display: none; }
        .content-section.active { display: block; animation: fadeIn 0.5s ease; }
        
        @keyframes fadeIn {
            from { opacity: 0; transform: translateY(10px); }
            to { opacity: 1; transform: translateY(0); }
        }
    </style>
</head>
<body>
    <!-- Watermark Icons -->
    <div class="watermark-icon watermark-1">
        <i class="fas fa-hospital"></i>
    </div>
    <div class="watermark-icon watermark-2">
        <i class="fas fa-shield-alt"></i>
    </div>
    <div class="watermark-icon watermark-3">
        <i class="fas fa-user-md"></i>
    </div>

    <!-- Header -->
    <header class="main-header">
        <div class="header-content">
            <div class="logo-container">
                <button class="menu-toggle" id="menuToggle">
                    <i class="fas fa-bars"></i>
                </button>
                <div class="logo">
                    <i class="fas fa-hospital"></i>
                </div>
                <div class="hospital-info">
                    <h1>CareSuite Admin Dashboard</h1>
                    <p>Administrator Panel</p>
                </div>
            </div>
            
            <div class="user-controls">
                <div class="notification-bell">
                    <i class="fas fa-bell"></i>
                    <span class="notification-badge">3</span>
                </div>
                <div class="header-user-profile" id="userProfile">
                    <div class="header-avatar">
                        <%= username != null ? username.substring(0, 1).toUpperCase() : "A" %>
                    </div>
                    <div>
                        <div style="font-weight: 600;"><%= username != null ? username : "Admin" %></div>
                        <div style="font-size: 0.85rem; opacity: 0.9;">System Administrator</div>
                    </div>
                    <i class="fas fa-chevron-down ms-2"></i>
                </div>
            </div>
        </div>
    </header>

    <!-- Sidebar -->
    <nav class="sidebar" id="sidebar">
        <!-- Sidebar Header with Brand Logo -->
        <div class="sidebar-header">
            <div class="brand">
                <div class="brand-icon">
                    <i class="fas fa-heartbeat"></i>
                </div>
                <span class="brand-text">CareSuite</span>
            </div>
        </div>
        
        <!-- Sidebar Profile Section -->
        <div class="sidebar-profile">
            <div class="sidebar-avatar">
                <!-- You can replace this with an actual image -->
                <!-- <img src="profile-image.jpg" alt="User Avatar"> -->
                <i class="fas fa-user-shield"></i>
            </div>
            <h6 class="mb-2 fw-bold"><%= username != null ? username : "Administrator" %></h6>
            <p class="small mb-0 opacity-90">
                <i class="fas fa-user-tag me-1"></i> System Administrator
            </p>
            <p class="small mt-2 mb-0 opacity-75">
                <i class="fas fa-hospital me-1"></i> 
                CareSuite Healthcare System
            </p>
        </div>
        
        <!-- Navigation Menu -->
        <ul class="nav-menu">
            <li class="nav-item">
                <a class="nav-link active" data-section="dashboard">
                    <i class="fas fa-tachometer-alt nav-icon"></i>
                    <span class="nav-text">Dashboard</span>
                </a>
            </li>
            <li class="nav-item">
                <a class="nav-link" href="caresuite_hospitals.jsp">
                    <i class="fas fa-hospital nav-icon"></i>
                    <span class="nav-text">Manage Hospitals</span>
                </a>
            </li>
            <li class="nav-item">
                <a class="nav-link" href="caresuite_doctors.jsp">
                    <i class="fas fa-user-md nav-icon"></i>
                    <span class="nav-text">Manage Doctors</span>
                </a>
            </li>
            <li class="nav-item">
                <a class="nav-link" href="patients.jsp">
                    <i class="fas fa-user-injured nav-icon"></i>
                    <span class="nav-text">Manage Patients</span>
                </a>
            </li>
            <li class="nav-item">
                <a class="nav-link" href="appointments.jsp">
                    <i class="fas fa-calendar-check nav-icon"></i>
                    <span class="nav-text">Appointments</span>
                </a>
            </li>
            <li class="nav-item">
                <a class="nav-link" data-section="reports">
                    <i class="fas fa-chart-bar nav-icon"></i>
                    <span class="nav-text">Reports & Analytics</span>
                </a>
            </li>
            <li class="nav-item">
                <a class="nav-link" data-section="systemSettings">
                    <i class="fas fa-cog nav-icon"></i>
                    <span class="nav-text">System Settings</span>
                </a>
            </li>
            
            <!-- Logout with separator -->
            <li class="nav-item mt-4 pt-3 border-top border-white-10 mx-3">
                <a href="logout.jsp" class="nav-link">
                    <i class="fas fa-sign-out-alt nav-icon"></i>
                    <span class="nav-text">Logout</span>
                </a>
            </li>
        </ul>
    </nav>

    <!-- Main Content -->
    <main class="main-content" id="mainContent">
        <!-- Dashboard Section -->
        <section id="dashboard" class="content-section active">
            <div class="section-header">
                <h2><i class="fas fa-tachometer-alt"></i> Admin Dashboard</h2>
                <div class="text-muted">Welcome to CareSuite Administration Panel</div>
            </div>

            <%
                // Initialize statistics variables
                int totalHospitals = 0, totalDoctors = 0, totalPatients = 0, totalAppointments = 0;
                int verifiedHospitals = 0, pendingHospitals = 0, rejectedHospitals = 0;
                int activeDoctors = 0, activePatients = 0;
                double totalRevenue = 0.0;
                
                // HashMaps for charts
                Map<String, Integer> hospitalStatus = new LinkedHashMap<>();
                Map<String, Integer> doctorSpecialization = new LinkedHashMap<>();
                Map<String, Integer> appointmentStatus = new LinkedHashMap<>();
                Map<String, Integer> monthlyAppointments = new LinkedHashMap<>();
                Map<String, Integer> hospitalTypes = new LinkedHashMap<>();
                
                Connection conn = null;
                Statement stmt = null;
                ResultSet rs = null;
                
                try {
                    conn = DBConnection.getConnection();
                    stmt = conn.createStatement();
                    
                    // Total Hospitals
                    rs = stmt.executeQuery("SELECT COUNT(*) AS cnt FROM hospitals");
                    if(rs.next()) totalHospitals = rs.getInt("cnt");
                    rs.close();
                    
                    // Hospital Status Statistics
                    rs = stmt.executeQuery("SELECT verification_status, COUNT(*) AS cnt FROM hospitals GROUP BY verification_status");
                    while(rs.next()) {
                        String status = rs.getString("verification_status");
                        int count = rs.getInt("cnt");
                        hospitalStatus.put(status, count);
                        
                        if("VERIFIED".equals(status)) verifiedHospitals = count;
                        else if("PENDING".equals(status)) pendingHospitals = count;
                        else if("REJECTED".equals(status)) rejectedHospitals = count;
                    }
                    rs.close();
                    
                    // Total Doctors
                    rs = stmt.executeQuery("SELECT COUNT(*) AS cnt FROM doctors");
                    if(rs.next()) totalDoctors = rs.getInt("cnt");
                    rs.close();
                    
                    // Active Doctors
                    rs = stmt.executeQuery(
    "SELECT COUNT(*) AS cnt FROM doctors WHERE profile_status = 'approved'"
);

                    if(rs.next()) activeDoctors = rs.getInt("cnt");
                    rs.close();
                    
                    // Total Patients
                    rs = stmt.executeQuery("SELECT COUNT(*) AS cnt FROM patients");
                    if(rs.next()) totalPatients = rs.getInt("cnt");
                    rs.close();
                    
                    // Active Patients
                    rs = stmt.executeQuery(
    "SELECT COUNT(*) AS cnt " +
    "FROM patients p " +
    "JOIN users u ON p.user_id = u.id " +
    "WHERE u.status = 'active'"
);

                    if(rs.next()) activePatients = rs.getInt("cnt");
                    rs.close();
                    
                    // Total Appointments
                    rs = stmt.executeQuery("SELECT COUNT(*) AS cnt FROM appointments");
                    if(rs.next()) totalAppointments = rs.getInt("cnt");
                    rs.close();
                    
                    // Doctor Specialization Distribution
                    rs = stmt.executeQuery("SELECT specialization, COUNT(*) AS cnt FROM doctors GROUP BY specialization LIMIT 8");
                    while(rs.next()) {
                        doctorSpecialization.put(rs.getString("specialization"), rs.getInt("cnt"));
                    }
                    rs.close();
                    
                    // Appointment Status Distribution
                    rs = stmt.executeQuery("SELECT status, COUNT(*) AS cnt FROM appointments GROUP BY status");
                    while(rs.next()) {
                        appointmentStatus.put(rs.getString("status"), rs.getInt("cnt"));
                    }
                    rs.close();
                    
                    // Hospital Types Distribution
                    rs = stmt.executeQuery("SELECT organisation_type, COUNT(*) AS cnt FROM hospitals WHERE organisation_type IS NOT NULL GROUP BY organisation_type");
                    while(rs.next()) {
                        hospitalTypes.put(rs.getString("organisation_type"), rs.getInt("cnt"));
                    }
                    rs.close();
                    
                    // Monthly Appointments (last 30 days)
                    rs = stmt.executeQuery(
                        "SELECT DATE(appointment_date) AS day, COUNT(*) AS cnt " +
                        "FROM appointments " +
                        "WHERE appointment_date >= DATE_SUB(NOW(), INTERVAL 30 DAY) " +
                        "GROUP BY day ORDER BY day"
                    );
                    while(rs.next()) {
                        monthlyAppointments.put(rs.getString("day"), rs.getInt("cnt"));
                    }
                    rs.close();
                    
                    // Total Revenue (from appointments)
                    rs = stmt.executeQuery(
                        "SELECT SUM(d.consultation_fee) AS revenue " +
                        "FROM appointments a " +
                        "JOIN doctors d ON a.doctor_id = d.id " +
                        "WHERE a.status = 'completed'"
                    );
                    if(rs.next()) {
                        totalRevenue = rs.getDouble("revenue");
                    }
                    rs.close();
                    
                } catch(Exception e) {
                    out.println("<div class='alert alert-danger'>Error loading data: " + e.getMessage() + "</div>");
                    e.printStackTrace();
                } finally {
                    try { if(rs != null) rs.close(); } catch(Exception e) {}
                    try { if(stmt != null) stmt.close(); } catch(Exception e) {}
                    try { if(conn != null) conn.close(); } catch(Exception e) {}
                }
            %>

            <!-- Statistics Cards -->
            <div class="dashboard-stats">
                <div class="stat-card">
                    <div class="stat-icon hospital">
                        <i class="fas fa-hospital"></i>
                    </div>
                    <div class="stat-info">
                        <h3><%= totalHospitals %></h3>
                        <p>Total Hospitals</p>
                        <small class="text-success"><%= verifiedHospitals %> Verified</small>
                    </div>
                </div>

                <div class="stat-card">
                    <div class="stat-icon doctor">
                        <i class="fas fa-user-md"></i>
                    </div>
                    <div class="stat-info">
                        <h3><%= totalDoctors %></h3>
                        <p>Doctors Registered</p>
                        <small class="text-success"><%= activeDoctors %> Active</small>
                    </div>
                </div>

                <div class="stat-card">
                    <div class="stat-icon patient">
                        <i class="fas fa-user-injured"></i>
                    </div>
                    <div class="stat-info">
                        <h3><%= totalPatients %></h3>
                        <p>Patients</p>
                        <small class="text-success"><%= totalAppointments %> Appointments</small>
                    </div>
                </div>

                <div class="stat-card">
                    <div class="stat-icon revenue">
                        <i class="fas fa-money-bill-wave"></i>
                    </div>
                    <div class="stat-info">
                        <h3>₹<%= (int)totalRevenue %></h3>
                        <p>Total Revenue</p>
                        <small class="text-success">+<%= Math.min(100, (int)(totalRevenue/1000)) %>% growth</small>
                    </div>
                </div>
            </div>

            <!-- Charts Grid -->
            <div class="charts-grid">
                <div class="chart-card">
                    <div class="chart-header">
                        <h3 class="chart-title">
                            <i class="fas fa-hospital"></i>
                            Hospital Status
                        </h3>
                    </div>
                    <canvas id="hospitalStatusChart"></canvas>
                </div>

                <div class="chart-card">
                    <div class="chart-header">
                        <h3 class="chart-title">
                            <i class="fas fa-user-md"></i>
                            Doctor Specializations
                        </h3>
                    </div>
                    <canvas id="specializationChart"></canvas>
                </div>

                <div class="chart-card">
                    <div class="chart-header">
                        <h3 class="chart-title">
                            <i class="fas fa-calendar-check"></i>
                            Appointment Status
                        </h3>
                    </div>
                    <canvas id="appointmentChart"></canvas>
                </div>

                <div class="chart-card">
                    <div class="chart-header">
                        <h3 class="chart-title">
                            <i class="fas fa-building"></i>
                            Hospital Types
                        </h3>
                    </div>
                    <canvas id="hospitalTypeChart"></canvas>
                </div>
            </div>

            <!-- Monthly Trend -->
            <div class="chart-card">
                <div class="chart-header">
                    <h3 class="chart-title">
                        <i class="fas fa-chart-line"></i>
                        Monthly Appointment Trend
                    </h3>
                </div>
                <canvas id="trendChart"></canvas>
            </div>

            <!-- Latest Hospitals Table -->
            <div class="table-card">
                <div class="d-flex justify-content-between align-items-center mb-3">
                    <h3 class="chart-title mb-0">
                        <i class="fas fa-hospital-alt"></i>
                        Recently Registered Hospitals
                    </h3>
                    <a href="caresuite_hospitals.jsp" class="btn-CareSuite btn-sm">
                        <i class="fas fa-eye me-1"></i> View All
                    </a>
                </div>
                <div class="table-responsive">
                    <table class="data-table">
                        <thead>
                            <tr>
                                <th>ID</th>
                                <th>Hospital Name</th>
                                <th>Location</th>
                                <th>Type</th>
                                <th>Admin Email</th>
                                <th>Status</th>
                                <th>Registered</th>
                                <th>Actions</th>
                            </tr>
                        </thead>
                        <tbody>
                        <%
                        try {
                            conn = DBConnection.getConnection();
                            PreparedStatement ps = conn.prepareStatement(
                                "SELECT h.id, h.name, h.location, h.organisation_type, h.verification_status, " +
                                "u.email as admin_email, h.updated_at " +
                                "FROM hospitals h " +
                                "LEFT JOIN users u ON h.admin_id = u.id " +
                                "ORDER BY h.updated_at DESC LIMIT 10"
                            );
                            rs = ps.executeQuery();
                            
                            SimpleDateFormat sdf = new SimpleDateFormat("dd MMM yyyy");
                            
                            while(rs.next()) {
                                String status = rs.getString("verification_status");
                                String statusClass = "badge-pending";
                                
                                if("VERIFIED".equals(status)) {
                                    statusClass = "badge-verified";
                                } else if("REJECTED".equals(status)) {
                                    statusClass = "badge-rejected";
                                }
                        %>
                            <tr>
                                <td><strong>#<%=rs.getInt("id")%></strong></td>
                                <td><%=rs.getString("name")%></td>
                                <td><%=rs.getString("location")%></td>
                                <td><%=rs.getString("organisation_type") != null ? rs.getString("organisation_type") : "N/A"%></td>
                                <td><%=rs.getString("admin_email") != null ? rs.getString("admin_email") : "N/A"%></td>
                                <td><span class="status-badge <%=statusClass%>"><%=status%></span></td>
                                <td><%=sdf.format(rs.getTimestamp("updated_at"))%></td>
                                <td>
                                    <div class="action-buttons">
                                        <button class="btn-action btn-view" onclick="viewHospital(<%=rs.getInt("id")%>)" title="View">
                                            <i class="fas fa-eye"></i>
                                        </button>
                                        <button class="btn-action btn-edit" onclick="editHospital(<%=rs.getInt("id")%>)" title="Edit">
                                            <i class="fas fa-edit"></i>
                                        </button>
                                        <% if("PENDING".equals(status)) { %>
                                        <button class="btn-action btn-verify" onclick="verifyHospital(<%=rs.getInt("id")%>)" title="Verify">
                                            <i class="fas fa-check"></i>
                                        </button>
                                        <% } %>
                                    </div>
                                </td>
                            </tr>
                        <%
                            }
                            rs.close();
                            ps.close();
                            conn.close();
                        } catch(Exception e) {
                            out.println("<tr><td colspan='8'>Error loading hospitals</td></tr>");
                            e.printStackTrace();
                        }
                        %>
                        </tbody>
                    </table>
                </div>
            </div>
        </section>

        <!-- Reports Section -->
        <section id="reports" class="content-section">
            <div class="section-header">
                <h2><i class="fas fa-chart-bar"></i> Reports & Analytics</h2>
                <div class="text-muted">System-wide analytics and reports</div>
            </div>

            <div class="form-card">
                <h3 class="form-title"><i class="fas fa-chart-pie"></i> System Reports</h3>
                <div class="row">
                    <div class="col-md-6">
                        <div class="form-group">
                            <label class="form-label">Report Type</label>
                            <select class="form-select">
                                <option value="">Select Report Type</option>
                                <option value="hospital">Hospital Performance</option>
                                <option value="doctor">Doctor Performance</option>
                                <option value="financial">Financial Reports</option>
                                <option value="user">User Activity</option>
                            </select>
                        </div>
                    </div>
                    <div class="col-md-6">
                        <div class="form-group">
                            <label class="form-label">Date Range</label>
                            <select class="form-select">
                                <option value="">Select Date Range</option>
                                <option value="today">Today</option>
                                <option value="week">This Week</option>
                                <option value="month">This Month</option>
                                <option value="quarter">This Quarter</option>
                                <option value="year">This Year</option>
                                <option value="custom">Custom Range</option>
                            </select>
                        </div>
                    </div>
                </div>
                <button class="btn-CareSuite mt-3">
                    <i class="fas fa-download me-2"></i> Generate Report
                </button>
            </div>
        </section>

        <!-- System Settings Section -->
        <section id="systemSettings" class="content-section">
            <div class="section-header">
                <h2><i class="fas fa-cog"></i> System Settings</h2>
                <div class="text-muted">Configure system preferences</div>
            </div>

            <div class="form-card">
                <h3 class="form-title"><i class="fas fa-sliders-h"></i> General Settings</h3>
                <div class="form-group">
                    <label class="form-label">System Name</label>
                    <input type="text" class="form-control" value="CareSuite Hospital Management">
                </div>
                <div class="form-group">
                    <label class="form-label">System Email</label>
                    <input type="email" class="form-control" value="admin@caresuite.com">
                </div>
                <div class="form-group">
                    <label class="form-label">Maintenance Mode</label>
                    <div class="form-check form-switch">
                        <input class="form-check-input" type="checkbox" role="switch">
                        <label class="form-check-label">Enable Maintenance Mode</label>
                    </div>
                </div>
                <button class="btn-CareSuite">
                    <i class="fas fa-save me-2"></i> Save Settings
                </button>
            </div>
        </section>
    </main>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        // Navigation Functionality
        document.addEventListener('DOMContentLoaded', function() {
            const navLinks = document.querySelectorAll('.nav-link[data-section]');
            const contentSections = document.querySelectorAll('.content-section');
            const menuToggle = document.getElementById('menuToggle');
            const sidebar = document.getElementById('sidebar');
            const mainContent = document.getElementById('mainContent');

            // Mobile menu toggle
            menuToggle.addEventListener('click', function() {
                sidebar.classList.toggle('active');
            });

            // Navigation click handler
            function navigateToSection(sectionId) {
                navLinks.forEach(link => {
                    link.classList.remove('active');
                    if(link.getAttribute('data-section') === sectionId) {
                        link.classList.add('active');
                    }
                });

                contentSections.forEach(section => {
                    section.classList.remove('active');
                    if(section.id === sectionId) {
                        section.classList.add('active');
                    }
                });

                if(window.innerWidth <= 768) {
                    sidebar.classList.remove('active');
                }
            }

            // Attach click events to navigation links
            navLinks.forEach(link => {
                link.addEventListener('click', function(e) {
                    e.preventDefault();
                    const sectionId = this.getAttribute('data-section');
                    navigateToSection(sectionId);
                });
            });

            // Counter Animation
            function animateValue(element, start, end, duration) {
                let startTimestamp = null;
                const step = (timestamp) => {
                    if (!startTimestamp) startTimestamp = timestamp;
                    const progress = Math.min((timestamp - startTimestamp) / duration, 1);
                    const value = Math.floor(progress * (end - start) + start);
                    element.innerHTML = value.toLocaleString();
                    if (progress < 1) {
                        window.requestAnimationFrame(step);
                    }
                };
                window.requestAnimationFrame(step);
            }

            document.querySelectorAll('.stat-info h3').forEach(stat => {
                const value = parseInt(stat.textContent.replace(/[^0-9]/g, ''));
                animateValue(stat, 0, value, 2000);
            });

            // Initialize charts
            initializeCharts();
            
            // Close sidebar when clicking outside on mobile
            document.addEventListener('click', function(event) {
                if (window.innerWidth <= 768 && sidebar.classList.contains('active')) {
                    if (!sidebar.contains(event.target) && !menuToggle.contains(event.target)) {
                        sidebar.classList.remove('active');
                    }
                }
            });
        });

        // Chart.js Configuration
        function initializeCharts() {
            Chart.defaults.font.family = "'Segoe UI', Tahoma, Geneva, Verdana, sans-serif";
            
            // Hospital Status Chart
            <%
                String statusLabels = hospitalStatus.keySet().stream()
                    .map(k -> "\"" + k + "\"")
                    .collect(java.util.stream.Collectors.joining(","));
                String statusData = hospitalStatus.values().stream()
                    .map(String::valueOf)
                    .collect(java.util.stream.Collectors.joining(","));
            %>
            
            const ctx1 = document.getElementById('hospitalStatusChart').getContext('2d');
            new Chart(ctx1, {
                type: 'doughnut',
                data: {
                    labels: [<%=statusLabels%>],
                    datasets: [{
                        data: [<%=statusData%>],
                        backgroundColor: [
                            'rgba(46, 125, 50, 0.8)',  // Verified - Green
                            'rgba(255, 193, 7, 0.8)',   // Pending - Yellow
                            'rgba(244, 67, 54, 0.8)'    // Rejected - Red
                        ],
                        borderWidth: 2,
                        borderColor: '#fff'
                    }]
                },
                options: {
                    responsive: true,
                    plugins: {
                        legend: {
                            position: 'right'
                        }
                    }
                }
            });

            // Doctor Specialization Chart
            <%
                String specLabels = doctorSpecialization.keySet().stream()
                    .map(k -> "\"" + k + "\"")
                    .collect(java.util.stream.Collectors.joining(","));
                String specData = doctorSpecialization.values().stream()
                    .map(String::valueOf)
                    .collect(java.util.stream.Collectors.joining(","));
            %>
            
            const ctx2 = document.getElementById('specializationChart').getContext('2d');
            new Chart(ctx2, {
                type: 'bar',
                data: {
                    labels: [<%=specLabels%>],
                    datasets: [{
                        label: 'Doctors',
                        data: [<%=specData%>],
                        backgroundColor: 'rgba(46, 125, 50, 0.7)',
                        borderColor: 'rgba(46, 125, 50, 1)',
                        borderWidth: 1,
                        borderRadius: 5
                    }]
                },
                options: {
                    responsive: true,
                    scales: {
                        y: {
                            beginAtZero: true,
                            grid: {
                                display: false
                            }
                        },
                        x: {
                            grid: {
                                display: false
                            }
                        }
                    }
                }
            });

            // Appointment Status Chart
            <%
                String apptLabels = appointmentStatus.keySet().stream()
                    .map(k -> "\"" + k + "\"")
                    .collect(java.util.stream.Collectors.joining(","));
                String apptData = appointmentStatus.values().stream()
                    .map(String::valueOf)
                    .collect(java.util.stream.Collectors.joining(","));
            %>
            
            const ctx3 = document.getElementById('appointmentChart').getContext('2d');
            new Chart(ctx3, {
                type: 'pie',
                data: {
                    labels: [<%=apptLabels%>],
                    datasets: [{
                        data: [<%=apptData%>],
                        backgroundColor: [
                            'rgba(46, 125, 50, 0.8)',    // Completed
                            'rgba(41, 182, 246, 0.8)',   // Confirmed
                            'rgba(255, 152, 0, 0.8)',    // Pending
                            'rgba(244, 67, 54, 0.8)'     // Cancelled
                        ],
                        borderWidth: 2,
                        borderColor: '#fff'
                    }]
                },
                options: {
                    responsive: true,
                    plugins: {
                        legend: {
                            position: 'right'
                        }
                    }
                }
            });

            // Hospital Types Chart
            <%
                String typeLabels = hospitalTypes.keySet().stream()
                    .map(k -> "\"" + k + "\"")
                    .collect(java.util.stream.Collectors.joining(","));
                String typeData = hospitalTypes.values().stream()
                    .map(String::valueOf)
                    .collect(java.util.stream.Collectors.joining(","));
            %>
            
            const ctx4 = document.getElementById('hospitalTypeChart').getContext('2d');
            new Chart(ctx4, {
                type: 'polarArea',
                data: {
                    labels: [<%=typeLabels%>],
                    datasets: [{
                        data: [<%=typeData%>],
                        backgroundColor: [
                            'rgba(46, 125, 50, 0.8)',
                            'rgba(237, 100, 166, 0.8)',
                            'rgba(255, 193, 7, 0.8)',
                            'rgba(76, 175, 80, 0.8)',
                            'rgba(156, 39, 176, 0.8)'
                        ],
                        borderWidth: 2,
                        borderColor: '#fff'
                    }]
                },
                options: {
                    responsive: true
                }
            });

            // Monthly Trend Chart
            <%
                String trendLabels = monthlyAppointments.keySet().stream()
                    .map(k -> "\"" + k.substring(5) + "\"")
                    .collect(java.util.stream.Collectors.joining(","));
                String trendData = monthlyAppointments.values().stream()
                    .map(String::valueOf)
                    .collect(java.util.stream.Collectors.joining(","));
            %>
            
            const ctx5 = document.getElementById('trendChart').getContext('2d');
            new Chart(ctx5, {
                type: 'line',
                data: {
                    labels: [<%=trendLabels%>],
                    datasets: [{
                        label: 'Appointments',
                        data: [<%=trendData%>],
                        fill: true,
                        backgroundColor: 'rgba(46, 125, 50, 0.1)',
                        borderColor: '#2e7d32',
                        borderWidth: 3,
                        tension: 0.4,
                        pointRadius: 5,
                        pointBackgroundColor: '#2e7d32',
                        pointBorderColor: '#fff',
                        pointBorderWidth: 2
                    }]
                },
                options: {
                    responsive: true,
                    scales: {
                        y: {
                            beginAtZero: true,
                            grid: {
                                color: 'rgba(0,0,0,0.05)'
                            }
                        },
                        x: {
                            grid: {
                                display: false
                            }
                        }
                    }
                }
            });
        }

        // Hospital Management Functions
        function viewHospital(id) {
            window.location.href = 'view_hospital.jsp?id=' + id;
        }

        function editHospital(id) {
            window.location.href = 'edit_hospital.jsp?id=' + id;
        }

        function verifyHospital(id) {
            if(confirm('Verify this hospital?')) {
                window.location.href = 'verify_hospital.jsp?id=' + id;
            }
        }

        // User Profile Dropdown
        document.getElementById('userProfile').addEventListener('click', function() {
            alert('Profile menu would open here');
        });

        // Notification Bell
        document.querySelector('.notification-bell').addEventListener('click', function() {
            alert('Notifications menu would open here');
        });
    </script>
</body>
</html>