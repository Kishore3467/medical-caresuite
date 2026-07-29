<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, java.util.*, java.text.SimpleDateFormat" %>
<%@ page import="java.math.BigDecimal" %>

<%
    Integer pharmacistId = (Integer) session.getAttribute("pharmacist_id");
	Integer pharmacy_id = (Integer) session.getAttribute("pharmacy_id");
    String role = (String) session.getAttribute("role");
    String name = (String) session.getAttribute("name");
    String pharmacyName = (String) session.getAttribute("pharmacy_name");
    Integer hospital_id = (Integer) session.getAttribute("hospital_id");
    
    if (pharmacistId == null || role == null || !"pharmacist".equals(role)) {
        response.sendRedirect("login.jsp?error=unauthorized");
        return;
    }
    
    Integer pharmacyId = null;
    Connection conn = null;
    PreparedStatement pstmt = null;
    ResultSet rs = null;
    
    // Statistics variables
    int totalMedicines = 0;
    int totalStockItems = 0;
    int lowStockCount = 0;
    int totalQuantity = 0;
    BigDecimal totalValue = BigDecimal.ZERO;
    int pendingOrders = 0;
    int todayOrders = 0;
    
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        conn = DriverManager.getConnection(
            "jdbc:mysql://findmyflat-db-poc.mysql.database.azure.com:3306/mediconnect?useSSL=true&requireSSL=true&verifyServerCertificate=false&allowPublicKeyRetrieval=true", 
            "fmfadmin", 
            "@Azure#2025Db!"
        );
        
        // Get pharmacy info
        String pharmacyQuery =
    "SELECT p.id AS pharmacy_id, " +
    "       p.name AS pharmacy_name, " +
    "       h.name AS hospital_name " +
    "FROM pharmacies p " +
    "JOIN hospitals h ON p.hospital_id = h.id " +
    "WHERE h.id = ? " +
    "  AND p.id = ?";

