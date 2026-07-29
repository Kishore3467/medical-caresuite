<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, java.util.*, java.text.SimpleDateFormat" %>
<%@ page import="com.hospital.util.DBConnection" %>

<%
HttpSession sess = request.getSession(false);

if (sess == null ||
    sess.getAttribute("hospital_id") == null ||
    sess.getAttribute("lab_id") == null ||
    sess.getAttribute("user_id") == null) {

    response.sendRedirect("login.jsp");
    return;
}

int hospitalId = (Integer) sess.getAttribute("hospital_id");
int labId = (Integer) sess.getAttribute("lab_id");
int userId = (Integer) sess.getAttribute("user_id");

// Get lab staff details
String staffName = "";
String labName = "";
String userEmail = "";
String userRole = "";
String userInitials = "LS";

// Statistics variables
int totalTests = 0;
int pendingCount = 0;
int collectedCount = 0;
int processingCount = 0;
int completedCount = 0;
int urgentRequests = 0;
int todayRequests = 0;
int totalStaff = 0;

Connection conn = null;
PreparedStatement pstmt = null;
ResultSet rs = null;

try {
    Class.forName("com.mysql.cj.jdbc.Driver");
    conn = DBConnection.getConnection();
    
    // Get lab staff details
    String staffQuery = "SELECT ls.name, ls.designation, l.name as lab_name, u.email, u.role " +
                       "FROM lab_staff ls " +
                       "JOIN laboratories l ON ls.lab_id = l.id " +
                       "JOIN users u ON ls.user_id = u.id " +
                       "WHERE ls.hospital_id = ? AND ls.lab_id = ? AND ls.user_id = ? " +
                       "AND ls.status = 'active' AND l.status = 'active'";
    
    pstmt = conn.prepareStatement(staffQuery);
    pstmt.setInt(1, hospitalId);
    pstmt.setInt(2, labId);
    pstmt.setInt(3, userId);
    rs = pstmt.executeQuery();
    
    if (rs.next()) {
        staffName = rs.getString("name");
        labName = rs.getString("lab_name");
        userEmail = rs.getString("email");
        userRole = rs.getString("role");
        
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
        
        // Store in session for later use
        sess.setAttribute("staffName", staffName);
        sess.setAttribute("labName", labName);
        sess.setAttribute("userInitials", userInitials);
    }
    
    // Get statistics for current lab
    // Total active tests
    String testsQuery = "SELECT COUNT(*) as count FROM lab_tests WHERE lab_id = ? AND status = 'active'";
    pstmt = conn.prepareStatement(testsQuery);
    pstmt.setInt(1, labId);
    rs = pstmt.executeQuery();
    if (rs.next()) totalTests = rs.getInt("count");
    
    // Get lab requests statistics
    String statsQuery = "SELECT status, COUNT(*) as count " +
                       "FROM lab_requests " +
                       "WHERE hospital_id = ? AND lab_id = ? " +
                       "GROUP BY status";
    
    pstmt = conn.prepareStatement(statsQuery);
    pstmt.setInt(1, hospitalId);
    pstmt.setInt(2, labId);
    rs = pstmt.executeQuery();
    
    while (rs.next()) {
        String status = rs.getString("status");
        int count = rs.getInt("count");
        
        switch(status.toLowerCase()) {
            case "requested":
                pendingCount = count;
                break;
            case "sample_collected":
                collectedCount = count;
                break;
            case "processing":
                processingCount = count;
                break;
            case "completed":
                completedCount = count;
                break;
        }
    }
    
    // Get urgent requests
    String urgentQuery = "SELECT COUNT(*) as count FROM lab_requests " +
                        "WHERE hospital_id = ? AND lab_id = ? AND priority IN ('urgent', 'stat')";
    pstmt = conn.prepareStatement(urgentQuery);
    pstmt.setInt(1, hospitalId);
    pstmt.setInt(2, labId);
    rs = pstmt.executeQuery();
    if (rs.next()) urgentRequests = rs.getInt("count");
    
    // Today's requests
    String todayQuery = "SELECT COUNT(*) as count FROM lab_requests " +
                       "WHERE hospital_id = ? AND lab_id = ? AND DATE(requested_date) = CURDATE()";
    pstmt = conn.prepareStatement(todayQuery);
    pstmt.setInt(1, hospitalId);
    pstmt.setInt(2, labId);
    rs = pstmt.executeQuery();
    if (rs.next()) todayRequests = rs.getInt("count");
    
    // Get lab staff count
    String staffCountQuery = "SELECT COUNT(*) as count FROM lab_staff " +
                           "WHERE lab_id = ? AND status = 'active'";
    pstmt = conn.prepareStatement(staffCountQuery);
    pstmt.setInt(1, labId);
    rs = pstmt.executeQuery();
    if (rs.next()) totalStaff = rs.getInt("count");
    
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
    <title>Laboratory Dashboard | CareSuite</title>
    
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

        /* Stats Grid */
        .stats-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(240px, 1fr));
            gap: 1.5rem;
            margin-bottom: 2.5rem;
        }

        .stat-card {
            background: white;
            border-radius: var(--card-radius);
            padding: 1.75rem;
            box-shadow: var(--shadow);
            border-top: 6px solid;
            transition: var(--transition);
            height: 100%;
            position: relative;
            overflow: hidden;
        }

        .stat-card::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            height: 4px;
            background: linear-gradient(90deg, var(--primary-color), transparent);
        }

        .stat-card:hover {
            transform: translateY(-8px);
            box-shadow: var(--shadow-lg);
        }

        .stat-card.tests { border-top-color: var(--primary-color); }
        .stat-card.requests { border-top-color: var(--secondary-color); }
        .stat-card.pending { border-top-color: var(--warning); }
        .stat-card.collected { border-top-color: var(--info); }
        .stat-card.processing { border-top-color: #8B5CF6; }
        .stat-card.completed { border-top-color: var(--success); }
        .stat-card.urgent { border-top-color: var(--danger); }
        .stat-card.today { border-top-color: #06d6a0; }
        .stat-card.staff { border-top-color: #06d6a0; }

        .stat-icon {
            width: 56px;
            height: 56px;
            border-radius: 14px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1.5rem;
            margin-bottom: 1.25rem;
            transition: var(--transition);
        }

        .stat-card:hover .stat-icon {
            transform: scale(1.1);
        }

        .stat-card.tests .stat-icon { background: var(--primary-light); color: var(--primary-color); }
        .stat-card.requests .stat-icon { background: #D1FAE5; color: var(--secondary-color); }
        .stat-card.pending .stat-icon { background: #FEF3C7; color: var(--warning); }
        .stat-card.collected .stat-icon { background: #EDE9FE; color: var(--info); }
        .stat-card.processing .stat-icon { background: #F3E8FF; color: #8B5CF6; }
        .stat-card.completed .stat-icon { background: #D1FAE5; color: var(--success); }
        .stat-card.urgent .stat-icon { background: #FEE2E2; color: var(--danger); }
        .stat-card.today .stat-icon { background: #ccfbf1; color: #06d6a0; }
        .stat-card.staff .stat-icon { background: #ccfbf1; color: #06d6a0; }

        .stat-number {
            font-size: 2.25rem;
            font-weight: 800;
            margin-bottom: 0.5rem;
            color: var(--text-dark);
            font-family: 'Segoe UI', system-ui, -apple-system;
        }

        .stat-label {
            font-size: 0.875rem;
            color: var(--dark-gray);
            text-transform: uppercase;
            letter-spacing: 1px;
            font-weight: 600;
        }

        /* Recent Requests */
        .requests-container {
            background: white;
            border-radius: var(--card-radius);
            box-shadow: var(--shadow-lg);
            padding: 2rem;
            margin-bottom: 2rem;
            border: 1px solid var(--border);
        }

        .requests-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 2rem;
            flex-wrap: wrap;
            gap: 1.5rem;
        }

        .requests-header h3 {
            color: var(--primary-dark);
            font-weight: 700;
            margin: 0;
            display: flex;
            align-items: center;
            gap: 12px;
            font-size: 1.5rem;
        }

        /* Request Table */
        .request-table {
            width: 100%;
            border-collapse: separate;
            border-spacing: 0;
        }

        .request-table thead {
            background: linear-gradient(135deg, var(--primary-light), #E0F2FE);
        }

        .request-table th {
            padding: 1rem 1.25rem;
            text-align: left;
            font-weight: 600;
            color: var(--primary-dark);
            border-bottom: 2px solid var(--primary-color);
            font-size: 0.875rem;
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }

        .request-table td {
            padding: 1.25rem;
            border-bottom: 1px solid var(--border);
            vertical-align: middle;
        }

        .request-table tbody tr {
            transition: var(--transition);
        }

        .request-table tbody tr:hover {
            background: #f8fafc;
        }

        .patient-info {
            display: flex;
            align-items: center;
            gap: 12px;
        }

        .patient-avatar {
            width: 40px;
            height: 40px;
            border-radius: 50%;
            background: var(--primary-light);
            display: flex;
            align-items: center;
            justify-content: center;
            color: var(--primary-color);
            font-weight: 600;
        }

        .patient-details h6 {
            margin: 0;
            font-weight: 600;
            color: var(--text-dark);
        }

        .patient-details small {
            color: var(--dark-gray);
            font-size: 0.875rem;
        }

        .status-badge {
            display: inline-block;
            padding: 0.5rem 1rem;
            border-radius: 20px;
            font-size: 0.75rem;
            font-weight: 700;
            text-transform: uppercase;
            letter-spacing: 0.5px;
            transition: var(--transition);
        }

        .status-requested { background: #FEF3C7; color: #92400E; }
        .status-sample_collected { background: #DBEAFE; color: #1E40AF; }
        .status-processing { background: #EDE9FE; color: #5B21B6; }
        .status-completed { background: #D1FAE5; color: #065F46; }
        
        .priority-badge {
            display: inline-block;
            padding: 0.25rem 0.75rem;
            border-radius: 12px;
            font-size: 0.7rem;
            font-weight: 700;
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }
        
        .priority-normal { background: #D1FAE5; color: #065F46; }
        .priority-urgent { background: #FEE2E2; color: #991B1B; }
        .priority-stat { background: #FFEDD5; color: #9A3412; }

        .action-btn {
            padding: 0.5rem 1rem;
            border-radius: 8px;
            border: none;
            font-weight: 600;
            font-size: 0.875rem;
            cursor: pointer;
            transition: var(--transition);
            display: inline-flex;
            align-items: center;
            gap: 6px;
        }

        .btn-view {
            background: var(--primary-light);
            color: var(--primary-color);
        }

        .btn-view:hover {
            background: var(--primary-color);
            color: white;
        }

        .btn-process {
            background: #D1FAE5;
            color: var(--success);
        }

        .btn-process:hover {
            background: var(--success);
            color: white;
        }

        .btn-upload {
            background: #F3E8FF;
            color: #8B5CF6;
        }

        .btn-upload:hover {
            background: #8B5CF6;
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
            background: linear-gradient(135deg, var(--primary-dark), #004080);
            color: white;
        }

        .btn-outline-secondary {
            border: 2px solid var(--border);
            color: var(--dark-gray);
            background: transparent;
        }

        .btn-outline-secondary:hover {
            background: var(--border);
            color: var(--text-dark);
            border-color: var(--border);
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

        /* Modal Styles */
        .modal-content {
            border-radius: var(--card-radius);
            border: none;
            box-shadow: var(--shadow-lg);
        }

        .modal-header {
            background: linear-gradient(135deg, var(--primary-color), var(--primary-dark));
            color: white;
            border-radius: var(--card-radius) var(--card-radius) 0 0;
            padding: 1.5rem;
        }

        .modal-title {
            display: flex;
            align-items: center;
            gap: 10px;
            font-weight: 600;
        }
        
        /* Request Details Modal Styling */
        .request-detail-card {
            background: var(--light);
            border-radius: 12px;
            padding: 1.25rem;
            margin-bottom: 1.25rem;
        }
        
        .request-detail-label {
            font-size: 0.75rem;
            text-transform: uppercase;
            letter-spacing: 1px;
            font-weight: 600;
            color: var(--text-muted);
            margin-bottom: 0.5rem;
        }
        
        .request-detail-value {
            font-size: 1rem;
            font-weight: 500;
            color: var(--text-dark);
            word-break: break-word;
        }
        
        .test-item {
            border-left: 3px solid var(--primary-color);
            padding: 0.75rem 1rem;
            background: white;
            margin-bottom: 0.5rem;
            border-radius: 8px;
        }
        
        .timeline-item {
            position: relative;
            padding-left: 2rem;
            padding-bottom: 1rem;
            border-left: 2px solid var(--border);
        }
        
        .timeline-item:last-child {
            border-left-color: transparent;
        }
        
        .timeline-icon {
            position: absolute;
            left: -0.75rem;
            top: 0;
            width: 1.5rem;
            height: 1.5rem;
            border-radius: 50%;
            background: white;
            display: flex;
            align-items: center;
            justify-content: center;
            box-shadow: 0 2px 5px rgba(0,0,0,0.1);
        }
        
        .timeline-content {
            padding-bottom: 0.5rem;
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
            
            .stats-grid {
                grid-template-columns: 1fr;
            }
            
            .request-table {
                display: block;
                overflow-x: auto;
            }
        }

        @media (max-width: 576px) {
            .requests-header {
                flex-direction: column;
                align-items: stretch;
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
                <p class="small mb-0 opacity-90"><i class="fas fa-user-tag me-1"></i> Lab Technician</p>
                <p class="small mt-2 mb-0 opacity-75">
                    <i class="fas fa-flask me-1"></i> <%= labName != null ? labName : "Laboratory" %>
                </p>
            </div>
            
            <ul class="nav-menu">
                <li class="nav-item">
                    <a href="lab_dashboard.jsp" class="nav-link active">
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
                    <a href="lab_requests.jsp" class="nav-link ">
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
                    <a href="labstaff_profile.jsp" class="nav-link">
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
                    <h1><i class="fas fa-flask me-2 text-primary"></i>Welcome, <%= staffName %></h1>
                    <p><i class="fas fa-hospital me-1"></i> <%= labName != null ? labName : "Laboratory Dashboard" %></p>
                </div>
                <div class="header-actions">
                    <button class="btn btn-primary" onclick="showNewRequestModal()">
                        <i class="fas fa-plus-circle me-1"></i> New Request
                    </button>
                    <button class="btn btn-outline-secondary" onclick="refreshDashboard()">
                        <i class="fas fa-sync-alt me-1"></i> Refresh
                    </button>
                </div>
            </div>

            <!-- Urgent Requests Warning -->
            <% if (urgentRequests > 0) { %>
                <div class="alert alert-warning">
                    <i class="fas fa-exclamation-circle me-2"></i>
                    <strong>Urgent Requests Alert:</strong> <%= urgentRequests %> urgent requests need immediate attention.
                    <a href="lab_requests.jsp?priority=urgent" class="fw-bold text-decoration-none ms-2">View Urgent →</a>
                </div>
            <% } %>

            <!-- Statistics Grid -->
            <div class="stats-grid">
                <div class="stat-card tests">
                    <div class="stat-icon"><i class="fas fa-vial"></i></div>
                    <div class="stat-number"><%= totalTests %></div>
                    <div class="stat-label">Lab Tests</div>
                </div>
                <div class="stat-card requests">
                    <div class="stat-icon"><i class="fas fa-clipboard-list"></i></div>
                    <div class="stat-number"><%= pendingCount + collectedCount + processingCount + completedCount %></div>
                    <div class="stat-label">Total Requests</div>
                </div>
                <div class="stat-card pending">
                    <div class="stat-icon"><i class="fas fa-hourglass-half"></i></div>
                    <div class="stat-number"><%= pendingCount %></div>
                    <div class="stat-label">Pending (Requested)</div>
                </div>
                <div class="stat-card collected">
                    <div class="stat-icon"><i class="fas fa-syringe"></i></div>
                    <div class="stat-number"><%= collectedCount %></div>
                    <div class="stat-label">Sample Collected</div>
                </div>
                <div class="stat-card processing">
                    <div class="stat-icon"><i class="fas fa-microscope"></i></div>
                    <div class="stat-number"><%= processingCount %></div>
                    <div class="stat-label">Processing</div>
                </div>
                <div class="stat-card completed">
                    <div class="stat-icon"><i class="fas fa-check-circle"></i></div>
                    <div class="stat-number"><%= completedCount %></div>
                    <div class="stat-label">Completed</div>
                </div>
                <div class="stat-card urgent">
                    <div class="stat-icon"><i class="fas fa-exclamation-triangle"></i></div>
                    <div class="stat-number"><%= urgentRequests %></div>
                    <div class="stat-label">Urgent Requests</div>
                </div>
                <div class="stat-card today">
                    <div class="stat-icon"><i class="fas fa-calendar-day"></i></div>
                    <div class="stat-number"><%= todayRequests %></div>
                    <div class="stat-label">Today's Requests</div>
                </div>
                <div class="stat-card staff">
                    <div class="stat-icon"><i class="fas fa-users"></i></div>
                    <div class="stat-number"><%= totalStaff %></div>
                    <div class="stat-label">Lab Staff</div>
                </div>
            </div>

            <!-- Recent Lab Requests -->
            <div class="requests-container">
                <div class="requests-header">
                    <h3><i class="fas fa-history text-primary"></i> Recent Lab Requests</h3>
                    <a href="lab_requests.jsp" class="btn btn-outline-secondary">
                        <i class="fas fa-eye"></i> View All Requests
                    </a>
                </div>
                
                <div class="table-responsive">
                    <table class="request-table">
                        <thead>
                            <tr>
                                <th>Request ID</th>
                                <th>Patient</th>
                                <th>Test Name</th>
                                <th>Status</th>
                                <th>Priority</th>
                                <th>Request Date</th>
                                <th>Actions</th>
                            </tr>
                        </thead>
                        <tbody id="requestsTableBody">
                            <%
                            Connection conn3 = null;
                            PreparedStatement pstmt3 = null;
                            ResultSet rs3 = null;
                            
                            try {
                                Class.forName("com.mysql.cj.jdbc.Driver");
                                conn3 = DBConnection.getConnection();
                                
                                // Fetch lab requests based on your schema
                                String requestsQuery = "SELECT lr.id, lr.request_id, p.name as patient_name, " +
                                                      "lt.test_name, lr.status, lr.requested_date, lr.priority " +
                                                      "FROM lab_requests lr " +
                                                      "LEFT JOIN patients p ON lr.patient_id = p.id " +
                                                      "LEFT JOIN lab_request_items lri ON lr.id = lri.lab_request_id " +
                                                      "LEFT JOIN lab_tests lt ON lri.test_id = lt.id " +
                                                      "WHERE lr.hospital_id = ? AND lr.lab_id = ? " +
                                                      "ORDER BY lr.requested_date DESC " +
                                                      "LIMIT 8";
                                
                                pstmt3 = conn3.prepareStatement(requestsQuery);
                                pstmt3.setInt(1, hospitalId);
                                pstmt3.setInt(2, labId);
                                rs3 = pstmt3.executeQuery();
                                
                                SimpleDateFormat sdf = new SimpleDateFormat("MMM dd, yyyy");
                                SimpleDateFormat timeFormat = new SimpleDateFormat("HH:mm");
                                
                                boolean hasData = false;
                                
                                while (rs3.next()) {
                                    hasData = true;
                                    int requestIdInt = rs3.getInt("id");
                                    String requestId = rs3.getString("request_id");
                                    String patientName = rs3.getString("patient_name");
                                    String testName = rs3.getString("test_name");
                                    String status = rs3.getString("status");
                                    java.util.Date requestedDate = rs3.getDate("requested_date");
                                    String priority = rs3.getString("priority");
                                    
                                    // Determine status class
                                    String statusClass = "";
                                    String statusText = "";
                                    
                                    switch(status.toLowerCase()) {
                                        case "requested":
                                            statusClass = "status-requested";
                                            statusText = "Requested";
                                            break;
                                        case "sample_collected":
                                            statusClass = "status-sample_collected";
                                            statusText = "Sample Collected";
                                            break;
                                        case "processing":
                                            statusClass = "status-processing";
                                            statusText = "Processing";
                                            break;
                                        case "completed":
                                            statusClass = "status-completed";
                                            statusText = "Completed";
                                            break;
                                        default:
                                            statusClass = "status-requested";
                                            statusText = status;
                                    }
                            %>
                            <tr>
                                <td>
                                    <strong>#<%= requestId != null ? requestId : "N/A" %></strong>
                                 </td>
                                 <td>
                                    <div class="patient-info">
                                        <div class="patient-avatar">
                                            <%= (patientName != null && !patientName.isEmpty()) ? patientName.charAt(0) : "W" %>
                                        </div>
                                        <div class="patient-details">
                                            <h6><%= patientName != null ? patientName : "Walk-in Patient" %></h6>
                                        </div>
                                    </div>
                                 </td>
                                 <td>
                                    <%= testName != null ? testName : "General Test" %>
                                 </td>
                                 <td>
                                    <span class="status-badge <%= statusClass %>"><%= statusText %></span>
                                 </td>
                                 <td>
                                    <span class="priority-badge priority-<%= priority != null ? priority : "normal" %>">
                                        <%= priority != null && priority.equals("urgent") ? "Urgent" : 
                                           priority != null && priority.equals("stat") ? "STAT" : "Normal" %>
                                    </span>
                                 </td>
                                 <td>
                                    <i class="far fa-clock text-muted me-1"></i>
                                    <%= requestedDate != null ? sdf.format(requestedDate) : "N/A" %>
                                 </td>
                                 <td>
                                    <div class="d-flex gap-2">
                                        <button class="action-btn btn-view" onclick="viewRequestDetails(<%= requestIdInt %>, '<%= requestId %>')">
                                            <i class="fas fa-eye"></i> View
                                        </button>
                                        
                                    </div>
                                 </td>
                             </tr>
                            <%
                                }
                                
                                if (!hasData) {
                            %>
                            <tr>
                                <td colspan="7" class="text-center py-4">
                                    <div class="text-muted">
                                        <i class="fas fa-clipboard-list fa-2x mb-3"></i>
                                        <p>No recent lab requests found</p>
                                    </div>
                                </td>
                            </tr>
                            <%
                                }
                            } catch (Exception e) {
                                e.printStackTrace();
                            } finally {
                                try { if (rs3 != null) rs3.close(); } catch (Exception e) {}
                                try { if (pstmt3 != null) pstmt3.close(); } catch (Exception e) {}
                                try { if (conn3 != null) conn3.close(); } catch (Exception e) {}
                            }
                            %>
                        </tbody>
                    </table>
                </div>
            </div>
            
            <!-- Footer -->
            <div class="footer text-center py-3 text-muted">
                <p class="mb-0">CareSuite Laboratory Management System &copy; <%= new SimpleDateFormat("yyyy").format(new java.util.Date()) %></p>
            </div>
        </div>
    </div>

    <!-- New Request Modal -->
    <div class="modal fade" id="newRequestModal" tabindex="-1">
        <div class="modal-dialog modal-lg">
            <div class="modal-content">
                <div class="modal-header">
                    <h5 class="modal-title"><i class="fas fa-plus-circle me-2"></i> New Lab Request</h5>
                    <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
                </div>
                <form id="newRequestForm" action="CreateLabRequestServlet" method="post">
                    <div class="modal-body">
                        <input type="hidden" name="hospital_id" value="<%= hospitalId %>">
                        <input type="hidden" name="lab_id" value="<%= labId %>">
                        <input type="hidden" name="created_by" value="<%= userId %>">
                        
                        <div class="row">
                            <div class="col-md-6 mb-3">
                                <label class="form-label">Patient Type</label>
                                <select class="form-control" name="patient_type" id="patientType" onchange="togglePatientFields()" required>
                                    <option value="existing">Existing Patient</option>
                                    <option value="walkin">Walk-in Patient</option>
                                </select>
                            </div>
                            
                            <div class="col-md-6 mb-3" id="existingPatientField">
                                <label class="form-label">Select Patient</label>
                                <select class="form-control" name="patient_id" id="patientId">
                                    <option value="">Select a patient...</option>
                                    <%
                                    Connection pcon = null;
                                    PreparedStatement pps = null;
                                    ResultSet prs = null;
                                    
                                    try {
                                        pcon = DBConnection.getConnection();
                                        String sql = "SELECT DISTINCT p.id, p.name " +
                                                   "FROM appointments a " +
                                                   "JOIN patients p ON a.patient_id = p.id " +
                                                   "WHERE a.hospital_id = ? AND a.patient_id IS NOT NULL";
                                        
                                        pps = pcon.prepareStatement(sql);
                                        pps.setInt(1, hospitalId);
                                        prs = pps.executeQuery();
                                        
                                        while (prs.next()) {
                                    %>
                                    <option value="<%= prs.getInt("id") %>">
                                        <%= prs.getInt("id") %> - <%= prs.getString("name") %>
                                    </option>
                                    <%
                                        }
                                    } catch (Exception e) {
                                        e.printStackTrace();
                                    } finally {
                                        try { if (prs != null) prs.close(); } catch (Exception e) {}
                                        try { if (pps != null) pps.close(); } catch (Exception e) {}
                                        try { if (pcon != null) pcon.close(); } catch (Exception e) {}
                                    }
                                    %>
                                </select>
                            </div>
                            
                            <div class="col-md-6 mb-3" id="walkinPatientField" style="display:none;">
                                <label class="form-label">Walk-in Patient Name</label>
                                <input type="text" class="form-control" name="walkin_name" id="walkinName">
                            </div>
                            
                            <div class="col-12 mb-3">
                                <label class="form-label">Select Tests</label>
                                <select class="form-control" name="test_ids[]" id="testIds" multiple required style="height:150px;">
                                    <%
                                    Connection tcon = null;
                                    PreparedStatement tps = null;
                                    ResultSet trs = null;
                                    
                                    try {
                                        tcon = DBConnection.getConnection();
                                        String tsql = "SELECT id, test_name, price " +
                                                    "FROM lab_tests WHERE lab_id=? AND status='active'";
                                        tps = tcon.prepareStatement(tsql);
                                        tps.setInt(1, labId);
                                        trs = tps.executeQuery();
                                        
                                        while (trs.next()) {
                                    %>
                                    <option value="<%= trs.getInt("id") %>">
                                        <%= trs.getString("test_name") %> - ₹<%= trs.getDouble("price") %>
                                    </option>
                                    <%
                                        }
                                    } catch (Exception e) {
                                        e.printStackTrace();
                                    } finally {
                                        try { if (trs != null) trs.close(); } catch (Exception e) {}
                                        try { if (tps != null) tps.close(); } catch (Exception e) {}
                                        try { if (tcon != null) tcon.close(); } catch (Exception e) {}
                                    }
                                    %>
                                </select>
                                <small class="form-text text-muted">Hold Ctrl to select multiple tests</small>
                            </div>
                            
                            <div class="col-md-6 mb-3">
                                <label class="form-label">Priority</label>
                                <select class="form-control" name="priority" id="priority">
                                    <option value="normal">Normal</option>
                                    <option value="urgent">Urgent</option>
                                    <option value="stat">STAT</option>
                                </select>
                            </div>
                            
                            <div class="col-12 mb-3">
                                <label class="form-label">Instructions / Notes</label>
                                <textarea class="form-control" name="instructions" id="instructions" rows="3"></textarea>
                            </div>
                        </div>
                    </div>
                    <div class="modal-footer">
                        <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cancel</button>
                        <button type="submit" class="btn btn-primary">
                            <i class="fas fa-paper-plane me-1"></i> Create Request
                        </button>
                    </div>
                </form>
            </div>
        </div>
    </div>
    
    <!-- Update Status Modal -->
    <div class="modal fade" id="updateStatusModal" tabindex="-1">
        <div class="modal-dialog">
            <div class="modal-content">
                <div class="modal-header">
                    <h5 class="modal-title"><i class="fas fa-edit me-2"></i> Update Request Status</h5>
                    <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
                </div>
                <div class="modal-body">
                    <div class="mb-3">
                        <label class="form-label">Request ID</label>
                        <input type="text" class="form-control" id="statusRequestId" readonly>
                    </div>
                    
                    <div class="mb-3">
                        <label class="form-label">Current Status</label>
                        <input type="text" class="form-control" id="currentStatusDisplay" readonly>
                    </div>
                    
                    <div class="mb-3">
                        <label class="form-label">Update Status To</label>
                        <div id="statusOptions">
                            <div class="status-option status-requested mb-2 p-3 rounded" onclick="selectStatus('requested')">
                                <div class="d-flex align-items-center">
                                    <div class="status-icon me-3">
                                        <i class="fas fa-clock"></i>
                                    </div>
                                    <div>
                                        <div class="fw-bold">Requested</div>
                                        <small class="text-muted">Test has been requested</small>
                                    </div>
                                </div>
                            </div>
                            
                            <div class="status-option status-sample_collected mb-2 p-3 rounded" onclick="selectStatus('sample_collected')">
                                <div class="d-flex align-items-center">
                                    <div class="status-icon me-3">
                                        <i class="fas fa-vial"></i>
                                    </div>
                                    <div>
                                        <div class="fw-bold">Sample Collected</div>
                                        <small class="text-muted">Sample has been collected</small>
                                    </div>
                                </div>
                            </div>
                            
                            <div class="status-option status-processing mb-2 p-3 rounded" onclick="selectStatus('processing')">
                                <div class="d-flex align-items-center">
                                    <div class="status-icon me-3">
                                        <i class="fas fa-cogs"></i>
                                    </div>
                                    <div>
                                        <div class="fw-bold">Processing</div>
                                        <small class="text-muted">Test is being processed</small>
                                    </div>
                                </div>
                            </div>
                            
                            <div class="status-option status-completed mb-2 p-3 rounded" onclick="selectStatus('completed')">
                                <div class="d-flex align-items-center">
                                    <div class="status-icon me-3">
                                        <i class="fas fa-check-circle"></i>
                                    </div>
                                    <div>
                                        <div class="fw-bold">Completed</div>
                                        <small class="text-muted">Test is completed</small>
                                    </div>
                                </div>
                            </div>
                        </div>
                        <input type="hidden" id="selectedStatus" value="">
                    </div>
                    
                    <div class="mb-3">
                        <label class="form-label">Remarks</label>
                        <textarea class="form-control" id="statusRemarks" rows="3" 
                                  placeholder="Enter status update remarks..."></textarea>
                    </div>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cancel</button>
                    <button type="button" class="btn btn-primary" onclick="submitStatusUpdate()">
                        <i class="fas fa-save me-1"></i> Update Status
                    </button>
                </div>
            </div>
        </div>
    </div>
    
    <!-- Upload Report Modal -->
    <div class="modal fade" id="uploadReportModal" tabindex="-1">
        <div class="modal-dialog">
            <div class="modal-content">
                <div class="modal-header">
                    <h5 class="modal-title"><i class="fas fa-upload me-2"></i> Upload Lab Report</h5>
                    <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
                </div>
                <form id="uploadReportForm" enctype="multipart/form-data">
                    <input type="hidden" id="uploadLabRequestId" name="lab_request_id">
                    
                    <div class="modal-body">
                        <div class="mb-3">
                            <label class="form-label">Request ID</label>
                            <input type="text" class="form-control" id="displayRequestId" readonly>
                        </div>
                        
                        <div class="mb-3">
                            <label class="form-label">Report Name</label>
                            <input type="text" class="form-control" name="report_name" 
                                   placeholder="Enter report name (e.g., Blood Test Report)" required>
                        </div>
                        
                        <div class="mb-3">
                            <label class="form-label">Upload Report File</label>
                            <input type="file" class="form-control" name="report_file" 
                                   accept="image/*,application/pdf" required>
                            <small class="form-text text-muted">
                                Supported formats: JPG, PNG, PDF (Max 10MB)
                            </small>
                        </div>
                        
                        <div class="alert alert-info">
                            <i class="fas fa-info-circle me-2"></i>
                            Uploading a report will automatically mark the request as "Completed".
                        </div>
                    </div>
                    <div class="modal-footer">
                        <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cancel</button>
                        <button type="button" class="btn btn-primary" onclick="submitReport()">
                            <i class="fas fa-upload me-1"></i> Upload & Complete
                        </button>
                    </div>
                </form>
            </div>
        </div>
    </div>

    <!-- Request Details Modal -->
    <div class="modal fade" id="requestDetailsModal" tabindex="-1">
        <div class="modal-dialog modal-lg">
            <div class="modal-content">
                <div class="modal-header">
                    <h5 class="modal-title"><i class="fas fa-file-alt me-2"></i> Lab Request Details</h5>
                    <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
                </div>
                <div class="modal-body" id="requestDetailsBody">
                    <div class="text-center py-4">
                        <div class="spinner-border text-primary" role="status">
                            <span class="visually-hidden">Loading...</span>
                        </div>
                        <p class="mt-2">Loading request details...</p>
                    </div>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Close</button>
                </div>
            </div>
        </div>
    </div>

    <!-- Bootstrap JS -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/js/bootstrap.bundle.min.js"></script>
    <script>
    // Global variables
    let currentRequestId = '';
    let currentRequestStringId = '';
    let currentRequestStatus = '';
    let currentStatusModal = null;
    let uploadModal = null;
    let requestDetailsModal = null;
    
    // DOM Content Loaded
    document.addEventListener('DOMContentLoaded', function() {
        // Initialize modals
        currentStatusModal = new bootstrap.Modal(document.getElementById('updateStatusModal'));
        uploadModal = new bootstrap.Modal(document.getElementById('uploadReportModal'));
        requestDetailsModal = new bootstrap.Modal(document.getElementById('requestDetailsModal'));
        new bootstrap.Modal(document.getElementById('newRequestModal'));
        
        // Add animations
        const statCards = document.querySelectorAll('.stat-card');
        statCards.forEach((card, index) => {
            card.style.animationDelay = index * 0.1 + 's';
        });
        
        // Auto-refresh every 3 minutes for real-time updates
        setTimeout(function() {
            refreshDashboard();
        }, 180000);
    });

    // Toggle patient fields based on type
    function togglePatientFields() {
        const patientType = document.getElementById('patientType').value;
        const existingField = document.getElementById('existingPatientField');
        const walkinField = document.getElementById('walkinPatientField');
        
        if (patientType === 'existing') {
            existingField.style.display = 'block';
            walkinField.style.display = 'none';
        } else {
            existingField.style.display = 'none';
            walkinField.style.display = 'block';
        }
    }

    // Show new request modal
    function showNewRequestModal() {
        const modal = new bootstrap.Modal(document.getElementById('newRequestModal'));
        modal.show();
    }

    // Update request status modal
    function updateRequestStatus(requestId, requestStringId, currentStatus) {
        currentRequestId = requestId;
        currentRequestStringId = requestStringId;
        currentRequestStatus = currentStatus;
        
        // Set display values
        document.getElementById('statusRequestId').value = 'Request #' + requestStringId;
        document.getElementById('currentStatusDisplay').value = formatStatusText(currentStatus);
        
        // Reset and select current status
        resetStatusForm();
        selectStatus(currentStatus);
        
        currentStatusModal.show();
    }

    // Format status text for display
    function formatStatusText(status) {
        switch(status.toLowerCase()) {
            case 'requested': return 'Requested';
            case 'sample_collected': return 'Sample Collected';
            case 'processing': return 'Processing';
            case 'completed': return 'Completed';
            default: return status;
        }
    }

    // Select status option
    function selectStatus(status) {
        // Remove selected class from all options
        document.querySelectorAll('.status-option').forEach(function(option) {
            option.classList.remove('selected');
        });
        
        // Add selected class to clicked option
        var selectedOption = document.querySelector('.status-option.status-' + status);
        if (selectedOption) {
            selectedOption.classList.add('selected');
        }
        
        // Set hidden input value
        document.getElementById('selectedStatus').value = status;
    }

    // Reset status form
    function resetStatusForm() {
        document.querySelectorAll('.status-option').forEach(function(option) {
            option.classList.remove('selected');
        });
        document.getElementById('selectedStatus').value = '';
        document.getElementById('statusRemarks').value = '';
    }

    // Submit status update
    async function submitStatusUpdate() {
        const newStatus = document.getElementById('selectedStatus').value;
        const remarks = document.getElementById('statusRemarks').value;
        
        if (!newStatus) {
            alert('Please select a status');
            return;
        }
        
        // Validate status
        const validStatuses = ['requested', 'sample_collected', 'processing', 'completed'];
        if (!validStatuses.includes(newStatus)) {
            alert('Invalid status selected');
            return;
        }
        
        try {
            const response = await fetch('UpdateLabRequestStatusServlet', {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/json',
                },
                body: JSON.stringify({
                    request_id: currentRequestStringId,
                    new_status: newStatus,
                    remarks: remarks,
                    updated_by: <%= userId %>
                })
            });

            if (!response.ok) {
                throw new Error('Server error: ' + response.status);
            }

            const data = await response.json();

            if (data.success) {
                alert('Status updated successfully!');
                currentStatusModal.hide();
                refreshDashboard();
            } else {
                alert(data.message || 'Failed to update status');
            }

        } catch (error) {
            console.error('Error updating status:', error);
            alert('Error updating status: ' + error.message);
        }
    }

    // Open upload report modal
    function openUploadReportModal(requestId, requestStringId) {
        currentRequestId = requestId;
        document.getElementById('uploadLabRequestId').value = requestId;
        document.getElementById('displayRequestId').value = 'Request #' + requestStringId;
        uploadModal.show();
    }

    // Submit report upload
    async function submitReport() {
        const form = document.getElementById('uploadReportForm');
        const formData = new FormData(form);
        
        // Validate file
        const fileInput = form.querySelector('input[name="report_file"]');
        if (!fileInput.files[0]) {
            alert('Please select a report file to upload');
            return;
        }
        
        // Check file size (10MB limit)
        const maxSize = 10 * 1024 * 1024; // 10MB
        if (fileInput.files[0].size > maxSize) {
            alert('File size exceeds 10MB limit. Please choose a smaller file.');
            return;
        }
        
        try {
            const response = await fetch('UploadLabReportServlet', {
                method: 'POST',
                body: formData
            });

            const data = await response.json();

            if (data.success) {
                alert('Report uploaded successfully! Request marked as completed.');
                uploadModal.hide();
                refreshDashboard();
            } else {
                alert(data.message || 'Upload failed');
            }

        } catch (e) {
            console.error(e);
            alert('Error uploading report: ' + e.message);
        }
    }

    // View request details in modal instead of redirect
    async function viewRequestDetails(requestId, requestStringId) {
        // Show modal with loading spinner
        requestDetailsModal.show();
        
        try {
            // Fetch request details from server
            const response = await fetch('GetLabRequestDetailsServlet?id=' + requestId + '&hospital_id=<%= hospitalId %>');
            
            if (!response.ok) {
                throw new Error('Failed to fetch request details');
            }
            
            const data = await response.json();
            
            if (data.success) {
                renderRequestDetails(data.details);
            } else {
                throw new Error(data.message || 'Failed to load request details');
            }
        } catch (error) {
            console.error('Error fetching request details:', error);
            document.getElementById('requestDetailsBody').innerHTML = 
                '<div class="alert alert-danger text-center">' +
                '<i class="fas fa-exclamation-circle me-2"></i>' +
                'Failed to load request details. Please try again.' +
                '</div>';
        }
    }
    
    // Render request details in modal
    function renderRequestDetails(details) {
        var statusClass = getStatusClass(details.status);
        var priorityClass = getPriorityClass(details.priority);
        var priorityLabel = getPriorityLabel(details.priority);
        var statusLabel = formatStatusText(details.status);
        
        // Format tests list HTML
        var testsHtml = '';
        if (details.tests && details.tests.length > 0) {
            testsHtml = details.tests.map(function(test) {
                return '<div class="test-item d-flex justify-content-between align-items-center">' +
                    '<div>' +
                    '<i class="fas fa-vial text-primary me-2"></i>' +
                    '<strong>' + escapeHtml(test.test_name) + '</strong>' +
                    '</div>' +
                    '<div class="text-muted">₹' + test.price + '</div>' +
                    '</div>';
            }).join('');
        } else {
            testsHtml = '<p class="text-muted">No tests listed</p>';
        }
        
        // Format timeline HTML
        var timelineHtml = '';
        if (details.timeline && details.timeline.length > 0) {
            timelineHtml = details.timeline.map(function(item) {
                var remarksHtml = '';
                if (item.remarks && item.remarks !== '') {
                    remarksHtml = '<div class="small mt-1">' + escapeHtml(item.remarks) + '</div>';
                }
                return '<div class="timeline-item">' +
                    '<div class="timeline-icon" style="background: ' + getStatusColor(item.status) + '20; color: ' + getStatusColor(item.status) + '">' +
                    '<i class="fas ' + getStatusIcon(item.status) + '"></i>' +
                    '</div>' +
                    '<div class="timeline-content">' +
                    '<div class="fw-bold">' + formatStatusText(item.status) + '</div>' +
                    '<div class="small text-muted">' + (item.date || '') + ' ' + (item.time || '') + '</div>' +
                    remarksHtml +
                    '</div>' +
                    '</div>';
            }).join('');
        } else {
            timelineHtml = '<p class="text-muted">No status history available</p>';
        }
        
        var patientPhoneHtml = '';
        if (details.patient_phone && details.patient_phone !== '') {
            patientPhoneHtml = '<div class="small text-muted mt-1"><i class="fas fa-phone-alt"></i> ' + escapeHtml(details.patient_phone) + '</div>';
        }
        
        var html = 
            '<div class="row">' +
            '<div class="col-md-6">' +
            '<div class="request-detail-card">' +
            '<div class="request-detail-label"><i class="fas fa-tag me-1"></i> REQUEST ID</div>' +
            '<div class="request-detail-value">#' + escapeHtml(details.request_id) + '</div>' +
            '</div>' +
            '</div>' +
            '<div class="col-md-6">' +
            '<div class="request-detail-card">' +
            '<div class="request-detail-label"><i class="fas fa-calendar-alt me-1"></i> REQUEST DATE</div>' +
            '<div class="request-detail-value">' + escapeHtml(details.requested_date) + '</div>' +
            '</div>' +
            '</div>' +
            '</div>' +
            
            '<div class="row">' +
            '<div class="col-md-6">' +
            '<div class="request-detail-card">' +
            '<div class="request-detail-label"><i class="fas fa-user me-1"></i> PATIENT</div>' +
            '<div class="request-detail-value">' + escapeHtml(details.patient_name || 'Walk-in Patient') + '</div>' +
            patientPhoneHtml +
            '</div>' +
            '</div>' +
            '<div class="col-md-6">' +
            '<div class="request-detail-card">' +
            '<div class="request-detail-label"><i class="fas fa-flask me-1"></i> LABORATORY</div>' +
            '<div class="request-detail-value">' + escapeHtml(details.lab_name) + '</div>' +
            '</div>' +
            '</div>' +
            '</div>' +
            
            '<div class="row">' +
            '<div class="col-md-4">' +
            '<div class="request-detail-card">' +
            '<div class="request-detail-label"><i class="fas fa-chart-line me-1"></i> STATUS</div>' +
            '<div class="request-detail-value">' +
            '<span class="status-badge ' + statusClass + '">' + statusLabel + '</span>' +
            '</div>' +
            '</div>' +
            '</div>' +
            '<div class="col-md-4">' +
            '<div class="request-detail-card">' +
            '<div class="request-detail-label"><i class="fas fa-exclamation-triangle me-1"></i> PRIORITY</div>' +
            '<div class="request-detail-value">' +
            '<span class="priority-badge ' + priorityClass + '">' + priorityLabel + '</span>' +
            '</div>' +
            '</div>' +
            '</div>' +
            '<div class="col-md-4">' +
            '<div class="request-detail-card">' +
            '<div class="request-detail-label"><i class="fas fa-user-md me-1"></i> REQUESTED BY</div>' +
            '<div class="request-detail-value">' + escapeHtml(details.requested_by || 'N/A') + '</div>' +
            '</div>' +
            '</div>' +
            '</div>';
        
        if (details.instructions && details.instructions !== '') {
            html += 
                '<div class="request-detail-card">' +
                '<div class="request-detail-label"><i class="fas fa-comment me-1"></i> INSTRUCTIONS / NOTES</div>' +
                '<div class="request-detail-value">' + escapeHtml(details.instructions) + '</div>' +
                '</div>';
        }
        
        var totalAmountHtml = '';
        if (details.total_amount) {
            totalAmountHtml = '<div class="mt-2 text-end fw-bold">Total: ₹' + details.total_amount + '</div>';
        }
        
        html += 
            '<div class="request-detail-card">' +
            '<div class="request-detail-label"><i class="fas fa-vial me-1"></i> TESTS (' + (details.tests ? details.tests.length : 0) + ')</div>' +
            '<div class="request-detail-value">' +
            testsHtml +
            totalAmountHtml +
            '</div>' +
            '</div>' +
            
            '<div class="request-detail-card">' +
            '<div class="request-detail-label"><i class="fas fa-history me-1"></i> STATUS TIMELINE</div>' +
            '<div class="request-detail-value">' +
            '<div class="timeline-container">' +
            timelineHtml +
            '</div>' +
            '</div>' +
            '</div>';
        
        document.getElementById('requestDetailsBody').innerHTML = html;
    }
    
    // Helper functions for rendering
    function getStatusClass(status) {
        switch(status.toLowerCase()) {
            case 'requested': return 'status-requested';
            case 'sample_collected': return 'status-sample_collected';
            case 'processing': return 'status-processing';
            case 'completed': return 'status-completed';
            default: return 'status-requested';
        }
    }
    
    function getPriorityClass(priority) {
        if (!priority) return 'priority-normal';
        switch(priority.toLowerCase()) {
            case 'urgent': return 'priority-urgent';
            case 'stat': return 'priority-stat';
            default: return 'priority-normal';
        }
    }
    
    function getPriorityLabel(priority) {
        if (!priority) return 'Normal';
        switch(priority.toLowerCase()) {
            case 'urgent': return 'Urgent';
            case 'stat': return 'STAT';
            default: return 'Normal';
        }
    }
    
    function getStatusColor(status) {
        switch(status.toLowerCase()) {
            case 'requested': return '#F59E0B';
            case 'sample_collected': return '#3B82F6';
            case 'processing': return '#8B5CF6';
            case 'completed': return '#10B981';
            default: return '#6C757D';
        }
    }
    
    function getStatusIcon(status) {
        switch(status.toLowerCase()) {
            case 'requested': return 'fa-clock';
            case 'sample_collected': return 'fa-vial';
            case 'processing': return 'fa-cogs';
            case 'completed': return 'fa-check-circle';
            default: return 'fa-circle';
        }
    }
    
    function escapeHtml(str) {
        if (!str) return '';
        return str
            .replace(/&/g, '&amp;')
            .replace(/</g, '&lt;')
            .replace(/>/g, '&gt;')
            .replace(/"/g, '&quot;')
            .replace(/'/g, '&#39;');
    }

    // Refresh dashboard
    function refreshDashboard() {
        window.location.reload();
    }

    // Add CSS animations
    var style = document.createElement('style');
    style.textContent = 
        '@keyframes fadeInUp {' +
        'from { opacity: 0; transform: translateY(20px); }' +
        'to { opacity: 1; transform: translateY(0); }' +
        '}' +
        
        '.stat-card {' +
        'animation: fadeInUp 0.6s ease-out;' +
        'animation-fill-mode: both;' +
        '}' +
        
        '@keyframes slideInRight {' +
        'from { opacity: 0; transform: translateX(-20px); }' +
        'to { opacity: 1; transform: translateX(0); }' +
        '}' +
        
        '.request-table tbody tr {' +
        'animation: slideInRight 0.4s ease-out;' +
        'animation-fill-mode: both;' +
        '}' +
        
        '.request-table tbody tr:nth-child(1) { animation-delay: 0.1s; }' +
        '.request-table tbody tr:nth-child(2) { animation-delay: 0.2s; }' +
        '.request-table tbody tr:nth-child(3) { animation-delay: 0.3s; }' +
        '.request-table tbody tr:nth-child(4) { animation-delay: 0.4s; }' +
        '.request-table tbody tr:nth-child(5) { animation-delay: 0.5s; }' +
        '.request-table tbody tr:nth-child(6) { animation-delay: 0.6s; }' +
        '.request-table tbody tr:nth-child(7) { animation-delay: 0.7s; }' +
        '.request-table tbody tr:nth-child(8) { animation-delay: 0.8s; }' +
        
        '.status-option {' +
        'cursor: pointer;' +
        'transition: all 0.3s ease;' +
        '}' +
        
        '.status-option:hover {' +
        'transform: translateX(5px);' +
        'box-shadow: 0 4px 12px rgba(0, 0, 0, 0.1);' +
        '}' +
        
        '.status-option.selected {' +
        'transform: translateX(5px);' +
        'box-shadow: 0 4px 12px rgba(0, 0, 0, 0.1);' +
        'border-left: 4px solid;' +
        '}' +
        
        '.status-requested.selected { border-left-color: #F59E0B; }' +
        '.status-sample_collected.selected { border-left-color: #3B82F6; }' +
        '.status-processing.selected { border-left-color: #8B5CF6; }' +
        '.status-completed.selected { border-left-color: #10B981; }' +
        
        '.timeline-container {' +
        'max-height: 300px;' +
        'overflow-y: auto;' +
        'padding-left: 15px;' +
        '}';
    document.head.appendChild(style);
</script>
</body>
</html>