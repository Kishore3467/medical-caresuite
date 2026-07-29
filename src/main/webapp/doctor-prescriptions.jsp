<%@ page language="java" contentType="text/html; charset=UTF-8" %>
<%@ page import="java.sql.*, java.util.*, java.text.*, java.math.*" %>
<%@ page import="javax.servlet.http.HttpSession" %>

<%
// Validate doctor login
if(session == null || session.getAttribute("user_id") == null || !"doctor".equals(session.getAttribute("role"))) {
    response.sendRedirect("login.jsp");
    return;
}

int doctorId = 0;
int userId = 0;
String doctorName = "";
String doctorSpecialty = "";
String hospitalName = "";
String hospitalContact = "";
String errorMessage = null;

// Prescription stats
int totalPrescriptions = 0;
int todayPrescriptions = 0;
int weekPrescriptions = 0;
int monthPrescriptions = 0;

Connection conn = null;
PreparedStatement ps = null;
ResultSet rs = null;

List<Map<String, Object>> prescriptions = new ArrayList<>();
SimpleDateFormat dateFormat = new SimpleDateFormat("yyyy-MM-dd");
SimpleDateFormat displayFormat = new SimpleDateFormat("MMM dd, yyyy hh:mm a");

try {
    userId = (int) session.getAttribute("user_id");
} catch (Exception e) {
    response.sendRedirect("login.jsp");
    return;
}

