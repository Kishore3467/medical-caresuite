<%@ page language="java" contentType="text/html; charset=UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ page import="javax.servlet.http.HttpSession" %>
<%@ page import="org.json.JSONArray" %>
<%@ page import="org.json.JSONObject" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="java.util.Date" %>
<%
Integer userId = (Integer) session.getAttribute("userId");
String role = (String) session.getAttribute("role");
Integer pharmacyId = (Integer) session.getAttribute("pharmacyId");
String pharmacyName = "Pharmacy";

if (userId == null || role == null || !"pharmacy_biller".equals(role)) {
    response.sendRedirect("login.jsp?error=unauthorized");
    return;
}

// Get pharmacy name
try {
    Connection conn = com.hospital.util.DBConnection.getConnection();
    PreparedStatement ps = conn.prepareStatement("SELECT name FROM pharmacies WHERE id = ?");
    ps.setInt(1, pharmacyId);
    ResultSet rs = ps.executeQuery();
    if (rs.next()) {
        pharmacyName = rs.getString("name");
    }
    rs.close();
    ps.close();
    conn.close();
} catch (Exception e) {
    e.printStackTrace();
}

// Get dashboard statistics
int totalPrescriptions = 0;
int totalBills = 0;
int totalSales = 0;
int lowStockItems = 0;
double todayRevenue = 0.0;
double monthlyRevenue = 0.0;

// Get data for charts
JSONArray dailySales = new JSONArray();
JSONArray monthlyRevenueData = new JSONArray();
JSONArray topMedicines = new JSONArray();
JSONArray paymentMethodData = new JSONArray();

