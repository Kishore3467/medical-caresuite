<%@ page import="java.sql.*, java.util.*, java.text.*" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
String success = (String) session.getAttribute("success");
String error = (String) session.getAttribute("error");
if (success != null) {
%>
<div class="alert alert-success"><%= success %></div>
<%
    session.removeAttribute("success");
}
if (error != null) {
%>
<div class="alert alert-danger"><%= error %></div>
<%
    session.removeAttribute("error");
}
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Nurse Profile Settings - CareSuite</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <style>
        :root {
            --primary: #2e7d32; /* CareSuite Green */
            --primary-light: #e8f5e9;
            --primary-dark: #1b5e20;
            --secondary: #4caf50; /* Light Green */
            --accent: #8bc34a; /* Lime Green */
            --danger: #f44336; /* Red */
            --warning: #ff9800; /* Orange */
            --light: #f8f9fa;
            --dark: #212529;
            --text: #333333;
            --text-muted: #6c757d;
            --border: #c8e6c9;
            --shadow: 0 4px 6px rgba(46, 125, 50, 0.07);
            --shadow-lg: 0 10px 15px rgba(46, 125, 50, 0.1);
            --radius: 12px;
            --transition: all 0.3s ease;
        }

        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        body {
            font-family: 'Segoe UI', system-ui, -apple-system, sans-serif;
            background: #f8fafc;
            color: var(--text);
            overflow-x: hidden;
        }

        /* Sidebar */
        .sidebar {
            width: 250px;
            background: linear-gradient(180deg, var(--primary-dark), var(--primary));
            color: white;
            position: fixed;
            height: 100vh;
            overflow-y: auto;
            transition: all 0.3s;
            z-index: 1000;
            box-shadow: 3px 0 20px rgba(0, 0, 0, 0.1);
        }

        .sidebar-header {
            padding: 1.5rem;
            border-bottom: 1px solid rgba(255, 255, 255, 0.1);
            text-align: center;
        }

        .sidebar-brand {
            display: flex;
            align-items: center;
            gap: 10px;
            color: white;
            text-decoration: none;
            font-size: 1.5rem;
            font-weight: 700;
        }

        .sidebar-brand i {
            font-size: 2rem;
            color: #ff9800;
        }

        .nav-label {
            font-size: 0.75rem;
            text-transform: uppercase;
            letter-spacing: 1px;
            color: rgba(255, 255, 255, 0.6);
            padding: 1rem 1.5rem 0.5rem;
            font-weight: 600;
        }

        .nav-item {
            margin: 0.25rem 1rem;
        }

        .nav-link {
            color: rgba(255, 255, 255, 0.8);
            padding: 0.75rem 1rem;
            border-radius: 8px;
            display: flex;
            align-items: center;
            gap: 12px;
            transition: all 0.3s;
            font-weight: 500;
            text-decoration: none;
        }

        .nav-link:hover, .nav-link.active {
            background: rgba(255, 255, 255, 0.1);
            color: white;
            transform: translateX(5px);
        }

        .nav-link i {
            width: 20px;
            text-align: center;
            font-size: 1.1rem;
        }

        /* Main Content */
        .main-content {
            margin-left: 250px;
            min-height: 100vh;
            transition: all 0.3s;
        }

        /* Top Navbar */
        .top-navbar {
            background: white;
            padding: 1rem 2rem;
            border-bottom: 1px solid var(--border);
            box-shadow: var(--shadow);
            position: sticky;
            top: 0;
            z-index: 999;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }

        .user-info {
            display: flex;
            align-items: center;
            gap: 15px;
        }

        .user-avatar {
            width: 40px;
            height: 40px;
            border-radius: 50%;
            background: linear-gradient(135deg, var(--primary), var(--primary-dark));
            color: white;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1.2rem;
        }

        /* Content Wrapper */
        .content-wrapper {
            padding: 2rem;
            max-width: 1200px;
            margin: 0 auto;
        }

        /* Header */
        .page-header {
            margin-bottom: 2rem;
        }

        .page-header h1 {
            font-size: 2.5rem;
            font-weight: 700;
            color: var(--primary-dark);
            margin-bottom: 0.5rem;
        }

        .page-header p {
            color: var(--text-muted);
            font-size: 1.1rem;
        }

        /* Settings Container */
        .settings-container {
            display: grid;
            grid-template-columns: 300px 1fr;
            gap: 2rem;
        }

        @media (max-width: 992px) {
            .settings-container {
                grid-template-columns: 1fr;
            }
        }

        /* Settings Sidebar */
        .settings-sidebar {
            background: white;
            border-radius: var(--radius);
            box-shadow: var(--shadow);
            overflow: hidden;
            height: fit-content;
        }

        .settings-menu {
            list-style: none;
            padding: 0;
            margin: 0;
        }

        .settings-menu-item {
            border-bottom: 1px solid var(--border);
        }

        .settings-menu-item:last-child {
            border-bottom: none;
        }

        .settings-menu-link {
            display: flex;
            align-items: center;
            gap: 12px;
            padding: 1.25rem 1.5rem;
            color: var(--text);
            text-decoration: none;
            transition: var(--transition);
        }

        .settings-menu-link:hover {
            background: var(--primary-light);
            color: var(--primary);
        }

        .settings-menu-link.active {
            background: var(--primary);
            color: white;
        }

        .settings-menu-link i {
            width: 20px;
            text-align: center;
            font-size: 1.1rem;
        }

        /* Settings Content */
        .settings-content {
            background: white;
            border-radius: var(--radius);
            box-shadow: var(--shadow);
            padding: 2rem;
        }

        .settings-section {
            margin-bottom: 2.5rem;
        }

        .settings-section:last-child {
            margin-bottom: 0;
        }

        .settings-section-header {
            border-bottom: 2px solid var(--primary-light);
            padding-bottom: 1rem;
            margin-bottom: 1.5rem;
        }

        .settings-section-header h3 {
            color: var(--primary-dark);
            font-weight: 600;
            margin-bottom: 0.5rem;
        }

        .settings-section-header p {
            color: var(--text-muted);
            margin-bottom: 0;
        }

        /* Form Styles */
        .form-group {
            margin-bottom: 1.5rem;
        }

        .form-label {
            font-weight: 600;
            color: var(--dark);
            margin-bottom: 0.5rem;
            display: block;
        }

        .form-control, .form-select {
            border: 2px solid var(--border);
            border-radius: 8px;
            padding: 0.75rem 1rem;
            font-size: 1rem;
            transition: var(--transition);
            width: 100%;
        }

        .form-control:focus, .form-select:focus {
            border-color: var(--primary);
            box-shadow: 0 0 0 3px rgba(26, 118, 210, 0.1);
            outline: none;
        }

        .form-text {
            font-size: 0.875rem;
            color: var(--text-muted);
            margin-top: 0.25rem;
        }

        /* Profile Avatar */
        .profile-avatar-container {
            text-align: center;
            margin-bottom: 2rem;
        }

        .profile-avatar {
            width: 150px;
            height: 150px;
            border-radius: 50%;
            background: linear-gradient(135deg, var(--primary), var(--primary-dark));
            color: white;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 3.5rem;
            font-weight: bold;
            margin: 0 auto 1rem;
            border: 5px solid white;
            box-shadow: var(--shadow-lg);
            position: relative;
            overflow: hidden;
        }

        .profile-avatar-edit {
            position: absolute;
            bottom: 0;
            left: 0;
            right: 0;
            background: rgba(0, 0, 0, 0.7);
            color: white;
            padding: 0.5rem;
            cursor: pointer;
            opacity: 0;
            transition: var(--transition);
        }

        .profile-avatar:hover .profile-avatar-edit {
            opacity: 1;
        }

        .avatar-upload-btn {
            background: var(--primary);
            color: white;
            border: none;
            padding: 0.75rem 1.5rem;
            border-radius: 8px;
            font-weight: 600;
            cursor: pointer;
            transition: var(--transition);
            display: inline-flex;
            align-items: center;
            gap: 8px;
        }

        .avatar-upload-btn:hover {
            background: var(--primary-dark);
            transform: translateY(-2px);
        }

        /* Password Requirements */
        .password-requirements {
            background: var(--light);
            border-radius: 8px;
            padding: 1rem;
            margin-top: 1rem;
        }

        .password-requirements h6 {
            color: var(--primary-dark);
            margin-bottom: 0.75rem;
        }

        .requirement-item {
            display: flex;
            align-items: center;
            gap: 8px;
            margin-bottom: 0.5rem;
            font-size: 0.9rem;
        }

        .requirement-item i {
            color: var(--success);
        }

        .requirement-item.invalid i {
            color: var(--danger);
        }

        /* Alert Messages */
        .alert-message {
            border-radius: 8px;
            padding: 1rem 1.25rem;
            margin-bottom: 1.5rem;
            display: flex;
            align-items: center;
            gap: 12px;
        }

        .alert-success {
            background: #d4edda;
            color: #155724;
            border: 1px solid #c3e6cb;
        }

        .alert-error {
            background: #f8d7da;
            color: #721c24;
            border: 1px solid #f5c6cb;
        }

        .alert-warning {
            background: #fff3cd;
            color: #856404;
            border: 1px solid #ffeaa7;
        }

        /* Buttons */
        .btn-primary {
            background: var(--primary);
            color: white;
            border: none;
            padding: 0.75rem 2rem;
            border-radius: 8px;
            font-weight: 600;
            cursor: pointer;
            transition: var(--transition);
            display: inline-flex;
            align-items: center;
            gap: 8px;
        }

        .btn-primary:hover {
            background: var(--primary-dark);
            transform: translateY(-2px);
            box-shadow: var(--shadow-lg);
        }

        .btn-secondary {
            background: var(--light);
            color: var(--text);
            border: 2px solid var(--border);
            padding: 0.75rem 2rem;
            border-radius: 8px;
            font-weight: 600;
            cursor: pointer;
            transition: var(--transition);
            display: inline-flex;
            align-items: center;
            gap: 8px;
        }

        .btn-secondary:hover {
            background: var(--border);
            transform: translateY(-2px);
        }

        /* Responsive */
        @media (max-width: 768px) {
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
            
            .top-navbar {
                padding: 1rem;
            }
            
            .content-wrapper {
                padding: 1rem;
            }
            
            .settings-content {
                padding: 1.5rem;
            }
        }

        /* Custom Scrollbar */
        ::-webkit-scrollbar {
            width: 6px;
        }

        ::-webkit-scrollbar-track {
            background: #f1f1f1;
        }

        ::-webkit-scrollbar-thumb {
            background: var(--primary);
            border-radius: 3px;
        }

        ::-webkit-scrollbar-thumb:hover {
            background: var(--primary-dark);
        }

        /* Animation */
        @keyframes fadeIn {
            from { opacity: 0; transform: translateY(10px); }
            to { opacity: 1; transform: translateY(0); }
        }

        .fade-in {
            animation: fadeIn 0.5s ease-out;
        }
        
        .sidebar-brand i {
            color: #e63946;
        }
        
        /* Toggle Switch */
        .toggle-switch {
            position: relative;
            display: inline-block;
            width: 60px;
            height: 34px;
        }

        .toggle-switch input {
            opacity: 0;
            width: 0;
            height: 0;
        }

        .toggle-slider {
            position: absolute;
            cursor: pointer;
            top: 0;
            left: 0;
            right: 0;
            bottom: 0;
            background-color: #ccc;
            transition: .4s;
            border-radius: 34px;
        }

        .toggle-slider:before {
            position: absolute;
            content: "";
            height: 26px;
            width: 26px;
            left: 4px;
            bottom: 4px;
            background-color: white;
            transition: .4s;
            border-radius: 50%;
        }

        input:checked + .toggle-slider {
            background-color: var(--primary);
        }

        input:checked + .toggle-slider:before {
            transform: translateX(26px);
        }
        
        .profile-avatar {
    width: 120px;
    height: 120px;
    border-radius: 50%;
    overflow: hidden;
    display: flex;
    align-items: center;
    justify-content: center;
    background: #007bff;
    color: #fff;
}

