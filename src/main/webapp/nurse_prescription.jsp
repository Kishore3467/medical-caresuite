<%@ page import="java.sql.*, java.util.*, java.text.*, java.math.*" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Prescription Management - CareSuite</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
    <!-- Add required libraries for PDF download -->
    <script src="https://cdnjs.cloudflare.com/ajax/libs/html2canvas/1.4.1/html2canvas.min.js"></script>
    <script src="https://cdnjs.cloudflare.com/ajax/libs/jspdf/2.5.1/jspdf.umd.min.js"></script>
    <style>
        :root {
            --primary: #2e7d32;
            --primary-light: #e8f5e9;
            --primary-dark: #1b5e20;
            --secondary: #4caf50;
            --accent: #8bc34a;
            --danger: #f44336;
            --warning: #ff9800;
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

        .main-content {
            margin-left: 250px;
            min-height: 100vh;
            transition: all 0.3s;
        }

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

        .content-wrapper {
            padding: 2rem;
        }

        .page-header {
            margin-bottom: 2rem;
        }

        .page-header h1 {
            font-size: 2rem;
            font-weight: 700;
            color: var(--primary-dark);
            margin-bottom: 0.5rem;
        }

        .page-header p {
            color: var(--text-muted);
            font-size: 1.1rem;
        }

        .stats-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(240px, 1fr));
            gap: 1.5rem;
            margin-bottom: 2rem;
        }

        .stat-card {
            background: white;
            border-radius: var(--radius);
            padding: 1.5rem;
            box-shadow: var(--shadow);
            border-left: 4px solid var(--primary);
            transition: var(--transition);
            position: relative;
            overflow: hidden;
        }

        .stat-card:hover {
            transform: translateY(-5px);
            box-shadow: var(--shadow-lg);
        }

        .stat-card.today { border-left-color: #4caf50; }
        .stat-card.week { border-left-color: #ff9800; }
        .stat-card.month { border-left-color: #1a76d2; }
        .stat-card.total { border-left-color: #9c27b0; }

        .stat-icon {
            width: 50px;
            height: 50px;
            border-radius: 12px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1.5rem;
            margin-bottom: 1rem;
            background: rgba(76, 175, 80, 0.1);
            color: #4caf50;
        }

        .stat-card.today .stat-icon { background: rgba(76, 175, 80, 0.1); color: #4caf50; }
        .stat-card.week .stat-icon { background: rgba(255, 152, 0, 0.1); color: #ff9800; }
        .stat-card.month .stat-icon { background: rgba(26, 118, 210, 0.1); color: #1a76d2; }
        .stat-card.total .stat-icon { background: rgba(156, 39, 176, 0.1); color: #9c27b0; }

        .stat-number {
            font-size: 2rem;
            font-weight: 700;
            color: var(--dark);
            margin-bottom: 0.25rem;
        }

        .stat-label {
            font-size: 0.9rem;
            color: var(--text-muted);
            font-weight: 500;
        }

        .prescription-card {
            background: white;
            border-radius: var(--radius);
            padding: 1.5rem;
            margin-bottom: 1.5rem;
            box-shadow: var(--shadow);
            border: 1px solid var(--border);
            transition: var(--transition);
        }

        .prescription-card:hover {
            transform: translateY(-3px);
            box-shadow: var(--shadow-lg);
        }

        .patient-avatar {
            width: 60px;
            height: 60px;
            border-radius: 50%;
            background: linear-gradient(135deg, var(--primary), var(--primary-dark));
            color: white;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1.5rem;
            font-weight: bold;
        }

        .info-item {
            display: flex;
            align-items: center;
            gap: 8px;
            margin-bottom: 5px;
            color: var(--text-muted);
        }

        .info-item i {
            width: 20px;
            color: var(--primary);
        }

        .badge-status {
            padding: 0.35rem 0.75rem;
            border-radius: 20px;
            font-size: 0.75rem;
            font-weight: 600;
        }

        .badge-recent { background: rgba(76, 175, 80, 0.15); color: #2e7d32; }
        .badge-today { background: rgba(255, 152, 0, 0.15); color: #ef6c00; }
        .badge-older { background: rgba(26, 118, 210, 0.15); color: #0d47a1; }

        .data-table {
            background: white;
            border-radius: var(--radius);
            overflow: hidden;
            box-shadow: var(--shadow);
            margin-bottom: 2rem;
        }

        .data-table thead {
            background: linear-gradient(135deg, var(--primary), var(--primary-dark));
            color: white;
        }

        .data-table th {
            border: none;
            padding: 1rem 1.5rem;
            font-weight: 600;
            font-size: 0.9rem;
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }

        .data-table td {
            padding: 1rem 1.5rem;
            vertical-align: middle;
            border-color: var(--border);
        }

        .data-table tr:hover {
            background-color: rgba(26, 115, 232, 0.02);
        }

        .action-btns {
            display: flex;
            gap: 5px;
        }

        .btn-action {
            width: 32px;
            height: 32px;
            border-radius: 6px;
            display: flex;
            align-items: center;
            justify-content: center;
            border: none;
            transition: all 0.2s;
        }

        .btn-action:hover {
            transform: translateY(-2px);
        }

        .btn-view { background: rgba(26, 118, 210, 0.1); color: var(--primary); }
        .btn-view:hover { background: rgba(26, 118, 210, 0.2); }
        
        .btn-print { background: rgba(102, 187, 106, 0.1); color: var(--secondary); }
        .btn-print:hover { background: rgba(102, 187, 106, 0.2); }

        .empty-state {
            text-align: center;
            padding: 3rem 1rem;
            color: var(--text-muted);
        }

        .empty-state i {
            font-size: 4rem;
            margin-bottom: 1.5rem;
            opacity: 0.3;
        }

        .empty-state h4 {
            font-size: 1.5rem;
            margin-bottom: 0.5rem;
            color: var(--dark);
        }

        .vital-signs {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(150px, 1fr));
            gap: 1rem;
            margin: 1rem 0;
        }

        .vital-item {
            background: var(--light);
            border-radius: 8px;
            padding: 1rem;
            text-align: center;
        }

        .vital-label {
            font-size: 0.8rem;
            color: var(--text-muted);
            margin-bottom: 0.25rem;
        }

        .vital-value {
            font-size: 1.2rem;
            font-weight: 600;
            color: var(--primary-dark);
        }

        .prescription-content {
            background: var(--light);
            border-radius: 8px;
            padding: 1.5rem;
            margin-top: 1rem;
            white-space: pre-line;
            line-height: 1.6;
        }

        /* Print-specific styles - Optimized for single page */
        @media print {
            /* Hide all non-printable elements */
            .no-print,
            .sidebar,
            .top-navbar,
            .stats-grid,
            .search-filter,
            .d-flex.justify-content-end,
            .data-table,
            #prescriptionCardsView,
            .modal-footer,
            .modal-header .btn-close,
            .btn,
            button:not(.preserve-print) {
                display: none !important;
            }
            
            /* Ensure main content takes full width when printing */
            .main-content {
                margin-left: 0 !important;
                padding: 0 !important;
            }
            
            .content-wrapper {
                padding: 0 !important;
                margin: 0 !important;
            }
            
            /* Style the prescription template for print - full page */
            #prescriptionTemplate {
                position: absolute !important;
                left: 0 !important;
                top: 0 !important;
                width: 100% !important;
                margin: 0 !important;
                padding: 0 !important;
                box-shadow: none !important;
                border: none !important;
                background: white !important;
            }
            
            .modal-content {
                border: none !important;
                box-shadow: none !important;
                background: white !important;
            }
            
            .modal-body {
                padding: 0 !important;
            }
            
            /* Ensure proper single page layout */
            .prescription-body {
                page-break-inside: avoid;
                page-break-after: avoid;
                page-break-before: avoid;
            }
            
            /* Preserve colors for print */
            .prescription-header,
            .info-section,
            .vitals-section,
            .prescription-meta,
            .instructions,
            .signature-area {
                -webkit-print-color-adjust: exact;
                print-color-adjust: exact;
            }
            
            /* Ensure text is readable */
            body, * {
                color: #000 !important;
            }
            
            /* Remove background colors for sections that don't need them */
            .info-section {
                background: #f0f0f0 !important;
            }
            
            .vitals-section {
                background: #fafafa !important;
            }
            
            /* Ensure proper margins */
            @page {
                margin: 0.5cm;
                size: A4;
            }
        }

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
            
            .stats-grid {
                grid-template-columns: 1fr;
            }
        }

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

        @keyframes fadeIn {
            from { opacity: 0; transform: translateY(10px); }
            to { opacity: 1; transform: translateY(0); }
        }

        .fade-in {
            animation: fadeIn 0.5s ease-out;
        }

        .search-filter {
            background: white;
            border-radius: var(--radius);
            padding: 1.5rem;
            margin-bottom: 2rem;
            box-shadow: var(--shadow);
        }
        
        .sidebar-brand i {
            color: #e63946;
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
    Integer hospitalId = null;
    String nurseName = "";
    String hospitalName = "";
    String hospitalContact = "";
    String errorMessage = null;

    int totalPrescriptions = 0;
    int todayPrescriptions = 0;
    int weekPrescriptions = 0;
    int monthPrescriptions = 0;

    Connection conn = null;
    PreparedStatement psNurse = null;
    PreparedStatement ps = null;
    ResultSet rsNurse = null;
    ResultSet rs = null;

    List<Map<String, Object>> prescriptions = new ArrayList<>();
    SimpleDateFormat dateFormat = new SimpleDateFormat("yyyy-MM-dd");
    SimpleDateFormat displayFormat = new SimpleDateFormat("MMM dd, yyyy hh:mm a");

    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        conn = DriverManager.getConnection(
            "jdbc:mysql://findmyflat-db-poc.mysql.database.azure.com:3306/mediconnect" +
            "?useSSL=true&requireSSL=true&verifyServerCertificate=false&allowPublicKeyRetrieval=true",
            "fmfadmin",
            "@Azure#2025Db!"
        );

        psNurse = conn.prepareStatement(
            "SELECT n.id, n.name, n.hospital_id, h.name AS hospital_name, h.phone AS hospital_phone, h.location AS hospital_address " +
            "FROM nurses n " +
            "JOIN hospitals h ON n.hospital_id = h.id " +
            "WHERE n.user_id = ?"
        );
        psNurse.setInt(1, userId);
        rsNurse = psNurse.executeQuery();

        if (rsNurse.next()) {
            nurseName = rsNurse.getString("name");
            hospitalId = rsNurse.getInt("hospital_id");
            hospitalName = rsNurse.getString("hospital_name");
            hospitalContact = rsNurse.getString("hospital_phone") + " | " + rsNurse.getString("hospital_address");
        }

        if (hospitalId != null) {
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
                "COUNT(CASE WHEN DATE(created_at) = ? THEN 1 END) AS today_count, " +
                "COUNT(CASE WHEN created_at >= ? THEN 1 END) AS week_count, " +
                "COUNT(CASE WHEN created_at >= ? THEN 1 END) AS month_count " +
                "FROM prescriptions " +
                "WHERE hospital_id = ?";
            
            ps = conn.prepareStatement(statsSql);
            ps.setString(1, today);
            ps.setString(2, weekAgo);
            ps.setString(3, monthAgo);
            ps.setInt(4, hospitalId);
            rs = ps.executeQuery();

            if (rs.next()) {
                totalPrescriptions = rs.getInt("total");
                todayPrescriptions = rs.getInt("today_count");
                weekPrescriptions = rs.getInt("week_count");
                monthPrescriptions = rs.getInt("month_count");
            }
            rs.close();
            ps.close();

            String prescriptionSql = 
                "SELECT p.*, " +
                "pt.name AS patient_name, pt.gender AS patient_gender, pt.age AS patient_age, " +
                "pt.contact AS patient_contact, pt.email AS patient_email, pt.blood_group, " +
                "d.name AS doctor_name, d.specialization, " +
                "a.appointment_date, a.appointment_time " +
                "FROM prescriptions p " +
                "JOIN patients pt ON p.patient_id = pt.id " +
                "JOIN doctors d ON p.doctor_id = d.id " +
                "JOIN appointments a ON p.appointment_id = a.id " +
                "WHERE p.hospital_id = ? " +
                "ORDER BY p.created_at DESC";

            ps = conn.prepareStatement(prescriptionSql);
            ps.setInt(1, hospitalId);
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
               
                prescription.put("appointment_date", rs.getDate("appointment_date"));
                prescription.put("appointment_time", rs.getTime("appointment_time"));
                
                prescriptions.add(prescription);
            }
        }

    } catch (Exception e) {
        errorMessage = "Database Error: " + e.getMessage();
        e.printStackTrace();
    } finally {
        if (rsNurse != null) try { rsNurse.close(); } catch (Exception ignored) {}
        if (rs != null) try { rs.close(); } catch (Exception ignored) {}
        if (psNurse != null) try { psNurse.close(); } catch (Exception ignored) {}
        if (ps != null) try { ps.close(); } catch (Exception ignored) {}
        if (conn != null) try { conn.close(); } catch (Exception ignored) {}
    }
%>

    <!-- Sidebar -->
    <div class="sidebar no-print">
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
                <a href="nurse_prescription.jsp" class="nav-link active">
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
                <a href="nurse_profile.jsp" class="nav-link">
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
        <div class="top-navbar no-print">
            <div class="d-flex align-items-center">
                <button class="btn btn-primary d-lg-none me-3" id="sidebarToggle">
                    <i class="fas fa-bars"></i>
                </button>
                <h5 class="mb-0">Prescription Management</h5>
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
            <div class="page-header no-print">
                <h1>Patient Prescriptions</h1>
                <p>View and manage all prescription records</p>
            </div>

            <% if (errorMessage != null) { %>
                <div class="alert alert-danger alert-dismissible fade show no-print" role="alert">
                    <i class="fas fa-exclamation-triangle me-2"></i>
                    <%= errorMessage %>
                    <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                </div>
            <% } %>

            <!-- Search and Filter -->
            <div class="search-filter no-print">
                <div class="row g-3">
                    <div class="col-md-6">
                        <div class="input-group">
                            <span class="input-group-text bg-light border-end-0">
                                <i class="fas fa-search"></i>
                            </span>
                            <input type="text" class="form-control border-start-0" id="searchInput" 
                                   placeholder="Search by Prescription ID, Patient Name, Doctor, or Medicine...">
                        </div>
                    </div>
                    <div class="col-md-3">
                        <select class="form-select" id="dateFilter">
                            <option value="">All Dates</option>
                            <option value="today">Today</option>
                            <option value="week">This Week</option>
                            <option value="month">This Month</option>
                        </select>
                    </div>
                    <div class="col-md-3">
                        <select class="form-select" id="doctorFilter">
                            <option value="">All Doctors</option>
                            <%
                                if (hospitalId != null) {
                                    try {
                                        Connection conn2 = null;
                                        PreparedStatement ps2 = null;
                                        ResultSet rs2 = null;
                                        
                                        conn2 = DriverManager.getConnection(
                                            "jdbc:mysql://findmyflat-db-poc.mysql.database.azure.com:3306/mediconnect" +
                                            "?useSSL=true&requireSSL=true&verifyServerCertificate=false&allowPublicKeyRetrieval=true",
                                            "fmfadmin",
                                            "@Azure#2025Db!"
                                        );
                                        
                                        String doctorSql = "SELECT DISTINCT name FROM doctors WHERE hospital_id = ? ORDER BY name";
                                        ps2 = conn2.prepareStatement(doctorSql);
                                        ps2.setInt(1, hospitalId);
                                        rs2 = ps2.executeQuery();
                                        
                                        while (rs2.next()) {
                            %>
                            <option value="<%= rs2.getString("name") %>"><%= rs2.getString("name") %></option>
                            <%
                                        }
                                        
                                        rs2.close();
                                        ps2.close();
                                        conn2.close();
                                    } catch (Exception e) {
                                        e.printStackTrace();
                                    }
                                }
                            %>
                        </select>
                    </div>
                </div>
            </div>

            <!-- Stats Cards -->
            <div class="stats-grid no-print">
                <div class="stat-card total">
                    <div class="stat-icon">
                        <i class="fas fa-prescription-bottle-alt"></i>
                    </div>
                    <div class="stat-number"><%= totalPrescriptions %></div>
                    <div class="stat-label">Total Prescriptions</div>
                </div>
                
                <div class="stat-card today">
                    <div class="stat-icon">
                        <i class="fas fa-calendar-day"></i>
                    </div>
                    <div class="stat-number"><%= todayPrescriptions %></div>
                    <div class="stat-label">Today</div>
                </div>
                
                <div class="stat-card week">
                    <div class="stat-icon">
                        <i class="fas fa-calendar-week"></i>
                    </div>
                    <div class="stat-number"><%= weekPrescriptions %></div>
                    <div class="stat-label">This Week</div>
                </div>
                
                <div class="stat-card month">
                    <div class="stat-icon">
                        <i class="fas fa-calendar"></i>
                    </div>
                    <div class="stat-number"><%= monthPrescriptions %></div>
                    <div class="stat-label">This Month</div>
                </div>
            </div>

            <!-- View Toggle -->
            <div class="d-flex justify-content-end mb-3 no-print">
                <div class="btn-group" role="group">
                    <button type="button" class="btn btn-outline-primary active" id="tableViewBtn">
                        <i class="fas fa-table"></i> Table View
                    </button>
                    <button type="button" class="btn btn-outline-primary" id="cardViewBtn">
                        <i class="fas fa-th-large"></i> Card View
                    </button>
                </div>
            </div>

            <!-- Prescriptions Table -->
            <div class="data-table no-print">
                <div class="table-responsive">
                    <table class="table table-hover">
                        <thead>
                            <tr>
                                <th>Prescription ID</th>
                                <th>Patient</th>
                                <th>Doctor</th>
                                <th>Date & Time</th>
                                <th>Vital Signs</th>
                                <th>Actions</th>
                            </tr>
                        </thead>
                        <tbody id="prescriptionTableBody">
                            <% if (prescriptions.isEmpty()) { %>
                                <tr>
                                    <td colspan="6" class="text-center py-4">
                                        <div class="empty-state">
                                            <i class="fas fa-prescription-bottle-alt"></i>
                                            <h4>No Prescriptions Found</h4>
                                            <p>There are no prescriptions in your hospital.</p>
                                        </div>
                                    </td>
                                </tr>
                            <% } else { 
                                for (Map<String, Object> prescription : prescriptions) { 
                                    java.util.Date createdAt = (java.util.Date) prescription.get("created_at");
                                    String formattedDate = displayFormat.format(createdAt);
                                    
                                    String patientName = (String) prescription.get("patient_name");
                                    String initials = patientName.substring(0, Math.min(2, patientName.length())).toUpperCase();
                                    String prescriptionId = "PR" + String.format("%04d", prescription.get("id"));
                                    
                                    Calendar cal = Calendar.getInstance();
                                    cal.add(Calendar.DATE, -1);
                                    java.util.Date yesterday = cal.getTime();
                                    cal.add(Calendar.DATE, -6);
                                    java.util.Date weekAgo = cal.getTime();
                                    
                                    String bp = (String) prescription.get("blood_pressure");
                                    String sugar = (String) prescription.get("sugar_level");
                                    BigDecimal weight = (BigDecimal) prescription.get("weight");
                                    BigDecimal bmi = (BigDecimal) prescription.get("bmi");
                                %>
                                <tr class="prescription-row" 
                                    data-patient="<%= patientName.toLowerCase() %>"
                                    data-doctor="<%= ((String)prescription.get("doctor_name")).toLowerCase() %>"
                                    data-date="<%= dateFormat.format(createdAt) %>"
                                    data-prescription="<%= ((String)prescription.get("prescription")).toLowerCase() %>"
                                    data-prescription-id="<%= prescriptionId.toLowerCase() %>">
                                    <td class="fw-bold">#<%= prescriptionId %></td>
                                    <td>
                                        <div class="d-flex align-items-center gap-2">
                                            <div class="patient-avatar" style="width: 40px; height: 40px; font-size: 1rem;">
                                                <%= initials %>
                                            </div>
                                            <div>
                                                <div class="fw-bold"><%= patientName %></div>
                                                <div class="small text-muted">
                                                    <%= prescription.get("patient_age") %> yrs • 
                                                    <%= prescription.get("patient_gender") %>
                                                    <% if (prescription.get("blood_group") != null) { %>
                                                    • <span class="badge bg-danger"><%= prescription.get("blood_group") %></span>
                                                    <% } %>
                                                </div>
                                            </div>
                                        </div>
                                    </td>
                                    <td>
                                        <div class="fw-bold">Dr. <%= prescription.get("doctor_name") %></div>
                                        <div class="small text-muted"><%= prescription.get("specialization") %></div>
                                    </td>
                                    <td>
                                        <div><%= formattedDate %></div>
                                        <div class="small text-muted">
                                            Appt: <%= prescription.get("appointment_date") %>
                                            <% if (prescription.get("appointment_time") != null) { %>
                                            at <%= prescription.get("appointment_time") %>
                                            <% } %>
                                        </div>
                                    </td>
                                    <td>
                                        <div class="small">
                                            <% if (bp != null) { %>
                                            <div><strong>BP:</strong> <%= bp %></div>
                                            <% } %>
                                            <% if (sugar != null) { %>
                                            <div><strong>Sugar:</strong> <%= sugar %></div>
                                            <% } %>
                                            <% if (weight != null) { %>
                                            <div><strong>Weight:</strong> <%= weight %> kg</div>
                                            <% } %>
                                            <% if (bmi != null) { %>
                                            <div><strong>BMI:</strong> <%= bmi %></div>
                                            <% } %>
                                        </div>
                                    </td>
                                    <td>
                                        <div class="action-btns">
                                            <button class="btn-action btn-view" 
                                                    onclick="showPrescriptionModal(<%= prescription.get("id") %>)">
                                                <i class="fas fa-eye"></i>
                                            </button>
                                            <button class="btn-action btn-print" 
                                                    onclick="printPrescriptionById(<%= prescription.get("id") %>)">
                                                <i class="fas fa-print"></i>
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

            <!-- Prescription Cards View -->
            <div class="row g-4 no-print" id="prescriptionCardsView" style="display: none;">
                <% for (Map<String, Object> prescription : prescriptions) { 
                    java.util.Date createdAt = (java.util.Date) prescription.get("created_at");
                    String formattedDate = displayFormat.format(createdAt);
                    
                    String patientName = (String) prescription.get("patient_name");
                    String initials = patientName.substring(0, Math.min(2, patientName.length())).toUpperCase();
                    String prescriptionId = "PR" + String.format("%04d", prescription.get("id"));
                    
                    Calendar cal = Calendar.getInstance();
                    cal.add(Calendar.DATE, -1);
                    java.util.Date yesterday = cal.getTime();
                    cal.add(Calendar.DATE, -6);
                    java.util.Date weekAgo = cal.getTime();
                    
                    String badgeClass = "badge-older";
                    String badgeText = "Older";
                    
                    if (createdAt.after(yesterday)) {
                        badgeClass = "badge-today";
                        badgeText = "Recent";
                    } else if (createdAt.after(weekAgo)) {
                        badgeClass = "badge-recent";
                        badgeText = "This Week";
                    }
                    
                    String bp = (String) prescription.get("blood_pressure");
                    String sugar = (String) prescription.get("sugar_level");
                    BigDecimal weight = (BigDecimal) prescription.get("weight");
                    BigDecimal height = (BigDecimal) prescription.get("height");
                    BigDecimal bmi = (BigDecimal) prescription.get("bmi");
                    
                    String prescriptionText = (String) prescription.get("prescription");
                    String preview = prescriptionText.length() > 150 ? 
                        prescriptionText.substring(0, 147) + "..." : prescriptionText;
                %>
                <div class="col-xl-4 col-lg-6 col-md-6 prescription-card-item" 
                     data-patient="<%= patientName.toLowerCase() %>"
                     data-doctor="<%= ((String)prescription.get("doctor_name")).toLowerCase() %>"
                     data-date="<%= dateFormat.format(createdAt) %>"
                     data-prescription="<%= prescriptionText.toLowerCase() %>"
                     data-prescription-id="<%= prescriptionId.toLowerCase() %>">
                    <div class="prescription-card">
                        <div class="d-flex justify-content-between align-items-start mb-3">
                            <div>
                                <h5 class="mb-1"><%= patientName %></h5>
                                <div class="small text-muted">
                                    <%= prescription.get("patient_age") %> yrs • <%= prescription.get("patient_gender") %>
                                    <% if (prescription.get("blood_group") != null) { %>
                                    • <span class="badge bg-danger"><%= prescription.get("blood_group") %></span>
                                    <% } %>
                                </div>
                            </div>
                            <span class="badge-status <%= badgeClass %>"><%= badgeText %></span>
                        </div>
                        
                        <div class="info-item mb-2">
                            <i class="fas fa-user-md"></i>
                            <span><strong>Doctor:</strong> Dr. <%= prescription.get("doctor_name") %></span>
                        </div>
                        <div class="info-item mb-2">
                            <i class="fas fa-stethoscope"></i>
                            <span><%= prescription.get("specialization") %></span>
                        </div>
                        <div class="info-item mb-3">
                            <i class="fas fa-calendar"></i>
                            <span><strong>Prescribed:</strong> <%= formattedDate %></span>
                        </div>
                        
                        <% if (bp != null || sugar != null || weight != null) { %>
                        <div class="vital-signs mb-3">
                            <% if (bp != null) { %>
                            <div class="vital-item">
                                <div class="vital-label">BP</div>
                                <div class="vital-value"><%= bp %></div>
                            </div>
                            <% } %>
                            <% if (sugar != null) { %>
                            <div class="vital-item">
                                <div class="vital-label">Sugar</div>
                                <div class="vital-value"><%= sugar %></div>
                            </div>
                            <% } %>
                            <% if (weight != null) { %>
                            <div class="vital-item">
                                <div class="vital-label">Weight</div>
                                <div class="vital-value"><%= weight %> kg</div>
                            </div>
                            <% } %>
                            <% if (bmi != null) { %>
                            <div class="vital-item">
                                <div class="vital-label">BMI</div>
                                <div class="vital-value"><%= bmi %></div>
                            </div>
                            <% } %>
                        </div>
                        <% } %>
                        
                        <div class="prescription-content" style="max-height: 200px; overflow-y: auto;">
                            <%= preview %>
                        </div>
                        
                        <div class="d-flex justify-content-between align-items-center mt-3">
                            <span class="badge bg-light text-dark">
                                <%= prescriptionId %>
                            </span>
                            <div>
                                <button class="btn btn-sm btn-outline-primary" 
                                        onclick="showPrescriptionModal(<%= prescription.get("id") %>)">
                                    <i class="fas fa-eye me-1"></i>View
                                </button>
                                <button class="btn btn-sm btn-outline-success" 
                                        onclick="printPrescriptionById(<%= prescription.get("id") %>)">
                                    <i class="fas fa-print me-1"></i>Print
                                </button>
                            </div>
                        </div>
                    </div>
                </div>
                <% } %>
            </div>
        </div>
    </div>

    <!-- PRESCRIPTION MODAL -->
    <div class="modal fade" id="prescriptionModal" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered modal-xl">
            <div class="modal-content" id="prescriptionTemplate">
                <div class="modal-header border-bottom-0 no-print">
                    <h5 class="modal-title">
                        <i class="fas fa-file-medical-alt me-2"></i>Patient Medical Record
                    </h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                </div>
                <div class="modal-body p-0">
                    <div class="prescription-header" style="background: linear-gradient(135deg, #1a76d2, #0d47a1); color: white; padding: 25px 30px; border-radius: 8px 8px 0 0;">
                        <div class="row align-items-center">
                            <div class="col-md-2 text-center">
                                <div class="hospital-logo" style="background: white; width: 80px; height: 80px; border-radius: 50%; display: flex; align-items: center; justify-content: center; margin: 0 auto; box-shadow: 0 4px 8px rgba(0,0,0,0.2);">
                                    <i class="fas fa-hospital" style="font-size: 2rem; color: #1a76d2;"></i>
                                </div>
                            </div>
                            <div class="col-md-8 text-center">
                                <h2 class="mb-1" style="font-weight: 700; font-size: 1.8rem;" id="hospitalName"><%= hospitalName %></h2>
                                <p class="mb-0" style="font-size: 0.9rem; opacity: 0.9;" id="hospitalContact"><%= hospitalContact %></p>
                                <p class="mb-0" style="font-size: 0.9rem; opacity: 0.9;">Email: info@medicalcenter.com | www.medicalcenter.com</p>
                            </div>
                            <div class="col-md-2 text-center">
                                <div class="rx-symbol" style="background: rgba(255,255,255,0.2); padding: 10px; border-radius: 8px;">
                                    <span style="font-size: 2rem; font-weight: bold;">Rx</span>
                                </div>
                            </div>
                        </div>
                    </div>

                    <div class="prescription-body p-4" style="border: 2px solid #1a76d2; border-top: none; border-radius: 0 0 8px 8px;">
                        <div class="row mb-4">
                            <div class="col-md-6">
                                <div class="info-section" style="background: #e3f2fd; padding: 15px; border-radius: 6px; border-left: 4px solid #1a76d2;">
                                    <h5 style="color: #1a76d2; font-weight: 600; margin-bottom: 10px;">
                                        <i class="fas fa-user-injured me-2"></i>PATIENT INFORMATION
                                    </h5>
                                    <table class="table table-borderless table-sm mb-0">
                                        <tr><td style="width: 40%; font-weight: 600;">Name:</td><td id="presPatientName" style="font-weight: 500;">-</td></tr>
                                        <tr><td style="font-weight: 600;">Appointment ID:</td><td id="presAppointmentId">-</td></tr>
                                    </table>
                                </div>
                            </div>
                            <div class="col-md-6">
                                <div class="info-section" style="background: #f3e5f5; padding: 15px; border-radius: 6px; border-left: 4px solid #8e24aa;">
                                    <h5 style="color: #8e24aa; font-weight: 600; margin-bottom: 10px;">
                                        <i class="fas fa-user-md me-2"></i>PRESCRIBING DOCTOR
                                    </h5>
                                    <table class="table table-borderless table-sm mb-0">
                                        <tr><td style="width: 40%; font-weight: 600;">Name:</td><td id="presDoctorName" style="font-weight: 500;">-</td></tr>
                                        <tr><td style="font-weight: 600;">Specialty:</td><td id="presDoctorSpecialty">-</td></tr>
                                        <tr><td style="font-weight: 600;">License No:</td><td id="presDoctorLicense">-</td></tr>
                                    </table>
                                </div>
                            </div>
                        </div>

                        <div class="row mb-4">
                            <div class="col-12">
                                <div class="vitals-section" style="background: #fff8e1; padding: 20px; border-radius: 8px; border: 2px solid #ffa000;">
                                    <h5 style="color: #ff6f00; font-weight: 600; margin-bottom: 15px;">
                                        <i class="fas fa-heartbeat me-2"></i>VITAL SIGNS & MEASUREMENTS
                                    </h5>
                                    <div class="row">
                                        <div class="col-md-3 mb-3"><div class="vital-item text-center p-3" style="background: white; border-radius: 8px;"><h6 class="mb-1">Age</h6><div class="vital-value" id="vitalAge">-</div><small>Years</small></div></div>
                                        <div class="col-md-3 mb-3"><div class="vital-item text-center p-3" style="background: white; border-radius: 8px;"><h6 class="mb-1">Weight</h6><div class="vital-value" id="vitalWeight">-</div><small>kg</small></div></div>
                                        <div class="col-md-3 mb-3"><div class="vital-item text-center p-3" style="background: white; border-radius: 8px;"><h6 class="mb-1">Height</h6><div class="vital-value" id="vitalHeight">-</div><small>cm</small></div></div>
                                        <div class="col-md-3 mb-3"><div class="vital-item text-center p-3" style="background: white; border-radius: 8px;"><h6 class="mb-1">BMI</h6><div class="vital-value" id="vitalBMI">-</div><small id="vitalBMICategory">-</small></div></div>
                                    </div>
                                    <div class="row mt-3">
                                        <div class="col-md-6 mb-3"><div class="vital-item text-center p-3" style="background: #ffebee; border-radius: 6px;"><h6 class="mb-1">Blood Pressure</h6><div class="vital-value" id="vitalBP">-</div><small>mmHg</small></div></div>
                                        <div class="col-md-6 mb-3"><div class="vital-item text-center p-3" style="background: #e0f2f1; border-radius: 6px;"><h6 class="mb-1">Blood Sugar</h6><div class="vital-value" id="vitalSugar">-</div><small>mg/dL</small></div></div>
                                    </div>
                                </div>
                            </div>
                        </div>

                        <div class="row mb-4">
                            <div class="col-12">
                                <div class="prescription-meta" style="background: #fff3e0; padding: 12px; border-radius: 6px; text-align: center; border: 1px dashed #ff9800;">
                                    <div class="row">
                                        <div class="col-md-3"><strong>Date Issued:</strong><br><span id="presDate">-</span></div>
                                        <div class="col-md-3"><strong>Prescription ID:</strong><br><span id="prescriptionId">-</span></div>
                                        <div class="col-md-3"><strong>Valid Until:</strong><br><span id="validUntil">-</span></div>
                                        <div class="col-md-3"><strong>Recorded By:</strong><br><span id="recordedBy"><%= nurseName %></span></div>
                                    </div>
                                </div>
                            </div>
                        </div>

                        <div class="prescription-content mb-4">
                            <div class="section-header" style="background: #1a76d2; color: white; padding: 10px 15px; border-radius: 6px 6px 0 0;">
                                <h5 class="mb-0"><i class="fas fa-prescription me-2"></i>MEDICAL PRESCRIPTION</h5>
                            </div>
                            <div class="prescription-text" style="border: 2px solid #1a76d2; border-top: none; padding: 20px; background: #fafafa; border-radius: 0 0 6px 6px;">
                                <pre id="prescriptionText" style="white-space: pre-wrap; font-family: 'Courier New', monospace; font-size: 1rem; line-height: 1.6; margin: 0;"></pre>
                            </div>
                        </div>

                        <div class="row">
                            <div class="col-md-8">
                                <div class="instructions" style="background: #e8f5e8; padding: 15px; border-radius: 6px; border-left: 4px solid #4caf50;">
                                    <h6 style="color: #2e7d32;"><i class="fas fa-exclamation-circle me-2"></i>IMPORTANT INSTRUCTIONS</h6>
                                    <ul><li>Take medication as directed by your physician</li><li>Do not share prescription with others</li><li>Store in a cool, dry place</li><li>Contact your doctor if side effects occur</li><li>Follow up as scheduled</li></ul>
                                </div>
                            </div>
                            <div class="col-md-4">
                                <div class="signature-area text-center" style="padding: 15px; border: 1px dashed #666; border-radius: 6px;">
                                    <svg width="200" height="50"><text id="doctorSignatureText" x="0" y="35" font-family="'Brush Script MT', cursive" font-size="28" fill="#1a76d2"></text></svg>
                                    <hr><p class="mb-0"><span id="signatureDoctorName">-</span></p><p class="mb-0" style="font-size: 0.7rem;">Licensed Physician</p>
                                    <hr><p class="mb-0" style="font-size: 0.7rem;">Verified by: <strong><%= nurseName %></strong></p>
                                </div>
                            </div>
                        </div>
                    </div>
                    <div class="prescription-footer text-center py-3" style="background: #f5f5f5; border-top: 2px solid #1a76d2;">
                        <p class="mb-0" style="font-size: 0.8rem;"><i class="fas fa-shield-alt me-1"></i>Electronically generated medical record.<br><strong>For emergencies, call 911 immediately.</strong></p>
                    </div>
                </div>
                <div class="modal-footer border-top-0 no-print">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal"><i class="fas fa-times me-1"></i> Close</button>
                    <button type="button" class="btn btn-success" onclick="printPrescription()"><i class="fas fa-print me-1"></i> Print Record</button>
                    <button type="button" class="btn btn-primary" onclick="downloadPrescription()"><i class="fas fa-download me-1"></i> Download PDF</button>
                </div>
            </div>
        </div>
    </div>

    <script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        document.getElementById('sidebarToggle').addEventListener('click', function() {
            document.querySelector('.sidebar').classList.toggle('active');
        });

        document.getElementById('tableViewBtn').addEventListener('click', function() {
            this.classList.add('active');
            document.getElementById('cardViewBtn').classList.remove('active');
            document.querySelector('.data-table').style.display = 'block';
            document.getElementById('prescriptionCardsView').style.display = 'none';
        });

        document.getElementById('cardViewBtn').addEventListener('click', function() {
            this.classList.add('active');
            document.getElementById('tableViewBtn').classList.remove('active');
            document.querySelector('.data-table').style.display = 'none';
            document.getElementById('prescriptionCardsView').style.display = 'flex';
        });

        document.getElementById('searchInput').addEventListener('input', filterPrescriptions);
        document.getElementById('dateFilter').addEventListener('change', filterPrescriptions);
        document.getElementById('doctorFilter').addEventListener('change', filterPrescriptions);

        function filterPrescriptions() {
            const searchTerm = document.getElementById('searchInput').value.toLowerCase().trim();
            const dateFilter = document.getElementById('dateFilter').value;
            const doctorFilter = document.getElementById('doctorFilter').value.toLowerCase();
            
            // Filter table rows
            const rows = document.querySelectorAll('.prescription-row');
            rows.forEach(row => {
                const patient = row.getAttribute('data-patient') || '';
                const doctor = row.getAttribute('data-doctor') || '';
                const date = row.getAttribute('data-date') || '';
                const prescription = row.getAttribute('data-prescription') || '';
                const prescriptionId = row.getAttribute('data-prescription-id') || '';
                
                let dateMatch = true;
                if (dateFilter) {
                    const today = new Date().toISOString().split('T')[0];
                    const rowDate = new Date(date);
                    if (dateFilter === 'today') dateMatch = date === today;
                    else if (dateFilter === 'week') { const weekAgo = new Date(); weekAgo.setDate(weekAgo.getDate() - 7); dateMatch = rowDate >= weekAgo; }
                    else if (dateFilter === 'month') { const monthAgo = new Date(); monthAgo.setMonth(monthAgo.getMonth() - 1); dateMatch = rowDate >= monthAgo; }
                }
                
                let doctorMatch = !doctorFilter || doctor.includes(doctorFilter);
                let searchMatch = !searchTerm || 
                    patient.includes(searchTerm) || 
                    doctor.includes(searchTerm) ||
                    prescription.includes(searchTerm) ||
                    prescriptionId.includes(searchTerm);
                
                row.style.display = dateMatch && doctorMatch && searchMatch ? '' : 'none';
            });
            
            // Filter card items
            const cards = document.querySelectorAll('.prescription-card-item');
            cards.forEach(card => {
                const patient = card.getAttribute('data-patient') || '';
                const doctor = card.getAttribute('data-doctor') || '';
                const date = card.getAttribute('data-date') || '';
                const prescription = card.getAttribute('data-prescription') || '';
                const prescriptionId = card.getAttribute('data-prescription-id') || '';
                
                let dateMatch = true;
                if (dateFilter) {
                    const today = new Date().toISOString().split('T')[0];
                    const cardDate = new Date(date);
                    if (dateFilter === 'today') dateMatch = date === today;
                    else if (dateFilter === 'week') { const weekAgo = new Date(); weekAgo.setDate(weekAgo.getDate() - 7); dateMatch = cardDate >= weekAgo; }
                    else if (dateFilter === 'month') { const monthAgo = new Date(); monthAgo.setMonth(monthAgo.getMonth() - 1); dateMatch = cardDate >= monthAgo; }
                }
                
                let doctorMatch = !doctorFilter || doctor.includes(doctorFilter);
                let searchMatch = !searchTerm || 
                    patient.includes(searchTerm) || 
                    doctor.includes(searchTerm) ||
                    prescription.includes(searchTerm) ||
                    prescriptionId.includes(searchTerm);
                
                card.style.display = dateMatch && doctorMatch && searchMatch ? '' : 'none';
            });
        }

        function showPrescriptionModal(prescriptionId) {
            $.ajax({
                url: 'getPrescriptionForModal.jsp',
                type: 'POST',
                data: { prescription_id: prescriptionId },
                dataType: 'json',
                success: function(response) {
                    if (response.success) {
                        const p = response.prescription;
                        document.getElementById('presPatientName').textContent = p.patient_name || 'Not specified';
                        document.getElementById('presAppointmentId').textContent = '#' + p.appointment_id;
                        document.getElementById('presDoctorName').textContent = p.doctor_name || '-';
                        document.getElementById('presDoctorSpecialty').textContent = p.specialization || 'General Medicine';
                        document.getElementById('doctorSignatureText').textContent = p.doctor_name || '-';
                        document.getElementById('signatureDoctorName').textContent = p.doctor_name || '-';
                        
                        const createdDate = new Date(p.created_at);
                        document.getElementById('presDate').textContent = createdDate.toLocaleDateString();
                        document.getElementById('prescriptionId').textContent = 'PR' + prescriptionId.toString().padStart(4, '0');
                        const validUntil = new Date(createdDate);
                        validUntil.setDate(validUntil.getDate() + 30);
                        document.getElementById('validUntil').textContent = validUntil.toLocaleDateString();
                        
                        document.getElementById('prescriptionText').textContent = p.prescription || "No prescription details available.";
                        document.getElementById('vitalAge').textContent = p.patient_age || '-';
                        document.getElementById('vitalWeight').textContent = p.weight ? p.weight + ' kg' : '-';
                        document.getElementById('vitalHeight').textContent = p.height ? p.height + ' cm' : '-';
                        document.getElementById('vitalBMI').textContent = p.bmi || '-';
                        
                        let bmiCategory = '-';
                        if (p.bmi) { const bmiValue = parseFloat(p.bmi);
                            if (bmiValue < 18.5) bmiCategory = 'Underweight';
                            else if (bmiValue < 25) bmiCategory = 'Normal';
                            else if (bmiValue < 30) bmiCategory = 'Overweight';
                            else bmiCategory = 'Obese';
                        }
                        document.getElementById('vitalBMICategory').textContent = bmiCategory;
                        document.getElementById('vitalBP').textContent = p.blood_pressure || '-';
                        document.getElementById('vitalSugar').textContent = p.sugar_level || '-';
                        
                        new bootstrap.Modal(document.getElementById('prescriptionModal')).show();
                    } else {
                        alert('Error: ' + response.message);
                    }
                },
                error: function() { alert('Failed to load prescription details.'); }
            });
        }
        
        // ========== CORRECTED PRINT FUNCTIONS ==========
        
        function printPrescription() {
            // Get the prescription template element
            const prescriptionTemplate = document.getElementById('prescriptionTemplate');
            
            // Create a deep clone of the prescription template for printing
            const printContent = prescriptionTemplate.cloneNode(true);
            
            // Remove all interactive/no-print elements from the clone
            const noPrintElements = printContent.querySelectorAll('.no-print, .modal-footer, .modal-header, .btn-close, button');
            noPrintElements.forEach(el => el.remove());
            
            // Remove the modal class and add print-friendly styling
            printContent.classList.remove('modal-content');
            printContent.style.position = 'relative';
            printContent.style.margin = '0';
            printContent.style.padding = '0';
            printContent.style.border = 'none';
            printContent.style.boxShadow = 'none';
            printContent.style.background = 'white';
            
            // Ensure all content is visible
            printContent.style.display = 'block';
            printContent.style.width = '100%';
            
            // Create a print-specific container
            const printContainer = document.createElement('div');
            printContainer.id = 'print-container';
            printContainer.style.position = 'absolute';
            printContainer.style.left = '0';
            printContainer.style.top = '0';
            printContainer.style.width = '100%';
            printContainer.style.margin = '0';
            printContainer.style.padding = '20px';
            printContainer.style.boxSizing = 'border-box';
            printContainer.style.background = 'white';
            printContainer.style.zIndex = '99999';
            printContainer.appendChild(printContent);
            
            // Add print-specific styles
            const style = document.createElement('style');
            style.textContent = `
                @media print {
                    body {
                        margin: 0;
                        padding: 0;
                        background: white;
                        -webkit-print-color-adjust: exact;
                        print-color-adjust: exact;
                    }
                    #print-container {
                        position: absolute;
                        left: 0;
                        top: 0;
                        width: 100%;
                        margin: 0;
                        padding: 0;
                        box-sizing: border-box;
                    }
                    .prescription-header {
                        -webkit-print-color-adjust: exact;
                        print-color-adjust: exact;
                    }
                    .prescription-body {
                        page-break-inside: avoid;
                        page-break-after: avoid;
                        page-break-before: avoid;
                    }
                    .info-section, .vitals-section, .prescription-meta, .instructions, .signature-area {
                        -webkit-print-color-adjust: exact;
                        print-color-adjust: exact;
                    }
                    @page {
                        margin: 0.5cm;
                        size: A4;
                    }
                }
            `;
            
            // Append to body temporarily
            document.body.appendChild(style);
            document.body.appendChild(printContainer);
            
            // Store original title
            const originalTitle = document.title;
            document.title = 'Prescription_' + (document.getElementById('prescriptionId')?.textContent || 'record');
            
            // Trigger print
            window.print();
            
            // Clean up after printing (with a delay to ensure print dialog is done)
            setTimeout(() => {
                if (printContainer && printContainer.parentNode) {
                    printContainer.parentNode.removeChild(printContainer);
                }
                if (style && style.parentNode) {
                    style.parentNode.removeChild(style);
                }
                document.title = originalTitle;
            }, 100);
        }

        function downloadPrescription() {
            const element = document.getElementById('prescriptionTemplate');
            html2canvas(element, { 
                scale: 2,
                backgroundColor: '#ffffff',
                logging: false,
                useCORS: true
            }).then(canvas => {
                const imgData = canvas.toDataURL('image/png');
                const { jsPDF } = window.jspdf;
                const pdf = new jsPDF('p', 'mm', 'a4');
                const imgProps = pdf.getImageProperties(imgData);
                const pdfWidth = pdf.internal.pageSize.getWidth();
                const pdfHeight = (imgProps.height * pdfWidth) / imgProps.width;
                pdf.addImage(imgData, 'PNG', 0, 0, pdfWidth, pdfHeight);
                pdf.save('Prescription_' + (document.getElementById('prescriptionId')?.textContent || 'record') + '.pdf');
            }).catch(error => {
                console.error('Error generating PDF:', error);
                alert('Error generating PDF. Please try again.');
            });
        }
        
        function printPrescriptionById(prescriptionId) {
            // First load the prescription data
            $.ajax({
                url: 'getPrescriptionForModal.jsp',
                type: 'POST',
                data: { prescription_id: prescriptionId },
                dataType: 'json',
                success: function(response) {
                    if (response.success) {
                        const p = response.prescription;
                        // Populate the modal with data
                        document.getElementById('presPatientName').textContent = p.patient_name || 'Not specified';
                        document.getElementById('presAppointmentId').textContent = '#' + p.appointment_id;
                        document.getElementById('presDoctorName').textContent = p.doctor_name || '-';
                        document.getElementById('presDoctorSpecialty').textContent = p.specialization || 'General Medicine';
                        document.getElementById('doctorSignatureText').textContent = p.doctor_name || '-';
                        document.getElementById('signatureDoctorName').textContent = p.doctor_name || '-';
                        
                        const createdDate = new Date(p.created_at);
                        document.getElementById('presDate').textContent = createdDate.toLocaleDateString();
                        document.getElementById('prescriptionId').textContent = 'PR' + prescriptionId.toString().padStart(4, '0');
                        const validUntil = new Date(createdDate);
                        validUntil.setDate(validUntil.getDate() + 30);
                        document.getElementById('validUntil').textContent = validUntil.toLocaleDateString();
                        
                        document.getElementById('prescriptionText').textContent = p.prescription || "No prescription details available.";
                        document.getElementById('vitalAge').textContent = p.patient_age || '-';
                        document.getElementById('vitalWeight').textContent = p.weight ? p.weight + ' kg' : '-';
                        document.getElementById('vitalHeight').textContent = p.height ? p.height + ' cm' : '-';
                        document.getElementById('vitalBMI').textContent = p.bmi || '-';
                        
                        let bmiCategory = '-';
                        if (p.bmi) { 
                            const bmiValue = parseFloat(p.bmi);
                            if (bmiValue < 18.5) bmiCategory = 'Underweight';
                            else if (bmiValue < 25) bmiCategory = 'Normal';
                            else if (bmiValue < 30) bmiCategory = 'Overweight';
                            else bmiCategory = 'Obese';
                        }
                        document.getElementById('vitalBMICategory').textContent = bmiCategory;
                        document.getElementById('vitalBP').textContent = p.blood_pressure || '-';
                        document.getElementById('vitalSugar').textContent = p.sugar_level || '-';
                        
                        // Small delay to ensure DOM updates, then print directly
                        setTimeout(() => {
                            printPrescription();
                        }, 200);
                    } else {
                        alert('Error: ' + response.message);
                    }
                },
                error: function() { 
                    alert('Failed to load prescription details.'); 
                }
            });
        }
    </script>
</body>
</html>