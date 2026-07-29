<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, java.util.*" %>
<%@ page import="com.hospital.util.DBConnection" %>

<%
HttpSession sess = request.getSession(false);

if (sess == null || sess.getAttribute("user_id") == null || !"laboratory".equals(sess.getAttribute("role"))) {
    response.sendRedirect("login.jsp");
    return;
}

int userId = (Integer) sess.getAttribute("user_id");
String errorMessage = null;
String successMessage = null;

// Initialize lab staff data
String staffName = "";
String staffEmail = "";
String staffPhone = "";
String staffDesignation = "";
String labName = "";
String userInitials = "LS";

Connection conn = null;
PreparedStatement pstmt = null;
ResultSet rs = null;

try {
    Class.forName("com.mysql.cj.jdbc.Driver");
    conn = DBConnection.getConnection();
    
    // Get lab staff details
    String staffQuery = "SELECT ls.name, ls.phone, ls.designation, u.email, l.name as lab_name " +
                       "FROM lab_staff ls " +
                       "JOIN users u ON ls.user_id = u.id " +
                       "LEFT JOIN laboratories l ON ls.lab_id = l.id " +
                       "WHERE ls.user_id = ? AND ls.status = 'active'";
    
    pstmt = conn.prepareStatement(staffQuery);
    pstmt.setInt(1, userId);
    rs = pstmt.executeQuery();
    
    if (rs.next()) {
        staffName = rs.getString("name");
        staffPhone = rs.getString("phone") != null ? rs.getString("phone") : "";
        staffDesignation = rs.getString("designation") != null ? rs.getString("designation") : "Lab Technician";
        staffEmail = rs.getString("email");
        labName = rs.getString("lab_name");
        
        // Get initials from name
        if (staffName != null && !staffName.trim().isEmpty()) {
            String[] nameParts = staffName.split(" ");
            if (nameParts.length > 0) {
                userInitials = nameParts[0].substring(0, 1).toUpperCase();
                if (nameParts.length > 1) {
                    userInitials += nameParts[nameParts.length - 1].substring(0, 1).toUpperCase();
                }
            }
        }
    }
    
    // Check if form was submitted
    if ("POST".equalsIgnoreCase(request.getMethod())) {
        // Get form data - only name and phone are editable
        String name = request.getParameter("name");
        String phone = request.getParameter("phone");
        
        // Validate input
        if (name == null || name.trim().isEmpty()) {
            errorMessage = "Name is required!";
        } else if (phone != null && !phone.trim().isEmpty() && !phone.matches("^[0-9+\\s\\-()]{10,15}$")) {
            errorMessage = "Please enter a valid phone number (10-15 digits with optional +, -, spaces, or parentheses)";
        } else {
            // Update lab staff information
            String updateQuery = "UPDATE lab_staff SET name = ?, phone = ? WHERE user_id = ?";
            pstmt = conn.prepareStatement(updateQuery);
            pstmt.setString(1, name.trim());
            pstmt.setString(2, phone != null ? phone.trim() : "");
            pstmt.setInt(3, userId);
            
            int rowsUpdated = pstmt.executeUpdate();
            if (rowsUpdated > 0) {
                successMessage = "Profile updated successfully!";
                // Update session and local variables
                staffName = name.trim();
                staffPhone = phone != null ? phone.trim() : "";
                
                // Also update users table name if needed
                String updateUserQuery = "UPDATE users SET name = ? WHERE id = ?";
                pstmt = conn.prepareStatement(updateUserQuery);
                pstmt.setString(1, name.trim());
                pstmt.setInt(2, userId);
                pstmt.executeUpdate();
            } else {
                errorMessage = "Failed to update profile. Please try again.";
            }
        }
    }

} catch (Exception e) {
    e.printStackTrace();
    errorMessage = "Error loading data: " + e.getMessage();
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
    <title>Edit Profile | CareSuite Lab</title>
    
    <!-- Bootstrap CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/css/bootstrap.min.css" rel="stylesheet">
    <!-- Font Awesome -->
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <style>
        :root {
    /* Primary Medical Green */
    --primary-color: #2e7d32;
    --primary-light: #4caf50;
    --primary-dark: #1b5e20;

    /* Secondary & Accent */
    --secondary-color: #26a69a;   /* Teal */
    --accent: #29b6f6;            /* Accent blue */

    /* Status Colors */
    --success: #4caf50;
    --warning: #ffc107;
    --danger: #f44336;
    --info: #29b6f6;

    /* Neutrals */
    --light: #f8f9fa;
    --dark-gray: #495057;
    --medium-gray: #e9ecef;
    --text-dark: #212529;
    --text-muted: #6c757d;
    --border: #e9ecef;

    /* Elevation (medical, green-tinted) */
    --shadow: 0 2px 10px rgba(46, 125, 50, 0.08);
    --shadow-lg: 0 4px 20px rgba(46, 125, 50, 0.12);

    /* UI Shape & Motion */
    --card-radius: 12px;
    --transition: all 0.3s ease;
}

        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        body {
            font-family: 'Inter', -apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif;
            background: linear-gradient(135deg, #f5f7fa 0%, #e4f2ff 100%);
            color: var(--text-dark);
            line-height: 1.6;
            min-height: 100vh;
        }

        /* Dashboard Layout */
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

        .staff-profile {
            padding: 2rem;
            text-align: center;
            border-bottom: 1px solid rgba(255, 255, 255, 0.15);
        }

        .staff-avatar {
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

        /* Profile Form */
        .profile-form-container {
            background: white;
            border-radius: var(--card-radius);
            padding: 2.5rem;
            box-shadow: var(--shadow-lg);
            margin-bottom: 2rem;
            max-width: 800px;
            margin: 0 auto;
        }

        .form-section {
            margin-bottom: 2rem;
        }

        .section-title {
            color: var(--primary-dark);
            font-weight: 700;
            margin-bottom: 1.5rem;
            padding-bottom: 0.75rem;
            border-bottom: 2px solid var(--primary-light);
            display: flex;
            align-items: center;
            gap: 10px;
            font-size: 1.5rem;
        }

        .section-title i {
            color: var(--primary-color);
            font-size: 1.2rem;
        }

        .form-group {
            margin-bottom: 1.5rem;
        }

        .form-label {
            font-weight: 600;
            color: var(--text-dark);
            margin-bottom: 0.5rem;
            display: flex;
            align-items: center;
            gap: 5px;
        }

        .form-label i {
            color: var(--primary-color);
            font-size: 0.9rem;
        }

        .form-control {
            padding: 0.75rem 1rem;
            border: 2px solid var(--medium-gray);
            border-radius: 12px;
            font-size: 0.95rem;
            transition: var(--transition);
            background: white;
        }

        .form-control:focus {
            outline: none;
            border-color: var(--primary-color);
            box-shadow: 0 0 0 3px var(--primary-light);
        }

        .form-control[readonly] {
            background-color: var(--light);
            cursor: not-allowed;
            color: var(--dark-gray);
        }

        .form-text {
            font-size: 0.875rem;
            color: var(--dark-gray);
            margin-top: 0.25rem;
        }

        /* Read-only Info Cards */
        .info-card {
            background: var(--light);
            border-radius: var(--card-radius);
            padding: 1.25rem;
            margin-bottom: 1rem;
            border-left: 4px solid var(--primary-color);
        }

        .info-label {
            font-size: 0.875rem;
            color: var(--dark-gray);
            font-weight: 600;
            text-transform: uppercase;
            letter-spacing: 0.5px;
            margin-bottom: 0.25rem;
        }

        .info-value {
            font-size: 1rem;
            color: var(--text-dark);
            font-weight: 500;
        }

        /* Action Buttons */
        .action-buttons {
            display: flex;
            gap: 1rem;
            justify-content: flex-end;
            padding-top: 2rem;
            border-top: 1px solid var(--border);
            margin-top: 2rem;
        }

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
        }

        .btn:hover {
            transform: translateY(-2px);
            box-shadow: 0 8px 15px rgba(0, 0, 0, 0.1);
        }

        .btn-save {
            background: linear-gradient(135deg, var(--primary-color), var(--primary-dark));
            color: white;
        }

        .btn-save:hover {
            background: linear-gradient(135deg, var(--primary-dark), #004080);
        }

        .btn-cancel {
            background: white;
            color: var(--dark-gray);
            border: 2px solid var(--border);
        }

        .btn-cancel:hover {
            background: var(--border);
            color: var(--text-dark);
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

        .alert-success {
            background: #D1FAE5;
            color: #065F46;
            border-left: 4px solid #10B981;
        }

        /* Responsive Design */
        @media (max-width: 768px) {
            .sidebar {
                width: 80px;
                padding: 1rem 0;
            }
            
            .sidebar .brand-text,
            .sidebar .nav-text,
            .sidebar .staff-profile {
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
            
            .profile-form-container {
                padding: 1.5rem;
            }
            
            .action-buttons {
                flex-direction: column;
            }
            
            .btn {
                width: 100%;
                justify-content: center;
            }
        }

        @media (max-width: 576px) {
            .top-header {
                flex-direction: column;
                align-items: flex-start;
                gap: 1rem;
            }
            
            .header-actions {
                width: 100%;
                justify-content: flex-end;
            }
        }

        /* Custom Scrollbar */
        ::-webkit-scrollbar {
            width: 8px;
            height: 8px;
        }

        ::-webkit-scrollbar-track {
            background: #f1f1f1;
            border-radius: 4px;
        }

        ::-webkit-scrollbar-thumb {
            background: var(--primary-color);
            border-radius: 4px;
        }

        ::-webkit-scrollbar-thumb:hover {
            background: var(--primary-dark);
        }

        /* Validation Styles */
        .is-invalid {
            border-color: var(--danger) !important;
        }

        .invalid-feedback {
            color: var(--danger);
            font-size: 0.875rem;
            margin-top: 0.25rem;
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
                        <i class="fas fa-heartbeat"></i>
                    </div>
                    <span class="brand-text">CareSuite Lab</span>
                </div>
            </div>
            
            <div class="staff-profile">
                <div class="staff-avatar">
                    <%= userInitials %>
                </div>
                <h6 class="mb-2 fw-bold"><%= staffName %></h6>
                <p class="small mb-0 opacity-90"><i class="fas fa-user-tag me-1"></i> <%= staffDesignation %></p>
                <p class="small mt-2 mb-0 opacity-75">
                    <i class="fas fa-flask me-1"></i> <%= labName != null ? labName : "Laboratory" %>
                </p>
            </div>
            
            <ul class="nav-menu">
                <li class="nav-item">
                    <a href="lab_dashboard.jsp" class="nav-link">
                        <i class="fas fa-tachometer-alt nav-icon"></i>
                        <span class="nav-text">Dashboard</span>
                    </a>
                </li>
                <li class="nav-item">
                    <a href="lab_testlist.jsp" class="nav-link">
                        <i class="fas fa-vial nav-icon"></i>
                        <span class="nav-text">Lab Tests</span>
                    </a>
                </li>
                <li class="nav-item">
                    <a href="lab_requests.jsp" class="nav-link">
                        <i class="fas fa-clipboard-list nav-icon"></i>
                        <span class="nav-text">Lab Requests</span>
                    </a>
                </li>
                <li class="nav-item">
                    <a href="lab_reports.jsp" class="nav-link">
                        <i class="fas fa-chart-bar nav-icon"></i>
                        <span class="nav-text">Reports</span>
                    </a>
                </li>
                <li class="nav-item">
                    <a href="labstaff_profile.jsp" class="nav-link active">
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
                    <p><i class="fas fa-user-md me-1"></i> Update your personal information</p>
                </div>
                <div class="header-actions">
                    <button class="btn btn-outline-secondary" onclick="window.location.href='labstaff_profile.jsp'">
                        <i class="fas fa-arrow-left"></i> Back to Profile
                    </button>
                </div>
            </div>

            <!-- Messages -->
            <% if (errorMessage != null) { %>
                <div class="alert alert-danger alert-dismissible fade show" role="alert">
                    <i class="fas fa-exclamation-triangle me-2"></i>
                    <%= errorMessage %>
                    <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                </div>
            <% } %>
            
            <% if (successMessage != null) { %>
                <div class="alert alert-success alert-dismissible fade show" role="alert">
                    <i class="fas fa-check-circle me-2"></i>
                    <%= successMessage %>
                    <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                </div>
            <% } %>

            <!-- Profile Form -->
            <form method="POST" action="" class="profile-form-container" id="profileForm" onsubmit="return validateForm()">
                <!-- Editable Information Section -->
                <div class="form-section">
                    <h3 class="section-title">
                        <i class="fas fa-user-edit"></i> Editable Information
                    </h3>
                    
                    <div class="alert alert-info" style="background: #E0F2FE; border-left-color: var(--secondary-color); color: #075985;">
                        <i class="fas fa-info-circle me-2"></i>
                        You can only update your name and contact number. All other fields are managed by the system administrator.
                    </div>
                    
                    <div class="row">
                        <div class="col-md-6">
                            <div class="form-group">
                                <label class="form-label">
                                    <i class="fas fa-signature"></i> Full Name *
                                </label>
                                <input type="text" class="form-control" name="name" 
                                       value="<%= staffName %>" required
                                       placeholder="Enter your full name">
                                <div class="invalid-feedback" id="nameError"></div>
                            </div>
                        </div>
                        
                        <div class="col-md-6">
                            <div class="form-group">
                                <label class="form-label">
                                    <i class="fas fa-phone"></i> Contact Number
                                </label>
                                <input type="tel" class="form-control" name="phone" 
                                       value="<%= staffPhone %>"
                                       placeholder="e.g., +91 9876543210"
                                       pattern="^[0-9+\s\-()]{10,15}$">
                                <div class="invalid-feedback" id="phoneError"></div>
                                <small class="form-text">Optional. Enter 10-15 digits with optional +, -, spaces, or parentheses</small>
                            </div>
                        </div>
                    </div>
                </div>

                <!-- Read-only Information Section -->
                <div class="form-section">
                    <h3 class="section-title">
                        <i class="fas fa-info-circle"></i> System Information
                    </h3>
                    
                    <div class="alert alert-warning" style="background: #FEF3C7; border-left-color: #F59E0B; color: #92400E;">
                        <i class="fas fa-lock me-2"></i>
                        These fields cannot be edited. Contact your administrator for changes.
                    </div>
                    
                    <div class="row">
                        <div class="col-md-6">
                            <div class="info-card">
                                <div class="info-label">
                                    <i class="fas fa-envelope me-1"></i> Email Address
                                </div>
                                <div class="info-value"><%= staffEmail %></div>
                            </div>
                        </div>
                        
                        <div class="col-md-6">
                            <div class="info-card">
                                <div class="info-label">
                                    <i class="fas fa-user-tag me-1"></i> Designation
                                </div>
                                <div class="info-value"><%= staffDesignation %></div>
                            </div>
                        </div>
                    </div>
                    
                    <div class="row">
                        <div class="col-md-6">
                            <div class="info-card">
                                <div class="info-label">
                                    <i class="fas fa-flask me-1"></i> Laboratory
                                </div>
                                <div class="info-value"><%= labName != null ? labName : "Not assigned" %></div>
                            </div>
                        </div>
                        
                        <div class="col-md-6">
                            <div class="info-card">
                                <div class="info-label">
                                    <i class="fas fa-user-shield me-1"></i> User Role
                                </div>
                                <div class="info-value">Laboratory Staff</div>
                            </div>
                        </div>
                    </div>
                </div>

                <!-- Action Buttons -->
                <div class="action-buttons">
                    <button type="button" class="btn btn-cancel" onclick="window.location.href='lab_profile.jsp'">
                        <i class="fas fa-times"></i> Cancel
                    </button>
                    <button type="submit" class="btn btn-save" id="saveButton">
                        <i class="fas fa-save"></i> Save Changes
                    </button>
                </div>
            </form>
        </div>
    </div>

    <!-- Bootstrap JS -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        // Form validation
        function validateForm() {
            let isValid = true;
            
            // Clear previous errors
            document.querySelectorAll('.is-invalid').forEach(el => el.classList.remove('is-invalid'));
            document.querySelectorAll('.invalid-feedback').forEach(el => el.textContent = '');
            
            // Validate name
            const nameField = document.querySelector('[name="name"]');
            if (!nameField.value.trim()) {
                nameField.classList.add('is-invalid');
                document.getElementById('nameError').textContent = 'Name is required';
                isValid = false;
            } else if (nameField.value.trim().length < 2) {
                nameField.classList.add('is-invalid');
                document.getElementById('nameError').textContent = 'Name must be at least 2 characters';
                isValid = false;
            }
            
            // Validate phone if provided
            const phoneField = document.querySelector('[name="phone"]');
            if (phoneField.value.trim()) {
                const phoneRegex = /^[0-9+\s\-()]{10,15}$/;
                if (!phoneRegex.test(phoneField.value)) {
                    phoneField.classList.add('is-invalid');
                    document.getElementById('phoneError').textContent = 'Please enter a valid phone number (10-15 digits with optional +, -, spaces, or parentheses)';
                    isValid = false;
                }
            }
            
            if (isValid) {
                // Show loading state
                const saveButton = document.getElementById('saveButton');
                saveButton.innerHTML = '<i class="fas fa-spinner fa-spin"></i> Saving...';
                saveButton.disabled = true;
                
                // Allow form submission
                return true;
            }
            
            return false;
        }
        
        // Real-time phone validation
        document.querySelector('[name="phone"]').addEventListener('input', function(e) {
            const phoneRegex = /^[0-9+\s\-()]{10,15}$/;
            if (this.value && !phoneRegex.test(this.value)) {
                this.classList.add('is-invalid');
                document.getElementById('phoneError').textContent = 'Please enter a valid phone number';
            } else {
                this.classList.remove('is-invalid');
                document.getElementById('phoneError').textContent = '';
            }
        });
        
        // Real-time name validation
        document.querySelector('[name="name"]').addEventListener('input', function(e) {
            if (!this.value.trim()) {
                this.classList.add('is-invalid');
                document.getElementById('nameError').textContent = 'Name is required';
            } else if (this.value.trim().length < 2) {
                this.classList.add('is-invalid');
                document.getElementById('nameError').textContent = 'Name must be at least 2 characters';
            } else {
                this.classList.remove('is-invalid');
                document.getElementById('nameError').textContent = '';
            }
        });
        
        // Initialize tooltips
        document.addEventListener('DOMContentLoaded', function() {
            // Add animation to form
            const form = document.querySelector('.profile-form-container');
            form.style.opacity = '0';
            form.style.transform = 'translateY(20px)';
            
            setTimeout(() => {
                form.style.transition = 'all 0.6s ease-out';
                form.style.opacity = '1';
                form.style.transform = 'translateY(0)';
            }, 100);
            
            // Initialize Bootstrap tooltips if any
            var tooltipTriggerList = [].slice.call(document.querySelectorAll('[data-bs-toggle="tooltip"]'));
            var tooltipList = tooltipTriggerList.map(function (tooltipTriggerEl) {
                return new bootstrap.Tooltip(tooltipTriggerEl);
            });
        });
    </script>
</body>
</html>