.avatar-img {
    width: 100%;
    height: 100%;
    object-fit: cover;
}
        
    </style>
</head>
<body>
<%
    // Validate nurse login
    if (session == null || session.getAttribute("user_id") == null || !"nurse".equals(session.getAttribute("role"))) {
        response.sendRedirect("login.jsp");
        return;
    }

    int userId = (int) session.getAttribute("user_id");
    String nurseName = "";
    String nurseEmail = "";
    String hospitalName = "";
    String nursePhone = "";
    String nurseDob = "";
    String nurseAddress = "";
    String base64Image = null;

    Integer hospitalId = null;
    String errorMessage = null;
    String successMessage = null;

    // Check for messages from previous actions
    if (request.getParameter("success") != null) {
        successMessage = request.getParameter("success");
    }
    if (request.getParameter("error") != null) {
        errorMessage = request.getParameter("error");
    }

    Connection conn = null;
    PreparedStatement ps = null;
    ResultSet rs = null;

    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        conn = DriverManager.getConnection(
            "jdbc:mysql://findmyflat-db-poc.mysql.database.azure.com:3306/mediconnect" +
            "?useSSL=true&requireSSL=true&verifyServerCertificate=false&allowPublicKeyRetrieval=true",
            "fmfadmin",
            "@Azure#2025Db!"
        );

        // Get nurse profile information
        String sql =
    "SELECT n.id, n.name, n.email, n.phone, n.dob, n.address, n.profile_image, " +
    "h.name AS hospital_name, " +
    "u.id AS user_id " +
    "FROM nurses n " +
    "JOIN hospitals h ON n.hospital_id = h.id " +
    "JOIN users u ON n.user_id = u.id " +
    "WHERE n.user_id = ?";



        
        ps = conn.prepareStatement(sql);
        ps.setInt(1, userId);
        rs = ps.executeQuery();

        if (rs.next()) {
            nurseName = rs.getString("name");
            nurseEmail = rs.getString("email");
            hospitalName = rs.getString("hospital_name");
            nursePhone = rs.getString("phone");   // NEW
            nurseDob = rs.getString("dob");       // NEW
            nurseAddress = rs.getString("address"); // NEW
            byte[] imgData = rs.getBytes("profile_image");
            
            if (imgData != null) {
                base64Image = java.util.Base64.getEncoder().encodeToString(imgData);
            }

            
        }

    } catch (Exception e) {
        errorMessage = "Database Error: " + e.getMessage();
        e.printStackTrace();
    } finally {
        if (rs != null) try { rs.close(); } catch (Exception ignored) {}
        if (ps != null) try { ps.close(); } catch (Exception ignored) {}
        if (conn != null) try { conn.close(); } catch (Exception ignored) {}
    }
