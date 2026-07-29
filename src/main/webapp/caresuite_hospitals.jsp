<%@ page import="java.sql.*, java.util.*, java.text.*" %>
<%@ page import="com.hospital.util.DBConnection" %>

<%
    String role = (String) session.getAttribute("role");
    if (role == null || !role.equalsIgnoreCase("admin")) {
        response.sendRedirect("login.jsp?error=unauthorized");
        return;
    }
    
    String username = (String) session.getAttribute("username");
    
    // Search and filter parameters
    String searchQuery = request.getParameter("search");
    String statusFilter = request.getParameter("status");
    String typeFilter = request.getParameter("type");
    
    // Pagination parameters
    int pageNumber = 1;
    int recordsPerPage = 10;
    if (request.getParameter("page") != null) {
        pageNumber = Integer.parseInt(request.getParameter("page"));
    }
    int offset = (pageNumber - 1) * recordsPerPage;
%>

<!DOCTYPE html>
<html>
<head>
    <title>Manage Hospitals - CareSuite</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link rel="stylesheet" href="https://unpkg.com/leaflet@1.9.4/dist/leaflet.css" />
    <script src="https://unpkg.com/leaflet@1.9.4/dist/leaflet.js"></script>
    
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

        /* Dashboard Layout with Map */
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

        /* Map Container */
        .map-container {
            background: var(--white);
            border-radius: var(--card-radius);
            overflow: hidden;
            box-shadow: var(--shadow-light);
            height: 500px;
        }

        #hospitalMap {
            width: 100%;
            height: 100%;
            border-radius: var(--card-radius);
        }

        .map-header {
            padding: 1.2rem;
            border-bottom: 1px solid var(--medium-gray);
            display: flex;
            justify-content: space-between;
            align-items: center;
        }

        .map-header h4 {
            color: var(--primary-green);
            margin: 0;
            font-weight: 700;
            display: flex;
            align-items: center;
            gap: 0.5rem;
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

        .stat-icon.verified {
            background: rgba(38, 166, 154, 0.1);
            color: var(--secondary-teal);
        }

        .stat-icon.pending {
            background: rgba(255, 193, 7, 0.1);
            color: var(--warning-yellow);
        }

        .stat-icon.rejected {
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

        /* Table */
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
            vertical-align: middle;
        }

        .data-table tbody tr {
            transition: var(--transition);
        }

        .data-table tbody tr:hover {
            background: rgba(46, 125, 50, 0.05);
        }

        /* Hospital Image */
        .hospital-img {
            width: 50px;
            height: 50px;
            border-radius: 8px;
            object-fit: cover;
            background: #e9ecef;
            display: flex;
            align-items: center;
            justify-content: center;
            color: #6c757d;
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

        /* Action buttons */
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
            background: var(--medium-gray);
        }

        .btn-view {
            background: rgba(46, 125, 50, 0.1);
            color: var(--primary-green);
        }

        .btn-edit {
            background: rgba(255, 152, 0, 0.1);
            color: var(--accent-orange);
        }

        .btn-delete {
            background: rgba(244, 67, 54, 0.1);
            color: var(--danger-red);
        }

        .btn-verify {
            background: rgba(38, 166, 154, 0.1);
            color: var(--secondary-teal);
        }

        .btn-action:hover {
            transform: scale(1.1);
        }

        /* Pagination */
        .pagination {
            display: flex;
            justify-content: center;
            gap: 5px;
            margin-top: 2rem;
        }

        .page-link {
            padding: 0.5rem 1rem;
            background: var(--white);
            border: 1px solid #d1e7dd;
            color: var(--primary-green);
            text-decoration: none;
            border-radius: var(--btn-radius);
            transition: var(--transition);
        }

        .page-link:hover {
            background: var(--primary-green);
            color: white;
        }

        .page-link.active {
            background: var(--primary-green);
            color: white;
            border-color: var(--primary-green);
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
                    <h1>Hospital Management - CareSuite</h1>
                    <p>Administrator Panel</p>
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
                <a class="nav-link active" href="caresuite_hospitals.jsp">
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
                    <i class="fas fa-hospital me-2"></i>Hospital Management
                </h2>
                <p class="text-muted mb-0">Manage all hospital registrations and verifications</p>
            </div>
            <button class="btn-CareSuite" data-bs-toggle="modal" data-bs-target="#addHospitalModal">
                <i class="fas fa-plus me-2"></i>Add New Hospital
            </button>
        </div>

        <%
            // Get statistics
            Connection conn = null;
            PreparedStatement ps = null;
            ResultSet rs = null;
            
            int totalHospitals = 0;
            int verifiedHospitals = 0;
            int pendingHospitals = 0;
            int rejectedHospitals = 0;
            
            try {
                conn = DBConnection.getConnection();
                
                // Total hospitals
                ps = conn.prepareStatement("SELECT COUNT(*) as total FROM hospitals");
                rs = ps.executeQuery();
                if(rs.next()) totalHospitals = rs.getInt("total");
                rs.close();
                ps.close();
                
                // Verified hospitals
                ps = conn.prepareStatement("SELECT COUNT(*) as count FROM hospitals WHERE verification_status = 'VERIFIED'");
                rs = ps.executeQuery();
                if(rs.next()) verifiedHospitals = rs.getInt("count");
                rs.close();
                ps.close();
                
                // Pending hospitals
                ps = conn.prepareStatement("SELECT COUNT(*) as count FROM hospitals WHERE verification_status = 'PENDING'");
                rs = ps.executeQuery();
                if(rs.next()) pendingHospitals = rs.getInt("count");
                rs.close();
                ps.close();
                
                // Rejected hospitals
                ps = conn.prepareStatement("SELECT COUNT(*) as count FROM hospitals WHERE verification_status = 'REJECTED'");
                rs = ps.executeQuery();
                if(rs.next()) rejectedHospitals = rs.getInt("count");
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

        <!-- Dashboard with Map -->
        <div class="dashboard-container">
            <!-- Left Column: Stats and Filters -->
            <div>
                <!-- Stats Cards -->
                <div class="stats-grid mb-4">
                    <div class="stat-card">
                        <div class="stat-icon total">
                            <i class="fas fa-hospital"></i>
                        </div>
                        <div class="stat-info">
                            <h3><%= totalHospitals %></h3>
                            <p>Total Hospitals</p>
                        </div>
                    </div>

                    <div class="stat-card">
                        <div class="stat-icon verified">
                            <i class="fas fa-check-circle"></i>
                        </div>
                        <div class="stat-info">
                            <h3><%= verifiedHospitals %></h3>
                            <p>Verified</p>
                        </div>
                    </div>

                    <div class="stat-card">
                        <div class="stat-icon pending">
                            <i class="fas fa-clock"></i>
                        </div>
                        <div class="stat-info">
                            <h3><%= pendingHospitals %></h3>
                            <p>Pending</p>
                        </div>
                    </div>

                    <div class="stat-card">
                        <div class="stat-icon rejected">
                            <i class="fas fa-times-circle"></i>
                        </div>
                        <div class="stat-info">
                            <h3><%= rejectedHospitals %></h3>
                            <p>Rejected</p>
                        </div>
                    </div>
                </div>

                <!-- Filter Section -->
                <div class="filter-section">
                    <form method="GET" action="caresuite_hospitals.jsp" class="filter-row">
                        <div class="form-group">
                            <label class="form-label">Search Hospitals</label>
                            <input type="text" class="form-control" name="search" 
                                   value="<%= searchQuery != null ? searchQuery : "" %>" 
                                   placeholder="Search by name, location, or email...">
                        </div>
                        
                        <div class="form-group">
                            <label class="form-label">Verification Status</label>
                            <select class="form-select" name="status">
                                <option value="">All Status</option>
                                <option value="VERIFIED" <%= "VERIFIED".equals(statusFilter) ? "selected" : "" %>>Verified</option>
                                <option value="PENDING" <%= "PENDING".equals(statusFilter) ? "selected" : "" %>>Pending</option>
                                <option value="REJECTED" <%= "REJECTED".equals(statusFilter) ? "selected" : "" %>>Rejected</option>
                            </select>
                        </div>
                        
                        <div class="form-group">
                            <label class="form-label">Hospital Type</label>
                            <select class="form-select" name="type">
                                <option value="">All Types</option>
                                <option value="Government" <%= "Government".equals(typeFilter) ? "selected" : "" %>>Government</option>
                                <option value="Private" <%= "Private".equals(typeFilter) ? "selected" : "" %>>Private</option>
                                <option value="Trust" <%= "Trust".equals(typeFilter) ? "selected" : "" %>>Trust</option>
                                <option value="Corporate" <%= "Corporate".equals(typeFilter) ? "selected" : "" %>>Corporate</option>
                            </select>
                        </div>
                        
                        <div class="form-group">
                            <button type="submit" class="btn-CareSuite w-100">
                                <i class="fas fa-search me-2"></i>Search
                            </button>
                        </div>
                    </form>
                </div>
            </div>

            <!-- Right Column: Map -->
            <div class="map-container">
                <div class="map-header">
                    <h4><i class="fas fa-map-marker-alt"></i> Hospital Locations</h4>
                    <span class="badge-verified"><i class="fas fa-hotel me-1"></i> <%= totalHospitals %> Locations</span>
                </div>
                <div id="hospitalMap"></div>
            </div>
        </div>

        <!-- Hospitals Table -->
        <div class="table-card">
            <div class="table-responsive">
                <table class="data-table">
                    <thead>
                        <tr>
                            <th>Image</th>
                            <th>Hospital Details</th>
                            <th>Contact Info</th>
                            <th>Admin</th>
                            <th>Status</th>
                            <th>Actions</th>
                        </tr>
                    </thead>
                    <tbody>
                    <%
                        List<Map<String, String>> hospitals = new ArrayList<>();
                        int totalRecords = 0;
                        
                        try {
                            conn = DBConnection.getConnection();
                            
                            // Build query
                            StringBuilder query = new StringBuilder(
                                "SELECT h.*, u.email as admin_email, u.name as admin_name " +
                                "FROM hospitals h " +
                                "LEFT JOIN users u ON h.admin_id = u.id " +
                                "WHERE 1=1"
                            );
                            
                            List<String> params = new ArrayList<>();
                            
                            if (searchQuery != null && !searchQuery.trim().isEmpty()) {
                                query.append(" AND (h.name LIKE ? OR h.location LIKE ? OR h.official_email LIKE ?)");
                                params.add("%" + searchQuery + "%");
                                params.add("%" + searchQuery + "%");
                                params.add("%" + searchQuery + "%");
                            }
                            
                            if (statusFilter != null && !statusFilter.isEmpty()) {
                                query.append(" AND h.verification_status = ?");
                                params.add(statusFilter);
                            }
                            
                            if (typeFilter != null && !typeFilter.isEmpty()) {
                                query.append(" AND h.organisation_type = ?");
                                params.add(typeFilter);
                            }
                            
                            query.append(" ORDER BY h.updated_at DESC");
                            
                            // Get total count for pagination
                            PreparedStatement countStmt = conn.prepareStatement(
                                query.toString().replace("SELECT h.*, u.email as admin_email, u.name as admin_name", 
                                "SELECT COUNT(*) as total"));
                            for (int i = 0; i < params.size(); i++) {
                                countStmt.setString(i + 1, params.get(i));
                            }
                            ResultSet countRs = countStmt.executeQuery();
                            if (countRs.next()) {
                                totalRecords = countRs.getInt("total");
                            }
                            countRs.close();
                            countStmt.close();
                            
                            // Add pagination
                            query.append(" LIMIT ? OFFSET ?");
                            
                            ps = conn.prepareStatement(query.toString());
                            for (int i = 0; i < params.size(); i++) {
                                ps.setString(i + 1, params.get(i));
                            }
                            ps.setInt(params.size() + 1, recordsPerPage);
                            ps.setInt(params.size() + 2, offset);
                            
                            rs = ps.executeQuery();
                            
                            SimpleDateFormat sdf = new SimpleDateFormat("dd MMM yyyy");
                            
                            while (rs.next()) {
                                Map<String, String> hospital = new HashMap<>();
                                hospital.put("id", rs.getString("id"));
                                hospital.put("name", rs.getString("name"));
                                hospital.put("location", rs.getString("location"));
                                hospital.put("specialization", rs.getString("specialization"));
                                hospital.put("organisation_type", rs.getString("organisation_type"));
                                hospital.put("ods_code", rs.getString("ods_code"));
                                hospital.put("phone", rs.getString("phone"));
                                hospital.put("official_email", rs.getString("official_email"));
                                hospital.put("description", rs.getString("description"));
                                hospital.put("verification_status", rs.getString("verification_status"));
                                hospital.put("admin_email", rs.getString("admin_email"));
                                hospital.put("admin_name", rs.getString("admin_name"));
                                hospital.put("verified_at", rs.getString("verified_at"));
                                hospital.put("updated_at", sdf.format(rs.getTimestamp("updated_at")));
                                
                                hospitals.add(hospital);
                    %>
                            <tr>
                                <td>
                                    <div class="hospital-img">
                                        <% if (rs.getBytes("image") != null) { %>
                                            <img src="data:image/jpeg;base64,<%= Base64.getEncoder().encodeToString(rs.getBytes("image")) %>"
                                                 alt="Hospital Image" style="width: 100%; height: 100%; object-fit: cover; border-radius: 8px;">
                                        <% } else { %>
                                            <i class="fas fa-hospital fa-lg"></i>
                                        <% } %>
                                    </div>
                                </td>
                                <td>
                                    <strong><%= rs.getString("name") %></strong><br>
                                    <small class="text-muted">
                                        <i class="fas fa-map-marker-alt me-1"></i><%= rs.getString("location") %>
                                    </small><br>
                                    <small>
                                        <i class="fas fa-stethoscope me-1"></i>
                                        <%= rs.getString("specialization") != null ? rs.getString("specialization") : "General" %>
                                    </small><br>
                                    <small>
                                        <i class="fas fa-building me-1"></i>
                                        <%= rs.getString("organisation_type") != null ? rs.getString("organisation_type") : "N/A" %>
                                    </small>
                                </td>
                                <td>
                                    <div>
                                        <i class="fas fa-phone me-1 text-muted"></i>
                                        <%= rs.getString("phone") != null ? rs.getString("phone") : "N/A" %>
                                    </div>
                                    <div>
                                        <i class="fas fa-envelope me-1 text-muted"></i>
                                        <%= rs.getString("official_email") %>
                                    </div>
                                    <div>
                                        <i class="fas fa-id-card me-1 text-muted"></i>
                                        <%= rs.getString("ods_code") != null ? rs.getString("ods_code") : "No ODS Code" %>
                                    </div>
                                </td>
                                <td>
                                    <div><strong><%= rs.getString("admin_name") != null ? rs.getString("admin_name") : "N/A" %></strong></div>
                                    <small class="text-muted"><%= rs.getString("admin_email") != null ? rs.getString("admin_email") : "N/A" %></small>
                                </td>
                                <td>
                                    <% 
                                        String status = rs.getString("verification_status");
                                        String statusClass = "";
                                        if ("VERIFIED".equals(status)) {
                                            statusClass = "badge-verified";
                                        } else if ("PENDING".equals(status)) {
                                            statusClass = "badge-pending";
                                        } else if ("REJECTED".equals(status)) {
                                            statusClass = "badge-rejected";
                                        }
                                    %>
                                    <span class="status-badge <%= statusClass %>">
                                        <i class="fas fa-<%= "VERIFIED".equals(status) ? "check" : ("PENDING".equals(status) ? "clock" : "times") %> me-1"></i>
                                        <%= status %>
                                    </span><br>
                                    <small class="text-muted">
                                        Updated: <%= sdf.format(rs.getTimestamp("updated_at")) %>
                                    </small>
                                </td>
                                <td>
                                    <div class="action-buttons">
                                        <button class="btn-action btn-view" onclick="viewHospital(<%= rs.getInt("id") %>)" title="View Details">
                                            <i class="fas fa-eye"></i>
                                        </button>
                                        <button class="btn-action btn-edit" onclick="editHospital(<%= rs.getInt("id") %>)" title="Edit">
                                            <i class="fas fa-edit"></i>
                                        </button>
                                        <% if ("PENDING".equals(status)) { %>
                                        <button class="btn-action btn-verify" onclick="verifyHospital(<%= rs.getInt("id") %>)" title="Verify">
                                            <i class="fas fa-check"></i>
                                        </button>
                                        <% } %>
                                        <button class="btn-action btn-delete" onclick="deleteHospital(<%= rs.getInt("id") %>)" title="Delete">
                                            <i class="fas fa-trash"></i>
                                        </button>
                                    </div>
                                </td>
                            </tr>
                    <%
                            }
                        } catch(Exception e) {
                            out.println("<tr><td colspan='6' class='text-center text-danger'>Error loading hospitals: " + e.getMessage() + "</td></tr>");
                            e.printStackTrace();
                        } finally {
                            try { if(rs != null) rs.close(); } catch(Exception e) {}
                            try { if(ps != null) ps.close(); } catch(Exception e) {}
                            try { if(conn != null) conn.close(); } catch(Exception e) {}
                        }
                        
                        if (hospitals.isEmpty()) {
                    %>
                        <tr>
                            <td colspan="6" class="text-center py-5">
                                <i class="fas fa-hospital fa-3x mb-3 text-muted"></i><br>
                                <h5 class="text-muted">No hospitals found</h5>
                                <p class="text-muted">Try changing your search criteria</p>
                            </td>
                        </tr>
                    <%
                        }
                    %>
                    </tbody>
                </table>
            </div>

            <!-- Pagination -->
            <%
                if (totalRecords > recordsPerPage) {
                    int totalPages = (int) Math.ceil((double) totalRecords / recordsPerPage);
            %>
            <div class="pagination">
                <% if (pageNumber > 1) { %>
                    <a href="caresuite_hospitals.jsp?page=<%= pageNumber-1 %><%= searchQuery != null ? "&search=" + searchQuery : "" %><%= statusFilter != null ? "&status=" + statusFilter : "" %><%= typeFilter != null ? "&type=" + typeFilter : "" %>" 
                       class="page-link">
                        <i class="fas fa-chevron-left"></i>
                    </a>
                <% } %>
                
                <% for (int i = 1; i <= totalPages; i++) { 
                    if (i == 1 || i == totalPages || (i >= pageNumber - 2 && i <= pageNumber + 2)) {
                %>
                    <a href="caresuite_hospitals.jsp?page=<%= i %><%= searchQuery != null ? "&search=" + searchQuery : "" %><%= statusFilter != null ? "&status=" + statusFilter : "" %><%= typeFilter != null ? "&type=" + typeFilter : "" %>" 
                       class="page-link <%= i == pageNumber ? "active" : "" %>">
                        <%= i %>
                    </a>
                <% } } %>
                
                <% if (pageNumber < totalPages) { %>
                    <a href="caresuite_hospitals.jsp?page=<%= pageNumber+1 %><%= searchQuery != null ? "&search=" + searchQuery : "" %><%= statusFilter != null ? "&status=" + statusFilter : "" %><%= typeFilter != null ? "&type=" + typeFilter : "" %>" 
                       class="page-link">
                        <i class="fas fa-chevron-right"></i>
                    </a>
                <% } %>
            </div>
            <% } %>
        </div>
    </main>

    <!-- Add Hospital Modal -->
    <div class="modal fade" id="addHospitalModal" tabindex="-1">
        <div class="modal-dialog modal-lg">
            <div class="modal-content">
                <div class="modal-header">
                    <h5 class="modal-title"><i class="fas fa-hospital me-2"></i>Add New Hospital</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                </div>
                <form action="add_hospital.jsp" method="POST" enctype="multipart/form-data">
                    <div class="modal-body">
                        <div class="row">
                            <div class="col-md-6">
                                <div class="form-group mb-3">
                                    <label class="form-label">Hospital Name *</label>
                                    <input type="text" class="form-control" name="name" required>
                                </div>
                            </div>
                            <div class="col-md-6">
                                <div class="form-group mb-3">
                                    <label class="form-label">ODS Code</label>
                                    <input type="text" class="form-control" name="ods_code">
                                </div>
                            </div>
                        </div>
                        
                        <div class="row">
                            <div class="col-md-6">
                                <div class="form-group mb-3">
                                    <label class="form-label">Location *</label>
                                    <input type="text" class="form-control" name="location" required>
                                </div>
                            </div>
                            <div class="col-md-6">
                                <div class="form-group mb-3">
                                    <label class="form-label">Specialization</label>
                                    <input type="text" class="form-control" name="specialization">
                                </div>
                            </div>
                        </div>
                        
                        <div class="row">
                            <div class="col-md-6">
                                <div class="form-group mb-3">
                                    <label class="form-label">Organization Type</label>
                                    <select class="form-select" name="organisation_type">
                                        <option value="">Select Type</option>
                                        <option value="Government">Government</option>
                                        <option value="Private">Private</option>
                                        <option value="Trust">Trust</option>
                                        <option value="Corporate">Corporate</option>
                                    </select>
                                </div>
                            </div>
                            <div class="col-md-6">
                                <div class="form-group mb-3">
                                    <label class="form-label">Phone Number *</label>
                                    <input type="tel" class="form-control" name="phone" required>
                                </div>
                            </div>
                        </div>
                        
                        <div class="form-group mb-3">
                            <label class="form-label">Official Email *</label>
                            <input type="email" class="form-control" name="official_email" required>
                        </div>
                        
                        <div class="form-group mb-3">
                            <label class="form-label">Description</label>
                            <textarea class="form-control" name="description" rows="3"></textarea>
                        </div>
                        
                        <div class="form-group mb-3">
                            <label class="form-label">Hospital Image</label>
                            <input type="file" class="form-control" name="image" accept="image/*">
                        </div>
                    </div>
                    <div class="modal-footer">
                        <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cancel</button>
                        <button type="submit" class="btn-CareSuite">Add Hospital</button>
                    </div>
                </form>
            </div>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        // Mobile menu toggle
        document.getElementById('menuToggle').addEventListener('click', function() {
            document.getElementById('sidebar').classList.toggle('active');
        });

        // Initialize Leaflet Map
        document.addEventListener('DOMContentLoaded', function() {
            const map = L.map('hospitalMap').setView([20.5937, 78.9629], 5); // Centered on India
            
            L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
                attribution: '© OpenStreetMap contributors',
                maxZoom: 18,
            }).addTo(map);
            
            // Add hospital markers
            <%
            if (!hospitals.isEmpty()) {
                // Sample locations for Indian cities - in real app, you would get coordinates from database
                String[] locations = {
                    "New Delhi, India", "Mumbai, India", "Bangalore, India", 
                    "Chennai, India", "Kolkata, India", "Hyderabad, India",
                    "Pune, India", "Ahmedabad, India", "Jaipur, India", "Lucknow, India"
                };
                
                // Coordinates for major Indian cities
                double[][] coordinates = {
                    {28.6139, 77.2090}, // Delhi
                    {19.0760, 72.8777}, // Mumbai
                    {12.9716, 77.5946}, // Bangalore
                    {13.0827, 80.2707}, // Chennai
                    {22.5726, 88.3639}, // Kolkata
                    {17.3850, 78.4867}, // Hyderabad
                    {18.5204, 73.8567}, // Pune
                    {23.0225, 72.5714}, // Ahmedabad
                    {26.9124, 75.7873}, // Jaipur
                    {26.8467, 80.9462}  // Lucknow
                };
                
                int i = 0;
                for (Map<String, String> hospital : hospitals) {
                    if (i >= coordinates.length) break;
                    
                    double lat = coordinates[i][0] + (Math.random() * 0.1 - 0.05); // Add slight randomness
                    double lng = coordinates[i][1] + (Math.random() * 0.1 - 0.05);
                    
                    String status = hospital.get("verification_status");
                    String markerColor = status.equals("VERIFIED") ? "green" : 
                                       status.equals("PENDING") ? "orange" : "red";
                    
                    
            %>
            L.marker([<%= lat %>, <%= lng %>], {
                icon: L.divIcon({
                    html: `<div style="background: ${'<%= markerColor %>'}; width: 12px; height: 12px; border-radius: 50%; border: 2px solid white; box-shadow: 0 0 5px rgba(0,0,0,0.3);"></div>`,
                    className: 'hospital-marker',
                    iconSize: [12, 12]
                })
            })
            .addTo(map)
           
            <%
                    i++;
                }
            }
            %>
        });

        // Hospital Management Functions
        function viewHospital(id) {
            window.location.href = 'view_hospital.jsp?id=' + id;
        }

        function editHospital(id) {
            window.location.href = 'edit_hospital.jsp?id=' + id;
        }

        function verifyHospital(id) {
            if(confirm('Are you sure you want to verify this hospital?')) {
                window.location.href = 'verify_hospital.jsp?id=' + id + '&status=VERIFIED';
            }
        }

        function deleteHospital(id) {
            if(confirm('Are you sure you want to delete this hospital? This action cannot be undone.')) {
                window.location.href = 'delete_hospital.jsp?id=' + id;
            }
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