<%@ page import="java.sql.*, java.util.*, java.text.*" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Nurse Dashboard - CareSuite</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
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

        /* Main Content */
        .main-content {
            margin-left: 250px;
            min-height: 100vh;
            transition: all 0.3s;
        }

        /* Top Navbar */
        .top-navbar {
            background: white;
            padding: 0.75rem 2rem;
            border-bottom: 1px solid var(--border);
            box-shadow: var(--shadow);
            position: sticky;
            top: 0;
            z-index: 999;
            display: flex;
            justify-content: space-between;
            align-items: center;
            flex-wrap: wrap;
            gap: 1rem;
        }

        .user-info {
            display: flex;
            align-items: center;
            gap: 15px;
            background: var(--primary-light);
            padding: 0.5rem 1.25rem;
            border-radius: 50px;
            border: 1px solid var(--border);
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

        /* Sidebar Toggle Button */
        #sidebarToggle {
            background: linear-gradient(135deg, var(--primary), var(--primary-dark));
            border: none;
            padding: 0.5rem 1rem;
            border-radius: 8px;
            color: white;
        }

        #sidebarToggle:hover {
            background: linear-gradient(135deg, var(--primary-dark), #155c1a);
            transform: translateY(-2px);
        }

        /* Content Wrapper */
        .content-wrapper {
            padding: 2rem;
        }

        /* Page Header */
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

        /* Stats Cards */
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

        .stat-card.pending { border-left-color: var(--warning); }
        .stat-card.confirmed { border-left-color: var(--secondary); }
        .stat-card.completed { border-left-color: var(--primary); }
        .stat-card.cancelled { border-left-color: var(--danger); }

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

        .stat-card.pending .stat-icon { background: rgba(255, 152, 0, 0.1); color: var(--warning); }
        .stat-card.confirmed .stat-icon { background: rgba(76, 175, 80, 0.1); color: var(--secondary); }
        .stat-card.cancelled .stat-icon { background: rgba(244, 67, 54, 0.1); color: var(--danger); }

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

        /* Charts */
        .chart-container {
            background: white;
            border-radius: var(--radius);
            padding: 1.5rem;
            margin-bottom: 2rem;
            box-shadow: var(--shadow);
            border: 1px solid var(--border);
        }

        .chart-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 1.5rem;
        }

        .chart-header h3 {
            font-size: 1.25rem;
            font-weight: 600;
            color: var(--primary-dark);
            margin: 0;
        }

        /* Tabs */
        .nav-tabs-custom {
            border: none;
            background: white;
            border-radius: var(--radius);
            padding: 0.5rem;
            margin-bottom: 2rem;
            box-shadow: var(--shadow);
        }

        .nav-tabs-custom .nav-item {
            margin: 0;
        }

        .nav-tabs-custom .nav-link {
            border: none;
            padding: 1rem 2rem;
            font-weight: 600;
            color: var(--text-muted);
            transition: var(--transition);
            border-radius: 8px;
        }

        .nav-tabs-custom .nav-link:hover {
            color: var(--primary);
            background: rgba(46, 125, 50, 0.05);
        }

        .nav-tabs-custom .nav-link.active {
            color: var(--primary);
            background: rgba(46, 125, 50, 0.1);
            box-shadow: 0 2px 8px rgba(46, 125, 50, 0.2);
        }

        /* Table */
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

        .status-badge {
            padding: 0.35rem 0.75rem;
            border-radius: 20px;
            font-size: 0.75rem;
            font-weight: 600;
            letter-spacing: 0.3px;
            display: inline-block;
        }

        .badge-pending { background: rgba(255, 152, 0, 0.15); color: #856404; border: 1px solid rgba(255, 152, 0, 0.3); }
        .badge-confirmed { background: rgba(76, 175, 80, 0.15); color: #155724; border: 1px solid rgba(76, 175, 80, 0.3); }
        .badge-completed { background: rgba(46, 125, 50, 0.15); color: var(--primary-dark); border: 1px solid rgba(46, 125, 50, 0.3); }
        .badge-cancelled { background: rgba(244, 67, 54, 0.15); color: #721c24; border: 1px solid rgba(244, 67, 54, 0.3); }

        /* Action Buttons */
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
        
        .btn-edit { background: rgba(255, 152, 0, 0.1); color: var(--warning); }
        .btn-edit:hover { background: rgba(255, 152, 0, 0.2); }
        
        .btn-delete { background: rgba(244, 67, 54, 0.1); color: var(--danger); }
        .btn-delete:hover { background: rgba(244, 67, 54, 0.2); }

        /* Empty State */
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

        /* Modal */
        .modal-header-custom {
            background: linear-gradient(135deg, var(--primary), var(--primary-dark));
            color: white;
            border-radius: var(--radius) var(--radius) 0 0;
        }

        /* Buttons */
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

        .btn-success {
            background: linear-gradient(135deg, #4caf50, #2e7d32);
            border: none;
            padding: 0.75rem 1.5rem;
            border-radius: var(--radius);
            font-weight: 600;
            transition: var(--transition);
        }

        .btn-success:hover {
            background: linear-gradient(135deg, #2e7d32, #1b5e20);
            transform: translateY(-2px);
        }

        /* Alerts */
        .alert {
            border-radius: var(--radius);
            border: none;
            box-shadow: var(--shadow);
        }

        .alert-danger {
            background: #ffebee;
            color: var(--danger);
            border-left: 4px solid var(--danger);
        }

        /* Info Cards */
        .info-card {
            background: white;
            border-radius: var(--radius);
            padding: 1.5rem;
            margin-bottom: 1.5rem;
            box-shadow: var(--shadow);
            border-top: 3px solid var(--primary);
        }
        
        .info-card h6 {
            color: var(--primary-dark);
            font-weight: 600;
            margin-bottom: 1rem;
            display: flex;
            align-items: center;
            gap: 10px;
        }
        
        .info-card i {
            color: var(--primary);
        }
        
        /* Date and Time Styling */
        .datetime-cell {
            font-weight: 500;
            color: var(--primary-dark);
        }
        
        .datetime-cell .time {
            color: var(--primary);
            font-weight: 600;
        }
        
        /* Patient Contact */
        .patient-contact {
            color: var(--text-muted);
            font-size: 0.9rem;
        }
        
        /* Doctor Specialization */
        .doctor-specialty {
            color: var(--primary);
            font-weight: 500;
            font-size: 0.9rem;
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
                padding: 0.75rem 1rem;
            }
            
            .content-wrapper {
                padding: 1rem;
            }
            
            .stats-grid {
                grid-template-columns: 1fr;
            }
            
            .nav-tabs-custom .nav-link {
                padding: 0.75rem 1rem;
                font-size: 0.9rem;
            }
            
            .user-info {
                padding: 0.35rem 1rem;
            }
            
            .user-avatar {
                width: 35px;
                height: 35px;
                font-size: 1rem;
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

        @keyframes heartbeat {
            0% {
                transform: scale(1);
                color: white;
            }
            30% {
                transform: scale(1.3);
                color: #a5d6a7;
            }
            50% {
                transform: scale(1.1);
                color: white;
            }
            70% {
                transform: scale(1.3);
                color: #a5d6a7;
            }
            100% {
                transform: scale(1);
                color: white;
            }
        }

        .fade-in {
            animation: fadeIn 0.5s ease-out;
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
    String errorMessage = null;

    // Stats
    int totalAppointments = 0;
    int pendingCount = 0;
    int confirmedCount = 0;
    int completedCount = 0;
    int cancelledCount = 0;
    int todayCount = 0;

    Connection conn = null;
    PreparedStatement psNurse = null;
    PreparedStatement ps = null;
    ResultSet rsNurse = null;
    ResultSet rs = null;

    // Separate lists for each filter
    List<Map<String, String>> allAppointments = new ArrayList<>();
    List<Map<String, String>> todayAppointments = new ArrayList<>();
    List<Map<String, String>> pendingAppointments = new ArrayList<>();
    List<Map<String, String>> upcomingAppointments = new ArrayList<>();

    SimpleDateFormat dateFormat = new SimpleDateFormat("yyyy-MM-dd");
    SimpleDateFormat displayDateFormat = new SimpleDateFormat("MMM dd, yyyy");
    String todayDate = dateFormat.format(new java.util.Date());

    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        conn = DriverManager.getConnection(
            "jdbc:mysql://findmyflat-db-poc.mysql.database.azure.com:3306/mediconnect" +
            "?useSSL=true&requireSSL=true&verifyServerCertificate=false&allowPublicKeyRetrieval=true",
            "fmfadmin",
            "@Azure#2025Db!"
        );

        // Get nurse info with hospital details
        psNurse = conn.prepareStatement(
            "SELECT n.id, n.name, n.hospital_id, h.name AS hospital_name " +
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
        }

        if (hospitalId != null) {
            // Stats count query
            String countSql = "SELECT status, COUNT(*) AS count FROM appointments " +
                              "WHERE hospital_id = ? GROUP BY status";

            ps = conn.prepareStatement(countSql);
            ps.setInt(1, hospitalId);
            rs = ps.executeQuery();

            while (rs.next()) {
                String status = rs.getString("status");
                int count = rs.getInt("count");
                totalAppointments += count;

                switch (status) {
                    case "pending":   pendingCount = count;   break;
                    case "confirmed": confirmedCount = count; break;
                    case "completed": completedCount = count; break;
                    case "cancelled": cancelledCount = count; break;
                }
            }
            rs.close();
            ps.close();

            // Fetch all appointments
            String sql = "SELECT a.id, a.appointment_date, a.appointment_time, a.status, " +
                         "p.name AS patient_name, p.contact AS patient_contact, p.email AS patient_email, p.age AS patient_age, p.gender AS patient_gender, " +
                         "d.name AS doctor_name, d.specialization, d.contact AS doctor_contact, " +
                         "h.name AS hospital_name, h.location " +
                         "FROM appointments a " +
                         "JOIN patients p ON a.patient_id = p.id " +
                         "JOIN doctors d ON a.doctor_id = d.id " +
                         "JOIN hospitals h ON a.hospital_id = h.id " +
                         "WHERE a.hospital_id = ? " +
                         "ORDER BY a.appointment_date DESC, a.appointment_time DESC";

            ps = conn.prepareStatement(sql);
            ps.setInt(1, hospitalId);
            rs = ps.executeQuery();

            while (rs.next()) {
                String apptDate = rs.getString("appointment_date");
                String status = rs.getString("status");
                
                Map<String, String> appt = new HashMap<>();
                appt.put("id", rs.getString("id"));
                appt.put("date", apptDate);
                appt.put("time", rs.getString("appointment_time"));
                appt.put("status", status);
                appt.put("doctor", rs.getString("doctor_name"));
                appt.put("specialization", rs.getString("specialization"));
                appt.put("doctor_contact", rs.getString("doctor_contact"));
                appt.put("patient", rs.getString("patient_name"));
                appt.put("patient_contact", rs.getString("patient_contact"));
                appt.put("patient_email", rs.getString("patient_email"));
                appt.put("patient_age", rs.getString("patient_age"));
                appt.put("patient_gender", rs.getString("patient_gender"));
                appt.put("hospital", rs.getString("hospital_name"));
                appt.put("location", rs.getString("location"));
                
                // Add to all appointments
                allAppointments.add(appt);
                
                // Add to today's appointments if date matches today
                if (apptDate != null && apptDate.equals(todayDate)) {
                    todayCount++;
                    todayAppointments.add(appt);
                }
                
                // Add to pending appointments
                if ("pending".equals(status)) {
                    pendingAppointments.add(appt);
                }
                
                // Add to upcoming appointments (future dates)
                if (apptDate != null && apptDate.compareTo(todayDate) > 0) {
                    upcomingAppointments.add(appt);
                }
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
                <a href="nurse_appointments.jsp" class="nav-link active ">
                    <i class="fas fa-calendar-check"></i>
                    <span>Appointments</span>
                </a>
            </div>
            <div class="nav-item">
                <a href="nurse_patient.jsp" class="nav-link ">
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
                <a href="#" class="nav-link">
                    <i class="fas fa-question-circle"></i>
                    <span>Help Center</span>
                </a>
            </div>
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
            <div class="d-flex align-items-center gap-3">
                <button class="btn btn-primary d-lg-none" id="sidebarToggle">
                    <i class="fas fa-bars"></i>
                </button>
                <h5 class="mb-0 text-primary">Nurse Dashboard</h5>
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

        <!-- Content Wrapper -->
        <div class="content-wrapper fade-in">
            <!-- Page Header -->
            <div class="page-header">
                <h1>Appointment Management</h1>
                <p>Manage and monitor all hospital appointments</p>
            </div>

            <!-- Error Message -->
            <% if (errorMessage != null) { %>
                <div class="alert alert-danger alert-dismissible fade show" role="alert">
                    <i class="fas fa-exclamation-triangle me-2"></i>
                    <%= errorMessage %>
                    <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                </div>
            <% } %>

            <!-- Stats Cards -->
            <div class="stats-grid">
                <div class="stat-card">
                    <div class="stat-icon">
                        <i class="fas fa-calendar-alt"></i>
                    </div>
                    <div class="stat-number"><%= totalAppointments %></div>
                    <div class="stat-label">Total Appointments</div>
                </div>
                
                <div class="stat-card pending">
                    <div class="stat-icon">
                        <i class="fas fa-clock"></i>
                    </div>
                    <div class="stat-number"><%= pendingCount %></div>
                    <div class="stat-label">Pending</div>
                </div>
                
                <div class="stat-card confirmed">
                    <div class="stat-icon">
                        <i class="fas fa-check-circle"></i>
                    </div>
                    <div class="stat-number"><%= confirmedCount %></div>
                    <div class="stat-label">Confirmed</div>
                </div>
                
                <div class="stat-card cancelled">
                    <div class="stat-icon">
                        <i class="fas fa-times-circle"></i>
                    </div>
                    <div class="stat-number"><%= cancelledCount %></div>
                    <div class="stat-label">Cancelled</div>
                </div>
            </div>

            <!-- Charts Section -->
            <div class="row mb-4">
                <div class="col-lg-6 mb-4">
                    <div class="chart-container">
                        <div class="chart-header">
                            <h3><i class="fas fa-chart-pie text-primary me-2"></i>Status Distribution</h3>
                        </div>
                        <canvas id="statusChart" height="250"></canvas>
                    </div>
                </div>
                <div class="col-lg-6 mb-4">
                    <div class="chart-container">
                        <div class="chart-header">
                            <h3><i class="fas fa-chart-line text-primary me-2"></i>Weekly Trend</h3>
                        </div>
                        <canvas id="trendChart" height="250"></canvas>
                    </div>
                </div>
            </div>

            <!-- Tabs -->
            <ul class="nav nav-tabs nav-tabs-custom" id="appointmentsTab" role="tablist">
                <li class="nav-item" role="presentation">
                    <button class="nav-link active" id="all-tab" data-bs-toggle="tab" data-bs-target="#all" type="button">
                        <i class="fas fa-list me-2"></i>All Appointments <span class="badge bg-secondary ms-1"><%= allAppointments.size() %></span>
                    </button>
                </li>
                <li class="nav-item" role="presentation">
                    <button class="nav-link" id="today-tab" data-bs-toggle="tab" data-bs-target="#today" type="button">
                        <i class="fas fa-calendar-day me-2"></i>Today's Appointments <span class="badge bg-secondary ms-1"><%= todayAppointments.size() %></span>
                    </button>
                </li>
                <li class="nav-item" role="presentation">
                    <button class="nav-link" id="pending-tab" data-bs-toggle="tab" data-bs-target="#pending" type="button">
                        <i class="fas fa-clock me-2"></i>Pending <span class="badge bg-secondary ms-1"><%= pendingAppointments.size() %></span>
                    </button>
                </li>
                <li class="nav-item" role="presentation">
                    <button class="nav-link" id="upcoming-tab" data-bs-toggle="tab" data-bs-target="#upcoming" type="button">
                        <i class="fas fa-calendar-week me-2"></i>Upcoming <span class="badge bg-secondary ms-1"><%= upcomingAppointments.size() %></span>
                    </button>
                </li>
            </ul>

            <!-- Tab Content -->
            <div class="tab-content" id="appointmentsTabContent">
                <!-- All Appointments Tab -->
                <div class="tab-pane fade show active" id="all" role="tabpanel">
                    <% if (allAppointments.isEmpty()) { %>
                        <div class="empty-state">
                            <i class="fas fa-calendar-times"></i>
                            <h4>No Appointments Found</h4>
                            <p>There are no appointments scheduled for your hospital.</p>
                        </div>
                    <% } else { %>
                        <div class="data-table">
                            <div class="table-responsive">
                                <table class="table table-hover">
                                    <thead>
                                        <tr>
                                            <th>Patient</th>
                                            <th>Doctor</th>
                                            <th>Date & Time</th>
                                            <th>Status</th>
                                            <th>Actions</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <% for (Map<String, String> appt : allAppointments) { 
                                            String statusClass = "badge-" + appt.get("status");
                                            String formattedDate = "";
                                            if (appt.get("date") != null) {
                                                try {
                                                    java.util.Date apptDate = dateFormat.parse(appt.get("date"));
                                                    formattedDate = displayDateFormat.format(apptDate);
                                                } catch (Exception e) {
                                                    formattedDate = appt.get("date");
                                                }
                                            }
                                        %>
                                        <tr>
                                            <td>
                                                <div class="fw-bold text-primary"><%= appt.get("patient") %></div>
                                                <div class="patient-contact"><i class="fas fa-phone me-1"></i><%= appt.get("patient_contact") %></div>
                                            </td>
                                            <td>
                                                <div class="fw-bold">Dr. <%= appt.get("doctor") %></div>
                                                <div class="doctor-specialty"><%= appt.get("specialization") %></div>
                                            </td>
                                            <td>
                                                <div class="datetime-cell"><%= formattedDate %></div>
                                                <div class="time"><i class="fas fa-clock me-1"></i><%= appt.get("time") %></div>
                                            </td>
                                            <td>
                                                <span class="status-badge <%= statusClass %>">
                                                    <%= appt.get("status").toUpperCase() %>
                                                </span>
                                            </td>
                                            <td>
                                                <div class="action-btns">
                                                    <button class="btn-action btn-view" onclick='viewAppointment(<%= appt.get("id") %>, <%= new org.json.JSONObject(appt).toString() %>)' 
                                                            title="View Details">
                                                        <i class="fas fa-eye"></i>
                                                    </button>
                                                </div>
                                            </td>
                                        </tr>
                                        <% } %>
                                    </tbody>
                                </table>
                            </div>
                        </div>
                    <% } %>
                </div>

                <!-- Today's Appointments Tab -->
                <div class="tab-pane fade" id="today" role="tabpanel">
                    <% if (todayAppointments.isEmpty()) { %>
                        <div class="empty-state">
                            <i class="fas fa-calendar-day"></i>
                            <h4>No Appointments Today</h4>
                            <p>There are no appointments scheduled for today.</p>
                        </div>
                    <% } else { %>
                        <div class="data-table">
                            <div class="table-responsive">
                                <table class="table table-hover">
                                    <thead>
                                        <tr>
                                            <th>Patient</th>
                                            <th>Doctor</th>
                                            <th>Time</th>
                                            <th>Status</th>
                                            <th>Actions</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <% for (Map<String, String> appt : todayAppointments) { 
                                            String statusClass = "badge-" + appt.get("status");
                                        %>
                                        <tr>
                                            <td>
                                                <div class="fw-bold text-primary"><%= appt.get("patient") %></div>
                                                <div class="patient-contact"><i class="fas fa-phone me-1"></i><%= appt.get("patient_contact") %></div>
                                            </td>
                                            <td>
                                                <div class="fw-bold">Dr. <%= appt.get("doctor") %></div>
                                                <div class="doctor-specialty"><%= appt.get("specialization") %></div>
                                            </td>
                                            <td class="time"><i class="fas fa-clock me-1"></i><%= appt.get("time") %></td>
                                            <td>
                                                <span class="status-badge <%= statusClass %>">
                                                    <%= appt.get("status").toUpperCase() %>
                                                </span>
                                            </td>
                                            <td>
                                                <div class="action-btns">
                                                    <button class="btn-action btn-view" onclick='viewAppointment(<%= appt.get("id") %>, <%= new org.json.JSONObject(appt).toString() %>)' 
                                                            title="View Details">
                                                        <i class="fas fa-eye"></i>
                                                    </button>
                                                </div>
                                            </td>
                                        </tr>
                                        <% } %>
                                    </tbody>
                                </table>
                            </div>
                        </div>
                    <% } %>
                </div>

                <!-- Pending Tab -->
                <div class="tab-pane fade" id="pending" role="tabpanel">
                    <% if (pendingAppointments.isEmpty()) { %>
                        <div class="empty-state">
                            <i class="fas fa-clock"></i>
                            <h4>No Pending Appointments</h4>
                            <p>There are no pending appointments at this time.</p>
                        </div>
                    <% } else { %>
                        <div class="data-table">
                            <div class="table-responsive">
                                <table class="table table-hover">
                                    <thead>
                                        <tr>
                                            <th>Patient</th>
                                            <th>Doctor</th>
                                            <th>Date & Time</th>
                                            <th>Status</th>
                                            <th>Actions</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <% for (Map<String, String> appt : pendingAppointments) { 
                                            String statusClass = "badge-" + appt.get("status");
                                            String formattedDate = "";
                                            if (appt.get("date") != null) {
                                                try {
                                                    java.util.Date apptDate = dateFormat.parse(appt.get("date"));
                                                    formattedDate = displayDateFormat.format(apptDate);
                                                } catch (Exception e) {
                                                    formattedDate = appt.get("date");
                                                }
                                            }
                                        %>
                                        <tr>
                                            <td>
                                                <div class="fw-bold text-primary"><%= appt.get("patient") %></div>
                                                <div class="patient-contact"><i class="fas fa-phone me-1"></i><%= appt.get("patient_contact") %></div>
                                            </td>
                                            <td>
                                                <div class="fw-bold">Dr. <%= appt.get("doctor") %></div>
                                                <div class="doctor-specialty"><%= appt.get("specialization") %></div>
                                            </td>
                                            <td>
                                                <div class="datetime-cell"><%= formattedDate %></div>
                                                <div class="time"><i class="fas fa-clock me-1"></i><%= appt.get("time") %></div>
                                            </td>
                                            <td>
                                                <span class="status-badge <%= statusClass %>">
                                                    <%= appt.get("status").toUpperCase() %>
                                                </span>
                                            </td>
                                            <td>
                                                <div class="action-btns">
                                                    <button class="btn-action btn-view" onclick='viewAppointment(<%= appt.get("id") %>, <%= new org.json.JSONObject(appt).toString() %>)' 
                                                            title="View Details">
                                                        <i class="fas fa-eye"></i>
                                                    </button>
                                                </div>
                                            </td>
                                        </tr>
                                        <% } %>
                                    </tbody>
                                </table>
                            </div>
                        </div>
                    <% } %>
                </div>

                <!-- Upcoming Tab -->
                <div class="tab-pane fade" id="upcoming" role="tabpanel">
                    <% if (upcomingAppointments.isEmpty()) { %>
                        <div class="empty-state">
                            <i class="fas fa-calendar-week"></i>
                            <h4>No Upcoming Appointments</h4>
                            <p>There are no upcoming appointments scheduled.</p>
                        </div>
                    <% } else { %>
                        <div class="data-table">
                            <div class="table-responsive">
                                <table class="table table-hover">
                                    <thead>
                                        <tr>
                                            <th>Patient</th>
                                            <th>Doctor</th>
                                            <th>Date & Time</th>
                                            <th>Status</th>
                                            <th>Actions</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <% for (Map<String, String> appt : upcomingAppointments) { 
                                            String statusClass = "badge-" + appt.get("status");
                                            String formattedDate = "";
                                            if (appt.get("date") != null) {
                                                try {
                                                    java.util.Date apptDate = dateFormat.parse(appt.get("date"));
                                                    formattedDate = displayDateFormat.format(apptDate);
                                                } catch (Exception e) {
                                                    formattedDate = appt.get("date");
                                                }
                                            }
                                        %>
                                        <tr>
                                            <td>
                                                <div class="fw-bold text-primary"><%= appt.get("patient") %></div>
                                                <div class="patient-contact"><i class="fas fa-phone me-1"></i><%= appt.get("patient_contact") %></div>
                                            </td>
                                            <td>
                                                <div class="fw-bold">Dr. <%= appt.get("doctor") %></div>
                                                <div class="doctor-specialty"><%= appt.get("specialization") %></div>
                                            </td>
                                            <td>
                                                <div class="datetime-cell"><%= formattedDate %></div>
                                                <div class="time"><i class="fas fa-clock me-1"></i><%= appt.get("time") %></div>
                                            </td>
                                            <td>
                                                <span class="status-badge <%= statusClass %>">
                                                    <%= appt.get("status").toUpperCase() %>
                                                </span>
                                            </td>
                                            <td>
                                                <div class="action-btns">
                                                    <button class="btn-action btn-view" onclick='viewAppointment(<%= appt.get("id") %>, <%= new org.json.JSONObject(appt).toString() %>)' 
                                                            title="View Details">
                                                        <i class="fas fa-eye"></i>
                                                    </button>
                                                </div>
                                            </td>
                                        </tr>
                                        <% } %>
                                    </tbody>
                                </table>
                            </div>
                        </div>
                    <% } %>
                </div>
            </div>
        </div>
    </div>

    <!-- Appointment Details Modal -->
    <div class="modal fade" id="appointmentModal" tabindex="-1">
        <div class="modal-dialog modal-lg">
            <div class="modal-content">
                <div class="modal-header modal-header-custom">
                    <h5 class="modal-title">
                        <i class="fas fa-calendar-check me-2"></i>Appointment Details
                    </h5>
                    <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
                </div>
                <div class="modal-body" id="modalContent">
                    <!-- Content will be loaded here -->
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">
                        <i class="fas fa-times me-1"></i> Close
                    </button>
                    <button type="button" class="btn btn-primary" onclick="printDetails()">
                        <i class="fas fa-print me-1"></i> Print
                    </button>
                </div>
            </div>
        </div>
    </div>

    <script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        // Sidebar toggle for mobile
        document.getElementById('sidebarToggle').addEventListener('click', function() {
            document.querySelector('.sidebar').classList.toggle('active');
        });

        // Close sidebar when clicking outside on mobile
        document.addEventListener('click', function(event) {
            if (window.innerWidth <= 768) {
                const sidebar = document.querySelector('.sidebar');
                const toggleBtn = document.getElementById('sidebarToggle');
                if (sidebar && toggleBtn && 
                    !sidebar.contains(event.target) && 
                    !toggleBtn.contains(event.target)) {
                    sidebar.classList.remove('active');
                }
            }
        });

        // Initialize Charts
        document.addEventListener('DOMContentLoaded', function() {
            // Status Distribution Chart
            const statusCtx = document.getElementById('statusChart').getContext('2d');
            new Chart(statusCtx, {
                type: 'doughnut',
                data: {
                    labels: ['Pending', 'Confirmed', 'Completed', 'Cancelled'],
                    datasets: [{
                        data: [<%= pendingCount %>, <%= confirmedCount %>, <%= completedCount %>, <%= cancelledCount %>],
                        backgroundColor: ['#ff9800', '#4caf50', '#2e7d32', '#f44336'],
                        borderWidth: 2,
                        borderColor: '#fff',
                        hoverOffset: 15
                    }]
                },
                options: {
                    responsive: true,
                    maintainAspectRatio: true,
                    plugins: {
                        legend: {
                            position: 'bottom',
                            labels: {
                                padding: 20,
                                usePointStyle: true
                            }
                        }
                    },
                    cutout: '60%'
                }
            });

            // Weekly Trend Chart (Sample data - can be replaced with real data from database)
            const trendCtx = document.getElementById('trendChart').getContext('2d');
            new Chart(trendCtx, {
                type: 'line',
                data: {
                    labels: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
                    datasets: [{
                        label: 'Appointments',
                        data: [<%= Math.random() * 20 %>, <%= Math.random() * 20 %>, <%= Math.random() * 20 %>, <%= Math.random() * 20 %>, <%= Math.random() * 20 %>, <%= Math.random() * 20 %>, <%= Math.random() * 20 %>],
                        borderColor: '#2e7d32',
                        backgroundColor: 'rgba(46, 125, 50, 0.1)',
                        borderWidth: 3,
                        fill: true,
                        tension: 0.4
                    }]
                },
                options: {
                    responsive: true,
                    maintainAspectRatio: true,
                    scales: {
                        y: {
                            beginAtZero: true,
                            grid: {
                                drawBorder: false
                            }
                        },
                        x: {
                            grid: {
                                display: false
                            }
                        }
                    }
                }
            });
        });

        // View Appointment Details
        function viewAppointment(id, appointmentData) {
            const modalContent = document.getElementById('modalContent');
            
            // Format date for display
            let formattedDate = appointmentData.date;
            if (appointmentData.date) {
                const dateParts = appointmentData.date.split('-');
                if (dateParts.length === 3) {
                    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
                    formattedDate = months[parseInt(dateParts[1]) - 1] + ' ' + parseInt(dateParts[2]) + ', ' + dateParts[0];
                }
            }
            
            const statusClass = 'badge-' + appointmentData.status;
            const statusDisplay = appointmentData.status.toUpperCase();
            
            modalContent.innerHTML = `
                <div class="row">
                    <div class="col-md-6">
                        <div class="info-card">
                            <h6><i class="fas fa-info-circle me-2"></i>Appointment Info</h6>
                            <table class="table table-sm table-borderless">
                                <tr><td><strong>ID:</strong></td><td>#\${appointmentData.id}</td></tr>
                                <tr><td><strong>Date:</strong></td><td>\${formattedDate}</td></tr>
                                <tr><td><strong>Time:</strong></td><td>\${appointmentData.time}</td></tr>
                                <tr><td><strong>Status:</strong></td><td><span class="status-badge \${statusClass}">\${statusDisplay}</span></td></tr>
                            </table>
                        </div>
                    </div>
                    <div class="col-md-6">
                        <div class="info-card">
                            <h6><i class="fas fa-user-injured me-2"></i>Patient Info</h6>
                            <table class="table table-sm table-borderless">
                                <tr><td><strong>Name:</strong></td><td>\${appointmentData.patient}</td></tr>
                                <tr><td><strong>Age/Gender:</strong></td><td>\${appointmentData.patient_age || 'N/A'} yrs / \${appointmentData.patient_gender || 'N/A'}</td></tr>
                                <tr><td><strong>Contact:</strong></td><td>\${appointmentData.patient_contact}</td></tr>
                                <tr><td><strong>Email:</strong></td><td>\${appointmentData.patient_email || 'N/A'}</td></tr>
                            </table>
                        </div>
                    </div>
                </div>
                <div class="row">
                    <div class="col-md-6">
                        <div class="info-card">
                            <h6><i class="fas fa-user-md me-2"></i>Doctor Info</h6>
                            <table class="table table-sm table-borderless">
                                <tr><td><strong>Name:</strong></td><td>Dr. \${appointmentData.doctor}</td></tr>
                                <tr><td><strong>Specialization:</strong></td><td>\${appointmentData.specialization}</td></tr>
                                <tr><td><strong>Contact:</strong></td><td>\${appointmentData.doctor_contact || 'N/A'}</td></tr>
                            </table>
                        </div>
                    </div>
                    <div class="col-md-6">
                        <div class="info-card">
                            <h6><i class="fas fa-hospital me-2"></i>Hospital Info</h6>
                            <table class="table table-sm table-borderless">
                                <tr><td><strong>Name:</strong></td><td>\${appointmentData.hospital}</td></tr>
                                <tr><td><strong>Location:</strong></td><td>\${appointmentData.location || 'N/A'}</td></tr>
                            </table>
                        </div>
                    </div>
                </div>
            `;
            
            const modal = new bootstrap.Modal(document.getElementById('appointmentModal'));
            modal.show();
        }

        // Print Details
        function printDetails() {
            const printContent = document.getElementById('modalContent').innerHTML;
            const originalContent = document.body.innerHTML;
            
            document.body.innerHTML = `
                <div style="padding: 20px; font-family: Arial, sans-serif;">
                    <div style="text-align: center; margin-bottom: 20px;">
                        <h2>CareSuite Hospital Management</h2>
                        <h3>Appointment Details</h3>
                        <hr>
                    </div>
                    \${printContent}
                    <div style="text-align: center; margin-top: 30px; font-size: 12px; color: #666;">
                        Printed on: \${new Date().toLocaleString()}
                    </div>
                </div>
            `;
            
            window.print();
            document.body.innerHTML = originalContent;
            location.reload();
        }
    </script>
</body>
</html>