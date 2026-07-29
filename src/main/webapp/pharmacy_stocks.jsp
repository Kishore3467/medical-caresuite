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
    
    List<Map<String, Object>> stockList = new ArrayList<>();
    Map<Integer, String> medicineNames = new HashMap<>();
    Set<String> categories = new TreeSet<>();
    
    String searchQuery = request.getParameter("search");
    String categoryFilter = request.getParameter("category");
    String lowStock = request.getParameter("low_stock");
    String medicineFilter = request.getParameter("medicine_id");
    
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        conn = DriverManager.getConnection(
            "jdbc:mysql://findmyflat-db-poc.mysql.database.azure.com:3306/mediconnect?useSSL=true&requireSSL=true&verifyServerCertificate=false&allowPublicKeyRetrieval=true", 
            "fmfadmin", 
            "@Azure#2025Db!"
        );
        
        // Get pharmacy_id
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
        }
        
        if (pharmacyId != null) {
            // Get medicine names and categories
            String medicineQuery = "SELECT medicine_id, medicine_name, category FROM medicines " +
                                  "WHERE pharmacy_id = ? AND status = 'ACTIVE' " +
                                  "ORDER BY medicine_name";
            pstmt = conn.prepareStatement(medicineQuery);
            pstmt.setInt(1, pharmacyId);
            rs = pstmt.executeQuery();
            
            while (rs.next()) {
                int medId = rs.getInt("medicine_id");
                String medName = rs.getString("medicine_name");
                String category = rs.getString("category");
                
                medicineNames.put(medId, medName);
                if (category != null) {
                    categories.add(category);
                }
            }
            
            // Get stock data with medicine details
            StringBuilder stockQuery = new StringBuilder(
                "SELECT s.stock_id, s.medicine_id, m.medicine_name, m.category, " +
                "s.batch_no, s.quantity, s.last_updated " +
                "FROM medicine_stock s " +
                "JOIN medicines m ON s.medicine_id = m.medicine_id " +
                "WHERE m.pharmacy_id = ? "
            );
            
            List<String> conditions = new ArrayList<>();
            List<Object> parameters = new ArrayList<>();
            parameters.add(pharmacyId);
            
            if (searchQuery != null && !searchQuery.trim().isEmpty()) {
                conditions.add("(m.medicine_name LIKE ? OR s.batch_no LIKE ?)");
                parameters.add("%" + searchQuery + "%");
                parameters.add("%" + searchQuery + "%");
            }
            
            if (categoryFilter != null && !categoryFilter.isEmpty() && !categoryFilter.equals("all")) {
                conditions.add("m.category = ?");
                parameters.add(categoryFilter);
            }
            
            if (medicineFilter != null && !medicineFilter.isEmpty() && !medicineFilter.equals("all")) {
                conditions.add("s.medicine_id = ?");
                parameters.add(Integer.parseInt(medicineFilter));
            }
            
            if ("true".equals(lowStock)) {
                conditions.add("s.quantity < 20");
            }
            
            if (!conditions.isEmpty()) {
                stockQuery.append(" AND ").append(String.join(" AND ", conditions));
            }
            
            stockQuery.append(" ORDER BY s.last_updated DESC, m.medicine_name");
            
            pstmt = conn.prepareStatement(stockQuery.toString());
            for (int i = 0; i < parameters.size(); i++) {
                pstmt.setObject(i + 1, parameters.get(i));
            }
            
            rs = pstmt.executeQuery();
            
            SimpleDateFormat sdf = new SimpleDateFormat("MMM dd, yyyy HH:mm");
            
            while (rs.next()) {
                Map<String, Object> stock = new HashMap<>();
                stock.put("stock_id", rs.getInt("stock_id"));
                stock.put("medicine_id", rs.getInt("medicine_id"));
                stock.put("medicine_name", rs.getString("medicine_name"));
                stock.put("category", rs.getString("category"));
                stock.put("batch_no", rs.getString("batch_no"));
                stock.put("quantity", rs.getInt("quantity"));
                
                Timestamp lastUpdated = rs.getTimestamp("last_updated");
                stock.put("last_updated", sdf.format(lastUpdated));
                
                stockList.add(stock);
            }
        }
        
    } catch (Exception e) {
        e.printStackTrace();
        request.setAttribute("error", "Database error: " + e.getMessage());
    } finally {
        try { if (rs != null) rs.close(); } catch (Exception e) {}
        try { if (pstmt != null) pstmt.close(); } catch (Exception e) {}
        try { if (conn != null) conn.close(); } catch (Exception e) {}
    }
    
    // Calculate statistics
    int totalStockItems = stockList.size();
    int lowStockCount = 0;
    int totalQuantity = 0;
    
    for (Map<String, Object> stock : stockList) {
        int qty = (Integer) stock.get("quantity");
        totalQuantity += qty;
        
        if (qty < 20) {
            lowStockCount++;
        }
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Stock Management | CareSuite Pharmacy</title>
    
    <!-- Bootstrap CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/css/bootstrap.min.css" rel="stylesheet">
    <!-- Font Awesome -->
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    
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
    --medium-gray:#4b8a4f;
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

        /* Search and Filter */
        .filters-container {
            background: white;
            border-radius: var(--card-radius);
            padding: 1.5rem;
            margin-bottom: 2rem;
            box-shadow: var(--shadow);
            border: 1px solid var(--medium-gray);
        }

        .filters-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 1rem;
            align-items: end;
        }

        .filter-group {
            display: flex;
            flex-direction: column;
            gap: 0.5rem;
        }

        .filter-label {
            font-size: 0.875rem;
            font-weight: 600;
            color: var(--text-dark);
        }

        .search-box {
            position: relative;
        }

        .search-box i {
            position: absolute;
            left: 1rem;
            top: 50%;
            transform: translateY(-50%);
            color: var(--dark-gray);
        }

        .search-box input,
        .filter-group select {
            width: 100%;
            padding: 0.75rem 1rem 0.75rem 2.5rem;
            border: 2px solid var(--medium-gray);
            border-radius: 10px;
            font-size: 0.95rem;
            transition: var(--transition);
            background: white;
        }

        .search-box input:focus,
        .filter-group select:focus {
            outline: none;
            border-color: var(--primary-color);
            box-shadow: 0 0 0 3px rgba(59, 130, 246, 0.15);
        }

        /* Stats Cards */
        .stats-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 1.5rem;
            margin-bottom: 2rem;
        }

        .stat-card {
            background: white;
            border-radius: var(--card-radius);
            padding: 1.5rem;
            box-shadow: var(--shadow);
            border-top: 6px solid;
            transition: var(--transition);
        }

        .stat-card:hover {
            transform: translateY(-5px);
            box-shadow: var(--shadow-lg);
        }

        .stat-card.stock { border-top-color: var(--primary-color); }
        .stat-card.quantity { border-top-color: var(--secondary-color); }
        .stat-card.low-stock { border-top-color: var(--warning-color); }

        .stat-icon {
            width: 48px;
            height: 48px;
            border-radius: 12px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1.25rem;
            margin-bottom: 1rem;
        }

        .stat-card.stock .stat-icon { background: var(--primary-light); color: var(--primary-color); }
        .stat-card.quantity .stat-icon { background: #D1FAE5; color: var(--secondary-color); }
        .stat-card.low-stock .stat-icon { background: #FEF3C7; color: var(--warning-color); }

        .stat-number {
            font-size: 2rem;
            font-weight: 800;
            color: var(--text-dark);
            margin-bottom: 0.25rem;
        }

        .stat-label {
            font-size: 0.875rem;
            color: var(--dark-gray);
            font-weight: 600;
        }

        /* Stock Table */
        .table-container {
            background: white;
            border-radius: var(--card-radius);
            box-shadow: var(--shadow-lg);
            overflow: hidden;
            border: 1px solid var(--medium-gray);
        }

        .table-header {
            padding: 1.5rem;
            border-bottom: 1px solid var(--medium-gray);
            display: flex;
            justify-content: space-between;
            align-items: center;
            background: var(--light-gray);
        }

        .table-header h3 {
            font-size: 1.25rem;
            font-weight: 700;
            color: var(--primary-dark);
            margin: 0;
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .stock-table {
            width: 100%;
            border-collapse: collapse;
            min-width: 800px;
        }

        .stock-table thead {
            background: linear-gradient(135deg, var(--primary-light), #E0F2FE);
        }

        .stock-table th {
            padding: 1rem 1.25rem;
            text-align: left;
            font-weight: 600;
            color: var(--primary-dark);
            font-size: 0.875rem;
            text-transform: uppercase;
            letter-spacing: 0.5px;
            border-bottom: 2px solid var(--primary-color);
        }

        .stock-table td {
            padding: 1rem 1.25rem;
            border-bottom: 1px solid var(--medium-gray);
            vertical-align: middle;
        }

        .stock-table tbody tr {
            transition: var(--transition);
        }

        .stock-table tbody tr:hover {
            background: var(--light-gray);
        }

        /* Medicine Info */
        .medicine-info {
            display: flex;
            flex-direction: column;
        }

        .medicine-name {
            font-weight: 600;
            color: var(--text-dark);
            margin-bottom: 0.25rem;
        }

        .medicine-category {
            font-size: 0.85rem;
            color: var(--dark-gray);
        }

        /* Batch Badge */
        .batch-badge {
            background: var(--primary-light);
            color: var(--primary-color);
            padding: 0.4rem 0.8rem;
            border-radius: 20px;
            font-size: 0.85rem;
            font-weight: 600;
            font-family: 'Courier New', monospace;
            display: inline-block;
        }

        /* Quantity Badge */
        .quantity-badge {
            padding: 0.5rem 0.75rem;
            border-radius: 20px;
            font-weight: 600;
            font-size: 0.875rem;
            display: inline-block;
            min-width: 80px;
            text-align: center;
        }

        .quantity-low {
            background: #FFEBEE;
            color: var(--danger-color);
            border: 1px solid #FFCDD2;
        }

        .quantity-medium {
            background: #FFF3E0;
            color: var(--warning-color);
            border: 1px solid #FFE0B2;
        }

        .quantity-good {
            background: #E8F5E9;
            color: var(--secondary-color);
            border: 1px solid #C8E6C9;
        }

        /* Action Buttons */
        .action-cells {
            display: flex;
            gap: 0.5rem;
        }

        .action-btn {
            width: 36px;
            height: 36px;
            border-radius: 8px;
            border: none;
            display: flex;
            align-items: center;
            justify-content: center;
            cursor: pointer;
            transition: var(--transition);
            font-size: 0.9rem;
            background: var(--light-gray);
            color: var(--dark-gray);
        }

        .action-btn:hover {
            transform: translateY(-2px);
            box-shadow: var(--shadow);
        }

        .btn-add {
            background: #E8F5E9;
            color: var(--secondary-color);
        }

        .btn-add:hover {
            background: var(--secondary-color);
            color: white;
        }

        .btn-edit {
            background: #E3F2FD;
            color: var(--primary-color);
        }

        .btn-edit:hover {
            background: var(--primary-color);
            color: white;
        }

        .btn-delete {
            background: #FFEBEE;
            color: var(--danger-color);
        }

        .btn-delete:hover {
            background: var(--danger-color);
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
            cursor: pointer;
            text-decoration: none;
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

        .btn-secondary {
            background: white;
            color: var(--dark-gray);
            border: 2px solid var(--medium-gray);
        }

        .btn-secondary:hover {
            background: var(--light-gray);
            color: var(--text-dark);
            border-color: var(--medium-gray);
        }

        .btn-warning {
            background: linear-gradient(135deg, var(--warning-color), #F59E0B);
            color: white;
        }

        .btn-warning:hover {
            background: linear-gradient(135deg, #F59E0B, #D97706);
            color: white;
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

        .alert-info {
            background: #DBEAFE;
            color: #1E40AF;
            border-left: 4px solid var(--primary-color);
        }

        /* Empty State */
        .empty-state {
            text-align: center;
            padding: 3rem 2rem;
            color: var(--dark-gray);
        }

        .empty-state i {
            font-size: 3rem;
            margin-bottom: 1rem;
            color: var(--primary-light);
        }

        .empty-state h4 {
            font-size: 1.25rem;
            color: var(--text-dark);
            margin-bottom: 0.5rem;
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
            
            .filters-grid {
                grid-template-columns: 1fr;
            }
            
            .stats-grid {
                grid-template-columns: 1fr;
            }
            
            .table-header {
                flex-direction: column;
                gap: 1rem;
                text-align: center;
            }
            
            .table-container {
                overflow-x: auto;
            }
        }

        @media (max-width: 576px) {
            .header-actions {
                width: 100%;
                justify-content: flex-end;
            }
            
            .action-cells {
                flex-wrap: wrap;
                justify-content: center;
            }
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
                    <a href="pharmacy_dashboard.jsp" class="nav-link">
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
                    <a href="pharmacy_stocks.jsp" class="nav-link active">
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
                    <h1><i class="fas fa-boxes me-2 text-primary"></i>Stock Management</h1>
                    <p><i class="fas fa-list me-1"></i> Manage medicine stock levels and inventory</p>
                </div>
                <div class="header-actions">
                    <a href="pharmacy-dashboard.jsp" class="btn btn-secondary">
                        <i class="fas fa-arrow-left"></i> Dashboard
                    </a>
                    <button class="btn btn-primary" onclick="openAddStockModal()">
                        <i class="fas fa-plus-circle"></i> Add Stock
                    </button>
                </div>
            </div>

            <!-- Alerts -->
            <% if (request.getAttribute("success") != null) { %>
                <div class="alert alert-success">
                    <i class="fas fa-check-circle"></i>
                    <strong>Success!</strong> <%= request.getAttribute("success") %>
                </div>
            <% } %>
            
            <% if (request.getAttribute("error") != null) { %>
                <div class="alert alert-danger">
                    <i class="fas fa-exclamation-circle"></i>
                    <strong>Error!</strong> <%= request.getAttribute("error") %>
                </div>
            <% } %>
            
            <% if (lowStockCount > 0) { %>
                <div class="alert alert-warning">
                    <i class="fas fa-exclamation-triangle"></i>
                    <strong>Low Stock Alert:</strong> <%= lowStockCount %> medicines have less than 20 units in stock.
                    <button class="btn btn-warning btn-sm ms-3" onclick="showLowStock()">
                        <i class="fas fa-eye me-1"></i> View Low Stock
                    </button>
                </div>
            <% } %>

            <!-- Filters -->
            <div class="filters-container">
                <form method="GET" action="pharmacy_stocks.jsp" class="filters-grid">
                    <div class="filter-group">
                        <label class="filter-label">Search</label>
                        <div class="search-box">
                            <i class="fas fa-search"></i>
                            <input type="text" name="search" placeholder="Search medicine or batch..." 
                                   value="<%= searchQuery != null ? searchQuery : "" %>">
                        </div>
                    </div>
                    
                    <div class="filter-group">
                        <label class="filter-label">Category</label>
                        <select name="category" onchange="this.form.submit()">
                            <option value="all">All Categories</option>
                            <% for (String cat : categories) { %>
                            <option value="<%= cat %>" <%= cat.equals(categoryFilter) ? "selected" : "" %>>
                                <%= cat %>
                            </option>
                            <% } %>
                        </select>
                    </div>
                    
                    <div class="filter-group">
                        <label class="filter-label">Medicine</label>
                        <select name="medicine_id" onchange="this.form.submit()">
                            <option value="all">All Medicines</option>
                            <% for (Map.Entry<Integer, String> entry : medicineNames.entrySet()) { %>
                            <option value="<%= entry.getKey() %>" 
                                    <%= String.valueOf(entry.getKey()).equals(medicineFilter) ? "selected" : "" %>>
                                <%= entry.getValue() %>
                            </option>
                            <% } %>
                        </select>
                    </div>
                    
                    <div class="filter-group">
                        <label class="filter-label">&nbsp;</label>
                        <div style="display: flex; gap: 0.5rem;">
                            <button type="button" class="btn btn-secondary" onclick="clearFilters()">
                                <i class="fas fa-times"></i> Clear
                            </button>
                            <button type="submit" class="btn btn-primary">
                                <i class="fas fa-filter"></i> Filter
                            </button>
                            <button type="button" class="btn btn-warning" onclick="toggleLowStock()">
                                <i class="fas fa-exclamation-triangle"></i>
                                <%= "true".equals(lowStock) ? "Show All" : "Low Stock" %>
                            </button>
                        </div>
                    </div>
                </form>
            </div>

            <!-- Statistics -->
            <div class="stats-grid">
                <div class="stat-card stock">
                    <div class="stat-icon">
                        <i class="fas fa-boxes"></i>
                    </div>
                    <div class="stat-number"><%= totalStockItems %></div>
                    <div class="stat-label">Stock Items</div>
                </div>
                
                <div class="stat-card quantity">
                    <div class="stat-icon">
                        <i class="fas fa-layer-group"></i>
                    </div>
                    <div class="stat-number"><%= totalQuantity %></div>
                    <div class="stat-label">Total Quantity</div>
                </div>
                
                <div class="stat-card low-stock">
                    <div class="stat-icon">
                        <i class="fas fa-exclamation-triangle"></i>
                    </div>
                    <div class="stat-number"><%= lowStockCount %></div>
                    <div class="stat-label">Low Stock Items</div>
                </div>
            </div>

            <!-- Stock Table -->
            <div class="table-container">
                <div class="table-header">
                    <h3><i class="fas fa-table text-primary"></i> Current Stock</h3>
                    <div>
                        <span class="text-muted"><%= stockList.size() %> items found</span>
                    </div>
                </div>
                
                <% if (stockList.isEmpty()) { %>
                <div class="empty-state">
                    <i class="fas fa-box-open"></i>
                    <h4>No Stock Records Found</h4>
                    <p class="mb-3">Add your first stock entry to get started</p>
                    <button class="btn btn-primary" onclick="openAddStockModal()">
                        <i class="fas fa-plus"></i> Add New Stock
                    </button>
                </div>
                <% } else { %>
                <div class="table-responsive">
                    <table class="stock-table">
                        <thead>
                            <tr>
                                <th>Medicine</th>
                                <th>Category</th>
                                <th>Batch Number</th>
                                <th>Quantity</th>
                                <th>Last Updated</th>
                                <th>Actions</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% for (Map<String, Object> stock : stockList) { 
                                int quantity = (Integer) stock.get("quantity");
                                String quantityClass = "quantity-good";
                                if (quantity < 10) {
                                    quantityClass = "quantity-low";
                                } else if (quantity < 20) {
                                    quantityClass = "quantity-medium";
                                }
                            %>
                            <tr>
                                <td>
                                    <div class="medicine-info">
                                        <div class="medicine-name">
                                            <%= stock.get("medicine_name") %>
                                        </div>
                                        <div class="medicine-category">
                                            <i class="fas fa-tag fa-xs me-1"></i>
                                            <%= stock.get("category") != null ? stock.get("category") : "N/A" %>
                                        </div>
                                    </div>
                                </td>
                                <td>
                                    <span class="badge bg-light text-dark">
                                        <%= stock.get("category") != null ? stock.get("category") : "N/A" %>
                                    </span>
                                </td>
                                <td>
                                    <span class="batch-badge">
                                        <%= stock.get("batch_no") != null ? stock.get("batch_no") : "N/A" %>
                                    </span>
                                </td>
                                <td>
                                    <span class="quantity-badge <%= quantityClass %>">
                                        <i class="fas fa-box me-1"></i>
                                        <%= quantity %> units
                                    </span>
                                </td>
                                <td>
                                    <i class="far fa-clock text-muted me-1"></i>
                                    <%= stock.get("last_updated") %>
                                </td>
                                <td>
                                    <div class="action-cells">
                                        <button class="action-btn btn-add" 
                                                onclick="addStockQuantity(<%= stock.get("stock_id") %>, '<%= stock.get("medicine_name") %>')"
                                                title="Add Stock">
                                            <i class="fas fa-plus"></i>
                                        </button>
                                        <button class="action-btn btn-edit" 
                                                onclick="editStock(<%= stock.get("stock_id") %>)"
                                                title="Edit Stock">
                                            <i class="fas fa-edit"></i>
                                        </button>
                                        <button class="action-btn btn-delete" 
                                                onclick="deleteStock(<%= stock.get("stock_id") %>, '<%= stock.get("medicine_name") %>')"
                                                title="Delete Stock">
                                            <i class="fas fa-trash"></i>
                                        </button>
                                    </div>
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

    <!-- Add Stock Modal -->
    <div class="modal fade" id="addStockModal" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog modal-lg">
            <div class="modal-content">
                <form id="addStockForm" action="StockServlet" method="POST">
                    <div class="modal-header">
                        <h5 class="modal-title"><i class="fas fa-plus-circle me-2"></i>Add New Stock</h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                    </div>
                    <div class="modal-body">
                        <input type="hidden" name="action" value="add">
                        <input type="hidden" name="pharmacy_id" value="<%= pharmacyId %>">
                        
                        <div class="row">
                            <div class="col-md-6 mb-3">
                                <label class="form-label required">Medicine</label>
                                <select name="medicine_id" class="form-select" required>
                                    <option value="">Select Medicine</option>
                                    <% for (Map.Entry<Integer, String> entry : medicineNames.entrySet()) { %>
                                    <option value="<%= entry.getKey() %>"><%= entry.getValue() %></option>
                                    <% } %>
                                </select>
                            </div>
                            <div class="col-md-6 mb-3">
                                <label class="form-label required">Batch Number</label>
                                <input type="text" name="batch_no" class="form-control" required 
                                       placeholder="Enter batch number">
                            </div>
                        </div>
                        
                        <div class="row">
                            <div class="col-md-6 mb-3">
                                <label class="form-label required">Quantity</label>
                                <input type="number" name="quantity" class="form-control" required 
                                       min="1" placeholder="Enter quantity">
                            </div>
                        </div>
                    </div>
                    <div class="modal-footer">
                        <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cancel</button>
                        <button type="submit" class="btn btn-primary">Add Stock</button>
                    </div>
                </form>
            </div>
        </div>
    </div>

    <!-- Add Quantity Modal -->
    <div class="modal fade" id="addQuantityModal" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog">
            <div class="modal-content">
                <form id="addQuantityForm" action="StockServlet" method="POST">
                    <div class="modal-header">
                        <h5 class="modal-title"><i class="fas fa-plus me-2"></i>Add Stock Quantity</h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                    </div>
                    <div class="modal-body">
                        <input type="hidden" name="action" value="add_quantity">
                        <input type="hidden" name="stock_id" id="addQuantityStockId">
                        
                        <div class="mb-3">
                            <label class="form-label">Medicine</label>
                            <input type="text" class="form-control" id="addQuantityMedicineName" readonly>
                        </div>
                        
                        <div class="mb-3">
                            <label class="form-label required">Additional Quantity</label>
                            <input type="number" name="add_quantity" class="form-control" required 
                                   min="1" placeholder="Enter quantity to add">
                        </div>
                    </div>
                    <div class="modal-footer">
                        <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cancel</button>
                        <button type="submit" class="btn btn-primary">Add Quantity</button>
                    </div>
                </form>
            </div>
        </div>
    </div>

    <!-- Bootstrap JS -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        // Modal Functions
        function openAddStockModal() {
            new bootstrap.Modal(document.getElementById('addStockModal')).show();
        }
        
        function addStockQuantity(stockId, medicineName) {
            document.getElementById('addQuantityStockId').value = stockId;
            document.getElementById('addQuantityMedicineName').value = medicineName;
            new bootstrap.Modal(document.getElementById('addQuantityModal')).show();
        }
        
        function editStock(stockId) {
            // Implement edit functionality
            alert('Edit stock ID: ' + stockId);
        }
        
        function deleteStock(stockId, medicineName) {
            if (confirm(`Are you sure you want to delete stock for "${medicineName}"? This action cannot be undone.`)) {
                window.location.href = 'StockServlet?action=delete&stock_id=' + stockId;
            }
        }
        
        // Filter Functions
        function clearFilters() {
            window.location.href = 'pharmacy_stocks.jsp';
        }
        
        function toggleLowStock() {
            const currentUrl = new URL(window.location.href);
            const currentLowStock = currentUrl.searchParams.get('low_stock');
            
            if (currentLowStock === 'true') {
                currentUrl.searchParams.delete('low_stock');
            } else {
                currentUrl.searchParams.set('low_stock', 'true');
            }
            
            window.location.href = currentUrl.toString();
        }
        
        function showLowStock() {
            const url = new URL(window.location.href);
            url.searchParams.set('low_stock', 'true');
            window.location.href = url.toString();
        }
        
        // Form validation
        document.getElementById('addStockForm')?.addEventListener('submit', function(e) {
            const quantity = this.querySelector('input[name="quantity"]').value;
            if (quantity < 1) {
                e.preventDefault();
                alert('Quantity must be at least 1');
                return false;
            }
            return true;
        });
        
        // Auto-focus on search input
        document.addEventListener('DOMContentLoaded', function() {
            const searchInput = document.querySelector('input[name="search"]');
            if (searchInput) {
                searchInput.focus();
            }
        });
    </script>
</body>
</html>