<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, java.util.*, java.text.SimpleDateFormat" %>
<%
    Integer pharmacistId = (Integer) session.getAttribute("pharmacist_id");
    String role = (String) session.getAttribute("role");
    String name = (String) session.getAttribute("name");
    
    if (pharmacistId == null || role == null || !"pharmacist".equals(role)) {
        response.sendRedirect("login.jsp?error=unauthorized");
        return;
    }
    
    Connection conn = null;
    PreparedStatement pstmt = null;
    ResultSet rs = null;
    
    // Initialize variables
    String email = "";
    String phone = "";
    String licenseNumber = "";
    String hospitalName = "";
    String pharmacyName = "";
    String pharmacistName = "";
    String licenseVerified = "0";
    String profileStatus = "pending";
    
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        conn = DriverManager.getConnection(
            "jdbc:mysql://findmyflat-db-poc.mysql.database.azure.com:3306/mediconnect?useSSL=true&requireSSL=true&verifyServerCertificate=false&allowPublicKeyRetrieval=true", 
            "fmfadmin", 
            "@Azure#2025Db!"
        );
        
        // Query to get pharmacist details with hospital and pharmacy info
        String query = "SELECT " +
                      "ph.id, ph.name as pharmacist_name, ph.email, ph.phone, ph.license_number, " +
                      "ph.license_verified, ph.profile_status, ph.created_at, " +
                      "h.name as hospital_name, " +
                      "p.name as pharmacy_name, p.location as pharmacy_location " +
                      "FROM pharmacists ph " +
                      "LEFT JOIN hospitals h ON ph.hospital_id = h.id " +
                      "LEFT JOIN pharmacies p ON ph.pharmacy_id = p.id " +
                      "WHERE ph.id = ?";
        
        pstmt = conn.prepareStatement(query);
        pstmt.setInt(1, pharmacistId);
        rs = pstmt.executeQuery();
        
        if (rs.next()) {
            pharmacistName = rs.getString("pharmacist_name");
            email = rs.getString("email");
            phone = rs.getString("phone");
            licenseNumber = rs.getString("license_number");
            licenseVerified = rs.getString("license_verified");
            profileStatus = rs.getString("profile_status");
            hospitalName = rs.getString("hospital_name");
            pharmacyName = rs.getString("pharmacy_name");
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
    <title>Edit Profile | CareSuite Pharmacy</title>
    
    <!-- Bootstrap CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/css/bootstrap.min.css" rel="stylesheet">
    <!-- Font Awesome -->
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    
    <style>
        :root {
            --primary-color: #2e7d32;
            --primary-light: #e8f5e9;
            --primary-dark: #1b5e20;
            --secondary-color: #4caf50;
            --accent: #8bc34a;
            --success: #4caf50;
            --warning: #ff9800;
            --danger: #f44336;
            --light: #f8f9fa;
            --dark-gray: #212529;
            --medium-gray: #4b8a4f;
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

        .dashboard-container {
            display: flex;
            min-height: 100vh;
        }

        /* Sidebar */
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
            border-radius: var(--radius);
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

        /* Profile Container */
        .profile-container {
            display: grid;
            grid-template-columns: 350px 1fr;
            gap: 2rem;
            margin-bottom: 2rem;
        }

        @media (max-width: 992px) {
            .profile-container {
                grid-template-columns: 1fr;
            }
        }

        /* Profile Card */
        .profile-card {
            background: white;
            border-radius: var(--radius);
            padding: 2rem;
            box-shadow: var(--shadow-lg);
            height: fit-content;
            border: 1px solid var(--medium-gray);
        }

        .profile-header {
            text-align: center;
            margin-bottom: 2rem;
            padding-bottom: 1.5rem;
            border-bottom: 2px solid var(--primary-light);
        }

        .profile-avatar {
            width: 150px;
            height: 150px;
            border-radius: 50%;
            background: linear-gradient(135deg, var(--primary-color), var(--primary-dark));
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 3rem;
            color: white;
            margin: 0 auto 1.5rem;
            border: 5px solid white;
            box-shadow: 0 10px 20px rgba(46, 125, 50, 0.2);
            position: relative;
        }

        .profile-avatar i {
            animation: pulse 2s infinite;
        }

        @keyframes pulse {
            0% { transform: scale(1); }
            50% { transform: scale(1.05); }
            100% { transform: scale(1); }
        }

        .profile-name {
            font-size: 1.5rem;
            font-weight: 700;
            color: var(--primary-dark);
            margin-bottom: 0.5rem;
        }

        .profile-role {
            color: var(--text-muted);
            background: var(--primary-light);
            padding: 0.25rem 1rem;
            border-radius: 20px;
            display: inline-block;
            font-size: 0.9rem;
            font-weight: 600;
        }

        .profile-info {
            list-style: none;
            padding: 0;
            margin: 0;
        }

        .profile-info-item {
            padding: 1rem 0;
            border-bottom: 1px solid var(--primary-light);
            display: flex;
            align-items: center;
            gap: 12px;
        }

        .profile-info-item:last-child {
            border-bottom: none;
        }

        .info-icon {
            width: 40px;
            height: 40px;
            background: var(--primary-light);
            border-radius: 10px;
            display: flex;
            align-items: center;
            justify-content: center;
            color: var(--primary-color);
            font-size: 1rem;
        }

        .info-content {
            flex: 1;
        }

        .info-label {
            font-size: 0.85rem;
            color: var(--text-muted);
            margin-bottom: 2px;
        }

        .info-value {
            font-weight: 600;
            color: var(--text-dark);
        }

        /* Status Badges */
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

        .status-verified {
            background: #D1FAE5;
            color: var(--success);
        }

        .status-pending {
            background: #FEF3C7;
            color: var(--warning);
        }

        .status-approved {
            background: #DBEAFE;
            color: #1E40AF;
        }

        /* Edit Form Card */
        .edit-form-card {
            background: white;
            border-radius: var(--radius);
            padding: 2.5rem;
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
            box-shadow: 0 8px 16px rgba(46, 125, 50, 0.25);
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

        /* Form Styles */
        .form-group {
            margin-bottom: 1.5rem;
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
            color: var(--danger);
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
            box-shadow: 0 0 0 3px rgba(46, 125, 50, 0.15);
            background: white;
        }

        .form-control:disabled {
            background-color: #f8f9fa;
            opacity: 0.7;
            cursor: not-allowed;
        }

        .read-only-field {
            background-color: #f8f9fa !important;
            border-color: #dee2e6 !important;
            color: #6c757d !important;
            cursor: not-allowed !important;
        }

        .form-hint {
            font-size: 0.85rem;
            color: var(--dark-gray);
            margin-top: 5px;
            display: block;
        }

        .form-grid {
            display: grid;
            grid-template-columns: repeat(2, 1fr);
            gap: 1.5rem;
        }

        @media (max-width: 768px) {
            .form-grid {
                grid-template-columns: 1fr;
            }
        }

        /* Alert Styles */
        .alert {
            border-radius: var(--radius);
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
            background: linear-gradient(135deg, var(--primary-dark), #1b5e20);
            color: white;
        }

        .btn-secondary {
            background: white;
            color: var(--dark-gray);
            border: 2px solid var(--medium-gray);
        }

        .btn-secondary:hover {
            background: var(--primary-light);
            color: var(--text-dark);
            border-color: var(--medium-gray);
        }

        .form-actions {
            display: flex;
            gap: 1rem;
            margin-top: 2.5rem;
            padding-top: 1.5rem;
            border-top: 1px solid var(--medium-gray);
        }

        /* Responsive */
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
            
            .profile-container,
            .edit-form-card {
                padding: 1.5rem;
            }
            
            .form-actions {
                flex-direction: column;
            }
            
            .btn {
                width: 100%;
                justify-content: center;
            }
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

        /* Custom Scrollbar */
        ::-webkit-scrollbar {
            width: 8px;
            height: 8px;
        }

        ::-webkit-scrollbar-track {
            background: var(--primary-light);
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
                    <a href="pharmacy-profile.jsp" class="nav-link active">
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
                    <h1><i class="fas fa-user-edit me-2 text-primary"></i>Edit Profile</h1>
                    <p><i class="fas fa-user-md me-1"></i> Update your personal and professional information</p>
                </div>
                <div class="header-actions">
                    <a href="pharmacy_dashboard.jsp" class="btn btn-secondary">
                        <i class="fas fa-arrow-left"></i> Back to Dashboard
                    </a>
                </div>
            </div>

            <!-- Alerts -->
            <% if (request.getParameter("success") != null) { %>
                <div class="alert alert-success">
                    <i class="fas fa-check-circle"></i>
                    <strong>Success!</strong> Your profile has been updated successfully.
                </div>
            <% } %>
            
            <% if (request.getParameter("error") != null) { %>
                <div class="alert alert-danger">
                    <i class="fas fa-exclamation-circle"></i>
                    <strong>Error!</strong> <%= request.getParameter("error") %>
                </div>
            <% } %>

            <div class="profile-container">
                <!-- Profile Summary Card -->
                <div class="profile-card">
                    <div class="profile-header">
                        <div class="profile-avatar">
                            <i class="fas fa-user-md"></i>
                        </div>
                        <h2 class="profile-name"><%= pharmacistName %></h2>
                        <div class="profile-role">Pharmacist</div>
                    </div>
                    
                    <ul class="profile-info">
                        <li class="profile-info-item">
                            <div class="info-icon">
                                <i class="fas fa-envelope"></i>
                            </div>
                            <div class="info-content">
                                <div class="info-label">Email</div>
                                <div class="info-value"><%= email %></div>
                            </div>
                        </li>
                        <li class="profile-info-item">
                            <div class="info-icon">
                                <i class="fas fa-phone"></i>
                            </div>
                            <div class="info-content">
                                <div class="info-label">Phone</div>
                                <div class="info-value"><%= phone != null ? phone : "Not set" %></div>
                            </div>
                        </li>
                        <li class="profile-info-item">
                            <div class="info-icon">
                                <i class="fas fa-hospital"></i>
                            </div>
                            <div class="info-content">
                                <div class="info-label">Hospital</div>
                                <div class="info-value"><%= hospitalName != null ? hospitalName : "Not assigned" %></div>
                            </div>
                        </li>
                        <li class="profile-info-item">
                            <div class="info-icon">
                                <i class="fas fa-capsules"></i>
                            </div>
                            <div class="info-content">
                                <div class="info-label">Pharmacy</div>
                                <div class="info-value"><%= pharmacyName != null ? pharmacyName : "Not assigned" %></div>
                            </div>
                        </li>
                        <li class="profile-info-item">
                            <div class="info-icon">
                                <i class="fas fa-id-card"></i>
                            </div>
                            <div class="info-content">
                                <div class="info-label">License Status</div>
                                <div class="info-value">
                                    <% if ("1".equals(licenseVerified)) { %>
                                        <span class="status-badge status-verified">
                                            <i class="fas fa-check-circle"></i> Verified
                                        </span>
                                    <% } else { %>
                                        <span class="status-badge status-pending">
                                            <i class="fas fa-clock"></i> Pending
                                        </span>
                                    <% } %>
                                </div>
                            </div>
                        </li>
                        <li class="profile-info-item">
                            <div class="info-icon">
                                <i class="fas fa-user-check"></i>
                            </div>
                            <div class="info-content">
                                <div class="info-label">Profile Status</div>
                                <div class="info-value">
                                    <% if ("approved".equals(profileStatus)) { %>
                                        <span class="status-badge status-approved">
                                            <i class="fas fa-check"></i> Approved
                                        </span>
                                    <% } else if ("pending".equals(profileStatus)) { %>
                                        <span class="status-badge status-pending">
                                            <i class="fas fa-clock"></i> Pending
                                        </span>
                                    <% } else { %>
                                        <span class="status-badge">
                                            <%= profileStatus %>
                                        </span>
                                    <% } %>
                                </div>
                            </div>
                        </li>
                    </ul>
                </div>

                <!-- Edit Form Card -->
                <div class="edit-form-card">
                    <div class="form-header">
                        <div class="form-header-icon">
                            <i class="fas fa-edit"></i>
                        </div>
                        <div>
                            <h2 class="form-title">Update Profile Information</h2>
                            <p class="form-subtitle">Edit your personal and professional details</p>
                        </div>
                    </div>

                    <form id="profileForm" action="PharmacistProfileServlet" method="POST" onsubmit="return validateForm()">
                        <input type="hidden" name="action" value="update">
                        <input type="hidden" name="pharmacist_id" value="<%= pharmacistId %>">
                        
                        <div class="alert alert-info mb-4">
                            <i class="fas fa-info-circle"></i>
                            Fields marked with <span class="text-danger">*</span> are required.
                        </div>

                        <div class="form-grid">
                            <!-- Name -->
                            <div class="form-group">
                                <label class="form-label required">Full Name</label>
                                <input type="text" name="name" class="form-control" 
                                       value="<%= pharmacistName %>" required
                                       placeholder="Enter your full name">
                                <span class="form-hint">Your full legal name</span>
                            </div>
                            
                            <!-- Email -->
                            <div class="form-group">
                                <label class="form-label required">Email Address</label>
                                <input type="email" name="email" class="form-control read-only-field" 
                                       value="<%= email %>" required
                                       placeholder="Enter your email" disabled>
                                <span class="form-hint">Email cannot be changed</span>
                            </div>
                            
                            <!-- Phone -->
                            <div class="form-group">
                                <label class="form-label required">Phone Number</label>
                                <input type="tel" name="phone" class="form-control" 
                                       value="<%= phone != null ? phone : "" %>" required
                                       placeholder="Enter your phone number">
                                <span class="form-hint">Format: +91 9876543210</span>
                            </div>
                            
                            <!-- License Number -->
                            <div class="form-group">
                                <label class="form-label required">License Number</label>
                                <input type="text" name="license_number" class="form-control" 
                                       value="<%= licenseNumber != null ? licenseNumber : "" %>" required
                                       placeholder="Enter your pharmacy license number">
                                <span class="form-hint">Your professional license/certification number</span>
                            </div>
                            
                            <!-- Hospital (Read-only) -->
                            <div class="form-group">
                                <label class="form-label">Hospital</label>
                                <input type="text" class="form-control read-only-field" 
                                       value="<%= hospitalName != null ? hospitalName : "Not assigned" %>" 
                                       disabled>
                                <span class="form-hint">Contact admin to change hospital</span>
                            </div>
                            
                            <!-- Pharmacy (Read-only) -->
                            <div class="form-group">
                                <label class="form-label">Pharmacy</label>
                                <input type="text" class="form-control read-only-field" 
                                       value="<%= pharmacyName != null ? pharmacyName : "Not assigned" %>" 
                                       disabled>
                                <span class="form-hint">Assigned pharmacy location</span>
                            </div>
                            
                            <!-- License Document Upload -->
                            <div class="form-group" style="grid-column: 1 / -1;">
                                <label class="form-label">License Document</label>
                                <div class="input-group mb-2">
                                    <input type="file" name="license_document" class="form-control" 
                                           accept=".pdf,.jpg,.jpeg,.png" id="licenseFile">
                                    <button type="button" class="btn btn-outline-primary" onclick="document.getElementById('licenseFile').click()">
                                        <i class="fas fa-upload"></i> Upload
                                    </button>
                                </div>
                                <% if ("PENDING".equals(licenseNumber) || licenseNumber == null) { %>
                                    <div class="alert alert-warning mt-2">
                                        <i class="fas fa-exclamation-triangle"></i>
                                        License verification is pending. Please upload your license document.
                                    </div>
                                <% } %>
                                <span class="form-hint">Upload PDF, JPG, or PNG of your license (Max 5MB)</span>
                            </div>
                            
                            <!-- Current Password -->
                            <div class="form-group">
                                <label class="form-label">Current Password</label>
                                <input type="password" name="current_password" class="form-control" 
                                       placeholder="Enter current password to change">
                                <span class="form-hint">Required only if changing password</span>
                            </div>
                            
                            <!-- New Password -->
                            <div class="form-group">
                                <label class="form-label">New Password</label>
                                <input type="password" name="new_password" class="form-control" 
                                       placeholder="Enter new password"
                                       id="newPassword">
                                <span class="form-hint">Leave blank to keep current password</span>
                            </div>
                            
                            <!-- Confirm Password -->
                            <div class="form-group">
                                <label class="form-label">Confirm New Password</label>
                                <input type="password" name="confirm_password" class="form-control" 
                                       placeholder="Confirm new password"
                                       id="confirmPassword">
                                <span class="form-hint">Re-enter new password</span>
                            </div>
                        </div>

                        <!-- Form Actions -->
                        <div class="form-actions">
                            <button type="button" class="btn btn-secondary" onclick="resetForm()">
                                <i class="fas fa-undo"></i> Reset
                            </button>
                            <a href="pharmacy-profile.jsp" class="btn btn-secondary">
                                <i class="fas fa-times"></i> Cancel
                            </a>
                            <button type="submit" class="btn btn-primary" id="submitBtn">
                                <i class="fas fa-save"></i> Update Profile
                            </button>
                        </div>
                    </form>
                </div>
            </div>
        </div>
    </div>

    <!-- Bootstrap JS -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        function validateForm() {
            const form = document.getElementById('profileForm');
            const requiredFields = form.querySelectorAll('[required]');
            let isValid = true;
            
            // Clear previous errors
            requiredFields.forEach(field => {
                field.classList.remove('error');
            });
            
            // Validate required fields
            requiredFields.forEach(field => {
                if (!field.value.trim()) {
                    field.classList.add('error');
                    isValid = false;
                    
                    // Scroll to first error
                    if (isValid === false) {
                        field.scrollIntoView({ behavior: 'smooth', block: 'center' });
                        field.focus();
                        isValid = null;
                    }
                }
            });
            
            // Validate phone number
            const phoneInput = document.querySelector('input[name="phone"]');
            if (phoneInput.value) {
                const phoneRegex = /^[\+]?[1-9][\d]{0,15}$/;
                if (!phoneRegex.test(phoneInput.value.replace(/\s/g, ''))) {
                    phoneInput.classList.add('error');
                    alert('Please enter a valid phone number');
                    isValid = false;
                }
            }
            
            // Validate password if provided
            const currentPassword = document.querySelector('input[name="current_password"]').value;
            const newPassword = document.getElementById('newPassword').value;
            const confirmPassword = document.getElementById('confirmPassword').value;
            
            if (newPassword || confirmPassword) {
                if (!currentPassword) {
                    alert('Please enter your current password to change it');
                    document.querySelector('input[name="current_password"]').focus();
                    return false;
                }
                
                if (newPassword.length < 8) {
                    alert('New password must be at least 8 characters long');
                    document.getElementById('newPassword').focus();
                    return false;
                }
                
                if (newPassword !== confirmPassword) {
                    alert('New password and confirm password do not match');
                    document.getElementById('confirmPassword').focus();
                    return false;
                }
            }
            
            // Validate file size if uploaded
            const fileInput = document.getElementById('licenseFile');
            if (fileInput.files.length > 0) {
                const file = fileInput.files[0];
                const maxSize = 5 * 1024 * 1024; // 5MB
                
                if (file.size > maxSize) {
                    alert('File size must be less than 5MB');
                    return false;
                }
                
                const validTypes = ['application/pdf', 'image/jpeg', 'image/jpg', 'image/png'];
                if (!validTypes.includes(file.type)) {
                    alert('Please upload PDF, JPG, or PNG files only');
                    return false;
                }
            }
            
            if (!isValid) {
                alert('Please fill in all required fields correctly.');
                return false;
            }
            
            // Show loading state
            const submitBtn = document.getElementById('submitBtn');
            submitBtn.innerHTML = '<div class="spinner"></div> Updating...';
            submitBtn.disabled = true;
            
            return true;
        }
        
        function resetForm() {
            if (confirm('Are you sure you want to reset all changes?')) {
                document.getElementById('profileForm').reset();
                document.querySelector('input[name="name"]').focus();
            }
        }
        
        // Phone number formatting
        document.querySelector('input[name="phone"]')?.addEventListener('input', function(e) {
            let value = e.target.value.replace(/\D/g, '');
            if (value.length > 10) {
                value = value.slice(0, 10);
            }
            
            if (value.length > 6) {
                value = value.replace(/(\d{3})(\d{3})(\d{4})/, '$1 $2 $3');
            } else if (value.length > 3) {
                value = value.replace(/(\d{3})(\d{1,3})/, '$1 $2');
            }
            
            e.target.value = value;
        });
        
        // Password strength indicator
        document.getElementById('newPassword')?.addEventListener('input', function() {
            const password = this.value;
            const strengthIndicator = document.getElementById('passwordStrength');
            
            if (!strengthIndicator) {
                const hint = this.nextElementSibling;
                const indicator = document.createElement('div');
                indicator.id = 'passwordStrength';
                indicator.className = 'password-strength mt-2';
                hint.parentNode.insertBefore(indicator, hint.nextSibling);
            }
            
            updatePasswordStrength(password);
        });
        
        function updatePasswordStrength(password) {
            const indicator = document.getElementById('passwordStrength');
            if (!indicator) return;
            
            let strength = 0;
            let message = '';
            let color = '';
            
            // Check password strength
            if (password.length >= 8) strength++;
            if (/[A-Z]/.test(password)) strength++;
            if (/[a-z]/.test(password)) strength++;
            if (/[0-9]/.test(password)) strength++;
            if (/[^A-Za-z0-9]/.test(password)) strength++;
            
            switch(strength) {
                case 0:
                case 1:
                    message = 'Very Weak';
                    color = '#dc3545';
                    break;
                case 2:
                    message = 'Weak';
                    color = '#fd7e14';
                    break;
                case 3:
                    message = 'Fair';
                    color = '#ffc107';
                    break;
                case 4:
                    message = 'Good';
                    color = '#28a745';
                    break;
                case 5:
                    message = 'Strong';
                    color = '#20c997';
                    break;
            }
            
            indicator.innerHTML = `
                <div class="d-flex align-items-center">
                    <div class="me-2">Strength:</div>
                    <div class="flex-grow-1">
                        <div class="progress" style="height: 5px;">
                            <div class="progress-bar" style="width: ${strength * 20}%; background-color: ${color};"></div>
                        </div>
                    </div>
                    <div class="ms-2 small fw-bold" style="color: ${color};">${message}</div>
                </div>
            `;
        }
        
        // Initialize
        document.addEventListener('DOMContentLoaded', function() {
            // Focus on name field
            document.querySelector('input[name="name"]')?.focus();
            
            // Add character counter for license number
            const licenseInput = document.querySelector('input[name="license_number"]');
            if (licenseInput) {
                licenseInput.addEventListener('input', function () {
                    let counter = document.getElementById('licenseCounter');

                    if (!counter) {
                        counter = document.createElement('div');
                        counter.id = 'licenseCounter';
                        counter.className = 'form-hint text-end';
                        licenseInput.parentNode.appendChild(counter);
                    }

                    counter.textContent = this.value.length + " characters";
                });
            }

        });
    </script>
</body>
</html>