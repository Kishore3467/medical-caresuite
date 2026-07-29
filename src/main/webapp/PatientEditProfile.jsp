<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>

<%
String currentPage = request.getRequestURI();
%>

<%
    // Fetch patient details using user_id from session
    Integer userId = (Integer) session.getAttribute("user_id");
    String patientName = "";
    
    Connection con = null;
    PreparedStatement ps = null;
    ResultSet rs = null;

    int patientId = 0;
    String name = "";
    String email = "";
    String contact = "";
    String bloodGroup = "";
    String gender = "";
    int age = 0;
    String address = "";
    String emergencyContact = "";
    String allergies = "";
    String medicalHistory = "";

    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        con = DriverManager.getConnection(
            "jdbc:mysql://findmyflat-db-poc.mysql.database.azure.com:3306/mediconnect" +
            "?useSSL=true&requireSSL=true&verifyServerCertificate=false&allowPublicKeyRetrieval=true",
            "fmfadmin",
            "@Azure#2025Db!"
        );

        String query = "SELECT * FROM patients WHERE user_id = ?";
        ps = con.prepareStatement(query);
        ps.setInt(1, userId);

        rs = ps.executeQuery();
        if (rs.next()) {
            patientId = rs.getInt("id");
            name = rs.getString("name");
            patientName = name;
            email = rs.getString("email");
            contact = rs.getString("contact");
            bloodGroup = rs.getString("blood_group");
            gender = rs.getString("gender");
            age = rs.getInt("age");
            address = rs.getString("address");
            emergencyContact = rs.getString("emergency_contact");
            allergies = rs.getString("allergies");
            medicalHistory = rs.getString("medical_history");
        }

    } catch (Exception e) {
        e.printStackTrace();
    } finally {
        try { if (rs != null) rs.close(); } catch(Exception e) {}
        try { if (ps != null) ps.close(); } catch(Exception e) {}
        try { if (con != null) con.close(); } catch(Exception e) {}
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0, user-scalable=yes">
    <title>Edit Profile | CareSuite</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    
    <style>
        :root {
            --medi-primary: #2e7d32;
            --medi-primary-light: #e9f5ef;
            --medi-primary-dark: #1b5e20;
            --medi-secondary: #f8f9fa;
            --medi-white: #ffffff;
            --medi-text: #1f2937;
            --medi-text-light: #6b7280;
            --medi-gray: #6c757d;
            --medi-light-gray: #e5e7eb;
            --medi-border: #e2e8f0;
            --medi-shadow-sm: 0 1px 2px 0 rgb(0 0 0 / 0.05);
            --medi-shadow: 0 4px 6px -1px rgb(0 0 0 / 0.1), 0 2px 4px -2px rgb(0 0 0 / 0.1);
            --medi-shadow-lg: 0 10px 15px -3px rgb(0 0 0 / 0.1), 0 4px 6px -4px rgb(0 0 0 / 0.1);
            --medi-radius: 1rem;
            --medi-radius-lg: 1.5rem;
            --medi-transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
        }

        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        body {
            font-family: 'Inter', system-ui, -apple-system, 'Segoe UI', sans-serif;
            background: linear-gradient(135deg, #f5f7fa 0%, #f0f2f5 100%);
            color: var(--medi-text);
            min-height: 100vh;
        }

        /* ============================================
           EDGE-TO-EDGE NAVBAR STYLES
        ============================================ */
        .medi-navbar {
            background: var(--medi-white);
            box-shadow: var(--medi-shadow);
            padding: 0.75rem 0;
            border-bottom: 3px solid var(--medi-primary);
            position: sticky;
            top: 0;
            z-index: 1030;
            margin: 0;
        }

        .medi-navbar .container-fluid {
            padding-left: 0;
            padding-right: 0;
            max-width: 100%;
            width: 100%;
        }

        .medi-logo {
            display: flex;
            align-items: center;
            text-decoration: none;
            margin-left: 1.5rem;
            transition: var(--medi-transition);
        }

        .medi-logo:hover {
            transform: scale(1.02);
        }

        .medi-logo-img {
            width: 48px;
            height: 48px;
            object-fit: contain;
            margin-right: 0.75rem;
        }

        .medi-logo-text {
            color: var(--medi-primary);
            font-size: 1.5rem;
            font-weight: 800;
            letter-spacing: -0.5px;
            background: linear-gradient(135deg, var(--medi-primary), var(--medi-primary-dark));
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            background-clip: text;
        }

        .navbar-toggler {
            margin-right: 1.25rem;
            border: none;
            padding: 0.5rem;
        }

        .navbar-toggler:focus {
            box-shadow: none;
            outline: none;
        }

        .navbar-toggler-icon {
            background-image: url("data:image/svg+xml,%3csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 30 30'%3e%3cpath stroke='rgba(46, 125, 50, 1)' stroke-linecap='round' stroke-miterlimit='10' stroke-width='2' d='M4 7h22M4 15h22M4 23h22'/%3e%3c/svg%3e");
        }

        .medi-nav-tabs {
            gap: 0.25rem;
        }

        .medi-nav-link {
            color: var(--medi-text-light) !important;
            font-weight: 600;
            padding: 0.6rem 1.2rem !important;
            border-radius: 12px !important;
            margin: 0 0.125rem;
            transition: var(--medi-transition);
            font-size: 0.9rem;
            position: relative;
        }

        .medi-nav-link i {
            font-size: 0.95rem;
            margin-right: 0.5rem;
        }

        .medi-nav-link:hover {
            background-color: var(--medi-primary-light) !important;
            color: var(--medi-primary) !important;
            transform: translateY(-2px);
        }

        .medi-nav-link.active {
            background: linear-gradient(135deg, var(--medi-primary), var(--medi-primary-dark)) !important;
            color: white !important;
            box-shadow: 0 4px 12px rgba(46, 125, 50, 0.3);
        }

        .medi-nav-link.active::after {
            content: '';
            position: absolute;
            bottom: -8px;
            left: 50%;
            transform: translateX(-50%);
            width: 30px;
            height: 3px;
            background: var(--medi-primary);
            border-radius: 3px;
        }

        /* User dropdown */
        .medi-user-toggle {
            display: flex;
            align-items: center;
            gap: 0.5rem;
            font-weight: 600;
            color: var(--medi-primary);
            padding: 0.5rem 1rem;
            border-radius: 40px;
            transition: var(--medi-transition);
            border: 2px solid var(--medi-primary-dark);
            background: var(--medi-primary-light);
            text-decoration: none;
            margin-right: 1.5rem;
        }

        .medi-user-toggle:hover,
        .medi-user-toggle:focus {
            background-color: white;
            color: var(--medi-primary-dark);
            border-color: var(--medi-primary);
        }

        .medi-user-toggle i {
            font-size: 1.2rem;
        }

        .medi-user-menu {
            border: none;
            border-radius: 1rem;
            box-shadow: var(--medi-shadow-lg);
            padding: 0.5rem;
            min-width: 200px;
        }

        .medi-user-menu .dropdown-item {
            border-radius: 0.5rem;
            padding: 0.6rem 1rem;
            transition: var(--medi-transition);
        }

        .medi-user-menu .dropdown-item:hover {
            background-color: var(--medi-primary-light);
        }

        .medi-user-menu .logout-item {
            color: #dc2626;
        }

        .medi-user-menu .logout-item:hover {
            background-color: #fee2e2;
            color: #b91c1c;
        }

        /* Dashboard Header */
        .medi-dashboard-header {
            background: linear-gradient(135deg, var(--medi-primary), var(--medi-primary-dark));
            color: white;
            padding: 2rem 0;
            position: relative;
            overflow: hidden;
        }

        .medi-dashboard-header::before {
            content: '';
            position: absolute;
            top: -50%;
            right: -20%;
            width: 300px;
            height: 300px;
            background: radial-gradient(circle, rgba(255,255,255,0.1) 0%, transparent 70%);
            border-radius: 50%;
        }

        .medi-welcome-badge {
            background: rgba(255, 255, 255, 0.15);
            backdrop-filter: blur(10px);
            border-radius: 1rem;
            padding: 0.75rem 1.5rem;
            display: inline-flex;
            align-items: center;
            gap: 1rem;
            border: 1px solid rgba(255, 255, 255, 0.2);
        }

        .medi-welcome-icon {
            width: 48px;
            height: 48px;
            background: rgba(255, 255, 255, 0.2);
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1.4rem;
        }

        /* Edit Profile Container */
        .edit-profile-container {
            max-width: 900px;
            margin: 2rem auto;
            padding: 0 1.5rem;
        }

        .page-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 2rem;
            flex-wrap: wrap;
            gap: 1rem;
        }

        .page-title {
            font-size: 1.8rem;
            font-weight: 800;
            background: linear-gradient(135deg, var(--medi-primary), var(--medi-primary-dark));
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            background-clip: text;
            margin: 0;
        }

        .back-btn {
            background: white;
            color: var(--medi-primary);
            border: 2px solid var(--medi-primary);
            padding: 0.5rem 1.2rem;
            border-radius: 50px;
            font-weight: 600;
            text-decoration: none;
            transition: var(--medi-transition);
            display: inline-flex;
            align-items: center;
            gap: 0.5rem;
        }

        .back-btn:hover {
            background: var(--medi-primary);
            color: white;
            transform: translateX(-3px);
        }

        /* Profile Card */
        .profile-card {
            background: white;
            border-radius: 1.5rem;
            box-shadow: var(--medi-shadow-lg);
            overflow: hidden;
            margin-bottom: 2rem;
        }

        .profile-header {
            background: linear-gradient(135deg, var(--medi-primary-light), white);
            padding: 1.5rem;
            border-bottom: 2px solid var(--medi-primary);
        }

        .profile-header h3 {
            color: var(--medi-primary);
            font-weight: 700;
            margin-bottom: 0.25rem;
        }

        .profile-header p {
            color: var(--medi-text-light);
            font-size: 0.875rem;
            margin: 0;
        }

        .profile-form {
            padding: 2rem;
        }

        .form-row {
            display: flex;
            gap: 1.5rem;
            margin-bottom: 1.5rem;
            flex-wrap: wrap;
        }

        .form-col {
            flex: 1;
            min-width: 200px;
        }

        label {
            font-weight: 600;
            color: var(--medi-text);
            margin-bottom: 0.5rem;
            display: block;
            font-size: 0.875rem;
        }

        label i {
            color: var(--medi-primary);
            margin-right: 0.5rem;
            width: 20px;
        }

        .required-star {
            color: #dc2626;
            margin-left: 0.25rem;
        }

        input, select, textarea {
            width: 100%;
            padding: 0.75rem 1rem;
            border: 2px solid var(--medi-light-gray);
            border-radius: 0.75rem;
            font-size: 0.95rem;
            transition: var(--medi-transition);
            background: #fafafa;
        }

        input:focus, select:focus, textarea:focus {
            outline: none;
            border-color: var(--medi-primary);
            background: white;
            box-shadow: 0 0 0 3px rgba(46, 125, 50, 0.1);
        }

        input[readonly] {
            background: #f0f0f0;
            cursor: not-allowed;
        }

        .radio-group {
            display: flex;
            gap: 1.5rem;
            margin-top: 0.5rem;
            flex-wrap: wrap;
        }

        .radio-option {
            display: flex;
            align-items: center;
            gap: 0.5rem;
            font-weight: normal;
            cursor: pointer;
        }

        .radio-option input {
            width: auto;
            accent-color: var(--medi-primary);
        }

        /* Action Buttons */
        .action-buttons {
            display: flex;
            justify-content: flex-end;
            gap: 1rem;
            margin-top: 2rem;
            padding-top: 1.5rem;
            border-top: 1px solid var(--medi-border);
        }

        .btn {
            padding: 0.7rem 1.8rem;
            border-radius: 50px;
            font-weight: 600;
            transition: var(--medi-transition);
            cursor: pointer;
            border: none;
            font-size: 0.9rem;
            display: inline-flex;
            align-items: center;
            gap: 0.5rem;
        }

        .btn-cancel {
            background: #f3f4f6;
            color: #6b7280;
            border: 1px solid #e5e7eb;
        }

        .btn-cancel:hover {
            background: #e5e7eb;
            transform: translateY(-2px);
        }

        .btn-update {
            background: linear-gradient(135deg, var(--medi-primary), var(--medi-primary-dark));
            color: white;
            box-shadow: 0 4px 12px rgba(46, 125, 50, 0.3);
        }

        .btn-update:hover {
            transform: translateY(-2px);
            box-shadow: 0 6px 20px rgba(46, 125, 50, 0.4);
        }

        /* Alert Messages */
        .alert-message {
            padding: 1rem;
            border-radius: 0.75rem;
            margin-bottom: 1.5rem;
            display: flex;
            align-items: center;
            gap: 0.75rem;
            animation: slideIn 0.3s ease;
        }

        .alert-success {
            background: #d1fae5;
            color: #065f46;
            border-left: 4px solid #10b981;
        }

        .alert-error {
            background: #fee2e2;
            color: #991b1b;
            border-left: 4px solid #dc2626;
        }

        @keyframes slideIn {
            from {
                opacity: 0;
                transform: translateY(-10px);
            }
            to {
                opacity: 1;
                transform: translateY(0);
            }
        }

        /* Footer */
        .medi-footer {
            background: white;
            padding: 1.5rem;
            text-align: center;
            color: var(--medi-text-light);
            border-top: 1px solid var(--medi-border);
            margin-top: 2rem;
        }

        /* Responsive */
        @media (max-width: 768px) {
            .medi-nav-link {
                padding: 0.5rem 1rem !important;
                font-size: 0.85rem;
            }
            
            .medi-logo-text {
                font-size: 1.2rem;
            }
            
            .medi-logo-img {
                width: 40px;
                height: 40px;
            }
            
            .medi-logo {
                margin-left: 1rem;
            }
            
            .medi-user-toggle {
                margin-right: 1rem;
            }
            
            .edit-profile-container {
                padding: 0 1rem;
            }
            
            .page-title {
                font-size: 1.5rem;
            }
            
            .profile-form {
                padding: 1.5rem;
            }
            
            .form-row {
                gap: 1rem;
            }
            
            .action-buttons {
                flex-direction: column;
            }
            
            .btn {
                justify-content: center;
            }
        }

        @media (max-width: 576px) {
            .medi-navbar .navbar-collapse {
                padding: 1rem;
                background: white;
                border-top: 1px solid var(--medi-border);
            }
            
            .medi-nav-tabs {
                width: 100%;
            }
            
            .medi-user-toggle {
                margin: 0.5rem 0;
                justify-content: center;
            }
            
            .page-header {
                flex-direction: column;
                text-align: center;
            }
            
            .radio-group {
                gap: 1rem;
            }
        }
    </style>
</head>
<body>

<!-- Navigation - Edge to Edge with Logo -->
<nav class="navbar navbar-expand-lg medi-navbar">
    <div class="container-fluid px-0">
        <a class="medi-logo" href="PatientDashboard.jsp">
            <img src="uploads/caresuite_logo.png" class="medi-logo-img" alt="CareSuite Logo" 
                 onerror="this.onerror=null; this.src='https://via.placeholder.com/48x48?text=CS'">
            <div class="medi-logo-text">CareSuite</div>
        </a>
        
        <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#navbarNav">
            <span class="navbar-toggler-icon"></span>
        </button>
        
        <div class="collapse navbar-collapse" id="navbarNav">
            <ul class="navbar-nav mx-auto medi-nav-tabs">
                <li class="nav-item">
                    <a class="nav-link medi-nav-link <%= currentPage.contains("PatientDashboard.jsp") ? "active" : "" %>" href="PatientDashboard.jsp">
                        <i class="fas fa-home me-1"></i>Dashboard
                    </a>
                </li>
                <li class="nav-item">
                    <a class="nav-link medi-nav-link" href="Bookappointment.jsp">
                        <i class="fas fa-calendar-plus me-1"></i>Book Appointment
                    </a>
                </li>
                <li class="nav-item">
                    <a class="nav-link medi-nav-link" href="MyAppointments.jsp">
                        <i class="fas fa-list-alt me-1"></i>My Appointments
                    </a>
                </li>
                <li class="nav-item">
                    <a class="nav-link medi-nav-link" href="MyReports.jsp">
                        <i class="fas fa-file-medical me-1"></i>Medical Reports
                    </a>
                </li>
                <li class="nav-item">
                    <a class="nav-link medi-nav-link" href="My_lab_reports.jsp">
                        <i class="fas fa-flask me-1"></i>Lab Reports
                    </a>
                </li>
            </ul>

            <!-- User Dropdown -->
            <div class="dropdown medi-user-dropdown">
                <a class="medi-user-toggle dropdown-toggle" href="#" id="userDropdown" data-bs-toggle="dropdown">
                    <i class="fas fa-user-circle me-1"></i>
                    <span><%= name %></span>
                </a>
                <ul class="dropdown-menu medi-user-menu dropdown-menu-end">
                    <li>
                        <a class="dropdown-item" href="PatientEditProfile.jsp">
                            <i class="fas fa-user-edit me-2 text-success"></i> My Profile
                        </a>
                    </li>
                    <li>
                        <a class="dropdown-item" href="change-password.jsp">
                            <i class="fas fa-key me-2 text-warning"></i> Change Password
                        </a>
                    </li>
                    <li><hr class="dropdown-divider"></li>
                    <li>
                        <a class="dropdown-item logout-item" href="logout.jsp">
                            <i class="fas fa-sign-out-alt me-2"></i> Logout
                        </a>
                    </li>
                </ul>
            </div>
        </div>
    </div>
</nav>

<!-- Dashboard Header -->
<div class="medi-dashboard-header">
    <div class="container">
        <div class="row align-items-center">
            <div class="col-md-8">
                <h1 class="fw-bold mb-2">Edit Profile</h1>
                <p class="mb-0 opacity-90">Update your personal information and medical details</p>
            </div>
            <div class="col-md-4 text-md-end mt-3 mt-md-0">
                <div class="medi-welcome-badge">
                    <div class="medi-welcome-icon">
                        <i class="fas fa-user-circle"></i>
                    </div>
                    <div>
                        <strong><%= name %></strong>
                        <div class="small">Patient ID: PAT<%= String.format("%06d", userId) %></div>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>

<!-- Edit Profile Content -->
<div class="edit-profile-container">
    <div class="page-header">
        <h1 class="page-title">
            <i class="fas fa-user-edit me-2"></i>Edit Patient Profile
        </h1>
        <a href="PatientDashboard.jsp" class="back-btn">
            <i class="fas fa-arrow-left me-1"></i> Back to Dashboard
        </a>
    </div>

    <!-- Success/Error Message Display -->
    <%
        String updateStatus = request.getParameter("status");
        if (updateStatus != null) {
            if (updateStatus.equals("success")) {
    %>
    <div class="alert-message alert-success">
        <i class="fas fa-check-circle fa-lg"></i>
        <div>
            <strong>Success!</strong> Your profile has been updated successfully.
        </div>
    </div>
    <%
            } else if (updateStatus.equals("error")) {
    %>
    <div class="alert-message alert-error">
        <i class="fas fa-exclamation-circle fa-lg"></i>
        <div>
            <strong>Error!</strong> Failed to update profile. Please try again.
        </div>
    </div>
    <%
            }
        }
    %>

    <div class="profile-card">
        <div class="profile-header">
            <h3><i class="fas fa-id-card me-2"></i>Personal Information</h3>
            <p>Update your details to keep your profile up to date</p>
        </div>
        
        <div class="profile-form">
            <form action="UpdatePatientServlet" method="post" id="profileForm">
                <input type="hidden" name="id" value="<%= patientId %>">
                <input type="hidden" name="user_id" value="<%= userId %>">

                <div class="form-row">
                    <div class="form-col">
                        <label><i class="fas fa-user"></i>Full Name <span class="required-star">*</span></label>
                        <input type="text" name="name" value="<%= name %>" required placeholder="Enter your full name">
                    </div>
                    <div class="form-col">
                        <label><i class="fas fa-envelope"></i>Email Address <span class="required-star">*</span></label>
                        <input type="email" name="email" value="<%= email %>" readonly>
                        <small class="text-muted">Email cannot be changed</small>
                    </div>
                </div>

                <div class="form-row">
                    <div class="form-col">
                        <label><i class="fas fa-phone"></i>Contact Number <span class="required-star">*</span></label>
                        <input type="tel" name="contact" value="<%= contact %>" required placeholder="Enter mobile number">
                    </div>
                    <div class="form-col">
                        <label><i class="fas fa-calendar-alt"></i>Age <span class="required-star">*</span></label>
                        <input type="number" name="age" value="<%= age %>" required min="0" max="120" placeholder="Enter age">
                    </div>
                </div>

                <div class="form-row">
                    <div class="form-col">
                        <label><i class="fas fa-tint"></i>Blood Group <span class="required-star">*</span></label>
                        <select name="blood_group" required>
                            <option value="">Select Blood Group</option>
                            <option value="A+" <%= bloodGroup.equals("A+") ? "selected" : "" %>>A+</option>
                            <option value="A-" <%= bloodGroup.equals("A-") ? "selected" : "" %>>A-</option>
                            <option value="B+" <%= bloodGroup.equals("B+") ? "selected" : "" %>>B+</option>
                            <option value="B-" <%= bloodGroup.equals("B-") ? "selected" : "" %>>B-</option>
                            <option value="O+" <%= bloodGroup.equals("O+") ? "selected" : "" %>>O+</option>
                            <option value="O-" <%= bloodGroup.equals("O-") ? "selected" : "" %>>O-</option>
                            <option value="AB+" <%= bloodGroup.equals("AB+") ? "selected" : "" %>>AB+</option>
                            <option value="AB-" <%= bloodGroup.equals("AB-") ? "selected" : "" %>>AB-</option>
                        </select>
                    </div>
                    <div class="form-col">
                        <label><i class="fas fa-venus-mars"></i>Gender <span class="required-star">*</span></label>
                        <div class="radio-group">
                            <label class="radio-option">
                                <input type="radio" name="gender" value="Male" <%= gender.equals("Male") ? "checked" : "" %>> Male
                            </label>
                            <label class="radio-option">
                                <input type="radio" name="gender" value="Female" <%= gender.equals("Female") ? "checked" : "" %>> Female
                            </label>
                            <label class="radio-option">
                                <input type="radio" name="gender" value="Other" <%= gender.equals("Other") ? "checked" : "" %>> Other
                            </label>
                        </div>
                    </div>
                </div>

                

                <div class="action-buttons">
                    <button type="button" class="btn btn-cancel" onclick="resetForm()">
                        <i class="fas fa-undo-alt"></i> Reset
                    </button>
                    <button type="submit" class="btn btn-update">
                        <i class="fas fa-save"></i> Update Profile
                    </button>
                </div>
            </form>
        </div>
    </div>
</div>

<!-- Footer -->
<footer class="medi-footer">
    <div class="container">
        <p class="mb-0">
            <i class="fas fa-heartbeat me-1" style="color: var(--medi-primary);"></i>
            &copy; 2025 CareSuite. Providing compassionate healthcare solutions.
        </p>
    </div>
</footer>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/js/bootstrap.bundle.min.js"></script>

<script>
    // Reset form to original values
    function resetForm() {
        if (confirm('Are you sure you want to reset all changes?')) {
            document.getElementById('profileForm').reset();
            // Manually reset radio buttons
            const radios = document.querySelectorAll('input[type="radio"]');
            radios.forEach(radio => {
                if (radio.value === '<%= gender %>') {
                    radio.checked = true;
                }
            });
        }
    }

    // Form validation
    document.getElementById('profileForm').addEventListener('submit', function(e) {
        const name = document.querySelector('input[name="name"]').value.trim();
        const contact = document.querySelector('input[name="contact"]').value.trim();
        const age = document.querySelector('input[name="age"]').value;
        const bloodGroup = document.querySelector('select[name="blood_group"]').value;
        const gender = document.querySelector('input[name="gender"]:checked');
        
        if (!name) {
            e.preventDefault();
            alert('Please enter your full name');
            return false;
        }
        
        if (!contact || contact.length < 10) {
            e.preventDefault();
            alert('Please enter a valid 10-digit contact number');
            return false;
        }
        
        if (!age || age < 0 || age > 120) {
            e.preventDefault();
            alert('Please enter a valid age (0-120)');
            return false;
        }
        
        if (!bloodGroup) {
            e.preventDefault();
            alert('Please select your blood group');
            return false;
        }
        
        if (!gender) {
            e.preventDefault();
            alert('Please select your gender');
            return false;
        }
        
        return true;
    });

    // Auto-hide alerts after 5 seconds
    setTimeout(function() {
        const alerts = document.querySelectorAll('.alert-message');
        alerts.forEach(alert => {
            alert.style.opacity = '0';
            setTimeout(() => alert.remove(), 500);
        });
    }, 5000);
</script>

</body>
</html>