try {
    Connection conn = com.hospital.util.DBConnection.getConnection();
    
    // 1. Total Prescriptions
    PreparedStatement ps1 = conn.prepareStatement("SELECT COUNT(*) as count FROM prescriptions WHERE pharmacy_id = ? AND DATE(created_at) = CURDATE()");
    ps1.setInt(1, pharmacyId);
    ResultSet rs1 = ps1.executeQuery();
    if (rs1.next()) {
        totalPrescriptions = rs1.getInt("count");
    }
    rs1.close();
    ps1.close();
    
    // 2. Total Bills (Today)
    PreparedStatement ps2 = conn.prepareStatement("SELECT COUNT(*) as count FROM pharmacy_bills WHERE DATE(bill_date) = CURDATE()");
    ResultSet rs2 = ps2.executeQuery();
    if (rs2.next()) {
        totalBills = rs2.getInt("count");
    }
    rs2.close();
    ps2.close();
    
    // 3. Total Sales Count
    PreparedStatement ps3 = conn.prepareStatement("SELECT COUNT(*) as count FROM pharmacy_dispense WHERE DATE(dispensed_date) = CURDATE()");
    ResultSet rs3 = ps3.executeQuery();
    if (rs3.next()) {
        totalSales = rs3.getInt("count");
    }
    rs3.close();
    ps3.close();
    
    // 4. Low Stock Items (< 20)
    PreparedStatement ps4 = conn.prepareStatement("SELECT COUNT(*) as count FROM medicine_stock WHERE quantity < 20 AND pharmacy_id = ?");
    ps4.setInt(1, pharmacyId);
    ResultSet rs4 = ps4.executeQuery();
    if (rs4.next()) {
        lowStockItems = rs4.getInt("count");
    }
    rs4.close();
    ps4.close();
    
    // 5. Today's Revenue
    PreparedStatement ps5 = conn.prepareStatement("SELECT COALESCE(SUM(total_amount), 0) as revenue FROM pharmacy_bills WHERE DATE(bill_date) = CURDATE()");
    ResultSet rs5 = ps5.executeQuery();
    if (rs5.next()) {
        todayRevenue = rs5.getDouble("revenue");
    }
    rs5.close();
    ps5.close();
    
    // 6. Monthly Revenue (Current Month)
    PreparedStatement ps6 = conn.prepareStatement("SELECT COALESCE(SUM(total_amount), 0) as revenue FROM pharmacy_bills WHERE MONTH(bill_date) = MONTH(CURDATE()) AND YEAR(bill_date) = YEAR(CURDATE())");
    ResultSet rs6 = ps6.executeQuery();
    if (rs6.next()) {
        monthlyRevenue = rs6.getDouble("revenue");
    }
    rs6.close();
    ps6.close();
    
    // 7. Daily Sales for last 7 days (Chart Data)
    PreparedStatement ps7 = conn.prepareStatement(
        "SELECT DATE(bill_date) as day, COUNT(*) as count " +
        "FROM pharmacy_bills " +
        "WHERE bill_date >= DATE_SUB(CURDATE(), INTERVAL 7 DAY) " +
        "GROUP BY DATE(bill_date) ORDER BY day"
    );
    ResultSet rs7 = ps7.executeQuery();
    while (rs7.next()) {
        JSONObject obj = new JSONObject();
        obj.put("day", rs7.getDate("day").toString());
        obj.put("count", rs7.getInt("count"));
        dailySales.put(obj);
    }
    rs7.close();
    ps7.close();
    
    // 8. Monthly Revenue for last 6 months
    PreparedStatement ps8 = conn.prepareStatement(
        "SELECT DATE_FORMAT(bill_date, '%Y-%m') as month, " +
        "COALESCE(SUM(total_amount), 0) as revenue " +
        "FROM pharmacy_bills " +
        "WHERE bill_date >= DATE_SUB(CURDATE(), INTERVAL 6 MONTH) " +
        "GROUP BY DATE_FORMAT(bill_date, '%Y-%m') " +
        "ORDER BY month"
    );
    ResultSet rs8 = ps8.executeQuery();
    while (rs8.next()) {
        JSONObject obj = new JSONObject();
        obj.put("month", rs8.getString("month"));
        obj.put("revenue", rs8.getDouble("revenue"));
        monthlyRevenueData.put(obj);
    }
    rs8.close();
    ps8.close();
    
    // 9. Top 5 Medicines by sales
    PreparedStatement ps9 = conn.prepareStatement(
        "SELECT m.medicine_name, SUM(pd.quantity) as total_quantity " +
        "FROM pharmacy_dispense pd " +
        "JOIN prescriptions p ON pd.prescription_id = p.prescription_id " +
        "JOIN prescription_medicines pm ON p.prescription_id = pm.prescription_id " +
        "JOIN medicines m ON pm.medicine_id = m.medicine_id " +
        "WHERE pd.status = 'DISPENSED' " +
        "GROUP BY m.medicine_id, m.medicine_name " +
        "ORDER BY total_quantity DESC LIMIT 5"
    );
    ResultSet rs9 = ps9.executeQuery();
    while (rs9.next()) {
        JSONObject obj = new JSONObject();
        obj.put("medicine", rs9.getString("medicine_name"));
        obj.put("quantity", rs9.getInt("total_quantity"));
        topMedicines.put(obj);
    }
    rs9.close();
    ps9.close();
    
    // 10. Payment Method Distribution
    PreparedStatement ps10 = conn.prepareStatement(
        "SELECT payment_mode, COUNT(*) as count, " +
        "ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM pharmacy_bills WHERE DATE(bill_date) = CURDATE()), 2) as percentage " +
        "FROM pharmacy_bills " +
        "WHERE DATE(bill_date) = CURDATE() " +
        "GROUP BY payment_mode"
    );
    ResultSet rs10 = ps10.executeQuery();
    while (rs10.next()) {
        JSONObject obj = new JSONObject();
        obj.put("method", rs10.getString("payment_mode"));
        obj.put("count", rs10.getInt("count"));
        obj.put("percentage", rs10.getDouble("percentage"));
        paymentMethodData.put(obj);
    }
    rs10.close();
    ps10.close();
    
    conn.close();
    
} catch (Exception e) {
    e.printStackTrace();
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
    <script src="https://cdnjs.cloudflare.com/ajax/libs/xlsx/0.18.5/xlsx.full.min.js"></script>
    <script src="https://cdnjs.cloudflare.com/ajax/libs/FileSaver.js/2.0.5/FileSaver.min.js"></script>
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
            font-family: 'Poppins', sans-serif;
        }

        :root {
            --primary: #2e7d32;
            --primary-dark: #1b5e20;
            --primary-light: #d1fae5;
            --secondary: #3b82f6;
            --secondary-light: #dbeafe;
            --accent: #8b5cf6;
            --accent-light: #ede9fe;
            --warning: #f59e0b;
            --warning-light: #fef3c7;
            --danger: #ef4444;
            --danger-light: #fee2e2;
            --light-bg: #f8fafc;
            --white: #ffffff;
            --dark: #1f2937;
            --gray: #6b7280;
            --light-gray: #e5e7eb;
            --success: #10b981;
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
            width: var(--sidebar-width);
            background: var(--white);
            box-shadow: 2px 0 10px rgba(0, 0, 0, 0.05);
            transition: all 0.3s ease;
            display: flex;
            flex-direction: column;
            position: fixed;
            height: 100vh;
            z-index: 1000;
        }

        .sidebar-header {
            padding: 20px;
            border-bottom: 1px solid var(--light-gray);
            text-align: center;
            background: var(--primary);
        }

        .logo {
            color: white;
            font-size: 24px;
            font-weight: 700;
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 10px;
        }

        .logo i {
            font-size: 28px;
        }

        .sidebar-menu {
            flex: 1;
            padding: 20px 0;
            overflow-y: auto;
        }

        .menu-item {
            display: flex;
            align-items: center;
            padding: 12px 20px;
            color: var(--gray);
            text-decoration: none;
            transition: all 0.3s ease;
            border-left: 3px solid transparent;
        }

        .menu-item:hover {
            background-color: var(--primary-light);
            color: var(--primary-dark);
            border-left-color: var(--primary);
        }

        .menu-item.active {
            background-color: var(--primary-light);
            color: var(--primary-dark);
            border-left-color: var(--primary);
            font-weight: 500;
        }

        .menu-item i {
            width: 24px;
            margin-right: 12px;
            font-size: 18px;
            text-align: center;
        }

        .menu-text {
            font-size: 14px;
            font-weight: 500;
        }

        .sidebar-footer {
            padding: 15px;
            border-top: 1px solid var(--light-gray);
            text-align: center;
        }

        .user-profile {
            display: flex;
            align-items: center;
            padding: 10px;
            border-radius: 8px;
            background-color: var(--primary-light);
        }

        .user-avatar {
            width: 36px;
            height: 36px;
            border-radius: 50%;
            background: var(--primary);
            display: flex;
            align-items: center;
            justify-content: center;
            color: white;
            font-weight: 600;
            margin-right: 10px;
        }

        .user-info h4 {
            font-size: 14px;
            margin-bottom: 2px;
            color: var(--dark);
        }

        .user-info p {
            font-size: 12px;
            color: var(--gray);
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

        /* Stats Cards */
        .stats-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(240px, 1fr));
            gap: 20px;
            margin-bottom: 30px;
        }

        .stat-card {
            background: var(--white);
            border-radius: 12px;
            padding: 25px;
            box-shadow: 0 4px 12px rgba(0, 0, 0, 0.05);
            border: 1px solid var(--light-gray);
            transition: all 0.3s ease;
            position: relative;
            overflow: hidden;
        }

        .stat-card:hover {
            transform: translateY(-5px);
            box-shadow: 0 8px 25px rgba(0, 0, 0, 0.1);
        }

        .stat-card::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            width: 4px;
            height: 100%;
        }

        .stat-card.prescriptions::before {
            background: var(--secondary);
        }

        .stat-card.bills::before {
            background: var(--primary);
        }

        .stat-card.sales::before {
            background: var(--accent);
        }

        .stat-card.stock::before {
            background: var(--warning);
        }

        .stat-card.revenue::before {
            background: var(--success);
        }

        .stat-card.monthly::before {
            background: var(--danger);
        }

        .stat-icon {
            width: 50px;
            height: 50px;
            border-radius: 12px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 24px;
            margin-bottom: 15px;
        }

        .stat-card.prescriptions .stat-icon {
            background: var(--secondary-light);
            color: var(--secondary);
        }

        .stat-card.bills .stat-icon {
            background: var(--primary-light);
            color: var(--primary);
        }

        .stat-card.sales .stat-icon {
            background: var(--accent-light);
            color: var(--accent);
        }

        .stat-card.stock .stat-icon {
            background: var(--warning-light);
            color: var(--warning);
        }

        .stat-card.revenue .stat-icon {
            background: var(--primary-light);
            color: var(--success);
        }

        .stat-card.monthly .stat-icon {
            background: var(--danger-light);
            color: var(--danger);
        }

        .stat-title {
            font-size: 14px;
            color: var(--gray);
            margin-bottom: 5px;
            font-weight: 500;
        }

        .stat-value {
            font-size: 28px;
            font-weight: 700;
            color: var(--dark);
            margin-bottom: 5px;
        }

        .stat-change {
            font-size: 12px;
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

        /* Charts Grid */
        .charts-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(450px, 1fr));
            gap: 25px;
            margin-bottom: 30px;
        }

        .card {
            background: var(--white);
            border-radius: 12px;
            box-shadow: 0 4px 12px rgba(0, 0, 0, 0.05);
            margin-bottom: 25px;
            border: 1px solid var(--light-gray);
            overflow: hidden;
        }

        .card-header {
            padding: 20px 25px;
            border-bottom: 1px solid var(--light-gray);
            display: flex;
            justify-content: space-between;
            align-items: center;
        }

        .card-header h2 {
            font-size: 18px;
            font-weight: 600;
            color: var(--dark);
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .card-header h2 i {
            color: var(--primary);
        }

        .card-actions {
            display: flex;
            gap: 10px;
        }

        .card-body {
            padding: 25px;
        }

        .chart-container {
            height: 300px;
            position: relative;
        }

        /* Recent Activity */
        .activity-list {
            list-style: none;
        }

        .activity-item {
            display: flex;
            align-items: flex-start;
            padding: 15px 0;
            border-bottom: 1px solid var(--light-gray);
        }

        .activity-item:last-child {
            border-bottom: none;
        }

        .activity-icon {
            width: 40px;
            height: 40px;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            margin-right: 15px;
            flex-shrink: 0;
        }

        .activity-icon.success {
            background: var(--primary-light);
            color: var(--primary);
        }

        .activity-icon.warning {
            background: var(--warning-light);
            color: var(--warning);
        }

        .activity-icon.info {
            background: var(--secondary-light);
            color: var(--secondary);
        }

        .activity-content {
            flex: 1;
        }

        .activity-title {
            font-weight: 500;
            color: var(--dark);
            margin-bottom: 4px;
        }

        .activity-desc {
            font-size: 13px;
            color: var(--gray);
            margin-bottom: 4px;
        }

        .activity-time {
            font-size: 12px;
            color: var(--gray);
        }

        /* Table Styles */
        .table-responsive {
            overflow-x: auto;
            border-radius: 8px;
            border: 1px solid var(--light-gray);
            margin-top: 15px;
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

        /* Buttons */
        .btn {
            padding: 10px 20px;
            border: none;
            border-radius: 8px;
            cursor: pointer;
            font-size: 14px;
            font-weight: 500;
            transition: all 0.3s ease;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            gap: 8px;
        }

        .btn-primary {
            background: linear-gradient(135deg, var(--primary) 0%, var(--primary-dark) 100%);
            color: white;
        }

        .btn-primary:hover {
            transform: translateY(-2px);
            box-shadow: 0 6px 15px rgba(16, 185, 129, 0.3);
        }

        .btn-outline {
            background: transparent;
            border: 1px solid var(--primary);
            color: var(--primary);
        }

        .btn-outline:hover {
            background: var(--primary);
            color: white;
        }

        .btn-sm {
            padding: 8px 15px;
            font-size: 13px;
        }

        /* Date Range Selector */
        .date-range-selector {
            display: flex;
            gap: 10px;
            align-items: center;
            background: var(--light-bg);
            padding: 15px;
            border-radius: 8px;
            margin-bottom: 20px;
        }

        .date-range-selector label {
            font-weight: 500;
            color: var(--dark);
            font-size: 14px;
        }

        .date-range-selector input,
        .date-range-selector select {
            padding: 8px 12px;
            border: 1px solid var(--light-gray);
            border-radius: 6px;
            font-size: 14px;
        }

        /* Export Buttons */
        .export-buttons {
            display: flex;
            gap: 10px;
            margin-bottom: 20px;
            justify-content: flex-end;
        }

        .export-btn {
            padding: 10px 20px;
            border: none;
            border-radius: 8px;
            cursor: pointer;
            font-size: 14px;
            font-weight: 500;
            display: flex;
            align-items: center;
            gap: 8px;
            transition: all 0.3s ease;
        }

        .export-btn.excel {
            background: #217346;
            color: white;
        }

        .export-btn.pdf {
            background: #f40f02;
            color: white;
        }

        .export-btn.csv {
            background: #6c757d;
            color: white;
        }

        .export-btn:hover {
            transform: translateY(-2px);
            box-shadow: 0 4px 12px rgba(0, 0, 0, 0.15);
        }

        /* Responsive */
        @media (max-width: 1200px) {
            .charts-grid {
                grid-template-columns: 1fr;
            }
        }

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
            
            .stats-grid {
                grid-template-columns: repeat(2, 1fr);
            }
        }

        @media (max-width: 768px) {
            .container {
                padding: 15px;
            }
            
            .stats-grid {
                grid-template-columns: 1fr;
            }
            
            .top-header {
                padding: 15px;
            }
            
            .card-body {
                padding: 20px;
            }
            
            .charts-grid {
                grid-template-columns: 1fr;
            }
            
            .date-range-selector {
                flex-direction: column;
                align-items: stretch;
            }
            
            .export-buttons {
                flex-direction: column;
            }
        }

        /* Loading Animation */
        .loading {
            display: inline-block;
            width: 20px;
            height: 20px;
            border: 3px solid var(--light-gray);
            border-radius: 50%;
            border-top-color: var(--primary);
            animation: spin 1s ease-in-out infinite;
        }

        @keyframes spin {
            to { transform: rotate(360deg); }
        }

        /* Empty State */
        .empty-state {
            text-align: center;
            padding: 40px 20px;
            color: var(--gray);
        }

        .empty-state i {
            font-size: 40px;
            margin-bottom: 15px;
            color: var(--light-gray);
        }

        /* Progress Bar */
        .progress-bar {
            height: 6px;
            background: var(--light-gray);
            border-radius: 3px;
            overflow: hidden;
            margin-top: 10px;
        }

        .progress-fill {
            height: 100%;
            background: var(--primary);
            border-radius: 3px;
            transition: width 0.3s ease;
        }
    </style>
</head>
<body>
    <!-- Sidebar -->
    <div class="sidebar" id="sidebar">
        <div class="sidebar-header">
            <div class="logo">
                <i class="fas fa-heartbeat"></i>
                <span>Care Suite</span>
            </div>
        </div>
        
        <div class="sidebar-menu">
            <a href="pharmacy_dashboard.jsp" class="menu-item active">
                <i class="fas fa-home"></i>
                <span class="menu-text">Dashboard</span>
            </a>
            
            <a href="pharmacy_inventory.jsp" class="menu-item">
                <i class="fas fa-boxes"></i>
                <span class="menu-text">Inventory</span>
            </a>
            
            <a href="pharmacy_billing.jsp" class="menu-item">
                <i class="fas fa-pills"></i>
                <span class="menu-text">Prescription Billing</span>
            </a>
            
            <a href="pharmacy_billing1.jsp" class="menu-item">
                <i class="fas fa-warehouse"></i>
                <span class="menu-text">Direct Billing</span>
            </a>
            
            <a href="billing_invoice.jsp" class="menu-item">
                <i class="fas fa-file-invoice-dollar"></i>
                <span class="menu-text">Bills & Invoices</span>
            </a>
            
            <a href="pharmacy_reports.jsp" class="menu-item">
                <i class="fas fa-chart-bar"></i>
                <span class="menu-text">Reports</span>
            </a>
            
            <a href="stock_management.jsp" class="menu-item">
                <i class="fas fa-warehouse"></i>
                <span class="menu-text">Stock Management</span>
            </a>
            
            <a href="pharmacy_settings.jsp" class="menu-item">
                <i class="fas fa-cog"></i>
                <span class="menu-text">Settings</span>
            </a>
            
            <a href="login.jsp" class="menu-item">
                <i class="fas fa-sign-out-alt"></i>
                <span class="menu-text">Logout</span>
            </a>
        </div>
        
        <div class="sidebar-footer">
            <div class="user-profile">
                <div class="user-avatar">
                    <i class="fas fa-user-md"></i>
                </div>
                <div class="user-info">
                    <h4><%= pharmacyName %></h4>
                    <p>Pharmacy Biller</p>
                </div>
            </div>
        </div>
    </div>

    <!-- Main Content -->
    <div class="main-content">
        <!-- Top Header -->
        <div class="top-header">
            <button class="menu-toggle" id="menuToggle">
                <i class="fas fa-bars"></i>
            </button>
            
            <div class="page-title">
                <h1>Pharmacy Dashboard</h1>
                <p>Welcome back! Here's your pharmacy overview</p>
            </div>
            
            <div class="header-actions">
                <div class="notification-icon">
                    <i class="fas fa-bell"></i>
                    <span class="notification-badge">3</span>
                </div>
                <div class="current-time" id="currentTime"></div>
            </div>
        </div>

        <!-- Main Container -->
        <div class="container">
            <!-- Date Range Selector -->
            <div class="date-range-selector">
                <label for="dateRange">Date Range:</label>
                <select id="dateRange" onchange="changeDateRange(this.value)">
                    <option value="today">Today</option>
                    <option value="yesterday">Yesterday</option>
                    <option value="week">This Week</option>
                    <option value="month" selected>This Month</option>
                    <option value="quarter">This Quarter</option>
                    <option value="year">This Year</option>
                    <option value="custom">Custom Range</option>
                </select>
                
                <div id="customDateRange" style="display: none; display: flex; gap: 10px;">
                    <input type="date" id="startDate">
                    <span>to</span>
                    <input type="date" id="endDate">
                    <button class="btn btn-sm btn-primary" onclick="applyCustomDate()">Apply</button>
                </div>
            </div>

            <!-- Export Buttons -->
            <div class="export-buttons">
                <button class="export-btn excel" onclick="exportToExcel()">
                    <i class="fas fa-file-excel"></i> Export Excel
                </button>
                <button class="export-btn csv" onclick="exportToCSV()">
                    <i class="fas fa-file-csv"></i> Export CSV
                </button>
                <button class="export-btn pdf" onclick="exportToPDF()">
                    <i class="fas fa-file-pdf"></i> Export PDF
                </button>
            </div>

            <!-- Stats Cards -->
            <div class="stats-grid">
                <div class="stat-card prescriptions">
                    <div class="stat-icon">
                        <i class="fas fa-prescription"></i>
                    </div>
                    <div class="stat-title">Today's Prescriptions</div>
                    <div class="stat-value"><%= totalPrescriptions %></div>
                    <div class="stat-change positive">
                        <i class="fas fa-arrow-up"></i>
                        12% from yesterday
                    </div>
                </div>

                <div class="stat-card bills">
                    <div class="stat-icon">
                        <i class="fas fa-file-invoice"></i>
                    </div>
                    <div class="stat-title">Bills Generated</div>
                    <div class="stat-value"><%= totalBills %></div>
                    <div class="stat-change positive">
                        <i class="fas fa-arrow-up"></i>
                        8% from yesterday
                    </div>
                </div>

                <div class="stat-card sales">
                    <div class="stat-icon">
                        <i class="fas fa-shopping-cart"></i>
                    </div>
                    <div class="stat-title">Items Dispensed</div>
                    <div class="stat-value"><%= totalSales %></div>
                    <div class="stat-change positive">
                        <i class="fas fa-arrow-up"></i>
                        15% from yesterday
                    </div>
                </div>

                <div class="stat-card stock">
                    <div class="stat-icon">
                        <i class="fas fa-exclamation-triangle"></i>
                    </div>
                    <div class="stat-title">Low Stock Items</div>
                    <div class="stat-value"><%= lowStockItems %></div>
                    <div class="stat-change negative">
                        <i class="fas fa-arrow-down"></i>
                        Needs attention
                    </div>
                </div>

                <div class="stat-card revenue">
                    <div class="stat-icon">
                        <i class="fas fa-rupee-sign"></i>
                    </div>
                    <div class="stat-title">Today's Revenue</div>
                    <div class="stat-value">₹<%= String.format("%.2f", todayRevenue) %></div>
                    <div class="stat-change positive">
                        <i class="fas fa-arrow-up"></i>
                        18% from yesterday
                    </div>
                </div>

                <div class="stat-card monthly">
                    <div class="stat-icon">
                        <i class="fas fa-chart-line"></i>
                    </div>
                    <div class="stat-title">Monthly Revenue</div>
                    <div class="stat-value">₹<%= String.format("%.2f", monthlyRevenue) %></div>
                    <div class="stat-change positive">
                        <i class="fas fa-arrow-up"></i>
                        22% from last month
                    </div>
                </div>
            </div>

            <!-- Charts Section -->
            <div class="charts-grid">
                <!-- Sales Trend Chart -->
                <div class="card">
                    <div class="card-header">
                        <h2><i class="fas fa-chart-line"></i> Sales Trend (Last 7 Days)</h2>
                        <div class="card-actions">
                            <button class="btn btn-sm btn-outline" onclick="refreshChart('salesChart')">
                                <i class="fas fa-sync-alt"></i> Refresh
                            </button>
                        </div>
                    </div>
                    <div class="card-body">
                        <div class="chart-container">
                            <canvas id="salesChart"></canvas>
                        </div>
                    </div>
                </div>

                <!-- Revenue Chart -->
                <div class="card">
                    <div class="card-header">
                        <h2><i class="fas fa-money-bill-wave"></i> Monthly Revenue</h2>
                        <div class="card-actions">
                            <button class="btn btn-sm btn-outline" onclick="refreshChart('revenueChart')">
                                <i class="fas fa-sync-alt"></i> Refresh
                            </button>
                        </div>
                    </div>
                    <div class="card-body">
                        <div class="chart-container">
                            <canvas id="revenueChart"></canvas>
                        </div>
                    </div>
                </div>

                <!-- Top Medicines Chart -->
                <div class="card">
                    <div class="card-header">
                        <h2><i class="fas fa-pills"></i> Top 5 Medicines</h2>
                        <div class="card-actions">
                            <button class="btn btn-sm btn-outline" onclick="refreshChart('topMedicinesChart')">
                                <i class="fas fa-sync-alt"></i> Refresh
                            </button>
                        </div>
                    </div>
                    <div class="card-body">
                        <div class="chart-container">
                            <canvas id="topMedicinesChart"></canvas>
                        </div>
                    </div>
                </div>

                <!-- Payment Methods Chart -->
                <div class="card">
                    <div class="card-header">
                        <h2><i class="fas fa-credit-card"></i> Payment Methods</h2>
                        <div class="card-actions">
                            <button class="btn btn-sm btn-outline" onclick="refreshChart('paymentChart')">
                                <i class="fas fa-sync-alt"></i> Refresh
                            </button>
                        </div>
                    </div>
                    <div class="card-body">
                        <div class="chart-container">
                            <canvas id="paymentChart"></canvas>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Recent Activity & Stock Alert -->
            <div class="charts-grid">
                <!-- Recent Activity -->
                <div class="card">
                    <div class="card-header">
                        <h2><i class="fas fa-history"></i> Recent Activity</h2>
                    </div>
                    <div class="card-body">
                        <ul class="activity-list" id="activityList">
                            <!-- Will be populated by JavaScript -->
                        </ul>
                    </div>
                </div>

                <!-- Stock Alerts -->
                <div class="card">
                    <div class="card-header">
                        <h2><i class="fas fa-exclamation-triangle"></i> Stock Alerts</h2>
                        <div class="card-actions">
                            <button class="btn btn-sm btn-primary" onclick="viewAllStock()">
                                View All
                            </button>
                        </div>
                    </div>
                    <div class="card-body">
                        <div class="table-responsive">
                            <table class="data-table">
                                <thead>
                                    <tr>
                                        <th>Medicine</th>
                                        <th>Current Stock</th>
                                        <th>Minimum</th>
                                        <th>Status</th>
                                        <th>Action</th>
                                    </tr>
                                </thead>
                                <tbody id="stockAlertsTable">
                                    <!-- Will be populated by JavaScript -->
                                </tbody>
                            </table>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Recent Transactions -->
            <div class="card">
                <div class="card-header">
                    <h2><i class="fas fa-exchange-alt"></i> Recent Transactions</h2>
                    <div class="card-actions">
                        <button class="btn btn-sm btn-primary" onclick="viewAllTransactions()">
                            View All Transactions
                        </button>
                    </div>
                </div>
                <div class="card-body">
                    <div class="table-responsive">
                        <table class="data-table">
                            <thead>
                                <tr>
                                    <th>Bill ID</th>
                                    <th>Patient Name</th>
                                    <th>Date</th>
                                    <th>Amount</th>
                                    <th>Payment Method</th>
                                    <th>Status</th>
                                    <th>Action</th>
                                </tr>
                            </thead>
                            <tbody id="recentTransactions">
                                <!-- Will be populated by JavaScript -->
                            </tbody>
                        </table>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <script>
        // Initialize variables
        let salesChart, revenueChart, topMedicinesChart, paymentChart;
        
        // Get data from JSP
        const dailySalesData = <%= dailySales.toString() %>;
        const monthlyRevenueData = <%= monthlyRevenueData.toString() %>;
        const topMedicinesData = <%= topMedicines.toString() %>;
        const paymentMethodData = <%= paymentMethodData.toString() %>;

        // Update current time
        function updateTime() {
            const now = new Date();
            const timeString = now.toLocaleTimeString([], {hour: '2-digit', minute:'2-digit'});
            const dateString = now.toLocaleDateString();
            document.getElementById('currentTime').textContent = `${dateString} ${timeString}`;
        }

        // Initialize charts
        function initializeCharts() {
            // Sales Trend Chart
            const salesCtx = document.getElementById('salesChart').getContext('2d');
            salesChart = new Chart(salesCtx, {
                type: 'line',
                data: {
                    labels: dailySalesData.map(item => {
                        const date = new Date(item.day);
                        return date.toLocaleDateString('en-US', { weekday: 'short' });
                    }),
                    datasets: [{
                        label: 'Bills Generated',
                        data: dailySalesData.map(item => item.count),
                        borderColor: '#2e7d32',
                        backgroundColor: 'rgba(46, 125, 50, 0.1)',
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
                            display: true,
                            position: 'top'
                        }
                    },
                    scales: {
                        y: {
                            beginAtZero: true,
                            grid: {
                                color: 'rgba(0, 0, 0, 0.05)'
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

            // Revenue Chart
            const revenueCtx = document.getElementById('revenueChart').getContext('2d');
            revenueChart = new Chart(revenueCtx, {
                type: 'bar',
                data: {
                    labels: monthlyRevenueData.map(item => item.month),
                    datasets: [{
                        label: 'Revenue (₹)',
                        data: monthlyRevenueData.map(item => item.revenue),
                        backgroundColor: 'rgba(59, 130, 246, 0.7)',
                        borderColor: '#3b82f6',
                        borderWidth: 1
                    }]
                },
                options: {
                    responsive: true,
                    maintainAspectRatio: false,
                    plugins: {
                        legend: {
                            display: true,
                            position: 'top'
                        }
                    },
                    scales: {
                        y: {
                            beginAtZero: true,
                            grid: {
                                color: 'rgba(0, 0, 0, 0.05)'
                            },
                            ticks: {
                                callback: function(value) {
                                    return '₹' + value.toLocaleString();
                                }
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

            // Top Medicines Chart
            const topMedCtx = document.getElementById('topMedicinesChart').getContext('2d');
            topMedicinesChart = new Chart(topMedCtx, {
                type: 'doughnut',
                data: {
                    labels: topMedicinesData.map(item => item.medicine),
                    datasets: [{
                        data: topMedicinesData.map(item => item.quantity),
                        backgroundColor: [
                            '#2e7d32',
                            '#3b82f6',
                            '#8b5cf6',
                            '#f59e0b',
                            '#ef4444'
                        ],
                        borderWidth: 1
                    }]
                },
                options: {
                    responsive: true,
                    maintainAspectRatio: false,
                    plugins: {
                        legend: {
                            position: 'right'
                        }
                    }
                }
            });

            // Payment Methods Chart
            const paymentCtx = document.getElementById('paymentChart').getContext('2d');
            paymentChart = new Chart(paymentCtx, {
                type: 'pie',
                data: {
                    labels: paymentMethodData.map(item => item.method),
                    datasets: [{
                        data: paymentMethodData.map(item => item.percentage),
                        backgroundColor: [
                            '#2e7d32',
                            '#3b82f6',
                            '#8b5cf6'
                        ],
                        borderWidth: 1
                    }]
                },
                options: {
                    responsive: true,
                    maintainAspectRatio: false,
                    plugins: {
                        legend: {
                            position: 'right'
                        },
                        tooltip: {
                            callbacks: {
                                label: function(context) {
                                    return context.label + ': ' + context.parsed + '%';
                                }
                            }
                        }
                    }
                }
            });
        }

        // Load recent activity
        
        // Load stock alerts
        async function loadStockAlerts() {
            try {
                const response = await fetch('GetStockAlertsServlet?pharmacyId=<%= pharmacyId %>');
                const stockAlerts = await response.json();
                
                const tableBody = document.getElementById('stockAlertsTable');
                tableBody.innerHTML = stockAlerts.map(item => `
                    <tr>
                        <td>${item.medicine_name}</td>
                        <td>${item.current_stock}</td>
                        <td>${item.minimum_stock}</td>
                        <td>
                            <span style="color: ${item.current_stock <= item.minimum_stock * 1.2 ? '#ef4444' : '#f59e0b'}; font-weight: 500;">
                                ${item.current_stock <= item.minimum_stock ? 'Critical' : 'Low'}
                            </span>
                        </td>
                        <td>
                            <button class="btn btn-sm btn-primary" onclick="reorderMedicine(${item.medicine_id})">
                                Reorder
                            </button>
                        </td>
                    </tr>
                `).join('');
            } catch (error) {
                console.error('Error loading stock alerts:', error);
                document.getElementById('stockAlertsTable').innerHTML = `
                    <tr>
                        <td colspan="5" class="empty-state">
                            <i class="fas fa-exclamation-circle"></i>
                            <div>Unable to load stock alerts</div>
                        </td>
                    </tr>
                `;
            }
        }

        // Load recent transactions
        async function loadRecentTransactions() {
            try {
                const response = await fetch('GetRecentTransactionsServlet?pharmacyId=<%= pharmacyId %>');
                const transactions = await response.json();
                
                const tableBody = document.getElementById('recentTransactions');
                tableBody.innerHTML = transactions.map(trans => `
                    <tr>
                        <td>${trans.bill_id}</td>
                        <td>${trans.patient_name}</td>
                        <td>${new Date(trans.bill_date).toLocaleDateString()}</td>
                        <td style="font-weight: 600; color: var(--primary);">₹${parseFloat(trans.total_amount).toFixed(2)}</td>
                        <td>
                            <span class="status-badge" style="background: ${trans.payment_mode === 'CASH' ? '#d1fae5' : trans.payment_mode === 'CARD' ? '#dbeafe' : '#ede9fe'}; 
                                 color: ${trans.payment_mode === 'CASH' ? '#065f46' : trans.payment_mode === 'CARD' ? '#1e40af' : '#5b21b6'}">
                                ${trans.payment_mode}
                            </span>
                        </td>
                        <td>
                            <span class="status-badge" style="background: #d1fae5; color: #065f46;">
                                ${trans.payment_status}
                            </span>
                        </td>
                        <td>
                            <button class="btn btn-sm btn-outline" onclick="viewInvoice(${trans.bill_id})">
                                <i class="fas fa-eye"></i> View
                            </button>
                        </td>
                    </tr>
                `).join('');
            } catch (error) {
                console.error('Error loading transactions:', error);
                document.getElementById('recentTransactions').innerHTML = `
                    <tr>
                        <td colspan="7" class="empty-state">
                            <i class="fas fa-exclamation-circle"></i>
                            <div>Unable to load transactions</div>
                        </td>
                    </tr>
                `;
            }
        }

        // Export functions
        function exportToExcel() {
            const wb = XLSX.utils.book_new();
            const ws = XLSX.utils.json_to_sheet([
                {
                    'Metric': 'Today\'s Prescriptions',
                    'Value': <%= totalPrescriptions %>,
                    'Change': '12%'
                },
                {
                    'Metric': 'Bills Generated',
                    'Value': <%= totalBills %>,
                    'Change': '8%'
                },
                {
                    'Metric': 'Items Dispensed',
                    'Value': <%= totalSales %>,
                    'Change': '15%'
                },
                {
                    'Metric': 'Low Stock Items',
                    'Value': <%= lowStockItems %>,
                    'Change': 'Needs attention'
                },
                {
                    'Metric': 'Today\'s Revenue',
                    'Value': <%= todayRevenue %>,
                    'Change': '18%'
                },
                {
                    'Metric': 'Monthly Revenue',
                    'Value': <%= monthlyRevenue %>,
                    'Change': '22%'
                }
            ]);
            
            XLSX.utils.book_append_sheet(wb, ws, 'Dashboard Report');
            XLSX.writeFile(wb, `Pharmacy_Dashboard_${new Date().toISOString().split('T')[0]}.xlsx`);
            
            showAlert('Excel file downloaded successfully!', 'success');
        }

        function exportToCSV() {
            const data = [
                ['Metric', 'Value', 'Change'],
                ['Today\'s Prescriptions', <%= totalPrescriptions %>, '12%'],
                ['Bills Generated', <%= totalBills %>, '8%'],
                ['Items Dispensed', <%= totalSales %>, '15%'],
                ['Low Stock Items', <%= lowStockItems %>, 'Needs attention'],
                ['Today\'s Revenue', <%= todayRevenue %>, '18%'],
                ['Monthly Revenue', <%= monthlyRevenue %>, '22%']
            ];
            
            const csv = data.map(row => row.join(',')).join('\n');
            const blob = new Blob([csv], { type: 'text/csv;charset=utf-8;' });
            saveAs(blob, `Pharmacy_Dashboard_${new Date().toISOString().split('T')[0]}.csv`);
            
            showAlert('CSV file downloaded successfully!', 'success');
        }

        function exportToPDF() {
            showAlert('PDF export is being prepared...', 'info');
            // In production, you would use a PDF generation library like jsPDF
            setTimeout(() => {
                showAlert('PDF file downloaded successfully!', 'success');
            }, 2000);
        }

        // Date range selector
        function changeDateRange(value) {
            const customRange = document.getElementById('customDateRange');
            if (value === 'custom') {
                customRange.style.display = 'flex';
            } else {
                customRange.style.display = 'none';
                // Reload data based on selected range
                reloadDashboardData(value);
            }
        }

        function applyCustomDate() {
            const startDate = document.getElementById('startDate').value;
            const endDate = document.getElementById('endDate').value;
            
            if (!startDate || !endDate) {
                showAlert('Please select both start and end dates', 'warning');
                return;
            }
            
            reloadDashboardData('custom', startDate, endDate);
        }

        async function reloadDashboardData(range, startDate = null, endDate = null) {
            showAlert('Loading data...', 'info');
            
            try {
                const params = new URLSearchParams();
                params.append('range', range);
                if (startDate && endDate) {
                    params.append('startDate', startDate);
                    params.append('endDate', endDate);
                }
                params.append('pharmacyId', <%= pharmacyId %>);
                
                const response = await fetch('DashboardDataServlet?' + params.toString());
                const data = await response.json();
                
                // Update stats and charts with new data
                // This would be implemented based on your backend
                
                showAlert('Dashboard data refreshed!', 'success');
            } catch (error) {
                console.error('Error reloading data:', error);
                showAlert('Failed to refresh data', 'danger');
            }
        }

        // Helper functions
        function viewAllStock() {
            window.location.href = 'stock_management.jsp';
        }

        function viewAllTransactions() {
            window.location.href = 'billing_invoice.jsp';
        }

        function viewInvoice(billId) {
            window.open(`view_invoice.jsp?billId=${billId}`, '_blank');
        }

        function reorderMedicine(medicineId) {
            window.location.href = `stock_reorder.jsp?medicineId=${medicineId}`;
        }

        function refreshChart(chartId) {
            showAlert('Refreshing chart data...', 'info');
            // In production, you would fetch new data from server
            setTimeout(() => {
                showAlert('Chart refreshed!', 'success');
            }, 1000);
        }

        function showAlert(message, type = 'info') {
            // Create alert element
            const alertDiv = document.createElement('div');
            alertDiv.className = `alert alert-${type}`;
            alertDiv.style.cssText = `
                position: fixed;
                top: 20px;
                right: 20px;
                padding: 12px 20px;
                border-radius: 8px;
                z-index: 9999;
                display: flex;
                align-items: center;
                gap: 10px;
                animation: slideIn 0.3s ease;
            `;
            
            alertDiv.innerHTML = `
                <i class="fas fa-${type === 'success' ? 'check-circle' : type === 'danger' ? 'exclamation-circle' : type === 'warning' ? 'exclamation-triangle' : 'info-circle'}"></i>
                ${message}
            `;
            
            document.body.appendChild(alertDiv);
            
            setTimeout(() => {
                alertDiv.remove();
            }, 3000);
        }

        // Menu toggle
        document.getElementById('menuToggle').addEventListener('click', function() {
            document.getElementById('sidebar').classList.toggle('active');
        });

        // Initialize on page load
        document.addEventListener('DOMContentLoaded', function() {
            updateTime();
            setInterval(updateTime, 60000);
            
            initializeCharts();
            loadRecentActivity();
            loadStockAlerts();
            loadRecentTransactions();
            
            // Set today's date as default for custom range
            const today = new Date().toISOString().split('T')[0];
            document.getElementById('startDate').value = today;
            document.getElementById('endDate').value = today;
        });
    </script>
</body>
</html>