%>

    <!-- Sidebar -->
    <div class="sidebar">
        <div class="sidebar-header">
        <a href="#" class="sidebar-brand">
            <img src="uploads/logo.png" alt="CareSuite Logo" style="width: 40px; height: 40px; object-fit: contain;border-radius: 50%;">
            <span>CareSuite</span>
        </a>
    </div>
        
        <div class="nav-label">Main Menu</div>
        <nav class="nav flex-column">
            <div class="nav-item">
                <a href="NurseDashboard.jsp" class="nav-link">
                    <i class="fas fa-home"></i>
                    <span>Dashboard</span>
                </a>
            </div>
            <div class="nav-item">
                <a href="nurse_appointments.jsp" class="nav-link">
                    <i class="fas fa-calendar-check"></i>
                    <span>Appointments</span>
                </a>
            </div>
            <div class="nav-item">
                <a href="nurse_patient.jsp" class="nav-link">
                    <i class="fas fa-users"></i>
                    <span>Patients</span>
                </a>
            </div>
            <div class="nav-item">
                <a href="nurse_doctor.jsp" class="nav-link">
                    <i class="fas fa-user-md"></i>
                    <span>Doctors</span>
                </a>
            </div>
        </nav>
        
        <div class="nav-label">Management</div>
        <nav class="nav flex-column">
            <div class="nav-item">
                <a href="nurse_prescription.jsp" class="nav-link">
                    <i class="fas fa-prescription"></i>
                    <span>Prescriptions</span>
                </a>
            </div>
            <div class="nav-item">
                <a href="nurse_reports.jsp" class="nav-link">
                    <i class="fas fa-chart-line"></i>
                    <span>Reports</span>
                </a>
            </div>
            <div class="nav-item">
                <a href="nurse_profile.jsp" class="nav-link active">
                    <i class="fas fa-cog"></i>
                    <span>Settings</span>
                </a>
            </div>
        </nav>
        
        <div class="nav-label">Support</div>
        <nav class="nav flex-column">
            
            <div class="nav-item">
                <a href="logout.jsp" class="nav-link">
                    <i class="fas fa-sign-out-alt"></i>
                    <span>Logout</span>
                </a>
            </div>
        </nav>
    </div>

    <!-- Main Content -->
    <div class="main-content">
        <!-- Top Navbar -->
        <div class="top-navbar">
            <div class="d-flex align-items-center">
                <button class="btn btn-primary d-lg-none me-3" id="sidebarToggle">
                    <i class="fas fa-bars"></i>
                </button>
                <h5 class="mb-0">Profile Settings</h5>
            </div>
            
            <div class="user-info">
                <div class="d-flex flex-column text-end">
                    <span class="fw-bold"><%= nurseName %></span>
                    <span class="small text-muted"><%= hospitalName %></span>
                </div>
                <div class="user-avatar">
                    <i class="fas fa-user-nurse"></i>
                </div>
            </div>
        </div>

        <!-- Content Wrapper -->
        <div class="content-wrapper fade-in">
            <!-- Page Header -->
            <div class="page-header">
                <h1>Profile Settings</h1>
                <p>Manage your account preferences and profile information</p>
            </div>

            <!-- Alert Messages -->
            <% if (successMessage != null) { %>
                <div class="alert-message alert-success">
                    <i class="fas fa-check-circle"></i>
                    <%= successMessage %>
                </div>
            <% } %>
            
            <% if (errorMessage != null) { %>
                <div class="alert-message alert-error">
                    <i class="fas fa-exclamation-circle"></i>
                    <%= errorMessage %>
                </div>
            <% } %>

            <!-- Settings Container -->
            <div class="settings-container">
                <!-- Settings Sidebar -->
                <div class="settings-sidebar">
                    <ul class="settings-menu">
                        <li class="settings-menu-item">
                            <a href="#profile" class="settings-menu-link active" data-tab="profile">
                                <i class="fas fa-user-circle"></i>
                                <span>Profile Information</span>
                            </a>
                        </li>
                        <li class="settings-menu-item">
                            <a href="#security" class="settings-menu-link" data-tab="security">
                                <i class="fas fa-shield-alt"></i>
                                <span>Security</span>
                            </a>
                        </li>
                        
                        
                    </ul>
                </div>

                <!-- Settings Content -->
                <div class="settings-content">
                    <!-- Profile Information Tab -->
                    <div id="profile-tab" class="settings-tab active">
                       <form action="UpdateNurseProfileServlet" method="POST" enctype="multipart/form-data">

                        
                            <!-- Profile Header -->
                            <div class="settings-section-header">
                                <h3>Profile Information</h3>
                                <p>Update your personal details and contact information</p>
                            </div>

                            <!-- Profile Picture -->
                            <div class="profile-avatar-container">
    <div class="profile-avatar" id="profileAvatar">
        <% if (base64Image != null) { %>
            <img src="data:image/jpeg;base64,<%= base64Image %>" class="avatar-img" />
        <% } else { %>
            <%= nurseName.substring(0, 2).toUpperCase() %>
        <% } %>
        
        <div class="profile-avatar-edit" 
             onclick="document.getElementById('avatarInput').click()">
            <i class="fas fa-camera"></i> Change Photo
        </div>
    </div>

    <!-- Fix applied here -->
    <input type="file" id="avatarInput" name="profile_image"
           accept="image/*" class="form-control d-none"
           onchange="previewAvatar(event)">

    <button type="button" class="avatar-upload-btn"
            onclick="document.getElementById('avatarInput').click()">
        <i class="fas fa-upload"></i> Upload New Photo
    </button>

    <div class="form-text">
        Recommended: Square image, at least 400x400 pixels
    </div>
