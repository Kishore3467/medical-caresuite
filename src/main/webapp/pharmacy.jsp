<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, java.util.*, java.text.SimpleDateFormat" %>
<%@ page import="java.math.BigDecimal" %>
<%
    Integer hospitalId = (Integer) session.getAttribute("hospital_id");
    String role = (String) session.getAttribute("role");
    String name = (String) session.getAttribute("name");
    String hospitalName = (String) session.getAttribute("hospital_name");
    
    if (hospitalId == null || role == null || !"hospital".equals(role)) {
        response.sendRedirect("login.jsp?error=unauthorized");
        return;
    }
    
    Connection conn = null;
    PreparedStatement pstmt = null;
    ResultSet rs = null;
    
    // Statistics variables for hospital view
    int totalPharmacies = 0;
    int totalMedicines = 0;
    int totalStockItems = 0;
    int lowStockCount = 0;
    int totalQuantity = 0;
    BigDecimal totalValue = BigDecimal.ZERO;
    int totalOrders = 0;
    int pendingOrders = 0;
    int todayOrders = 0;
    BigDecimal totalSalesToday = BigDecimal.ZERO;
    BigDecimal totalSalesMonth = BigDecimal.ZERO;
    int activePharmacists = 0;
    int expiredMedicines = 0;
    
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        conn = DriverManager.getConnection(
            "jdbc:mysql://findmyflat-db-poc.mysql.database.azure.com:3306/mediconnect?useSSL=true&requireSSL=true&verifyServerCertificate=false&allowPublicKeyRetrieval=true", 
            "fmfadmin", 
            "@Azure#2025Db!"
        );
        
        // Get hospital info
        String hospitalQuery = "SELECT name FROM hospitals WHERE id = ?";
        pstmt = conn.prepareStatement(hospitalQuery);
        pstmt.setInt(1, hospitalId);
        rs = pstmt.executeQuery();
        if (rs.next()) {
            hospitalName = rs.getString("name");
            session.setAttribute("hospital_name", hospitalName);
        }
        
        // Get total pharmacies in hospital
        String pharmacyCountQuery = "SELECT COUNT(*) as count FROM pharmacies WHERE hospital_id = ? AND status = 'ACTIVE'";
        pstmt = conn.prepareStatement(pharmacyCountQuery);
        pstmt.setInt(1, hospitalId);
        rs = pstmt.executeQuery();
        if (rs.next()) totalPharmacies = rs.getInt("count");
        
        // Get total medicines across all pharmacies
        String medicinesQuery = "SELECT COUNT(*) as count FROM medicines m " +
                              "JOIN pharmacies p ON m.pharmacy_id = p.id " +
                              "WHERE p.hospital_id = ? AND m.status = 'ACTIVE'";
        pstmt = conn.prepareStatement(medicinesQuery);
        pstmt.setInt(1, hospitalId);
        rs = pstmt.executeQuery();
        if (rs.next()) totalMedicines = rs.getInt("count");
        
        // Get total stock items and value
        String stockQuery = "SELECT COUNT(*) as items, SUM(ms.quantity) as total_qty, " +
                          "SUM(ms.quantity * m.price) as total_val " +
                          "FROM medicine_stock ms " +
                          "JOIN medicines m ON ms.medicine_id = m.medicine_id " +
                          "JOIN pharmacies p ON m.pharmacy_id = p.id " +
                          "WHERE p.hospital_id = ?";
        pstmt = conn.prepareStatement(stockQuery);
        pstmt.setInt(1, hospitalId);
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
                             "JOIN pharmacies p ON m.pharmacy_id = p.id " +
                             "WHERE p.hospital_id = ? AND ms.quantity < 20";
        pstmt = conn.prepareStatement(lowStockQuery);
        pstmt.setInt(1, hospitalId);
        rs = pstmt.executeQuery();
        if (rs.next()) lowStockCount = rs.getInt("low_count");
        
        // Get expired medicines count
        String expiredQuery = "SELECT COUNT(*) as expired_count " +
                            "FROM medicine_stock ms " +
                            "JOIN medicines m ON ms.medicine_id = m.medicine_id " +
                            "JOIN pharmacies p ON m.pharmacy_id = p.id " +
                            "WHERE p.hospital_id = ? AND ms.expiry_date < CURDATE()";
        pstmt = conn.prepareStatement(expiredQuery);
        pstmt.setInt(1, hospitalId);
        rs = pstmt.executeQuery();
        if (rs.next()) expiredMedicines = rs.getInt("expired_count");
        
        // Get order statistics
        String ordersQuery = "SELECT COUNT(*) as total FROM prescriptions WHERE hospital_id = ?";
        pstmt = conn.prepareStatement(ordersQuery);
        pstmt.setInt(1, hospitalId);
        rs = pstmt.executeQuery();
        if (rs.next()) totalOrders = rs.getInt("total");
        
        // Pending prescriptions
        String pendingQuery = "SELECT COUNT(*) as pending FROM prescriptions WHERE hospital_id = ? " +
                            "AND status = 'PENDING'";
        pstmt = conn.prepareStatement(pendingQuery);
        pstmt.setInt(1, hospitalId);
        rs = pstmt.executeQuery();
        if (rs.next()) pendingOrders = rs.getInt("pending");
        
        // Today's orders
        String todayQuery = "SELECT COUNT(*) as today FROM prescriptions WHERE hospital_id = ? " +
                          "AND DATE(created_at) = CURDATE()";
        pstmt = conn.prepareStatement(todayQuery);
        pstmt.setInt(1, hospitalId);
        rs = pstmt.executeQuery();
        if (rs.next()) todayOrders = rs.getInt("today");
        
        // Today's sales (from pharmacy_bills)
        String salesTodayQuery = "SELECT COALESCE(SUM(total_amount), 0) as sales_today " +
                               "FROM pharmacy_bills WHERE hospital_id = ? AND DATE(bill_date) = CURDATE()";
        pstmt = conn.prepareStatement(salesTodayQuery);
        pstmt.setInt(1, hospitalId);
        rs = pstmt.executeQuery();
        if (rs.next()) {
            BigDecimal sales = rs.getBigDecimal("sales_today");
            if (sales != null) totalSalesToday = sales;
        }
        
        // Monthly sales
        String salesMonthQuery = "SELECT COALESCE(SUM(total_amount), 0) as sales_month " +
                               "FROM pharmacy_bills WHERE hospital_id = ? " +
                               "AND MONTH(bill_date) = MONTH(CURDATE()) AND YEAR(bill_date) = YEAR(CURDATE())";
        pstmt = conn.prepareStatement(salesMonthQuery);
        pstmt.setInt(1, hospitalId);
        rs = pstmt.executeQuery();
        if (rs.next()) {
            BigDecimal sales = rs.getBigDecimal("sales_month");
            if (sales != null) totalSalesMonth = sales;
        }
        
        // Active pharmacists
        String pharmacistsQuery = "SELECT COUNT(DISTINCT u.id) as pharmacists " +
                                "FROM users u " +
                                "JOIN user_hospital uh ON u.id = uh.user_id " +
                                "WHERE uh.hospital_id = ? AND u.role = 'pharmacist' AND u.status = 'active'";
        pstmt = conn.prepareStatement(pharmacistsQuery);
        pstmt.setInt(1, hospitalId);
        rs = pstmt.executeQuery();
        if (rs.next()) activePharmacists = rs.getInt("pharmacists");
        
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
    <title>Hospital Pharmacy Dashboard | CareSuite</title>
    
    <!-- Bootstrap CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/css/bootstrap.min.css" rel="stylesheet">
    <!-- Font Awesome -->
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <!-- Chart.js -->
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
    <style>
        :root {
            --primary-color: #2e7d32;
            --primary-light: #e8f5e9;
            --primary-dark: #1b5e20;
            --secondary-color: #4caf50;
            --accent: #8bc34a;
            --info: #2196f3;
            --warning: #ff9800;
            --danger: #f44336;
            --success: #4caf50;
            --dark: #212529;
            --light: #f8f9fa;
            --card-radius: 12px;
            --shadow: 0 4px 12px rgba(46, 125, 50, 0.08);
            --shadow-lg: 0 8px 24px rgba(46, 125, 50, 0.12);
            --transition: all 0.3s ease;
        }

        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        body {
            font-family: 'Inter', -apple-system, BlinkMacSystemFont, sans-serif;
            background: linear-gradient(135deg, #f0f9ff 0%, #f8fafc 100%);
            color: #333;
            min-height: 100vh;
        }

        /* Dashboard Layout */
        .dashboard-container {
            display: flex;
            min-height: 100vh;
        }

        /* Sidebar - Hospital Admin Theme */
        .sidebar {
            width: 280px;
            background: linear-gradient(180deg, #0d47a1 0%, #1565c0 100%);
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

        .hospital-profile {
            padding: 2rem;
            text-align: center;
            border-bottom: 1px solid rgba(255, 255, 255, 0.15);
        }

        .hospital-avatar {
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
            border-left: 6px solid #1565c0;
        }

        .welcome-section h1 {
            font-size: 1.875rem;
            font-weight: 700;
            color: #1565c0;
            margin-bottom: 0.5rem;
        }

        .welcome-section p {
            color: var(--dark);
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

        .stat-card:hover {
            transform: translateY(-8px);
            box-shadow: var(--shadow-lg);
        }

        .stat-card.pharmacies { border-top-color: #1565c0; }
        .stat-card.medicines { border-top-color: var(--primary-color); }
        .stat-card.stock { border-top-color: var(--secondary-color); }
        .stat-card.sales { border-top-color: #9c27b0; }
        .stat-card.orders { border-top-color: #ff9800; }
        .stat-card.pharmacists { border-top-color: #2196f3; }
        .stat-card.expired { border-top-color: var(--danger); }
        .stat-card.low-stock { border-top-color: var(--warning); }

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

        .stat-card.pharmacies .stat-icon { background: #e3f2fd; color: #1565c0; }
        .stat-card.medicines .stat-icon { background: var(--primary-light); color: var(--primary-color); }
        .stat-card.stock .stat-icon { background: #d1fae5; color: var(--secondary-color); }
        .stat-card.sales .stat-icon { background: #f3e5f5; color: #9c27b0; }
        .stat-card.orders .stat-icon { background: #fff3e0; color: #ff9800; }
        .stat-card.pharmacists .stat-icon { background: #e1f5fe; color: #2196f3; }
        .stat-card.expired .stat-icon { background: #ffebee; color: var(--danger); }
        .stat-card.low-stock .stat-icon { background: #fff3e0; color: var(--warning); }

        .stat-number {
            font-size: 2.25rem;
            font-weight: 800;
            margin-bottom: 0.5rem;
            color: var(--dark);
            font-family: 'Segoe UI', system-ui, -apple-system;
        }

        .stat-label {
            font-size: 0.875rem;
            color: var(--dark);
            text-transform: uppercase;
            letter-spacing: 1px;
            font-weight: 600;
        }

        .stat-subtext {
            font-size: 0.75rem;
            color: #666;
            margin-top: 0.25rem;
        }

        /* Charts Container */
        .charts-container {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(400px, 1fr));
            gap: 1.5rem;
            margin-bottom: 2rem;
        }

        .chart-card {
            background: white;
            border-radius: var(--card-radius);
            padding: 1.5rem;
            box-shadow: var(--shadow);
            height: 100%;
        }

        .chart-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 1.5rem;
        }

        .chart-header h3 {
            color: #1565c0;
            font-weight: 600;
            margin: 0;
            font-size: 1.25rem;
        }

        .chart-container {
            height: 300px;
            position: relative;
        }

        /* Recent Orders & Pharmacies */
        .data-container {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(400px, 1fr));
            gap: 1.5rem;
            margin-bottom: 2rem;
        }

        .data-card {
            background: white;
            border-radius: var(--card-radius);
            box-shadow: var(--shadow);
            overflow: hidden;
        }

        .data-header {
            padding: 1.5rem;
            background: #f8f9fa;
            border-bottom: 1px solid #dee2e6;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }

        .data-header h3 {
            color: #1565c0;
            font-weight: 600;
            margin: 0;
            font-size: 1.25rem;
        }

        .data-body {
            padding: 1rem;
            max-height: 400px;
            overflow-y: auto;
        }

        .pharmacy-list, .order-list {
            list-style: none;
            padding: 0;
            margin: 0;
        }

        .pharmacy-item, .order-item {
            padding: 1rem;
            border-bottom: 1px solid #f0f0f0;
            transition: var(--transition);
        }

        .pharmacy-item:hover, .order-item:hover {
            background: #f8f9fa;
        }

        .pharmacy-item:last-child, .order-item:last-child {
            border-bottom: none;
        }

        .pharmacy-name {
            font-weight: 600;
            color: #1565c0;
            margin-bottom: 0.25rem;
        }

        .pharmacy-info {
            font-size: 0.875rem;
            color: #666;
        }

        .order-details {
            display: flex;
            justify-content: space-between;
            align-items: center;
        }

        .order-patient {
            font-weight: 600;
            color: #1565c0;
        }

        .order-time {
            font-size: 0.875rem;
            color: #666;
        }

        /* Alerts */
        .alert {
            border-radius: var(--card-radius);
            border: none;
            padding: 1.25rem 1.5rem;
            margin-bottom: 1.5rem;
            display: flex;
            align-items: center;
            gap: 12px;
            box-shadow: var(--shadow);
        }

        .alert-warning {
            background: #fff3e0;
            color: #e65100;
            border-left: 4px solid #ff9800;
        }

        .alert-danger {
            background: #ffebee;
            color: #c62828;
            border-left: 4px solid #f44336;
        }

        /* Buttons */
        .btn {
            padding: 0.75rem 1.5rem;
            border-radius: 8px;
            font-weight: 600;
            border: none;
            transition: var(--transition);
            display: inline-flex;
            align-items: center;
            gap: 8px;
        }

        .btn:hover {
            transform: translateY(-2px);
            box-shadow: 0 4px 12px rgba(0,0,0,0.15);
        }

        .btn-primary {
            background: linear-gradient(135deg, #1565c0, #0d47a1);
            color: white;
        }

        .btn-outline-secondary {
            border: 2px solid #dee2e6;
            color: #666;
            background: transparent;
        }

        .btn-outline-secondary:hover {
            background: #f8f9fa;
        }

        /* Responsive */
        @media (max-width: 768px) {
            .sidebar {
                width: 80px;
                padding: 1rem 0;
            }
            
            .sidebar .brand-text,
            .sidebar .nav-text,
            .sidebar .hospital-profile {
                display: none;
            }
            
            .main-content {
                margin-left: 80px;
                padding: 1rem;
            }
            
            .charts-container,
            .data-container {
                grid-template-columns: 1fr;
            }
            
            .chart-container {
                height: 250px;
            }
        }

        /* Animations */
        @keyframes fadeInUp {
            from { opacity: 0; transform: translateY(20px); }
            to { opacity: 1; transform: translateY(0); }
        }

        .stat-card {
            animation: fadeInUp 0.5s ease-out;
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
                        <i class="fas fa-hospital"></i>
                    </div>
                    <span class="brand-text">CareSuite</span>
                </div>
            </div>
            
            <div class="hospital-profile">
                <div class="hospital-avatar">
                    <i class="fas fa-hospital-alt"></i>
                </div>
                <h6 class="mb-2 fw-bold"><%= name %></h6>
                <p class="small mb-0 opacity-90"><i class="fas fa-user-tie me-1"></i> Hospital Admin</p>
                <p class="small mt-2 mb-0 opacity-75">
                    <i class="fas fa-building me-1"></i> <%= hospitalName != null ? hospitalName : "Hospital" %>
                </p>
            </div>
            
            <ul class="nav-menu">
                <li class="nav-item">
                    <a href="hospital_dashboard.jsp" class="nav-link active">
                        <i class="fas fa-tachometer-alt nav-icon"></i>
                        <span class="nav-text">Dashboard</span>
                    </a>
                </li>
                <li class="nav-item">
                    <a href="manage_pharmacies.jsp" class="nav-link">
                        <i class="fas fa-pharmacy nav-icon"></i>
                        <span class="nav-text">Pharmacies</span>
                    </a>
                </li>
                <li class="nav-item">
                    <a href="hospital_inventory.jsp" class="nav-link">
                        <i class="fas fa-boxes nav-icon"></i>
                        <span class="nav-text">Inventory</span>
                    </a>
                </li>
                <li class="nav-item">
                    <a href="hospital_orders.jsp" class="nav-link">
                        <i class="fas fa-prescription-bottle-alt nav-icon"></i>
                        <span class="nav-text">Prescriptions</span>
                    </a>
                </li>
                <li class="nav-item">
                    <a href="hospital_sales.jsp" class="nav-link">
                        <i class="fas fa-chart-line nav-icon"></i>
                        <span class="nav-text">Sales Reports</span>
                    </a>
                </li>
                <li class="nav-item">
                    <a href="hospital_staff.jsp" class="nav-link">
                        <i class="fas fa-users nav-icon"></i>
                        <span class="nav-text">Staff Management</span>
                    </a>
                </li>
                <li class="nav-item">
                    <a href="hospital_reports.jsp" class="nav-link">
                        <i class="fas fa-chart-bar nav-icon"></i>
                        <span class="nav-text">Analytics</span>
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
                    <h1><i class="fas fa-hospital me-2" style="color: #1565c0;"></i>Hospital Pharmacy Dashboard</h1>
                    <p><i class="fas fa-building me-1"></i> <%= hospitalName != null ? hospitalName : "Hospital Management" %></p>
                </div>
                <div class="header-actions">
                    <div class="dropdown">
                        <button class="btn btn-outline-secondary dropdown-toggle" type="button" 
                                data-bs-toggle="dropdown">
                            <i class="fas fa-calendar-alt me-1"></i> Today
                        </button>
                        <ul class="dropdown-menu">
                            <li><a class="dropdown-item" href="#">Today</a></li>
                            <li><a class="dropdown-item" href="#">This Week</a></li>
                            <li><a class="dropdown-item" href="#">This Month</a></li>
                            <li><hr class="dropdown-divider"></li>
                            <li><a class="dropdown-item" href="#">Custom Range</a></li>
                        </ul>
                    </div>
                    <button class="btn btn-primary" onclick="window.location.href='generate_report.jsp'">
                        <i class="fas fa-file-pdf"></i> Generate Report
                    </button>
                </div>
            </div>

            <!-- Alerts -->
            <% if (expiredMedicines > 0) { %>
                <div class="alert alert-danger">
                    <i class="fas fa-exclamation-triangle me-2"></i>
                    <strong>Expired Medicines Alert:</strong> <%= expiredMedicines %> medicines have expired.
                    <a href="hospital_inventory.jsp?filter=expired" class="fw-bold text-decoration-none ms-2">View Details →</a>
                </div>
            <% } %>
            
            <% if (lowStockCount > 0) { %>
                <div class="alert alert-warning">
                    <i class="fas fa-exclamation-triangle me-2"></i>
                    <strong>Low Stock Alert:</strong> <%= lowStockCount %> items are below minimum stock level.
                    <a href="hospital_inventory.jsp?filter=low_stock" class="fw-bold text-decoration-none ms-2">View Details →</a>
                </div>
            <% } %>

            <!-- Statistics Grid -->
            <div class="stats-grid">
                <div class="stat-card pharmacies">
                    <div class="stat-icon">
                        <i class="fas fa-pharmacy"></i>
                    </div>
                    <div class="stat-number"><%= totalPharmacies %></div>
                    <div class="stat-label">Pharmacies</div>
                    <div class="stat-subtext">In your hospital</div>
                </div>
                
                <div class="stat-card medicines">
                    <div class="stat-icon">
                        <i class="fas fa-capsules"></i>
                    </div>
                    <div class="stat-number"><%= totalMedicines %></div>
                    <div class="stat-label">Medicines</div>
                    <div class="stat-subtext">Active items</div>
                </div>
                
                <div class="stat-card stock">
                    <div class="stat-icon">
                        <i class="fas fa-boxes"></i>
                    </div>
                    <div class="stat-number"><%= totalStockItems %></div>
                    <div class="stat-label">Stock Items</div>
                    <div class="stat-subtext"><%= totalQuantity %> units</div>
                </div>
                
                <div class="stat-card sales">
                    <div class="stat-icon">
                        <i class="fas fa-rupee-sign"></i>
                    </div>
                    <div class="stat-number">₹<%= String.format("%.2f", totalSalesToday) %></div>
                    <div class="stat-label">Today's Sales</div>
                    <div class="stat-subtext">₹<%= String.format("%.2f", totalSalesMonth) %> this month</div>
                </div>
                
                <div class="stat-card orders">
                    <div class="stat-icon">
                        <i class="fas fa-prescription-bottle-alt"></i>
                    </div>
                    <div class="stat-number"><%= totalOrders %></div>
                    <div class="stat-label">Total Orders</div>
                    <div class="stat-subtext"><%= pendingOrders %> pending</div>
                </div>
                
                <div class="stat-card pharmacists">
                    <div class="stat-icon">
                        <i class="fas fa-user-md"></i>
                    </div>
                    <div class="stat-number"><%= activePharmacists %></div>
                    <div class="stat-label">Pharmacists</div>
                    <div class="stat-subtext">Active staff</div>
                </div>
                
                <div class="stat-card expired">
                    <div class="stat-icon">
                        <i class="fas fa-calendar-times"></i>
                    </div>
                    <div class="stat-number"><%= expiredMedicines %></div>
                    <div class="stat-label">Expired</div>
                    <div class="stat-subtext">Medicines</div>
                </div>
                
                <div class="stat-card low-stock">
                    <div class="stat-icon">
                        <i class="fas fa-exclamation-triangle"></i>
                    </div>
                    <div class="stat-number"><%= lowStockCount %></div>
                    <div class="stat-label">Low Stock</div>
                    <div class="stat-subtext">Items</div>
                </div>
            </div>

            <!-- Charts Section -->
            <div class="charts-container">
                <div class="chart-card">
                    <div class="chart-header">
                        <h3><i class="fas fa-chart-line me-2"></i>Sales Trend</h3>
                        <select class="form-select form-select-sm w-auto" id="salesPeriod">
                            <option value="7d">Last 7 Days</option>
                            <option value="30d" selected>Last 30 Days</option>
                            <option value="90d">Last 90 Days</option>
                        </select>
                    </div>
                    <div class="chart-container">
                        <canvas id="salesChart"></canvas>
                    </div>
                </div>
                
                <div class="chart-card">
                    <div class="chart-header">
                        <h3><i class="fas fa-chart-pie me-2"></i>Stock Distribution</h3>
                    </div>
                    <div class="chart-container">
                        <canvas id="stockChart"></canvas>
                    </div>
                </div>
            </div>

            <!-- Recent Data Section -->
            <div class="data-container">
                <!-- Recent Pharmacies -->
                <div class="data-card">
                    <div class="data-header">
                        <h3><i class="fas fa-pharmacy me-2"></i> Pharmacies</h3>
                        <a href="manage_pharmacies.jsp" class="btn btn-sm btn-outline-secondary">View All</a>
                    </div>
                    <div class="data-body">
                        <ul class="pharmacy-list">
                            <%
                                List<Map<String, Object>> pharmacies = new ArrayList<>();
                                try {
                                    conn = DriverManager.getConnection(
                                        "jdbc:mysql://findmyflat-db-poc.mysql.database.azure.com:3306/mediconnect?useSSL=true&requireSSL=true&verifyServerCertificate=false&allowPublicKeyRetrieval=true", 
                                        "fmfadmin", 
                                        "@Azure#2025Db!"
                                    );
                                    
                                    String pharmaQuery = "SELECT id, name, status FROM pharmacies " +
                                                        "WHERE hospital_id = ? ORDER BY id DESC LIMIT 5";
                                    pstmt = conn.prepareStatement(pharmaQuery);
                                    pstmt.setInt(1, hospitalId);
                                    rs = pstmt.executeQuery();
                                    
                                    while (rs.next()) {
                                        Map<String, Object> pharma = new HashMap<>();
                                        pharma.put("id", rs.getInt("id"));
                                        pharma.put("name", rs.getString("name"));
                                        pharma.put("status", rs.getString("status"));
                                        pharmacies.add(pharma);
                                    }
                                } catch (Exception e) {
                                    e.printStackTrace();
                                } finally {
                                    try { if (rs != null) rs.close(); } catch (Exception e) {}
                                    try { if (pstmt != null) pstmt.close(); } catch (Exception e) {}
                                    try { if (conn != null) conn.close(); } catch (Exception e) {}
                                }
                                
                                for (Map<String, Object> pharma : pharmacies) {
                            %>
                            <li class="pharmacy-item">
                                <div class="pharmacy-name">
                                    <i class="fas fa-pharmacy me-2"></i><%= pharma.get("name") %>
                                </div>
                                <div class="pharmacy-info">
                                    <span class="badge bg-<%= "ACTIVE".equals(pharma.get("status")) ? "success" : "secondary" %>">
                                        <%= pharma.get("status") %>
                                    </span>
                                    <span class="ms-2">ID: <%= pharma.get("id") %></span>
                                </div>
                            </li>
                            <% } %>
                        </ul>
                    </div>
                </div>

                <!-- Recent Orders -->
                <div class="data-card">
                    <div class="data-header">
                        <h3><i class="fas fa-prescription me-2"></i> Recent Prescriptions</h3>
                        <a href="hospital_orders.jsp" class="btn btn-sm btn-outline-secondary">View All</a>
                    </div>
                    <div class="data-body">
                        <ul class="order-list">
                            <%
                                List<Map<String, Object>> recentOrders = new ArrayList<>();
                                try {
                                    conn = DriverManager.getConnection(
                                        "jdbc:mysql://findmyflat-db-poc.mysql.database.azure.com:3306/mediconnect?useSSL=true&requireSSL=true&verifyServerCertificate=false&allowPublicKeyRetrieval=true", 
                                        "fmfadmin", 
                                        "@Azure#2025Db!"
                                    );
                                    
                                    String ordersQuery = "SELECT pr.id, p.name as patient_name, pr.status, pr.created_at " +
                                                        "FROM prescriptions pr " +
                                                        "JOIN patients p ON pr.patient_id = p.id " +
                                                        "WHERE pr.hospital_id = ? " +
                                                        "ORDER BY pr.created_at DESC LIMIT 6";
                                    pstmt = conn.prepareStatement(ordersQuery);
                                    pstmt.setInt(1, hospitalId);
                                    rs = pstmt.executeQuery();
                                    
                                    SimpleDateFormat sdf = new SimpleDateFormat("MMM dd, HH:mm");
                                    
                                    while (rs.next()) {
                                        Map<String, Object> order = new HashMap<>();
                                        order.put("id", rs.getInt("id"));
                                        order.put("patient", rs.getString("patient_name"));
                                        order.put("status", rs.getString("status"));
                                        order.put("time", sdf.format(rs.getTimestamp("created_at")));
                                        recentOrders.add(order);
                                    }
                                } catch (Exception e) {
                                    e.printStackTrace();
                                } finally {
                                    try { if (rs != null) rs.close(); } catch (Exception e) {}
                                    try { if (pstmt != null) pstmt.close(); } catch (Exception e) {}
                                    try { if (conn != null) conn.close(); } catch (Exception e) {}
                                }
                                
                                for (Map<String, Object> order : recentOrders) {
                            %>
                            <li class="order-item">
                                <div class="order-details">
                                    <div>
                                        <div class="order-patient">
                                            <i class="fas fa-user-injured me-2"></i><%= order.get("patient") %>
                                        </div>
                                        <div class="order-time">
                                            <i class="far fa-clock me-1"></i><%= order.get("time") %>
                                        </div>
                                    </div>
                                    <div>
                                        <span class="badge bg-<%= 
                                            "PENDING".equals(order.get("status")) ? "warning" : 
                                            "COMPLETED".equals(order.get("status")) ? "success" : "info" 
                                        %>">
                                            <%= order.get("status") %>
                                        </span>
                                    </div>
                                </div>
                            </li>
                            <% } %>
                        </ul>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <!-- Scripts -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/js/bootstrap.bundle.min.js"></script>
    <script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
    
    <script>
        // Initialize Charts
        document.addEventListener('DOMContentLoaded', function() {
            // Sales Chart
            const salesCtx = document.getElementById('salesChart').getContext('2d');
            const salesChart = new Chart(salesCtx, {
                type: 'line',
                data: {
                    labels: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
                    datasets: [{
                        label: 'Sales (₹)',
                        data: [12000, 19000, 15000, 25000, 22000, 18000, 28000],
                        borderColor: '#1565c0',
                        backgroundColor: 'rgba(21, 101, 192, 0.1)',
                        borderWidth: 2,
                        fill: true,
                        tension: 0.4
                    }]
                },
                options: {
                    responsive: true,
                    maintainAspectRatio: false,
                    plugins: {
                        legend: {
                            display: false
                        }
                    },
                    scales: {
                        y: {
                            beginAtZero: true,
                            ticks: {
                                callback: function(value) {
                                    return '₹' + value.toLocaleString();
                                }
                            }
                        }
                    }
                }
            });

            // Stock Chart
            const stockCtx = document.getElementById('stockChart').getContext('2d');
            const stockChart = new Chart(stockCtx, {
                type: 'doughnut',
                data: {
                    labels: ['In Stock', 'Low Stock', 'Out of Stock', 'Expired'],
                    datasets: [{
                        data: [65, 15, 10, 10],
                        backgroundColor: [
                            '#4caf50',
                            '#ff9800',
                            '#f44336',
                            '#9e9e9e'
                        ],
                        borderWidth: 1
                    }]
                },
                options: {
                    responsive: true,
                    maintainAspectRatio: false,
                    plugins: {
                        legend: {
                            position: 'bottom'
                        }
                    }
                }
            });

            // Auto-refresh every 10 minutes
            setInterval(function() {
                window.location.reload();
            }, 600000);
        });

        // Export function
        function exportReport(type) {
            alert('Exporting ' + type + ' report...');
            // Add export logic here
        }

        // Toggle alerts
        function toggleAlerts() {
            const alerts = document.querySelectorAll('.alert');
            alerts.forEach(alert => {
                alert.style.display = alert.style.display === 'none' ? 'flex' : 'none';
            });
        }
    </script>
</body>
</html>