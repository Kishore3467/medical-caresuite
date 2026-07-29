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
String pharmacyName = "Pharmacy";
String hospitalName = "";





if (userId == null || role == null || !"pharmacy_biller".equals(role)) {
    response.sendRedirect("login.jsp?error=unauthorized");
    return;
}
%>

<%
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
// Get medicines data
JSONArray medicineArray = new JSONArray();
Connection con = null;
PreparedStatement ps = null;
ResultSet rs = null;

try {
    Class.forName("com.mysql.cj.jdbc.Driver");
    con = com.hospital.util.DBConnection.getConnection();

    ps = con.prepareStatement(
    	    "SELECT m.medicine_id, m.medicine_name, m.category, m.manufacturer, " +
    	    "m.price, m.expiry_date, s.batch_no, s.quantity, s.last_updated " +
    	    "FROM medicines m " +
    	    "JOIN medicine_stock s ON m.medicine_id = s.medicine_id " +
    	    "WHERE m.status = 'ACTIVE' " +
    	    "AND m.pharmacy_id = ? " +
    	    "ORDER BY m.medicine_name ASC"

    );
	
    ps.setInt(1, pharmacyId);
    rs = ps.executeQuery();

    while (rs.next()) {
        JSONObject obj = new JSONObject();
        obj.put("medicine_id", rs.getInt("medicine_id"));
        obj.put("medicine_name", rs.getString("medicine_name"));
        obj.put("category", rs.getString("category"));
        obj.put("manufacturer", rs.getString("manufacturer"));
        obj.put("price", rs.getDouble("price"));
        obj.put("expiry_date", rs.getDate("expiry_date").toString());
        obj.put("code", rs.getString("batch_no"));

        JSONObject stock = new JSONObject();
        stock.put("batch_no", rs.getString("batch_no"));
        stock.put("quantity", rs.getInt("quantity"));
        stock.put("last_updated", rs.getTimestamp("last_updated").toString());

        obj.put("stock", stock);
        obj.put("status", "ACTIVE");

        medicineArray.put(obj);
    }

} catch (Exception e) {
    e.printStackTrace();
} finally {
    if (rs != null) try { rs.close(); } catch (SQLException e) {}
    if (ps != null) try { ps.close(); } catch (SQLException e) {}
    if (con != null) try { con.close(); } catch (SQLException e) {}
}

// Get prescription data if provided
String prescriptionId = request.getParameter("prescription_id");
JSONObject patientInfo = new JSONObject();
JSONObject prescriptionData = new JSONObject();