</div>
                            

                            <!-- Basic Information -->
                            <div class="settings-section">
                                <h4 class="mb-3">Basic Information</h4>
                                
                                <div class="row">
                                    <div class="col-md-6">
                                        <div class="form-group">
                                            <label class="form-label">Full Name *</label>
                                            <input type="text" class="form-control" name="name" 
                                                   value="<%= nurseName %>" required>
                                            <div class="form-text">Your full name as it appears in the system</div>
                                        </div>
                                    </div>
                                    <div class="col-md-6">
                                        <div class="form-group">
                                            <label class="form-label">Email Address *</label>
                                            <input type="email" class="form-control" name="email" 
                                                   value="<%= nurseEmail %>" required>
                                            <div class="form-text">This will be used for system notifications</div>
                                        </div>
                                    </div>
                                </div>

                                <div class="row">
                                    <div class="col-md-6">
                                        <div class="form-group">
                                            <label class="form-label">Phone Number</label>
							                <input type="tel" class="form-control" name="phone"
							                       value="<%= nursePhone != null ? nursePhone : "" %>"
							                       placeholder="+91 XXXXX XXXXX">
                                            <div class="form-text">Your contact number (optional)</div>
                                        </div>
                                    </div>
                                    <div class="col-md-6">
                                        <div class="form-group">
                                            <label class="form-label">Date of Birth</label>
							                <input type="date" class="form-control" name="dob"
							                       value="<%= nurseDob != null ? nurseDob : "" %>">
                                            <div class="form-text">For age verification purposes</div>
                                        </div>
                                    </div>
                                </div>
                            </div>

                            <!-- Professional Information -->
                            <div class="settings-section">
                                <h4 class="mb-3">Professional Information</h4>
                                
                                <div class="row">
                                    <div class="col-md-6">
                                        <div class="form-group">
                                            <label class="form-label">Nurse ID</label>
                                            <input type="text" class="form-control" value="NUR<%= String.format("%05d", userId) %>" disabled>
                                            <div class="form-text">Your unique nurse identification number</div>
                                        </div>
                                    </div>
                                    <div class="col-md-6">
                                        <div class="form-group">
                                            <label class="form-label">Hospital</label>
                                            <input type="text" class="form-control" value="<%= hospitalName %>" disabled>
                                            <div class="form-text">Assigned hospital (cannot be changed)</div>
                                        </div>
                                    </div>
                                    
                                </div>

                                <div class="row">
                                    
                                    
                                </div>
                            </div>

                            <!-- Contact Information -->
                            <div class="settings-section">
                                <h4 class="mb-3">Contact Information</h4>
                                
                                <div class="form-group">
                                    <label class="form-label">Address</label>
					                <textarea class="form-control" name="address" rows="3"
					                          placeholder="Street, City, State, Pin Code"><%= nurseAddress != null ? nurseAddress : "" %></textarea>
                                    <div class="form-text">Your current residential address</div>
                                </div>

                                
                            </div>

                            <!-- Bio Section -->
                            <div class="settings-section">
                                <h4 class="mb-3">About Me</h4>
                                
                                <div class="form-group">
                                    <label class="form-label">Professional Bio</label>
                                    <textarea class="form-control" name="bio" rows="4" 
                                              placeholder="Tell us about your professional background, experience, and specializations..."></textarea>
                                    <div class="form-text">Brief description of your professional experience (max 500 characters)</div>
                                </div>
                            </div>

                            <!-- Form Actions -->
                            <div class="d-flex justify-content-between align-items-center mt-4 pt-3 border-top">
                                <button type="button" class="btn-secondary" onclick="resetProfileForm()">
                                    <i class="fas fa-redo"></i> Reset Changes
                                </button>
                                <button type="submit" class="btn-primary">
                                    <i class="fas fa-save"></i> Save Profile
                                </button>
                            </div>
                        </form>
                    </div>

                    <!-- Security Tab -->
                    <div id="security-tab" class="settings-tab" style="display: none;">
                        <form action="UpdateNursePasswordServlet" method="POST" id="securityForm">
                        
                            <div class="settings-section-header">
                                <h3>Security Settings</h3>
                                <p>Manage your password and account security</p>
                            </div>

                            <!-- Current Password -->
                            <div class="settings-section">
                                <h4 class="mb-3">Change Password</h4>
                                
                                <div class="form-group">
                                    <label class="form-label">Current Password *</label>
                                    <input type="password" class="form-control" name="current_password" 
                                           required id="currentPassword">
                                    <div class="form-text">Enter your current password to make changes</div>
                                </div>

                                <div class="row">
                                    <div class="col-md-6">
                                        <div class="form-group">
                                            <label class="form-label">New Password *</label>
                                            <input type="password" class="form-control" name="new_password" 
                                                   required id="newPassword" onkeyup="checkPasswordStrength()">
                                        </div>
                                    </div>
                                    <div class="col-md-6">
                                        <div class="form-group">
                                            <label class="form-label">Confirm New Password *</label>
                                            <input type="password" class="form-control" name="confirm_password" 
                                                   required id="confirmPassword" onkeyup="checkPasswordMatch()">
                                        </div>
                                    </div>
                                </div>

                                <!-- Password Strength Indicator -->
                                <div class="password-requirements">
                                    <h6>Password Requirements:</h6>
                                    <div class="requirement-item" id="req-length">
                                        <i class="fas fa-circle"></i>
                                        <span>At least 8 characters</span>
                                    </div>
                                    <div class="requirement-item" id="req-uppercase">
                                        <i class="fas fa-circle"></i>
                                        <span>At least one uppercase letter</span>
                                    </div>
                                    <div class="requirement-item" id="req-lowercase">
                                        <i class="fas fa-circle"></i>
                                        <span>At least one lowercase letter</span>
                                    </div>
                                    <div class="requirement-item" id="req-number">
                                        <i class="fas fa-circle"></i>
                                        <span>At least one number</span>
                                    </div>
                                    <div class="requirement-item" id="req-special">
                                        <i class="fas fa-circle"></i>
                                        <span>At least one special character</span>
                                    </div>
                                    <div class="requirement-item" id="req-match">
                                        <i class="fas fa-circle"></i>
                                        <span>Passwords must match</span>
                                    </div>
                                </div>

                                <!-- Password Strength Meter -->
                                <div class="mt-3">
                                    <label class="form-label">Password Strength:</label>
                                    <div class="progress" style="height: 8px;">
                                        <div id="passwordStrength" class="progress-bar" 
                                             role="progressbar" style="width: 0%;"></div>
                                    </div>
                                    <div class="form-text" id="passwordStrengthText">Very weak</div>
                                </div>
                            </div>

                            <!-- Two-Factor Authentication -->
                            <div class="settings-section">
                                <h4 class="mb-3">Two-Factor Authentication</h4>
                                
                                
                                
                                
                            </div>

                            

                            <!-- Form Actions -->
                            <div class="d-flex justify-content-end mt-4 pt-3 border-top">
                                <button type="submit" class="btn-primary" id="savePasswordBtn" disabled>
                                    <i class="fas fa-key"></i> Update Password
                                </button>
                            </div>
                        </form>
                    </div>

                    <!-- Preferences Tab -->
                    

                    <!-- Notifications Tab -->
                    

    <script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        // Sidebar toggle for mobile
        document.getElementById('sidebarToggle').addEventListener('click', function() {
            document.querySelector('.sidebar').classList.toggle('active');
        });

        // Tab switching functionality
        document.querySelectorAll('.settings-menu-link').forEach(link => {
            link.addEventListener('click', function(e) {
                e.preventDefault();
                
                // Remove active class from all tabs and links
                document.querySelectorAll('.settings-menu-link').forEach(l => l.classList.remove('active'));
                document.querySelectorAll('.settings-tab').forEach(tab => tab.style.display = 'none');
                
                // Add active class to clicked link
                this.classList.add('active');
                
                // Show corresponding tab
                const tabId = this.getAttribute('data-tab') + '-tab';
                document.getElementById(tabId).style.display = 'block';
                document.getElementById(tabId).classList.add('active');
            });
        });

        // Avatar preview
        function previewAvatar(event) {
    const input = event.target;
    const reader = new FileReader();

    reader.onload = function() {
        const avatar = document.getElementById('profileAvatar');

        avatar.innerHTML = `
            <img src="${reader.result}" class="avatar-img">
            <div class="profile-avatar-edit" onclick="document.getElementById('avatarInput').click()">
                <i class="fas fa-camera"></i> Change Photo
            </div>
        `;
    };

    if (input.files && input.files[0]) {
        reader.readAsDataURL(input.files[0]);
    }
}


        // Password strength checker
        function checkPasswordStrength() {
            const password = document.getElementById('newPassword').value;
            const strengthBar = document.getElementById('passwordStrength');
            const strengthText = document.getElementById('passwordStrengthText');
            
            // Reset requirements
            document.querySelectorAll('.requirement-item').forEach(item => {
                item.classList.remove('invalid');
                item.querySelector('i').style.color = '#ccc';
            });
            
            // Check requirements
            const hasLength = password.length >= 8;
            const hasUpper = /[A-Z]/.test(password);
            const hasLower = /[a-z]/.test(password);
            const hasNumber = /[0-9]/.test(password);
            const hasSpecial = /[!@#$%^&*()_+\-=\[\]{};':"\\|,.<>\/?]/.test(password);
            
            // Update requirement indicators
            updateRequirement('req-length', hasLength);
            updateRequirement('req-uppercase', hasUpper);
            updateRequirement('req-lowercase', hasLower);
            updateRequirement('req-number', hasNumber);
            updateRequirement('req-special', hasSpecial);
            
            // Calculate strength
            let strength = 0;
            if (hasLength) strength += 20;
            if (hasUpper) strength += 20;
            if (hasLower) strength += 20;
            if (hasNumber) strength += 20;
            if (hasSpecial) strength += 20;
            
            // Update strength bar
            strengthBar.style.width = strength + '%';
            
            // Update strength text and color
            let color = '#dc3545'; // red
            let text = 'Very weak';
            
            if (strength >= 20 && strength < 40) {
                color = '#ffc107'; // yellow
                text = 'Weak';
            } else if (strength >= 40 && strength < 60) {
                color = '#17a2b8'; // teal
                text = 'Fair';
            } else if (strength >= 60 && strength < 80) {
                color = '#28a745'; // green
                text = 'Good';
            } else if (strength >= 80) {
                color = '#20c997'; // bright green
                text = 'Strong';
            }
            
            strengthBar.style.backgroundColor = color;
            strengthText.textContent = text;
            strengthText.style.color = color;
            
            checkPasswordMatch();
        }
        
        function updateRequirement(id, isValid) {
            const element = document.getElementById(id);
            const icon = element.querySelector('i');
            
            if (isValid) {
                element.classList.remove('invalid');
                icon.style.color = '#28a745'; // green
            } else {
                element.classList.add('invalid');
                icon.style.color = '#dc3545'; // red
            }
        }
        
        function checkPasswordMatch() {
            const password = document.getElementById('newPassword').value;
            const confirm = document.getElementById('confirmPassword').value;
            const matchElement = document.getElementById('req-match');
            const icon = matchElement.querySelector('i');
            const saveButton = document.getElementById('savePasswordBtn');
            
            const isValid = password === confirm && password.length > 0;
            
            if (isValid) {
                matchElement.classList.remove('invalid');
                icon.style.color = '#28a745';
                saveButton.disabled = false;
            } else {
                matchElement.classList.add('invalid');
                icon.style.color = '#dc3545';
                saveButton.disabled = true;
            }
            
            return isValid;
        }

        // Two-factor authentication toggle
        document.getElementById('twoFactorToggle').addEventListener('change', function() {
            document.getElementById('twoFactorInfo').style.display = this.checked ? 'block' : 'none';
        });

        // Theme preview
        document.getElementById('themeSelect').addEventListener('change', function() {
            if (this.value === 'dark') {
                document.documentElement.style.setProperty('--primary', '#0d47a1');
                document.documentElement.style.setProperty('--primary-light', '#0a3d91');
                document.documentElement.style.setProperty('--primary-dark', '#082f75');
                document.documentElement.style.setProperty('--light', '#2d3748');
                document.documentElement.style.setProperty('--dark', '#f7fafc');
                document.documentElement.style.setProperty('--text', '#e2e8f0');
                document.documentElement.style.setProperty('--border', '#4a5568');
            } else {
                // Reset to light theme
                document.documentElement.style.setProperty('--primary', '#1a76d2');
                document.documentElement.style.setProperty('--primary-light', '#e3f2fd');
                document.documentElement.style.setProperty('--primary-dark', '#0d47a1');
                document.documentElement.style.setProperty('--light', '#f8f9fa');
                document.documentElement.style.setProperty('--dark', '#212529');
                document.documentElement.style.setProperty('--text', '#333333');
                document.documentElement.style.setProperty('--border', '#dee2e6');
            }
        });

        // Reset profile form
        function resetProfileForm() {
            if (confirm('Are you sure you want to reset all changes?')) {
                document.getElementById('profileForm').reset();
                // Reset avatar to initials
                const avatar = document.getElementById('profileAvatar');
                avatar.innerHTML = `
                    <%= nurseName.substring(0, 2).toUpperCase() %>
                    <div class="profile-avatar-edit" onclick="document.getElementById('avatarInput').click()">
                        <i class="fas fa-camera"></i> Change Photo
                    </div>
                `;
            }
        }

        // Logout other sessions
        function logoutOtherSessions() {
            if (confirm('This will log you out from all other devices. Continue?')) {
                // AJAX call to logout other sessions
                $.ajax({
                    url: 'logoutOtherSessions.jsp',
                    type: 'POST',
                    success: function(response) {
                        alert('Successfully logged out from other sessions.');
                    },
                    error: function() {
                        alert('Failed to logout from other sessions.');
                    }
                });
            }
        }

        // Form validation
        document.getElementById('profileForm').addEventListener('submit', function(e) {
            const name = this.querySelector('input[name="name"]').value.trim();
            const email = this.querySelector('input[name="email"]').value.trim();
            
            if (!name || !email) {
                e.preventDefault();
                alert('Please fill in all required fields.');
                return false;
            }
            
            if (!isValidEmail(email)) {
                e.preventDefault();
                alert('Please enter a valid email address.');
                return false;
            }
        });
        
        document.getElementById('securityForm').addEventListener('submit', function(e) {
            if (!checkPasswordMatch()) {
                e.preventDefault();
                alert('Passwords do not match or are too weak.');
                return false;
            }
            
            // Check if all requirements are met
            const requirements = document.querySelectorAll('.requirement-item:not(#req-match)');
            let allMet = true;
            
            requirements.forEach(req => {
                if (req.classList.contains('invalid')) {
                    allMet = false;
                }
            });
            
            if (!allMet) {
                e.preventDefault();
                alert('Please meet all password requirements.');
                return false;
            }
        });
        
        function isValidEmail(email) {
            const re = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
            return re.test(email);
        }

        // Initialize password strength check
        checkPasswordStrength();
    </script>
</body>
</html>