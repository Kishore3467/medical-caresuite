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
    String dateFilter = request.getParameter("date");
    String priorityFilter = request.getParameter("priority");
    
    // Calendar parameters
    String year = request.getParameter("year");
    String month = request.getParameter("month");
    if (year == null || month == null) {
        Calendar cal = Calendar.getInstance();
        year = String.valueOf(cal.get(Calendar.YEAR));
        month = String.valueOf(cal.get(Calendar.MONTH) + 1);
    }
%>

<!DOCTYPE html>
<html>
<head>
    <title>Appointments - CareSuite</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/fullcalendar@5.11.3/main.min.css">
    <script src="https://cdn.jsdelivr.net/npm/fullcalendar@5.11.3/main.min.js"></script>
    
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

        .stat-icon.pending {
            background: rgba(255, 193, 7, 0.1);
            color: var(--warning-yellow);
        }

        .stat-icon.confirmed {
            background: rgba(41, 182, 246, 0.1);
            color: var(--accent-blue);
        }

        .stat-icon.completed {
            background: rgba(38, 166, 154, 0.1);
            color: var(--secondary-teal);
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

        /* Traffic Chart */
        .traffic-container {
            background: var(--white);
            border-radius: var(--card-radius);
            padding: 1.5rem;
            box-shadow: var(--shadow-light);
            height: 100%;
        }

        .traffic-header {
            margin-bottom: 1.5rem;
        }

        .traffic-header h4 {
            color: var(--primary-green);
            margin: 0;
            font-weight: 700;
            display: flex;
            align-items: center;
            gap: 0.5rem;
        }

        .traffic-item {
            display: flex;
            align-items: center;
            justify-content: space-between;
            padding: 1rem 0;
            border-bottom: 1px solid var(--medium-gray);
        }

        .traffic-item:last-child {
            border-bottom: none;
        }

        .hospital-name {
            display: flex;
            align-items: center;
            gap: 0.8rem;
        }

        .hospital-icon {
            width: 35px;
            height: 35px;
            border-radius: 8px;
            background: rgba(46, 125, 50, 0.1);
            display: flex;
            align-items: center;
            justify-content: center;
            color: var(--primary-green);
        }

        .hospital-info h6 {
            margin: 0;
            font-size: 0.95rem;
        }

        .hospital-info small {
            color: var(--text-light);
        }

        .appointment-count {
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

        /* Calendar Container */
        .calendar-container {
            background: var(--white);
            border-radius: var(--card-radius);
            padding: 1.5rem;
            box-shadow: var(--shadow-light);
            margin-bottom: 2rem;
        }

        .calendar-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 1.5rem;
        }

        .calendar-header h4 {
            color: var(--primary-green);
            margin: 0;
            font-weight: 700;
            display: flex;
            align-items: center;
            gap: 0.5rem;
        }

        #calendar {
            height: 600px;
        }

        /* Custom FullCalendar Styles */
        .fc {
            font-family: 'Segoe UI', 'Roboto', sans-serif !important;
        }

        .fc-toolbar-title {
            color: var(--primary-green) !important;
            font-weight: 700 !important;
        }

        .fc-button-primary {
            background-color: var(--primary-green) !important;
            border-color: var(--primary-green) !important;
        }

        .fc-button-primary:hover {
            background-color: var(--primary-green-dark) !important;
            border-color: var(--primary-green-dark) !important;
        }

        .fc-button-primary:disabled {
            background-color: var(--primary-green-light) !important;
            border-color: var(--primary-green-light) !important;
        }

        .fc-day-today {
            background-color: rgba(46, 125, 50, 0.05) !important;
        }

        /* Appointment Cards */
        .appointments-list {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(300px, 1fr));
            gap: 1rem;
            margin-bottom: 2rem;
        }

        .appointment-card {
            background: var(--white);
            border-radius: var(--card-radius);
            padding: 1.5rem;
            box-shadow: var(--shadow-light);
            border-left: 4px solid var(--primary-green);
            transition: var(--transition);
        }

        .appointment-card:hover {
            transform: translateY(-3px);
            box-shadow: var(--shadow-medium);
        }

        .appointment-card.pending {
            border-left-color: var(--warning-yellow);
        }

        .appointment-card.confirmed {
            border-left-color: var(--accent-blue);
        }

        .appointment-card.completed {
            border-left-color: var(--secondary-teal);
        }

        .appointment-header {
            display: flex;
            justify-content: space-between;
            align-items: flex-start;
            margin-bottom: 1rem;
        }

        .appointment-id {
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

        .badge-confirmed {
            background: rgba(41, 182, 246, 0.15);
            color: var(--accent-blue);
        }

        .badge-completed {
            background: rgba(38, 166, 154, 0.15);
            color: var(--secondary-teal);
        }

        .badge-high {
            background: rgba(244, 67, 54, 0.15);
            color: var(--danger-red);
        }

        .badge-medium {
            background: rgba(255, 152, 0, 0.15);
            color: var(--accent-orange);
        }

        .badge-low {
            background: rgba(46, 125, 50, 0.15);
            color: var(--primary-green);
        }

        .appointment-details h6 {
            margin: 0.5rem 0;
            color: var(--primary-green);
        }

        .appointment-details p {
            margin: 0.3rem 0;
            font-size: 0.9rem;
            color: var(--text-dark);
        }

        .appointment-details .text-muted {
            color: var(--text-light);
            font-size: 0.85rem;
        }

        .appointment-actions {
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
        }

        .btn-view {
            background: rgba(46, 125, 50, 0.1);
            color: var(--primary-green);
        }

        .btn-join {
            background: rgba(41, 182, 246, 0.1);
            color: var(--accent-blue);
        }

        .btn-action:hover {
            transform: translateY(-2px);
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
            .appointments-list {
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
                    <h1>Appointments - CareSuite</h1>
                    <p>Track and Manage All Appointments</p>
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
        
        <ul class="nav-menu">
        	<li class="nav-item">
                <a class="nav-link " href="caresuite_admin.jsp">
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
                <a class="nav-link active" href="caresuite_appointments.jsp">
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
                    <i class="fas fa-calendar-check me-2"></i>Appointment Management
                </h2>
                <p class="text-muted mb-0">Track all appointments across CareSuite hospitals</p>
            </div>
            <div class="d-flex gap-2">
                <button class="btn-CareSuite" onclick="exportAppointments()">
                    <i class="fas fa-download me-2"></i>Export Report
                </button>
                <button class="btn-CareSuite" onclick="refreshData()">
                    <i class="fas fa-sync-alt me-2"></i>Refresh
                </button>
            </div>
        </div>

        <%
            // Get appointment statistics
            Connection conn = null;
            PreparedStatement ps = null;
            ResultSet rs = null;
            
            int totalAppointments = 0;
            int pendingAppointments = 0;
            int confirmedAppointments = 0;
            int completedAppointments = 0;
            
            try {
                conn = DBConnection.getConnection();
                
                // Total appointments
                ps = conn.prepareStatement("SELECT COUNT(*) as total FROM appointments");
                rs = ps.executeQuery();
                if(rs.next()) totalAppointments = rs.getInt("total");
                rs.close();
                ps.close();
                
                // Pending appointments
                ps = conn.prepareStatement("SELECT COUNT(*) as count FROM appointments WHERE status = 'pending'");
                rs = ps.executeQuery();
                if(rs.next()) pendingAppointments = rs.getInt("count");
                rs.close();
                ps.close();
                
                // Confirmed appointments
                ps = conn.prepareStatement("SELECT COUNT(*) as count FROM appointments WHERE status = 'confirmed'");
                rs = ps.executeQuery();
                if(rs.next()) confirmedAppointments = rs.getInt("count");
                rs.close();
                ps.close();
                
                // Completed appointments
                ps = conn.prepareStatement("SELECT COUNT(*) as count FROM appointments WHERE status = 'completed'");
                rs = ps.executeQuery();
                if(rs.next()) completedAppointments = rs.getInt("count");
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

        <!-- Dashboard with Traffic -->
        <div class="dashboard-container">
            <!-- Left Column: Stats -->
            <div>
                <!-- Stats Cards -->
                <div class="stats-grid mb-4">
                    <div class="stat-card">
                        <div class="stat-icon total">
                            <i class="fas fa-calendar-alt"></i>
                        </div>
                        <div class="stat-info">
                            <h3><%= totalAppointments %></h3>
                            <p>Total Appointments</p>
                        </div>
                    </div>

                    <div class="stat-card">
                        <div class="stat-icon pending">
                            <i class="fas fa-clock"></i>
                        </div>
                        <div class="stat-info">
                            <h3><%= pendingAppointments %></h3>
                            <p>Pending</p>
                        </div>
                    </div>

                    <div class="stat-card">
                        <div class="stat-icon confirmed">
                            <i class="fas fa-check-circle"></i>
                        </div>
                        <div class="stat-info">
                            <h3><%= confirmedAppointments %></h3>
                            <p>Confirmed</p>
                        </div>
                    </div>

                    <div class="stat-card">
                        <div class="stat-icon completed">
                            <i class="fas fa-check-double"></i>
                        </div>
                        <div class="stat-info">
                            <h3><%= completedAppointments %></h3>
                            <p>Completed</p>
                        </div>
                    </div>
                </div>

                <!-- Filter Section -->
                <div class="filter-section">
                    <form method="GET" action="appointments.jsp" class="filter-row">
                        <div class="form-group">
                            <label class="form-label">Status</label>
                            <select class="form-select" name="status">
                                <option value="">All Status</option>
                                <option value="pending" <%= "pending".equals(statusFilter) ? "selected" : "" %>>Pending</option>
                                <option value="confirmed" <%= "confirmed".equals(statusFilter) ? "selected" : "" %>>Confirmed</option>
                                <option value="completed" <%= "completed".equals(statusFilter) ? "selected" : "" %>>Completed</option>
                            </select>
                        </div>
                        
                        <div class="form-group">
                            <label class="form-label">Priority</label>
                            <select class="form-select" name="priority">
                                <option value="">All Priorities</option>
                                <option value="high" <%= "high".equals(priorityFilter) ? "selected" : "" %>>High</option>
                                <option value="medium" <%= "medium".equals(priorityFilter) ? "selected" : "" %>>Medium</option>
                                <option value="low" <%= "low".equals(priorityFilter) ? "selected" : "" %>>Low</option>
                            </select>
                        </div>
                        
                        <div class="form-group">
                            <label class="form-label">Date</label>
                            <input type="date" class="form-control" name="date" 
                                   value="<%= dateFilter != null ? dateFilter : "" %>">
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
                            <button type="submit" class="btn-CareSuite w-100">
                                <i class="fas fa-search me-2"></i>Filter
                            </button>
                        </div>
                    </form>
                </div>
            </div>

            <!-- Right Column: Hospital Traffic -->
            <div class="traffic-container">
                <div class="traffic-header">
                    <h4><i class="fas fa-traffic-light"></i> Hospital Appointment Traffic</h4>
                </div>
                <div id="hospitalTraffic">
                    <%
                        List<Map<String, String>> hospitalTraffic = new ArrayList<>();
                        try {
                            conn = DBConnection.getConnection();
                            ps = conn.prepareStatement(
                                "SELECT h.id, h.name, COUNT(a.id) as appointment_count " +
                                "FROM hospitals h " +
                                "LEFT JOIN appointments a ON h.id = a.hospital_id " +
                                "WHERE h.verification_status = 'VERIFIED' " +
                                "GROUP BY h.id, h.name " +
                                "ORDER BY appointment_count DESC " +
                                "LIMIT 10"
                            );
                            rs = ps.executeQuery();
                            
                            while(rs.next()) {
                                Map<String, String> traffic = new HashMap<>();
                                traffic.put("id", rs.getString("id"));
                                traffic.put("name", rs.getString("name"));
                                traffic.put("count", rs.getString("appointment_count"));
                                hospitalTraffic.add(traffic);
                    %>
                    <div class="traffic-item">
                        <div class="hospital-name">
                            <div class="hospital-icon">
                                <i class="fas fa-hospital"></i>
                            </div>
                            <div class="hospital-info">
                                <h6><%= rs.getString("name") %></h6>
                                <small>Hospital ID: <%= rs.getString("id") %></small>
                            </div>
                        </div>
                        <span class="appointment-count"><%= rs.getString("appointment_count") %></span>
                    </div>
                    <%
                            }
                        } catch(Exception e) {
                            out.println("<div class='text-center text-muted py-3'>Error loading traffic data</div>");
                        } finally {
                            try { if(rs != null) rs.close(); } catch(Exception e) {}
                            try { if(ps != null) ps.close(); } catch(Exception e) {}
                            try { if(conn != null) conn.close(); } catch(Exception e) {}
                        }
                        
                        if (hospitalTraffic.isEmpty()) {
                    %>
                    <div class="text-center py-5">
                        <i class="fas fa-chart-bar fa-3x mb-3 text-muted"></i>
                        <p class="text-muted">No appointment traffic data available</p>
                    </div>
                    <%
                        }
                    %>
                </div>
            </div>
        </div>

        <!-- Calendar View -->
        <div class="calendar-container">
            <div class="calendar-header">
                <h4><i class="fas fa-calendar-alt"></i> Appointment Calendar</h4>
                <div class="d-flex gap-2">
                    <button class="btn btn-sm btn-outline-success" onclick="prevMonth()">
                        <i class="fas fa-chevron-left"></i> Previous
                    </button>
                    <button class="btn btn-sm btn-outline-success" onclick="nextMonth()">
                        Next <i class="fas fa-chevron-right"></i>
                    </button>
                    <button class="btn btn-sm btn-success" onclick="today()">
                        <i class="fas fa-calendar-day"></i> Today
                    </button>
                </div>
            </div>
            <div id="calendar"></div>
        </div>

        <!-- Appointments List -->
        <div class="table-card">
            <div class="d-flex justify-content-between align-items-center mb-3">
                <h3 class="mb-0" style="color: var(--primary-green);">
                    <i class="fas fa-list me-2"></i>Recent Appointments
                </h3>
                <small class="text-muted">Showing <%= statusFilter != null ? statusFilter : "all" %> appointments</small>
            </div>
            
            <div class="appointments-list">
            <%
                List<Map<String, String>> appointments = new ArrayList<>();
                SimpleDateFormat dateFormat = new SimpleDateFormat("dd MMM yyyy");
                SimpleDateFormat timeFormat = new SimpleDateFormat("hh:mm a");
                
                try {
                    conn = DBConnection.getConnection();
                    
                    // Build query
                    StringBuilder query = new StringBuilder(
                        "SELECT a.*, p.name as patient_name, d.name as doctor_name, " +
                        "h.name as hospital_name, d.specialization " +
                        "FROM appointments a " +
                        "LEFT JOIN patients p ON a.patient_id = p.id " +
                        "LEFT JOIN doctors d ON a.doctor_id = d.id " +
                        "LEFT JOIN hospitals h ON a.hospital_id = h.id " +
                        "WHERE 1=1"
                    );
                    
                    List<String> params = new ArrayList<>();
                    
                    if (statusFilter != null && !statusFilter.isEmpty()) {
                        query.append(" AND a.status = ?");
                        params.add(statusFilter);
                    }
                    
                    if (hospitalFilter != null && !hospitalFilter.isEmpty()) {
                        query.append(" AND a.hospital_id = ?");
                        params.add(hospitalFilter);
                    }
                    
                    if (dateFilter != null && !dateFilter.isEmpty()) {
                        query.append(" AND a.appointment_date = ?");
                        params.add(dateFilter);
                    }
                    
                    if (priorityFilter != null && !priorityFilter.isEmpty()) {
                        query.append(" AND a.priority = ?");
                        params.add(priorityFilter);
                    }
                    
                    query.append(" ORDER BY a.appointment_date DESC, a.appointment_time DESC LIMIT 20");
                    
                    ps = conn.prepareStatement(query.toString());
                    for (int i = 0; i < params.size(); i++) {
                        ps.setString(i + 1, params.get(i));
                    }
                    
                    rs = ps.executeQuery();
                    
                    while (rs.next()) {
                        Map<String, String> appointment = new HashMap<>();
                        appointment.put("id", rs.getString("id"));
                        appointment.put("patient_name", rs.getString("patient_name"));
                        appointment.put("doctor_name", rs.getString("doctor_name"));
                        appointment.put("hospital_name", rs.getString("hospital_name"));
                        appointment.put("appointment_date", rs.getString("appointment_date"));
                        appointment.put("appointment_time", rs.getString("appointment_time"));
                        appointment.put("status", rs.getString("status"));
                        appointment.put("priority", rs.getString("priority"));
                        appointment.put("reason", rs.getString("reason"));
                        appointment.put("specialization", rs.getString("specialization"));
                        appointment.put("patient_arrived", rs.getString("patient_arrived"));
                        
                        appointments.add(appointment);
                        
                        java.util.Date apptDate = rs.getDate("appointment_date");
                        Time apptTime = rs.getTime("appointment_time");
                        String dateStr = dateFormat.format(apptDate);
                        String timeStr = timeFormat.format(apptTime);
                        
                        String statusClass = "";
                        String priorityClass = "";
                        
                        switch(rs.getString("status")) {
                            case "pending": statusClass = "badge-pending"; break;
                            case "confirmed": statusClass = "badge-confirmed"; break;
                            case "completed": statusClass = "badge-completed"; break;
                        }
                        
                        switch(rs.getString("priority")) {
                            case "high": priorityClass = "badge-high"; break;
                            case "medium": priorityClass = "badge-medium"; break;
                            case "low": priorityClass = "badge-low"; break;
                        }
            %>
                <div class="appointment-card <%= rs.getString("status") %>">
                    <div class="appointment-header">
                        <div>
                            <div class="appointment-id">Appointment #<%= rs.getString("id") %></div>
                            <span class="status-badge <%= statusClass %>">
                                <%= rs.getString("status").toUpperCase() %>
                            </span>
                            <span class="status-badge <%= priorityClass %> ms-1">
                                <%= rs.getString("priority").toUpperCase() %>
                            </span>
                        </div>
                        <div>
                            <% if("1".equals(rs.getString("patient_arrived"))) { %>
                                <span class="badge bg-success"><i class="fas fa-check"></i> Arrived</span>
                            <% } %>
                        </div>
                    </div>
                    
                    <div class="appointment-details">
                        <h6><%= rs.getString("patient_name") != null ? rs.getString("patient_name") : "Patient" %></h6>
                        <p>
                            <i class="fas fa-user-md me-1"></i>
                            <%= rs.getString("doctor_name") != null ? rs.getString("doctor_name") : "Doctor" %>
                            <% if(rs.getString("specialization") != null) { %>
                                <span class="text-muted">(<%= rs.getString("specialization") %>)</span>
                            <% } %>
                        </p>
                        <p>
                            <i class="fas fa-hospital me-1"></i>
                            <%= rs.getString("hospital_name") != null ? rs.getString("hospital_name") : "Hospital" %>
                        </p>
                        <p class="text-muted">
                            <i class="fas fa-calendar me-1"></i>
                            <%= dateStr %> at <%= timeStr %>
                        </p>
                        <% if(rs.getString("reason") != null && !rs.getString("reason").equals("N/A")) { %>
                            <p class="text-muted small">
                                <i class="fas fa-sticky-note me-1"></i>
                                <%= rs.getString("reason") %>
                            </p>
                        <% } %>
                    </div>
                    
                    <div class="appointment-actions">
                        <button class="btn-action btn-view" onclick="viewAppointment(<%= rs.getInt("id") %>)">
                            <i class="fas fa-eye"></i> View
                        </button>
                        <% if(rs.getString("meeting_link") != null && rs.getString("status").equals("confirmed")) { %>
                            <button class="btn-action btn-join" onclick="joinMeeting('<%= rs.getString("meeting_link") %>')">
                                <i class="fas fa-video"></i> Join
                            </button>
                        <% } %>
                    </div>
                </div>
            <%
                    }
                } catch(Exception e) {
                    out.println("<div class='col-12 text-center text-danger py-5'>Error loading appointments: " + e.getMessage() + "</div>");
                    e.printStackTrace();
                } finally {
                    try { if(rs != null) rs.close(); } catch(Exception e) {}
                    try { if(ps != null) ps.close(); } catch(Exception e) {}
                    try { if(conn != null) conn.close(); } catch(Exception e) {}
                }
                
                if (appointments.isEmpty()) {
            %>
                <div class="col-12 text-center py-5">
                    <i class="fas fa-calendar-times fa-3x mb-3 text-muted"></i><br>
                    <h5 class="text-muted">No appointments found</h5>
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

        // Initialize FullCalendar
        document.addEventListener('DOMContentLoaded', function() {
            const calendarEl = document.getElementById('calendar');
            const calendar = new FullCalendar.Calendar(calendarEl, {
                initialView: 'dayGridMonth',
                headerToolbar: {
                    left: 'prev,next today',
                    center: 'title',
                    right: 'dayGridMonth,timeGridWeek,timeGridDay'
                },
                events: [
                    <%
                        try {
                            conn = DBConnection.getConnection();
                            ps = conn.prepareStatement(
                                "SELECT a.*, p.name as patient_name, h.name as hospital_name " +
                                "FROM appointments a " +
                                "LEFT JOIN patients p ON a.patient_id = p.id " +
                                "LEFT JOIN hospitals h ON a.hospital_id = h.id " +
                                "WHERE a.appointment_date BETWEEN DATE_SUB(NOW(), INTERVAL 1 MONTH) AND DATE_ADD(NOW(), INTERVAL 2 MONTH)"
                            );
                            rs = ps.executeQuery();
                            
                            boolean first = true;
                            while(rs.next()) {
                                String status = rs.getString("status");
                                String color = "";
                                switch(status) {
                                    case "pending": color = "#ffc107"; break;    // Yellow
                                    case "confirmed": color = "#29b6f6"; break;  // Blue
                                    case "completed": color = "#26a69a"; break;  // Teal
                                }
                                
                                if(!first) out.print(",");
                                first = false;
                    %>
                    {
                        id: <%= rs.getInt("id") %>,
                        title: '<%= rs.getString("patient_name") != null ? 
                                 rs.getString("patient_name").replace("'", "\\'") : 
                                 "Appointment" %>',
                        start: '<%= rs.getString("appointment_date") %>T<%= rs.getString("appointment_time") %>',
                        backgroundColor: '<%= color %>',
                        borderColor: '<%= color %>',
                        textColor: '#ffffff',
                        extendedProps: {
                            hospital: '<%= rs.getString("hospital_name") != null ? 
                                       rs.getString("hospital_name").replace("'", "\\'") : 
                                       "Unknown Hospital" %>',
                            status: '<%= status %>'
                        }
                    }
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
                ],
                eventClick: function(info) {
                    viewAppointment(info.event.id);
                },
                eventMouseEnter: function(info) {
                    info.el.style.cursor = 'pointer';
                },
                height: 600
            });
            
            calendar.render();
            
            // Store calendar instance globally for navigation
            window.calendar = calendar;
        });

        // Calendar Navigation
        function prevMonth() {
            window.calendar.prev();
        }

        function nextMonth() {
            window.calendar.next();
        }

        function today() {
            window.calendar.today();
        }

        // Appointment Functions
        function viewAppointment(id) {
            window.open('view_appointment.jsp?id=' + id, '_blank');
        }

        function joinMeeting(link) {
            if(link && link.trim() !== '') {
                window.open(link, '_blank');
            } else {
                alert('No meeting link available for this appointment');
            }
        }

        function exportAppointments() {
            // Get current filter parameters
            const status = '<%= statusFilter != null ? statusFilter : "" %>';
            const hospital = '<%= hospitalFilter != null ? hospitalFilter : "" %>';
            const date = '<%= dateFilter != null ? dateFilter : "" %>';
            const priority = '<%= priorityFilter != null ? priorityFilter : "" %>';
            
            // Build export URL
            let exportUrl = 'export_appointments.jsp?export=true';
            if(status) exportUrl += '&status=' + status;
            if(hospital) exportUrl += '&hospital=' + hospital;
            if(date) exportUrl += '&date=' + date;
            if(priority) exportUrl += '&priority=' + priority;
            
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