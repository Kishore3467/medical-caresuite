<%@ page language="java" contentType="text/html; charset=UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ page import="javax.servlet.http.HttpSession" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="java.util.Date" %>
<%@ page import="java.util.*" %>

<%
// Enhanced session validation
if(session == null || session.getAttribute("user_id") == null || !"doctor".equals(session.getAttribute("role"))) {
    response.sendRedirect("login.jsp");
    return;
}

int doctorId = 0;
int userId = 0;
String doctorName = "";
String doctorSpecialty = "";
String hospitalName = "";
String errorMessage = null;

// Get filter parameters
String filter = request.getParameter("filter");
String search = request.getParameter("search");
String statusFilter = request.getParameter("status");
String dateFilter = request.getParameter("date");

if (filter == null) filter = "upcoming";
if (search == null) search = "";
if (statusFilter == null) statusFilter = "all";
if (dateFilter == null) dateFilter = "";

List<Map<String, String>> appointments = new ArrayList<>();
Map<String, Integer> stats = new HashMap<>();
stats.put("upcoming", 0);
stats.put("today", 0);
stats.put("pending", 0);
stats.put("completed", 0);

try {
    userId = (int) session.getAttribute("user_id");
} catch (Exception e) {
    response.sendRedirect("login.jsp");
    return;
}

Connection con = null;
PreparedStatement ps = null;
ResultSet rs = null;