try {
    Class.forName("com.mysql.cj.jdbc.Driver");
    conn = DriverManager.getConnection(
        "jdbc:mysql://findmyflat-db-poc.mysql.database.azure.com:3306/mediconnect" +
        "?useSSL=true&requireSSL=true&verifyServerCertificate=false&allowPublicKeyRetrieval=true",
        "fmfadmin",
        "@Azure#2025Db!"
    );

    // Get doctor info with hospital details
    ps = conn.prepareStatement(
        "SELECT d.id, d.name, d.specialization, d.license_number, " +
        "h.name AS hospital_name, h.phone AS hospital_phone, h.location AS hospital_address " +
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
        hospitalContact = rs.getString("hospital_phone") + " | " + rs.getString("hospital_address");
    }
    rs.close();
    ps.close();

    if (doctorId > 0) {
        // Get prescription statistics for this doctor
        String today = dateFormat.format(new java.util.Date());
        
        Calendar cal = Calendar.getInstance();
        cal.add(Calendar.DATE, -7);
        String weekAgo = dateFormat.format(cal.getTime());
        
        cal = Calendar.getInstance();
        cal.add(Calendar.MONTH, -1);
        String monthAgo = dateFormat.format(cal.getTime());

        String statsSql = 
            "SELECT " +
            "COUNT(*) AS total, " +
            "COUNT(CASE WHEN DATE(p.created_at) = ? THEN 1 END) AS today_count, " +
            "COUNT(CASE WHEN p.created_at >= ? THEN 1 END) AS week_count, " +
            "COUNT(CASE WHEN p.created_at >= ? THEN 1 END) AS month_count " +
            "FROM prescriptions p " +
            "WHERE p.doctor_id = ?";
        
        ps = conn.prepareStatement(statsSql);
        ps.setString(1, today);
        ps.setString(2, weekAgo);
        ps.setString(3, monthAgo);
        ps.setInt(4, doctorId);
        rs = ps.executeQuery();

        if (rs.next()) {
            totalPrescriptions = rs.getInt("total");
            todayPrescriptions = rs.getInt("today_count");
            weekPrescriptions = rs.getInt("week_count");
            monthPrescriptions = rs.getInt("month_count");
        }
        rs.close();
        ps.close();

        // Fetch prescription details for this doctor only
        String prescriptionSql = 
            "SELECT p.*, " +
            "pt.name AS patient_name, pt.gender AS patient_gender, pt.age AS patient_age, " +
            "pt.contact AS patient_contact, pt.email AS patient_email, pt.blood_group, " +
            "d.name AS doctor_name, d.specialization, d.license_number, " +
            "a.appointment_date, a.appointment_time " +
            "FROM prescriptions p " +
            "JOIN patients pt ON p.patient_id = pt.id " +
            "JOIN doctors d ON p.doctor_id = d.id " +
            "JOIN appointments a ON p.appointment_id = a.id " +
            "WHERE p.doctor_id = ? " +
            "ORDER BY p.created_at DESC";

        ps = conn.prepareStatement(prescriptionSql);
        ps.setInt(1, doctorId);
        rs = ps.executeQuery();

        while (rs.next()) {
            Map<String, Object> prescription = new HashMap<>();
            prescription.put("id", rs.getInt("id"));
            prescription.put("appointment_id", rs.getInt("appointment_id"));
            prescription.put("created_at", rs.getTimestamp("created_at"));
            prescription.put("prescription", rs.getString("prescription"));
            prescription.put("blood_pressure", rs.getString("blood_pressure"));
            prescription.put("sugar_level", rs.getString("sugar_level"));
            prescription.put("weight", rs.getBigDecimal("weight"));
            prescription.put("height", rs.getBigDecimal("height"));
            prescription.put("bmi", rs.getBigDecimal("bmi"));
            prescription.put("patient_id", rs.getInt("patient_id"));
            prescription.put("patient_name", rs.getString("patient_name"));
            prescription.put("patient_gender", rs.getString("patient_gender"));
            prescription.put("patient_age", rs.getInt("patient_age"));
            prescription.put("patient_contact", rs.getString("patient_contact"));
            prescription.put("patient_email", rs.getString("patient_email"));
            prescription.put("blood_group", rs.getString("blood_group"));
            prescription.put("doctor_name", rs.getString("doctor_name"));
            prescription.put("specialization", rs.getString("specialization"));
            prescription.put("license_number", rs.getString("license_number"));
            prescription.put("appointment_date", rs.getDate("appointment_date"));
            prescription.put("appointment_time", rs.getTime("appointment_time"));
            
            prescriptions.add(prescription);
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

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>My Prescriptions | Doctor Dashboard</title>
    
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <script src="https://cdnjs.cloudflare.com/ajax/libs/html2canvas/1.4.1/html2canvas.min.js"></script>
    <script src="https://cdnjs.cloudflare.com/ajax/libs/jspdf/2.5.1/jspdf.umd.min.js"></script>
    <script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
    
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

        .stats-cards {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(240px, 1fr));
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

        .stat-card.total { border-top-color: var(--primary-color); }
        .stat-card.today { border-top-color: var(--info-color); }
        .stat-card.week { border-top-color: var(--warning-color); }
        .stat-card.month { border-top-color: #8B5CF6; }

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

        .stat-card.total .stat-icon { background: var(--primary-light); color: var(--primary-color); }
        .stat-card.today .stat-icon { background: #DBEAFE; color: var(--info-color); }
        .stat-card.week .stat-icon { background: #FEF3C7; color: var(--warning-color); }
        .stat-card.month .stat-icon { background: #EDE9FE; color: #8B5CF6; }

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
            flex-shrink: 0;
        }

        .patient-info {
            display: flex;
            align-items: center;
        }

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
        .btn-print { background: #FEF3C7; color: #D97706; }
        .btn-download { background: #E0F2FE; color: #0284C7; }

        .btn-action:hover {
            transform: translateY(-2px);
            box-shadow: var(--shadow);
        }

        .badge-status {
            padding: 0.35rem 0.75rem;
            border-radius: 20px;
            font-size: 0.75rem;
            font-weight: 600;
        }

        .badge-recent { background: rgba(16, 185, 129, 0.15); color: #065F46; }
        .badge-today { background: rgba(59, 130, 246, 0.15); color: #1E40AF; }
        .badge-older { background: rgba(107, 114, 128, 0.15); color: #374151; }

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

        /* Prescription Template Styles */
        .prescription-wrapper {
            font-family: Arial, sans-serif;
        }
        
        .prescription-header {
            background: linear-gradient(135deg, #2e7d32, #1b5e20);
            color: white;
            padding: 25px 30px;
        }
        
        .prescription-body {
            padding: 30px;
            border: 2px solid #2e7d32;
            border-top: none;
        }
        
        .info-card {
            background: #e8f5e9;
            padding: 15px;
            border-radius: 8px;
            border-left: 4px solid #2e7d32;
            margin-bottom: 20px;
        }
        
        .vitals-section {
            background: #fff8e1;
            padding: 20px;
            border-radius: 8px;
            border: 2px solid #ffa000;
            margin-bottom: 20px;
        }
        
        .prescription-text {
            border: 2px solid #2e7d32;
            border-top: none;
            padding: 20px;
            min-height: 150px;
            background: #fafafa;
            border-radius: 0 0 8px 8px;
        }
        
        .prescription-text pre {
            white-space: pre-wrap;
            font-family: monospace;
            font-size: 1rem;
            margin: 0;
        }

        @media print {
            .no-print, .sidebar, .top-header, .stats-cards, .filter-bar, .table-container .table-header, .table-actions, .action-buttons, .modal-footer, .btn-close {
                display: none !important;
            }
            .modal-dialog {
                margin: 0 !important;
                max-width: 100% !important;
            }
            .modal-content {
                border: none !important;
            }
            .modal-body {
                padding: 0 !important;
            }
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
        }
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
                    <a href="doctor_appointments.jsp" class="nav-link">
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
                    <a href="doctor-prescriptions.jsp" class="nav-link active">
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
            <div class="top-header">
                <div class="welcome-section">
                    <h1><i class="fas fa-prescription-bottle-medical me-2 text-primary"></i>My Prescriptions</h1>
                    <p><i class="fas fa-user-md me-1"></i> Manage all prescriptions written by you</p>
                </div>
                <div class="header-actions">
                    <button class="btn btn-outline-secondary" onclick="window.location.reload()">
                        <i class="fas fa-sync-alt"></i> Refresh
                    </button>
                    <button class="btn btn-primary" onclick="window.location.href='add-prescription.jsp'">
                        <i class="fas fa-plus-circle"></i> New Prescription
                    </button>
                </div>
            </div>

            <% if (errorMessage != null) { %>
                <div class="alert alert-danger alert-dismissible fade show" role="alert">
                    <i class="fas fa-exclamation-triangle me-2"></i>
                    <%= errorMessage %>
                    <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                </div>
            <% } %>

            <!-- Statistics Cards -->
            <div class="stats-cards">
                <div class="stat-card total">
                    <div class="stat-content">
                        <div class="stat-icon"><i class="fas fa-prescription-bottle-alt"></i></div>
                        <div class="stat-numbers">
                            <div class="stat-value"><%= totalPrescriptions %></div>
                            <div class="stat-label">Total Prescriptions</div>
                        </div>
                    </div>
                </div>
                <div class="stat-card today">
                    <div class="stat-content">
                        <div class="stat-icon"><i class="fas fa-calendar-day"></i></div>
                        <div class="stat-numbers">
                            <div class="stat-value"><%= todayPrescriptions %></div>
                            <div class="stat-label">Today</div>
                        </div>
                    </div>
                </div>
                <div class="stat-card week">
                    <div class="stat-content">
                        <div class="stat-icon"><i class="fas fa-calendar-week"></i></div>
                        <div class="stat-numbers">
                            <div class="stat-value"><%= weekPrescriptions %></div>
                            <div class="stat-label">This Week</div>
                        </div>
                    </div>
                </div>
                <div class="stat-card month">
                    <div class="stat-content">
                        <div class="stat-icon"><i class="fas fa-calendar"></i></div>
                        <div class="stat-numbers">
                            <div class="stat-value"><%= monthPrescriptions %></div>
                            <div class="stat-label">This Month</div>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Filter Bar -->
            <div class="filter-bar">
                <div class="filter-group">
                    <label><i class="fas fa-search me-1"></i> Search Patient</label>
                    <input type="text" class="filter-input" id="searchInput" placeholder="Search by patient name...">
                </div>
                <div class="filter-group">
                    <label><i class="fas fa-filter me-1"></i> Date Range</label>
                    <select class="filter-select" id="dateFilter">
                        <option value="">All Dates</option>
                        <option value="today">Today</option>
                        <option value="week">This Week</option>
                        <option value="month">This Month</option>
                    </select>
                </div>
                <div class="filter-group">
                    <label><i class="fas fa-sort me-1"></i> Sort By</label>
                    <select class="filter-select" id="sortFilter">
                        <option value="newest">Newest First</option>
                        <option value="oldest">Oldest First</option>
                        <option value="patient">Patient Name A-Z</option>
                    </select>
                </div>
                <div class="filter-actions">
                    <button type="button" class="btn btn-primary" onclick="applyFilters()">
                        <i class="fas fa-filter me-1"></i> Apply Filters
                    </button>
                    <button type="button" class="btn btn-outline-secondary" onclick="resetFilters()">
                        <i class="fas fa-redo me-1"></i> Reset
                    </button>
                </div>
            </div>

            <!-- Prescriptions Table -->
            <div class="table-container">
                <div class="table-header">
                    <h3><i class="fas fa-list-alt text-primary"></i> Prescriptions List 
                        <span class="badge bg-primary ms-2"><%= prescriptions.size() %></span>
                    </h3>
                    <div class="table-actions">
                        <% if (!prescriptions.isEmpty()) { %>
                        <button class="btn btn-outline-primary btn-sm" onclick="exportToCSV()">
                            <i class="fas fa-download me-1"></i> Export CSV
                        </button>
                        <% } %>
                    </div>
                </div>
                
                <div class="table-responsive">
                    <table class="table table-hover" id="prescriptionsTable">
                        <thead>
                            <tr><th>Patient</th><th>Prescription Date</th><th>Appointment</th><th>Vital Signs</th><th>Prescription</th><th>Actions</th></tr>
                        </thead>
                        <tbody id="prescriptionTableBody">
                            <% if (prescriptions.isEmpty()) { %>
                            <tr><td colspan="6" class="text-center py-5">
                                <i class="fas fa-prescription-bottle-alt fa-3x text-muted mb-3"></i>
                                <h4>No Prescriptions Found</h4>
                                <a href="add-prescription.jsp" class="btn btn-primary mt-3">Write First Prescription</a>
                            </td></tr>
                            <% } else { 
                                for (Map<String, Object> prescription : prescriptions) { 
                                    String patientName = (String) prescription.get("patient_name");
                                    String initials = patientName.substring(0, 1).toUpperCase();
                                    if (patientName.contains(" ")) initials += patientName.split(" ")[1].substring(0, 1).toUpperCase();
                                    
                                    java.util.Date createdAt = (java.util.Date) prescription.get("created_at");
                                    String formattedDate = displayFormat.format(createdAt);
                                    
                                    String appointmentDate = "", appointmentTime = "";
                                    try {
                                        java.util.Date date = (java.util.Date) prescription.get("appointment_date");
                                        appointmentDate = new SimpleDateFormat("MMM dd, yyyy").format(date);
                                        appointmentTime = prescription.get("appointment_time").toString();
                                    } catch(Exception e) {}
                                    
                                    String bp = (String) prescription.get("blood_pressure");
                                    String sugar = (String) prescription.get("sugar_level");
                                    BigDecimal weight = (BigDecimal) prescription.get("weight");
                                    String prescriptionText = (String) prescription.get("prescription");
                                    String preview = prescriptionText != null && prescriptionText.length() > 80 ? 
                                        prescriptionText.substring(0, 77) + "..." : (prescriptionText != null ? prescriptionText : "");
                            %>
                            <tr class="prescription-row" data-id="<%= prescription.get("id") %>" data-patient="<%= patientName.toLowerCase() %>" data-date="<%= dateFormat.format(createdAt) %>">
                                <td data-label="Patient">
                                    <div class="patient-info">
                                        <div class="patient-avatar"><%= initials %></div>
                                        <div><div class="fw-bold"><%= patientName %></div>
                                        <div class="small text-muted"><%= prescription.get("patient_age") %> yrs • <%= prescription.get("patient_gender") %></div></div>
                                    </div>
                                </td>
                                <td data-label="Date"><div><%= formattedDate %></div></td>
                                <td data-label="Appointment"><div class="small"><%= appointmentDate %><br><%= appointmentTime %></div></td>
                                <td data-label="Vital Signs">
                                    <div class="small">
                                        <%= bp != null ? "BP: " + bp + "<br>" : "" %>
                                        <%= sugar != null ? "Sugar: " + sugar + "<br>" : "" %>
                                        <%= weight != null ? "Weight: " + weight + " kg" : "" %>
                                    </div>
                                </td>
                                <td data-label="Prescription"><div class="prescription-preview"><%= preview %></div></td>
                                <td data-label="Actions">
                                    <div class="action-buttons">
                                        <button class="btn-action btn-view" title="View Details" onclick="showPrescriptionModal(<%= prescription.get("id") %>)"><i class="fas fa-eye"></i></button>
                                        <button class="btn-action btn-print" title="Print Prescription" onclick="printPrescriptionById(<%= prescription.get("id") %>)"><i class="fas fa-print"></i></button>
                                        <button class="btn-action btn-download" title="Download PDF" onclick="downloadPrescriptionById(<%= prescription.get("id") %>)"><i class="fas fa-download"></i></button>
                                    </div>
                                </td>
                            </tr>
                            <% } } %>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>
    </div>

    <!-- Prescription Modal -->
    <div class="modal fade" id="prescriptionModal" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered modal-xl">
            <div class="modal-content">
                <div class="modal-header border-bottom-0 no-print">
                    <h5 class="modal-title"><i class="fas fa-file-medical-alt me-2"></i>Patient Medical Record</h5>
                    <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
                </div>
                <div class="modal-body p-0" id="modalBodyContent">
                    <div class="text-center p-5"><div class="spinner-border text-primary"></div><p class="mt-2">Loading...</p></div>
                </div>
                <div class="modal-footer border-top-0 no-print">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal"><i class="fas fa-times me-1"></i> Close</button>
                    <button type="button" class="btn btn-success" onclick="printPrescription()"><i class="fas fa-print me-1"></i> Print Record</button>
                    <button type="button" class="btn btn-primary" onclick="downloadPrescription()"><i class="fas fa-download me-1"></i> Download PDF</button>
                </div>
            </div>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        var currentPrescriptionData = null;
        var prescriptionsData = <%= new com.google.gson.Gson().toJson(prescriptions) %>;
        
        function applyFilters() {
            var searchTerm = document.getElementById('searchInput').value.toLowerCase();
            var dateFilter = document.getElementById('dateFilter').value;
            var sortFilter = document.getElementById('sortFilter').value;
            var rows = document.querySelectorAll('.prescription-row');
            var filteredRows = [];
            
            rows.forEach(function(row) {
                var patient = row.getAttribute('data-patient');
                var date = row.getAttribute('data-date');
                var dateMatch = true;
                var today = new Date().toISOString().split('T')[0];
                var rowDate = new Date(date);
                var weekAgo = new Date(); weekAgo.setDate(weekAgo.getDate() - 7);
                var monthAgo = new Date(); monthAgo.setMonth(monthAgo.getMonth() - 1);
                if (dateFilter === 'today') dateMatch = date === today;
                else if (dateFilter === 'week') dateMatch = rowDate >= weekAgo;
                else if (dateFilter === 'month') dateMatch = rowDate >= monthAgo;
                if (dateMatch && (!searchTerm || patient.includes(searchTerm))) {
                    filteredRows.push(row);
                    row.style.display = '';
                } else row.style.display = 'none';
            });
            
            filteredRows.sort(function(a, b) {
                var aDate = new Date(a.getAttribute('data-date'));
                var bDate = new Date(b.getAttribute('data-date'));
                var aPatient = a.querySelector('.fw-bold').textContent.toLowerCase();
                var bPatient = b.querySelector('.fw-bold').textContent.toLowerCase();
                if (sortFilter === 'newest') return bDate - aDate;
                if (sortFilter === 'oldest') return aDate - bDate;
                if (sortFilter === 'patient') return aPatient.localeCompare(bPatient);
                return 0;
            });
            filteredRows.forEach(function(row) { document.getElementById('prescriptionTableBody').appendChild(row); });
        }
        
        function resetFilters() {
            document.getElementById('searchInput').value = '';
            document.getElementById('dateFilter').value = '';
            document.getElementById('sortFilter').value = 'newest';
            document.querySelectorAll('.prescription-row').forEach(function(row) { row.style.display = ''; });
        }
        
        function showPrescriptionModal(prescriptionId) {
            var prescription = prescriptionsData.find(function(p) { return p.id == prescriptionId; });
            if (prescription) {
                currentPrescriptionData = prescription;
                renderPrescriptionModal(prescription);
                new bootstrap.Modal(document.getElementById('prescriptionModal')).show();
            } else alert('Prescription not found');
        }
        
        function renderPrescriptionModal(p) {
            var createdDate = new Date(p.created_at);
            var validUntil = new Date(createdDate); validUntil.setDate(validUntil.getDate() + 30);
            var bmiCategory = '';
            if (p.bmi) { var bmiVal = parseFloat(p.bmi); if (bmiVal < 18.5) bmiCategory = 'Underweight'; else if (bmiVal < 25) bmiCategory = 'Normal'; else if (bmiVal < 30) bmiCategory = 'Overweight'; else bmiCategory = 'Obese'; }
            
            var html = '<div class="prescription-wrapper">' +
                '<div class="prescription-header"><div class="row align-items-center"><div class="col-md-2 text-center"><div style="background:white;width:70px;height:70px;border-radius:50%;display:flex;align-items:center;justify-content:center;margin:0 auto;"><i class="fas fa-hospital" style="font-size:1.8rem;color:#2e7d32;"></i></div></div>' +
                '<div class="col-md-8 text-center"><h2 style="margin-bottom:5px;"><%= hospitalName %></h2><p style="margin-bottom:0;opacity:0.9;"><%= hospitalContact %></p></div>' +
                '<div class="col-md-2 text-center"><div style="background:rgba(255,255,255,0.2);padding:10px;border-radius:8px;"><span style="font-size:2rem;font-weight:bold;">Rx</span></div></div></div></div>' +
                
                '<div class="prescription-body"><div class="row mb-4"><div class="col-md-6"><div class="info-card"><h5 style="color:#2e7d32;"><i class="fas fa-user-injured me-2"></i>PATIENT INFORMATION</h5>' +
                '<table style="width:100%"><tr><td style="width:40%;font-weight:600;">Name:</td><td>' + (p.patient_name || '-') + '</td></tr>' +
                '<tr><td style="font-weight:600;">Age & Gender:</td><td>' + (p.patient_age || '-') + ' years, ' + (p.patient_gender || '-') + '</td></tr>' +
                '<tr><td style="font-weight:600;">Blood Group:</td><td>' + (p.blood_group || '-') + '</td></tr></table></div></div>' +
                
                '<div class="col-md-6"><div class="info-card" style="background:#f3e5f5;border-left-color:#8e24aa;"><h5 style="color:#8e24aa;"><i class="fas fa-user-md me-2"></i>PRESCRIBING DOCTOR</h5>' +
                '<table style="width:100%"><tr><td style="width:40%;font-weight:600;">Name:</td><td>Dr. ' + (p.doctor_name || '<%= doctorName %>') + '</td></tr>' +
                '<tr><td style="font-weight:600;">Specialty:</td><td>' + (p.specialization || '<%= doctorSpecialty %>') + '</td></tr>' +
                '<tr><td style="font-weight:600;">License No:</td><td>' + (p.license_number || '-') + '</td></tr></table></div></div></div>' +
                
                '<div class="vitals-section"><h5 style="color:#ff6f00;"><i class="fas fa-heartbeat me-2"></i>VITAL SIGNS & MEASUREMENTS</h5>' +
                '<div class="row"><div class="col-md-3 mb-2"><div style="background:white;padding:10px;border-radius:8px;text-align:center;"><h6>Age</h6><div style="font-size:1.3rem;font-weight:600;">' + (p.patient_age || '-') + '</div><small>Years</small></div></div>' +
                '<div class="col-md-3 mb-2"><div style="background:white;padding:10px;border-radius:8px;text-align:center;"><h6>Weight</h6><div style="font-size:1.3rem;font-weight:600;">' + (p.weight ? p.weight + ' kg' : '-') + '</div></div></div>' +
                '<div class="col-md-3 mb-2"><div style="background:white;padding:10px;border-radius:8px;text-align:center;"><h6>Height</h6><div style="font-size:1.3rem;font-weight:600;">' + (p.height ? p.height + ' cm' : '-') + '</div></div></div>' +
                '<div class="col-md-3 mb-2"><div style="background:white;padding:10px;border-radius:8px;text-align:center;"><h6>BMI</h6><div style="font-size:1.3rem;font-weight:600;">' + (p.bmi || '-') + '</div><small>' + bmiCategory + '</small></div></div></div>' +
                '<div class="row mt-2"><div class="col-md-6"><div style="background:#ffebee;padding:10px;border-radius:8px;text-align:center;"><h6>Blood Pressure</h6><div style="font-size:1.2rem;font-weight:600;color:#d32f2f;">' + (p.blood_pressure || '-') + '</div><small>mmHg</small></div></div>' +
                '<div class="col-md-6"><div style="background:#e0f2f1;padding:10px;border-radius:8px;text-align:center;"><h6>Blood Sugar</h6><div style="font-size:1.2rem;font-weight:600;color:#00796b;">' + (p.sugar_level || '-') + '</div><small>mg/dL</small></div></div></div></div>' +
                
                '<div style="background:#fff3e0;padding:15px;border-radius:8px;margin-bottom:20px;text-align:center;"><div class="row"><div class="col-md-4"><strong>Date Issued:</strong><br>' + createdDate.toLocaleDateString() + '</div>' +
                '<div class="col-md-4"><strong>Prescription ID:</strong><br>PR' + String(p.id).padStart(4,'0') + '</div>' +
                '<div class="col-md-4"><strong>Valid Until:</strong><br>' + validUntil.toLocaleDateString() + '</div></div></div>' +
                
                '<div><div style="background:#2e7d32;color:white;padding:10px 15px;border-radius:8px 8px 0 0;"><h5 style="margin-bottom:0;"><i class="fas fa-prescription me-2"></i>MEDICAL PRESCRIPTION</h5></div>' +
                '<div class="prescription-text"><pre>' + (p.prescription || 'No prescription details available.') + '</pre></div></div>' +
                
                '<div class="row mt-4"><div class="col-md-7"><div style="background:#e8f5e8;padding:15px;border-radius:8px;border-left:4px solid #4caf50;"><h6 style="color:#2e7d32;">IMPORTANT INSTRUCTIONS</h6>' +
                '<ul style="margin-bottom:0;"><li>Take medication as directed by your physician</li><li>Do not share prescription with others</li><li>Complete the full course of medication</li><li>Contact your doctor if side effects occur</li></ul></div></div>' +
                '<div class="col-md-5"><div style="padding:15px;border:1px dashed #666;border-radius:8px;text-align:center;"><div style="margin-bottom:10px;"><span style="font-family:cursive;font-size:22px;color:#2e7d32;">Dr. ' + (p.doctor_name || '<%= doctorName %>') + '</span></div><hr><p style="margin-bottom:0;font-weight:600;">Dr. ' + (p.doctor_name || '<%= doctorName %>') + '</p><p style="margin-bottom:0;font-size:0.8rem;">' + (p.specialization || '<%= doctorSpecialty %>') + '</p></div></div></div>' +
                '</div><div style="text-align:center;padding:15px;background:#f5f5f5;border-top:2px solid #2e7d32;"><p style="margin-bottom:0;font-size:0.8rem;"><i class="fas fa-shield-alt me-1"></i>This is an electronically generated medical record.</p></div></div>';
            
            document.getElementById('modalBodyContent').innerHTML = html;
        }
        
        function printPrescription() {
            var printContent = document.getElementById('modalBodyContent').innerHTML;
            var printWindow = window.open('', '_blank');
            printWindow.document.write('<html><head><title>Medical Prescription</title><link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/css/bootstrap.min.css" rel="stylesheet"><link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css"><style>body{padding:20px;} @media print{body{margin:0;padding:0;}}</style></head><body>' + printContent + '<script>window.onload=function(){window.print();setTimeout(function(){window.close();},500);};<\/script></body></html>');
            printWindow.document.close();
        }
        
        async function downloadPrescription() {
            if (!currentPrescriptionData) { alert('No prescription data to download'); return; }
            var element = document.getElementById('modalBodyContent');
            var canvas = await html2canvas(element, { scale: 2, backgroundColor: '#ffffff' });
            var imgData = canvas.toDataURL('image/png');
            var { jsPDF } = window.jspdf;
            var pdf = new jsPDF('p', 'mm', 'a4');
            var imgProps = pdf.getImageProperties(imgData);
            var pdfWidth = pdf.internal.pageSize.getWidth();
            var pdfHeight = (imgProps.height * pdfWidth) / imgProps.width;
            pdf.addImage(imgData, 'PNG', 0, 0, pdfWidth, pdfHeight);
            pdf.save('Prescription_PR' + String(currentPrescriptionData.id).padStart(4, '0') + '.pdf');
        }
        
        function printPrescriptionById(id) { showPrescriptionModal(id); setTimeout(function() { printPrescription(); }, 500); }
        function downloadPrescriptionById(id) { showPrescriptionModal(id); setTimeout(function() { downloadPrescription(); }, 500); }
        
        function exportToCSV() {
            var csv = 'Patient Name,Date,Appointment Date,Appointment Time,Blood Pressure,Sugar Level,Weight\n';
            document.querySelectorAll('.prescription-row').forEach(function(row) {
                if (row.style.display !== 'none') {
                    var cells = row.querySelectorAll('td');
                    var patientName = cells[0].querySelector('.fw-bold').textContent;
                    var date = cells[1].querySelector('div').textContent;
                    var appointmentDiv = cells[2].innerHTML;
                    var bp = '', sugar = '', weight = '';
                    var vitalsHtml = cells[3].innerHTML;
                    if (vitalsHtml.indexOf('BP:') > -1) bp = vitalsHtml.match(/BP: ([^<]+)/)?.[1] || '';
                    if (vitalsHtml.indexOf('Sugar:') > -1) sugar = vitalsHtml.match(/Sugar: ([^<]+)/)?.[1] || '';
                    if (vitalsHtml.indexOf('Weight:') > -1) weight = vitalsHtml.match(/Weight: ([^<]+)/)?.[1] || '';
                    csv += '"' + patientName + '","' + date + '","' + '","' + '","' + bp + '","' + sugar + '","' + weight + '"\n';
                }
            });
            var blob = new Blob([csv], { type: 'text/csv' });
            var link = document.createElement('a');
            link.href = URL.createObjectURL(blob);
            link.download = 'prescriptions_' + new Date().toISOString().split('T')[0] + '.csv';
            link.click();
            URL.revokeObjectURL(link.href);
        }
    </script>
</body>
</html>