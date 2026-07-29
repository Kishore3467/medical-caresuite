<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, java.util.*, java.text.DecimalFormat" %>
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
        sess.setAttribute("designation", rs.getString("designation"));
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
    <title>CareSuite - Test Catalog</title>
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
        }

        .stat-card:hover {
            transform: translateY(-8px);
            box-shadow: var(--shadow-lg);
        }

        .stat-card.tests { border-top-color: var(--primary-color); }
        .stat-card.active { border-top-color: var(--secondary-color); }
        .stat-card.revenue { border-top-color: var(--success); }
        .stat-card.avg-price { border-top-color: var(--warning); }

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
        .stat-card.active .stat-icon { background: #D1FAE5; color: var(--secondary-color); }
        .stat-card.revenue .stat-icon { background: #EDE9FE; color: var(--success); }
        .stat-card.avg-price .stat-icon { background: #FEF3C7; color: var(--warning); }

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

        /* Search and Filter Card */
        .search-card {
            background: white;
            border-radius: var(--card-radius);
            box-shadow: var(--shadow-lg);
            padding: 2rem;
            margin-bottom: 2rem;
            border: 1px solid var(--border);
        }

        .search-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
            gap: 1.5rem;
            align-items: end;
        }

        .form-group {
            display: flex;
            flex-direction: column;
            gap: 0.5rem;
        }

        .form-label {
            font-size: 0.875rem;
            font-weight: 600;
            color: var(--text-dark);
            display: flex;
            align-items: center;
            gap: 5px;
        }

        .form-control {
            width: 100%;
            padding: 0.75rem 1rem;
            border: 1px solid var(--border);
            border-radius: 8px;
            font-size: 0.875rem;
            transition: var(--transition);
            background: white;
        }

        .form-control:focus {
            outline: none;
            border-color: var(--primary-color);
            box-shadow: 0 0 0 3px rgba(16, 185, 129, 0.1);
        }

        /* Test Cards Grid */
        .tests-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(320px, 1fr));
            gap: 1.5rem;
            margin-bottom: 2rem;
        }

        .test-card {
            background: white;
            border-radius: var(--card-radius);
            padding: 1.5rem;
            box-shadow: var(--shadow);
            border: 1px solid var(--border);
            transition: var(--transition);
            border-top: 4px solid var(--primary-color);
        }

        .test-card:hover {
            transform: translateY(-5px);
            box-shadow: var(--shadow-lg);
        }

        .test-card-header {
            display: flex;
            justify-content: space-between;
            align-items: flex-start;
            margin-bottom: 1rem;
            border-bottom: 1px solid var(--border);
            padding-bottom: 1rem;
        }

        .test-name {
            font-size: 1.25rem;
            font-weight: 700;
            color: var(--text-dark);
        }

        .test-price {
            background: linear-gradient(135deg, var(--primary-color) 0%, var(--primary-dark) 100%);
            color: white;
            padding: 0.5rem 1rem;
            border-radius: 20px;
            font-weight: 700;
            font-size: 0.875rem;
            min-width: 80px;
            text-align: center;
        }

        .test-details {
            margin-bottom: 1rem;
        }

        .test-detail-item {
            display: flex;
            justify-content: space-between;
            margin-bottom: 0.75rem;
            font-size: 0.875rem;
            padding: 0.5rem 0;
            border-bottom: 1px solid #f8fafc;
        }

        .test-detail-item:last-child {
            border-bottom: none;
        }

        .test-detail-label {
            color: var(--text-muted);
            font-weight: 500;
            min-width: 120px;
        }

        .test-detail-value {
            color: var(--text-dark);
            font-weight: 600;
            text-align: right;
            flex: 1;
        }

        .test-meta {
            background: var(--primary-light);
            padding: 1rem;
            border-radius: 8px;
            margin-top: 1rem;
            display: flex;
            gap: 1rem;
            flex-wrap: wrap;
        }

        .meta-item {
            display: flex;
            flex-direction: column;
            gap: 0.25rem;
        }

        .meta-label {
            font-size: 0.75rem;
            color: var(--text-muted);
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }

        .meta-value {
            font-size: 0.875rem;
            font-weight: 600;
            color: var(--primary-dark);
        }

        .test-actions {
            display: flex;
            gap: 0.5rem;
            margin-top: 1rem;
        }

        /* Buttons */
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

        .btn-primary {
            background: linear-gradient(135deg, var(--primary-color), var(--primary-dark));
            color: white;
            border: none;
        }

        .btn-primary:hover {
            background: linear-gradient(135deg, var(--primary-dark), #047857);
            color: white;
        }

        .btn-success {
            background: linear-gradient(135deg, var(--success), #2563eb);
            color: white;
        }

        .btn-success:hover {
            background: linear-gradient(135deg, #2563eb, #1e40af);
            color: white;
        }

        .btn-info {
            background: var(--primary-light);
            color: var(--primary-color);
            border: 1px solid var(--primary-light);
        }

        .btn-info:hover {
            background: var(--primary-color);
            color: white;
        }

        .btn-warning {
            background: #FEF3C7;
            color: #92400E;
            border: 1px solid #FEF3C7;
        }

        .btn-warning:hover {
            background: #F59E0B;
            color: white;
        }

        .btn-danger {
            background: #FEE2E2;
            color: #991B1B;
            border: 1px solid #FEE2E2;
        }

        .btn-danger:hover {
            background: #EF4444;
            color: white;
        }

        .btn-sm {
            padding: 0.5rem 1rem;
            font-size: 0.875rem;
            border-radius: 8px;
        }

        .btn-block {
            width: 100%;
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

        /* Empty State */
        .empty-state {
            text-align: center;
            padding: 3rem 2rem;
            background: white;
            border-radius: var(--card-radius);
            box-shadow: var(--shadow);
            border: 1px solid var(--border);
            grid-column: 1 / -1;
        }

        .empty-state i {
            font-size: 3rem;
            color: var(--border);
            margin-bottom: 1rem;
        }

        .empty-state h3 {
            font-size: 1.25rem;
            color: var(--text-muted);
            margin-bottom: 0.5rem;
            font-weight: 600;
        }

        .empty-state p {
            color: var(--text-muted);
            font-size: 0.875rem;
            margin-bottom: 1.5rem;
        }

        /* Footer */
        .footer {
            text-align: center;
            padding: 1.5rem;
            color: var(--text-muted);
            font-size: 0.875rem;
            border-top: 1px solid var(--border);
            margin-top: 2rem;
        }

        /* Modal */
        .modal {
            display: none;
            position: fixed;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            background-color: rgba(0, 0, 0, 0.5);
            z-index: 2000;
            align-items: center;
            justify-content: center;
            padding: 1rem;
        }

        .modal-content {
            background: white;
            border-radius: var(--card-radius);
            width: 90%;
            max-width: 600px;
            max-height: 90vh;
            overflow-y: auto;
            box-shadow: 0 10px 40px rgba(0, 0, 0, 0.2);
        }

        .modal-header {
            padding: 1.5rem;
            border-bottom: 1px solid var(--border);
            display: flex;
            justify-content: space-between;
            align-items: center;
        }

        .modal-header h3 {
            font-size: 1.25rem;
            font-weight: 600;
            color: var(--text-dark);
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .modal-close {
            background: none;
            border: none;
            font-size: 1.5rem;
            cursor: pointer;
            color: var(--text-muted);
            transition: color 0.3s;
        }

        .modal-close:hover {
            color: var(--danger);
        }

        .modal-body {
            padding: 1.5rem;
        }

        .modal-footer {
            padding: 1.5rem;
            border-top: 1px solid var(--border);
            display: flex;
            justify-content: flex-end;
            gap: 0.75rem;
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
            
            .tests-grid {
                grid-template-columns: 1fr;
            }
            
            .search-grid {
                grid-template-columns: 1fr;
            }
        }

        @media (max-width: 576px) {
            .top-header {
                flex-direction: column;
                align-items: stretch;
                gap: 1rem;
            }
            
            .header-actions {
                width: 100%;
                justify-content: space-between;
            }
            
            .test-actions {
                flex-direction: column;
            }
            
            .test-actions .btn {
                width: 100%;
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

        /* Animations */
        @keyframes fadeInUp {
            from { opacity: 0; transform: translateY(20px); }
            to { opacity: 1; transform: translateY(0); }
        }
        
        .stat-card {
            animation: fadeInUp 0.6s ease-out;
            animation-fill-mode: both;
        }
        
        .test-card {
            animation: fadeInUp 0.6s ease-out;
            animation-fill-mode: both;
        }
        
        .test-card:nth-child(1) { animation-delay: 0.1s; }
        .test-card:nth-child(2) { animation-delay: 0.2s; }
        .test-card:nth-child(3) { animation-delay: 0.3s; }
        .test-card:nth-child(4) { animation-delay: 0.4s; }
        .test-card:nth-child(5) { animation-delay: 0.5s; }
        .test-card:nth-child(6) { animation-delay: 0.6s; }
    </style>
</head>
<body>
    <div class="dashboard-container">
        <!-- Sidebar -->
        <div class="sidebar">
            <div class="sidebar-header">
                <div class="brand">
                    <div class="brand-icon">
                        <i class="fas fa-flask"></i>
                    </div>
                    <span class="brand-text">CareSuite Lab</span>
                </div>
            </div>
            
            <div class="staff-profile">
                <div class="staff-avatar">
                    <i class="fas fa-user-md"></i>
                </div>
                <h6 class="mb-2 fw-bold"><%= staffName %></h6>
                <p class="small mb-0 opacity-90"><i class="fas fa-user-tag me-1"></i> Lab Technician</p>
                <p class="small mt-2 mb-0 opacity-75">
                    <i class="fas fa-flask me-1"></i> <%= labName != null ? labName : "Laboratory" %>
                </p>
            </div>
            
            <ul class="nav-menu">
                <li class="nav-item">
                    <a href="lab_dashboard.jsp" class="nav-link ">
                        <i class="fas fa-tachometer-alt nav-icon"></i>
                        <span class="nav-text">Dashboard</span>
                    </a>
                </li>
                <li class="nav-item">
                    <a href="lab_testlist.jsp" class="nav-link active">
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
                    <h1><i class="fas fa-vial me-2 text-primary"></i>Test Catalog</h1>
                    <p><i class="fas fa-hospital me-1"></i> Manage laboratory tests and pricing | <%= labName %></p>
                </div>
                
                <div class="header-actions">
                    <div class="current-time" id="currentTime"></div>
                    <button class="btn btn-primary" onclick="refreshCatalog()">
                        <i class="fas fa-sync-alt"></i> Refresh
                    </button>
                    <button class="btn btn-success" onclick="showAddTestModal()">
                        <i class="fas fa-plus"></i> New Test
                    </button>
                </div>
            </div>

            <!-- Statistics Grid -->
            <div class="stats-grid">
                <%
                Connection conn2 = null;
                PreparedStatement pstmt2 = null;
                ResultSet rs2 = null;
                
                DecimalFormat df = new DecimalFormat("#,##0.00");
                
                int totalTests = 0;
                int activeTests = 0;
                double totalRevenue = 0;
                String avgPrice = "0";
                
                try {
                    Class.forName("com.mysql.cj.jdbc.Driver");
                    conn2 = DBConnection.getConnection();
                    
                    // Get total tests count
                    String countQuery = "SELECT COUNT(*) as total FROM lab_tests WHERE hospital_id = ? AND lab_id = ?";
                    pstmt2 = conn2.prepareStatement(countQuery);
                    pstmt2.setInt(1, hospitalId);
                    pstmt2.setInt(2, labId);
                    rs2 = pstmt2.executeQuery();
                    if (rs2.next()) {
                        totalTests = rs2.getInt("total");
                    }
                    rs2.close();
                    pstmt2.close();
                    
                    // Get active tests count
                    String activeQuery = "SELECT COUNT(*) as active FROM lab_tests WHERE hospital_id = ? AND lab_id = ? AND status = 'active'";
                    pstmt2 = conn2.prepareStatement(activeQuery);
                    pstmt2.setInt(1, hospitalId);
                    pstmt2.setInt(2, labId);
                    rs2 = pstmt2.executeQuery();
                    if (rs2.next()) {
                        activeTests = rs2.getInt("active");
                    }
                    rs2.close();
                    pstmt2.close();
                    
                    // Get revenue projection and average price
                    String revenueQuery = "SELECT SUM(price) as total_revenue, AVG(price) as avg_price " +
                                         "FROM lab_tests WHERE hospital_id = ? AND lab_id = ? AND status = 'active'";
                    pstmt2 = conn2.prepareStatement(revenueQuery);
                    pstmt2.setInt(1, hospitalId);
                    pstmt2.setInt(2, labId);
                    rs2 = pstmt2.executeQuery();
                    if (rs2.next()) {
                        totalRevenue = rs2.getDouble("total_revenue");
                        avgPrice = df.format(rs2.getDouble("avg_price"));
                    }
                    
                } catch (Exception e) {
                    e.printStackTrace();
                } finally {
                    try { if (rs2 != null) rs2.close(); } catch (Exception e) {}
                    try { if (pstmt2 != null) pstmt2.close(); } catch (Exception e) {}
                    try { if (conn2 != null) conn2.close(); } catch (Exception e) {}
                }
                %>
                
                <div class="stat-card tests">
                    <div class="stat-icon">
                        <i class="fas fa-vial"></i>
                    </div>
                    <div class="stat-number"><%= totalTests %></div>
                    <div class="stat-label">Total Tests</div>
                    <small class="text-muted">Available in catalog</small>
                </div>
                
                <div class="stat-card active">
                    <div class="stat-icon">
                        <i class="fas fa-check-circle"></i>
                    </div>
                    <div class="stat-number"><%= activeTests %></div>
                    <div class="stat-label">Active Tests</div>
                    <small class="text-muted">Currently available</small>
                </div>
                
                <div class="stat-card revenue">
                    <div class="stat-icon">
                        <i class="fas fa-rupee-sign"></i>
                    </div>
                    <div class="stat-number">₹<%= df.format(totalRevenue) %></div>
                    <div class="stat-label">Total Revenue</div>
                    <small class="text-muted">Projected value</small>
                </div>
                
                <div class="stat-card avg-price">
                    <div class="stat-icon">
                        <i class="fas fa-tag"></i>
                    </div>
                    <div class="stat-number">₹<%= avgPrice %></div>
                    <div class="stat-label">Average Price</div>
                    <small class="text-muted">Per test</small>
                </div>
            </div>

            <!-- Search and Filter -->
            <div class="search-card">
                <div class="search-grid">
                    <div class="form-group">
                        <label class="form-label"><i class="fas fa-search"></i> Search Test</label>
                        <input type="text" id="searchTest" class="form-control" 
                               placeholder="Search by test name, category, or description..." 
                               onkeyup="searchTests()">
                    </div>
                    
                    <div class="form-group">
                        <label class="form-label"><i class="fas fa-filter"></i> Filter by Category</label>
                        <select id="filterCategory" class="form-control" onchange="filterByCategory()">
                            <option value="all">All Categories</option>
                            <option value="blood">Blood Tests</option>
                            <option value="urine">Urine Tests</option>
                            <option value="imaging">Imaging</option>
                            <option value="hormone">Hormone Tests</option>
                            <option value="biochemistry">Biochemistry</option>
                        </select>
                    </div>
                    
                    <div class="form-group">
                        <label class="form-label"><i class="fas fa-sort"></i> Sort By</label>
                        <select id="sortBy" class="form-control" onchange="sortTests()">
                            <option value="name">Name (A-Z)</option>
                            <option value="name_desc">Name (Z-A)</option>
                            <option value="price_low">Price (Low to High)</option>
                            <option value="price_high">Price (High to Low)</option>
                        </select>
                    </div>
                    
                    <div class="form-group">
                        <label class="form-label">&nbsp;</label>
                        <button class="btn btn-success btn-block" onclick="showAddTestModal()">
                            <i class="fas fa-plus"></i> Add New Test
                        </button>
                    </div>
                </div>
            </div>

            <!-- Tests Grid -->
            <div id="testsContainer" class="tests-grid">
                <%
                Connection conn3 = null;
                PreparedStatement pstmt3 = null;
                ResultSet rs3 = null;
                
                try {
                    Class.forName("com.mysql.cj.jdbc.Driver");
                    conn3 = DBConnection.getConnection();
                    
                    // Fetch lab tests based on your schema
                    String testsQuery = "SELECT * FROM lab_tests " +
                                       "WHERE hospital_id = ? AND lab_id = ? " +
                                       "ORDER BY test_name ASC";
                    
                    pstmt3 = conn3.prepareStatement(testsQuery);
                    pstmt3.setInt(1, hospitalId);
                    pstmt3.setInt(2, labId);
                    rs3 = pstmt3.executeQuery();
                    
                    boolean hasTests = false;
                    
                    while (rs3.next()) {
                        hasTests = true;
                        int testId = rs3.getInt("id");
                        String testName = rs3.getString("test_name");
                        double price = rs3.getDouble("price");
                        String normalRange = rs3.getString("normal_range");
                        String unit = rs3.getString("unit");
                        String category = rs3.getString("category");
                        String description = rs3.getString("description");
                        String sampleType = rs3.getString("sample_type");
                        String turnaroundTime = rs3.getString("turnaround_time");
                        String status = rs3.getString("status");
                        
                        // Default values if null
                        if (category == null) category = "General";
                        if (unit == null) unit = "N/A";
                        if (normalRange == null) normalRange = "Not specified";
                        if (description == null) description = "No description available";
                        if (sampleType == null) sampleType = "Not specified";
                        if (turnaroundTime == null) turnaroundTime = "24";
                        
                        // Format price
                        String formattedPrice = df.format(price);
                %>
                <div class="test-card" data-category="<%= category.toLowerCase() %>" 
                     data-price="<%= price %>" data-name="<%= testName.toLowerCase() %>"
                     data-description="<%= description.toLowerCase() %>">
                    <div class="test-card-header">
                        <div class="test-name"><%= testName %></div>
                        <div class="test-price">₹<%= formattedPrice %></div>
                    </div>
                    
                    <div class="test-details">
                        <div class="test-detail-item">
                            <span class="test-detail-label">Category:</span>
                            <span class="test-detail-value"><%= category %></span>
                        </div>
                        
                        <div class="test-detail-item">
                            <span class="test-detail-label">Unit:</span>
                            <span class="test-detail-value"><%= unit %></span>
                        </div>
                        
                        <div class="test-detail-item">
                            <span class="test-detail-label">Normal Range:</span>
                            <span class="test-detail-value"><%= normalRange %></span>
                        </div>
                        
                        <div class="test-detail-item">
                            <span class="test-detail-label">Description:</span>
                            <span class="test-detail-value">
                                <%= description.length() > 60 ? description.substring(0, 57) + "..." : description %>
                            </span>
                        </div>
                    </div>
                    
                    <div class="test-meta">
                        <div class="meta-item">
                            <span class="meta-label">Sample Type</span>
                            <span class="meta-value"><%= sampleType %></span>
                        </div>
                        
                        <div class="meta-item">
                            <span class="meta-label">Turnaround</span>
                            <span class="meta-value"><%= turnaroundTime %> hrs</span>
                        </div>
                        
                        <div class="meta-item">
                            <span class="meta-label">Status</span>
                            <span class="meta-value" style="color: <%= status != null && status.equals("active") ? "var(--success)" : "var(--danger)" %>;">
                                <%= status != null ? status.toUpperCase() : "ACTIVE" %>
                            </span>
                        </div>
                    </div>
                    
                    <div class="test-actions">
                        <button class="btn btn-sm btn-info" onclick="editTest(<%= testId %>)">
                            <i class="fas fa-edit"></i> Edit
                        </button>
                        <button class="btn btn-sm btn-danger" onclick="showDeleteModal(<%= testId %>, '<%= testName.replace("'", "\\'") %>')">
                            <i class="fas fa-trash"></i> Delete
                        </button>
                        <button class="btn btn-sm btn-warning" onclick="toggleTestStatus(<%= testId %>, '<%= status %>')">
                            <i class="fas fa-power-off"></i> <%= status != null && status.equals("inactive") ? "Activate" : "Deactivate" %>
                        </button>
                    </div>
                </div>
                <%
                    }
                    
                    if (!hasTests) {
                %>
                <div class="empty-state">
                    <i class="fas fa-vial"></i>
                    <h3>No Tests Found</h3>
                    <p>You haven't added any tests to your catalog yet.</p>
                    <button class="btn btn-success" onclick="showAddTestModal()">
                        <i class="fas fa-plus"></i> Add Your First Test
                    </button>
                </div>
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
            </div>

            <!-- Footer -->
            <div class="footer">
                <p>CareSuite Laboratory Management System &copy; <%= new java.text.SimpleDateFormat("yyyy").format(new java.util.Date()) %></p>
                <p>Logged in as: <strong><%= staffName %></strong> | Laboratory: <strong><%= labName %></strong> | Tests: <strong><%= totalTests %></strong></p>
            </div>
        </div>
    </div>

    <!-- Add/Edit Test Modal -->
    <div id="testModal" class="modal">
        <div class="modal-content">
            <div class="modal-header">
                <h3><i class="fas fa-vial"></i> <span id="modalTitle">Add New Test</span></h3>
                <button class="modal-close" onclick="closeModal('testModal')">&times;</button>
            </div>
            <div class="modal-body">
                <form id="testForm" action="SaveLabTestServlet" method="post">
                    <input type="hidden" id="testId" name="testId">
                    <input type="hidden" name="hospitalId" value="<%= hospitalId %>">
                    <input type="hidden" name="labId" value="<%= labId %>">
                    
                    <div class="form-group">
                        <label class="form-label">Test Name *</label>
                        <input type="text" class="form-control" id="testName" name="testName" 
                               placeholder="Enter test name" required>
                    </div>
                    
                    <div class="form-group">
                        <label class="form-label">Category *</label>
                        <select class="form-control" id="category" name="category" required>
                            <option value="">Select Category</option>
                            <option value="Blood Tests">Blood Tests</option>
                            <option value="Urine Tests">Urine Tests</option>
                            <option value="Imaging">Imaging</option>
                            <option value="Hormone Tests">Hormone Tests</option>
                            <option value="Biochemistry">Biochemistry</option>
                            <option value="Microbiology">Microbiology</option>
                            <option value="Serology">Serology</option>
                            <option value="Histopathology">Histopathology</option>
                            <option value="Cytology">Cytology</option>
                            <option value="General Tests">General Tests</option>
                        </select>
                    </div>
                    
                    <div class="form-group">
                        <label class="form-label">Price (₹) *</label>
                        <input type="number" class="form-control" id="price" name="price" 
                               step="0.01" min="0" placeholder="Enter price" required>
                    </div>
                    
                    <div class="form-group">
                        <label class="form-label">Unit of Measurement</label>
                        <input type="text" class="form-control" id="unit" name="unit" 
                               placeholder="e.g., mg/dL, IU/L, mmol/L">
                    </div>
                    
                    <div class="form-group">
                        <label class="form-label">Normal Range</label>
                        <input type="text" class="form-control" id="normalRange" name="normalRange" 
                               placeholder="e.g., 70-99 mg/dL">
                    </div>
                    
                    <div class="form-group">
                        <label class="form-label">Description</label>
                        <textarea class="form-control" id="description" name="description" 
                                  rows="3" placeholder="Brief description of the test..."></textarea>
                    </div>
                    
                    <div class="form-group">
                        <label class="form-label">Sample Type</label>
                        <input type="text" class="form-control" id="sampleType" name="sampleType" 
                               placeholder="e.g., Blood, Urine, Serum, CSF">
                    </div>
                    
                    <div class="form-group">
                        <label class="form-label">Turnaround Time (Hours)</label>
                        <input type="number" class="form-control" id="turnaroundTime" name="turnaroundTime" 
                               min="1" placeholder="e.g., 24">
                    </div>
                    
                    <div class="form-group">
                        <label class="form-label">Status</label>
                        <select class="form-control" id="status" name="status">
                            <option value="active">Active</option>
                            <option value="inactive">Inactive</option>
                        </select>
                    </div>
                </form>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-outline-secondary" onclick="closeModal('testModal')">
                    Cancel
                </button>
                <button type="submit" class="btn btn-success" form="testForm">
                    <i class="fas fa-save"></i> Save Test
                </button>
            </div>
        </div>
    </div>

    <!-- Delete Confirmation Modal -->
    <div id="deleteModal" class="modal">
        <div class="modal-content">
            <div class="modal-header">
                <h3><i class="fas fa-exclamation-triangle"></i> Confirm Delete</h3>
                <button class="modal-close" onclick="closeModal('deleteModal')">&times;</button>
            </div>
            <div class="modal-body">
                <p id="deleteMessage">Are you sure you want to delete this test?</p>
                <input type="hidden" id="deleteTestId">
            </div>
            <div class="modal-footer">
                <button class="btn btn-outline-secondary" onclick="closeModal('deleteModal')">Cancel</button>
                <button class="btn btn-danger" onclick="deleteTest()">
                    <i class="fas fa-trash"></i> Delete
                </button>
            </div>
        </div>
    </div>

    <script>
        // Global variables
        let currentTestId = null;
        let testsData = [];

        // DOM Content Loaded
        document.addEventListener('DOMContentLoaded', function() {
            updateCurrentTime();
            setInterval(updateCurrentTime, 60000);
            
            // Collect test data for filtering
            collectTestData();
            
            // Close modal when clicking outside
            document.addEventListener('click', function(event) {
                if (event.target.classList.contains('modal')) {
                    event.target.style.display = 'none';
                }
            });
        });

        // Collect test data from DOM
        function collectTestData() {
            const testCards = document.querySelectorAll('.test-card');
            testsData = [];
            
            testCards.forEach(card => {
                testsData.push({
                    element: card,
                    name: card.dataset.name,
                    category: card.dataset.category,
                    price: parseFloat(card.dataset.price),
                    description: card.dataset.description
                });
            });
        }

        // Update current time
        function updateCurrentTime() {
            const now = new Date();
            const timeString = now.toLocaleTimeString([], {hour: '2-digit', minute:'2-digit'});
            const dateString = now.toLocaleDateString('en-US', { 
                weekday: 'short', 
                year: 'numeric', 
                month: 'short', 
                day: 'numeric' 
            });
            document.getElementById('currentTime').textContent = `${dateString} • ${timeString}`;
        }

        // Modal functions
        function showModal(modalId) {
            document.getElementById(modalId).style.display = 'flex';
        }

        function closeModal(modalId) {
            document.getElementById(modalId).style.display = 'none';
        }

        // Show add test modal
        function showAddTestModal() {
            document.getElementById('modalTitle').textContent = 'Add New Test';
            document.getElementById('testId').value = '';
            document.getElementById('testForm').reset();
            document.getElementById('status').value = 'active';
            showModal('testModal');
        }

        // Edit test
        async function editTest(testId) {
            try {
                const response = await fetch(`api/getTestDetails.jsp?test_id=${testId}&hospital_id=<%= hospitalId %>&lab_id=<%= labId %>`);
                if (response.ok) {
                    const test = await response.json();
                    
                    document.getElementById('modalTitle').textContent = 'Edit Test';
                    document.getElementById('testId').value = test.id;
                    document.getElementById('testName').value = test.test_name;
                    document.getElementById('price').value = test.price;
                    document.getElementById('unit').value = test.unit || '';
                    document.getElementById('normalRange').value = test.normal_range || '';
                    document.getElementById('category').value = test.category || '';
                    document.getElementById('description').value = test.description || '';
                    document.getElementById('sampleType').value = test.sample_type || '';
                    document.getElementById('turnaroundTime').value = test.turnaround_time || '';
                    document.getElementById('status').value = test.status || 'active';
                    
                    showModal('testModal');
                }
            } catch (error) {
                console.error('Error loading test details:', error);
                alert('Error loading test details. Please try again.');
            }
        }

        // Show delete confirmation modal
        function showDeleteModal(testId, testName) {
            currentTestId = testId;
            document.getElementById('deleteMessage').textContent = 
                `Are you sure you want to delete the test "${testName}"? This action cannot be undone.`;
            document.getElementById('deleteTestId').value = testId;
            showModal('deleteModal');
        }

        // Delete test
        async function deleteTest() {
            const testId = document.getElementById('deleteTestId').value;
            
            try {
                const response = await fetch('api/deleteTest.jsp', {
                    method: 'POST',
                    headers: {
                        'Content-Type': 'application/x-www-form-urlencoded',
                    },
                    body: `testId=${testId}&hospitalId=<%= hospitalId %>&labId=<%= labId %>`
                });
                
                if (response.ok) {
                    const result = await response.json();
                    if (result.success) {
                        alert('Test deleted successfully!');
                        closeModal('deleteModal');
                        refreshCatalog();
                    } else {
                        alert('Error: ' + result.message);
                    }
                }
            } catch (error) {
                console.error('Error deleting test:', error);
                alert('Error deleting test. Please try again.');
            }
        }

        // Toggle test status (Active/Inactive)
        async function toggleTestStatus(testId, currentStatus) {
            const newStatus = currentStatus === 'active' ? 'inactive' : 'active';
            const action = newStatus === 'active' ? 'activate' : 'deactivate';
            
            if (confirm(`Are you sure you want to ${action} this test?`)) {
                try {
                    const response = await fetch('api/toggleTestStatus.jsp', {
                        method: 'POST',
                        headers: {
                            'Content-Type': 'application/x-www-form-urlencoded',
                        },
                        body: `testId=${testId}&status=${newStatus}&hospitalId=<%= hospitalId %>&labId=<%= labId %>`
                    });
                    
                    if (response.ok) {
                        const result = await response.json();
                        if (result.success) {
                            alert(`Test ${action}d successfully!`);
                            refreshCatalog();
                        }
                    }
                } catch (error) {
                    console.error('Error toggling test status:', error);
                    alert('Error updating test status.');
                }
            }
        }

        // Search tests
        function searchTests() {
            const searchTerm = document.getElementById('searchTest').value.toLowerCase();
            const testCards = document.querySelectorAll('.test-card');
            
            testCards.forEach(card => {
                const name = card.dataset.name;
                const description = card.dataset.description;
                
                if (name.includes(searchTerm) || description.includes(searchTerm)) {
                    card.style.display = 'block';
                } else {
                    card.style.display = 'none';
                }
            });
        }

        // Filter by category
        function filterByCategory() {
            const category = document.getElementById('filterCategory').value;
            const testCards = document.querySelectorAll('.test-card');
            
            testCards.forEach(card => {
                const testCategory = card.dataset.category;
                if (category === 'all' || testCategory.includes(category)) {
                    card.style.display = 'block';
                } else {
                    card.style.display = 'none';
                }
            });
        }

        // Sort tests
        function sortTests() {
            const sortBy = document.getElementById('sortBy').value;
            const container = document.getElementById('testsContainer');
            const testCards = Array.from(container.querySelectorAll('.test-card'));
            
            testCards.sort((a, b) => {
                switch(sortBy) {
                    case 'name':
                        return a.dataset.name.localeCompare(b.dataset.name);
                    case 'name_desc':
                        return b.dataset.name.localeCompare(a.dataset.name);
                    case 'price_low':
                        return parseFloat(a.dataset.price) - parseFloat(b.dataset.price);
                    case 'price_high':
                        return parseFloat(b.dataset.price) - parseFloat(a.dataset.price);
                    default:
                        return 0;
                }
            });
            
            // Reorder the DOM
            testCards.forEach(card => container.appendChild(card));
        }

        // Refresh catalog
        function refreshCatalog() {
            location.reload();
        }
    </script>
</body>
</html>