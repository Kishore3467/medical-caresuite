<%@ page import="java.sql.*, java.util.*, java.text.*" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Patient Management - CareSuite</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/js/bootstrap.bundle.min.js"></script>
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
            background: #f8fff8;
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
            box-shadow: 3px 0 20px rgba(46, 125, 50, 0.1);
        }

        .sidebar-header {
            padding: 1.5rem;
            border-bottom: 1px solid rgba(255, 255, 255, 0.1);
            text-align: center;
            background: var(--primary-dark);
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
            color: white;
            animation: heartbeat 1.2s infinite;
        }

        @keyframes heartbeat {
            0% { transform: scale(1); color: white; }
            30% { transform: scale(1.3); color: #a5d6a7; }
            50% { transform: scale(1.1); color: white; }
            70% { transform: scale(1.3); color: #a5d6a7; }
            100% { transform: scale(1); color: white; }
        }

        .nav-label {
            font-size: 0.75rem;
            text-transform: uppercase;
            letter-spacing: 1px;
            color: rgba(255, 255, 255, 0.7);
            padding: 1rem 1.5rem 0.5rem;
            font-weight: 600;
            background: rgba(255, 255, 255, 0.05);
            margin-top: 0.5rem;
        }

        .nav-item {
            margin: 0.1rem 1rem;
        }

        .nav-link {
            color: rgba(255, 255, 255, 0.9);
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
            background: rgba(255, 255, 255, 0.15);
            color: white;
            transform: translateX(5px);
            border-left: 3px solid white;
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
            padding: 1.5rem;
            background: linear-gradient(135deg, #ffffff, #f8fff8);
            border-radius: var(--radius);
            box-shadow: var(--shadow);
            border-left: 5px solid var(--primary);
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

        .btn-primary {
            background: linear-gradient(135deg, var(--primary), var(--primary-dark));
            border: none;
            padding: 0.75rem 1.5rem;
            border-radius: var(--radius);
            font-weight: 600;
            transition: var(--transition);
            box-shadow: 0 2px 4px rgba(46, 125, 50, 0.2);
        }

        .btn-primary:hover {
            background: linear-gradient(135deg, var(--primary-dark), #155c1a);
            transform: translateY(-2px);
            box-shadow: 0 4px 8px rgba(46, 125, 50, 0.3);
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
            border-left-color: var(--accent);
        }

        .stat-card.male { border-left-color: #1b5e20; }
        .stat-card.female { border-left-color: #e91e63; }
        .stat-card.adult { border-left-color: #4caf50; }

        .stat-icon {
            width: 50px;
            height: 50px;
            border-radius: 12px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1.5rem;
            margin-bottom: 1rem;
            background: rgba(46, 125, 50, 0.1);
            color: var(--primary);
        }

        .stat-card.male .stat-icon { background: rgba(27, 94, 32, 0.1); color: #1b5e20; }
        .stat-card.female .stat-icon { background: rgba(233, 30, 99, 0.1); color: #e91e63; }
        .stat-card.adult .stat-icon { background: rgba(76, 175, 80, 0.1); color: #4caf50; }

        .stat-number {
            font-size: 2rem;
            font-weight: 700;
            color: var(--primary-dark);
            margin-bottom: 0.25rem;
        }

        .stat-label {
            font-size: 0.9rem;
            color: var(--text-muted);
            font-weight: 500;
        }

        .search-filter {
            background: white;
            border-radius: var(--radius);
            padding: 1.5rem;
            margin-bottom: 2rem;
            box-shadow: var(--shadow);
            border: 1px solid var(--border);
        }

        .patient-card {
            background: white;
            border-radius: var(--radius);
            padding: 1.5rem;
            margin-bottom: 1.5rem;
            box-shadow: var(--shadow);
            border: 1px solid var(--border);
            transition: var(--transition);
        }

        .patient-card:hover {
            transform: translateY(-3px);
            box-shadow: var(--shadow-lg);
        }

        .patient-avatar {
            width: 80px;
            height: 80px;
            border-radius: 50%;
            background: linear-gradient(135deg, var(--primary), var(--primary-dark));
            color: white;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 2rem;
            font-weight: bold;
        }

        .patient-info h5 {
            color: var(--primary-dark);
            margin-bottom: 0.5rem;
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

        .badge-gender {
            padding: 0.35rem 0.75rem;
            border-radius: 20px;
            font-size: 0.75rem;
            font-weight: 600;
        }

        .badge-male { 
            background: rgba(27, 94, 32, 0.15); 
            color: #1b5e20; 
            border: 1px solid rgba(27, 94, 32, 0.3);
        }
        .badge-female { 
            background: rgba(233, 30, 99, 0.15); 
            color: #880e4f; 
            border: 1px solid rgba(233, 30, 99, 0.3);
        }

        .data-table {
            background: white;
            border-radius: var(--radius);
            overflow: hidden;
            box-shadow: var(--shadow);
            margin-bottom: 2rem;
            border: 1px solid var(--border);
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
            background-color: rgba(46, 125, 50, 0.02);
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

        .btn-view { background: rgba(46, 125, 50, 0.1); color: var(--primary); }
        .btn-view:hover { background: rgba(46, 125, 50, 0.2); }

        .empty-state {
            text-align: center;
            padding: 3rem 1rem;
            color: var(--text-muted);
            background: white;
            border-radius: var(--radius);
            box-shadow: var(--shadow);
        }

        .empty-state i {
            font-size: 4rem;
            margin-bottom: 1.5rem;
            color: var(--primary);
            opacity: 0.5;
        }

        .empty-state h4 {
            font-size: 1.5rem;
            margin-bottom: 0.5rem;
            color: var(--primary-dark);
        }

        .modal-header-custom {
            background: linear-gradient(135deg, var(--primary), var(--primary-dark));
            color: white;
            border-radius: var(--radius) var(--radius) 0 0;
        }

        @media print {
            .no-print, .sidebar, .top-navbar, .search-filter, .stats-grid, 
            .d-flex.justify-content-end, .modal-footer, .btn, button, .action-btns {
                display: none !important;
            }
            
            .main-content {
                margin-left: 0 !important;
                padding: 0 !important;
            }
            
            .modal {
                position: static !important;
                display: block !important;
                opacity: 1 !important;
                background: white !important;
            }
            
            .modal-dialog {
                max-width: 100% !important;
                margin: 0 !important;
            }
            
            .modal-content {
                border: none !important;
                box-shadow: none !important;
            }
            
            .patient-print-wrapper {
                border: 2px solid black !important;
                padding: 15px !important;
                margin: 10px !important;
            }
            
            @page {
                margin: 1cm;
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

        .form-control:focus, .form-select:focus {
            border-color: var(--primary);
            box-shadow: 0 0 0 0.25rem rgba(46, 125, 50, 0.25);
        }

        .input-group-text {
            background: var(--primary-light);
            border-color: var(--border);
            color: var(--primary-dark);
        }
        
        .fade-in {
            animation: fadeIn 0.5s ease-out;
        }
        
        @keyframes fadeIn {
            from { opacity: 0; transform: translateY(10px); }
            to { opacity: 1; transform: translateY(0); }
        }
        
        .card {
            border: 1px solid #ddd;
            border-radius: 8px;
            margin-bottom: 15px;
        }
        
        .card-body {
            padding: 15px;
        }
        
        .card-title {
            color: #2e7d32;
            margin-bottom: 10px;
            font-size: 0.9rem;
            border-bottom: 1px solid #eee;
            padding-bottom: 5px;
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
    String hospitalPhone = "";
    String hospitalAddress = "";
    String errorMessage = null;

    int totalPatients = 0;
    int maleCount = 0;
    int femaleCount = 0;
    int adultCount = 0;

    List<Map<String, String>> patients = new ArrayList<>();

    Connection conn = null;
    PreparedStatement psNurse = null;
    PreparedStatement ps = null;
    ResultSet rsNurse = null;
    ResultSet rs = null;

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
            hospitalPhone = rsNurse.getString("hospital_phone");
            hospitalAddress = rsNurse.getString("hospital_address");
        }

        if (hospitalId != null) {
            String statsSql = 
                "SELECT " +
                "COUNT(DISTINCT p.id) AS total, " +
                "COUNT(DISTINCT CASE WHEN p.gender = 'Male' THEN p.id END) AS male_count, " +
                "COUNT(DISTINCT CASE WHEN p.gender = 'Female' THEN p.id END) AS female_count, " +
                "COUNT(DISTINCT CASE WHEN p.age >= 18 AND p.age <= 60 THEN p.id END) AS adult_count " +
                "FROM patients p " +
                "JOIN appointments a ON p.id = a.patient_id " +
                "WHERE a.hospital_id = ?";

            ps = conn.prepareStatement(statsSql);
            ps.setInt(1, hospitalId);
            rs = ps.executeQuery();

            if (rs.next()) {
                totalPatients = rs.getInt("total");
                maleCount = rs.getInt("male_count");
                femaleCount = rs.getInt("female_count");
                adultCount = rs.getInt("adult_count");
            }
            rs.close();
            ps.close();

            String patientSql = 
                "SELECT DISTINCT p.id, p.name, p.gender, p.age, p.contact, p.email, p.blood_group " +
                "FROM patients p " +
                "JOIN appointments a ON p.id = a.patient_id " +
                "WHERE a.hospital_id = ? " +
                "ORDER BY p.id DESC";

            ps = conn.prepareStatement(patientSql);
            ps.setInt(1, hospitalId);
            rs = ps.executeQuery();

            while (rs.next()) {
                Map<String, String> patient = new HashMap<>();
                patient.put("id", rs.getString("id"));
                patient.put("name", rs.getString("name"));
                patient.put("gender", rs.getString("gender"));
                patient.put("age", rs.getString("age"));
                patient.put("contact", rs.getString("contact"));
                patient.put("email", rs.getString("email") != null ? rs.getString("email") : "Not provided");
                patient.put("blood_group", rs.getString("blood_group") != null ? rs.getString("blood_group") : "Not specified");
                patients.add(patient);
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
                <a href="nurse_patient.jsp" class="nav-link active">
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

    <div class="main-content">
        <div class="top-navbar no-print">
            <div class="d-flex align-items-center">
                <button class="btn btn-primary d-lg-none me-3" id="sidebarToggle">
                    <i class="fas fa-bars"></i>
                </button>
                <h5 class="mb-0 text-primary">Patient Management</h5>
            </div>
            
            <div class="user-info">
                <div class="d-flex flex-column text-end">
                    <span class="fw-bold text-primary"><%= nurseName %></span>
                    <span class="small text-muted"><%= hospitalName %></span>
                </div>
                <div class="user-avatar">
                    <i class="fas fa-user-nurse"></i>
                </div>
            </div>
        </div>

        <div class="content-wrapper fade-in">
            <div class="page-header no-print">
                <h1>Patient Management</h1>
                <p>Manage and monitor all registered patients</p>
               
            </div>

            <% if (errorMessage != null) { %>
                <div class="alert alert-danger alert-dismissible fade show no-print" role="alert">
                    <i class="fas fa-exclamation-triangle me-2"></i>
                    <%= errorMessage %>
                    <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                </div>
            <% } %>

            <div class="search-filter no-print">
                <div class="row g-3">
                    <div class="col-md-6">
                        <div class="input-group">
                            <span class="input-group-text">
                                <i class="fas fa-search"></i>
                            </span>
                            <input type="text" class="form-control" id="searchInput" 
                                   placeholder="Search patients by name, contact, or email...">
                        </div>
                    </div>
                    <div class="col-md-3">
                        <select class="form-select" id="genderFilter">
                            <option value="">All Genders</option>
                            <option value="Male">Male</option>
                            <option value="Female">Female</option>
                        </select>
                    </div>
                    <div class="col-md-3">
                        <select class="form-select" id="ageFilter">
                            <option value="">All Ages</option>
                            <option value="child">Child (0-17)</option>
                            <option value="adult">Adult (18-60)</option>
                            <option value="senior">Senior (60+)</option>
                        </select>
                    </div>
                </div>
            </div>

            <div class="stats-grid no-print">
                <div class="stat-card">
                    <div class="stat-icon">
                        <i class="fas fa-users"></i>
                    </div>
                    <div class="stat-number"><%= totalPatients %></div>
                    <div class="stat-label">Total Patients</div>
                </div>
                
                <div class="stat-card male">
                    <div class="stat-icon">
                        <i class="fas fa-male"></i>
                    </div>
                    <div class="stat-number"><%= maleCount %></div>
                    <div class="stat-label">Male Patients</div>
                </div>
                
                <div class="stat-card female">
                    <div class="stat-icon">
                        <i class="fas fa-female"></i>
                    </div>
                    <div class="stat-number"><%= femaleCount %></div>
                    <div class="stat-label">Female Patients</div>
                </div>
                
                <div class="stat-card adult">
                    <div class="stat-icon">
                        <i class="fas fa-user"></i>
                    </div>
                    <div class="stat-number"><%= adultCount %></div>
                    <div class="stat-label">Adult Patients</div>
                </div>
            </div>

            <div class="data-table no-print">
                <div class="table-responsive">
                    <table class="table table-hover">
                        <thead>
                            <tr>
                                <th>Patient ID</th>
                                <th>Name</th>
                                <th>Gender</th>
                                <th>Age</th>
                                <th>Contact</th>
                                <th>Blood Group</th>
                                <th>Actions</th>
                            </tr>
                        </thead>
                        <tbody id="patientTableBody">
                            <% if (patients.isEmpty()) { %>
                                <tr>
                                    <td colspan="7" class="text-center py-4">
                                        <div class="empty-state">
                                            <i class="fas fa-user-injured"></i>
                                            <h4>No Patients Found</h4>
                                            <p>There are no patients registered in your hospital.</p>
                                        </div>
                                    </td>
                                </tr>
                            <% } else { 
                                for (Map<String, String> patient : patients) { 
                                    String gender = patient.get("gender");
                                    String name = patient.get("name");
                                    String genderClass = "badge-female";
                                    if ("Male".equalsIgnoreCase(gender)) {
                                        genderClass = "badge-male";
                                    }
                            %>
                                <tr class="patient-row" 
                                    data-patient-id="<%= patient.get("id") %>"
                                    data-name="<%= patient.get("name") %>"
                                    data-gender="<%= patient.get("gender") %>"
                                    data-age="<%= patient.get("age") %>"
                                    data-contact="<%= patient.get("contact") %>"
                                    data-email="<%= patient.get("email") %>"
                                    data-blood-group="<%= patient.get("blood_group") %>"
                                    data-emergency-contact="<%= patient.get("emergency_contact") %>"
                                    data-address="<%= patient.get("address") %>">
                                    <td>#<%= patient.get("id") %></td>
                                    <td>
                                        <div class="fw-bold text-primary"><%= patient.get("name") %></div>
                                        <div class="patient-contact"><%= patient.get("email") %></div>
                                    </td>
                                    <td>
                                        <span class="badge-gender <%= genderClass %>">
                                            <%= patient.get("gender") %>
                                        </span>
                                    </td>
                                    <td><%= patient.get("age") %> years</td>
                                    <td><%= patient.get("contact") %></td>
                                    <td>
                                        <% if (!"Not specified".equals(patient.get("blood_group"))) { %>
                                            <span class="badge bg-danger">
                                                <%= patient.get("blood_group") %>
                                            </span>
                                        <% } else { %>
                                            <span class="text-muted"><%= patient.get("blood_group") %></span>
                                        <% } %>
                                    </td>
                                    <td>
                                        <div class="action-btns">
                                            <button class="btn-action btn-view" 
                                                    onclick="viewPatientDetails('<%= patient.get("id") %>')">
                                                <i class="fas fa-eye"></i>
                                            </button>
                                        </div>
                                    </td>
                                </tr>
                            <% } } %>
                        </tbody>
                    </table>
                </div>
            </div>

            <div class="row g-4 no-print" id="patientCardsView" style="display: none;">
                <% for (Map<String, String> patient : patients) { 
                    String gender = patient.get("gender");
                    String name = patient.get("name");
                    String genderClass = "badge-female";
                    if ("Male".equalsIgnoreCase(gender)) {
                        genderClass = "badge-male";
                    }
                    String initials = "NA";
                    if (name != null && name.length() > 0) {
                        if (name.length() >= 2) {
                            initials = name.substring(0, 2).toUpperCase();
                        } else {
                            initials = name.substring(0, 1).toUpperCase();
                        }
                    }
                %>
                <div class="col-xl-4 col-lg-6 col-md-6 patient-card-item">
                    <div class="patient-card">
                        <div class="row g-3">
                            <div class="col-3">
                                <div class="patient-avatar">
                                    <%= initials %>
                                </div>
                            </div>
                            <div class="col-9">
                                <div class="patient-info">
                                    <h5><%= patient.get("name") %></h5>
                                    <div class="info-item">
                                        <i class="fas fa-venus-mars"></i>
                                        <span><%= patient.get("gender") %>, <%= patient.get("age") %> years</span>
                                    </div>
                                    <div class="info-item">
                                        <i class="fas fa-phone"></i>
                                        <span><%= patient.get("contact") %></span>
                                    </div>
                                    <div class="info-item">
                                        <i class="fas fa-envelope"></i>
                                        <span><%= patient.get("email") %></span>
                                    </div>
                                    <div class="info-item">
                                        <i class="fas fa-tint"></i>
                                        <span><%= patient.get("blood_group") %></span>
                                    </div>
                                    <div class="d-flex justify-content-between align-items-center mt-3">
                                        <button class="btn btn-sm btn-outline-primary" 
                                                onclick="viewPatientDetails('<%= patient.get("id") %>')">
                                            <i class="fas fa-eye me-1"></i>View Details
                                        </button>
                                        <span class="badge bg-light text-dark">
                                            ID: #<%= patient.get("id") %>
                                        </span>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
                <% } %>
            </div>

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
        </div>
    </div>

    <!-- Patient Details Modal -->
    <div class="modal fade" id="patientModal" tabindex="-1">
        <div class="modal-dialog modal-lg">
            <div class="modal-content">
                <div class="modal-header modal-header-custom">
                    <h5 class="modal-title">
                        <i class="fas fa-user-injured me-2"></i>Patient Details
                    </h5>
                    <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
                </div>
                <div class="modal-body" id="patientModalContent">
                    <div class="text-center py-5">
                        <div class="spinner-border text-primary" role="status">
                            <span class="visually-hidden">Loading...</span>
                        </div>
                        <p class="mt-3">Loading patient details...</p>
                    </div>
                </div>
                <div class="modal-footer no-print">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">
                        <i class="fas fa-times me-1"></i>Close
                    </button>
                    <button type="button" class="btn btn-success" id="printPatientBtn">
                        <i class="fas fa-print me-1"></i>Print Record
                    </button>
                </div>
            </div>
        </div>
    </div>

    <!-- Add Patient Modal -->
    <div class="modal fade" id="addPatientModal" tabindex="-1">
        <div class="modal-dialog modal-lg">
            <div class="modal-content">
                <div class="modal-header modal-header-custom">
                    <h5 class="modal-title">
                        <i class="fas fa-user-plus me-2"></i>Add New Patient
                    </h5>
                    <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
                </div>
                <div class="modal-body">
                    <form id="addPatientForm">
                        <div class="row g-3">
                            <div class="col-md-6">
                                <label class="form-label">Full Name *</label>
                                <input type="text" class="form-control" name="name" required>
                            </div>
                            <div class="col-md-6">
                                <label class="form-label">Gender *</label>
                                <select class="form-select" name="gender" required>
                                    <option value="">Select Gender</option>
                                    <option value="Male">Male</option>
                                    <option value="Female">Female</option>
                                </select>
                            </div>
                            <div class="col-md-6">
                                <label class="form-label">Age *</label>
                                <input type="number" class="form-control" name="age" min="0" max="120" required>
                            </div>
                            <div class="col-md-6">
                                <label class="form-label">Contact Number *</label>
                                <input type="tel" class="form-control" name="contact" required>
                            </div>
                            <div class="col-md-6">
                                <label class="form-label">Email Address</label>
                                <input type="email" class="form-control" name="email">
                            </div>
                            <div class="col-md-6">
                                <label class="form-label">Blood Group</label>
                                <select class="form-select" name="blood_group">
                                    <option value="">Select Blood Group</option>
                                    <option value="A+">A+</option>
                                    <option value="A-">A-</option>
                                    <option value="B+">B+</option>
                                    <option value="B-">B-</option>
                                    <option value="AB+">AB+</option>
                                    <option value="AB-">AB-</option>
                                    <option value="O+">O+</option>
                                    <option value="O-">O-</option>
                                </select>
                            </div>
                            <div class="col-md-6">
                                <label class="form-label">Emergency Contact</label>
                                <input type="tel" class="form-control" name="emergency_contact">
                            </div>
                            <div class="col-md-6">
                                <label class="form-label">Address</label>
                                <textarea class="form-control" name="address" rows="2"></textarea>
                            </div>
                        </div>
                        <div class="mt-4 text-end">
                            <button type="button" class="btn btn-secondary me-2" data-bs-dismiss="modal">
                                Cancel
                            </button>
                            <button type="submit" class="btn btn-primary">
                                <i class="fas fa-save me-1"></i>Save Patient
                            </button>
                        </div>
                    </form>
                </div>
            </div>
        </div>
    </div>

    <script>
        // Store hospital data from JSP
        var hospitalData = {
            name: '<%= hospitalName %>',
            phone: '<%= hospitalPhone %>',
            address: '<%= hospitalAddress %>'
        };
        
        // Sidebar toggle for mobile
        document.getElementById('sidebarToggle').addEventListener('click', function() {
            document.querySelector('.sidebar').classList.toggle('active');
        });

        // View toggle between table and card view
        document.getElementById('tableViewBtn').addEventListener('click', function() {
            this.classList.add('active');
            document.getElementById('cardViewBtn').classList.remove('active');
            document.querySelector('.data-table').style.display = 'block';
            document.getElementById('patientCardsView').style.display = 'none';
        });

        document.getElementById('cardViewBtn').addEventListener('click', function() {
            this.classList.add('active');
            document.getElementById('tableViewBtn').classList.remove('active');
            document.querySelector('.data-table').style.display = 'none';
            document.getElementById('patientCardsView').style.display = 'flex';
        });

        // Search functionality
        document.getElementById('searchInput').addEventListener('input', function(e) {
            var searchTerm = e.target.value.toLowerCase();
            var rows = document.querySelectorAll('.patient-row');
            var cards = document.querySelectorAll('.patient-card-item');
            
            for(var i = 0; i < rows.length; i++) {
                var text = rows[i].textContent.toLowerCase();
                rows[i].style.display = text.indexOf(searchTerm) !== -1 ? '' : 'none';
            }
            
            for(var i = 0; i < cards.length; i++) {
                var text = cards[i].textContent.toLowerCase();
                cards[i].style.display = text.indexOf(searchTerm) !== -1 ? '' : 'none';
            }
        });

        // Filter functionality
        document.getElementById('genderFilter').addEventListener('change', filterPatients);
        document.getElementById('ageFilter').addEventListener('change', filterPatients);

        function filterPatients() {
            var genderFilter = document.getElementById('genderFilter').value;
            var ageFilter = document.getElementById('ageFilter').value;
            
            var rows = document.querySelectorAll('.patient-row');
            var cards = document.querySelectorAll('.patient-card-item');
            
            for(var i = 0; i < rows.length; i++) {
                var row = rows[i];
                var genderElem = row.querySelector('.badge-gender');
                if(!genderElem) continue;
                var gender = genderElem.textContent.trim();
                var ageText = row.cells[3].textContent;
                var age = parseInt(ageText);
                
                var genderMatch = !genderFilter || gender === genderFilter;
                var ageMatch = true;
                if(ageFilter === 'child') ageMatch = age < 18;
                else if(ageFilter === 'adult') ageMatch = age >= 18 && age <= 60;
                else if(ageFilter === 'senior') ageMatch = age > 60;
                
                row.style.display = genderMatch && ageMatch ? '' : 'none';
            }
            
            for(var i = 0; i < cards.length; i++) {
                var card = cards[i];
                var genderText = card.querySelector('.info-item:nth-child(2) span');
                if(!genderText) continue;
                var gender = genderText.textContent.split(',')[0].trim();
                var ageMatchResult = card.querySelector('.info-item:nth-child(2) span').textContent.match(/\d+/);
                var age = ageMatchResult ? parseInt(ageMatchResult[0]) : 0;
                
                var genderMatch = !genderFilter || gender === genderFilter;
                var ageMatch = true;
                if(ageFilter === 'child') ageMatch = age < 18;
                else if(ageFilter === 'adult') ageMatch = age >= 18 && age <= 60;
                else if(ageFilter === 'senior') ageMatch = age > 60;
                
                card.style.display = genderMatch && ageMatch ? '' : 'none';
            }
        }

        // Global variable to store current patient data for printing
        var currentPatientData = null;

        // View Patient Details - Fetches data from row attributes
        function viewPatientDetails(patientId) {
            // Show loading state
            document.getElementById('patientModalContent').innerHTML = 
                '<div class="text-center py-5">' +
                    '<div class="spinner-border text-primary" role="status">' +
                        '<span class="visually-hidden">Loading...</span>' +
                    '</div>' +
                    '<p class="mt-3">Loading patient details...</p>' +
                '</div>';
            
            var modal = new bootstrap.Modal(document.getElementById('patientModal'));
            modal.show();
            
            // Get patient data from the row's data attributes
            var row = document.querySelector('.patient-row[data-patient-id="' + patientId + '"]');
            if (row) {
                var patientData = {
                    id: patientId,
                    name: row.getAttribute('data-name') || 'N/A',
                    gender: row.getAttribute('data-gender') || 'N/A',
                    age: row.getAttribute('data-age') || 'N/A',
                    contact: row.getAttribute('data-contact') || 'N/A',
                    email: row.getAttribute('data-email') || 'Not provided',
                    blood_group: row.getAttribute('data-blood-group') || 'Not specified',
                    emergency_contact: row.getAttribute('data-emergency-contact') || 'Not provided',
                    address: row.getAttribute('data-address') || 'Not provided'
                };
                
                displayPatientDetails(patientData);
            } else {
                document.getElementById('patientModalContent').innerHTML = 
                    '<div class="alert alert-danger m-3">' +
                        '<i class="fas fa-exclamation-triangle me-2"></i>' +
                        'Patient data not found.' +
                    '</div>';
            }
        }
        
        function escapeHtml(str) {
            if (!str) return '';
            return String(str).replace(/[&<>]/g, function(m) {
                if (m === '&') return '&amp;';
                if (m === '<') return '&lt;';
                if (m === '>') return '&gt;';
                return m;
            });
        }
        
        function displayPatientDetails(p) {
            currentPatientData = p;
            
            var initials = p.name ? (p.name.substring(0, 2).toUpperCase()) : 'NA';
            var genderClass = p.gender === 'Male' ? 'badge-male' : 'badge-female';
            var bloodGroupHtml = (p.blood_group !== 'Not specified') ? 
                '<span class="badge bg-danger">' + escapeHtml(p.blood_group) + '</span>' : 
                escapeHtml(p.blood_group);
            
            var html = 
                '<div class="patient-print-wrapper" id="patientPrintContent">' +
                    '<div class="row">' +
                        '<div class="col-md-4 text-center mb-4">' +
                            '<div style="width: 150px; height: 150px; border-radius: 50%; background: linear-gradient(135deg, #2e7d32, #1b5e20); color: white; display: flex; align-items: center; justify-content: center; font-size: 3rem; font-weight: bold; margin: 0 auto;">' +
                                escapeHtml(initials) +
                            '</div>' +
                            '<h4 class="mt-3">' + escapeHtml(p.name) + '</h4>' +
                            '<span class="badge bg-primary">ID: #' + p.id + '</span>' +
                        '</div>' +
                        '<div class="col-md-8">' +
                            '<div class="row g-3">' +
                                '<div class="col-md-6">' +
                                    '<div class="card">' +
                                        '<div class="card-body">' +
                                            '<h6 class="card-title text-muted">Personal Info</h6>' +
                                            '<table class="table table-sm">' +
                                                '<tr><td style="width: 40%;"><strong>Gender:</strong></td><td><span class="badge-gender ' + genderClass + '">' + escapeHtml(p.gender) + '</span></td></tr>' +
                                                '<tr><td><strong>Age:</strong></td><td>' + escapeHtml(p.age) + ' years</td></tr>' +
                                                '<tr><td><strong>Blood Group:</strong></td><td>' + bloodGroupHtml + '</td></tr>' +
                                            '</table>' +
                                        '</div>' +
                                    '</div>' +
                                '</div>' +
                                '<div class="col-md-6">' +
                                    '<div class="card">' +
                                        '<div class="card-body">' +
                                            '<h6 class="card-title text-muted">Contact Info</h6>' +
                                            '<table class="table table-sm">' +
                                                '<tr><td style="width: 40%;"><strong>Phone:</strong></td><td>' + escapeHtml(p.contact) + '</td></tr>' +
                                                '<tr><td><strong>Email:</strong></td><td>' + escapeHtml(p.email) + '</td></tr>' +
                                            '</table>' +
                                        '</div>' +
                                    '</div>' +
                                '</div>' +
                                '<div class="col-12">' +
                                    '<div class="card">' +
                                        '<div class="card-body">' +
                                            '<h6 class="card-title text-muted">Address</h6>' +
                                            
                                        '</div>' +
                                    '</div>' +
                                '</div>' +
                            '</div>' +
                        '</div>' +
                    '</div>' +
                '</div>';
            
            document.getElementById('patientModalContent').innerHTML = html;
        }
        
        // Print Patient Details
        document.getElementById('printPatientBtn').addEventListener('click', function() {
            if (!currentPatientData) {
                alert('No patient data to print');
                return;
            }
            
            var initials = currentPatientData.name ? (currentPatientData.name.substring(0, 2).toUpperCase()) : 'NA';
            var genderClass = currentPatientData.gender === 'Male' ? 'badge-male' : 'badge-female';
            var bloodGroupHtml = (currentPatientData.blood_group !== 'Not specified') ? 
                '<span class="badge bg-danger">' + escapeHtml(currentPatientData.blood_group) + '</span>' : 
                escapeHtml(currentPatientData.blood_group);
            
            var currentDate = new Date().toLocaleString();
            
            var printHtml = 
                '<!DOCTYPE html>' +
                '<html>' +
                '<head>' +
                    '<title>Patient Record - ' + escapeHtml(currentPatientData.name) + '</title>' +
                    '<meta charset="UTF-8">' +
                    '<style>' +
                        'body {' +
                            'font-family: Arial, sans-serif;' +
                            'margin: 0;' +
                            'padding: 20px;' +
                            'background: white;' +
                        '}' +
                        '.print-wrapper {' +
                            'max-width: 100%;' +
                            'margin: 0 auto;' +
                            'border: 2px solid black;' +
                            'padding: 20px;' +
                        '}' +
                        '.header {' +
                            'text-align: center;' +
                            'margin-bottom: 30px;' +
                            'border-bottom: 2px solid #2e7d32;' +
                            'padding-bottom: 15px;' +
                        '}' +
                        '.header h2 {' +
                            'color: #2e7d32;' +
                            'margin-bottom: 5px;' +
                        '}' +
                        '.header p {' +
                            'margin: 2px 0;' +
                            'color: #555;' +
                        '}' +
                        '.patient-header {' +
                            'text-align: center;' +
                            'margin-bottom: 20px;' +
                        '}' +
                        '.avatar {' +
                            'width: 120px;' +
                            'height: 120px;' +
                            'border-radius: 50%;' +
                            'background: linear-gradient(135deg, #2e7d32, #1b5e20);' +
                            'color: white;' +
                            'display: flex;' +
                            'align-items: center;' +
                            'justify-content: center;' +
                            'font-size: 2.5rem;' +
                            'font-weight: bold;' +
                            'margin: 0 auto;' +
                        '}' +
                        '.card {' +
                            'border: 1px solid #ddd;' +
                            'margin-bottom: 15px;' +
                            'border-radius: 5px;' +
                            'page-break-inside: avoid;' +
                        '}' +
                        '.card-body {' +
                            'padding: 15px;' +
                        '}' +
                        '.card-title {' +
                            'color: #2e7d32;' +
                            'margin-bottom: 10px;' +
                            'font-size: 1rem;' +
                            'border-bottom: 1px solid #ddd;' +
                            'padding-bottom: 5px;' +
                        '}' +
                        'table {' +
                            'width: 100%;' +
                            'border-collapse: collapse;' +
                        '}' +
                        'td {' +
                            'padding: 6px;' +
                        '}' +
                        '.badge-gender {' +
                            'padding: 3px 10px;' +
                            'border-radius: 20px;' +
                            'font-size: 0.75rem;' +
                            'display: inline-block;' +
                        '}' +
                        '.badge-male { background: rgba(27, 94, 32, 0.15); color: #1b5e20; }' +
                        '.badge-female { background: rgba(233, 30, 99, 0.15); color: #880e4f; }' +
                        '.badge.bg-danger { background: #d32f2f; color: white; padding: 3px 8px; border-radius: 12px; }' +
                        '.footer {' +
                            'text-align: center;' +
                            'margin-top: 30px;' +
                            'padding-top: 15px;' +
                            'border-top: 1px solid #ddd;' +
                            'font-size: 0.7rem;' +
                            'color: #777;' +
                        '}' +
                        '@media print {' +
                            '@page {' +
                                'margin: 0.5cm;' +
                                'size: A4;' +
                            '}' +
                            'body {' +
                                'margin: 0;' +
                                'padding: 0;' +
                            '}' +
                        '}' +
                    '</style>' +
                '</head>' +
                '<body>' +
                    '<div class="print-wrapper">' +
                        '<div class="header">' +
                            '<h2>' + escapeHtml(hospitalData.name) + '</h2>' +
                            '<p>' + escapeHtml(hospitalData.phone) + '</p>' +
                            '<p>' + escapeHtml(hospitalData.address) + '</p>' +
                            '<hr style="border: 1px solid #2e7d32; margin: 10px 0;">' +
                            '<h3>Patient Medical Record</h3>' +
                            '<p>Printed on: ' + currentDate + '</p>' +
                        '</div>' +
                        '<div class="patient-header">' +
                            '<div class="avatar">' + escapeHtml(initials) + '</div>' +
                            '<h3 style="margin-top: 10px;">' + escapeHtml(currentPatientData.name) + '</h3>' +
                            '<span style="background: #2e7d32; color: white; padding: 3px 12px; border-radius: 20px;">ID: #' + currentPatientData.id + '</span>' +
                        '</div>' +
                        '<div style="display: flex; flex-wrap: wrap; gap: 15px;">' +
                            '<div style="flex: 1; min-width: 250px;">' +
                                '<div class="card">' +
                                    '<div class="card-body">' +
                                        '<h6 class="card-title">Personal Information</h6>' +
                                        '<table>' +
                                            '<tr><td style="width: 40%;"><strong>Gender:</strong></td><td><span class="badge-gender ' + genderClass + '">' + escapeHtml(currentPatientData.gender) + '</span></td></tr>' +
                                            '<tr><td><strong>Age:</strong></td><td>' + escapeHtml(currentPatientData.age) + ' years</td></tr>' +
                                            '<tr><td><strong>Blood Group:</strong></td><td>' + bloodGroupHtml + '</td></tr>' +
                                        '</table>' +
                                    '</div>' +
                                '</div>' +
                            '</div>' +
                            '<div style="flex: 1; min-width: 250px;">' +
                                '<div class="card">' +
                                    '<div class="card-body">' +
                                        '<h6 class="card-title">Contact Information</h6>' +
                                        '<table>' +
                                            '<tr><td style="width: 40%;"><strong>Phone:</strong></td><td>' + escapeHtml(currentPatientData.contact) + '</td></tr>' +
                                            '<tr><td><strong>Email:</strong></td><td>' + escapeHtml(currentPatientData.email) + '</td></tr>' +
                                            
                                        '</table>' +
                                    '</div>' +
                                '</div>' +
                            '</div>' +
                        '</div>' +
                        '<div class="card">' +
                            '<div class="card-body">' +
                                
                            '</div>' +
                        '</div>' +
                        '<div class="footer">' +
                            '<p>Electronically generated medical record from CareSuite Hospital Management System</p>' +
                            '<p>This is a computer-generated document. No signature required.</p>' +
                        '</div>' +
                    '</div>' +
                '</body>' +
                '</html>';
            
            var printWindow = window.open('', '_blank');
            printWindow.document.write(printHtml);
            printWindow.document.close();
            printWindow.print();
        });

        // Add Patient Form Submission
        document.getElementById('addPatientForm').addEventListener('submit', function(e) {
            e.preventDefault();
            
            var formData = new FormData(this);
            var name = formData.get('name');
            var gender = formData.get('gender');
            var age = formData.get('age');
            var contact = formData.get('contact');
            
            if (!name || !gender || !age || !contact) {
                alert('Please fill all required fields');
                return;
            }
            
            var modal = bootstrap.Modal.getInstance(document.getElementById('addPatientModal'));
            modal.hide();
            alert('Patient added successfully!');
            location.reload();
        });
    </script>
</body>
</html>