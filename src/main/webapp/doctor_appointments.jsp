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

    // Build query for appointments with all fields
    StringBuilder query = new StringBuilder(
        "SELECT a.id, a.appointment_date, a.appointment_time, a.status, " +
        "a.consultation_fee, a.payment_status, a.payment_id, " +
        "a.patient_arrived, a.meeting_link, a.reason, a.priority, " +
        "a.cancellation_reason, a.reschedule_reason, a.arrival_time, a.notes, " +
        "a.updated_at, " +
        "p.id AS patient_id, p.name AS patient_name, p.email AS patient_email, " +
        "h.name AS hospital_name  " +
        "FROM appointments a " +
        "JOIN patients p ON a.patient_id = p.id " +
        "JOIN hospitals h ON a.hospital_id = h.id " +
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
        conditions.add("(p.name LIKE ? OR p.email LIKE ? )");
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
        appointment.put("appointment_date", rs.getString("appointment_date"));
        appointment.put("appointment_time", rs.getString("appointment_time"));
        appointment.put("status", rs.getString("status"));
        appointment.put("consultation_fee", rs.getString("consultation_fee") != null ? rs.getString("consultation_fee") : "0.00");
        appointment.put("payment_status", rs.getString("payment_status") != null ? rs.getString("payment_status") : "pending");
        appointment.put("payment_id", rs.getString("payment_id") != null ? rs.getString("payment_id") : "N/A");
        appointment.put("patient_arrived", rs.getString("patient_arrived") != null ? rs.getString("patient_arrived") : "0");
        appointment.put("meeting_link", rs.getString("meeting_link") != null ? rs.getString("meeting_link") : "");
        appointment.put("reason", rs.getString("reason") != null ? rs.getString("reason") : "N/A");
        appointment.put("priority", rs.getString("priority") != null ? rs.getString("priority") : "medium");
        appointment.put("cancellation_reason", rs.getString("cancellation_reason") != null ? rs.getString("cancellation_reason") : "");
        appointment.put("reschedule_reason", rs.getString("reschedule_reason") != null ? rs.getString("reschedule_reason") : "");
        appointment.put("arrival_time", rs.getString("arrival_time") != null ? rs.getString("arrival_time") : "");
        appointment.put("notes", rs.getString("notes") != null ? rs.getString("notes") : "");
        appointment.put("updated_at", rs.getString("updated_at") != null ? rs.getString("updated_at") : "");
        appointment.put("hospital_name", rs.getString("hospital_name"));
        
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
            --primary-color: #2e7d32;
            --primary-dark: #1b5e20;
            --primary-light: #4caf50;
            --secondary-color: #26a69a;
            --info-color: #29b6f6;
            --light-gray: #f8f9fa;
            --medium-gray: #e9ecef;
            --dark-gray: #495057;
            --text-dark: #212529;
            --warning-color: #ffc107;
            --danger-color: #f44336;
            --success-color: #4caf50;
            --card-radius: 16px;
            --shadow: 0 2px 10px rgba(46, 125, 50, 0.08);
            --shadow-lg: 0 4px 20px rgba(46, 125, 50, 0.12);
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

        .dashboard-container {
            display: flex;
            min-height: 100vh;
        }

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

        .main-content {
            flex: 1;
            margin-left: 280px;
            padding: 2rem;
            min-height: 100vh;
        }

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

        .table {
            width: 100%;
            margin-bottom: 0;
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

        .payment-paid { background: #D1FAE5; color: #065F46; }
        .payment-pending { background: #FEF3C7; color: #92400E; }
        .payment-failed { background: #FEE2E2; color: #991B1B; }
        .payment-refunded { background: #E0E7FF; color: #3730A3; }

        .priority-high { color: #DC2626; background: #FEE2E2; padding: 4px 8px; border-radius: 12px; font-size: 0.7rem; font-weight: 600; display: inline-block; }
        .priority-medium { color: #D97706; background: #FEF3C7; padding: 4px 8px; border-radius: 12px; font-size: 0.7rem; font-weight: 600; display: inline-block; }
        .priority-low { color: #059669; background: #D1FAE5; padding: 4px 8px; border-radius: 12px; font-size: 0.7rem; font-weight: 600; display: inline-block; }

        .btn-action {
            padding: 0.5rem 1rem;
            border-radius: 8px;
            border: none;
            display: inline-flex;
            align-items: center;
            gap: 8px;
            transition: var(--transition);
            cursor: pointer;
            font-size: 0.85rem;
            font-weight: 600;
        }

        .btn-view { 
            background: var(--primary-light); 
            color: var(--primary-color);
        }

        .btn-view:hover {
            background: var(--primary-color);
            color: white;
            transform: translateY(-2px);
            box-shadow: var(--shadow);
        }

        .patient-avatar {
            width: 40px;
            height: 40px;
            border-radius: 50%;
            background: linear-gradient(135deg, var(--primary-color), var(--primary-dark));
            display: flex;
            align-items: center;
            justify-content: center;
            color: white;
            font-weight: 600;
            font-size: 0.9rem;
            margin-right: 0.75rem;
        }

        .patient-info {
            display: flex;
            align-items: center;
        }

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

        .info-section {
            margin-bottom: 1.5rem;
            padding: 1rem;
            background: var(--light-gray);
            border-radius: 12px;
            transition: var(--transition);
        }

        .info-section:hover {
            background: white;
            box-shadow: var(--shadow);
        }

        .info-label {
            font-size: 0.7rem;
            text-transform: uppercase;
            letter-spacing: 0.5px;
            font-weight: 700;
            color: var(--primary-color);
            margin-bottom: 0.75rem;
            border-left: 3px solid var(--primary-color);
            padding-left: 10px;
        }

        .info-value {
            font-size: 0.95rem;
            color: var(--text-dark);
            font-weight: 500;
            line-height: 1.6;
        }

        .info-value strong {
            color: var(--primary-dark);
        }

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
            
            .main-content {
                margin-left: 80px;
                padding: 1rem;
            }
            
            .filter-tabs {
                flex-direction: column;
            }
            
            .filter-tab {
                min-width: 100%;
            }
        }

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
    </style>
</head>
<body>
    <div class="dashboard-container">
        <!-- Sidebar -->
        <div class="sidebar">
            <div class="sidebar-header">
                <div class="brand">
                    <div class="">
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
                    <a href="doctorDashboard.jsp" class="nav-link">
                        <i class="fas fa-calendar-check nav-icon"></i>
                        <span class="nav-text">Dashboard</span>
                    </a>
                </li>
                <li class="nav-item">
                    <a href="doctor_appointments.jsp" class="nav-link active">
                        <i class="fas fa-calendar-day nav-icon"></i>
                        <span class="nav-text">My Appointments</span>
                    </a>
                </li>
                <li class="nav-item">
                    <a href="doctor-patients.jsp" class="nav-link">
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
                    <a href="doctor-schedule.jsp" class="nav-link">
                        <i class="fas fa-calendar-alt nav-icon"></i>
                        <span class="nav-text">Schedule</span>
                    </a>
                </li>
                <li class="nav-item">
                    <a href="doctor-profile.jsp" class="nav-link">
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
                    <p><i class="fas fa-user-md me-1"></i> Manage all your patient appointments in one place</p>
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
                        <div class="stat-icon"><i class="fas fa-calendar-alt"></i></div>
                        <div class="stat-numbers">
                            <div class="stat-value"><%= stats.get("upcoming") %></div>
                            <div class="stat-label">Upcoming Appointments</div>
                        </div>
                    </div>
                </div>
                
                <div class="stat-card today">
                    <div class="stat-content">
                        <div class="stat-icon"><i class="fas fa-sun"></i></div>
                        <div class="stat-numbers">
                            <div class="stat-value"><%= stats.get("today") %></div>
                            <div class="stat-label">Today's Appointments</div>
                        </div>
                    </div>
                </div>
                
                <div class="stat-card pending">
                    <div class="stat-content">
                        <div class="stat-icon"><i class="fas fa-clock"></i></div>
                        <div class="stat-numbers">
                            <div class="stat-value"><%= stats.get("pending") %></div>
                            <div class="stat-label">Pending Approval</div>
                        </div>
                    </div>
                </div>
                
                <div class="stat-card completed">
                    <div class="stat-content">
                        <div class="stat-icon"><i class="fas fa-check-circle"></i></div>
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
                    <h3><i class="fas fa-list-alt text-primary"></i> Appointments List 
                        <span class="badge bg-primary ms-2"><%= appointments.size() %></span>
                    </h3>
                    <div class="table-actions">
                        <button class="btn btn-outline-primary btn-sm" onclick="exportToCSV()">
                            <i class="fas fa-download me-1"></i> Export CSV
                        </button>
                    </div>
                </div>
                
                <div class="table-responsive">
                    <table class="table table-hover">
                        <thead>
                            <tr>
                                <th>Patient</th>
                                <th>Date & Time</th>
                                <th>Status</th>
                                <th>Hospital</th>
                                <th>Contact</th>
                                <th>Actions</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% if (appointments.isEmpty()) { %>
                            <tr>
                                <td colspan="6" class="text-center py-4">
                                    <i class="fas fa-calendar-times fa-2x text-muted mb-3"></i>
                                    <h5 class="text-muted">No appointments found</h5>
                                    <p class="text-muted mb-0">Try adjusting your filters or schedule a new appointment</p>
                                </td>
                            </tr>
                            <% } else { 
                                for (Map<String, String> appt : appointments) { 
                                    String initials = appt.get("patient_name").substring(0, Math.min(2, appt.get("patient_name").length())).toUpperCase();
                                    String status = appt.get("status").toLowerCase();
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
                                    
                                    String appointmentDate = "";
                                    try {
                                        Date date = new SimpleDateFormat("yyyy-MM-dd").parse(appt.get("appointment_date"));
                                        appointmentDate = new SimpleDateFormat("EEE, MMM dd, yyyy").format(date);
                                    } catch (Exception e) {
                                        appointmentDate = appt.get("appointment_date");
                                    }
                            %>
                            <tr>
                                <td data-label="Patient">
                                    <div class="patient-info">
                                        <div class="patient-avatar"><%= initials %></div>
                                        <div>
                                            <strong><%= appt.get("patient_name") %></strong>
                                            <div class="small text-muted">ID: <%= appt.get("patient_id") %></div>
                                        </div>
                                    </div>
                                </td>
                                <td data-label="Date & Time">
                                    <div>
                                        <strong><%= appointmentDate %></strong>
                                        <div class="small text-muted"><%= appt.get("appointment_time") != null ? appt.get("appointment_time") : "--:--" %></div>
                                    </div>
                                </td>
                                <td data-label="Status">
                                    <span class="status-badge <%= badgeClass %>">
                                        <i class="<%= icon %> me-1"></i>
                                        <%= appt.get("status") %>
                                    </span>
                                </td>
                                <td data-label="Hospital">
                                    <strong><%= appt.get("hospital_name") %></strong>
                                </td>
                                <td data-label="Contact">
                                    <div><i class="fas fa-envelope me-1"></i> <%= appt.get("patient_email") %></div>
                                    <div class="small text-muted"><i class="fas fa-phone me-1"></i> <%= appt.get("patient_phone") %></div>
                                </td>
                                <td data-label="Actions">
                                    <div class="action-buttons">
                                        <button class="btn-action btn-view" title="View Details" 
                                                onclick='viewAppointmentDetails(
                                                    "<%= appt.get("id") %>",
                                                    "<%= appt.get("patient_id") %>",
                                                    "<%= appt.get("patient_name").replace("\"", "\\\"") %>",
                                                    "<%= appt.get("patient_email") %>",
                                                    "<%= appt.get("patient_phone") != null ? appt.get("patient_phone").replace("\"", "\\\"") : "Not provided" %>",
                                                    "<%= appt.get("patient_dob") %>",
                                                    "<%= appt.get("patient_gender") %>",
                                                    "<%= appointmentDate %>",
                                                    "<%= appt.get("appointment_time") != null ? appt.get("appointment_time") : "--:--" %>",
                                                    "<%= appt.get("status") %>",
                                                    "<%= appt.get("hospital_name") %>",
                                                    "<%= appt.get("hospital_address") != null ? appt.get("hospital_address").replace("\"", "\\\"") : "" %>",
                                                    "<%= appt.get("consultation_fee") %>",
                                                    "<%= appt.get("payment_status") %>",
                                                    "<%= appt.get("payment_id") %>",
                                                    "<%= appt.get("patient_arrived") %>",
                                                    "<%= appt.get("meeting_link") != null ? appt.get("meeting_link").replace("\"", "\\\"") : "" %>",
                                                    "<%= appt.get("reason").replace("\"", "\\\"") %>",
                                                    "<%= appt.get("priority") %>",
                                                    "<%= appt.get("cancellation_reason") != null ? appt.get("cancellation_reason").replace("\"", "\\\"") : "" %>",
                                                    "<%= appt.get("reschedule_reason") != null ? appt.get("reschedule_reason").replace("\"", "\\\"") : "" %>",
                                                    "<%= appt.get("arrival_time") %>",
                                                    "<%= appt.get("notes") != null ? appt.get("notes").replace("\"", "\\\"") : "" %>",
                                                    "<%= appt.get("updated_at") %>"
                                                )'>
                                            <i class="fas fa-eye me-1"></i> View Details
                                        </button>
                                    </div>
                                </td>
                            </tr>
                            <% } 
                            } %>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>
    </div>

    <!-- Appointment Details Modal -->
    <div class="modal fade" id="appointmentDetailsModal" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered modal-xl">
            <div class="modal-content">
                <div class="modal-header">
                    <h5 class="modal-title">
                        <i class="fas fa-calendar-check me-2"></i>Complete Appointment Details
                    </h5>
                    <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>
                <div class="modal-body" id="modalBodyContent">
                    <div class="text-center py-4">
                        <div class="spinner-border text-primary" role="status">
                            <span class="visually-hidden">Loading...</span>
                        </div>
                        <p class="mt-2">Loading appointment details...</p>
                    </div>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">
                        <i class="fas fa-times me-1"></i> Close
                    </button>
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

        function viewAppointmentDetails(
            appointmentId, patientId, patientName, patientEmail, patientPhone, patientDob, patientGender,
            appointmentDate, appointmentTime, status, hospitalName, hospitalAddress,
            consultationFee, paymentStatus, paymentId, patientArrived, meetingLink,
            reason, priority, cancellationReason, rescheduleReason, arrivalTime, notes, updatedAt
        ) {
            var formattedDateTime = appointmentDate + " at " + appointmentTime;
            
            // Status badge
            var statusBadgeClass = 'status-pending';
            var statusIcon = 'fa-clock';
            var statusText = status.charAt(0).toUpperCase() + status.slice(1);
            switch(status.toLowerCase()) {
                case 'confirmed': statusBadgeClass = 'status-confirmed'; statusIcon = 'fa-check-circle'; break;
                case 'completed': statusBadgeClass = 'status-completed'; statusIcon = 'fa-check-double'; break;
                case 'cancelled': statusBadgeClass = 'status-cancelled'; statusIcon = 'fa-times-circle'; break;
            }
            
            // Payment status badge
            var paymentBadgeClass = 'payment-pending';
            var paymentIcon = 'fa-clock';
            var paymentText = paymentStatus.charAt(0).toUpperCase() + paymentStatus.slice(1);
            switch(paymentStatus.toLowerCase()) {
                case 'paid': paymentBadgeClass = 'payment-paid'; paymentIcon = 'fa-check-circle'; break;
                case 'failed': paymentBadgeClass = 'payment-failed'; paymentIcon = 'fa-exclamation-triangle'; break;
                case 'refunded': paymentBadgeClass = 'payment-refunded'; paymentIcon = 'fa-undo'; break;
            }
            
            // Priority badge
            var priorityClass = 'priority-medium';
            var priorityIcon = 'fa-chart-line';
            switch(priority.toLowerCase()) {
                case 'high': priorityClass = 'priority-high'; priorityIcon = 'fa-arrow-up'; break;
                case 'low': priorityClass = 'priority-low'; priorityIcon = 'fa-arrow-down'; break;
            }
            
            // Patient arrived status
            var arrivedStatus = patientArrived === '1' ? 
                '<span class="badge bg-success"><i class="fas fa-check-circle me-1"></i>Arrived</span>' : 
                '<span class="badge bg-warning"><i class="fas fa-clock me-1"></i>Not Arrived</span>';
            
            // Meeting link
            var meetingLinkHtml = meetingLink && meetingLink !== '' ? 
                '<a href="' + meetingLink + '" target="_blank" class="btn btn-sm btn-info mt-1"><i class="fas fa-video me-1"></i>Join Meeting</a>' : 
                '<span class="text-muted">Not available</span>';
            
            var currentDate = new Date();
            var formattedCurrentDate = currentDate.toLocaleDateString('en-US', { weekday: 'long', year: 'numeric', month: 'long', day: 'numeric' });
            var formattedCurrentTime = currentDate.toLocaleTimeString('en-US', { hour: '2-digit', minute: '2-digit' });
            
            var modalContent = `
                <div class="row">
                    <div class="col-md-6">
                        <div class="info-section">
                            <div class="info-label"><i class="fas fa-user me-2"></i>PATIENT INFORMATION</div>
                            <div class="info-value">
                                <strong>Name:</strong> ` + patientName + `<br>
                                <strong>Patient ID:</strong> ` + patientId + `<br>
                                <strong>Email:</strong> ` + patientEmail + `<br>
                                <strong>Phone:</strong> ` + patientPhone + `<br>
                                ` + (patientDob ? '<strong>Date of Birth:</strong> ' + patientDob + '<br>' : '') + `
                                ` + (patientGender ? '<strong>Gender:</strong> ' + patientGender + '<br>' : '') + `
                                <strong>Arrival Status:</strong> ` + arrivedStatus + `
                            </div>
                        </div>
                    </div>
                    <div class="col-md-6">
                        <div class="info-section">
                            <div class="info-label"><i class="fas fa-calendar-alt me-2"></i>APPOINTMENT DETAILS</div>
                            <div class="info-value">
                                <strong>Appointment ID:</strong> #` + appointmentId + `<br>
                                <strong>Date & Time:</strong> ` + formattedDateTime + `<br>
                                <strong>Hospital:</strong> ` + hospitalName + `<br>
                                <strong>Hospital Address:</strong> ` + (hospitalAddress || 'Not specified') + `<br>
                                <strong>Status:</strong> 
                                    <span class="status-badge ` + statusBadgeClass + `" style="display: inline-block; margin-top: 5px;">
                                        <i class="fas ` + statusIcon + ` me-1"></i> ` + statusText + `
                                    </span><br>
                                <strong>Priority:</strong> 
                                    <span class="` + priorityClass + `" style="display: inline-block; margin-top: 5px;">
                                        <i class="fas ` + priorityIcon + ` me-1"></i> ` + priority.toUpperCase() + `
                                    </span>
                            </div>
                        </div>
                    </div>
                </div>
                
                <div class="row">
                    <div class="col-md-6">
                        <div class="info-section">
                            <div class="info-label"><i class="fas fa-money-bill-wave me-2"></i>PAYMENT INFORMATION</div>
                            <div class="info-value">
                                <strong>Consultation Fee:</strong> $` + consultationFee + `<br>
                                <strong>Payment Status:</strong> 
                                    <span class="status-badge ` + paymentBadgeClass + `" style="display: inline-block;">
                                        <i class="fas ` + paymentIcon + ` me-1"></i> ` + paymentText + `
                                    </span><br>
                                <strong>Payment ID:</strong> ` + paymentId + `
                            </div>
                        </div>
                    </div>
                    <div class="col-md-6">
                        <div class="info-section">
                            <div class="info-label"><i class="fas fa-video me-2"></i>CONSULTATION LINK</div>
                            <div class="info-value">
                                ` + meetingLinkHtml + `
                            </div>
                        </div>
                    </div>
                </div>
                
                <div class="row">
                    <div class="col-md-6">
                        <div class="info-section">
                            <div class="info-label"><i class="fas fa-stethoscope me-2"></i>DOCTOR INFORMATION</div>
                            <div class="info-value">
                                <strong>Doctor:</strong> Dr. <%= doctorName %><br>
                                <strong>Specialty:</strong> <%= doctorSpecialty %><br>
                                <strong>Hospital:</strong> <%= hospitalName %>
                            </div>
                        </div>
                    </div>
                    <div class="col-md-6">
                        <div class="info-section">
                            <div class="info-label"><i class="fas fa-clock me-2"></i>VIEWING INFORMATION</div>
                            <div class="info-value">
                                <strong>Viewed On:</strong> ` + formattedCurrentDate + `<br>
                                <strong>Viewed At:</strong> ` + formattedCurrentTime + `<br>
                                <strong>Last Updated:</strong> ` + (updatedAt || 'N/A') + `
                            </div>
                        </div>
                    </div>
                </div>
                
                <div class="info-section">
                    <div class="info-label"><i class="fas fa-comment-medical me-2"></i>APPOINTMENT REASON & NOTES</div>
                    <div class="info-value">
                        <strong>Reason for Visit:</strong><br>
                        <p class="mb-2">` + reason + `</p>
                        ` + (notes ? '<strong>Doctor\'s Notes:</strong><br><p class="mb-2">' + notes + '</p>' : '') + `
                        ` + (cancellationReason ? '<strong>Cancellation Reason:</strong><br><p class="mb-2 text-danger">' + cancellationReason + '</p>' : '') + `
                        ` + (rescheduleReason ? '<strong>Reschedule Reason:</strong><br><p class="mb-2 text-warning">' + rescheduleReason + '</p>' : '') + `
                        ` + (arrivalTime ? '<strong>Arrival Time:</strong><br><p class="mb-2">' + arrivalTime + '</p>' : '') + `
                    </div>
                </div>
            `;
            
            document.getElementById('modalBodyContent').innerHTML = modalContent;
            var modal = new bootstrap.Modal(document.getElementById('appointmentDetailsModal'));
            modal.show();
        }

        function exportToCSV() {
            alert('Exporting to CSV - This would generate a CSV file with all appointment data');
        }

        document.addEventListener('DOMContentLoaded', function() {
            var headers = document.querySelectorAll('thead th');
            if (window.innerWidth <= 576) {
                for (var i = 0; i < headers.length; i++) {
                    var cells = document.querySelectorAll('tbody td:nth-child(' + (i + 1) + ')');
                    for (var j = 0; j < cells.length; j++) {
                        cells[j].setAttribute('data-label', headers[i].textContent);
                    }
                }
            }
        });
    </script>
</body>
</html>