try {
    Class.forName("com.mysql.cj.jdbc.Driver");
    con = DriverManager.getConnection(
        "jdbc:mysql://findmyflat-db-poc.mysql.database.azure.com:3306/mediconnect" +
        "?useSSL=true&requireSSL=true&verifyServerCertificate=false&allowPublicKeyRetrieval=true",
        "fmfadmin",
        "@Azure#2025Db!"
    );

    // Fetch doctor info
    ps = con.prepareStatement(
        "SELECT d.id, d.name, d.specialization, h.name AS hospital_name " +
        "FROM doctors d " +
        "JOIN hospitals h ON d.hospital_id = h.id " +
        "WHERE d.user_id = ?"
    );
    ps.setInt(1, userId);
    rs = ps.executeQuery();

    if (rs.next()) {
        doctorId = rs.getInt("id");
        doctorName = rs.getString("name");
        doctorSpecialty = rs.getString("specialization");
        hospitalName = rs.getString("hospital_name");
        session.setAttribute("hospital_name", hospitalName);
    }
    rs.close();
    ps.close();

    // Build query for appointments
    StringBuilder query = new StringBuilder(
        "SELECT a.id, a.appointment_date, a.appointment_time, a.status, " +
        "p.id as patient_id, p.name AS patient_name, p.email AS patient_email, " +
        "p.contact AS patient_phone, h.name AS hospital_name, h.location AS hospital_address, " +
        "pr.prescription, p.gender, p.age, p.blood_group " +
        "FROM appointments a " +
        "JOIN patients p ON a.patient_id = p.id " +
        "JOIN hospitals h ON a.hospital_id = h.id " +
       	"JOIN prescriptions pr ON a.id = pr.appointment_id " +
        "WHERE a.doctor_id = ?"
    );

    List<String> conditions = new ArrayList<>();
    List<Object> parameters = new ArrayList<>();
    parameters.add(doctorId);

    // Apply status filter
    if (!"all".equals(statusFilter) && !statusFilter.isEmpty()) {
        conditions.add("a.status = ?");
        parameters.add(statusFilter);
    }

    // Apply date filter
    if (dateFilter != null && !dateFilter.isEmpty()) {
        conditions.add("DATE(a.appointment_date) = ?");
        parameters.add(dateFilter);
    }

    // Apply search filter
    if (search != null && !search.isEmpty()) {
        conditions.add("(p.name LIKE ? OR p.email LIKE ? OR p.phone LIKE ?)");
        parameters.add("%" + search + "%");
        parameters.add("%" + search + "%");
        parameters.add("%" + search + "%");
    }

    // Apply time-based filters
    Date today = new Date();
    SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd");
    String todayStr = sdf.format(today);
    
    if ("today".equals(filter)) {
        conditions.add("DATE(a.appointment_date) = ?");
        parameters.add(todayStr);
    } else if ("upcoming".equals(filter)) {
        conditions.add("(a.status = 'pending' OR a.status = 'confirmed') AND a.appointment_date >= ?");
        parameters.add(todayStr);
    } else if ("pending".equals(filter)) {
        conditions.add("a.status = 'pending'");
    } else if ("completed".equals(filter)) {
        conditions.add("a.status = 'completed'");
    } else if ("cancelled".equals(filter)) {
        conditions.add("a.status = 'cancelled'");
    }

    // Add conditions to query
    if (!conditions.isEmpty()) {
        query.append(" AND ").append(String.join(" AND ", conditions));
    }

    // Order by appointment date
    query.append(" ORDER BY a.appointment_date ASC, a.appointment_time ASC");

    // Execute query
    ps = con.prepareStatement(query.toString());
    for (int i = 0; i < parameters.size(); i++) {
        ps.setObject(i + 1, parameters.get(i));
    }
    
    rs = ps.executeQuery();

    while (rs.next()) {
        Map<String, String> appointment = new HashMap<>();
        appointment.put("id", rs.getString("id"));
        appointment.put("patient_id", rs.getString("patient_id"));
        appointment.put("patient_name", rs.getString("patient_name"));
        appointment.put("patient_email", rs.getString("patient_email"));
        appointment.put("patient_phone", rs.getString("patient_phone"));
        appointment.put("appointment_date", rs.getString("appointment_date"));
        appointment.put("appointment_time", rs.getString("appointment_time"));
        appointment.put("status", rs.getString("status"));
        appointment.put("hospital_name", rs.getString("hospital_name"));
        appointment.put("hospital_address", rs.getString("hospital_address"));
        appointment.put("medical_notes", rs.getString("prescription"));
        appointment.put("gender", rs.getString("gender"));
        appointment.put("age", rs.getString("age"));
        appointment.put("blood_group", rs.getString("blood_group"));
        
        appointments.add(appointment);

        // Calculate statistics
        String status = rs.getString("status").toLowerCase();
        String apptDate = rs.getString("appointment_date");
        
        // Upcoming count (pending or confirmed and future dates)
        if (("pending".equals(status) || "confirmed".equals(status)) && 
            apptDate.compareTo(todayStr) >= 0) {
            stats.put("upcoming", stats.get("upcoming") + 1);
        }
        
        // Today count
        if (todayStr.equals(apptDate)) {
            stats.put("today", stats.get("today") + 1);
        }
        
        // Pending count
        if ("pending".equals(status)) {
            stats.put("pending", stats.get("pending") + 1);
        }
        
        // Completed count
        if ("completed".equals(status)) {
            stats.put("completed", stats.get("completed") + 1);
        }
    }

} catch (Exception e) {
    e.printStackTrace();
    errorMessage = "Error loading data: " + e.getMessage();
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
    <title>My Appointments | Doctor Dashboard</title>
    
    <!-- Bootstrap CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/css/bootstrap.min.css" rel="stylesheet">
    <!-- Font Awesome -->
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    
    <style>
        :root {
    /* Primary Medical Green */
    --primary-color: #2e7d32;
    --primary-dark: #1b5e20;
    --primary-light: #4caf50;

    /* Secondary & Info */
    --secondary-color: #26a69a;   /* Teal */
    --info-color: #29b6f6;        /* Accent blue */

    /* Neutrals */
    --light-gray: #f8f9fa;
    --medium-gray: #e9ecef;
    --dark-gray: #495057;
    --text-dark: #212529;

    /* Status Colors */
    --warning-color: #ffc107;
    --danger-color: #f44336;

    /* UI Shape */
    --card-radius: 16px;

    /* Elevation (green-tinted) */
    --shadow: 0 2px 10px rgba(46, 125, 50, 0.08);
    --shadow-lg: 0 4px 20px rgba(46, 125, 50, 0.12);

    /* Motion */
    --transition: all 0.3s ease;
}

        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        body {
            font-family: 'Inter', -apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif;
            background: linear-gradient(135deg, #f0fdf4 0%, #f8fafc 100%);
            color: var(--text-dark);
            line-height: 1.6;
            min-height: 100vh;
        }

        /* Dashboard Layout */
        .dashboard-container {
            display: flex;
            min-height: 100vh;
        }

        /* Sidebar - Green Theme */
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

        .doctor-profile {
            padding: 2rem;
            text-align: center;
            border-bottom: 1px solid rgba(255, 255, 255, 0.15);
        }

        .doctor-avatar {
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

        /* Filter Tabs */
        .filter-tabs {
            display: flex;
            background: white;
            border-radius: var(--card-radius);
            padding: 0.5rem;
            margin-bottom: 2rem;
            box-shadow: var(--shadow);
            flex-wrap: wrap;
        }

        .filter-tab {
            flex: 1;
            min-width: 150px;
            padding: 1rem 1.5rem;
            text-align: center;
            border: none;
            background: transparent;
            color: var(--dark-gray);
            font-weight: 600;
            border-radius: 12px;
            transition: var(--transition);
            cursor: pointer;
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 8px;
        }

        .filter-tab:hover {
            background: var(--light-gray);
            color: var(--primary-color);
        }

        .filter-tab.active {
            background: linear-gradient(135deg, var(--primary-color), var(--primary-dark));
            color: white;
            box-shadow: var(--shadow);
        }

        /* Filter Bar */
        .filter-bar {
            background: white;
            border-radius: var(--card-radius);
            padding: 1.5rem;
            margin-bottom: 2rem;
            box-shadow: var(--shadow);
            display: flex;
            flex-wrap: wrap;
            gap: 1rem;
            align-items: center;
        }

        .filter-group {
            flex: 1;
            min-width: 200px;
        }

        .filter-group label {
            display: block;
            margin-bottom: 0.5rem;
            font-weight: 600;
            color: var(--text-dark);
            font-size: 0.9rem;
        }

        .filter-select, .filter-input {
            width: 100%;
            padding: 0.75rem 1rem;
            border: 2px solid var(--medium-gray);
            border-radius: 12px;
            font-size: 0.95rem;
            transition: var(--transition);
            background: white;
        }

        .filter-select:focus, .filter-input:focus {
            outline: none;
            border-color: var(--primary-color);
            box-shadow: 0 0 0 3px var(--primary-light);
        }

        .filter-actions {
            display: flex;
            gap: 0.75rem;
            align-items: flex-end;
        }

        /* Stats Cards */
        .stats-cards {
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
            border-top: 4px solid;
            transition: var(--transition);
            position: relative;
            overflow: hidden;
        }

        .stat-card:hover {
            transform: translateY(-5px);
            box-shadow: var(--shadow-lg);
        }

        .stat-card.upcoming { border-top-color: var(--primary-color); }
        .stat-card.today { border-top-color: var(--info-color); }
        .stat-card.pending { border-top-color: var(--warning-color); }
        .stat-card.completed { border-top-color: #22C55E; }

        .stat-content {
            display: flex;
            align-items: center;
            gap: 1rem;
        }

        .stat-icon {
            width: 60px;
            height: 60px;
            border-radius: 12px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1.5rem;
        }

        .stat-card.upcoming .stat-icon { background: var(--primary-light); color: var(--primary-color); }
        .stat-card.today .stat-icon { background: #DBEAFE; color: var(--info-color); }
        .stat-card.pending .stat-icon { background: #FEF3C7; color: var(--warning-color); }
        .stat-card.completed .stat-icon { background: #DCFCE7; color: #22C55E; }

        .stat-numbers {
            flex: 1;
        }

        .stat-value {
            font-size: 2rem;
            font-weight: 800;
            color: var(--text-dark);
            line-height: 1;
            margin-bottom: 0.25rem;
        }

        .stat-label {
            font-size: 0.875rem;
            color: var(--dark-gray);
            font-weight: 600;
        }

        /* Appointments Table Container */
        .table-container {
            background: white;
            border-radius: var(--card-radius);
            box-shadow: var(--shadow-lg);
            overflow: hidden;
            margin-bottom: 2rem;
        }

        .table-header {
            padding: 1.5rem 1.5rem 0;
            display: flex;
            justify-content: space-between;
            align-items: center;
            flex-wrap: wrap;
            gap: 1rem;
        }

        .table-header h3 {
            color: var(--primary-dark);
            font-weight: 700;
            margin: 0;
            display: flex;
            align-items: center;
            gap: 10px;
        }

        /* Table Styling */
        .table {
            width: 100%;
            margin-bottom: 0;
            border-collapse: separate;
            border-spacing: 0;
        }

        .table thead th {
            background: var(--light-gray);
            border-bottom: 2px solid var(--medium-gray);
            padding: 1rem 0.75rem;
            font-weight: 700;
            color: var(--text-dark);
            text-transform: uppercase;
            font-size: 0.75rem;
            letter-spacing: 0.5px;
            vertical-align: middle;
        }

        .table tbody td {
            padding: 1rem 0.75rem;
            border-bottom: 1px solid var(--medium-gray);
            vertical-align: middle;
        }

        .table tbody tr:hover {
            background: var(--light-gray) !important;
        }

        .table tbody tr:nth-child(even) {
            background: #FCFCFC;
        }

        /* Status Badges */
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

        .status-pending { background: #FEF3C7; color: #92400E; }
        .status-confirmed { background: #DBEAFE; color: #1E40AF; }
        .status-completed { background: #D1FAE5; color: #065F46; }
        .status-cancelled { background: #FEE2E2; color: #991B1B; }

        /* Action Buttons */
        .action-buttons {
            display: flex;
            gap: 0.5rem;
            flex-wrap: wrap;
        }

        .btn-action {
            width: 36px;
            height: 36px;
            border-radius: 8px;
            border: none;
            display: flex;
            align-items: center;
            justify-content: center;
            transition: var(--transition);
            cursor: pointer;
            font-size: 0.9rem;
        }

        .btn-view { background: var(--primary-light); color: var(--primary-color); }
        .btn-edit { background: #FEF3C7; color: #D97706; }
        .btn-delete { background: #FEE2E2; color: #DC2626; }
        .btn-prescription { background: #E0F2FE; color: #0284C7; }
        .btn-video { background: #F3E8FF; color: #7C3AED; }

        .btn-action:hover {
            transform: translateY(-2px);
            box-shadow: var(--shadow);
        }

        /* Patient Avatar */
        .patient-avatar {
            width: 48px;
            height: 48px;
            border-radius: 50%;
            background: linear-gradient(135deg, var(--primary-color), var(--primary-dark));
            display: flex;
            align-items: center;
            justify-content: center;
            color: white;
            font-weight: 600;
            font-size: 1rem;
            margin-right: 0.75rem;
            flex-shrink: 0;
        }

        .patient-info {
            display: flex;
            align-items: center;
        }

        .patient-details {
            display: flex;
            flex-direction: column;
        }

        .patient-name {
            font-weight: 600;
            color: var(--text-dark);
            margin-bottom: 2px;
        }

        .patient-demographics {
            font-size: 0.8rem;
            color: var(--dark-gray);
            display: flex;
            gap: 8px;
            align-items: center;
        }

        .patient-demographics span {
            display: inline-flex;
            align-items: center;
            gap: 2px;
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
            padding: 1.5rem 2rem;
            border-bottom: none;
        }

        .modal-title {
            font-weight: 700;
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .btn-close-white {
            filter: invert(1);
        }

        /* Pagination */
        .pagination-container {
            display: flex;
            justify-content: center;
            align-items: center;
            padding: 1rem 1.5rem;
            background: white;
            border-top: 1px solid var(--medium-gray);
        }

        /* Responsive Design */
        @media (max-width: 768px) {
            .sidebar {
                width: 80px;
                padding: 1rem 0;
            }
            
            .sidebar .brand-text,
            .sidebar .nav-text,
            .sidebar .doctor-profile {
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
            
            .filter-tabs {
                flex-direction: column;
            }
            
            .filter-tab {
                min-width: 100%;
            }
            
            .table-header {
                flex-direction: column;
                align-items: stretch;
            }
            
            .table {
                font-size: 0.9rem;
            }
            
            .action-buttons {
                flex-direction: column;
            }
        }

        @media (max-width: 576px) {
            .stats-cards {
                grid-template-columns: 1fr;
            }
            
            .filter-bar {
                flex-direction: column;
            }
            
            .filter-group {
                min-width: 100%;
            }
            
            .table thead {
                display: none;
            }
            
            .table tbody td {
                display: block;
                text-align: right;
                position: relative;
                padding-left: 50%;
                border-bottom: 1px solid var(--medium-gray);
            }
            
            .table tbody td:before {
                content: attr(data-label);
                position: absolute;
                left: 1rem;
                width: calc(50% - 2rem);
                padding-right: 1rem;
                text-align: left;
                font-weight: bold;
                color: var(--text-dark);
            }
            
            .patient-info {
                justify-content: flex-end;
                flex-direction: row-reverse;
            }
            
            .patient-avatar {
                margin-left: 0.75rem;
                margin-right: 0;
            }
            
            .patient-details {
                text-align: right;
                align-items: flex-end;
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

        /* Animations */
        @keyframes fadeIn {
            from { opacity: 0; transform: translateY(10px); }
            to { opacity: 1; transform: translateY(0); }
        }

        .table-container {
            animation: fadeIn 0.5s ease-out;
        }

        .stat-card {
            animation: fadeIn 0.6s ease-out;
            animation-fill-mode: both;
        }

        .stat-card:nth-child(1) { animation-delay: 0.1s; }
        .stat-card:nth-child(2) { animation-delay: 0.2s; }
        .stat-card:nth-child(3) { animation-delay: 0.3s; }
        .stat-card:nth-child(4) { animation-delay: 0.4s; }

        /* Utility Classes */
        .text-primary {
            color: var(--primary-color) !important;
        }

        .text-success {
            color: #22C55E !important;
        }

        .text-warning {
            color: var(--warning-color) !important;
        }

        .text-danger {
            color: var(--danger-color) !important;
        }

        .mb-3 {
            margin-bottom: 1rem !important;
        }

        .mb-4 {
            margin-bottom: 1.5rem !important;
        }

        .fw-semibold {
            font-weight: 600 !important;
        }

        .fw-bold {
            font-weight: 700 !important;
        }
        
        /* Patient Info Badges */
        .info-badge {
            display: inline-flex;
            align-items: center;
            padding: 0.25rem 0.5rem;
            border-radius: 4px;
            font-size: 0.75rem;
            font-weight: 500;
            background: var(--light-gray);
            color: var(--dark-gray);
        }
        
        .info-badge i {
            margin-right: 4px;
            font-size: 0.7rem;
        }
    </style>
</head>
<body>
    <div class="dashboard-container">
        <!-- Sidebar -->
        <div class="sidebar">
            <div class="sidebar-header">
                <div class="brand">
                    <div class="br">
                         <img src="uploads/logo.png" alt="CareSuite Logo" style="width: 40px; height: 40px; object-fit: contain;border-radius: 50%;">
                    </div>
                    <span class="brand-text">CareSuite</span>
                </div>
            </div>
            
            <div class="doctor-profile">
                <div class="doctor-avatar">
                    <i class="fas fa-user-md"></i>
                </div>
                <h6 class="mb-2 fw-bold">Dr. <%= doctorName %></h6>
                <p class="small mb-0 opacity-90"><i class="fas fa-star me-1"></i> <%= doctorSpecialty %></p>
                <p class="small mt-2 mb-0 opacity-75">
                    <i class="fas fa-hospital me-1"></i> <%= hospitalName %>
                </p>
            </div>
            
            <ul class="nav-menu">
            <li class="nav-item">
                    <a href="doctorDashboard.jsp" class="nav-link ">
                        <i class="fas fa-calendar-check nav-icon"></i>
                        <span class="nav-text">Dashboard</span>
                    </a>
                </li>
                <li class="nav-item">
                    <a href="#" class="nav-link ">
                        <i class="fas fa-calendar-day nav-icon"></i>
                        <span class="nav-text">My Appointments</span>
                    </a>
                </li>
                <li class="nav-item">
                    <a href="doctor-patients.jsp" class="nav-link active">
                        <i class="fas fa-user-injured nav-icon"></i>
                        <span class="nav-text">My Patients</span>
                    </a>
                </li>
                <li class="nav-item">
                    <a href="doctor-prescriptions.jsp" class="nav-link">
                        <i class="fas fa-prescription-bottle-medical nav-icon"></i>
                        <span class="nav-text">Prescriptions</span>
                    </a>
                </li>
                <li class="nav-item">
                    <a href="doctors_shedule.jsp" class="nav-link">
                        <i class="fas fa-calendar-alt nav-icon"></i>
                        <span class="nav-text">Schedule</span>
                    </a>
                </li>
                <li class="nav-item">
                    <a href="doctors_profile.jsp" class="nav-link">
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
                    <h1><i class="fas fa-calendar-day me-2 text-primary"></i>My Appointments</h1>
                    <p><i class="fas fa-user-md me-1"></i> Manage appointments for your patients at <%= hospitalName %></p>
                </div>
                <div class="header-actions">
                    <button class="btn btn-outline-secondary" onclick="window.location.reload()">
                        <i class="fas fa-sync-alt"></i> Refresh
                    </button>
                    <button class="btn btn-primary" onclick="window.location.href='doctor-schedule.jsp'">
                        <i class="fas fa-plus-circle"></i> Schedule New
                    </button>
                </div>
            </div>

            <!-- Error Alert -->
            <% if (errorMessage != null) { %>
                <div class="alert alert-danger alert-dismissible fade show" role="alert" style="border-radius: var(--card-radius);">
                    <i class="fas fa-exclamation-triangle me-2"></i>
                    <%= errorMessage %>
                    <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                </div>
            <% } %>

            <!-- Filter Tabs -->
            <div class="filter-tabs">
                <form method="GET" action="doctor_appointments.jsp" id="filterForm" style="display: contents;">
                    <input type="hidden" name="search" value="<%= search %>">
                    <input type="hidden" name="status" value="<%= statusFilter %>">
                    <input type="hidden" name="date" value="<%= dateFilter %>">
                    
                    <button type="submit" name="filter" value="upcoming" 
                            class="filter-tab <%= "upcoming".equals(filter) ? "active" : "" %>">
                        <i class="fas fa-calendar-alt"></i> Upcoming
                    </button>
                    <button type="submit" name="filter" value="today" 
                            class="filter-tab <%= "today".equals(filter) ? "active" : "" %>">
                        <i class="fas fa-sun"></i> Today
                    </button>
                    <button type="submit" name="filter" value="pending" 
                            class="filter-tab <%= "pending".equals(filter) ? "active" : "" %>">
                        <i class="fas fa-clock"></i> Pending
                    </button>
                    <button type="submit" name="filter" value="completed" 
                            class="filter-tab <%= "completed".equals(filter) ? "active" : "" %>">
                        <i class="fas fa-check-circle"></i> Completed
                    </button>
                    <button type="submit" name="filter" value="cancelled" 
                            class="filter-tab <%= "cancelled".equals(filter) ? "active" : "" %>">
                        <i class="fas fa-times-circle"></i> Cancelled
                    </button>
                </form>
            </div>

            <!-- Filter Bar -->
            <form method="GET" action="doctor_appointments.jsp" class="filter-bar">
                <input type="hidden" name="filter" value="<%= filter %>">
                
                <div class="filter-group">
                    <label><i class="fas fa-search me-1"></i> Search Patient</label>
                    <input type="text" class="filter-input" name="search" value="<%= search %>" 
                           placeholder="Search by patient name, email, or phone...">
                </div>
                
                <div class="filter-group">
                    <label><i class="fas fa-filter me-1"></i> Status</label>
                    <select class="filter-select" name="status">
                        <option value="all" <%= "all".equals(statusFilter) ? "selected" : "" %>>All Statuses</option>
                        <option value="pending" <%= "pending".equals(statusFilter) ? "selected" : "" %>>Pending</option>
                        <option value="confirmed" <%= "confirmed".equals(statusFilter) ? "selected" : "" %>>Confirmed</option>
                        <option value="completed" <%= "completed".equals(statusFilter) ? "selected" : "" %>>Completed</option>
                        <option value="cancelled" <%= "cancelled".equals(statusFilter) ? "selected" : "" %>>Cancelled</option>
                    </select>
                </div>
                
                <div class="filter-group">
                    <label><i class="fas fa-calendar me-1"></i> Date</label>
                    <input type="date" class="filter-input" name="date" value="<%= dateFilter %>">
                </div>
                
                <div class="filter-actions">
                    <button type="submit" class="btn btn-primary" style="padding: 0.75rem 1.5rem;">
                        <i class="fas fa-filter me-1"></i> Apply Filters
                    </button>
                    <button type="button" class="btn btn-outline-secondary" onclick="resetFilters()" style="padding: 0.75rem 1.5rem;">
                        <i class="fas fa-redo me-1"></i> Reset
                    </button>
                </div>
            </form>

            <!-- Statistics Cards -->
            <div class="stats-cards">
                <div class="stat-card upcoming">
                    <div class="stat-content">
                        <div class="stat-icon">
                            <i class="fas fa-calendar-alt"></i>
                        </div>
                        <div class="stat-numbers">
                            <div class="stat-value"><%= stats.get("upcoming") %></div>
                            <div class="stat-label">Upcoming Appointments</div>
                        </div>
                    </div>
                </div>
                
                <div class="stat-card today">
                    <div class="stat-content">
                        <div class="stat-icon">
                            <i class="fas fa-sun"></i>
                        </div>
                        <div class="stat-numbers">
                            <div class="stat-value"><%= stats.get("today") %></div>
                            <div class="stat-label">Today's Appointments</div>
                        </div>
                    </div>
                </div>
                
                <div class="stat-card pending">
                    <div class="stat-content">
                        <div class="stat-icon">
                            <i class="fas fa-clock"></i>
                        </div>
                        <div class="stat-numbers">
                            <div class="stat-value"><%= stats.get("pending") %></div>
                            <div class="stat-label">Pending Approval</div>
                        </div>
                    </div>
                </div>
                
                <div class="stat-card completed">
                    <div class="stat-content">
                        <div class="stat-icon">
                            <i class="fas fa-check-circle"></i>
                        </div>
                        <div class="stat-numbers">
                            <div class="stat-value"><%= stats.get("completed") %></div>
                            <div class="stat-label">Completed</div>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Appointments Table -->
            <div class="table-container">
                <div class="table-header">
                    <h3><i class="fas fa-list-alt text-primary"></i> Patients Appointments 
                        <span class="badge bg-primary ms-2"><%= appointments.size() %></span>
                    </h3>
                    <div class="table-actions">
                        <% if (!appointments.isEmpty()) { %>
                        <button class="btn btn-outline-primary btn-sm" onclick="exportToCSV()">
                            <i class="fas fa-download me-1"></i> Export CSV
                        </button>
                        <% } %>
                    </div>
                </div>
                
                <div class="table-responsive">
                    <table class="table table-hover">
                        <thead>
                            <tr>
                                <th>Patient Details</th>
                                <th>Appointment Date & Time</th>
                                <th>Status</th>
                                <th>Hospital</th>
                                <th>Contact</th>
                                <th>Actions</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% 
                            if (appointments.isEmpty()) { 
                            %>
                            <tr>
                                <td colspan="6" class="text-center py-5">
                                    <div class="py-4">
                                        <i class="fas fa-calendar-times fa-3x text-muted mb-4"></i>
                                        <h4 class="text-muted mb-3">No Appointments Found</h4>
                                        <p class="text-muted mb-4">No patients have scheduled appointments yet.</p>
                                        <a href="doctor-schedule.jsp" class="btn btn-primary">
                                            <i class="fas fa-plus-circle me-2"></i> Schedule First Appointment
                                        </a>
                                    </div>
                                </td>
                            </tr>
                            <% 
                            } else { 
                                for (Map<String, String> appt : appointments) { 
                                    // Get patient initials
                                    String patientName = appt.get("patient_name");
                                    String initials = "";
                                    if (patientName != null && !patientName.trim().isEmpty()) {
                                        String[] nameParts = patientName.split(" ");
                                        if (nameParts.length > 0) {
                                            initials = nameParts[0].substring(0, 1).toUpperCase();
                                            if (nameParts.length > 1) {
                                                initials += nameParts[1].substring(0, 1).toUpperCase();
                                            }
                                        }
                                    }
                                    
                                    // Status badge styling
                                    String status = appt.get("status") != null ? appt.get("status").toLowerCase() : "pending";
                                    String badgeClass = "status-pending";
                                    String icon = "fas fa-clock";
                                    
                                    switch (status) {
                                        case "confirmed":
                                            badgeClass = "status-confirmed";
                                            icon = "fas fa-check-circle";
                                            break;
                                        case "completed":
                                            badgeClass = "status-completed";
                                            icon = "fas fa-check-double";
                                            break;
                                        case "cancelled":
                                            badgeClass = "status-cancelled";
                                            icon = "fas fa-times-circle";
                                            break;
                                    }
                                    
                                    // Format date
                                    String appointmentDate = "";
                                    String appointmentTime = appt.get("appointment_time") != null ? appt.get("appointment_time") : "--:--";
                                    try {
                                        Date date = new SimpleDateFormat("yyyy-MM-dd").parse(appt.get("appointment_date"));
                                        appointmentDate = new SimpleDateFormat("EEE, MMM dd, yyyy").format(date);
                                    } catch (Exception e) {
                                        appointmentDate = appt.get("appointment_date");
                                    }
                                    
                                    // Patient demographics
                                    String gender = appt.get("gender") != null ? appt.get("gender") : "";
                                    String age = appt.get("age") != null ? appt.get("age") : "";
                                    String bloodGroup = appt.get("blood_group") != null ? appt.get("blood_group") : "";
                            %>
                            <tr>
                                <td data-label="Patient">
                                    <div class="patient-info">
                                        <div class="patient-avatar">
                                            <%= initials %>
                                        </div>
                                        <div class="patient-details">
                                            <div class="patient-name">
                                                <%= patientName %>
                                                <span class="text-muted small ms-2">ID: <%= appt.get("patient_id") %></span>
                                            </div>
                                            <div class="patient-demographics">
                                                <% if (!gender.isEmpty()) { %>
                                                <span><i class="fas fa-user"></i> <%= gender %></span>
                                                <% } %>
                                                <% if (!age.isEmpty()) { %>
                                                <span><i class="fas fa-birthday-cake"></i> <%= age %> yrs</span>
                                                <% } %>
                                                <% if (!bloodGroup.isEmpty()) { %>
                                                <span><i class="fas fa-tint"></i> <%= bloodGroup %></span>
                                                <% } %>
                                            </div>
                                        </div>
                                    </div>
                                </td>
                                <td data-label="Date & Time">
                                    <div>
                                        <strong><%= appointmentDate %></strong>
                                        <div class="text-muted mt-1">
                                            <i class="fas fa-clock me-1"></i> <%= appointmentTime %>
                                        </div>
                                    </div>
                                </td>
                                <td data-label="Status">
                                    <span class="status-badge <%= badgeClass %>">
                                        <i class="<%= icon %> me-1"></i>
                                        <%= appt.get("status") %>
                                    </span>
                                </td>
                                <td data-label="Hospital">
                                    <div>
                                        <strong><%= appt.get("hospital_name") %></strong>
                                        <% if (appt.get("hospital_address") != null && !appt.get("hospital_address").isEmpty()) { %>
                                        <div class="small text-muted mt-1">
                                            <i class="fas fa-map-marker-alt me-1"></i> 
                                            <%= appt.get("hospital_address") %>
                                        </div>
                                        <% } %>
                                    </div>
                                </td>
                                <td data-label="Contact">
                                    <div>
                                        <div class="mb-2">
                                            <i class="fas fa-envelope me-1 text-primary"></i> 
                                            <span class="small"><%= appt.get("patient_email") %></span>
                                        </div>
                                        <div>
                                            <i class="fas fa-phone me-1 text-success"></i> 
                                            <span class="small">
                                                <%= appt.get("patient_phone") != null && !appt.get("patient_phone").isEmpty() ? 
                                                    appt.get("patient_phone") : "Not provided" %>
                                            </span>
                                        </div>
                                    </div>
                                </td>
                                <td data-label="Actions">
                                    <div class="action-buttons">
                                        <button class="btn-action btn-view" title="View Details" 
                                                onclick="viewAppointment('<%= appt.get("id") %>')">
                                            <i class="fas fa-eye"></i>
                                        </button>
                                        <button class="btn-action btn-prescription" title="Add Prescription" 
                                                onclick="addPrescription('<%= appt.get("id") %>', '<%= appt.get("patient_name") %>')">
                                            <i class="fas fa-prescription"></i>
                                        </button>
                                        <% if (!"cancelled".equals(status) && !"completed".equals(status)) { %>
                                        <button class="btn-action btn-video" title="Start Video Consultation" 
                                                onclick="startVideoCall('<%= appt.get("id") %>', '<%= appt.get("patient_name") %>')">
                                            <i class="fas fa-video"></i>
                                        </button>
                                        <% } %>
                                        <% if ("pending".equals(status)) { %>
                                        <button class="btn-action btn-edit" title="Confirm Appointment" 
                                                onclick="confirmAppointment('<%= appt.get("id") %>')">
                                            <i class="fas fa-check"></i>
                                        </button>
                                        <button class="btn-action btn-delete" title="Cancel Appointment" 
                                                onclick="cancelAppointment('<%= appt.get("id") %>')">
                                            <i class="fas fa-times"></i>
                                        </button>
                                        <% } %>
                                        <% if ("confirmed".equals(status)) { %>
                                        <button class="btn-action btn-edit" title="Mark as Completed" 
                                                onclick="completeAppointment('<%= appt.get("id") %>')">
                                            <i class="fas fa-check-double"></i>
                                        </button>
                                        <% } %>
                                    </div>
                                </td>
                            </tr>
                            <% 
                                }
                            } 
                            %>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>
    </div>

    <!-- Scripts -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        function resetFilters() {
            window.location.href = 'doctor_appointments.jsp';
        }

        function setFilter(filter) {
            const form = document.getElementById('filterForm');
            const filterInput = form.querySelector('input[name="filter"]');
            if (filterInput) {
                filterInput.value = filter;
            }
            form.submit();
        }

        function viewAppointment(id) {
            window.location.href = 'appointment-details.jsp?id=' + id;
        }

        function addPrescription(id, patientName) {
            if (confirm('Create prescription for ' + patientName + '?')) {
                window.location.href = 'add-prescription.jsp?appointment_id=' + id;
            }
        }

        function startVideoCall(id, patientName) {
            if (confirm('Start video consultation with ' + patientName + '?')) {
                // In a real implementation, this would start a video call
                // For now, redirect to a consultation page
                window.location.href = 'video-consultation.jsp?appointment_id=' + id;
            }
        }

        function confirmAppointment(id) {
            if (confirm('Confirm this appointment?')) {
                window.location.href = 'update-appointment.jsp?action=confirm&id=' + id;
            }
        }

        function cancelAppointment(id) {
            if (confirm('Are you sure you want to cancel this appointment?')) {
                window.location.href = 'update-appointment.jsp?action=cancel&id=' + id;
            }
        }

        function completeAppointment(id) {
            if (confirm('Mark this appointment as completed?')) {
                window.location.href = 'update-appointment.jsp?action=complete&id=' + id;
            }
        }

        function exportToCSV() {
            window.location.href = 'export-appointments.jsp?filter=<%= filter %>&search=<%= search %>&status=<%= statusFilter %>&date=<%= dateFilter %>';
        }

        // Responsive table data labels for mobile
        document.addEventListener('DOMContentLoaded', function() {
            const updateTableLabels = () => {
                if (window.innerWidth <= 576) {
                    const headers = document.querySelectorAll('thead th');
                    const cells = document.querySelectorAll('tbody td');
                    
                    headers.forEach((header, index) => {
                        const cellsInColumn = document.querySelectorAll(`tbody td:nth-child(${index + 1})`);
                        cellsInColumn.forEach(cell => {
                            cell.setAttribute('data-label', header.textContent);
                        });
                    });
                } else {
                    const cells = document.querySelectorAll('tbody td');
                    cells.forEach(cell => {
                        cell.removeAttribute('data-label');
                    });
                }
            };
            
            updateTableLabels();
            window.addEventListener('resize', updateTableLabels);
        });
    </script>
</body>
</html>