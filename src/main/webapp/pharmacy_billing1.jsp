<%@ page isELIgnored="true" %>
<%@ page language="java" contentType="text/html; charset=UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ page import="javax.servlet.http.HttpSession" %>
<%@ page import="org.json.JSONArray" %>
<%@ page import="org.json.JSONObject" %>
<%@ page import="java.util.Base64" %>
<%
Integer userId = (Integer) session.getAttribute("userId");
String role = (String) session.getAttribute("role");
Integer hospitalId = (Integer) session.getAttribute("hospitalId");
Integer pharmacyId = (Integer) session.getAttribute("pharmacyId");
String name = (String) session.getAttribute("name");
String pharmacyName = "Pharmacy";
String hospitalName = "";
String billerName = "";

if (userId == null || role == null || !"pharmacy_biller".equals(role)) {
    response.sendRedirect("login.jsp?error=unauthorized");
    return;
}
%>

<%
try {
    Connection c = com.hospital.util.DBConnection.getConnection();
    PreparedStatement ps2 = c.prepareStatement(
        "SELECT p.name AS pharmacy_name, h.name AS hospital_name," +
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
        "WHERE m.pharmacy_id = ? " +
        "AND m.status = 'ACTIVE' " +
        "AND s.quantity > 0 " +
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
        obj.put("batch_no", rs.getString("batch_no"));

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
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Pharmacy Sales - Care Suite</title>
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
            --primary-dark: #1b5e20;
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

        /* Cards */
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
            gap: 10px;
        }

        .card-header h2 {
            font-size: 18px;
            font-weight: 600;
        }

        .card-body {
            padding: 25px;
        }

        /* Customer Information */
        .customer-form {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
            gap: 20px;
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
            display: flex;
            align-items: center;
            gap: 5px;
        }

        .form-label.required::after {
            content: "*";
            color: var(--danger);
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

        .btn-sm {
            padding: 8px 15px;
            font-size: 13px;
        }

        /* Medicine Search & Table */
        .medicine-search {
            background: var(--light-bg);
            padding: 15px;
            border-radius: 8px;
            margin-bottom: 20px;
        }

        .search-input-wrapper {
            position: relative;
        }

        .search-results {
            position: absolute;
            top: 100%;
            left: 0;
            right: 0;
            background: var(--white);
            border: 1px solid var(--light-gray);
            border-top: none;
            border-radius: 0 0 8px 8px;
            max-height: 300px;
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

        /* Status Badges */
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

        /* Cart Section */
        .cart-section {
            position: sticky;
            top: 100px;
        }

        .cart-items {
            max-height: 400px;
            overflow-y: auto;
            margin-bottom: 20px;
        }

        .cart-item {
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding: 15px;
            border-bottom: 1px solid var(--light-gray);
            background: var(--light-bg);
            border-radius: 8px;
            margin-bottom: 10px;
        }

        .cart-item-info {
            flex: 1;
        }

        .cart-item-name {
            font-weight: 600;
            color: var(--dark);
            margin-bottom: 5px;
        }

        .cart-item-details {
            font-size: 12px;
            color: var(--gray);
        }

        .cart-item-qty {
            display: flex;
            align-items: center;
            gap: 10px;
            margin: 0 15px;
        }

        .qty-input {
            width: 60px;
            padding: 6px;
            border: 1px solid var(--light-gray);
            border-radius: 6px;
            text-align: center;
            font-weight: 500;
            background: var(--white);
        }

        .qty-btn {
            width: 30px;
            height: 30px;
            border: none;
            border-radius: 6px;
            background: var(--light-gray);
            color: var(--dark);
            cursor: pointer;
            display: flex;
            align-items: center;
            justify-content: center;
        }

        .qty-btn:hover {
            background: var(--primary);
            color: white;
        }

        .cart-item-price {
            font-weight: 600;
            color: var(--primary-dark);
            min-width: 80px;
            text-align: right;
        }

        .remove-item {
            background: none;
            border: none;
            color: var(--danger);
            cursor: pointer;
            font-size: 16px;
            margin-left: 10px;
        }

        /* Summary */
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

        /* Payment Section */
        .payment-section {
            background: var(--light-bg);
            padding: 20px;
            border-radius: 8px;
            margin-top: 20px;
        }

        .payment-methods {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(120px, 1fr));
            gap: 10px;
            margin-bottom: 20px;
            
        }

        .payment-method {
            padding: 12px;
            border: 2px solid var(--light-gray);
            border-radius: 8px;
            text-align: center;
            cursor: pointer;
            transition: all 0.3s ease;
        }

        .payment-method:hover {
            border-color: var(--primary);
        }

        .payment-method.active {
            border-color: var(--primary);
            background: var(--primary-light);
        }

        .payment-method i {
            font-size: 24px;
            margin-bottom: 8px;
            display: block;
        }

        /* Empty States */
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

        /* Alert */
        .alert {
            padding: 15px;
            border-radius: 8px;
            margin-bottom: 20px;
            display: flex;
            align-items: center;
            gap: 10px;
            animation: slideIn 0.3s ease;
        }

        @keyframes slideIn {
            from {
                transform: translateY(-20px);
                opacity: 0;
            }
            to {
                transform: translateY(0);
                opacity: 1;
            }
        }

        .alert-success {
            background: #d1fae5;
            color: #065f46;
            border: 1px solid #a7f3d0;
        }

        .alert-danger {
            background: #fee2e2;
            color: #991b1b;
            border: 1px solid #fecaca;
        }

        .alert-warning {
            background: #fef3c7;
            color: #92400e;
            border: 1px solid #fde68a;
        }

        .alert-info {
            background: #dbeafe;
            color: #1e40af;
            border: 1px solid #bfdbfe;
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

        /* Layout */
        .main-layout {
            display: grid;
            grid-template-columns: 2fr 1fr;
            gap: 25px;
        }

        /* Responsive */
        @media (max-width: 1200px) {
            .main-layout {
                grid-template-columns: 1fr;
            }
            
            .cart-section {
                position: static;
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
        }

        @media (max-width: 768px) {
            .container {
                padding: 15px;
            }
            
            .customer-form {
                grid-template-columns: 1fr;
            }
            
            .top-header {
                padding: 15px;
            }
            
            .card-body {
                padding: 20px;
            }
        }
        /* QR Modal */
        .modal {
            display: none;
            position: fixed;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            background: rgba(0, 0, 0, 0.5);
            z-index: 2000;
            align-items: center;
            justify-content: center;
            animation: fadeIn 0.3s ease;
        }

        @keyframes fadeIn {
            from { opacity: 0; }
            to { opacity: 1; }
        }

        .modal-content {
            background: var(--white);
            border-radius: 16px;
            width: 90%;
            max-width: 500px;
            overflow: hidden;
            box-shadow: 0 20px 60px rgba(0, 0, 0, 0.3);
            animation: slideUp 0.4s ease;
        }

        @keyframes slideUp {
            from { 
                transform: translateY(50px) scale(0.9);
                opacity: 0;
            }
            to { 
                transform: translateY(0) scale(1);
                opacity: 1;
            }
        }

        .modal-header {
            background: linear-gradient(135deg, var(--primary) 0%, var(--primary-dark) 100%);
            color: white;
            padding: 20px 25px;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }

        .modal-header h3 {
            font-size: 20px;
            font-weight: 600;
        }

        .modal-close {
            background: none;
            border: none;
            color: white;
            font-size: 24px;
            cursor: pointer;
            width: 36px;
            height: 36px;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            transition: all 0.3s ease;
        }

        .modal-close:hover {
            background: rgba(255, 255, 255, 0.2);
        }

        .modal-body {
            padding: 30px;
            text-align: center;
        }

        .qr-container {
            margin: 20px auto;
            padding: 20px;
            background: var(--light-bg);
            border-radius: 12px;
            display: inline-block;
            border: 2px dashed var(--primary);
        }

        #qrCode {
            width: 200px;
            height: 200px;
            margin: 0 auto;
            background: white;
            padding: 10px;
            border-radius: 8px;
        }

        .qr-info {
            margin-top: 20px;
            padding: 15px;
            background: var(--primary-light);
            border-radius: 8px;
            text-align: left;
        }

        .qr-info-item {
            display: flex;
            justify-content: space-between;
            margin-bottom: 8px;
            font-size: 14px;
        }

        .qr-info-label {
            color: var(--gray);
            font-weight: 500;
        }

        .qr-info-value {
            color: var(--dark);
            font-weight: 600;
        }

        .modal-actions {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 15px;
            margin-top: 25px;
        }

        .modal-btn {
            padding: 12px;
            border: none;
            border-radius: 8px;
            font-weight: 500;
            cursor: pointer;
            transition: all 0.3s ease;
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 8px;
        }

        .modal-btn-print {
            background: linear-gradient(135deg, var(--primary) 0%, var(--primary-dark) 100%);
            color: white;
        }

        .modal-btn-print:hover {
            transform: translateY(-2px);
            box-shadow: 0 6px 15px rgba(16, 185, 129, 0.3);
        }

        .modal-btn-download {
            background: var(--secondary);
            color: white;
        }

        .modal-btn-download:hover {
            background: #2563eb;
            transform: translateY(-2px);
            box-shadow: 0 6px 15px rgba(59, 130, 246, 0.3);
        }

        /* Invoice Styles */
        .invoice-container {
            background: white;
            border-radius: 12px;
            padding: 30px;
            box-shadow: 0 4px 20px rgba(0,0,0,0.1);
            max-width: 400px;
            margin: 0 auto;
        }

        .invoice-header { 
            text-align: center; 
            margin-bottom: 25px; 
            padding-bottom: 20px;
            border-bottom: 3px solid var(--primary);
        }

        .invoice-header h2 { 
            color: var(--primary); 
            margin-bottom: 10px; 
            font-size: 24px;
        }

        .invoice-number {
            background: var(--primary-light);
            padding: 8px 15px;
            border-radius: 20px;
            font-size: 13px;
            color: var(--primary-dark);
            margin-top: 10px;
            display: inline-block;
            font-weight: 600;
        }

        .payment-status {
            position: absolute;
            top: 15px;
            right: 15px;
            padding: 6px 12px;
            border-radius: 20px;
            font-size: 12px;
            font-weight: 600;
        }

        .status-paid {
            background: #d1fae5;
            color: #065f46;
        }

        .status-pending {
            background: #fef3c7;
            color: #92400e;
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
                    <a href="pharmacy_billing.jsp" class="nav-link">
                        <i class="fas fa-pills nav-icon"></i>
                        <span class="nav-text">Prescription Billing</span>
                    </a>
                </li>
                <li class="nav-item">
                    <a href="pharmacy_billing1.jsp" class="nav-link active">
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
                <h1>Pharmacy Sales Counter</h1>
                <p>Direct medicine sales and billing</p>
            </div>
            
            <div class="header-actions">
                <div class="notification-icon">
                    <i class="fas fa-bell"></i>
                    <span class="notification-badge">2</span>
                </div>
                <div class="current-time" id="currentTime"></div>
            </div>
        </div>

        <!-- Main Container -->
        <div class="container">
            <!-- Alert Area -->
            <div id="alertArea"></div>
            
            <div class="main-layout">
                <!-- Left Column: Customer & Medicines -->
                <div>
                    <!-- Customer Information -->
                    <div class="card">
                        <div class="card-header">
                            <i class="fas fa-user"></i>
                            <h2>Customer Information</h2>
                        </div>
                        <div class="card-body">
                            <div class="customer-form">
                                <div class="form-group">
                                    <label class="form-label required">
                                        <i class="fas fa-user"></i> Customer Name
                                    </label>
                                    <input type="text" class="form-control" id="customerName" 
                                           placeholder="Enter customer name" required>
                                </div>
                                
                                <div class="form-group">
                                    <label class="form-label">
                                        <i class="fas fa-phone"></i> Phone Number
                                    </label>
                                    <input type="tel" class="form-control" id="customerPhone" 
                                           placeholder="Enter phone number">
                                </div>
                                
                                <div class="form-group">
                                    <label class="form-label">
                                        <i class="fas fa-envelope"></i> Email (Optional)
                                    </label>
                                    <input type="email" class="form-control" id="customerEmail" 
                                           placeholder="Enter email address">
                                </div>
                                
                                <div class="form-group">
                                    <label class="form-label">
                                        <i class="fas fa-map-marker-alt"></i> Address (Optional)
                                    </label>
                                    <textarea class="form-control" id="customerAddress" 
                                              placeholder="Enter address" rows="2"></textarea>
                                </div>
                            </div>
                        </div>
                    </div>

                    <!-- Medicine Search & Selection -->
                    <div class="card">
                        <div class="card-header">
                            <i class="fas fa-search"></i>
                            <h2>Search & Add Medicines</h2>
                        </div>
                        <div class="card-body">
                            <div class="medicine-search">
                                <div class="search-input-wrapper">
                                    <input type="text" class="form-control" id="searchMedicine" 
                                           placeholder="Search by medicine name, category, or manufacturer...">
                                    <div class="search-results" id="searchResults"></div>
                                </div>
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
                </div>

                <!-- Right Column: Cart & Summary -->
                <div class="cart-section">
                    <!-- Cart Items -->
                    <div class="card">
                        <div class="card-header">
                            <i class="fas fa-shopping-cart"></i>
                            <h2>Current Sale</h2>
                            <span class="cart-badge" id="itemCount" style="background: white; color: var(--primary); padding: 4px 12px; border-radius: 20px; font-size: 14px;">0 items</span>
                        </div>
                        <div class="card-body">
                            <div class="cart-items" id="cartItems">
                                <div class="empty-state">
                                    <i class="fas fa-shopping-cart"></i>
                                    <div style="margin-top: 10px;">No items added yet</div>
                                    <p style="font-size: 12px; margin-top: 5px;">Search and add medicines to begin</p>
                                </div>
                            </div>
                            
                            <div class="summary-item">
                                <span>Subtotal</span>
                                <span class="summary-value">₹ <span id="subtotal">0.00</span></span>
                            </div>
                            
                            <div class="summary-item">
                                <span>Discount (₹)</span>
                                <input type="number" class="form-control" id="discount" 
                                       value="0" min="0" style="width: 120px; text-align: right; float: right;" 
                                       oninput="updateTotals()">
                            </div>
                            
                            <div class="summary-item">
                                <span>Tax (5%)</span>
                                <span class="summary-value">₹ <span id="tax">0.00</span></span>
                            </div>
                            
                            <div class="summary-item total">
                                <span>Total Amount</span>
                                <span class="summary-value">₹ <span id="totalAmount">0.00</span></span>
                            </div>
                        </div>
                    </div>

                    <!-- Payment Section -->
                    <div class="card">
                        <div class="card-header">
                            <i class="fas fa-credit-card"></i>
                            <h2>Payment Details</h2>
                        </div>
                        <div class="card-body">
                            <div class="payment-section">
                                <div class="payment-methods">
                                    <div class="payment-method active" data-method="cash">
                                        <i class="fas fa-money-bill-wave"></i>
                                        <div>Cash</div>
                                    </div>
                                    <div class="payment-method" data-method="card">
                                        <i class="fas fa-plus"></i>
                                        <div></div>
                                    </div>
                                    <div class="payment-method" data-method="upi">
                                        <i class="fas fa-plus"></i>
                                        <div></div>
                                    </div>
                                    <div class="payment-method" data-method="qr">
                                        <i class="fas fa-plus"></i>
                                        <div></div>
                                    </div>
                                </div>
                                
                                <div id="cashPaymentSection" style="display: block;">
                                    <div class="form-group">
                                        <label class="form-label">Tendered Amount (₹)</label>
                                        <input type="number" class="form-control" id="tenderedAmount" 
                                               value="0" min="0" oninput="calculateChange()">
                                    </div>
                                    
                                    <div class="summary-item">
                                        <span>Change Due</span>
                                        <span class="summary-value">₹ <span id="changeDue">0.00</span></span>
                                    </div>
                                </div>
                                
                                <div id="qrPaymentSection" style="display: none;">
                                    <div class="form-group">
                                        <label class="form-label">Generate QR for Payment</label>
                                        <div style="text-align: center; margin: 20px 0;">
                                            <div id="paymentQrCode"></div>
                                            <p style="font-size: 12px; color: var(--gray); margin-top: 10px;">
                                                Scan this QR code to pay via UPI/Google Pay/PhonePe
                                            </p>
                                        </div>
                                    </div>
                                </div>
                                
                                <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 10px; margin-top: 20px;">
                                    <button class="btn btn-outline" onclick="clearSale()">
                                        <i class="fas fa-trash-alt"></i> Clear Sale
                                    </button>
                                    <button class="btn btn-success" onclick="processSale()">
                                        <i class="fas fa-check-circle"></i> Complete Sale
                                    </button>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <!-- QR Code Modal -->
    <div class="modal" id="qrModal">
        <div class="modal-content">
            <div class="modal-header">
                <h3>Payment QR Code</h3>
                <button class="modal-close" onclick="closeQrModal()">
                    <i class="fas fa-times"></i>
                </button>
            </div>
            <div class="modal-body">
                <div class="qr-container">
                    <div id="qrCode"></div>
                </div>
                
                <div class="qr-info">
                    <div class="qr-info-item">
                        <span class="qr-info-label">Invoice Number:</span>
                        <span class="qr-info-value" id="qrInvoiceNumber">INV-001</span>
                    </div>
                    <div class="qr-info-item">
                        <span class="qr-info-label">Customer Name:</span>
                        <span class="qr-info-value" id="qrCustomerName">John Doe</span>
                    </div>
                    <div class="qr-info-item">
                        <span class="qr-info-label">Total Amount:</span>
                        <span class="qr-info-value" id="qrTotalAmount">₹0.00</span>
                    </div>
                    <div class="qr-info-item">
                        <span class="qr-info-label">Payment Method:</span>
                        <span class="qr-info-value" id="qrPaymentMethod">QR Code</span>
                    </div>
                    <div class="qr-info-item">
                        <span class="qr-info-label">Generated On:</span>
                        <span class="qr-info-value" id="qrGeneratedTime">--</span>
                    </div>
                </div>
                
                <div class="modal-actions">
                    <button class="modal-btn modal-btn-print" onclick="printQR()">
                        <i class="fas fa-print"></i> Print QR
                    </button>
                    <button class="modal-btn modal-btn-download" onclick="downloadQR()">
                        <i class="fas fa-download"></i> Download QR
                    </button>
                </div>
            </div>
        </div>
    </div>
    
    <script>
    const pharmacyName = "<%= pharmacyName.replace("\"", "\\\"") %>";
</script>

<script src="<%= request.getContextPath() %>/qrcode.min.js"></script>
    

    <script>
        const medicines = <%= medicineArray.toString() %>;
        let cart = [];
        let currentMedicine = null;
        let selectedPaymentMethod = 'cash';
        let currentInvoiceNumber = '';
        
        // Initialize medicine table
        function initializeMedicineTable() {
            const tbody = document.getElementById('medicineTableBody');
            tbody.innerHTML = '';
            
            medicines.forEach(med => {
                const row = document.createElement('tr');
                row.innerHTML = `
                    <td>
                        <div style="font-weight: 600;">${med.medicine_name}</div>
                        <div style="font-size: 12px; color: var(--gray);">Batch: ${med.batch_no}</div>
                    </td>
                    <td>${med.category}</td>
                    <td>${med.manufacturer}</td>
                    <td style="font-weight: 600; color: var(--primary-dark);">₹${med.price.toFixed(2)}</td>
                    <td>
                        <span class="status-badge ${med.stock.quantity > 0 ? 'status-instock' : 'status-outstock'}">
                            ${med.stock.quantity} units
                        </span>
                    </td>
                    <td>
                        ${med.stock.quantity > 0 ? 
                            `<button class="btn btn-sm btn-primary" onclick="addMedicineToCart(${med.medicine_id})">
                                <i class="fas fa-plus"></i> Add
                            </button>` : 
                            '<span style="color: var(--gray); font-size: 12px;"><i class="fas fa-times-circle"></i> Out of stock</span>'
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
            
            // Automatically add to cart
            addMedicineToCart(medicine.medicine_id);
        }

        function addMedicineToCart(medicineId) {
            const medicine = medicines.find(m => m.medicine_id === medicineId);
            if (!medicine) return;
            
            // Check if customer name is entered
            const customerName = document.getElementById('customerName').value.trim();
            if (!customerName) {
                showAlert('Please enter customer name first', 'warning');
                document.getElementById('customerName').focus();
                return;
            }
            
            // Check if already in cart
            const existingItem = cart.find(item => item.medicine_id === medicine.medicine_id);
            
            if (existingItem) {
                // Increase quantity if in stock
                if (existingItem.quantity >= medicine.stock.quantity) {
                    showAlert(`Only ${medicine.stock.quantity} units available in stock!`, 'warning');
                    return;
                }
                existingItem.quantity += 1;
                showAlert(`Increased quantity for ${medicine.medicine_name}`, 'success');
            } else {
                // Add new item
                cart.push({
                    ...medicine,
                    quantity: 1
                });
                showAlert(`${medicine.medicine_name} added to cart`, 'success');
            }
            
            updateCartDisplay();
            updateTotals();
            searchInput.value = '';
            currentMedicine = null;
        }

        function updateCartDisplay() {
            const cartItems = document.getElementById('cartItems');
            const itemCount = document.getElementById('itemCount');
            
            itemCount.textContent = `${cart.length} ${cart.length === 1 ? 'item' : 'items'}`;
            
            if (cart.length === 0) {
                cartItems.innerHTML = `
                    <div class="empty-state">
                        <i class="fas fa-shopping-cart"></i>
                        <div style="margin-top: 10px;">No items added yet</div>
                        <p style="font-size: 12px; margin-top: 5px;">Search and add medicines to begin</p>
                    </div>
                `;
                return;
            }
            
            cartItems.innerHTML = cart.map((item, index) => `
                <div class="cart-item">
                    <div class="cart-item-info">
                        <div class="cart-item-name">${item.medicine_name}</div>
                        <div class="cart-item-details">
                            ${item.manufacturer} • Batch: ${item.batch_no}
                        </div>
                    </div>
                    
                    <div class="cart-item-qty">
                        <button class="qty-btn" onclick="updateCartQuantity(${index}, ${item.quantity - 1})">
                            <i class="fas fa-minus"></i>
                        </button>
                        <input type="number" class="qty-input" value="${item.quantity}" 
                               min="1" max="${item.stock.quantity}"
                               onchange="updateCartQuantity(${index}, this.value)">
                        <button class="qty-btn" onclick="updateCartQuantity(${index}, ${item.quantity + 1})">
                            <i class="fas fa-plus"></i>
                        </button>
                    </div>
                    
                    <div class="cart-item-price">
                        ₹${(item.price * item.quantity).toFixed(2)}
                    </div>
                    
                    <button class="remove-item" onclick="removeFromCart(${index})" title="Remove item">
                        <i class="fas fa-trash"></i>
                    </button>
                </div>
            `).join('');
        }

        function updateCartQuantity(index, newQty) {
            const qty = parseInt(newQty);
            if (isNaN(qty) || qty < 1) {
                showAlert('Quantity must be at least 1', 'warning');
                updateCartDisplay();
                return;
            }
            
            if (qty > cart[index].stock.quantity) {
                showAlert(`Only ${cart[index].stock.quantity} units available!`, 'warning');
                updateCartDisplay();
                return;
            }
            
            cart[index].quantity = qty;
            updateCartDisplay();
            updateTotals();
        }

        function removeFromCart(index) {
            const itemName = cart[index].medicine_name;
            cart.splice(index, 1);
            updateCartDisplay();
            updateTotals();
            showAlert(`${itemName} removed from cart`, 'info');
        }

        function updateTotals() {
            let subtotal = 0;
            
            cart.forEach(item => {
                subtotal += item.price * item.quantity;
            });
            
            const discount = parseFloat(document.getElementById('discount').value) || 0;
            const tax = subtotal * 0.05; // 5% tax
            const total = Math.max(0, subtotal + tax - discount);
            
            document.getElementById('subtotal').textContent = subtotal.toFixed(2);
            document.getElementById('tax').textContent = tax.toFixed(2);
            document.getElementById('totalAmount').textContent = total.toFixed(2);
            
            calculateChange();
        }

        function calculateChange() {
            const total = parseFloat(document.getElementById('totalAmount').textContent);
            const tendered = parseFloat(document.getElementById('tenderedAmount').value) || 0;
            const change = tendered - total;
            
            const changeElement = document.getElementById('changeDue');
            changeElement.textContent = Math.max(0, change).toFixed(2);
            
            // Color coding
            if (change < 0) {
                changeElement.style.color = 'var(--danger)';
            } else {
                changeElement.style.color = 'var(--success)';
            }
        }

        function clearSale() {
            if (cart.length === 0 && document.getElementById('customerName').value === '') return;
            
            if (confirm('Clear current sale? This will remove all items and customer information.')) {
                cart = [];
                document.getElementById('customerName').value = '';
                document.getElementById('customerPhone').value = '';
                document.getElementById('customerEmail').value = '';
                document.getElementById('customerAddress').value = '';
                document.getElementById('discount').value = '0';
                document.getElementById('tenderedAmount').value = '0';
                
                updateCartDisplay();
                updateTotals();
                showAlert('Sale cleared successfully', 'info');
                
                // Reset payment method
                document.querySelectorAll('.payment-method').forEach(method => {
                    method.classList.remove('active');
                });
                document.querySelector('.payment-method[data-method="cash"]').classList.add('active');
                selectedPaymentMethod = 'cash';
                togglePaymentSections('cash');
            }
        }

        async function processSale() {
            // Validate customer name
            const customerName = document.getElementById('customerName').value.trim();
            if (!customerName) {
                showAlert('Please enter customer name', 'warning');
                document.getElementById('customerName').focus();
                return;
            }
            
            // Validate cart
            if (cart.length === 0) {
                showAlert('Please add at least one medicine to the cart', 'warning');
                return;
            }
            
            // Validate payment
            const total = parseFloat(document.getElementById('totalAmount').textContent);

            if (selectedPaymentMethod === 'cash') {
                const tendered = parseFloat(document.getElementById('tenderedAmount').value) || 0;
                if (tendered < total) {
                    showAlert('Tendered amount is less than total amount', 'warning');
                    document.getElementById('tenderedAmount').focus();
                    return;
                }
            }
            
            // Generate invoice number
            currentInvoiceNumber = 'INV-' + Date.now() + '-' + Math.random().toString(36).substr(2, 9).toUpperCase();
            
            // Prepare sale data
            const saleData = {
                invoice_number: currentInvoiceNumber,
                customer: {
                    name: customerName,
                    phone: document.getElementById('customerPhone').value.trim(),
                    email: document.getElementById('customerEmail').value.trim(),
                    address: document.getElementById('customerAddress').value.trim()
                },
                items: cart.map(item => ({
                    medicine_id: item.medicine_id,
                    medicine_name: item.medicine_name,
                    batch_no: item.batch_no,
                    quantity: item.quantity,
                    price: item.price,
                    total: item.price * item.quantity
                })),
                subtotal: parseFloat(document.getElementById('subtotal').textContent),
                discount: parseFloat(document.getElementById('discount').value) || 0,
                tax: parseFloat(document.getElementById('tax').textContent),
                total: total,
                payment_method: selectedPaymentMethod,
                tendered: parseFloat(document.getElementById('tenderedAmount').value) || 0,
                change: parseFloat(document.getElementById('changeDue').textContent),
                sale_date: new Date().toISOString(),
                pharmacy_id: <%= pharmacyId %>,
                user_id: <%= userId %>
            };
            
            try {
                // Show loading
                const originalText = document.querySelector('.btn-success').innerHTML;
                document.querySelector('.btn-success').innerHTML = '<span class="loading"></span> Processing...';
                document.querySelector('.btn-success').disabled = true;
                
                // Save sale to database
                const saved = await saveSaleToDatabase(saleData);
                
                if (saved) {
                    // Generate QR code
                    if (selectedPaymentMethod === 'qr') {
                        generateQRCode(saleData);
                        showAlert('Sale saved successfully! QR code generated.', 'success');
                    } else {
                        // Generate invoice
                        generateInvoice(saleData);
                        showAlert('Sale completed successfully! Invoice generated.', 'success');
                    }
                    
                    // Reset form for next sale
                    cart = [];
                    document.getElementById('customerName').value = '';
                    document.getElementById('customerPhone').value = '';
                    document.getElementById('customerEmail').value = '';
                    document.getElementById('customerAddress').value = '';
                    document.getElementById('discount').value = '0';
                    document.getElementById('tenderedAmount').value = '0';
                    
                    updateCartDisplay();
                    updateTotals();
                }
                
                // Reset button
                document.querySelector('.btn-success').innerHTML = originalText;
                document.querySelector('.btn-success').disabled = false;
                
            } catch (error) {
                console.error('Error:', error);
                showAlert('Error processing sale. Please try again.', 'danger');
                document.querySelector('.btn-success').innerHTML = originalText;
                document.querySelector('.btn-success').disabled = false;
            }
        }

        async function saveSaleToDatabase(saleData) {
            try {
                const response = await fetch('SaveSaleServlet', {
                    method: 'POST',
                    headers: {
                        'Content-Type': 'application/json'
                    },
                    body: JSON.stringify(saleData)
                });
                
                const result = await response.json();
                return result.success;
            } catch (error) {
                console.error('Error saving sale:', error);
                return false;
            }
        }

        function generateQRCode(saleData) {

            const qrCodeContainer = document.getElementById('qrCode');
            qrCodeContainer.innerHTML = '';

            const upiId = 'yourpharmacy@upi'; // TODO: real UPI
            const amount = saleData.total;
            const customerName = saleData.customer.name;
            const invoiceNumber = saleData.invoice_number;

            const upiUrl =
                `upi://pay?pa=${upiId}` +
                `&pn=${encodeURIComponent(pharmacyName)}` +
                `&am=${amount}` +
                `&tn=${encodeURIComponent('Invoice ' + invoiceNumber + ' - ' + customerName)}` +
                `&cu=INR`;

            const canvas = document.createElement('canvas');

            QRCode.toCanvas(canvas, upiUrl, {
                width: 200,
                margin: 1,
                color: {
                    dark: '#2e7d32',
                    light: '#ffffff'
                }
            });

            qrCodeContainer.appendChild(canvas);

            // Update QR info
            document.getElementById('qrInvoiceNumber').textContent = invoiceNumber;
            document.getElementById('qrCustomerName').textContent = customerName;
            document.getElementById('qrTotalAmount').textContent = '₹' + amount.toFixed(2);
            document.getElementById('qrPaymentMethod').textContent = 'QR Code (UPI)';
            document.getElementById('qrGeneratedTime').textContent = new Date().toLocaleString();

            // Show modal
            document.getElementById('qrModal').style.display = 'flex';
        }


        function closeQrModal() {
            document.getElementById('qrModal').style.display = 'none';
        }

        function printQR() {
            const printWindow = window.open('', '_blank');
            printWindow.document.write(`
                <html>
                <head>
                    <title>QR Code - ${currentInvoiceNumber}</title>
                    <style>
                        body { font-family: Arial, sans-serif; padding: 20px; text-align: center; }
                        .qr-container { margin: 20px auto; }
                        .info { margin-top: 20px; font-size: 14px; }
                    </style>
                </head>
                <body>
                    <h2>Payment QR Code</h2>
                    <div class="qr-container">
                        ${document.getElementById('qrCode').innerHTML}
                    </div>
                    <div class="info">
                        <p><strong>Invoice:</strong> ${currentInvoiceNumber}</p>
                        <p><strong>Amount:</strong> ₹${document.getElementById('totalAmount').textContent}</p>
                        <p><strong>Scan to pay via UPI</strong></p>
                    </div>
                </body>
                </html>
            `);
            printWindow.document.close();
            printWindow.print();
        }

        function downloadQR() {
            const canvas = document.querySelector('#qrCode canvas');
            if (canvas) {
                const link = document.createElement('a');
                link.download = `QR_Payment_${currentInvoiceNumber}.png`;
                link.href = canvas.toDataURL('image/png');
                link.click();
            }
        }

        function generateInvoice(saleData) {
            const invoiceContent = `
                <!DOCTYPE html>
                <html>
                <head>
                    <title>Care Suite - Pharmacy Invoice</title>
                    <style>
                        body { 
                            font-family: 'Poppins', sans-serif; 
                            padding: 25px; 
                            max-width: 400px; 
                            margin: 0 auto; 
                            background: #f8fafc;
                        }
                        .invoice-container {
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
                        .customer-info { 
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
                        .item-name {
                            flex: 1;
                        }
                        .item-qty {
                            width: 40px;
                            text-align: center;
                        }
                        .item-price {
                            width: 80px;
                            text-align: right;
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
                        .invoice-number {
                            background: #d1fae5;
                            padding: 5px 10px;
                            border-radius: 20px;
                            font-size: 12px;
                            color: #065f46;
                            margin-top: 5px;
                        }
                    </style>
                </head>
                <body>
                    <div class="invoice-container">
                        <div class="header">
                            <div class="logo">🏥 Care Suite Pharmacy</div>
                            <h2>SALES INVOICE</h2>
                            <p>Counter Sale Receipt</p>
                            <div class="invoice-number">
                                Invoice #${saleData.invoice_number}
                            </div>
                        </div>
                        
                        <div class="customer-info">
                            <div class="info-row">
                                <span class="info-label">Customer:</span>
                                <span class="info-value">${saleData.customer.name}</span>
                            </div>
                            ${saleData.customer.phone ? `
                            <div class="info-row">
                                <span class="info-label">Phone:</span>
                                <span class="info-value">${saleData.customer.phone}</span>
                            </div>
                            ` : ''}
                            <div class="info-row">
                                <span class="info-label">Date:</span>
                                <span class="info-value">${new Date().toLocaleString()}</span>
                            </div>
                            <div class="info-row">
                                <span class="info-label">Payment:</span>
                                <span class="info-value">${saleData.payment_method.toUpperCase()}</span>
                            </div>
                        </div>
                        
                        <div class="items-header">
                            <span class="item-name">Item</span>
                            <span class="item-qty">Qty</span>
                            <span class="item-price">Amount</span>
                        </div>
                        
                        ${saleData.items.map(item => `
                            <div class="item-row">
                                <span class="item-name">${item.medicine_name}</span>
                                <span class="item-qty">x${item.quantity}</span>
                                <span class="item-price">₹${item.total.toFixed(2)}</span>
                            </div>
                        `).join('')}
                        
                        <div class="item-row">
                            <span class="item-name">Subtotal:</span>
                            <span></span>
                            <span class="item-price">₹${saleData.subtotal.toFixed(2)}</span>
                        </div>
                        
                        <div class="item-row">
                            <span class="item-name">Tax (5%):</span>
                            <span></span>
                            <span class="item-price">₹${saleData.tax.toFixed(2)}</span>
                        </div>
                        
                        ${saleData.discount > 0 ? `
                        <div class="item-row">
                            <span class="item-name">Discount:</span>
                            <span></span>
                            <span class="item-price">-₹${saleData.discount.toFixed(2)}</span>
                        </div>
                        ` : ''}
                        
                        <div class="item-row total-row">
                            <span class="item-name">TOTAL:</span>
                            <span></span>
                            <span class="item-price">₹${saleData.total.toFixed(2)}</span>
                        </div>
                        
                        ${saleData.payment_method === 'cash' ? `
                        <div class="item-row">
                            <span class="item-name">Paid:</span>
                            <span></span>
                            <span class="item-price">₹${saleData.tendered.toFixed(2)}</span>
                        </div>
                        
                        <div class="item-row">
                            <span class="item-name">Change:</span>
                            <span></span>
                            <span class="item-price">₹${saleData.change.toFixed(2)}</span>
                        </div>
                        ` : ''}
                        
                        <div class="footer">
                            <p>Thank you for your purchase!</p>
                            <p><strong>For your health and wellness</strong></p>
                            <p style="margin-top: 10px; font-size: 11px;">
                                This is a computer generated invoice • Valid without signature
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
            printWindow.document.write(invoiceContent);
            printWindow.document.close();
        }

        // Toggle payment sections
        function togglePaymentSections(method) {
            const cashSection = document.getElementById('cashPaymentSection');
            const qrSection = document.getElementById('qrPaymentSection');
            const qrCodeContainer = document.getElementById('paymentQrCode');
            
            if (method === 'cash') {
                cashSection.style.display = 'block';
                qrSection.style.display = 'none';
                qrCodeContainer.innerHTML = '';
            } else if (method === 'qr') {
                cashSection.style.display = 'none';
                qrSection.style.display = 'block';
                
                // Generate preview QR
                const total = parseFloat(document.getElementById('totalAmount').textContent);
                if (total > 0) {
                    qrCodeContainer.innerHTML = '';
                    const upiId = 'yourpharmacy@upi';
                    const previewUrl = `upi://pay?pa=${upiId}&pn=${encodeURIComponent(pharmacyName)}&am=${total}&tn=${encodeURIComponent('Pharmacy Payment')}&cu=INR`;
                    
                    qrCodeContainer.innerHTML = '';

                    const canvas = document.createElement('canvas');

                    QRCode.toCanvas(canvas, previewUrl, {
                        width: 150,
                        margin: 1
                    });

                    qrCodeContainer.appendChild(canvas);

                }
            } else {
                cashSection.style.display = 'none';
                qrSection.style.display = 'none';
                qrCodeContainer.innerHTML = '';
            }
        }

        // Alert function
        function showAlert(message, type = 'info') {
            const alertArea = document.getElementById('alertArea');
            const alert = document.createElement('div');
            alert.className = `alert alert-${type}`;
            alert.innerHTML = `
                <i class="fas fa-${type === 'danger' ? 'exclamation-circle' : type === 'success' ? 'check-circle' : type === 'warning' ? 'exclamation-triangle' : 'info-circle'}"></i>
                ${message}
            `;
            
            alertArea.appendChild(alert);
            
            setTimeout(() => {
                if (alert.parentNode) {
                    alert.remove();
                }
            }, 3000);
        }

        // Payment method selection
        document.querySelectorAll('.payment-method').forEach(method => {
            method.addEventListener('click', function() {
                document.querySelectorAll('.payment-method').forEach(m => {
                    m.classList.remove('active');
                });
                this.classList.add('active');
                selectedPaymentMethod = this.dataset.method;
                togglePaymentSections(selectedPaymentMethod);
            });
        });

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
            
            // Focus on customer name field
            document.getElementById('customerName').focus();
            
            // Enter key in search field
            searchInput.addEventListener('keypress', function(e) {
                if (e.key === 'Enter') {
                    e.preventDefault();
                    if (currentMedicine) {
                        addMedicineToCart(currentMedicine.medicine_id);
                    }
                }
            });
            
            // Enter key in customer name field to focus search
            document.getElementById('customerName').addEventListener('keypress', function(e) {
                if (e.key === 'Enter') {
                    e.preventDefault();
                    searchInput.focus();
                }
            });
        });
    </script>
    

    
</body>
</html>