pstmt = conn.prepareStatement(pharmacyQuery);
pstmt.setInt(1, hospital_id);
pstmt.setInt(2, pharmacy_id);

        rs = pstmt.executeQuery();
        
        if (rs.next()) {
            pharmacyId = rs.getInt("pharmacy_id");
            pharmacyName = rs.getString("pharmacy_name");
            session.setAttribute("pharmacy_name", pharmacyName);
            session.setAttribute("hospital_name", rs.getString("hospital_name"));
        }
        
        if (pharmacyId != null) {
            // Get total medicines
            String countQuery = "SELECT COUNT(*) as count FROM medicines WHERE pharmacy_id = ? AND status = 'ACTIVE'";
            pstmt = conn.prepareStatement(countQuery);
            pstmt.setInt(1, pharmacyId);
            rs = pstmt.executeQuery();
            if (rs.next()) totalMedicines = rs.getInt("count");
            
            // Get stock statistics
            String stockQuery = "SELECT COUNT(*) as items, SUM(ms.quantity) as total_qty, " +
                               "SUM(ms.quantity * m.price) as total_val " +
                               "FROM medicine_stock ms " +
                               "JOIN medicines m ON ms.medicine_id = m.medicine_id " +
                               "WHERE m.pharmacy_id = ?";
            pstmt = conn.prepareStatement(stockQuery);
            pstmt.setInt(1, pharmacyId);
            rs = pstmt.executeQuery();
            if (rs.next()) {
                totalStockItems = rs.getInt("items");
                totalQuantity = rs.getInt("total_qty");
                BigDecimal val = rs.getBigDecimal("total_val");
                if (val != null) totalValue = val;
            }
            
            // Get low stock count
            String lowStockQuery = "SELECT COUNT(*) as low_count " +
                                 "FROM medicine_stock ms " +
                                 "JOIN medicines m ON ms.medicine_id = m.medicine_id " +
                                 "WHERE m.pharmacy_id = ? AND ms.quantity < 20";
            pstmt = conn.prepareStatement(lowStockQuery);
            pstmt.setInt(1, pharmacyId);
            rs = pstmt.executeQuery();
            if (rs.next()) lowStockCount = rs.getInt("low_count");
            
            // Get order statistics
            String orderQuery = "SELECT COUNT(*) as pending FROM prescriptions WHERE hospital_id = ?";
            pstmt = conn.prepareStatement(orderQuery);
            pstmt.setInt(1, hospital_id);
            rs = pstmt.executeQuery();
            if (rs.next()) pendingOrders = rs.getInt("pending");
            
            // Today's orders
            String todayQuery = "SELECT COUNT(*) as today FROM prescriptions WHERE hospital_id = ? " +
                              "AND DATE(created_at) = CURDATE()";
            pstmt = conn.prepareStatement(todayQuery);
            pstmt.setInt(1, hospital_id);
            rs = pstmt.executeQuery();
            if (rs.next()) todayOrders = rs.getInt("today");
        }
        
    } catch (Exception e) {
        e.printStackTrace();
        request.setAttribute("error", "Database error: " + e.getMessage());
    } finally {
        try { if (rs != null) rs.close(); } catch (Exception e) {}
        try { if (pstmt != null) pstmt.close(); } catch (Exception e) {}
        try { if (conn != null) conn.close(); } catch (Exception e) {}
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Pharmacy Dashboard | CareSuite</title>
    
    <!-- Bootstrap CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/css/bootstrap.min.css" rel="stylesheet">
    <!-- Font Awesome -->
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <!-- FullCalendar CSS -->
    <link href='https://cdn.jsdelivr.net/npm/fullcalendar@6.1.8/main.min.css' rel='stylesheet' />
    <style>
        :root {
    --primary-color: #2e7d32; /* Deep green */
    --primary-light: #e8f5e9;
    --primary-dark: #1b5e20;
    --secondary-color: #4caf50; /* Light green */
    --accent: #8bc34a; /* Lime green */
    --success: #4caf50; /* Green */
    --warning: #ff9800; /* Orange */
    --danger: #f44336; /* Red */
    --light: #f8f9fa;
    --dark-gray: #212529;
    --text-dark: #34af3d;
    --text-muted: #6c757d;
    --border: #dee2e6;
    --shadow: 0 4px 6px rgba(46, 125, 50, 0.07);
    --shadow-lg: 0 10px 15px rgba(46, 125, 50, 0.1);
    --radius: 8px;
    --transition: all 0.3s ease;
}

        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        body {
            font-family: 'Inter', -apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif;
            background: linear-gradient(135deg, #f0f9ff 0%, #f8fafc 100%);
            color: var(--text-dark);
            line-height: 1.6;
            min-height: 100vh;
        }

        /* Dashboard Layout */
        .dashboard-container {
            display: flex;
            min-height: 100vh;
        }

        /* Sidebar - Blue Theme */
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

        .pharmacist-profile {
            padding: 2rem;
            text-align: center;
            border-bottom: 1px solid rgba(255, 255, 255, 0.15);
        }

        .pharmacist-avatar {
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

        /* Stats Grid */
        .stats-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(240px, 1fr));
            gap: 1.5rem;
            margin-bottom: 2.5rem;
        }

        .stat-card {
            background: white;
            border-radius: var(--card-radius);
            padding: 1.75rem;
            box-shadow: var(--shadow);
            border-top: 6px solid;
            transition: var(--transition);
            height: 100%;
            position: relative;
            overflow: hidden;
        }

        .stat-card::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            height: 4px;
            background: linear-gradient(90deg, var(--primary-color), transparent);
        }

        .stat-card:hover {
            transform: translateY(-8px);
            box-shadow: var(--shadow-lg);
        }

        .stat-card.medicines { border-top-color: var(--primary-color); }
        .stat-card.stock { border-top-color: var(--secondary-color); }
        .stat-card.low-stock { border-top-color: var(--warning-color); }
        .stat-card.value { border-top-color: var(--info-color); }
        .stat-card.pending { border-top-color: var(--danger-color); }
        .stat-card.today { border-top-color: #8B5CF6; }

        .stat-icon {
            width: 56px;
            height: 56px;
            border-radius: 14px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1.5rem;
            margin-bottom: 1.25rem;
            transition: var(--transition);
        }

        .stat-card:hover .stat-icon {
            transform: scale(1.1);
        }

        .stat-card.medicines .stat-icon { background: var(--primary-light); color: var(--primary-color); }
        .stat-card.stock .stat-icon { background: #D1FAE5; color: var(--secondary-color); }
        .stat-card.low-stock .stat-icon { background: #FEF3C7; color: var(--warning-color); }
        .stat-card.value .stat-icon { background: #EDE9FE; color: var(--info-color); }
        .stat-card.pending .stat-icon { background: #FEE2E2; color: var(--danger-color); }
        .stat-card.today .stat-icon { background: #F3E8FF; color: #8B5CF6; }

        .stat-number {
            font-size: 2.25rem;
            font-weight: 800;
            margin-bottom: 0.5rem;
            color: var(--text-dark);
            font-family: 'Segoe UI', system-ui, -apple-system;
        }

        .stat-label {
            font-size: 0.875rem;
            color: var(--dark-gray);
            text-transform: uppercase;
            letter-spacing: 1px;
            font-weight: 600;
        }

        /* Recent Orders */
        .orders-container {
            background: white;
            border-radius: var(--card-radius);
            box-shadow: var(--shadow-lg);
            padding: 2rem;
            margin-bottom: 2rem;
            border: 1px solid var(--medium-gray);
        }

        .orders-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 2rem;
            flex-wrap: wrap;
            gap: 1.5rem;
        }

        .orders-header h3 {
            color: var(--primary-dark);
            font-weight: 700;
            margin: 0;
            display: flex;
            align-items: center;
            gap: 12px;
            font-size: 1.5rem;
        }

        /* Order Table */
        .order-table {
            width: 100%;
            border-collapse: separate;
            border-spacing: 0;
        }

        .order-table thead {
            background: linear-gradient(135deg, var(--primary-light), #E0F2FE);
        }

        .order-table th {
            padding: 1rem 1.25rem;
            text-align: left;
            font-weight: 600;
            color: var(--primary-dark);
            border-bottom: 2px solid var(--primary-color);
            font-size: 0.875rem;
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }

        .order-table td {
            padding: 1.25rem;
            border-bottom: 1px solid var(--medium-gray);
            vertical-align: middle;
        }

        .order-table tbody tr {
            transition: var(--transition);
        }

        .order-table tbody tr:hover {
            background: var(--light-gray);
        }

        .patient-info {
            display: flex;
            align-items: center;
            gap: 12px;
        }

        .patient-avatar {
            width: 40px;
            height: 40px;
            border-radius: 50%;
            background: var(--primary-light);
            display: flex;
            align-items: center;
            justify-content: center;
            color: var(--primary-color);
            font-weight: 600;
        }

        .patient-details h6 {
            margin: 0;
            font-weight: 600;
            color: var(--text-dark);
        }

        .patient-details small {
            color: var(--dark-gray);
            font-size: 0.875rem;
        }

        .status-badge {
            display: inline-block;
            padding: 0.5rem 1rem;
            border-radius: 20px;
            font-size: 0.75rem;
            font-weight: 700;
            text-transform: uppercase;
            letter-spacing: 0.5px;
            transition: var(--transition);
        }

        .status-pending { background: #FEF3C7; color: #92400E; }
        .status-processing { background: #DBEAFE; color: #1E40AF; }
        .status-ready { background: #D1FAE5; color: #065F46; }
        .status-collected { background: #F3E8FF; color: #6D28D9; }
        .status-cancelled { background: #FEE2E2; color: #991B1B; }

        .action-btn {
            padding: 0.5rem 1rem;
            border-radius: 8px;
            border: none;
            font-weight: 600;
            font-size: 0.875rem;
            cursor: pointer;
            transition: var(--transition);
            display: inline-flex;
            align-items: center;
            gap: 6px;
        }

        .btn-view {
            background: var(--primary-light);
            color: var(--primary-color);
        }

        .btn-view:hover {
            background: var(--primary-color);
            color: white;
        }

        .btn-process {
            background: #D1FAE5;
            color: var(--secondary-color);
        }

        .btn-process:hover {
            background: var(--secondary-color);
            color: white;
        }

        /* Button Styles */
        .btn {
            padding: 0.75rem 1.5rem;
            border-radius: 12px;
            font-weight: 600;
            border: none;
            transition: var(--transition);
            display: inline-flex;
            align-items: center;
            gap: 10px;
            font-size: 0.95rem;
        }

        .btn:hover {
            transform: translateY(-2px);
            box-shadow: 0 8px 15px rgba(0, 0, 0, 0.1);
        }

        .btn-primary {
            background: linear-gradient(135deg, var(--primary-color), var(--primary-dark));
            color: white;
            border: none;
        }

        .btn-primary:hover {
            background: linear-gradient(135deg, var(--primary-dark), #1E40AF);
            color: white;
        }

        .btn-success {
            background: linear-gradient(135deg, var(--secondary-color), var(--secondary-dark));
            color: white;
        }

        .btn-success:hover {
            background: linear-gradient(135deg, var(--secondary-dark), #047857);
            color: white;
        }

        .btn-outline-secondary {
            border: 2px solid var(--medium-gray);
            color: var(--dark-gray);
            background: transparent;
        }

        .btn-outline-secondary:hover {
            background: var(--medium-gray);
            color: var(--text-dark);
            border-color: var(--medium-gray);
        }

        /* Alert Styles */
        .alert {
            border-radius: var(--card-radius);
            border: none;
            padding: 1.25rem 1.5rem;
            margin-bottom: 2rem;
            display: flex;
            align-items: center;
            gap: 12px;
            box-shadow: var(--shadow);
        }

        .alert-danger {
            background: #FEE2E2;
            color: #991B1B;
            border-left: 4px solid #EF4444;
        }

        .alert-warning {
            background: #FEF3C7;
            color: #92400E;
            border-left: 4px solid #F59E0B;
        }

        .alert-success {
            background: #D1FAE5;
            color: #065F46;
            border-left: 4px solid #10B981;
        }

        /* Responsive Design */
        @media (max-width: 768px) {
            .sidebar {
                width: 80px;
                padding: 1rem 0;
            }
            
            .sidebar .brand-text,
            .sidebar .nav-text,
            .sidebar .pharmacist-profile {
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
            
            .stats-grid {
                grid-template-columns: 1fr;
            }
            
            .order-table {
                display: block;
                overflow-x: auto;
            }
        }

        @media (max-width: 576px) {
            .orders-header {
                flex-direction: column;
                align-items: stretch;
                gap: 1rem;
            }
            
            .header-actions {
                width: 100%;
                justify-content: flex-end;
            }
        }

        /* Utility Classes */
        .text-primary {
            color: var(--primary-color) !important;
        }

        .text-success {
            color: var(--secondary-color) !important;
        }

        .mb-3 {
            margin-bottom: 1rem !important;
        }

        .mb-4 {
            margin-bottom: 1.5rem !important;
        }

        .mt-3 {
            margin-top: 1rem !important;
        }

        .mt-4 {
            margin-top: 1.5rem !important;
        }

        .fw-semibold {
            font-weight: 600;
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

        /* Loading Animation */
        @keyframes pulse {
            0%, 100% { opacity: 1; }
            50% { opacity: 0.5; }
        }

        .loading {
            animation: pulse 2s infinite;
        }
    </style>
</head>
<body>
    <div class="dashboard-container">
        <!-- Sidebar -->
        <div class="sidebar">
            <div class="sidebar-header">
                <div class="brand">
                    <div class="brand">
                        <img src="uploads/logo.png" alt="CareSuite Logo" style="width: 40px; height: 40px; object-fit: contain;border-radius: 50%;">
                    </div>
                    <span class="brand-text">CareSuite</span>
                </div>
            </div>
            
            <div class="pharmacist-profile">
                <div class="pharmacist-avatar">
                    <i class="fas fa-user-md"></i>
                </div>
                <h6 class="mb-2 fw-bold"><%= name %></h6>
                <p class="small mb-0 opacity-90"><i class="fas fa-user-tag me-1"></i> Pharmacist</p>
                <p class="small mt-2 mb-0 opacity-75">
                    <i class="fas fa-pharmacy me-1"></i> <%= pharmacyName != null ? pharmacyName : "Pharmacy" %>
                </p>
            </div>
            
            <ul class="nav-menu">
                <li class="nav-item">
                    <a href="pharmacy_dashboard.jsp" class="nav-link active">
                        <i class="fas fa-tachometer-alt nav-icon"></i>
                        <span class="nav-text">Dashboard</span>
                    </a>
                </li>
                <li class="nav-item">
                    <a href="add_medicine.jsp" class="nav-link">
                        <i class="fas fa-capsules nav-icon"></i>
                        <span class="nav-text">Medicines</span>
                    </a>
                </li>
                <li class="nav-item">
                    <a href="pharmacy_stocks.jsp" class="nav-link">
                        <i class="fas fa-boxes nav-icon"></i>
                        <span class="nav-text">Stock Management</span>
                    </a>
                </li>
                <li class="nav-item">
                    <a href="pharmacy-reports.jsp" class="nav-link">
                        <i class="fas fa-chart-bar nav-icon"></i>
                        <span class="nav-text">Reports</span>
                    </a>
                </li>
                <li class="nav-item">
                    <a href="pharmacist_profile.jsp" class="nav-link">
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
                    <h1><i class="fas fa-pills me-2 text-primary"></i>Welcome, <%= name %></h1>
                    <p><i class="fas fa-pharmacy me-1"></i> <%= pharmacyName != null ? pharmacyName : "Pharmacy Management Dashboard" %></p>
                </div>
                
            </div>

            <!-- Error Alert -->
            <% if (request.getAttribute("error") != null) { %>
                <div class="alert alert-danger alert-dismissible fade show" role="alert">
                    <i class="fas fa-exclamation-triangle me-2"></i>
                    <%= request.getAttribute("error") %>
                    <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                </div>
            <% } %>

            <!-- Low Stock Warning -->
            <% if (lowStockCount > 0) { %>
                <div class="alert alert-warning">
                    <i class="fas fa-exclamation-triangle me-2"></i>
                    <strong>Low Stock Alert:</strong> <%= lowStockCount %> medicines have less than 20 units in stock.
                    <a href="pharmacy-stock.jsp?low_stock=true" class="fw-bold text-decoration-none ms-2">View Details →</a>
                </div>
            <% } %>

            <!-- Statistics Grid -->
            <div class="stats-grid">
                <div class="stat-card medicines">
                    <div class="stat-icon">
                        <i class="fas fa-capsules"></i>
                    </div>
                    <div class="stat-number"><%= totalMedicines %></div>
                    <div class="stat-label">Total Medicines</div>
                </div>
                
                <div class="stat-card stock">
                    <div class="stat-icon">
                        <i class="fas fa-boxes"></i>
                    </div>
                    <div class="stat-number"><%= totalStockItems %></div>
                    <div class="stat-label">Stock Items</div>
                    <small class="stat-subtext"><%= totalQuantity %> total units</small>
                </div>
                
                <div class="stat-card low-stock">
                    <div class="stat-icon">
                        <i class="fas fa-exclamation-triangle"></i>
                    </div>
                    <div class="stat-number"><%= lowStockCount %></div>
                    <div class="stat-label">Low Stock</div>
                    <small class="stat-subtext">Needs attention</small>
                </div>
                
                <div class="stat-card value">
                    <div class="stat-icon">
                        <i class="fas fa-rupee-sign"></i>
                    </div>
                    <div class="stat-number">₹<%= String.format("%.2f", totalValue) %></div>
                    <div class="stat-label">Total Value</div>
                    <small class="stat-subtext">Inventory worth</small>
                </div>
                
                <div class="stat-card pending">
                    <div class="stat-icon">
                        <i class="fas fa-clock"></i>
                    </div>
                    <div class="stat-number"><%= pendingOrders %></div>
                    <div class="stat-label">Pending Orders</div>
                    <small class="stat-subtext">Awaiting processing</small>
                </div>
                
                <div class="stat-card today">
                    <div class="stat-icon">
                        <i class="fas fa-calendar-day"></i>
                    </div>
                    <div class="stat-number"><%= todayOrders %></div>
                    <div class="stat-label">Today's Orders</div>
                    <small class="stat-subtext">New prescriptions</small>
                </div>
            </div>

            <!-- Recent Orders -->
            <div class="orders-container">
                <div class="orders-header">
                    <h3><i class="fas fa-history text-primary"></i> Recent Prescription Orders</h3>
                    <a href="pharmacy-orders.jsp" class="btn btn-outline-secondary">
                        <i class="fas fa-eye"></i> View All Orders
                    </a>
                </div>
                
                <div class="table-responsive">
                    <table class="order-table">
                        <thead>
                            <tr>
                                <th>Patient</th>
                                <th>Prescription ID</th>
                                
                                <th>Date</th>
                                <th>Actions</th>
                            </tr>
                        </thead>
                        <tbody>
                            <%
                                // Fetch recent orders
                                List<Map<String, Object>> recentOrders = new ArrayList<>();
                                try {
                                    Class.forName("com.mysql.cj.jdbc.Driver");
                                    conn = DriverManager.getConnection(
                                        "jdbc:mysql://findmyflat-db-poc.mysql.database.azure.com:3306/mediconnect?useSSL=true&requireSSL=true&verifyServerCertificate=false&allowPublicKeyRetrieval=true", 
                                        "fmfadmin", 
                                        "@Azure#2025Db!"
                                    );
                                    
                                    if (pharmacyId != null) {
                                    	String recentQuery =
                                    			"SELECT pr.id AS prescription_id, pr.patient_id, p.name AS patient_name, pr.created_at " +
                                    				    "FROM prescriptions pr " +
                                    				    "JOIN patients p ON pr.patient_id = p.id " +
                                    				    "WHERE pr.hospital_id = ? " +
                                    				    "ORDER BY pr.created_at DESC LIMIT 5";
                                        
                                        pstmt = conn.prepareStatement(recentQuery);
                                        pstmt.setInt(1, hospital_id);
                                        rs = pstmt.executeQuery();
                                        
                                        SimpleDateFormat sdf = new SimpleDateFormat("MMM dd, yyyy hh:mm a");
                                        
                                        while (rs.next()) {
                                            Map<String, Object> order = new HashMap<>();
                                            order.put("id", rs.getInt("prescription_id"));
                                            order.put("patientId", rs.getInt("patient_id"));
                                            order.put("patientName", rs.getString("patient_name"));
                                            order.put("date", sdf.format(rs.getTimestamp("created_at")));
                                            recentOrders.add(order);
                                        }
                                    }
                                } catch (Exception e) {
                                    e.printStackTrace();
                                } finally {
                                    try { if (rs != null) rs.close(); } catch (Exception e) {}
                                    try { if (pstmt != null) pstmt.close(); } catch (Exception e) {}
                                    try { if (conn != null) conn.close(); } catch (Exception e) {}
                                }
                                
                                if (recentOrders.isEmpty()) {
                            %>
                            <tr>
                                <td colspan="6" class="text-center py-4">
                                    <div class="text-muted">
                                        <i class="fas fa-inbox fa-2x mb-3"></i>
                                        <p>No recent orders found</p>
                                    </div>
                                </td>
                            </tr>
                            <% } else {
                                for (Map<String, Object> order : recentOrders) {
                                    
                            %>
                            <tr>
                                <td>
                                    <div class="patient-info">
                                        <div class="patient-avatar">
                                            <%= ((String)order.get("patientName")).charAt(0) %>
                                        </div>
                                        <div class="patient-details">
                                            <h6><%= order.get("patientName") %></h6>
                                            <small>Patient ID: <%= order.get("patientId") %></small>
                                        </div>
                                    </div>
                                </td>
                                <td>
                                    <strong>#RX<%= String.format("%06d", order.get("id")) %></strong>
                                </td>
                                
                                
                                <td>
                                    <i class="far fa-clock text-muted me-1"></i>
                                    <%= order.get("date") %>
                                </td>
                                <td>
                                    
                                    <button class="action-btn btn-view" onclick="viewOrder(<%= order.get("id") %>)">
    <i class="fas fa-eye"></i> View
</button>

<button class="action-btn btn-process" onclick="processOrder(<%= order.get("id") %>)">
    <i class="fas fa-cogs"></i> Process
</button>
                                </td>
                            </tr>
                            <% } } %>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>
    </div>

    <!-- Scripts -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/js/bootstrap.bundle.min.js"></script>
    <script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
    
    <script>
        document.addEventListener('DOMContentLoaded', function() {
            // Add animations
            const statCards = document.querySelectorAll('.stat-card');
            statCards.forEach((card, index) => {
                card.style.animationDelay = `${index * 0.1}s`;
            });
            
            // Auto-refresh every 5 minutes
            setTimeout(function() {
                window.location.reload();
            }, 300000);
        });

        function viewOrder(orderId) {
            window.location.href = 'pharmacy-order-details.jsp?id=' + orderId;
        }

        function processOrder(orderId) {
            if (confirm('Start processing this prescription order?')) {
                $.post('ProcessPrescriptionServlet', { 
                    action: 'update_status',
                    prescription_id: orderId,
                    status: 'processing'
                })
                .done(function(response) {
                    if (response.trim() === 'success') {
                        window.location.reload();
                    } else {
                        alert('Error updating order status');
                    }
                })
                .fail(function() {
                    alert('Server error occurred');
                });
            }
        }

        // Add CSS animations
        const style = document.createElement('style');
        style.textContent = `
            @keyframes fadeInUp {
                from { opacity: 0; transform: translateY(20px); }
                to { opacity: 1; transform: translateY(0); }
            }
            
            .stat-card {
                animation: fadeInUp 0.6s ease-out;
                animation-fill-mode: both;
            }
            
            @keyframes slideInRight {
                from { opacity: 0; transform: translateX(-20px); }
                to { opacity: 1; transform: translateX(0); }
            }
            
            .order-table tbody tr {
                animation: slideInRight 0.4s ease-out;
                animation-fill-mode: both;
            }
            
            .order-table tbody tr:nth-child(1) { animation-delay: 0.1s; }
            .order-table tbody tr:nth-child(2) { animation-delay: 0.2s; }
            .order-table tbody tr:nth-child(3) { animation-delay: 0.3s; }
            .order-table tbody tr:nth-child(4) { animation-delay: 0.4s; }
            .order-table tbody tr:nth-child(5) { animation-delay: 0.5s; }
        `;
        document.head.appendChild(style);
    </script>
</body>
</html>