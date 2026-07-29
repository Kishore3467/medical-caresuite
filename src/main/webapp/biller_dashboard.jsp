<%@ page isELIgnored="true" %>
<%@ page language="java" contentType="text/html; charset=UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ page import="javax.servlet.http.HttpSession" %>
<%@ page import="org.json.JSONArray" %>
<%@ page import="org.json.JSONObject" %>
<%
Integer userId = (Integer) session.getAttribute("userId");
String role = (String) session.getAttribute("role");
Integer hospitalId = (Integer) session.getAttribute("hospitalId");
Integer pharmacyId = (Integer) session.getAttribute("pharmacyId");
String name = (String) session.getAttribute("name");
System.out.println(pharmacyId);
String pharmacyName = "Pharmacy";
String hospitalName = "";

if (userId == null || role == null || !"pharmacy_biller".equals(role)) {
    response.sendRedirect("login.jsp?error=unauthorized");
    return;
}
%>

<%
// Get pharmacy and hospital details
try {
    Connection c = com.hospital.util.DBConnection.getConnection();
    PreparedStatement ps2 = c.prepareStatement(
        "SELECT p.name AS pharmacy_name, h.name AS hospital_name " +
        "FROM pharmacy_biller_mapping pbm " +
        "JOIN pharmacies p ON pbm.pharmacy_id = p.id " +
        "JOIN hospitals h ON pbm.hospital_id = h.id " +
        "WHERE pbm.user_id = ? AND pbm.status = 'active'"
    );
    ps2.setInt(1, userId);

    ResultSet r2 = ps2.executeQuery();
    if (r2.next()) {
        pharmacyName = r2.getString("pharmacy_name");
        hospitalName = r2.getString("hospital_name");
        session.setAttribute("pharmacyName", pharmacyName);
        session.setAttribute("hospitalName", hospitalName);
    }

    r2.close();
    ps2.close();
    c.close();
} catch (Exception e) {
    e.printStackTrace();
}
%>

<%
// Get dashboard statistics
JSONObject stats = new JSONObject();
JSONArray recentBills = new JSONArray();
JSONArray lowStockMedicines = new JSONArray();
JSONArray dailySales = new JSONArray();

Connection con = null;
PreparedStatement ps = null;
ResultSet rs = null;