if (prescriptionId != null && !prescriptionId.trim().isEmpty()) {
    try {
        Connection conn = com.hospital.util.DBConnection.getConnection();
        String sql = "SELECT p.*, pat.id as patient_id, pat.name as patient_name, " +
                "pat.age, pat.gender, " +
                "doc.name as doctor_name " +
                "FROM prescriptions p " +
                "LEFT JOIN patients pat ON p.patient_id = pat.id " +
                "LEFT JOIN appointments app ON p.appointment_id = app.id " +
                "LEFT JOIN doctors doc ON p.doctor_id = doc.id " +
                "WHERE p.id = ? AND p.hospital_id = ?";

        
        PreparedStatement pstmt = conn.prepareStatement(sql);
        pstmt.setInt(1, Integer.parseInt(prescriptionId));
        pstmt.setInt(2, hospitalId);
        ResultSet rs2 = pstmt.executeQuery();
        
        
        if (rs2.next()) {
            // Patient information
            patientInfo.put("id", rs2.getInt("patient_id"));
            patientInfo.put("name", rs2.getString("patient_name"));
            patientInfo.put("age", rs2.getInt("age"));
            patientInfo.put("gender", rs2.getString("gender"));
           
            // Prescription data
            prescriptionData.put("id", rs2.getInt("id"));
            prescriptionData.put("prescription", rs2.getString("prescription"));
            prescriptionData.put("doctor_name", rs2.getString("doctor_name"));
            prescriptionData.put("blood_pressure", rs2.getString("blood_pressure"));
            prescriptionData.put("sugar_level", rs2.getString("sugar_level"));
            prescriptionData.put("weight", rs2.getDouble("weight"));
            prescriptionData.put("height", rs2.getDouble("height"));
            prescriptionData.put("temperature", rs2.getDouble("temperature"));
            prescriptionData.put("pulse_rate", rs2.getInt("pulse_rate"));
            prescriptionData.put("notes", rs2.getString("notes"));
            prescriptionData.put("created_at", rs2.getTimestamp("created_at"));
        }
        
        rs2.close();
        pstmt.close();
        conn.close();
        
    } catch (Exception e) {
        e.printStackTrace();
    }
}
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Pharmacy Billing - Care Suite</title>
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
            font-family: 'Poppins', sans-serif;
        }

        :root {
            --primary: #2e7d32;
            --primary-dark: #2e7d32;
            --primary-light: #d1fae5;
            --secondary: #3b82f6;
            --light-bg: #f8fafc;
            --white: #ffffff;
            --dark: #1f2937;
            --gray: #6b7280;
            --light-gray: #e5e7eb;
            --danger: #ef4444;
            --warning: #f59e0b;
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

        /* Main Container */
        .container {
            padding: 25px;
        }

        /* Patient Information Card */
        .patient-card {
            background: var(--white);
            border-radius: 12px;
            box-shadow: 0 4px 12px rgba(0, 0, 0, 0.05);
            margin-bottom: 25px;
            overflow: hidden;
            border: 1px solid var(--light-gray);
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

        .card-header h2 i {
            font-size: 20px;
        }

        .patient-info-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(200px, 1fr));
            gap: 20px;
            padding: 25px;
        }

        .info-item {
            display: flex;
            flex-direction: column;
        }

        .info-label {
            font-size: 12px;
            color: var(--gray);
            font-weight: 500;
            margin-bottom: 5px;
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }

        .info-value {
            font-size: 15px;
            font-weight: 600;
            color: var(--dark);
        }

        /* Search Card */
        .search-card {
            background: var(--white);
            border-radius: 12px;
            box-shadow: 0 4px 12px rgba(0, 0, 0, 0.05);
            padding: 25px;
            margin-bottom: 25px;
            border: 1px solid var(--light-gray);
        }

        .search-grid {
            display: grid;
            grid-template-columns: 1fr auto auto;
            gap: 15px;
            align-items: end;
        }

        .form-group {
            display: flex;
            flex-direction: column;
            gap: 8px;
        }

        .form-label {
            font-size: 14px;
            font-weight: 500;
            color: var(--dark);
        }

        .form-control {
            width: 100%;
            padding: 12px 15px;
            border: 1px solid var(--light-gray);
            border-radius: 8px;
            font-size: 14px;
            transition: all 0.3s ease;
            background: var(--light-bg);
        }

        .form-control:focus {
            outline: none;
            border-color: var(--primary);
            box-shadow: 0 0 0 3px rgba(16, 185, 129, 0.1);
        }

        /* Buttons */
        .btn {
            padding: 12px 25px;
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

        .btn-success {
            background: linear-gradient(135deg, var(--primary) 0%, var(--primary-dark) 100%);
            color: white;
        }

        .btn-success:hover {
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

        .btn-danger {
            background: var(--danger);
            color: white;
        }

        .btn-danger:hover {
            background: #dc2626;
        }

        /* Medicine Table */
        .table-card {
            background: var(--white);
            border-radius: 12px;
            box-shadow: 0 4px 12px rgba(0, 0, 0, 0.05);
            overflow: hidden;
            margin-bottom: 25px;
            border: 1px solid var(--light-gray);
        }

        .table-responsive {
            overflow-x: auto;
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

        .status-badge {
            padding: 6px 12px;
            border-radius: 20px;
            font-size: 12px;
            font-weight: 500;
            display: inline-block;
        }

        .status-instock {
            background: #d1fae5;
            color: #065f46;
        }

        .status-outstock {
            background: #fee2e2;
            color: #991b1b;
        }

        .action-btn {
            background: none;
            border: none;
            cursor: pointer;
            font-size: 14px;
            padding: 6px 12px;
            border-radius: 6px;
            transition: background 0.2s ease;
        }

        .action-btn.add {
            color: var(--primary);
        }

        .action-btn.delete {
            color: var(--danger);
        }

        .action-btn:hover {
            background: var(--light-bg);
        }

        /* Cart Section */
        .cart-card {
            background: var(--white);
            border-radius: 12px;
            box-shadow: 0 4px 12px rgba(0, 0, 0, 0.05);
            overflow: hidden;
            margin-bottom: 25px;
            border: 1px solid var(--light-gray);
        }

        .cart-header {
            display: flex;
            align-items: center;
            justify-content: space-between;
            padding: 18px 25px;
            background: var(--light-bg);
            border-bottom: 1px solid var(--light-gray);
        }

        .cart-header h2 {
            font-size: 18px;
            font-weight: 600;
            color: var(--dark);
        }

        .cart-badge {
            background: var(--primary);
            color: white;
            padding: 4px 12px;
            border-radius: 20px;
            font-size: 14px;
            font-weight: 500;
        }

        /* Summary Card */
        .summary-card {
            background: var(--white);
            border-radius: 12px;
            box-shadow: 0 4px 12px rgba(0, 0, 0, 0.05);
            padding: 25px;
            border: 1px solid var(--light-gray);
        }

        .summary-item {
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding: 12px 0;
            border-bottom: 1px solid var(--light-gray);
        }

        .summary-item.total {
            border-top: 2px solid var(--primary);
            border-bottom: none;
            font-size: 17px;
            font-weight: 600;
            color: var(--primary-dark);
            margin-top: 10px;
        }

        .summary-value {
            font-weight: 600;
            color: var(--dark);
        }

        /* Input Fields */
        .quantity-input {
            width: 70px;
            padding: 8px;
            border: 1px solid var(--light-gray);
            border-radius: 6px;
            text-align: center;
            font-weight: 500;
            background: var(--light-bg);
        }

        .tendered-input {
            width: 150px;
            padding: 10px 12px;
            border: 2px solid var(--primary);
            border-radius: 8px;
            font-size: 14px;
            text-align: right;
            font-weight: 500;
        }

        /* Prescription Card */
        .prescription-card {
            background: var(--white);
            border-radius: 12px;
            box-shadow: 0 4px 12px rgba(0, 0, 0, 0.05);
            margin-bottom: 25px;
            overflow: hidden;
            border: 1px solid var(--light-gray);
        }

        .prescription-content {
            padding: 25px;
            max-height: 300px;
            overflow-y: auto;
            font-family: 'Courier New', monospace;
            white-space: pre-wrap;
            background: var(--light-bg);
            border-radius: 8px;
            line-height: 1.6;
            font-size: 14px;
        }

        /* Search Results */
        .search-results {
            position: absolute;
            top: 100%;
            left: 0;
            right: 0;
            background: var(--white);
            border: 1px solid var(--light-gray);
            border-top: none;
            border-radius: 0 0 8px 8px;
            max-height: 250px;
            overflow-y: auto;
            z-index: 1000;
            display: none;
            box-shadow: 0 6px 20px rgba(0, 0, 0, 0.1);
        }

        .search-result-item {
            padding: 12px 15px;
            cursor: pointer;
            border-bottom: 1px solid var(--light-gray);
            transition: background 0.2s ease;
        }

        .search-result-item:hover {
            background: var(--primary-light);
        }

        .search-input-wrapper {
            position: relative;
        }

        /* Empty State */
        .empty-state {
            text-align: center;
            padding: 50px 20px;
            color: var(--gray);
        }

        .empty-state i {
            font-size: 40px;
            margin-bottom: 15px;
            color: var(--light-gray);
        }

        /* Responsive */
        @media (max-width: 1200px) {
            .search-grid {
                grid-template-columns: 1fr;
            }
            
            .main-layout {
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
                display: block !important;
            }
        }

        @media (max-width: 768px) {
            .container {
                padding: 15px;
            }
            
            .patient-info-grid {
                grid-template-columns: repeat(2, 1fr);
                gap: 15px;
                padding: 20px;
            }
            
            .card-header {
                padding: 15px 20px;
            }
        }

        /* Layout */
        .main-layout {
            display: grid;
            grid-template-columns: 2fr 1fr;
            gap: 25px;
        }

        /* Menu Toggle */
        .menu-toggle {
            background: none;
            border: none;
            font-size: 24px;
            color: var(--dark);
            cursor: pointer;
            display: none;
        }

        /* Alert */
        .alert {
            padding: 15px;
            border-radius: 8px;
            margin-bottom: 20px;
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .alert-danger {
            background: #fee2e2;
            color: #991b1b;
            border: 1px solid #fecaca;
        }

        /* Loading */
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
                    <a href="biller_dashboard.jsp" class="nav-link">
                        <i class="fas fa-tachometer-alt nav-icon"></i>
                        <span class="nav-text">Dashboard</span>
                    </a>
                </li>
                <li class="nav-item">
                    <a href="pharmacy_billing.jsp" class="nav-link active">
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
                <h1>Pharmacy Billing</h1>
                <p>Manage medicine dispensing and generate invoices</p>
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
            <!-- Patient Information -->
            <% if (patientInfo.length() > 0) { %>
            <div class="patient-card">
                <div class="card-header">
                    <h2><i class="fas fa-user-injured"></i> Patient Information</h2>
                    <span class="current-time"><%= new java.util.Date().toLocaleString() %></span>
                </div>
                
                <div class="patient-info-grid">
                    <div class="info-item">
                        <div class="info-label">Patient ID</div>
                        <div class="info-value">P-<%= patientInfo.optInt("id", 0) %></div>
                    </div>

                    <div class="info-item">
                        <div class="info-label">Patient Name</div>
                        <div class="info-value"><%= patientInfo.optString("name", "N/A") %></div>
                    </div>

                    <div class="info-item">
                        <div class="info-label">Age</div>
                        <div class="info-value"><%= patientInfo.optInt("age", 0) %> years</div>
                    </div>

                    <div class="info-item">
                        <div class="info-label">Gender</div>
                        <div class="info-value"><%= patientInfo.optString("gender", "N/A") %></div>
                    </div>

                    <div class="info-item">
                        <div class="info-label">Prescription ID</div>
                        <div class="info-value">#<%= prescriptionId %></div>
                    </div>

                    <div class="info-item">
                        <div class="info-label">Doctor</div>
                        <div class="info-value">Dr. <%= prescriptionData.optString("doctor_name", "N/A") %></div>
                    </div>
                </div>
            </div>
            <% } else { %>
            <!-- Search Prescription -->
            <div class="patient-card">
                <div class="card-header">
                    <h2><i class="fas fa-search"></i> Search Prescription</h2>
                </div>
                <div style="padding: 30px; text-align: center;">
                    <form method="get" style="max-width: 400px; margin: 0 auto;">
                        <div class="form-group">
                            <label class="form-label">Enter Prescription ID</label>
                            <input type="number" name="prescription_id" class="form-control" 
                                   placeholder="e.g., 12345" required>
                        </div>
                        <button type="submit" class="btn btn-primary" style="margin-top: 15px; width: 100%;">
                            <i class="fas fa-search"></i> Search Prescription
                        </button>
                    </form>
                    <% if (prescriptionId != null && patientInfo.length() == 0) { %>
                    <div class="alert alert-danger" style="margin-top: 15px; max-width: 400px; margin: 20px auto;">
                        <i class="fas fa-exclamation-circle"></i>
                        No prescription found with ID: <%= prescriptionId %>
                    </div>
                    <% } %>
                </div>
            </div>
            <% } %>

            <% if (patientInfo.length() > 0) { %>
            <!-- Main Layout -->
            <div class="main-layout">
                <!-- Left Column -->
                <div>
                    <!-- Prescription Display -->
                    <% if (prescriptionData.length() > 0 && prescriptionData.has("prescription")) { %>
                    <div class="prescription-card">
                        <div class="card-header">
                            <h2><i class="fas fa-file-prescription"></i> Doctor's Prescription</h2>
                            <span style="font-size: 14px;">
                                Dr. <%= prescriptionData.optString("doctor_name", "N/A") %>
                            </span>
                        </div>
                        <div class="prescription-content">
                            <%= prescriptionData.get("prescription") %>
                            
                            <% if (prescriptionData.has("notes") && prescriptionData.get("notes") != null) { %>
                            <div style="margin-top: 15px; padding-top: 15px; border-top: 1px dashed var(--light-gray);">
                                <strong>Additional Notes:</strong><br>
                                <%= prescriptionData.get("notes") %>
                            </div>
                            <% } %>
                        </div>
                    </div>
                    <% } %>

                    <!-- Medicine Search -->
                    <div class="search-card">
                        <div class="search-grid">
                            <div class="form-group">
                                <label class="form-label">Search Medicine</label>
                                <div class="search-input-wrapper">
                                    <input type="text" class="form-control" id="searchMedicine" 
                                           placeholder="Type medicine name, category or manufacturer...">
                                    <div class="search-results" id="searchResults"></div>
                                </div>
                            </div>
                            <div class="form-group">
                                <label class="form-label">Quantity</label>
                                <input type="number" class="form-control" id="quantity" 
                                       value="1" min="1" style="text-align: center;">
                            </div>
                            <div class="form-group">
                                <label class="form-label">&nbsp;</label>
                                <button class="btn btn-success" onclick="addToCart()">
                                    <i class="fas fa-plus-circle"></i> Add to Bill
                                </button>
                            </div>
                        </div>
                    </div>

                    <!-- Medicine Table -->
                    <div class="table-card">
                        <div class="card-header">
                            <h2><i class="fas fa-pills"></i> Available Medicines</h2>
                        </div>
                        <div class="table-responsive">
                            <table class="data-table">
                                <thead>
                                    <tr>
                                        <th>Medicine Name</th>
                                        <th>Category</th>
                                        <th>Manufacturer</th>
                                        <th>Price (₹)</th>
                                        <th>Stock</th>
                                        <th>Action</th>
                                    </tr>
                                </thead>
                                <tbody id="medicineTableBody">
                                    <!-- Will be populated by JavaScript -->
                                </tbody>
                            </table>
                        </div>
                    </div>
                </div>

                <!-- Right Column -->
                <div>
                    <!-- Bill Items -->
                    <div class="cart-card">
                        <div class="cart-header">
                            <h2><i class="fas fa-shopping-cart"></i> Bill Items</h2>
                            <span class="cart-badge" id="itemCount">0 items</span>
                        </div>
                        <div class="table-responsive">
                            <table class="data-table">
                                <thead>
                                    <tr>
                                        <th>Medicine Name</th>
                                        <th>Price (₹)</th>
                                        <th>Qty</th>
                                        <th>Total (₹)</th>
                                        <th>Action</th>
                                    </tr>
                                </thead>
                                <tbody id="cartTableBody">
                                    <tr>
                                        <td colspan="5" class="empty-state">
                                            <i class="fas fa-shopping-cart"></i>
                                            <div style="margin-top: 10px;">No items added yet</div>
                                        </td>
                                    </tr>
                                </tbody>
                            </table>
                        </div>
                    </div>

                    <!-- Bill Summary -->
                    <div class="summary-card">
                        <div class="card-header" style="margin: -25px -25px 25px -25px;">
                            <h2><i class="fas fa-file-invoice-dollar"></i> Invoice Summary</h2>
                        </div>
                        
                        <div class="summary-item">
                            <span>Items/Qty</span>
                            <span class="summary-value" id="summaryItems">0/0</span>
                        </div>
                        <div class="summary-item">
                            <span>Subtotal</span>
                            <span class="summary-value">₹ <span id="subtotal">0.00</span></span>
                        </div>
                        <div class="summary-item">
                            <span>Discount (₹)</span>
                            <input type="number" class="form-control" id="discount" value="0" min="0" 
                                   style="width: 120px; text-align: right;" oninput="updateTotals()">
                        </div>
                        <div class="summary-item">
                            <span>Tax (5%)</span>
                            <span class="summary-value">₹ <span id="tax">0.00</span></span>
                        </div>
                        <div class="summary-item total">
                            <span>Invoice Value</span>
                            <span class="summary-value">₹ <span id="totalAmount">0.00</span></span>
                        </div>
                        
                        <div style="margin-top: 20px; padding-top: 20px; border-top: 1px solid var(--light-gray);">
                            <div class="form-group" style="margin-bottom: 15px;">
                                <label class="form-label">Tendered Amount</label>
                                <input type="number" class="form-control" id="tendered" 
                                       value="0" min="0" oninput="calculateBalance()" style="text-align: right;">
                            </div>
                            
                            <div class="summary-item">
                                <span>Balance Return</span>
                                <span class="summary-value">₹ <span id="balance">0.00</span></span>
                            </div>
                            
                            <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 10px; margin-top: 20px;">
                                <button class="btn btn-outline" onclick="clearCart()">
                                    <i class="fas fa-trash-alt"></i> Clear Bill
                                </button>
                                <button id="generateBtn" class="btn btn-primary" onclick="generateBill()">

                                    <i class="fas fa-print"></i> Generate Invoice
                                </button>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
            <% } %>
        </div>
    </div>

    <script>
        const medicines = <%= medicineArray.toString() %>;
        let cart = [];
        let currentMedicine = null;

        // Initialize medicine table
        function initializeMedicineTable() {
            const tbody = document.getElementById('medicineTableBody');
            tbody.innerHTML = '';
            
            medicines.forEach(med => {
                const row = document.createElement('tr');
                row.innerHTML = `
                    <td>
                        <div style="font-weight: 600;">${med.medicine_name}</div>
                        <div style="font-size: 12px; color: var(--gray);">Batch: ${med.stock.batch_no}</div>
                    </td>
                    <td>${med.category}</td>
                    <td>${med.manufacturer}</td>
                    <td style="font-weight: 600;">₹${med.price.toFixed(2)}</td>
                    <td>
                        <span class="status-badge ${med.stock.quantity > 0 ? 'status-instock' : 'status-outstock'}">
                            ${med.stock.quantity > 0 ? `${med.stock.quantity} in stock` : 'Out of stock'}
                        </span>
                    </td>
                    <td>
                        ${med.stock.quantity > 0 ? 
                            `<button class="action-btn add" onclick="quickAddMedicine(${med.medicine_id})" title="Add to bill">
                                <i class="fas fa-plus-circle"></i> Add
                            </button>` : 
                            '<span style="color: var(--gray); font-size: 12px;"><i class="fas fa-times-circle"></i> Unavailable</span>'
                        }
                    </td>
                `;
                tbody.appendChild(row);
            });
        }

        // Search functionality
        const searchInput = document.getElementById('searchMedicine');
        const searchResults = document.getElementById('searchResults');

        searchInput.addEventListener('input', function(e) {
            const searchTerm = e.target.value.toLowerCase();
            searchResults.innerHTML = '';
            
            if (searchTerm.length > 0) {
                const filteredMedicines = medicines.filter(med => 
                    med.medicine_name.toLowerCase().includes(searchTerm) ||
                    med.category.toLowerCase().includes(searchTerm) ||
                    med.manufacturer.toLowerCase().includes(searchTerm)
                ).filter(med => med.stock.quantity > 0);
                
                if (filteredMedicines.length > 0) {
                    searchResults.style.display = 'block';
                    filteredMedicines.forEach(med => {
                        const div = document.createElement('div');
                        div.className = 'search-result-item';
                        div.innerHTML = `
                            <div style="font-weight: 600; color: var(--dark);">${med.medicine_name}</div>
                            <div style="font-size: 12px; color: var(--gray); margin-top: 3px;">
                                ${med.category} • ${med.manufacturer} • ₹${med.price.toFixed(2)} • Stock: ${med.stock.quantity}
                            </div>
                        `;
                        div.onclick = () => {
                            selectMedicine(med);
                            document.getElementById('quantity').focus();
                        };
                        searchResults.appendChild(div);
                    });
                } else {
                    searchResults.style.display = 'none';
                }
            } else {
                searchResults.style.display = 'none';
            }
        });

        function selectMedicine(medicine) {
            currentMedicine = medicine;
            searchInput.value = medicine.medicine_name;
            searchResults.style.display = 'none';
        }

        function quickAddMedicine(medicineId) {
            const medicine = medicines.find(m => m.medicine_id === medicineId);
            if (medicine) {
                currentMedicine = medicine;
                addToCart();
            }
        }

        function addToCart() {
            if (!currentMedicine) {
                showAlert('Please select a medicine first', 'warning');
                searchInput.focus();
                return;
            }
            
            const quantityInput = document.getElementById('quantity');
            const quantity = parseInt(quantityInput.value);
            
            if (isNaN(quantity) || quantity < 1) {
                showAlert('Please enter a valid quantity', 'warning');
                quantityInput.focus();
                return;
            }
            
            if (quantity > currentMedicine.stock.quantity) {
                showAlert(`Only ${currentMedicine.stock.quantity} units available in stock!`, 'danger');
                quantityInput.value = currentMedicine.stock.quantity;
                return;
            }
            
            // Check if already in cart
            const existingIndex = cart.findIndex(item => item.medicine_id === currentMedicine.medicine_id);
            
            if (existingIndex > -1) {
                // Update existing item quantity
                const newQuantity = cart[existingIndex].quantity + quantity;
                if (newQuantity > currentMedicine.stock.quantity) {
                    showAlert(`Cannot add more. Total would exceed available stock of ${currentMedicine.stock.quantity}`, 'danger');
                    return;
                }
                cart[existingIndex].quantity = newQuantity;
                showAlert(`Updated quantity for ${currentMedicine.medicine_name}`, 'success');
            } else {
                // Add new item
                cart.push({
                    ...currentMedicine,
                    quantity: quantity,
                    addedAt: new Date().toISOString()
                });
                showAlert(`${currentMedicine.medicine_name} added to bill`, 'success');
            }
            
            updateCartDisplay();
            updateTotals();
            
            // Reset
            searchInput.value = '';
            currentMedicine = null;
            quantityInput.value = '1';
            searchInput.focus();
        }

        function updateCartDisplay() {
            const tbody = document.getElementById('cartTableBody');
            const itemCount = document.getElementById('itemCount');
            
            itemCount.textContent = `${cart.length} ${cart.length === 1 ? 'item' : 'items'}`;
            
            if (cart.length === 0) {
                tbody.innerHTML = `
                    <tr>
                        <td colspan="5" class="empty-state">
                            <i class="fas fa-shopping-cart"></i>
                            <div style="margin-top: 10px;">No items added yet</div>
                        </td>
                    </tr>
                `;
                return;
            }
            
            tbody.innerHTML = cart.map((item, index) => `
                <tr>
                    <td>
                        <div style="font-weight: 600;">${item.medicine_name}</div>
                        <div style="font-size: 12px; color: var(--gray);">${item.manufacturer}</div>
                    </td>
                    <td style="font-weight: 600;">₹${item.price.toFixed(2)}</td>
                    <td>
                        <input type="number" class="quantity-input" value="${item.quantity}" 
                               min="1" max="${item.stock.quantity}"
                               onchange="updateCartQuantity(${index}, this.value)"
                               style="width: 70px;">
                    </td>
                    <td style="font-weight: 600; color: var(--primary-dark);">₹${(item.price * item.quantity).toFixed(2)}</td>
                    <td>
                        <button class="action-btn delete" onclick="removeFromCart(${index})" title="Remove item">
                            <i class="fas fa-trash-alt"></i>
                        </button>
                    </td>
                </tr>
            `).join('');
        }

        function updateCartQuantity(index, newQty) {
            const qty = parseInt(newQty);
            if (isNaN(qty) || qty < 1) {
                showAlert('Please enter a valid quantity', 'warning');
                updateCartDisplay(); // Reset display
                return;
            }
            
            if (qty > cart[index].stock.quantity) {
                showAlert(`Only ${cart[index].stock.quantity} units available!`, 'danger');
                updateCartDisplay(); // Reset display
                return;
            }
            
            cart[index].quantity = qty;
            updateCartDisplay();
            updateTotals();
            showAlert(`Quantity updated for ${cart[index].medicine_name}`, 'success');
        }

        function removeFromCart(index) {
            if (confirm('Remove this item from bill?')) {
                const itemName = cart[index].medicine_name;
                cart.splice(index, 1);
                updateCartDisplay();
                updateTotals();
                showAlert(`${itemName} removed from bill`, 'info');
            }
        }

        function updateTotals() {
            let totalItems = 0;
            let totalQuantity = 0;
            let subtotal = 0;
            
            cart.forEach(item => {
                totalItems++;
                totalQuantity += item.quantity;
                subtotal += item.price * item.quantity;
            });
            
            const discount = parseFloat(document.getElementById('discount').value) || 0;
            const tax = subtotal * 0.05; // 5% tax
            const total = subtotal + tax - discount;
            
            document.getElementById('summaryItems').textContent = `${totalItems}/${totalQuantity}`;
            document.getElementById('subtotal').textContent = subtotal.toFixed(2);
            document.getElementById('tax').textContent = tax.toFixed(2);
            document.getElementById('totalAmount').textContent = total.toFixed(2);
            
            calculateBalance();
        }

        function calculateBalance() {
            const total = parseFloat(document.getElementById('totalAmount').textContent);
            const tendered = parseFloat(document.getElementById('tendered').value) || 0;
            const balance = tendered - total;
            
            const balanceElement = document.getElementById('balance');
            balanceElement.textContent = balance.toFixed(2);
            
            // Color coding
            if (balance < 0) {
                balanceElement.style.color = 'var(--danger)';
            } else {
                balanceElement.style.color = 'var(--success)';
            }
        }

        function clearCart() {
            if (cart.length === 0) return;
            
            if (confirm('Clear all items from the bill? This action cannot be undone.')) {
                cart = [];
                updateCartDisplay();
                updateTotals();
                document.getElementById('discount').value = '0';
                document.getElementById('tendered').value = '0';
                calculateBalance();
                showAlert('Bill cleared successfully', 'info');
            }
        }

        async function generateBill() {
        	
        	if (document.getElementById('generateBtn').disabled) return;

            if (cart.length === 0) {
                showAlert('Please add at least one medicine to generate bill', 'warning');
                return;
            }
            
            const total = parseFloat(document.getElementById('totalAmount').textContent);
            const tendered = parseFloat(document.getElementById('tendered').value) || 0;
            
            if (tendered < total) {
                showAlert('Tendered amount is less than total amount. Please enter sufficient amount.', 'danger');
                document.getElementById('tendered').focus();
                return;
            }
            
            // Prepare bill data
            const billData = {
            		prescription_id: <%= prescriptionId != null ? prescriptionId : 0 %>,
            				patient_id: <%= patientInfo.has("id") ? patientInfo.optInt("id", 0) : 0 %>,

                items: cart.map(item => ({
                    medicine_id: item.medicine_id,
                    medicine_name: item.medicine_name,
                    quantity: item.quantity,
                    price: item.price,
                    total: item.price * item.quantity,
                    batch_no: item.stock.batch_no
                })),
                subtotal: parseFloat(document.getElementById('subtotal').textContent),
                discount: parseFloat(document.getElementById('discount').value) || 0,
                tax: parseFloat(document.getElementById('tax').textContent),
                total: total,
                tendered: tendered,
                balance: parseFloat(document.getElementById('balance').textContent),
                bill_date: new Date().toISOString()
            };
            
            try {
                // Show loading
                const btn = document.getElementById('generateBtn');
				if (btn.disabled) return;
				
				const originalText = btn.innerHTML;
				btn.innerHTML = '<span class="loading"></span> Processing...';
				btn.disabled = true;

                
                // Simulate API call
				fetch('<%= request.getContextPath() %>/PharmacyBillingServlet', {

                    method: 'POST',
                    headers: {
                        'Content-Type': 'application/json'
                    },
                    body: JSON.stringify(billData)
                })
                .then(res => res.json())
                .then(data => {
                    if (data.status === 'success') {

                        printReceipt(billData);

                        cart = [];
                        updateCartDisplay();
                        updateTotals();
                        document.getElementById('discount').value = '0';
                        document.getElementById('tendered').value = '0';
                        calculateBalance();

                        showAlert('Invoice saved successfully!', 'success');

                    } else {
                        showAlert(data.message || 'Billing failed', 'danger');
                    }


                    btn.innerHTML = originalText;
                    btn.disabled = false;

                })
                .catch(err => {
                    console.error(err);
                    showAlert('Server error while saving bill.', 'danger');

                    btn.innerHTML = originalText;
                    btn.disabled = false;

                });
                
            } catch (error) {
                console.error('Error:', error);
                showAlert('Error generating invoice. Please try again.', 'danger');
                btn.innerHTML = originalText;
                btn.disabled = false;

            }
        }

        function printReceipt(billData) {
            const receiptContent = `
                <!DOCTYPE html>
                <html>
                <head>
                    <title>Care Suite - Medical Invoice</title>
                    <style>
                        body { 
                            font-family: 'Poppins', sans-serif; 
                            padding: 25px; 
                            max-width: 400px; 
                            margin: 0 auto; 
                            background: #f8fafc;
                        }
                        .receipt-container {
                            background: white;
                            border-radius: 12px;
                            padding: 25px;
                            box-shadow: 0 4px 20px rgba(0,0,0,0.1);
                        }
                        .header { 
                            text-align: center; 
                            margin-bottom: 20px; 
                            padding-bottom: 15px;
                            border-bottom: 2px solid #10b981;
                        }
                        .header h2 { 
                            color: #10b981; 
                            margin-bottom: 5px; 
                            font-size: 22px;
                        }
                        .header p {
                            color: #6b7280;
                            font-size: 13px;
                        }
                        .patient-info { 
                            margin-bottom: 20px; 
                            padding-bottom: 15px; 
                            border-bottom: 1px solid #e5e7eb; 
                        }
                        .info-row {
                            display: flex;
                            justify-content: space-between;
                            margin-bottom: 5px;
                            font-size: 13px;
                        }
                        .info-label {
                            color: #6b7280;
                            font-weight: 500;
                        }
                        .info-value {
                            color: #1f2937;
                            font-weight: 600;
                        }
                        .items-header {
                            display: flex;
                            justify-content: space-between;
                            padding: 10px 0;
                            border-bottom: 1px solid #e5e7eb;
                            font-weight: 600;
                            color: #10b981;
                            font-size: 14px;
                        }
                        .item-row { 
                            display: flex; 
                            justify-content: space-between; 
                            margin-bottom: 8px; 
                            padding-bottom: 8px;
                            border-bottom: 1px dashed #e5e7eb;
                            font-size: 13px;
                        }
                        .total-row { 
                            border-top: 2px solid #10b981; 
                            padding-top: 15px; 
                            margin-top: 15px; 
                            font-weight: 600; 
                            color: #10b981;
                            font-size: 16px;
                        }
                        .footer { 
                            text-align: center; 
                            margin-top: 25px; 
                            font-size: 12px; 
                            color: #6b7280;
                            padding-top: 15px;
                            border-top: 1px solid #e5e7eb;
                        }
                        .logo {
                            color: #10b981;
                            font-size: 24px;
                            font-weight: 700;
                            margin-bottom: 10px;
                        }
                    </style>
                </head>
                <body>
                    <div class="receipt-container">
                        <div class="header">
                            <div class="logo">🏥 Care Suite</div>
                            <h2>MEDICAL INVOICE</h2>
                            <p>Pharmacy Department</p>
                        </div>
                        
                        <div class="patient-info">
                            <div class="info-row">
                                <span class="info-label">Patient:</span>
                                <span class="info-value"><%= patientInfo.optString("name", "N/A") %></span>
                            </div>
                            <div class="info-row">
                                <span class="info-label">ID:</span>
                                <span class="info-value">P-<%= patientInfo.optInt("id", 0) %></span>
                            </div>
                            <div class="info-row">
                                <span class="info-label">Date:</span>
                                <span class="info-value">${new Date().toLocaleString()}</span>
                            </div>
                            <div class="info-row">
                                <span class="info-label">Prescription:</span>
                                <span class="info-value">#<%= prescriptionId %></span>
                            </div>
                        </div>
                        
                        <div class="items-header">
                            <span>Item</span>
                            <span>Amount</span>
                        </div>
                        
                        ${billData.items.map(item => `
                            <div class="item-row">
                                <span>${item.medicine_name} x${item.quantity}</span>
                                <span>₹${item.total.toFixed(2)}</span>
                            </div>
                        `).join('')}
                        
                        <div class="item-row">
                            <span>Subtotal:</span>
                            <span>₹${billData.subtotal.toFixed(2)}</span>
                        </div>
                        
                        ${billData.tax > 0 ? `
                        <div class="item-row">
                            <span>Tax (5%):</span>
                            <span>₹${billData.tax.toFixed(2)}</span>
                        </div>
                        ` : ''}
                        
                        ${billData.discount > 0 ? `
                        <div class="item-row">
                            <span>Discount:</span>
                            <span>-₹${billData.discount.toFixed(2)}</span>
                        </div>
                        ` : ''}
                        
                        <div class="item-row total-row">
                            <span>TOTAL:</span>
                            <span>₹${billData.total.toFixed(2)}</span>
                        </div>
                        
                        <div class="item-row">
                            <span>Paid:</span>
                            <span>₹${billData.tendered.toFixed(2)}</span>
                        </div>
                        
                        <div class="item-row">
                            <span>Change:</span>
                            <span>₹${billData.balance.toFixed(2)}</span>
                        </div>
                        
                        <div class="footer">
                            <p>Thank you for choosing Care Suite!</p>
                            <p><strong>Get well soon!</strong></p>
                            <p style="margin-top: 10px; font-size: 11px;">
                                This is a computer generated invoice
                            </p>
                        </div>
                    </div>
                    
                    <script>
                        window.onload = function() {
                            window.print();
                            setTimeout(() => window.close(), 1000);
                        };
                    <\/script>
                </body>
                </html>
            `;
            
            const printWindow = window.open('', '_blank');
            printWindow.document.write(receiptContent);
            printWindow.document.close();
        }

        // Alert function
        function showAlert(message, type = 'info') {
            // Remove existing alerts
            const existingAlert = document.querySelector('.alert');
            if (existingAlert) {
                existingAlert.remove();
            }
            
            const alert = document.createElement('div');
            alert.className = `alert alert-${type === 'danger' ? 'danger' : type === 'success' ? 'success' : 'info'}`;
            alert.innerHTML = `
                <i class="fas fa-${type === 'danger' ? 'exclamation-circle' : type === 'success' ? 'check-circle' : 'info-circle'}"></i>
                ${message}
            `;
            
            document.querySelector('.container').insertBefore(alert, document.querySelector('.container').firstChild);
            
            setTimeout(() => {
                if (alert.parentNode) {
                    alert.remove();
                }
            }, 3000);
        }

        // Close search results when clicking outside
        document.addEventListener('click', function(e) {
            if (!searchResults.contains(e.target) && e.target !== searchInput) {
                searchResults.style.display = 'none';
            }
        });

        // Menu toggle
        document.getElementById('menuToggle').addEventListener('click', function() {
            document.getElementById('sidebar').classList.toggle('active');
        });

        // Update current time
        function updateTime() {
            const now = new Date();
            const timeString = now.toLocaleTimeString([], {hour: '2-digit', minute:'2-digit'});
            const dateString = now.toLocaleDateString();
            document.getElementById('currentTime').textContent = `${dateString} ${timeString}`;
        }

        // Initialize on page load
        document.addEventListener('DOMContentLoaded', function() {
            initializeMedicineTable();
            updateTotals();
            updateTime();
            setInterval(updateTime, 60000);
            
            // Focus search if patient info is loaded
            <% if (patientInfo.length() > 0) { %>
                searchInput.focus();
            <% } %>
        });

        // Enter key to add medicine
        searchInput.addEventListener('keypress', function(e) {
            if (e.key === 'Enter') {
                e.preventDefault();
                addToCart();
            }
        });

        // Enter key on quantity field
        document.getElementById('quantity').addEventListener('keypress', function(e) {
            if (e.key === 'Enter') {
                e.preventDefault();
                addToCart();
            }
        });
    </script>
</body>
</html>