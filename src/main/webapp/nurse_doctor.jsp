<%@ page import="java.sql.*, java.util.*, java.text.*" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Doctor Management - CareSuite</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <style>
        :root {
            --primary: #2e7d32;
            --primary-light: #e8f5e9;
            --primary-dark: #1b5e20;
            --secondary: #4caf50;
            --accent: #8bc34a;
            --danger: #f44336;
            --warning: #ff9800;
            --info: #2196f3;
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
        .stat-card.general { border-left-color: #4caf50; }
        .stat-card.specialist { border-left-color: #2196f3; }
        .stat-card.slots { border-left-color: #9c27b0; }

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

        .doctor-card {
            background: white;
            border-radius: var(--radius);
            padding: 1.5rem;
            margin-bottom: 1.5rem;
            box-shadow: var(--shadow);
            border: 1px solid var(--border);
            transition: var(--transition);
        }

        .doctor-card:hover {
            transform: translateY(-3px);
            box-shadow: var(--shadow-lg);
        }

        .doctor-avatar {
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

        .doctor-info h5 {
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

        .slot-badge {
            padding: 0.35rem 0.75rem;
            border-radius: 20px;
            font-size: 0.75rem;
            font-weight: 600;
            display: inline-flex;
            align-items: center;
            gap: 4px;
        }

        .badge-available {
            background: rgba(76, 175, 80, 0.15);
            color: #1b5e20;
            border: 1px solid rgba(76, 175, 80, 0.3);
        }

        .badge-busy {
            background: rgba(255, 152, 0, 0.15);
            color: #e65100;
            border: 1px solid rgba(255, 152, 0, 0.3);
        }

        .badge-off {
            background: rgba(158, 158, 158, 0.15);
            color: #616161;
            border: 1px solid rgba(158, 158, 158, 0.3);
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

        .time-slot {
            display: inline-flex;
            align-items: center;
            gap: 5px;
            padding: 0.25rem 0.75rem;
            border-radius: 6px;
            font-size: 0.85rem;
            margin: 2px;
            background: rgba(33, 150, 243, 0.1);
            color: #1565c0;
            border: 1px solid rgba(33, 150, 243, 0.2);
        }

        .slot-grid {
            display: flex;
            flex-wrap: wrap;
            gap: 5px;
            margin-top: 5px;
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

        .form-control:focus, .form-select:focus {
            border-color: var(--primary);
            box-shadow: 0 0 0 0.25rem rgba(46, 125, 50, 0.25);
        }

        .btn-outline-primary {
            color: var(--primary);
            border-color: var(--primary);
        }
        .btn-outline-primary:hover,
        .btn-outline-primary.active {
            background: var(--primary);
            border-color: var(--primary);
            color: white;
        }
        
        .doctor-detail-card {
            border: none;
            box-shadow: 0 2px 8px rgba(0,0,0,0.08);
            margin-bottom: 1rem;
        }
        .doctor-detail-card .card-header {
            background: linear-gradient(135deg, var(--primary-light), white);
            border-bottom: 2px solid var(--primary);
            font-weight: 600;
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
    
    // Selected doctor for modal
    String selectedDoctorId = request.getParameter("view_doctor_id");
    Map<String, Object> selectedDoctor = null;

    // Stats
    int totalDoctors = 0;
    int maleDoctors = 0;
    int femaleDoctors = 0;
    int generalDoctors = 0;
    int specialistDoctors = 0;
    int doctorsWithSlots = 0;

    Connection conn = null;
    PreparedStatement psNurse = null;
    PreparedStatement ps = null;
    ResultSet rsNurse = null;
    ResultSet rs = null;

    List<Map<String, Object>> doctors = new ArrayList<>();
    java.sql.Date todayDate = new java.sql.Date(System.currentTimeMillis());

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
        rsNurse.close();
        psNurse.close();

        if (hospitalId != null) {
            // Get doctor statistics
            String statsSql = 
                "SELECT " +
                "COUNT(DISTINCT d.id) AS total_doctors, " +
                "COUNT(DISTINCT CASE WHEN LOWER(d.gender) = 'male' THEN d.id END) AS male_doctors, " +
                "COUNT(DISTINCT CASE WHEN LOWER(d.gender) = 'female' THEN d.id END) AS female_doctors, " +
                "COUNT(DISTINCT CASE WHEN LOWER(d.specialization) = 'general physician' THEN d.id END) AS general_doctors, " +
                "COUNT(DISTINCT CASE WHEN LOWER(d.specialization) != 'general physician' AND d.specialization IS NOT NULL THEN d.id END) AS specialist_doctors, " +
                "COUNT(DISTINCT ds.doctor_id) AS doctors_with_slots " +
                "FROM doctors d " +
                "LEFT JOIN doctor_slots ds ON d.id = ds.doctor_id AND d.hospital_id = ds.hospital_id " +
                "WHERE d.hospital_id = ?";

            ps = conn.prepareStatement(statsSql);
            ps.setInt(1, hospitalId);
            rs = ps.executeQuery();

            if (rs.next()) {
                totalDoctors = rs.getInt("total_doctors");
                maleDoctors = rs.getInt("male_doctors");
                femaleDoctors = rs.getInt("female_doctors");
                generalDoctors = rs.getInt("general_doctors");
                specialistDoctors = rs.getInt("specialist_doctors");
                doctorsWithSlots = rs.getInt("doctors_with_slots");
            }
            rs.close();
            ps.close();

            // Fetch doctor details with their slots and today's appointments
            String doctorSql =
                "SELECT d.id, d.name, d.specialization, d.gender, d.contact, d.email, d.qualification, d.experience_years, d.consultation_fee, " +
                "GROUP_CONCAT(DISTINCT CONCAT(TIME_FORMAT(ds.start_time, '%h:%i %p'), ' - ', TIME_FORMAT(ds.end_time, '%h:%i %p')) ORDER BY ds.start_time) AS time_slots, " +
                "COUNT(DISTINCT ds.id) AS slot_count, " +
                "COUNT(DISTINCT a.id) AS today_appointments, " +
                "SUM(CASE WHEN a.status = 'completed' THEN 1 ELSE 0 END) AS completed_appointments, " +
                "SUM(CASE WHEN a.status = 'pending' THEN 1 ELSE 0 END) AS pending_appointments, " +
                "SUM(CASE WHEN a.status = 'confirmed' THEN 1 ELSE 0 END) AS confirmed_appointments " +
                "FROM doctors d " +
                "LEFT JOIN doctor_slots ds ON d.id = ds.doctor_id AND d.hospital_id = ds.hospital_id " +
                "LEFT JOIN appointments a ON d.id = a.doctor_id AND d.hospital_id = a.hospital_id AND a.appointment_date = ? " +
                "WHERE d.hospital_id = ? " +
                "GROUP BY d.id, d.name, d.specialization, d.gender, d.contact, d.email, d.qualification, d.experience_years, d.consultation_fee " +
                "ORDER BY d.id DESC";

            ps = conn.prepareStatement(doctorSql);
            ps.setDate(1, todayDate);
            ps.setInt(2, hospitalId);
            rs = ps.executeQuery();

            while (rs.next()) {
                Map<String, Object> doctor = new HashMap<>();
                doctor.put("id", rs.getString("id"));
                doctor.put("name", rs.getString("name") != null ? rs.getString("name") : "Unknown");
                doctor.put("specialization", rs.getString("specialization") != null ? rs.getString("specialization") : "Not Specified");
                doctor.put("gender", rs.getString("gender") != null ? rs.getString("gender") : "Not Specified");
                doctor.put("contact", rs.getString("contact") != null ? rs.getString("contact") : "Not Provided");
                doctor.put("email", rs.getString("email") != null ? rs.getString("email") : "Not Provided");
                doctor.put("qualification", rs.getString("qualification") != null ? rs.getString("qualification") : "Not Provided");
                doctor.put("experience_years", rs.getInt("experience_years"));
                doctor.put("consultation_fee", rs.getDouble("consultation_fee"));
                doctor.put("slot_count", rs.getInt("slot_count"));
                doctor.put("today_appointments", rs.getInt("today_appointments"));
                doctor.put("completed_appointments", rs.getInt("completed_appointments"));
                doctor.put("pending_appointments", rs.getInt("pending_appointments"));
                doctor.put("confirmed_appointments", rs.getInt("confirmed_appointments"));
                
                String timeSlotsStr = rs.getString("time_slots");
                List<String> timeSlots = new ArrayList<>();
                if (timeSlotsStr != null && !timeSlotsStr.isEmpty()) {
                    String[] slots = timeSlotsStr.split(",");
                    for (String slot : slots) {
                        timeSlots.add(slot.trim());
                    }
                }
                doctor.put("time_slots", timeSlots);
                
                doctors.add(doctor);
            }
            rs.close();
            ps.close();
            
            // If a specific doctor is requested for view
            if (selectedDoctorId != null && !selectedDoctorId.isEmpty()) {
                String detailSql = 
                    "SELECT d.id, d.name, d.specialization, d.gender, d.contact, d.email, d.qualification, d.experience_years, d.consultation_fee, " +
                    "d.license_number, d.license_authority, d.license_verified, d.available_online, d.profile_status, " +
                    "GROUP_CONCAT(DISTINCT CONCAT(TIME_FORMAT(ds.start_time, '%h:%i %p'), ' - ', TIME_FORMAT(ds.end_time, '%h:%i %p')) ORDER BY ds.start_time) AS time_slots, " +
                    "COUNT(DISTINCT ds.id) AS slot_count, " +
                    "(SELECT COUNT(*) FROM appointments WHERE doctor_id = d.id AND hospital_id = d.hospital_id AND appointment_date = ?) AS today_appointments, " +
                    "(SELECT COUNT(*) FROM appointments WHERE doctor_id = d.id AND hospital_id = d.hospital_id AND appointment_date = ? AND status = 'completed') AS completed_appointments, " +
                    "(SELECT COUNT(*) FROM appointments WHERE doctor_id = d.id AND hospital_id = d.hospital_id AND appointment_date = ? AND status = 'pending') AS pending_appointments, " +
                    "(SELECT COUNT(*) FROM appointments WHERE doctor_id = d.id AND hospital_id = d.hospital_id AND appointment_date = ? AND status = 'confirmed') AS confirmed_appointments " +
                    "FROM doctors d " +
                    "LEFT JOIN doctor_slots ds ON d.id = ds.doctor_id AND d.hospital_id = ds.hospital_id " +
                    "WHERE d.id = ? AND d.hospital_id = ? " +
                    "GROUP BY d.id";
                
                ps = conn.prepareStatement(detailSql);
                ps.setDate(1, todayDate);
                ps.setDate(2, todayDate);
                ps.setDate(3, todayDate);
                ps.setDate(4, todayDate);
                ps.setInt(5, Integer.parseInt(selectedDoctorId));
                ps.setInt(6, hospitalId);
                rs = ps.executeQuery();
                
                if (rs.next()) {
                    selectedDoctor = new HashMap<>();
                    selectedDoctor.put("id", rs.getString("id"));
                    selectedDoctor.put("name", rs.getString("name") != null ? rs.getString("name") : "Unknown");
                    selectedDoctor.put("specialization", rs.getString("specialization") != null ? rs.getString("specialization") : "Not Specified");
                    selectedDoctor.put("gender", rs.getString("gender") != null ? rs.getString("gender") : "Not Specified");
                    selectedDoctor.put("contact", rs.getString("contact") != null ? rs.getString("contact") : "Not Provided");
                    selectedDoctor.put("email", rs.getString("email") != null ? rs.getString("email") : "Not Provided");
                    selectedDoctor.put("qualification", rs.getString("qualification") != null ? rs.getString("qualification") : "Not Provided");
                    selectedDoctor.put("experience_years", rs.getInt("experience_years"));
                    selectedDoctor.put("consultation_fee", rs.getDouble("consultation_fee"));
                    selectedDoctor.put("license_number", rs.getString("license_number") != null ? rs.getString("license_number") : "Not Provided");
                    selectedDoctor.put("license_authority", rs.getString("license_authority") != null ? rs.getString("license_authority") : "Not Provided");
                    selectedDoctor.put("license_verified", rs.getInt("license_verified") == 1);
                    selectedDoctor.put("available_online", rs.getInt("available_online") == 1);
                    selectedDoctor.put("profile_status", rs.getString("profile_status") != null ? rs.getString("profile_status") : "pending");
                    selectedDoctor.put("slot_count", rs.getInt("slot_count"));
                    selectedDoctor.put("today_appointments", rs.getInt("today_appointments"));
                    selectedDoctor.put("completed_appointments", rs.getInt("completed_appointments"));
                    selectedDoctor.put("pending_appointments", rs.getInt("pending_appointments"));
                    selectedDoctor.put("confirmed_appointments", rs.getInt("confirmed_appointments"));
                    
                    String timeSlotsStr = rs.getString("time_slots");
                    List<String> timeSlots = new ArrayList<>();
                    if (timeSlotsStr != null && !timeSlotsStr.isEmpty()) {
                        String[] slots = timeSlotsStr.split(",");
                        for (String slot : slots) {
                            timeSlots.add(slot.trim());
                        }
                    }
                    selectedDoctor.put("time_slots", timeSlots);
                }
                rs.close();
                ps.close();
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
                <a href="nurse_doctor.jsp" class="nav-link active">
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

    <!-- Main Content -->
    <div class="main-content">
        <!-- Top Navbar -->
        <div class="top-navbar">
            <div class="d-flex align-items-center">
                <button class="btn btn-primary d-lg-none me-3" id="sidebarToggle">
                    <i class="fas fa-bars"></i>
                </button>
                <h5 class="mb-0 text-primary">Doctor Management</h5>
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
                <h1>Doctor Management</h1>
                <p>Manage doctors, view schedules and monitor availability</p>
            </div>

            <% if (errorMessage != null) { %>
                <div class="alert alert-danger alert-dismissible fade show" role="alert">
                    <i class="fas fa-exclamation-triangle me-2"></i>
                    <%= errorMessage %>
                    <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                </div>
            <% } %>

            <!-- Search and Filter -->
            <div class="search-filter">
                <div class="row g-3">
                    <div class="col-md-5">
                        <div class="input-group">
                            <span class="input-group-text"><i class="fas fa-search"></i></span>
                            <input type="text" class="form-control" id="searchInput" placeholder="Search doctors by name, specialization, or email...">
                        </div>
                    </div>
                    <div class="col-md-3">
                        <select class="form-select" id="genderFilter">
                            <option value="">All Genders</option>
                            <option value="Male">Male</option>
                            <option value="Female">Female</option>
                        </select>
                    </div>
                    <div class="col-md-2">
                        <select class="form-select" id="specializationFilter">
                            <option value="">All Types</option>
                            <option value="General Physician">General</option>
                            <option value="Specialist">Specialist</option>
                        </select>
                    </div>
                    <div class="col-md-2">
                        <select class="form-select" id="availabilityFilter">
                            <option value="">All Availability</option>
                            <option value="with-slots">With Slots</option>
                            <option value="without-slots">Without Slots</option>
                        </select>
                    </div>
                </div>
            </div>

            <!-- Stats Cards -->
            <div class="stats-grid">
                <div class="stat-card">
                    <div class="stat-icon"><i class="fas fa-user-md"></i></div>
                    <div class="stat-number"><%= totalDoctors %></div>
                    <div class="stat-label">Total Doctors</div>
                </div>
                <div class="stat-card male">
                    <div class="stat-icon"><i class="fas fa-mars"></i></div>
                    <div class="stat-number"><%= maleDoctors %></div>
                    <div class="stat-label">Male Doctors</div>
                </div>
                <div class="stat-card female">
                    <div class="stat-icon"><i class="fas fa-venus"></i></div>
                    <div class="stat-number"><%= femaleDoctors %></div>
                    <div class="stat-label">Female Doctors</div>
                </div>
                <div class="stat-card general">
                    <div class="stat-icon"><i class="fas fa-stethoscope"></i></div>
                    <div class="stat-number"><%= generalDoctors %></div>
                    <div class="stat-label">General Physicians</div>
                </div>
                <div class="stat-card slots">
                    <div class="stat-icon"><i class="fas fa-clock"></i></div>
                    <div class="stat-number"><%= doctorsWithSlots %></div>
                    <div class="stat-label">Doctors with Slots</div>
                </div>
            </div>

            <!-- View Toggle -->
            <div class="d-flex justify-content-end mb-3">
                <div class="btn-group" role="group">
                    <button type="button" class="btn btn-outline-primary active" id="tableViewBtn">
                        <i class="fas fa-table"></i> Table View
                    </button>
                    <button type="button" class="btn btn-outline-primary" id="cardViewBtn">
                        <i class="fas fa-th-large"></i> Card View
                    </button>
                </div>
            </div>

            <!-- Doctors Table -->
            <div class="data-table" id="tableView">
                <div class="table-responsive">
                    <table class="table table-hover">
                        <thead>
                            <tr>
                                <th>Doctor ID</th>
                                <th>Name & Specialization</th>
                                <th>Contact</th>
                                <th>Today's Appointments</th>
                                <th>Available Slots</th>
                                <th>Actions</th>
                            </tr>
                        </thead>
                        <tbody id="doctorTableBody">
                            <% if (doctors.isEmpty()) { %>
                                <tr><td colspan="6" class="text-center py-4">
                                    <div class="empty-state">
                                        <i class="fas fa-user-md"></i>
                                        <h4>No Doctors Found</h4>
                                        <p>There are no doctors registered in your hospital.</p>
                                    </div>
                                </td></tr>
                            <% } else { 
                                for (Map<String, Object> doctor : doctors) { 
                                    String doctorId = (String) doctor.get("id");
                                    String name = (String) doctor.get("name");
                                    String gender = (String) doctor.get("gender");
                                    List<String> timeSlots = (List<String>) doctor.get("time_slots");
                                    int slotCount = (int) doctor.get("slot_count");
                                    int todayAppointments = (int) doctor.get("today_appointments");
                                    String specialization = (String) doctor.get("specialization");
                                    
                                    String availabilityClass = "badge-available";
                                    String availabilityText = "Available";
                                    if (slotCount == 0) {
                                        availabilityClass = "badge-off";
                                        availabilityText = "No Slots";
                                    } else if (todayAppointments >= 10) {
                                        availabilityClass = "badge-busy";
                                        availabilityText = "Busy";
                                    }
                            %>
                            <tr class="doctor-row" data-gender="<%= gender != null ? gender : "" %>" 
                                data-specialization="<%= specialization != null && specialization.equalsIgnoreCase("General Physician") ? "General Physician" : "Specialist" %>"
                                data-slots="<%= slotCount > 0 ? "with-slots" : "without-slots" %>">
                                <td>#<%= doctorId %></td>
                                <td>
                                    <div class="fw-bold text-primary"><%= name %></div>
                                    <div class="small text-muted">
                                        <%= specialization %> | 
                                        <span class="<%= gender != null && gender.equalsIgnoreCase("male") ? "text-primary" : "text-danger" %>">
                                            <%= gender %>
                                        </span>
                                    </div>
                                    <div class="small text-muted"><%= doctor.get("email") %></div>
                                </td>
                                <td><div class="fw-bold"><%= doctor.get("contact") %></div></td>
                                <td>
                                    <div class="text-center">
                                        <span class="fw-bold <%= todayAppointments > 5 ? "text-warning" : "text-success" %>">
                                            <%= todayAppointments %>
                                        </span>
                                        <div class="small text-muted">appointments</div>
                                    </div>
                                </td>
                                <td>
                                    <% if (slotCount > 0) { %>
                                        <span class="slot-badge <%= availabilityClass %>">
                                            <i class="fas fa-clock"></i> <%= availabilityText %>
                                        </span>
                                        <div class="slot-grid mt-2">
                                            <% 
                                                int maxSlotsToShow = 3;
                                                int slotsShown = 0;
                                                for (String slot : timeSlots) {
                                                    if (slotsShown >= maxSlotsToShow) break;
                                            %>
                                                <span class="time-slot"><i class="fas fa-clock"></i> <%= slot %></span>
                                            <% slotsShown++; } 
                                                if (slotCount > maxSlotsToShow) { %>
                                                <span class="time-slot">+<%= slotCount - maxSlotsToShow %> more</span>
                                            <% } %>
                                        </div>
                                    <% } else { %>
                                        <span class="slot-badge badge-off">
                                            <i class="fas fa-times-circle"></i> No Slots Defined
                                        </span>
                                    <% } %>
                                </td>
                                <td>
                                    <div class="action-btns">
                                        <form method="post" style="display: inline;">
                                            <input type="hidden" name="view_doctor_id" value="<%= doctorId %>">
                                            <button type="submit" class="btn-action btn-view" title="View Details">
                                                <i class="fas fa-eye"></i>
                                            </button>
                                        </form>
                                    </div>
                                </td>
                            </tr>
                            <% } } %>
                        </tbody>
                    </table>
                </div>
            </div>

            <!-- Doctor Cards View -->
            <div class="row g-4" id="cardsView" style="display: none;">
                <% for (Map<String, Object> doctor : doctors) { 
                    String doctorId = (String) doctor.get("id");
                    String name = (String) doctor.get("name");
                    List<String> timeSlots = (List<String>) doctor.get("time_slots");
                    int slotCount = (int) doctor.get("slot_count");
                    int todayAppointments = (int) doctor.get("today_appointments");
                    String specialization = (String) doctor.get("specialization");
                    String gender = (String) doctor.get("gender");
                    String contact = (String) doctor.get("contact");
                    
                    String initials = name != null && name.length() >= 2 ? name.substring(0, 2).toUpperCase() : "DR";
                    String availabilityClass = slotCount == 0 ? "badge-off" : (todayAppointments >= 10 ? "badge-busy" : "badge-available");
                    String availabilityText = slotCount == 0 ? "No Slots" : (todayAppointments >= 10 ? "Busy" : "Available");
                %>
                <div class="col-xl-4 col-lg-6 col-md-6 doctor-card-item" data-gender="<%= gender != null ? gender : "" %>" 
                    data-specialization="<%= specialization != null && specialization.equalsIgnoreCase("General Physician") ? "General Physician" : "Specialist" %>"
                    data-slots="<%= slotCount > 0 ? "with-slots" : "without-slots" %>">
                    <div class="doctor-card">
                        <div class="row g-3">
                            <div class="col-3">
                                <div class="doctor-avatar"><%= initials %></div>
                            </div>
                            <div class="col-9">
                                <div class="doctor-info">
                                    <h5><%= name %></h5>
                                    <div class="info-item"><i class="fas fa-user-md"></i><span><%= specialization %></span></div>
                                    <div class="info-item"><i class="fas fa-venus-mars"></i><span><%= gender %></span></div>
                                    <div class="info-item"><i class="fas fa-phone"></i><span><%= contact %></span></div>
                                    <div class="info-item"><i class="fas fa-calendar-day"></i><span class="fw-bold <%= todayAppointments > 5 ? "text-warning" : "text-success" %>"><%= todayAppointments %> appointments today</span></div>
                                    <div class="info-item"><i class="fas fa-clock"></i><span class="slot-badge <%= availabilityClass %>"><%= availabilityText %><% if (slotCount > 0) { %> (<%= slotCount %> slots)<% } %></span></div>
                                    <% if (slotCount > 0 && timeSlots != null && !timeSlots.isEmpty()) { %>
                                    <div class="mt-2">
                                        <small class="text-muted d-block mb-1">Available Slots:</small>
                                        <div class="slot-grid">
                                            <% int maxSlotsToShow = 2, slotsShown = 0;
                                               for (String slot : timeSlots) {
                                                   if (slotsShown >= maxSlotsToShow) break; %>
                                                <span class="time-slot"><i class="fas fa-clock"></i> <%= slot %></span>
                                            <% slotsShown++; }
                                               if (slotCount > maxSlotsToShow) { %>
                                                <span class="time-slot">+<%= slotCount - maxSlotsToShow %> more</span>
                                            <% } %>
                                        </div>
                                    </div>
                                    <% } %>
                                    <div class="d-flex justify-content-between align-items-center mt-3">
                                        <form method="post" style="display: inline;">
                                            <input type="hidden" name="view_doctor_id" value="<%= doctorId %>">
                                            <button type="submit" class="btn btn-sm btn-outline-primary">
                                                <i class="fas fa-eye me-1"></i>Details
                                            </button>
                                        </form>
                                        <span class="badge bg-light text-dark">ID: #<%= doctorId %></span>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
                <% } %>
            </div>
        </div>
    </div>

    <!-- Doctor Details Modal -->
    <div class="modal fade" id="doctorModal" tabindex="-1" data-bs-backdrop="static">
        <div class="modal-dialog modal-xl">
            <div class="modal-content">
                <div class="modal-header modal-header-custom">
                    <h5 class="modal-title"><i class="fas fa-user-md me-2"></i>Doctor Details</h5>
                    <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
                </div>
                <div class="modal-body">
                    <% if (selectedDoctor != null) { 
                        String docName = (String) selectedDoctor.get("name");
                        String docSpecialization = (String) selectedDoctor.get("specialization");
                        String docGender = (String) selectedDoctor.get("gender");
                        String docContact = (String) selectedDoctor.get("contact");
                        String docEmail = (String) selectedDoctor.get("email");
                        String docQualification = (String) selectedDoctor.get("qualification");
                        int docExperience = (int) selectedDoctor.get("experience_years");
                        double docFee = (double) selectedDoctor.get("consultation_fee");
                        String docLicenseNumber = (String) selectedDoctor.get("license_number");
                        String docLicenseAuthority = (String) selectedDoctor.get("license_authority");
                        boolean docLicenseVerified = (boolean) selectedDoctor.get("license_verified");
                        boolean docAvailableOnline = (boolean) selectedDoctor.get("available_online");
                        String docProfileStatus = (String) selectedDoctor.get("profile_status");
                        int docSlotCount = (int) selectedDoctor.get("slot_count");
                        int docTodayApps = (int) selectedDoctor.get("today_appointments");
                        int docCompleted = (int) selectedDoctor.get("completed_appointments");
                        int docPending = (int) selectedDoctor.get("pending_appointments");
                        int docConfirmed = (int) selectedDoctor.get("confirmed_appointments");
                        List<String> docTimeSlots = (List<String>) selectedDoctor.get("time_slots");
                        
                        String initials = docName != null && docName.length() >= 2 ? docName.substring(0, 2).toUpperCase() : "DR";
                        int completedPercent = docTodayApps > 0 ? (docCompleted * 100 / docTodayApps) : 0;
                        int pendingPercent = docTodayApps > 0 ? (docPending * 100 / docTodayApps) : 0;
                    %>
                    <div class="row">
                        <div class="col-md-3 text-center mb-4">
                            <div style="width: 150px; height: 150px; border-radius: 50%; background: linear-gradient(135deg, var(--primary), var(--primary-dark)); color: white; display: flex; align-items: center; justify-content: center; font-size: 3rem; font-weight: bold; margin: 0 auto;">
                                <%= initials %>
                            </div>
                            <h4 class="mt-3"><%= docName %></h4>
                            <span class="badge bg-primary">ID: #<%= selectedDoctorId %></span>
                            <div class="mt-3">
                                <span class="slot-badge <%= docSlotCount > 0 ? "badge-available" : "badge-off" %>">
                                    <i class="fas fa-clock"></i> <%= docSlotCount > 0 ? "Has Slots" : "No Slots" %>
                                </span>
                                <% if (docAvailableOnline) { %>
                                    <span class="slot-badge badge-available">
                                        <i class="fas fa-video"></i> Online Available
                                    </span>
                                <% } %>
                            </div>
                            <div class="mt-2">
                                <span class="badge <%= docProfileStatus.equals("approved") ? "bg-success" : "bg-warning" %>">
                                    Status: <%= docProfileStatus %>
                                </span>
                            </div>
                        </div>
                        <div class="col-md-9">
                            <div class="row g-3">
                                <div class="col-md-6">
                                    <div class="card doctor-detail-card">
                                        <div class="card-header">
                                            <i class="fas fa-stethoscope me-2"></i>Professional Information
                                        </div>
                                        <div class="card-body">
                                            <table class="table table-sm table-borderless">
                                                <tr><td style="width: 40%"><strong>Specialization:</strong></td><td><%= docSpecialization %></td></tr>
                                                <tr><td><strong>Gender:</strong></td><td><%= docGender %></td></tr>
                                                <tr><td><strong>Experience:</strong></td><td><%= docExperience %> years</td></tr>
                                                <tr><td><strong>Qualification:</strong></td><td><%= docQualification %></td></tr>
                                                <tr><td><strong>Consultation Fee:</strong></td><td><i class="fas fa-rupee-sign"></i> <%= String.format("%.2f", docFee) %></td></tr>
                                            </table>
                                        </div>
                                    </div>
                                </div>
                                <div class="col-md-6">
                                    <div class="card doctor-detail-card">
                                        <div class="card-header">
                                            <i class="fas fa-address-card me-2"></i>Contact & License
                                        </div>
                                        <div class="card-body">
                                            <table class="table table-sm table-borderless">
                                                <tr><td style="width: 40%"><strong>Phone:</strong></td><td><%= docContact %></td></tr>
                                                <tr><td><strong>Email:</strong></td><td><%= docEmail %></td></tr>
                                                <tr><td><strong>License Number:</strong></td><td><%= docLicenseNumber %></td></tr>
                                                <tr><td><strong>License Authority:</strong></td><td><%= docLicenseAuthority %></td></tr>
                                                <tr><td><strong>License Verified:</strong></td><td><%= docLicenseVerified ? "<span class='text-success'><i class='fas fa-check-circle'></i> Yes</span>" : "<span class='text-danger'><i class='fas fa-times-circle'></i> No</span>" %></td></tr>
                                            </table>
                                        </div>
                                    </div>
                                </div>
                                <div class="col-12">
                                    <div class="card doctor-detail-card">
                                        <div class="card-header">
                                            <i class="fas fa-calendar-day me-2"></i>Today's Schedule (<%= new java.text.SimpleDateFormat("dd MMM yyyy").format(todayDate) %>)
                                        </div>
                                        <div class="card-body">
                                            <div class="d-flex justify-content-between align-items-center">
                                                <div><span class="fw-bold text-primary"><%= docTodayApps %></span> Total Appointments</div>
                                                <div>
                                                    <span class="text-success"><i class="fas fa-check-circle"></i> <%= docCompleted %> Completed</span> |
                                                    <span class="text-info"><i class="fas fa-clock"></i> <%= docConfirmed %> Confirmed</span> |
                                                    <span class="text-warning"><i class="fas fa-hourglass-half"></i> <%= docPending %> Pending</span>
                                                </div>
                                            </div>
                                            <div class="progress mt-2" style="height: 8px;">
                                                <div class="progress-bar bg-success" style="width: <%= completedPercent %>%"></div>
                                                <div class="progress-bar bg-info" style="width: <%= (docConfirmed * 100 / Math.max(docTodayApps, 1)) %>%"></div>
                                                <div class="progress-bar bg-warning" style="width: <%= pendingPercent %>%"></div>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                                <div class="col-12">
                                    <div class="card doctor-detail-card">
                                        <div class="card-header">
                                            <i class="fas fa-clock me-2"></i>Available Time Slots
                                        </div>
                                        <div class="card-body">
                                            <div class="slot-grid">
                                                <% if (docTimeSlots != null && !docTimeSlots.isEmpty()) {
                                                    for (String slot : docTimeSlots) { %>
                                                        <span class="time-slot"><i class="fas fa-clock"></i> <%= slot %></span>
                                                    <% }
                                                } else { %>
                                                    <p class="text-muted mb-0">No time slots defined for this doctor.</p>
                                                <% } %>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                    <div class="text-end mt-4">
                        <button class="btn btn-secondary" data-bs-dismiss="modal">Close</button>
                    </div>
                    <% } else if (selectedDoctorId != null) { %>
                        <div class="alert alert-danger">Doctor details not found.</div>
                    <% } %>
                </div>
            </div>
        </div>
    </div>

    <script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        // Show modal if doctor is selected
        <% if (selectedDoctor != null) { %>
            var doctorModal = new bootstrap.Modal(document.getElementById('doctorModal'));
            doctorModal.show();
        <% } %>
        
        // Sidebar toggle
        document.getElementById('sidebarToggle').addEventListener('click', function() {
            document.querySelector('.sidebar').classList.toggle('active');
        });

        // View toggle
        document.getElementById('tableViewBtn').addEventListener('click', function() {
            this.classList.add('active');
            document.getElementById('cardViewBtn').classList.remove('active');
            document.getElementById('tableView').style.display = 'block';
            document.getElementById('cardsView').style.display = 'none';
        });
        document.getElementById('cardViewBtn').addEventListener('click', function() {
            this.classList.add('active');
            document.getElementById('tableViewBtn').classList.remove('active');
            document.getElementById('tableView').style.display = 'none';
            document.getElementById('cardsView').style.display = 'flex';
        });

        // Search functionality
        document.getElementById('searchInput').addEventListener('input', function(e) {
            const searchTerm = e.target.value.toLowerCase();
            document.querySelectorAll('.doctor-row').forEach(row => {
                row.style.display = row.textContent.toLowerCase().includes(searchTerm) ? '' : 'none';
            });
            document.querySelectorAll('.doctor-card-item').forEach(card => {
                card.style.display = card.textContent.toLowerCase().includes(searchTerm) ? '' : 'none';
            });
        });

        // Filter functionality
        function filterDoctors() {
            const genderFilter = document.getElementById('genderFilter').value;
            const specializationFilter = document.getElementById('specializationFilter').value;
            const availabilityFilter = document.getElementById('availabilityFilter').value;
            
            document.querySelectorAll('.doctor-row').forEach(row => {
                const gender = row.dataset.gender;
                const specialization = row.dataset.specialization;
                const slots = row.dataset.slots;
                let genderMatch = !genderFilter || gender === genderFilter;
                let specializationMatch = !specializationFilter || specialization === specializationFilter;
                let availabilityMatch = !availabilityFilter || slots === availabilityFilter;
                row.style.display = genderMatch && specializationMatch && availabilityMatch ? '' : 'none';
            });
            document.querySelectorAll('.doctor-card-item').forEach(card => {
                const gender = card.dataset.gender;
                const specialization = card.dataset.specialization;
                const slots = card.dataset.slots;
                let genderMatch = !genderFilter || gender === genderFilter;
                let specializationMatch = !specializationFilter || specialization === specializationFilter;
                let availabilityMatch = !availabilityFilter || slots === availabilityFilter;
                card.style.display = genderMatch && specializationMatch && availabilityMatch ? '' : 'none';
            });
        }
        document.getElementById('genderFilter').addEventListener('change', filterDoctors);
        document.getElementById('specializationFilter').addEventListener('change', filterDoctors);
        document.getElementById('availabilityFilter').addEventListener('change', filterDoctors);
    </script>
</body>
</html>