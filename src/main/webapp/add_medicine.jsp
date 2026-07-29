<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, java.util.*, java.text.SimpleDateFormat" %>
<%
    Integer pharmacistId = (Integer) session.getAttribute("pharmacist_id");
    String role = (String) session.getAttribute("role");
    String name = (String) session.getAttribute("name");
    String pharmacyName = (String) session.getAttribute("pharmacy_name");
    
    if (pharmacistId == null || role == null || !"pharmacist".equals(role)) {
        response.sendRedirect("login.jsp?error=unauthorized");
        return;
    }
    
    // Get pharmacy_id
    Connection conn = null;
    PreparedStatement pstmt = null;
    ResultSet rs = null;
    Integer pharmacyId = null;
    
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        conn = DriverManager.getConnection(
            "jdbc:mysql://findmyflat-db-poc.mysql.database.azure.com:3306/mediconnect?useSSL=true&requireSSL=true&verifyServerCertificate=false&allowPublicKeyRetrieval=true", 
            "fmfadmin", 
            "@Azure#2025Db!"
        );
        
        String query = "SELECT p.id as pharmacy_id, p.name as pharmacy_name " +
                      "FROM pharmacies p " +
                      "JOIN pharmacists ph ON p.hospital_id = ph.hospital_id " +
                      "WHERE ph.id = ?";
        pstmt = conn.prepareStatement(query);
        pstmt.setInt(1, pharmacistId);
        rs = pstmt.executeQuery();
        
        if (rs.next()) {
            pharmacyId = rs.getInt("pharmacy_id");
            pharmacyName = rs.getString("pharmacy_name");
            session.setAttribute("pharmacy_name", pharmacyName);
        }
    } catch (Exception e) {
        e.printStackTrace();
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
    <title>Add New Medicine | CareSuite Pharmacy</title>
    
    <!-- Bootstrap CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/css/bootstrap.min.css" rel="stylesheet">
    <!-- Font Awesome -->
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    
    <style>
  		:root {
    /* Primary Colors */
    --primary-color: #2e7d32;          /* Primary green */
    --primary-light: #4caf50;          /* Green light */
    --primary-dark: #1b5e20;           /* Green dark */

    /* Secondary & Accent */
    --secondary-color: #26a69a;        /* Teal */
    --accent: #29b6f6;                 /* Accent blue */

    /* Status Colors */
    --success: #4caf50;                /* Success green */
    --warning: #ffc107;                /* Warning yellow */
    --danger: #f44336;                 /* Danger red */

    /* Neutral Colors */
    --light: #f8f9fa;                  /* Light gray */
    --dark-gray: #495057;              /* Dark gray */
    --medium-gray: #e9ecef;            /* Medium gray */

    /* Text */
    --text-dark: #212529;              /* Primary text */
    --text-muted: #6c757d;             /* Muted text */

    /* Borders & UI */
    --border: #e9ecef;

    /* Shadows */
    --shadow: 0 2px 10px rgba(46, 125, 50, 0.08);
    --shadow-lg: 0 4px 20px rgba(46, 125, 50, 0.12);

    /* Radius & Motion */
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

        /* Form Container */
        .form-container {
            background: white;
            border-radius: var(--card-radius);
            padding: 2.5rem;
            margin-bottom: 2rem;
            box-shadow: var(--shadow-lg);
            border: 1px solid var(--medium-gray);
        }

        .form-header {
            display: flex;
            align-items: center;
            gap: 15px;
            margin-bottom: 2rem;
            padding-bottom: 1.5rem;
            border-bottom: 2px solid var(--primary-light);
        }

        .form-header-icon {
            width: 60px;
            height: 60px;
            background: linear-gradient(135deg, var(--primary-color), var(--primary-dark));
            border-radius: 12px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1.8rem;
            color: white;
            box-shadow: 0 8px 16px rgba(59, 130, 246, 0.25);
        }

        .form-title {
            font-size: 1.75rem;
            font-weight: 700;
            color: var(--primary-dark);
            margin: 0;
        }

        .form-subtitle {
            color: var(--dark-gray);
            margin-top: 5px;
            font-size: 1rem;
        }

        /* Form Grid */
        .form-grid {
            display: grid;
            grid-template-columns: repeat(2, 1fr);
            gap: 1.5rem;
            margin-bottom: 2rem;
        }

        .form-group {
            margin-bottom: 1.5rem;
        }

        .form-group.full-width {
            grid-column: 1 / -1;
        }

        .form-label {
            display: block;
            margin-bottom: 0.5rem;
            font-weight: 600;
            color: var(--text-dark);
            font-size: 0.95rem;
        }

        .form-label.required::after {
            content: " *";
            color: var(--danger-color);
        }

        .form-control {
            width: 100%;
            padding: 0.875rem 1rem;
            border: 2px solid var(--medium-gray);
            border-radius: 10px;
            font-size: 1rem;
            transition: var(--transition);
            background: white;
            font-family: inherit;
        }

        .form-control:focus {
            outline: none;
            border-color: var(--primary-color);
            box-shadow: 0 0 0 3px rgba(59, 130, 246, 0.15);
            background: white;
        }

        .form-control.error {
            border-color: var(--danger-color);
            background: #FEF2F2;
        }

        .form-control.success {
            border-color: var(--secondary-color);
            background: #F0FDF4;
        }

        .form-select {
            width: 100%;
            padding: 0.875rem 1rem;
            border: 2px solid var(--medium-gray);
            border-radius: 10px;
            font-size: 1rem;
            background: white;
            cursor: pointer;
            font-family: inherit;
            transition: var(--transition);
        }

        .form-select:focus {
            outline: none;
            border-color: var(--primary-color);
            box-shadow: 0 0 0 3px rgba(59, 130, 246, 0.15);
        }

        .form-textarea {
            min-height: 120px;
            resize: vertical;
        }

        .form-hint {
            font-size: 0.85rem;
            color: var(--dark-gray);
            margin-top: 5px;
            display: block;
        }

        .price-input {
            position: relative;
        }

        .price-input::before {
            content: "₹";
            position: absolute;
            left: 1rem;
            top: 50%;
            transform: translateY(-50%);
            color: var(--text-dark);
            font-weight: 600;
            z-index: 1;
        }

        .price-input .form-control {
            padding-left: 2.5rem;
        }

        /* Preview Section */
        .preview-section {
            background: var(--light-gray);
            border-radius: var(--card-radius);
            padding: 2rem;
            margin-top: 2rem;
            border: 2px dashed var(--primary-light);
        }

        .preview-header {
            display: flex;
            align-items: center;
            gap: 10px;
            margin-bottom: 1.5rem;
        }

        .preview-title {
            font-size: 1.25rem;
            font-weight: 600;
            color: var(--primary-dark);
            margin: 0;
        }

        .preview-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(200px, 1fr));
            gap: 1rem;
        }

        .preview-item {
            background: white;
            padding: 1rem;
            border-radius: 10px;
            box-shadow: var(--shadow);
            border-left: 3px solid var(--primary-color);
        }

        .preview-label {
            font-size: 0.8rem;
            color: var(--dark-gray);
            text-transform: uppercase;
            letter-spacing: 0.5px;
            margin-bottom: 0.5rem;
            font-weight: 600;
        }

        .preview-value {
            font-weight: 600;
            color: var(--text-dark);
            font-size: 0.95rem;
        }

        .status-badge {
            display: inline-flex;
            align-items: center;
            gap: 5px;
            padding: 0.4rem 0.8rem;
            border-radius: 20px;
            font-size: 0.8rem;
            font-weight: 600;
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }

        .status-active {
            background: #D1FAE5;
            color: var(--secondary-color);
        }

        .status-inactive {
            background: #FEE2E2;
            color: var(--danger-color);
        }

        /* Form Actions */
        .form-actions {
            display: flex;
            gap: 1rem;
            margin-top: 2.5rem;
            padding-top: 1.5rem;
            border-top: 1px solid var(--medium-gray);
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

        .btn-success {
            background: linear-gradient(135deg, var(--secondary-color), var(--secondary-dark));
            color: white;
        }

        .btn-success:hover {
            background: linear-gradient(135deg, var(--secondary-dark), #047857);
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

        .btn-outline-primary {
            background: transparent;
            color: var(--primary-color);
            border: 2px solid var(--primary-color);
        }

        .btn-outline-primary:hover {
            background: var(--primary-color);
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
            
            .form-container {
                padding: 1.5rem;
            }
            
            .form-grid {
                grid-template-columns: 1fr;
            }
            
            .form-actions {
                flex-direction: column;
            }
            
            .btn {
                width: 100%;
                justify-content: center;
            }
        }

        @media (max-width: 576px) {
            .preview-grid {
                grid-template-columns: 1fr;
            }
            
            .form-header {
                flex-direction: column;
                text-align: center;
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

        /* Loading Spinner */
        .spinner {
            width: 20px;
            height: 20px;
            border: 3px solid rgba(255, 255, 255, 0.3);
            border-radius: 50%;
            border-top-color: white;
            animation: spin 1s ease-in-out infinite;
            display: inline-block;
        }

        @keyframes spin {
            to { transform: rotate(360deg); }
        }

        /* Input Group */
        .input-group {
            display: flex;
            gap: 1rem;
        }

        .input-group .form-group {
            flex: 1;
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
                    <a href="pharmacy_dashboard.jsp" class="nav-link ">
                        <i class="fas fa-tachometer-alt nav-icon"></i>
                        <span class="nav-text">Dashboard</span>
                    </a>
                </li>
                <li class="nav-item">
                    <a href="add_medicine.jsp" class="nav-link active">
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
                    <h1><i class="fas fa-plus-circle me-2 text-primary"></i>Add New Medicine</h1>
                    <p><i class="fas fa-capsules me-1"></i> Add a new medicine to your pharmacy inventory</p>
                </div>
                <div class="header-actions">
                    <a href="pharmacy-medicines.jsp" class="btn btn-secondary">
                        <i class="fas fa-arrow-left"></i> Back to Medicines
                    </a>
                </div>
            </div>

            <!-- Alerts -->
            <% if (request.getAttribute("success") != null) { %>
                <div class="alert alert-success">
                    <i class="fas fa-check-circle"></i>
                    <strong>Success!</strong> <%= request.getAttribute("success") %>
                    <a href="pharmacy-add-medicine.jsp" class="ms-auto fw-semibold text-decoration-none">
                        <i class="fas fa-plus me-1"></i> Add Another
                    </a>
                </div>
            <% } %>
            
            <% if (request.getAttribute("error") != null) { %>
                <div class="alert alert-danger">
                    <i class="fas fa-exclamation-circle"></i>
                    <strong>Error!</strong> <%= request.getAttribute("error") %>
                </div>
            <% } %>
            
            <% if (pharmacyId == null) { %>
                <div class="alert alert-danger">
                    <i class="fas fa-exclamation-triangle"></i>
                    Could not retrieve pharmacy information. Please contact administrator.
                </div>
            <% } else { %>

            <div class="form-container">
                <div class="form-header">
                    <div class="form-header-icon">
                        <i class="fas fa-pills"></i>
                    </div>
                    <div>
                        <h2 class="form-title">Medicine Details</h2>
                        <p class="form-subtitle">Fill in all required fields to add a new medicine to inventory</p>
                    </div>
                </div>

                <form id="medicineForm" action="MedicineServlet" method="POST" onsubmit="return validateForm()">
                    <input type="hidden" name="action" value="add">
                    <input type="hidden" name="pharmacy_id" value="<%= pharmacyId %>">
                    
                    <div class="alert alert-info mb-4">
                        <i class="fas fa-info-circle"></i>
                        All fields marked with <span class="text-danger">*</span> are required.
                    </div>

                    <div class="form-grid">
                        <!-- Medicine Name -->
                        <div class="form-group">
                            <label class="form-label required">Medicine Name</label>
                            <input type="text" name="medicine_name" class="form-control" 
                                   placeholder="Enter medicine name" required
                                   oninput="updatePreview('name', this.value)">
                            <span class="form-hint">Brand or generic name</span>
                        </div>
                        
                        <!-- Category -->
                        <div class="form-group">
                            <label class="form-label required">Category</label>
                            <select name="category" class="form-select" required
                                    onchange="updatePreview('category', this.value)">
                                <option value="">Select Category</option>
                                <option value="Analgesics">Analgesics (Pain Relief)</option>
                                <option value="Antibiotics">Antibiotics</option>
                                <option value="Antipyretics">Antipyretics (Fever)</option>
                                <option value="Antihistamines">Antihistamines (Allergy)</option>
                                <option value="Antacids">Antacids</option>
                                <option value="Vitamins">Vitamins & Supplements</option>
                                <option value="Cardiac">Cardiac Medicines</option>
                                <option value="Diabetic">Diabetic Care</option>
                                <option value="Dermatological">Dermatological</option>
                                <option value="Ophthalmic">Ophthalmic (Eye Care)</option>
                                <option value="Respiratory">Respiratory</option>
                                <option value="Gastrointestinal">Gastrointestinal</option>
                                <option value="Neurological">Neurological</option>
                                <option value="Psychiatric">Psychiatric</option>
                                <option value="Other">Other</option>
                            </select>
                        </div>
                        
                        <!-- Manufacturer -->
                        <div class="form-group">
                            <label class="form-label required">Manufacturer</label>
                            <input type="text" name="manufacturer" class="form-control" 
                                   placeholder="Enter manufacturer name" required
                                   oninput="updatePreview('manufacturer', this.value)">
                        </div>
                        
                        <!-- Generic Name -->
                        <div class="form-group">
                            <label class="form-label">Generic Name</label>
                            <input type="text" name="generic_name" class="form-control" 
                                   placeholder="Enter generic name (if different)"
                                   oninput="updatePreview('generic', this.value)">
                            <span class="form-hint">Leave blank if same as medicine name</span>
                        </div>
                        
                        <!-- Price -->
                        <div class="form-group">
                            <label class="form-label required">Price per Unit (₹)</label>
                            <div class="price-input">
                                <input type="number" name="price" class="form-control" 
                                       step="0.01" min="0" required
                                       placeholder="0.00"
                                       oninput="updatePreview('price', this.value)">
                            </div>
                            <span class="form-hint">Price in Indian Rupees</span>
                        </div>
                        
                        <!-- Dosage Form -->
                        <div class="form-group">
                            <label class="form-label">Dosage Form</label>
                            <select name="dosage_form" class="form-select"
                                    onchange="updatePreview('dosage', this.value)">
                                <option value="">Select Form</option>
                                <option value="Tablet">Tablet</option>
                                <option value="Capsule">Capsule</option>
                                <option value="Syrup">Syrup</option>
                                <option value="Injection">Injection</option>
                                <option value="Ointment">Ointment</option>
                                <option value="Cream">Cream</option>
                                <option value="Drops">Drops</option>
                                <option value="Inhaler">Inhaler</option>
                                <option value="Powder">Powder</option>
                                <option value="Suspension">Suspension</option>
                                <option value="Other">Other</option>
                            </select>
                        </div>
                        
                        <!-- Expiry Date -->
                        <div class="form-group">
                            <label class="form-label required">Expiry Date</label>
                            <input type="date" name="expiry_date" class="form-control" required
                                   min="<%= new SimpleDateFormat("yyyy-MM-dd").format(new java.util.Date()) %>"
                                   onchange="updatePreview('expiry', this.value)">
                            <span class="form-hint">Must be a future date</span>
                        </div>
                        
                        <!-- Storage Instructions -->
                        <div class="form-group">
                            <label class="form-label">Storage Instructions</label>
                            <select name="storage" class="form-select"
                                    onchange="updatePreview('storage', this.value)">
                                <option value="Room Temperature">Room Temperature</option>
                                <option value="Refrigerated (2-8°C)">Refrigerated (2-8°C)</option>
                                <option value="Cool & Dry Place">Cool & Dry Place</option>
                                <option value="Protect from Light">Protect from Light</option>
                                <option value="Protect from Moisture">Protect from Moisture</option>
                            </select>
                        </div>
                        
                        <!-- Prescription Required -->
                        <div class="form-group">
                            <label class="form-label">Prescription Required</label>
                            <select name="prescription_required" class="form-select"
                                    onchange="updatePreview('prescription', this.value)">
                                <option value="Yes">Yes (Prescription Only)</option>
                                <option value="No" selected>No (Over the Counter)</option>
                            </select>
                        </div>
                        
                        <!-- Status -->
                        <div class="form-group">
                            <label class="form-label required">Status</label>
                            <select name="status" class="form-select" required
                                    onchange="updatePreview('status', this.value)">
                                <option value="ACTIVE" selected>Active</option>
                                <option value="INACTIVE">Inactive</option>
                            </select>
                        </div>
                        
                        <!-- Description -->
                        <div class="form-group full-width">
                            <label class="form-label">Description / Instructions</label>
                            <textarea name="description" class="form-control form-textarea" 
                                      placeholder="Enter description, usage instructions, warnings, etc."
                                      rows="4"
                                      oninput="updatePreview('description', this.value)"></textarea>
                            <span class="form-hint">Maximum 500 characters</span>
                        </div>
                        
                        <!-- Initial Stock -->
                        <div class="form-group full-width">
                            <label class="form-label">Initial Stock (Optional)</label>
                            <div class="input-group">
                                <div class="form-group">
                                    <input type="number" name="initial_stock" class="form-control" 
                                           min="0" placeholder="Stock quantity">
                                    <span class="form-hint">Initial stock quantity</span>
                                </div>
                                <div class="form-group">
                                    <input type="text" name="batch_no" class="form-control" 
                                           placeholder="Batch number">
                                    <span class="form-hint">Leave blank for auto-generation</span>
                                </div>
                            </div>
                        </div>
                    </div>

                    <!-- Preview Section -->
                    <div class="preview-section">
                        <div class="preview-header">
                            <i class="fas fa-eye text-primary"></i>
                            <h3 class="preview-title">Medicine Preview</h3>
                        </div>
                        <div class="preview-grid">
                            <div class="preview-item">
                                <div class="preview-label">Medicine Name</div>
                                <div class="preview-value" id="previewName">-</div>
                            </div>
                            <div class="preview-item">
                                <div class="preview-label">Category</div>
                                <div class="preview-value" id="previewCategory">-</div>
                            </div>
                            <div class="preview-item">
                                <div class="preview-label">Manufacturer</div>
                                <div class="preview-value" id="previewManufacturer">-</div>
                            </div>
                            <div class="preview-item">
                                <div class="preview-label">Price</div>
                                <div class="preview-value" id="previewPrice">-</div>
                            </div>
                            <div class="preview-item">
                                <div class="preview-label">Expiry Date</div>
                                <div class="preview-value" id="previewExpiry">-</div>
                            </div>
                            <div class="preview-item">
                                <div class="preview-label">Status</div>
                                <div class="preview-value">
                                    <span class="status-badge status-active" id="previewStatus">Active</span>
                                </div>
                            </div>
                        </div>
                    </div>

                    <!-- Form Actions -->
                    <div class="form-actions">
                        <button type="button" class="btn btn-secondary" onclick="clearForm()">
                            <i class="fas fa-broom"></i> Clear Form
                        </button>
                        <a href="pharmacy-medicines.jsp" class="btn btn-secondary">
                            <i class="fas fa-times"></i> Cancel
                        </a>
                        <button type="button" class="btn btn-success" onclick="saveAndAddAnother()" id="saveAnotherBtn">
                            <i class="fas fa-plus"></i> Save & Add Another
                        </button>
                        <button type="submit" class="btn btn-primary" id="submitBtn">
                            <i class="fas fa-save"></i> Save Medicine
                        </button>
                    </div>
                </form>
            </div>
            <% } %>
        </div>
    </div>

    <!-- Bootstrap JS -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        // Form validation
        function validateForm() {
            const form = document.getElementById('medicineForm');
            const requiredFields = form.querySelectorAll('[required]');
            let isValid = true;
            
            // Clear previous errors
            requiredFields.forEach(field => {
                field.classList.remove('error', 'success');
            });
            
            // Validate required fields
            requiredFields.forEach(field => {
                if (!field.value.trim()) {
                    field.classList.add('error');
                    field.classList.remove('success');
                    isValid = false;
                    
                    // Scroll to first error
                    if (isValid === false) {
                        field.scrollIntoView({ behavior: 'smooth', block: 'center' });
                        field.focus();
                        isValid = null;
                    }
                } else {
                    field.classList.add('success');
                    field.classList.remove('error');
                }
            });
            
            // Validate expiry date
            const expiryInput = document.querySelector('input[name="expiry_date"]');
            if (expiryInput.value) {
                const expiryDate = new Date(expiryInput.value);
                const today = new Date();
                today.setHours(0, 0, 0, 0);
                
                if (expiryDate <= today) {
                    expiryInput.classList.add('error');
                    alert('Expiry date must be a future date');
                    isValid = false;
                }
            }
            
            // Validate price
            const priceInput = document.querySelector('input[name="price"]');
            if (priceInput.value && parseFloat(priceInput.value) <= 0) {
                priceInput.classList.add('error');
                alert('Price must be greater than 0');
                isValid = false;
            }
            
            if (!isValid) {
                alert('Please fill in all required fields correctly.');
                return false;
            }
            
            // Show loading state
            const submitBtn = document.getElementById('submitBtn');
            submitBtn.innerHTML = '<div class="spinner"></div> Saving...';
            submitBtn.disabled = true;
            
            return true;
        }
        
        // Save and add another
        function saveAndAddAnother() {
            const saveAnotherBtn = document.getElementById('saveAnotherBtn');
            saveAnotherBtn.innerHTML = '<div class="spinner"></div> Saving...';
            saveAnotherBtn.disabled = true;
            
            // Add hidden field
            const form = document.getElementById('medicineForm');
            const hiddenInput = document.createElement('input');
            hiddenInput.type = 'hidden';
            hiddenInput.name = 'save_and_add';
            hiddenInput.value = 'true';
            form.appendChild(hiddenInput);
            
            // Submit form
            if (validateForm()) {
                form.submit();
            } else {
                saveAnotherBtn.innerHTML = '<i class="fas fa-plus"></i> Save & Add Another';
                saveAnotherBtn.disabled = false;
                form.removeChild(hiddenInput);
            }
        }
        
        // Clear form
        function clearForm() {
            if (confirm('Are you sure you want to clear all fields?')) {
                document.getElementById('medicineForm').reset();
                updateAllPreviews();
                document.querySelector('input[name="medicine_name"]').focus();
            }
        }
        
        // Update preview
        function updatePreview(field, value) {
            const previewMap = {
                'name': 'previewName',
                'category': 'previewCategory',
                'manufacturer': 'previewManufacturer',
                'generic': 'previewGeneric',
                'price': 'previewPrice',
                'dosage': 'previewDosage',
                'expiry': 'previewExpiry',
                'storage': 'previewStorage',
                'prescription': 'previewPrescription',
                'status': 'previewStatus',
                'description': 'previewDescription'
            };
            
            if (previewMap[field]) {
                const element = document.getElementById(previewMap[field]);
                if (element) {
                    if (!value || value.trim() === '') {
                        element.textContent = '-';
                    } else if (field === 'price') {
                        element.textContent = '₹' + parseFloat(value).toFixed(2);
                    } else if (field === 'expiry') {
                        const date = new Date(value);
                        element.textContent = date.toLocaleDateString('en-IN', {
                            day: '2-digit',
                            month: 'short',
                            year: 'numeric'
                        });
                    } else if (field === 'status') {
                        const badge = element.querySelector('.status-badge');
                        if (badge) {
                            badge.textContent = value === 'ACTIVE' ? 'Active' : 'Inactive';
                            badge.className = value === 'ACTIVE' ? 
                                'status-badge status-active' : 'status-badge status-inactive';
                        }
                    } else {
                        element.textContent = value;
                    }
                }
            }
        }
        
        // Update all previews
        function updateAllPreviews() {
            const form = document.getElementById('medicineForm');
            const fields = form.querySelectorAll('input, select, textarea');
            
            fields.forEach(field => {
                if (field.name) {
                    let fieldType = '';
                    if (field.name.includes('medicine_name')) fieldType = 'name';
                    else if (field.name.includes('category')) fieldType = 'category';
                    else if (field.name.includes('manufacturer')) fieldType = 'manufacturer';
                    else if (field.name.includes('generic_name')) fieldType = 'generic';
                    else if (field.name.includes('price')) fieldType = 'price';
                    else if (field.name.includes('dosage_form')) fieldType = 'dosage';
                    else if (field.name.includes('expiry_date')) fieldType = 'expiry';
                    else if (field.name.includes('storage')) fieldType = 'storage';
                    else if (field.name.includes('prescription_required')) fieldType = 'prescription';
                    else if (field.name.includes('status')) fieldType = 'status';
                    else if (field.name.includes('description')) fieldType = 'description';
                    
                    if (fieldType) {
                        updatePreview(fieldType, field.value);
                    }
                }
            });
        }
        
        // Initialize
        document.addEventListener('DOMContentLoaded', function() {
            // Set minimum date for expiry
            const today = new Date().toISOString().split('T')[0];
            const expiryInput = document.querySelector('input[name="expiry_date"]');
            if (expiryInput) {
                expiryInput.min = today;
            }
            
            // Focus on first input
            document.querySelector('input[name="medicine_name"]')?.focus();
            
            // Update previews
            updateAllPreviews();
            
            // Format price on blur
            document.querySelector('input[name="price"]')?.addEventListener('blur', function() {
                if (this.value) {
                    const value = parseFloat(this.value);
                    if (!isNaN(value)) {
                        this.value = value.toFixed(2);
                        updatePreview('price', this.value);
                    }
                }
            });
            
            // Auto-generate batch number
            document.querySelector('input[name="batch_no"]')?.addEventListener('focus', function() {
                if (!this.value) {
                    const today = new Date();
                    const batchNumber = 'BATCH-' + 
                        today.getFullYear() + 
                        String(today.getMonth() + 1).padStart(2, '0') +
                        String(today.getDate()).padStart(2, '0') + '-' +
                        Math.floor(Math.random() * 1000).toString().padStart(3, '0');
                    this.value = batchNumber;
                }
            });
            
            // Auto-suggest generic name
            document.querySelector('input[name="medicine_name"]')?.addEventListener('blur', function() {
                const genericInput = document.querySelector('input[name="generic_name"]');
                if (this.value && (!genericInput.value || genericInput.value.trim() === '')) {
                    const medicineName = this.value.toLowerCase();
                    if (medicineName.includes('paracetamol') || medicineName.includes('acetaminophen')) {
                        genericInput.value = 'Paracetamol';
                    } else if (medicineName.includes('ibuprofen')) {
                        genericInput.value = 'Ibuprofen';
                    } else if (medicineName.includes('amoxicillin')) {
                        genericInput.value = 'Amoxicillin';
                    } else if (medicineName.includes('azithromycin')) {
                        genericInput.value = 'Azithromycin';
                    } else if (medicineName.includes('omeprazole')) {
                        genericInput.value = 'Omeprazole';
                    }
                    
                    if (genericInput.value) {
                        updatePreview('generic', genericInput.value);
                    }
                }
            });
        });
    </script>
</body>
</html>