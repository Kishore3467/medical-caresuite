<%@ page language="java" contentType="text/html; charset=UTF-8" %>
<%@ page import="java.sql.*, java.util.*, java.text.*" %>
<%@ page import="com.hospital.util.DBConnection" %>

<%
    String role = (String) session.getAttribute("role");
    if (role == null || !role.equalsIgnoreCase("admin")) {
        response.sendRedirect("login.jsp?error=unauthorized");
        return;
    }
    
    String username = (String) session.getAttribute("username");
    
    // Filter parameters
    String statusFilter = request.getParameter("status");
    String hospitalFilter = request.getParameter("hospital");
    String specializationFilter = request.getParameter("specialization");
    String licenseFilter = request.getParameter("license");
    String genderFilter = request.getParameter("gender");
%>

<!DOCTYPE html>
<html>
<head>
    <title>Doctors - CareSuite</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/fullcalendar@5.11.3/main.min.css">
    
    <style>
        :root {
            --primary-green: #2e7d32;
            --primary-green-light: #4caf50;
            --primary-green-dark: #1b5e20;
            --secondary-teal: #26a69a;
            --accent-blue: #29b6f6;
            --accent-orange: #ff9800;
            --danger-red: #f44336;
            --warning-yellow: #ffc107;
            
            --light-gray: #f8f9fa;
            --medium-gray: #e9ecef;
            --dark-gray: #495057;
            --text-dark: #212529;
            --text-light: #6c757d;
            --white: #ffffff;
            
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
        }

        /* Header */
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

        /* Header User Profile */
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

        /* Sidebar */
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

        /* Sidebar Profile Section */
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

        /* Main Content */
        .main-content {
            margin-left: 280px;
            margin-top: 80px;
            padding: 2rem;
            min-height: calc(100vh - 80px);
            transition: var(--transition);
        }

        /* Dashboard Layout */
        .dashboard-container {
            display: grid;
            grid-template-columns: 1fr 400px;
            gap: 2rem;
            margin-bottom: 2rem;
        }

        @media (max-width: 1200px) {
            .dashboard-container {
                grid-template-columns: 1fr;
            }
        }

        /* Stats Cards */
        .stats-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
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
            gap: 1.2rem;
            transition: var(--transition);
        }

        .stat-card:hover {
            transform: translateY(-5px);
            box-shadow: var(--shadow-medium);
        }

        .stat-icon {
            width: 50px;
            height: 50px;
            border-radius: 10px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1.5rem;
        }

        .stat-icon.total {
            background: rgba(46, 125, 50, 0.1);
            color: var(--primary-green);
        }

        .stat-icon.active {
            background: rgba(38, 166, 154, 0.1);
            color: var(--secondary-teal);
        }

        .stat-icon.pending {
            background: rgba(255, 193, 7, 0.1);
            color: var(--warning-yellow);
        }

        .stat-icon.suspended {
            background: rgba(244, 67, 54, 0.1);
            color: var(--danger-red);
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

        /* Specializations Chart */
        .specializations-container {
            background: var(--white);
            border-radius: var(--card-radius);
            padding: 1.5rem;
            box-shadow: var(--shadow-light);
            height: 100%;
        }

        .specializations-header {
            margin-bottom: 1.5rem;
        }

        .specializations-header h4 {
            color: var(--primary-green);
            margin: 0;
            font-weight: 700;
            display: flex;
            align-items: center;
            gap: 0.5rem;
        }

        .specialization-item {
            display: flex;
            align-items: center;
            justify-content: space-between;
            padding: 1rem 0;
            border-bottom: 1px solid var(--medium-gray);
        }

        .specialization-item:last-child {
            border-bottom: none;
        }

        .specialization-name {
            display: flex;
            align-items: center;
            gap: 0.8rem;
        }

        .specialization-icon {
            width: 35px;
            height: 35px;
            border-radius: 8px;
            background: rgba(46, 125, 50, 0.1);
            display: flex;
            align-items: center;
            justify-content: center;
            color: var(--primary-green);
        }

        .specialization-info h6 {
            margin: 0;
            font-size: 0.95rem;
        }

        .doctor-count {
            background: var(--primary-green);
            color: white;
            padding: 0.3rem 0.8rem;
            border-radius: 20px;
            font-size: 0.9rem;
            font-weight: 600;
        }

        /* Filter Section */
        .filter-section {
            background: var(--white);
            border-radius: var(--card-radius);
            padding: 1.5rem;
            box-shadow: var(--shadow-light);
            margin-bottom: 2rem;
        }

        .filter-row {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 1rem;
            align-items: end;
        }

        .form-group {
            margin-bottom: 0;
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

        /* Doctors List */
        .doctors-list {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(300px, 1fr));
            gap: 1.5rem;
            margin-bottom: 2rem;
        }

        .doctor-card {
            background: var(--white);
            border-radius: var(--card-radius);
            padding: 1.5rem;
            box-shadow: var(--shadow-light);
            border-left: 4px solid var(--primary-green);
            transition: var(--transition);
            position: relative;
        }

        .doctor-card:hover {
            transform: translateY(-5px);
            box-shadow: var(--shadow-medium);
        }

        .doctor-card.pending {
            border-left-color: var(--warning-yellow);
        }

        .doctor-card.approved {
            border-left-color: var(--secondary-teal);
        }

        .doctor-card.suspended {
            border-left-color: var(--danger-red);
        }

        .doctor-header {
            display: flex;
            justify-content: space-between;
            align-items: flex-start;
            margin-bottom: 1rem;
        }

        .doctor-id {
            font-size: 0.8rem;
            color: var(--text-light);
            font-weight: 600;
        }

        .status-badge {
            padding: 0.3rem 0.8rem;
            border-radius: 20px;
            font-size: 0.8rem;
            font-weight: 600;
            display: inline-block;
        }

        .badge-pending {
            background: rgba(255, 193, 7, 0.15);
            color: #b38700;
        }

        .badge-approved {
            background: rgba(46, 125, 50, 0.15);
            color: var(--primary-green);
        }

        .badge-suspended {
            background: rgba(244, 67, 54, 0.15);
            color: var(--danger-red);
        }

        .badge-license {
            background: rgba(41, 182, 246, 0.15);
            color: var(--accent-blue);
        }

        .doctor-details {
            margin-bottom: 1rem;
        }

        .doctor-name {
            font-size: 1.2rem;
            font-weight: 700;
            color: var(--primary-green);
            margin-bottom: 0.5rem;
        }

        .doctor-specialization {
            color: var(--accent-blue);
            font-weight: 600;
            margin-bottom: 0.8rem;
            display: flex;
            align-items: center;
            gap: 0.5rem;
        }

        .doctor-info {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 0.5rem;
            margin-bottom: 1rem;
        }

        .info-item {
            display: flex;
            align-items: center;
            gap: 0.5rem;
            font-size: 0.9rem;
        }

        .info-item i {
            color: var(--text-light);
            width: 16px;
        }

        .doctor-qualifications {
            margin: 1rem 0;
            padding: 0.8rem;
            background: rgba(46, 125, 50, 0.05);
            border-radius: 8px;
        }

        .qualification-item {
            font-size: 0.9rem;
            margin-bottom: 0.3rem;
            display: flex;
            align-items: center;
            gap: 0.5rem;
        }

        .qualification-item i {
            color: var(--primary-green);
        }

        .doctor-actions {
            display: flex;
            gap: 0.5rem;
            margin-top: 1rem;
        }

        .btn-action {
            padding: 0.4rem 0.8rem;
            border-radius: var(--btn-radius);
            border: none;
            font-size: 0.85rem;
            font-weight: 600;
            cursor: pointer;
            transition: var(--transition);
            display: flex;
            align-items: center;
            gap: 0.3rem;
            flex: 1;
            justify-content: center;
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
            transform: translateY(-2px);
        }

        /* Online Status */
        .online-status {
            position: absolute;
            top: 1.5rem;
            right: 1.5rem;
        }

        .online-badge {
            width: 12px;
            height: 12px;
            border-radius: 50%;
            display: inline-block;
        }

        .online-badge.online {
            background-color: var(--primary-green);
            box-shadow: 0 0 8px rgba(46, 125, 50, 0.5);
        }

        .online-badge.offline {
            background-color: var(--text-light);
        }

        /* Main Button */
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

        /* Responsive */
        @media (max-width: 768px) {
            .sidebar {
                transform: translateX(-100%);
                width: 280px;
            }
            .main-content {
                margin-left: 0;
                padding: 1rem;
            }
            .header-content {
                padding: 1rem;
            }
            .dashboard-container {
                grid-template-columns: 1fr;
            }
            .doctors-list {
                grid-template-columns: 1fr;
            }
            .menu-toggle {
                display: block !important;
            }
        }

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
    </style>
</head>
<body>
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
                    <h1>Doctors Management - CareSuite</h1>
                    <p>Manage All Registered Doctors</p>
                </div>
            </div>
            
            <div class="user-controls">
                <div class="header-user-profile" id="userProfile">
                    <div class="header-avatar">
                        <%= username != null ? username.substring(0, 1).toUpperCase() : "A" %>
                    </div>
                    <div>
                        <div style="font-weight: 600;"><%= username != null ? username : "Admin" %></div>
                        <div style="font-size: 0.85rem; opacity: 0.9;">System Administrator</div>
                    </div>
                </div>
            </div>
        </div>
    </header>

    <!-- Sidebar -->
    <nav class="sidebar" id="sidebar">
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
        
        <ul class="nav-menu">
            <li class="nav-item">
                <a class="nav-link" href="caresuite_admin.jsp">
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
                <a class="nav-link active" href="caresuite_doctors.jsp">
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
                <a class="nav-link" href="caresuite_appointments.jsp">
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
        <!-- Header -->
        <div class="d-flex justify-content-between align-items-center mb-4">
            <div>
                <h2 class="mb-1" style="color: var(--primary-green);">
                    <i class="fas fa-user-md me-2"></i>Doctors Management
                </h2>
                <p class="text-muted mb-0">Manage and verify all registered doctors</p>
            </div>
            <div class="d-flex gap-2">
                <button class="btn-CareSuite" onclick="exportDoctors()">
                    <i class="fas fa-download me-2"></i>Export Report
                </button>
                <button class="btn-CareSuite" onclick="refreshData()">
                    <i class="fas fa-sync-alt me-2"></i>Refresh
                </button>
            </div>
        </div>

        <%
            // Get doctor statistics
            Connection conn = null;
            PreparedStatement ps = null;
            ResultSet rs = null;
            
            int totalDoctors = 0;
            int approvedDoctors = 0;
            int pendingDoctors = 0;
            int suspendedDoctors = 0;
            int licenseVerified = 0;
            int availableOnline = 0;
            
            try {
                conn = DBConnection.getConnection();
                
                // Total doctors
                ps = conn.prepareStatement("SELECT COUNT(*) as total FROM doctors");
                rs = ps.executeQuery();
                if(rs.next()) totalDoctors = rs.getInt("total");
                rs.close();
                ps.close();
                
                // Approved doctors
                ps = conn.prepareStatement("SELECT COUNT(*) as count FROM doctors WHERE profile_status = 'approved'");
                rs = ps.executeQuery();
                if(rs.next()) approvedDoctors = rs.getInt("count");
                rs.close();
                ps.close();
                
                // Pending doctors
                ps = conn.prepareStatement("SELECT COUNT(*) as count FROM doctors WHERE profile_status = 'pending'");
                rs = ps.executeQuery();
                if(rs.next()) pendingDoctors = rs.getInt("count");
                rs.close();
                ps.close();
                
                // Suspended doctors
                ps = conn.prepareStatement("SELECT COUNT(*) as count FROM doctors WHERE profile_status = 'suspended'");
                rs = ps.executeQuery();
                if(rs.next()) suspendedDoctors = rs.getInt("count");
                rs.close();
                ps.close();
                
                // License verified
                ps = conn.prepareStatement("SELECT COUNT(*) as count FROM doctors WHERE license_verified = 1");
                rs = ps.executeQuery();
                if(rs.next()) licenseVerified = rs.getInt("count");
                rs.close();
                ps.close();
                
                // Available online
                ps = conn.prepareStatement("SELECT COUNT(*) as count FROM doctors WHERE available_online = 1");
                rs = ps.executeQuery();
                if(rs.next()) availableOnline = rs.getInt("count");
                rs.close();
                ps.close();
                
            } catch(Exception e) {
                e.printStackTrace();
            } finally {
                try { if(rs != null) rs.close(); } catch(Exception e) {}
                try { if(ps != null) ps.close(); } catch(Exception e) {}
                try { if(conn != null) conn.close(); } catch(Exception e) {}
            }
        %>

        <!-- Dashboard with Specializations -->
        <div class="dashboard-container">
            <!-- Left Column: Stats -->
            <div>
                <!-- Stats Cards -->
                <div class="stats-grid mb-4">
                    <div class="stat-card">
                        <div class="stat-icon total">
                            <i class="fas fa-user-md"></i>
                        </div>
                        <div class="stat-info">
                            <h3><%= totalDoctors %></h3>
                            <p>Total Doctors</p>
                        </div>
                    </div>

                    <div class="stat-card">
                        <div class="stat-icon active">
                            <i class="fas fa-check-circle"></i>
                        </div>
                        <div class="stat-info">
                            <h3><%= approvedDoctors %></h3>
                            <p>Approved</p>
                        </div>
                    </div>

                    <div class="stat-card">
                        <div class="stat-icon pending">
                            <i class="fas fa-clock"></i>
                        </div>
                        <div class="stat-info">
                            <h3><%= pendingDoctors %></h3>
                            <p>Pending</p>
                        </div>
                    </div>

                    <div class="stat-card">
                        <div class="stat-icon suspended">
                            <i class="fas fa-user-slash"></i>
                        </div>
                        <div class="stat-info">
                            <h3><%= suspendedDoctors %></h3>
                            <p>Suspended</p>
                        </div>
                    </div>
                </div>

                <!-- Additional Stats -->
                <div class="stats-grid mb-4">
                    <div class="stat-card">
                        <div class="stat-icon" style="background: rgba(41, 182, 246, 0.1); color: var(--accent-blue);">
                            <i class="fas fa-id-card"></i>
                        </div>
                        <div class="stat-info">
                            <h3><%= licenseVerified %></h3>
                            <p>License Verified</p>
                        </div>
                    </div>

                    <div class="stat-card">
                        <div class="stat-icon" style="background: rgba(156, 39, 176, 0.1); color: #9c27b0;">
                            <i class="fas fa-video"></i>
                        </div>
                        <div class="stat-info">
                            <h3><%= availableOnline %></h3>
                            <p>Online Available</p>
                        </div>
                    </div>
                </div>

                <!-- Filter Section -->
                <div class="filter-section">
                    <form method="GET" action="doctors.jsp" class="filter-row">
                        <div class="form-group">
                            <label class="form-label">Profile Status</label>
                            <select class="form-select" name="status">
                                <option value="">All Status</option>
                                <option value="approved" <%= "approved".equals(statusFilter) ? "selected" : "" %>>Approved</option>
                                <option value="pending" <%= "pending".equals(statusFilter) ? "selected" : "" %>>Pending</option>
                                <option value="suspended" <%= "suspended".equals(statusFilter) ? "selected" : "" %>>Suspended</option>
                            </select>
                        </div>
                        
                        <div class="form-group">
                            <label class="form-label">Specialization</label>
                            <select class="form-select" name="specialization">
                                <option value="">All Specializations</option>
                                <%
                                    try {
                                        conn = DBConnection.getConnection();
                                        ps = conn.prepareStatement(
                                            "SELECT DISTINCT specialization FROM doctors WHERE specialization IS NOT NULL AND specialization != '' ORDER BY specialization"
                                        );
                                        rs = ps.executeQuery();
                                        while(rs.next()) {
                                %>
                                <option value="<%= rs.getString("specialization") %>" 
                                        <%= rs.getString("specialization").equals(specializationFilter) ? "selected" : "" %>>
                                    <%= rs.getString("specialization") %>
                                </option>
                                <%
                                        }
                                    } catch(Exception e) {
                                        e.printStackTrace();
                                    } finally {
                                        try { if(rs != null) rs.close(); } catch(Exception e) {}
                                        try { if(ps != null) ps.close(); } catch(Exception e) {}
                                        try { if(conn != null) conn.close(); } catch(Exception e) {}
                                    }
                                %>
                            </select>
                        </div>
                        
                        <div class="form-group">
                            <label class="form-label">Hospital</label>
                            <select class="form-select" name="hospital">
                                <option value="">All Hospitals</option>
                                <%
                                    try {
                                        conn = DBConnection.getConnection();
                                        ps = conn.prepareStatement("SELECT id, name FROM hospitals WHERE verification_status = 'VERIFIED' ORDER BY name");
                                        rs = ps.executeQuery();
                                        while(rs.next()) {
                                %>
                                <option value="<%= rs.getInt("id") %>" 
                                        <%= String.valueOf(rs.getInt("id")).equals(hospitalFilter) ? "selected" : "" %>>
                                    <%= rs.getString("name") %>
                                </option>
                                <%
                                        }
                                    } catch(Exception e) {
                                        e.printStackTrace();
                                    } finally {
                                        try { if(rs != null) rs.close(); } catch(Exception e) {}
                                        try { if(ps != null) ps.close(); } catch(Exception e) {}
                                        try { if(conn != null) conn.close(); } catch(Exception e) {}
                                    }
                                %>
                            </select>
                        </div>
                        
                        <div class="form-group">
                            <label class="form-label">License Status</label>
                            <select class="form-select" name="license">
                                <option value="">All</option>
                                <option value="verified" <%= "verified".equals(licenseFilter) ? "selected" : "" %>>Verified</option>
                                <option value="pending" <%= "pending".equals(licenseFilter) ? "selected" : "" %>>Pending</option>
                            </select>
                        </div>
                        
                        <div class="form-group">
                            <label class="form-label">Gender</label>
                            <select class="form-select" name="gender">
                                <option value="">All</option>
                                <option value="Male" <%= "Male".equals(genderFilter) ? "selected" : "" %>>Male</option>
                                <option value="Female" <%= "Female".equals(genderFilter) ? "selected" : "" %>>Female</option>
                                <option value="Other" <%= "Other".equals(genderFilter) ? "selected" : "" %>>Other</option>
                            </select>
                        </div>
                        
                        <div class="form-group">
                            <button type="submit" class="btn-CareSuite w-100">
                                <i class="fas fa-search me-2"></i>Filter Doctors
                            </button>
                        </div>
                    </form>
                </div>
            </div>

            <!-- Right Column: Specializations -->
            <div class="specializations-container">
                <div class="specializations-header">
                    <h4><i class="fas fa-stethoscope"></i> Top Specializations</h4>
                </div>
                <div id="specializationsList">
                    <%
                        List<Map<String, String>> specializations = new ArrayList<>();
                        try {
                            conn = DBConnection.getConnection();
                            ps = conn.prepareStatement(
                                "SELECT specialization, COUNT(*) as doctor_count " +
                                "FROM doctors " +
                                "WHERE specialization IS NOT NULL AND specialization != '' " +
                                "GROUP BY specialization " +
                                "ORDER BY doctor_count DESC " +
                                "LIMIT 10"
                            );
                            rs = ps.executeQuery();
                            
                            int counter = 1;
                            while(rs.next()) {
                                Map<String, String> spec = new HashMap<>();
                                spec.put("name", rs.getString("specialization"));
                                spec.put("count", rs.getString("doctor_count"));
                                specializations.add(spec);
                    %>
                    <div class="specialization-item">
                        <div class="specialization-name">
                            <div class="specialization-icon">
                                <i class="fas fa-<%= 
                                    counter == 1 ? "star" : 
                                    counter == 2 ? "heartbeat" : 
                                    counter == 3 ? "brain" : 
                                    "user-md" 
                                %>"></i>
                            </div>
                            <div class="specialization-info">
                                <h6><%= rs.getString("specialization") %></h6>
                                <small><%= rs.getString("doctor_count") %> doctors</small>
                            </div>
                        </div>
                        <span class="doctor-count"><%= rs.getString("doctor_count") %></span>
                    </div>
                    <%
                                counter++;
                            }
                        } catch(Exception e) {
                            out.println("<div class='text-center text-muted py-3'>Error loading specializations</div>");
                        } finally {
                            try { if(rs != null) rs.close(); } catch(Exception e) {}
                            try { if(ps != null) ps.close(); } catch(Exception e) {}
                            try { if(conn != null) conn.close(); } catch(Exception e) {}
                        }
                        
                        if (specializations.isEmpty()) {
                    %>
                    <div class="empty-state">
                        <i class="fas fa-stethoscope"></i>
                        <p>No specialization data available</p>
                    </div>
                    <%
                        }
                    %>
                </div>
            </div>
        </div>

        <!-- Doctors List -->
        <div class="table-card">
            <div class="d-flex justify-content-between align-items-center mb-3">
                <h3 class="mb-0" style="color: var(--primary-green);">
                    <i class="fas fa-list me-2"></i>Registered Doctors
                </h3>
                <small class="text-muted">
                    <%= statusFilter != null ? statusFilter : "All" %> doctors
                    <% if(specializationFilter != null) { %> | <%= specializationFilter %> <% } %>
                </small>
            </div>
            
            <div class="doctors-list">
            <%
                List<Map<String, String>> doctors = new ArrayList<>();
                
                try {
                    conn = DBConnection.getConnection();
                    
                    // Build query
                    StringBuilder query = new StringBuilder(
                        "SELECT d.*, h.name as hospital_name, u.email as user_email, u.status as user_status " +
                        "FROM doctors d " +
                        "LEFT JOIN hospitals h ON d.hospital_id = h.id " +
                        "LEFT JOIN users u ON d.user_id = u.id " +
                        "WHERE 1=1"
                    );
                    
                    List<String> params = new ArrayList<>();
                    
                    if (statusFilter != null && !statusFilter.isEmpty()) {
                        query.append(" AND d.profile_status = ?");
                        params.add(statusFilter);
                    }
                    
                    if (hospitalFilter != null && !hospitalFilter.isEmpty()) {
                        query.append(" AND d.hospital_id = ?");
                        params.add(hospitalFilter);
                    }
                    
                    if (specializationFilter != null && !specializationFilter.isEmpty()) {
                        query.append(" AND d.specialization = ?");
                        params.add(specializationFilter);
                    }
                    
                    if (licenseFilter != null && !licenseFilter.isEmpty()) {
                        if ("verified".equals(licenseFilter)) {
                            query.append(" AND d.license_verified = 1");
                        } else if ("pending".equals(licenseFilter)) {
                            query.append(" AND (d.license_verified = 0 OR d.license_verified IS NULL)");
                        }
                    }
                    
                    if (genderFilter != null && !genderFilter.isEmpty()) {
                        query.append(" AND d.gender = ?");
                        params.add(genderFilter);
                    }
                    
                    query.append(" ORDER BY d.updated_at DESC LIMIT 30");
                    
                    ps = conn.prepareStatement(query.toString());
                    for (int i = 0; i < params.size(); i++) {
                        ps.setString(i + 1, params.get(i));
                    }
                    
                    rs = ps.executeQuery();
                    
                    while (rs.next()) {
                        Map<String, String> doctor = new HashMap<>();
                        doctor.put("id", rs.getString("id"));
                        doctor.put("name", rs.getString("name"));
                        doctor.put("email", rs.getString("email"));
                        doctor.put("specialization", rs.getString("specialization"));
                        doctor.put("gender", rs.getString("gender"));
                        doctor.put("contact", rs.getString("contact"));
                        doctor.put("hospital_name", rs.getString("hospital_name"));
                        doctor.put("license_number", rs.getString("license_number"));
                        doctor.put("license_authority", rs.getString("license_authority"));
                        doctor.put("license_verified", rs.getString("license_verified"));
                        doctor.put("qualification", rs.getString("qualification"));
                        doctor.put("experience_years", rs.getString("experience_years"));
                        doctor.put("consultation_fee", rs.getString("consultation_fee"));
                        doctor.put("available_online", rs.getString("available_online"));
                        doctor.put("profile_status", rs.getString("profile_status"));
                        doctor.put("user_email", rs.getString("user_email"));
                        doctor.put("user_status", rs.getString("user_status"));
                        
                        doctors.add(doctor);
                        
                        String status = rs.getString("profile_status");
                        String statusClass = "";
                        String badgeClass = "";
                        
                        switch(status) {
                            case "pending": 
                                statusClass = "pending";
                                badgeClass = "badge-pending";
                                break;
                            case "approved": 
                                statusClass = "approved";
                                badgeClass = "badge-approved";
                                break;
                            case "suspended": 
                                statusClass = "suspended";
                                badgeClass = "badge-suspended";
                                break;
                        }
                        
                        String licenseStatusClass = "1".equals(rs.getString("license_verified")) ? "badge-license" : "badge-pending";
            %>
                <div class="doctor-card <%= statusClass %>">
                    <div class="online-status">
                        <span class="online-badge <%= "1".equals(rs.getString("available_online")) ? "online" : "offline" %>"
                              title="<%= "1".equals(rs.getString("available_online")) ? "Available Online" : "Offline" %>">
                        </span>
                    </div>
                    
                    <div class="doctor-header">
                        <div>
                            <div class="doctor-id">Doctor ID: #<%= rs.getString("id") %></div>
                            <span class="status-badge <%= badgeClass %>">
                                <%= status.toUpperCase() %>
                            </span>
                            <span class="status-badge <%= licenseStatusClass %> ms-1">
                                <%= "1".equals(rs.getString("license_verified")) ? "License Verified" : "License Pending" %>
                            </span>
                        </div>
                    </div>
                    
                    <div class="doctor-details">
                        <div class="doctor-name">
                            <%= rs.getString("name") %>
                        </div>
                        
                        <div class="doctor-specialization">
                            <i class="fas fa-stethoscope"></i>
                            <%= rs.getString("specialization") != null ? rs.getString("specialization") : "General Practitioner" %>
                        </div>
                        
                        <div class="doctor-info">
                            <div class="info-item">
                                <i class="fas fa-<%= "Male".equals(rs.getString("gender")) ? "male" : 
                                                   "Female".equals(rs.getString("gender")) ? "female" : 
                                                   "genderless" %>"></i>
                                <span><%= rs.getString("gender") != null ? rs.getString("gender") : "N/A" %></span>
                            </div>
                            <div class="info-item">
                                <i class="fas fa-briefcase"></i>
                                <span><%= rs.getString("experience_years") %> yrs exp</span>
                            </div>
                            <div class="info-item">
                                <i class="fas fa-phone"></i>
                                <span><%= rs.getString("contact") != null ? rs.getString("contact") : "N/A" %></span>
                            </div>
                            <div class="info-item">
                                <i class="fas fa-rupee-sign"></i>
                                <span>₹<%= rs.getString("consultation_fee") %></span>
                            </div>
                        </div>
                        
                        <div class="info-item">
                            <i class="fas fa-hospital"></i>
                            <span><%= rs.getString("hospital_name") != null ? rs.getString("hospital_name") : "No Hospital Assigned" %></span>
                        </div>
                        
                        <div class="info-item">
                            <i class="fas fa-envelope"></i>
                            <span><%= rs.getString("email") %></span>
                        </div>
                        
                        <% if(rs.getString("license_number") != null && !rs.getString("license_number").equals("PENDING")) { %>
                        <div class="info-item">
                            <i class="fas fa-id-card"></i>
                            <span>License: <%= rs.getString("license_number") %></span>
                        </div>
                        <% } %>
                        
                        <% if(rs.getString("qualification") != null && !rs.getString("qualification").equals("Not Provided")) { %>
                        <div class="doctor-qualifications">
                            <div class="qualification-item">
                                <i class="fas fa-graduation-cap"></i>
                                <%= rs.getString("qualification") %>
                            </div>
                        </div>
                        <% } %>
                    </div>
                    
                    <div class="doctor-actions">
                        <button class="btn-action btn-view" onclick="viewDoctor(<%= rs.getInt("id") %>)">
                            <i class="fas fa-eye"></i> View
                        </button>
                        <button class="btn-action btn-edit" onclick="editDoctor(<%= rs.getInt("id") %>)">
                            <i class="fas fa-edit"></i> Edit
                        </button>
                        <% if("pending".equals(status)) { %>
                        <button class="btn-action btn-verify" onclick="verifyDoctor(<%= rs.getInt("id") %>)">
                            <i class="fas fa-check"></i> Verify
                        </button>
                        <% } %>
                    </div>
                </div>
            <%
                    }
                } catch(Exception e) {
                    out.println("<div class='col-12 text-center text-danger py-5'>Error loading doctors: " + e.getMessage() + "</div>");
                    e.printStackTrace();
                } finally {
                    try { if(rs != null) rs.close(); } catch(Exception e) {}
                    try { if(ps != null) ps.close(); } catch(Exception e) {}
                    try { if(conn != null) conn.close(); } catch(Exception e) {}
                }
                
                if (doctors.isEmpty()) {
            %>
                <div class="col-12 empty-state">
                    <i class="fas fa-user-md fa-3x mb-3"></i><br>
                    <h5 class="text-muted">No doctors found</h5>
                    <p class="text-muted">Try changing your filter criteria</p>
                </div>
            <%
                }
            %>
            </div>
        </div>
    </main>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        // Mobile menu toggle
        document.getElementById('menuToggle').addEventListener('click', function() {
            document.getElementById('sidebar').classList.toggle('active');
        });

        // Doctor Management Functions
        function viewDoctor(id) {
            window.open('view_doctor.jsp?id=' + id, '_blank');
        }

        function editDoctor(id) {
            window.location.href = 'edit_doctor.jsp?id=' + id;
        }

        function verifyDoctor(id) {
            if(confirm('Are you sure you want to approve this doctor?')) {
                window.location.href = 'verify_doctor.jsp?id=' + id + '&status=approved';
            }
        }

        function exportDoctors() {
            // Get current filter parameters
            const status = '<%= statusFilter != null ? statusFilter : "" %>';
            const hospital = '<%= hospitalFilter != null ? hospitalFilter : "" %>';
            const specialization = '<%= specializationFilter != null ? specializationFilter : "" %>';
            const license = '<%= licenseFilter != null ? licenseFilter : "" %>';
            const gender = '<%= genderFilter != null ? genderFilter : "" %>';
            
            // Build export URL
            let exportUrl = 'export_doctors.jsp?export=true';
            if(status) exportUrl += '&status=' + status;
            if(hospital) exportUrl += '&hospital=' + hospital;
            if(specialization) exportUrl += '&specialization=' + specialization;
            if(license) exportUrl += '&license=' + license;
            if(gender) exportUrl += '&gender=' + gender;
            
            window.location.href = exportUrl;
        }

        function refreshData() {
            window.location.reload();
        }

        // Close sidebar when clicking outside on mobile
        document.addEventListener('click', function(event) {
            const sidebar = document.getElementById('sidebar');
            const menuToggle = document.getElementById('menuToggle');
            
            if (window.innerWidth <= 768 && sidebar.classList.contains('active')) {
                if (!sidebar.contains(event.target) && !menuToggle.contains(event.target)) {
                    sidebar.classList.remove('active');
                }
            }
        });
    </script>
</body>
</html>