try {
    Class.forName("com.mysql.cj.jdbc.Driver");
    con = com.hospital.util.DBConnection.getConnection();
    
    // Get today's date
    java.sql.Date today = new java.sql.Date(System.currentTimeMillis());
    
    // 1. Total Statistics
    String statsQuery = "SELECT " +
                       "(SELECT COUNT(*) FROM pharmacy_bills WHERE pharmacy_id = ?) as total_bills, " +
                       "(SELECT SUM(total_amount) FROM pharmacy_bills WHERE pharmacy_id = ?) as total_revenue, " +
                       "(SELECT COUNT(DISTINCT prescription_id) FROM pharmacy_bills WHERE pharmacy_id = ? AND payment_status = 'PAID') as total_prescriptions, " +
                       "(SELECT SUM(total_amount) FROM pharmacy_bills WHERE pharmacy_id = ? AND DATE(bill_date) = ?) as today_revenue";
    
    ps = con.prepareStatement(statsQuery);
    ps.setInt(1, pharmacyId);
    ps.setInt(2, pharmacyId);
    ps.setInt(3, pharmacyId);
    ps.setInt(4, pharmacyId);
    ps.setDate(5, today);
    
    rs = ps.executeQuery();
    if (rs.next()) {
        stats.put("total_bills", rs.getInt("total_bills"));
        stats.put("total_revenue", rs.getDouble("total_revenue"));
        stats.put("total_prescriptions", rs.getInt("total_prescriptions"));
        stats.put("today_revenue", rs.getDouble("today_revenue"));
    }
    rs.close();
    ps.close();
    
    // 2. Recent Bills (last 10)
    ps = con.prepareStatement(
        "SELECT pb.bill_id, pb.prescription_id, pb.total_amount, pb.payment_mode, " +
        "pb.payment_status, pb.bill_date, " +
        "(SELECT name FROM users WHERE id = (SELECT user_id FROM pharmacists WHERE id = pd.pharmacist_id)) as pharmacist_name " +
        "FROM pharmacy_bills pb " +
        "LEFT JOIN pharmacy_dispense pd ON pb.prescription_id = pd.prescription_id " +
        "WHERE pb.pharmacy_id = ? " +
        "ORDER BY pb.bill_date DESC " +
        "LIMIT 10"
    );
    ps.setInt(1, pharmacyId);
    
    rs = ps.executeQuery();
    while (rs.next()) {
        JSONObject bill = new JSONObject();
        bill.put("bill_id", rs.getInt("bill_id"));
        bill.put("prescription_id", rs.getInt("prescription_id"));
        bill.put("total_amount", rs.getDouble("total_amount"));
        bill.put("payment_mode", rs.getString("payment_mode"));
        bill.put("payment_status", rs.getString("payment_status"));
        bill.put("bill_date", rs.getTimestamp("bill_date").toString());
        bill.put("pharmacist_name", rs.getString("pharmacist_name"));
        recentBills.put(bill);
    }
    rs.close();
    ps.close();
    
    // 3. Low Stock Medicines (less than 10 in stock)
    ps = con.prepareStatement(
        "SELECT m.medicine_id, m.medicine_name, m.category, s.batch_no, s.quantity, s.last_updated " +
        "FROM medicines m " +
        "JOIN medicine_stock s ON m.medicine_id = s.medicine_id " +
        "WHERE m.pharmacy_id = ? AND s.quantity < 10 " +
        "ORDER BY s.quantity ASC " +
        "LIMIT 10"
    );
    ps.setInt(1, pharmacyId);
    
    rs = ps.executeQuery();
    while (rs.next()) {
        JSONObject medicine = new JSONObject();
        medicine.put("medicine_id", rs.getInt("medicine_id"));
        medicine.put("medicine_name", rs.getString("medicine_name"));
        medicine.put("category", rs.getString("category"));
        medicine.put("batch_no", rs.getString("batch_no"));
        medicine.put("quantity", rs.getInt("quantity"));
        medicine.put("last_updated", rs.getTimestamp("last_updated").toString());
        lowStockMedicines.put(medicine);
    }
    rs.close();
    ps.close();
    
    // 4. Last 7 days sales
    ps = con.prepareStatement(
        "SELECT DATE(bill_date) as sale_date, " +
        "COUNT(*) as bill_count, " +
        "SUM(total_amount) as daily_revenue " +
        "FROM pharmacy_bills " +
        "WHERE pharmacy_id = ? AND bill_date >= DATE_SUB(CURDATE(), INTERVAL 7 DAY) " +
        "GROUP BY DATE(bill_date) " +
        "ORDER BY sale_date DESC"
    );
    ps.setInt(1, pharmacyId);
    
    rs = ps.executeQuery();
    while (rs.next()) {
        JSONObject sale = new JSONObject();
        sale.put("date", rs.getDate("sale_date").toString());
        sale.put("bill_count", rs.getInt("bill_count"));
        sale.put("revenue", rs.getDouble("daily_revenue"));
        dailySales.put(sale);
    }
    rs.close();
    ps.close();

} catch (Exception e) {
    e.printStackTrace();
} finally {
    if (rs != null) try { rs.close(); } catch (SQLException e) {}
    if (ps != null) try { ps.close(); } catch (SQLException e) {}
    if (con != null) try { con.close(); } catch (SQLException e) {}
}
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Pharmacy Dashboard - Care Suite</title>
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
    
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
            font-family: 'Poppins', sans-serif;
        }

        :root {
    /* Primary Medical Green */
    --primary: #2e7d32;
    --primary-dark: #1b5e20;
    --primary-light: #4caf50;

    /* Secondary & Info */
    --secondary: #26a69a;     /* Teal */
    --info: #29b6f6;          /* Accent blue */

    /* Backgrounds */
    --light-bg: #f8f9fa;
    --white: #ffffff;

    /* Text & Neutrals */
    --dark: #212529;
    --gray: #6c757d;
    --light-gray: #e9ecef;

    /* Status Colors */
    --danger: #f44336;
    --warning: #ffc107;
    --success: #4caf50;

    /* Layout */
    --sidebar-width: 250px;
}
        body {
            background-color: var(--light-bg);
            color: var(--dark);
            display: flex;
            min-height: 100vh;
        }

        /* Sidebar */
        .sidebar {
            width: 260px;
            background: linear-gradient(180deg, var(--primary-dark) 0%, var(--primary) 100%);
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

        .biller-profile {
            padding: 2rem;
            text-align: center;
            border-bottom: 1px solid rgba(255, 255, 255, 0.15);
        }

        .biller-avatar {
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
            margin-left: var(--sidebar-width);
            transition: margin-left 0.3s ease;
        }

        /* Top Header */
        .top-header {
            background: var(--white);
            padding: 15px 30px;
            box-shadow: 0 2px 10px rgba(0, 0, 0, 0.05);
            display: flex;
            justify-content: space-between;
            align-items: center;
            position: sticky;
            top: 0;
            z-index: 100;
        }

        .page-title h1 {
            font-size: 24px;
            font-weight: 600;
            color: var(--dark);
        }

        .page-title p {
            font-size: 14px;
            color: var(--gray);
            margin-top: 5px;
        }

        .header-actions {
            display: flex;
            align-items: center;
            gap: 15px;
        }

        .notification-icon {
            position: relative;
            color: var(--gray);
            font-size: 20px;
            cursor: pointer;
        }

        .notification-badge {
            position: absolute;
            top: -5px;
            right: -5px;
            background: var(--danger);
            color: white;
            font-size: 10px;
            width: 18px;
            height: 18px;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
        }

        .current-time {
            font-size: 14px;
            color: var(--gray);
            padding: 8px 15px;
            background: var(--light-bg);
            border-radius: 20px;
        }

        .menu-toggle {
            display: none;
            background: none;
            border: none;
            font-size: 24px;
            color: var(--dark);
            cursor: pointer;
        }

        /* Main Container */
        .container {
            padding: 25px;
        }

        /* Welcome Banner */
        .welcome-banner {
            background: linear-gradient(135deg, var(--primary) 0%, var(--primary-dark) 100%);
            color: white;
            padding: 25px;
            border-radius: 12px;
            margin-bottom: 25px;
            display: flex;
            justify-content: space-between;
            align-items: center;
            box-shadow: 0 4px 15px rgba(16, 185, 129, 0.2);
        }

        .welcome-text h2 {
            font-size: 28px;
            margin-bottom: 10px;
            font-weight: 600;
        }

        .welcome-text p {
            opacity: 0.9;
            font-size: 15px;
        }

        .banner-icon {
            font-size: 60px;
            opacity: 0.8;
        }

        /* Stats Cards */
        .stats-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
            gap: 20px;
            margin-bottom: 30px;
        }

        .stat-card {
            background: var(--white);
            border-radius: 12px;
            padding: 25px;
            box-shadow: 0 4px 12px rgba(0, 0, 0, 0.05);
            border: 1px solid var(--light-gray);
            transition: transform 0.3s ease, box-shadow 0.3s ease;
        }

        .stat-card:hover {
            transform: translateY(-5px);
            box-shadow: 0 8px 25px rgba(0, 0, 0, 0.1);
        }

        .stat-card.primary {
            border-top: 4px solid var(--primary);
        }

        .stat-card.success {
            border-top: 4px solid var(--success);
        }

        .stat-card.info {
            border-top: 4px solid var(--info);
        }

        .stat-card.warning {
            border-top: 4px solid var(--warning);
        }

        .stat-header {
            display: flex;
            align-items: center;
            justify-content: space-between;
            margin-bottom: 15px;
        }

        .stat-icon {
            width: 50px;
            height: 50px;
            border-radius: 12px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 22px;
        }

        .stat-icon.primary {
            background: var(--primary-light);
            color: var(--primary);
        }

        .stat-icon.success {
            background: #d1fae5;
            color: var(--success);
        }

        .stat-icon.info {
            background: #dbeafe;
            color: var(--info);
        }

        .stat-icon.warning {
            background: #fef3c7;
            color: var(--warning);
        }

        .stat-title {
            font-size: 14px;
            color: var(--gray);
            font-weight: 500;
            margin-bottom: 5px;
        }

        .stat-value {
            font-size: 28px;
            font-weight: 700;
            color: var(--dark);
            margin-bottom: 10px;
        }

        .stat-change {
            font-size: 13px;
            display: flex;
            align-items: center;
            gap: 5px;
        }

        .stat-change.positive {
            color: var(--success);
        }

        .stat-change.negative {
            color: var(--danger);
        }

        /* Charts and Tables Grid */
        .content-grid {
            display: grid;
            grid-template-columns: 2fr 1fr;
            gap: 25px;
            margin-bottom: 25px;
        }

        @media (max-width: 1200px) {
            .content-grid {
                grid-template-columns: 1fr;
            }
        }

        /* Card Styles */
        .card {
            background: var(--white);
            border-radius: 12px;
            box-shadow: 0 4px 12px rgba(0, 0, 0, 0.05);
            margin-bottom: 25px;
            border: 1px solid var(--light-gray);
            overflow: hidden;
        }

        .card-header {
            background: linear-gradient(135deg, var(--primary) 0%, var(--primary-dark) 100%);
            color: white;
            padding: 18px 25px;
            display: flex;
            align-items: center;
            justify-content: space-between;
        }

        .card-header h2 {
            font-size: 18px;
            font-weight: 600;
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .card-header i {
            font-size: 20px;
        }

        .card-body {
            padding: 25px;
        }

        .view-all {
            color: white;
            text-decoration: none;
            font-size: 13px;
            opacity: 0.8;
            transition: opacity 0.3s ease;
        }

        .view-all:hover {
            opacity: 1;
        }

        /* Tables */
        .table-responsive {
            overflow-x: auto;
            border-radius: 8px;
            border: 1px solid var(--light-gray);
        }

        .data-table {
            width: 100%;
            border-collapse: collapse;
        }

        .data-table thead {
            background: linear-gradient(135deg, var(--primary) 0%, var(--primary-dark) 100%);
            color: white;
        }

        .data-table th {
            padding: 16px 15px;
            text-align: left;
            font-size: 14px;
            font-weight: 500;
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }

        .data-table td {
            padding: 15px;
            border-bottom: 1px solid var(--light-gray);
            font-size: 14px;
            color: var(--dark);
        }

        .data-table tbody tr:hover {
            background-color: var(--primary-light);
        }

        .data-table tbody tr:last-child td {
            border-bottom: none;
        }

        /* Status Badges */
        .status-badge {
            padding: 6px 12px;
            border-radius: 20px;
            font-size: 12px;
            font-weight: 500;
            display: inline-block;
        }

        .status-paid {
            background: #d1fae5;
            color: #065f46;
        }

        .status-pending {
            background: #fef3c7;
            color: #92400e;
        }

        .status-low {
            background: #fee2e2;
            color: #991b1b;
        }

        .status-medium {
            background: #fef3c7;
            color: #92400e;
        }

        .status-high {
            background: #d1fae5;
            color: #065f46;
        }

        /* Chart Container */
        .chart-container {
            height: 300px;
            position: relative;
            margin: 20px 0;
        }

        /* Quick Actions */
        .quick-actions {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 15px;
            margin-top: 25px;
        }

        .action-card {
            background: var(--white);
            border-radius: 10px;
            padding: 20px;
            text-align: center;
            border: 1px solid var(--light-gray);
            transition: all 0.3s ease;
            cursor: pointer;
            text-decoration: none;
            color: inherit;
        }

        .action-card:hover {
            transform: translateY(-5px);
            box-shadow: 0 8px 25px rgba(0, 0, 0, 0.1);
            border-color: var(--primary);
        }

        .action-icon {
            width: 60px;
            height: 60px;
            border-radius: 50%;
            background: var(--primary-light);
            color: var(--primary);
            display: flex;
            align-items: center;
            justify-content: center;
            margin: 0 auto 15px;
            font-size: 24px;
        }

        .action-title {
            font-size: 16px;
            font-weight: 600;
            margin-bottom: 8px;
            color: var(--dark);
        }

        .action-desc {
            font-size: 13px;
            color: var(--gray);
        }

        /* Empty States */
        .empty-state {
            text-align: center;
            padding: 40px 20px;
            color: var(--gray);
        }

        .empty-state i {
            font-size: 50px;
            margin-bottom: 15px;
            color: var(--light-gray);
            opacity: 0.5;
        }

        .empty-state p {
            font-size: 14px;
        }

        /* Responsive */
        @media (max-width: 992px) {
            .sidebar {
                transform: translateX(-100%);
                width: 280px;
            }
            
            .sidebar.active {
                transform: translateX(0);
            }
            
            .main-content {
                margin-left: 0;
            }
            
            .menu-toggle {
                display: block;
            }
            
            .content-grid {
                grid-template-columns: 1fr;
            }
            
            .stats-grid {
                grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            }
        }

        @media (max-width: 768px) {
            .container {
                padding: 15px;
            }
            
            .welcome-banner {
                flex-direction: column;
                text-align: center;
                gap: 20px;
            }
            
            .banner-icon {
                font-size: 40px;
            }
            
            .top-header {
                padding: 15px;
            }
            
            .card-body {
                padding: 20px;
            }
            
            .quick-actions {
                grid-template-columns: 1fr;
            }
        }
    </style>
</head>

<body>
    <!-- Sidebar -->
    <div class="sidebar">
            <div class="sidebar-header">
                <div class="brand">
                    <div class="brand">
                        <img src="uploads/logo.png" alt="CareSuite Logo" style="width: 40px; height: 40px; object-fit: contain;border-radius: 50%;">
                    </div>
                    <span class="brand-text">CareSuite Billing</span>
                </div>
            </div>
            
            <div class="biller-profile">
                <div class="biller-avatar">
                    <i class="fas fa-user-tie"></i>
                </div>
                <h6 class="mb-2 fw-bold"><%= name %></h6>
                <p class="small mb-0 opacity-90"><i class="fas fa-user-tag me-1"></i> Pharmacy Biller</p>
                <p class="small mt-2 mb-0 opacity-75">
                    <i class="fas fa-pharmacy me-1"></i> <%= pharmacyName != null ? pharmacyName : "Pharmacy" %>
                </p>
            </div>
            
            <ul class="nav-menu">
                <li class="nav-item">
                    <a href="biller_dashboard.jsp" class="nav-link active">
                        <i class="fas fa-tachometer-alt nav-icon"></i>
                        <span class="nav-text">Dashboard</span>
                    </a>
                </li>
                <li class="nav-item">
                    <a href="pharmacy_billing.jsp" class="nav-link">
                        <i class="fas fa-pills nav-icon"></i>
                        <span class="nav-text">Prescription Billing</span>
                    </a>
                </li>
                <li class="nav-item">
                    <a href="pharmacy_billing1.jsp" class="nav-link">
                        <i class="fas fa-warehouse nav-icon"></i>
                        <span class="nav-text">Pharmacy Billing</span>
                    </a>
                </li>
                <li class="nav-item">
                    <a href="billing_reports.jsp" class="nav-link">
                        <i class="fas fa-chart-bar nav-icon"></i>
                        <span class="nav-text">Reports</span>
                    </a>
                </li>
                <li class="nav-item">
                    <a href="biller_profile.jsp" class="nav-link">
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
            <button class="menu-toggle" id="menuToggle">
                <i class="fas fa-bars"></i>
            </button>
            
            <div class="page-title">
                <h1>Pharmacy Biller Dashboard</h1>
                <p>Welcome back! Here's your pharmacy overview</p>
            </div>
            
            <div class="header-actions">
                <div class="notification-icon">
                    <i class="fas fa-bell"></i>
                    <span class="notification-badge"><%= lowStockMedicines.length() %></span>
                </div>
                <div class="current-time" id="currentTime"></div>
            </div>
        </div>

        <!-- Main Container -->
        <div class="container">
            <!-- Welcome Banner -->
            <div class="welcome-banner">
                <div class="welcome-text">
                    <h2>Welcome, Pharmacy Biller!</h2>
                    <p><%= pharmacyName %> at <%= hospitalName %></p>
                    <p style="margin-top: 10px; font-size: 14px;">
                        <i class="fas fa-calendar-alt"></i> <%= new java.util.Date().toString() %>
                    </p>
                </div>
                <div class="banner-icon">
                    <i class="fas fa-clipboard-check"></i>
                </div>
            </div>

            <!-- Stats Cards -->
            <div class="stats-grid">
                <div class="stat-card primary">
                    <div class="stat-header">
                        <div>
                            <div class="stat-title">Today's Revenue</div>
                            <div class="stat-value">₹<%= String.format("%.2f", stats.optDouble("today_revenue", 0)) %></div>
                            <div class="stat-change positive">
                                <i class="fas fa-arrow-up"></i>
                                Processed today
                            </div>
                        </div>
                        <div class="stat-icon primary">
                            <i class="fas fa-rupee-sign"></i>
                        </div>
                    </div>
                </div>

                <div class="stat-card success">
                    <div class="stat-header">
                        <div>
                            <div class="stat-title">Total Revenue</div>
                            <div class="stat-value">₹<%= String.format("%.2f", stats.optDouble("total_revenue", 0)) %></div>
                            <div class="stat-change positive">
                                <i class="fas fa-chart-line"></i>
                                All time sales
                            </div>
                        </div>
                        <div class="stat-icon success">
                            <i class="fas fa-chart-bar"></i>
                        </div>
                    </div>
                </div>

                <div class="stat-card info">
                    <div class="stat-header">
                        <div>
                            <div class="stat-title">Total Bills</div>
                            <div class="stat-value"><%= stats.optInt("total_bills", 0) %></div>
                            <div class="stat-change positive">
                                <i class="fas fa-file-invoice"></i>
                                Processed bills
                            </div>
                        </div>
                        <div class="stat-icon info">
                            <i class="fas fa-receipt"></i>
                        </div>
                    </div>
                </div>

                <div class="stat-card warning">
                    <div class="stat-header">
                        <div>
                            <div class="stat-title">Prescriptions</div>
                            <div class="stat-value"><%= stats.optInt("total_prescriptions", 0) %></div>
                            <div class="stat-change positive">
                                <i class="fas fa-prescription"></i>
                                Dispensed
                            </div>
                        </div>
                        <div class="stat-icon warning">
                            <i class="fas fa-prescription-bottle-alt"></i>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Charts and Tables Grid -->
            <div class="content-grid">
                <!-- Left Column: Charts and Recent Bills -->
                <div>
                    <!-- Sales Chart -->
                    <div class="card">
                        <div class="card-header">
                            <h2><i class="fas fa-chart-line"></i> Sales Overview (Last 7 Days)</h2>
                        </div>
                        <div class="card-body">
                            <div class="chart-container">
                                <canvas id="salesChart"></canvas>
                            </div>
                        </div>
                    </div>

                    <!-- Recent Bills -->
                    <div class="card">
                        <div class="card-header">
                            <h2><i class="fas fa-history"></i> Recent Bills</h2>
                            <a href="billing_invoice.jsp" class="view-all">View All</a>
                        </div>
                        <div class="card-body">
                            <% if (recentBills.length() > 0) { %>
                                <div class="table-responsive">
                                    <table class="data-table">
                                        <thead>
                                            <tr>
                                                <th>Bill ID</th>
                                                <th>Prescription ID</th>
                                                <th>Amount</th>
                                                <th>Payment</th>
                                                <th>Status</th>
                                                <th>Date</th>
                                            </tr>
                                        </thead>
                                        <tbody>
                                            <% for (int i = 0; i < recentBills.length(); i++) { 
                                                JSONObject bill = recentBills.getJSONObject(i);
                                            %>
                                            <tr>
                                                <td><strong>#<%= bill.getInt("bill_id") %></strong></td>
                                                <td><%= bill.getInt("prescription_id") %></td>
                                                <td style="font-weight: 600; color: var(--primary-dark);">
                                                    ₹<%= String.format("%.2f", bill.getDouble("total_amount")) %>
                                                </td>
                                                <td><%= bill.getString("payment_mode") %></td>
                                                <td>
                                                    <span class="status-badge <%= bill.getString("payment_status").equals("PAID") ? "status-paid" : "status-pending" %>">
                                                        <%= bill.getString("payment_status") %>
                                                    </span>
                                                </td>
                                                <td><%= bill.getString("bill_date").substring(0, 16) %></td>
                                            </tr>
                                            <% } %>
                                        </tbody>
                                    </table>
                                </div>
                            <% } else { %>
                                <div class="empty-state">
                                    <i class="fas fa-receipt"></i>
                                    <p>No bills found. Start processing prescriptions!</p>
                                </div>
                            <% } %>
                        </div>
                    </div>
                </div>

                <!-- Right Column: Low Stock and Quick Actions -->
                <div>
                    <!-- Low Stock Alert -->
                    <div class="card">
                        <div class="card-header">
                            <h2><i class="fas fa-exclamation-triangle"></i> Low Stock Alert</h2>
                            <span class="notification-badge" style="position: static;"><%= lowStockMedicines.length() %></span>
                        </div>
                        <div class="card-body">
                            <% if (lowStockMedicines.length() > 0) { %>
                                <div class="table-responsive">
                                    <table class="data-table">
                                        <thead>
                                            <tr>
                                                <th>Medicine</th>
                                                <th>Category</th>
                                                <th>Stock</th>
                                                <th>Batch</th>
                                            </tr>
                                        </thead>
                                        <tbody>
                                            <% for (int i = 0; i < lowStockMedicines.length(); i++) { 
                                                JSONObject medicine = lowStockMedicines.getJSONObject(i);
                                                String stockClass = "";
                                                if (medicine.getInt("quantity") < 5) {
                                                    stockClass = "status-low";
                                                } else if (medicine.getInt("quantity") < 10) {
                                                    stockClass = "status-medium";
                                                } else {
                                                    stockClass = "status-high";
                                                }
                                            %>
                                            <tr>
                                                <td><strong><%= medicine.getString("medicine_name") %></strong></td>
                                                <td><%= medicine.getString("category") %></td>
                                                <td>
                                                    <span class="status-badge <%= stockClass %>">
                                                        <%= medicine.getInt("quantity") %> units
                                                    </span>
                                                </td>
                                                <td><%= medicine.getString("batch_no") %></td>
                                            </tr>
                                            <% } %>
                                        </tbody>
                                    </table>
                                </div>
                            <% } else { %>
                                <div class="empty-state">
                                    <i class="fas fa-check-circle"></i>
                                    <p>All medicines are sufficiently stocked!</p>
                                </div>
                            <% } %>
                        </div>
                    </div>

                    <!-- Quick Actions -->
                    <div class="card">
                        <div class="card-header">
                            <h2><i class="fas fa-bolt"></i> Quick Actions</h2>
                        </div>
                        <div class="card-body">
                            <div class="quick-actions">
                                <a href="pharmacy_billing1.jsp" class="action-card">
                                    <div class="action-icon">
                                        <i class="fas fa-cash-register"></i>
                                    </div>
                                    <div class="action-title">New Sale</div>
                                    <div class="action-desc">Process direct medicine sales</div>
                                </a>
                                
                                <a href="pharmacy_billing.jsp" class="action-card">
                                    <div class="action-icon">
                                        <i class="fas fa-prescription"></i>
                                    </div>
                                    <div class="action-title">Process Prescription</div>
                                    <div class="action-desc">Bill from prescriptions</div>
                                </a>
                                
                                <a href="billing_reports.jsp" class="action-card">
                                    <div class="action-icon">
                                        <i class="fas fa-chart-pie"></i>
                                    </div>
                                    <div class="action-title">Generate Report</div>
                                    <div class="action-desc">Create sales reports</div>
                                </a>
                                
                                <a href="settings.jsp" class="action-card">
                                    <div class="action-icon">
                                        <i class="fas fa-cog"></i>
                                    </div>
                                    <div class="action-title">Settings</div>
                                    <div class="action-desc">Configure preferences</div>
                                </a>
                            </div>
                        </div>
                    </div>

                    <!-- Payment Methods Summary -->
                    <div class="card">
                        <div class="card-header">
                            <h2><i class="fas fa-credit-card"></i> Payment Methods</h2>
                        </div>
                        <div class="card-body">
                            <div style="display: grid; grid-template-columns: repeat(2, 1fr); gap: 15px;">
                                <div style="text-align: center; padding: 15px; background: var(--primary-light); border-radius: 8px;">
                                    <div style="font-size: 24px; color: var(--primary);">
                                        <i class="fas fa-money-bill-wave"></i>
                                    </div>
                                    <div style="font-weight: 600; margin-top: 10px;">Cash</div>
                                    <div style="font-size: 12px; color: var(--gray);">Most Used</div>
                                </div>
                                <div style="text-align: center; padding: 15px; background: #f8fafc; border-radius: 8px;">
                                    <div style="font-size: 24px; color: var(--secondary);">
                                        <i class="fas fa-mobile-alt"></i>
                                    </div>
                                    <div style="font-weight: 600; margin-top: 10px;">UPI/Online</div>
                                    <div style="font-size: 12px; color: var(--gray);">Increasing</div>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <script>
        // Menu toggle
        document.getElementById('menuToggle').addEventListener('click', function() {
            document.getElementById('sidebar').classList.toggle('active');
        });

        // Update current time
        function updateTime() {
            const now = new Date();
            const timeString = now.toLocaleTimeString([], {hour: '2-digit', minute:'2-digit'});
            const dateString = now.toLocaleDateString('en-US', { 
                weekday: 'long', 
                year: 'numeric', 
                month: 'long', 
                day: 'numeric' 
            });
            document.getElementById('currentTime').innerHTML = `
                <i class="fas fa-clock"></i> ${dateString} ${timeString}
            `;
        }

        // Initialize time
        updateTime();
        setInterval(updateTime, 60000);

        // Sales Chart
        const dailySalesData = <%= dailySales.toString() %>;
        const dates = [];
        const revenues = [];
        const billCounts = [];

        // Reverse to show chronological order
        for (let i = Math.min(dailySalesData.length - 1, 6); i >= 0; i--) {
            const sale = dailySalesData[i];
            dates.push(new Date(sale.date).toLocaleDateString('en-US', { weekday: 'short' }));
            revenues.push(sale.revenue || 0);
            billCounts.push(sale.bill_count || 0);
        }

        // If no data, show last 7 days with zeros
        if (dates.length === 0) {
            for (let i = 6; i >= 0; i--) {
                const date = new Date();
                date.setDate(date.getDate() - i);
                dates.push(date.toLocaleDateString('en-US', { weekday: 'short' }));
                revenues.push(0);
                billCounts.push(0);
            }
        }

        const ctx = document.getElementById('salesChart').getContext('2d');
        const salesChart = new Chart(ctx, {
            type: 'line',
            data: {
                labels: dates,
                datasets: [
                    {
                        label: 'Revenue (₹)',
                        data: revenues,
                        borderColor: 'rgb(16, 185, 129)',
                        backgroundColor: 'rgba(16, 185, 129, 0.1)',
                        borderWidth: 3,
                        fill: true,
                        tension: 0.4,
                        yAxisID: 'y'
                    },
                    {
                        label: 'Number of Bills',
                        data: billCounts,
                        borderColor: 'rgb(59, 130, 246)',
                        backgroundColor: 'rgba(59, 130, 246, 0.1)',
                        borderWidth: 2,
                        fill: true,
                        tension: 0.4,
                        yAxisID: 'y1'
                    }
                ]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                interaction: {
                    mode: 'index',
                    intersect: false,
                },
                scales: {
                    x: {
                        grid: {
                            display: false
                        }
                    },
                    y: {
                        type: 'linear',
                        display: true,
                        position: 'left',
                        title: {
                            display: true,
                            text: 'Revenue (₹)'
                        },
                        grid: {
                            drawBorder: false
                        },
                        ticks: {
                            callback: function(value) {
                                return '₹' + value;
                            }
                        }
                    },
                    y1: {
                        type: 'linear',
                        display: true,
                        position: 'right',
                        title: {
                            display: true,
                            text: 'Number of Bills'
                        },
                        grid: {
                            drawOnChartArea: false,
                        },
                        ticks: {
                            precision: 0
                        }
                    }
                },
                plugins: {
                    legend: {
                        position: 'top',
                    },
                    tooltip: {
                        callbacks: {
                            label: function(context) {
                                let label = context.dataset.label || '';
                                if (label) {
                                    label += ': ';
                                }
                                if (context.datasetIndex === 0) {
                                    label += '₹' + context.parsed.y.toFixed(2);
                                } else {
                                    label += context.parsed.y + ' bills';
                                }
                                return label;
                            }
                        }
                    }
                }
            }
        });

        // Notification click
        document.querySelector('.notification-icon').addEventListener('click', function() {
            alert('You have <%= lowStockMedicines.length() %> low stock items. Check the Low Stock Alert section.');
        });

        // Add animation to stat cards on load
        document.addEventListener('DOMContentLoaded', function() {
            const statCards = document.querySelectorAll('.stat-card');
            statCards.forEach((card, index) => {
                setTimeout(() => {
                    card.style.opacity = '0';
                    card.style.transform = 'translateY(20px)';
                    card.style.transition = 'all 0.5s ease';
                    
                    setTimeout(() => {
                        card.style.opacity = '1';
                        card.style.transform = 'translateY(0)';
                    }, 100);
                }, index * 100);
            });
        });
    </script>
</body>
</html>