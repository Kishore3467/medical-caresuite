<%-- doctors_schedule.jsp --%>
<%@ page import="java.sql.*, java.util.*, java.text.SimpleDateFormat, java.time.LocalDate, java.time.LocalTime" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>

<%
    // Database connection
    String url = "jdbc:mysql://findmyflat-db-poc.mysql.database.azure.com:3306/mediconnect" +
            "?useSSL=true&requireSSL=true&verifyServerCertificate=false&allowPublicKeyRetrieval=true";
    String dbUsername = "fmfadmin";
    String dbPassword = "@Azure#2025Db!";
    
    // Get doctor ID from session
    Integer doctorId = (Integer) session.getAttribute("doctor_id");
    if (doctorId == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    
    // Get parameters
    String selectedDate = request.getParameter("date");
    
    if (selectedDate == null || selectedDate.isEmpty()) {
        selectedDate = new java.sql.Date(System.currentTimeMillis()).toString();
    }
    
    Connection conn = null;
    PreparedStatement pstmt = null;
    ResultSet rs = null;
    
    // Data holders
    String doctorName = "";
    String specialization = "";
    String hospitalName = "";
    Integer hospitalId = null;
    String regularStartTime = "";
    String regularEndTime = "";
    boolean isOnLeave = false;
    String leaveType = "";
    String leaveReason = "";
    String leaveStatus = "";
    
    List<Map<String, String>> appointments = new ArrayList<>();
    List<Map<String, String>> availableSlots = new ArrayList<>();
    List<Map<String, String>> leaveCalendar = new ArrayList<>();
    
    // Dashboard statistics
    int todayAppointmentsCount = 0;
    int patientsArrivedCount = 0;
    int pendingLeavesCount = 0;
    int upcomingAppointmentsCount = 0;
    
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        conn = DriverManager.getConnection(url, dbUsername, dbPassword);
        
        // Get doctor details with hospital info
        String doctorQuery = "SELECT d.id, d.name, d.specialization, d.hospital_id, h.name as hospital_name " +
                           "FROM doctors d " +
                           "JOIN hospitals h ON d.hospital_id = h.id " +
                           "WHERE d.id = ?";
        pstmt = conn.prepareStatement(doctorQuery);
        pstmt.setInt(1, doctorId);
        rs = pstmt.executeQuery();
        
        if (rs.next()) {
            doctorName = rs.getString("name");
            specialization = rs.getString("specialization");
            hospitalName = rs.getString("hospital_name");
            hospitalId = rs.getInt("hospital_id");
        }
        rs.close();
        pstmt.close();
        
        // Check if doctor is on leave for selected date
        String leaveQuery = "SELECT * FROM doctor_leaves " +
                          "WHERE doctor_id = ? AND leave_date = ? AND status = 'approved'";
        pstmt = conn.prepareStatement(leaveQuery);
        pstmt.setInt(1, doctorId);
        pstmt.setString(2, selectedDate);
        rs = pstmt.executeQuery();
        
        if (rs.next()) {
            isOnLeave = true;
            leaveType = rs.getString("leave_type");
            leaveReason = rs.getString("reason");
            leaveStatus = rs.getString("status");
        }
        rs.close();
        pstmt.close();
        
        // Get regular slot from doctor_slots table
        String slotQuery = "SELECT start_time, end_time FROM doctor_slots WHERE doctor_id = ?";
        pstmt = conn.prepareStatement(slotQuery);
        pstmt.setInt(1, doctorId);
        rs = pstmt.executeQuery();
        
        if (rs.next()) {
            regularStartTime = rs.getString("start_time");
            regularEndTime = rs.getString("end_time");
        }
        rs.close();
        pstmt.close();
        
        if (!isOnLeave && regularStartTime != null && regularEndTime != null) {
            // Get appointments for selected date
            String appointmentQuery = "SELECT a.*, p.name as patient_name " +
                                    "FROM appointments a " +
                                    "JOIN patients p ON a.patient_id = p.id " +
                                    "WHERE a.doctor_id = ? AND a.appointment_date = ? " +
                                    "AND a.status IN ('confirmed', 'pending') " +
                                    "ORDER BY a.appointment_time";
            pstmt = conn.prepareStatement(appointmentQuery);
            pstmt.setInt(1, doctorId);
            pstmt.setString(2, selectedDate);
            rs = pstmt.executeQuery();
            
            while (rs.next()) {
                Map<String, String> appointment = new HashMap<>();
                appointment.put("id", rs.getString("id"));
                appointment.put("patient_name", rs.getString("patient_name"));
                appointment.put("patient_id", rs.getString("patient_id"));
                appointment.put("appointment_time", rs.getString("appointment_time"));
                appointment.put("status", rs.getString("status"));
                appointment.put("patient_arrived", rs.getString("patient_arrived"));
                appointment.put("reason", rs.getString("reason") != null ? rs.getString("reason") : "No reason provided");
                appointment.put("priority", rs.getString("priority") != null ? rs.getString("priority") : "medium");
                appointment.put("consultation_fee", rs.getString("consultation_fee"));
                appointment.put("payment_status", rs.getString("payment_status"));
                appointments.add(appointment);
            }
            rs.close();
            pstmt.close();
            
            // Generate available slots based on doctor_slots and booked appointments
            availableSlots = generateAvailableSlots(
                conn, doctorId, selectedDate, 
                regularStartTime, regularEndTime, 10
            );
        }
        
        // Get dashboard statistics
        // Today's appointments count
        String todayCountQuery = "SELECT COUNT(*) as count FROM appointments " +
                               "WHERE doctor_id = ? AND appointment_date = CURDATE() " +
                               "AND status IN ('confirmed', 'pending')";
        pstmt = conn.prepareStatement(todayCountQuery);
        pstmt.setInt(1, doctorId);
        rs = pstmt.executeQuery();
        if (rs.next()) {
            todayAppointmentsCount = rs.getInt("count");
        }
        rs.close();
        pstmt.close();
        
        // Patients arrived today
        String arrivedQuery = "SELECT COUNT(*) as count FROM appointments " +
                            "WHERE doctor_id = ? AND appointment_date = CURDATE() " +
                            "AND patient_arrived = 1";
        pstmt = conn.prepareStatement(arrivedQuery);
        pstmt.setInt(1, doctorId);
        rs = pstmt.executeQuery();
        if (rs.next()) {
            patientsArrivedCount = rs.getInt("count");
        }
        rs.close();
        pstmt.close();
        
        // Pending leave requests
        String pendingLeavesQuery = "SELECT COUNT(*) as count FROM doctor_leaves " +
                                  "WHERE doctor_id = ? AND status = 'pending'";
        pstmt = conn.prepareStatement(pendingLeavesQuery);
        pstmt.setInt(1, doctorId);
        rs = pstmt.executeQuery();
        if (rs.next()) {
            pendingLeavesCount = rs.getInt("count");
        }
        rs.close();
        pstmt.close();
        
        // Upcoming appointments (next 7 days)
        String upcomingQuery = "SELECT COUNT(*) as count FROM appointments " +
                             "WHERE doctor_id = ? AND appointment_date > CURDATE() " +
                             "AND appointment_date <= DATE_ADD(CURDATE(), INTERVAL 7 DAY) " +
                             "AND status IN ('confirmed', 'pending')";
        pstmt = conn.prepareStatement(upcomingQuery);
        pstmt.setInt(1, doctorId);
        rs = pstmt.executeQuery();
        if (rs.next()) {
            upcomingAppointmentsCount = rs.getInt("count");
        }
        rs.close();
        pstmt.close();
        
        // Get leave calendar for current month
        SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd");
        Calendar cal = Calendar.getInstance();
        if (selectedDate != null && !selectedDate.isEmpty()) {
            try {
                cal.setTime(sdf.parse(selectedDate));
            } catch (Exception e) {
                // Use current date if parsing fails
                cal.setTime(new java.util.Date());
            }
        }
        
        int year = cal.get(Calendar.YEAR);
        int month = cal.get(Calendar.MONTH) + 1;
        
        String startDate = String.format("%d-%02d-01", year, month);
        String endDate = String.format("%d-%02d-%d", year, month, 
                                      cal.getActualMaximum(Calendar.DAY_OF_MONTH));
        
        String calendarQuery = "SELECT * FROM doctor_leaves " +
                             "WHERE doctor_id = ? " +
                             "AND leave_date BETWEEN ? AND ? " +
                             "ORDER BY leave_date";
        pstmt = conn.prepareStatement(calendarQuery);
        pstmt.setInt(1, doctorId);
        pstmt.setString(2, startDate);
        pstmt.setString(3, endDate);
        rs = pstmt.executeQuery();
        
        while (rs.next()) {
            Map<String, String> leave = new HashMap<>();
            leave.put("date", rs.getString("leave_date"));
            leave.put("type", rs.getString("leave_type"));
            leave.put("reason", rs.getString("reason"));
            leave.put("status", rs.getString("status"));
            leaveCalendar.add(leave);
        }
        
    } catch (Exception e) {
        e.printStackTrace();
        out.println("<script>alert('Error: " + e.getMessage().replace("'", "\\'") + "');</script>");
    } finally {
        if (rs != null) try { rs.close(); } catch (SQLException e) {}
        if (pstmt != null) try { pstmt.close(); } catch (SQLException e) {}
        if (conn != null) try { conn.close(); } catch (SQLException e) {}
    }
%>

<%!
    // Helper method to generate available slots based on doctor_slots and booked appointments
    private List<Map<String, String>> generateAvailableSlots(
            Connection conn, int doctorId, String date, 
            String startTime, String endTime, int intervalMinutes) throws SQLException {
        
        List<Map<String, String>> slots = new ArrayList<>();
        Set<String> bookedTimes = new HashSet<>();
        
        // Get booked appointments for the specific date
        String bookedQuery = "SELECT appointment_time FROM appointments " +
                           "WHERE doctor_id = ? AND appointment_date = ? " +
                           "AND status IN ('confirmed', 'pending')";
        PreparedStatement pstmt = conn.prepareStatement(bookedQuery);
        pstmt.setInt(1, doctorId);
        pstmt.setString(2, date);
        ResultSet rs = pstmt.executeQuery();
        
        while (rs.next()) {
            String time = rs.getString("appointment_time");
            if (time != null && time.length() >= 5) {
                bookedTimes.add(time);
            }
        }
        rs.close();
        pstmt.close();
        
        // Generate slots based on doctor_slots timing
        try {
            SimpleDateFormat timeFormat = new SimpleDateFormat("HH:mm:ss");
            java.util.Date start = timeFormat.parse(startTime);
            java.util.Date end = timeFormat.parse(endTime);
            
            Calendar cal = Calendar.getInstance();
            cal.setTime(start);
            
            // Format for display (HH:mm)
            SimpleDateFormat displayFormat = new SimpleDateFormat("HH:mm");
            
            while (cal.getTime().before(end)) {
                String slotTimeFull = timeFormat.format(cal.getTime());
                String slotTimeDisplay = displayFormat.format(cal.getTime());
                
                // Check if slot is booked
                boolean isBooked = bookedTimes.contains(slotTimeFull);
                
                Map<String, String> slot = new HashMap<>();
                slot.put("time", slotTimeFull);
                slot.put("time_display", slotTimeDisplay);
                slot.put("available", String.valueOf(!isBooked));
                
                slots.add(slot);
                
                // Add interval minutes
                cal.add(Calendar.MINUTE, intervalMinutes);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        
        return slots;
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Doctor Schedule Management - CareSuite</title>
    
    <!-- Bootstrap CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/css/bootstrap.min.css" rel="stylesheet">
    <!-- Font Awesome -->
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <!-- Bootstrap Icons -->
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.0/font/bootstrap-icons.css">
    
    <style>
        :root {
            --primary-color: #2e7d32;
            --primary-dark: #1b5e20;
            --secondary-color: #26a69a;
            --accent-color: #29b6f6;
            --dark-green: #1b5e20;
            --light-green: #4caf50;
            --success-color: #4caf50;
            --warning-color: #ffc107;
            --danger-color: #f44336;
            --light-bg: #f8f9fa;
            --sidebar-bg: #1b5e20;
            --sidebar-text: #ffffff;
            --shadow-sm: 0 2px 4px rgba(0,0,0,0.05);
            --shadow-md: 0 4px 6px rgba(0,0,0,0.07);
            --shadow-lg: 0 10px 15px -3px rgba(0,0,0,0.1);
            --transition: all 0.3s ease;
        }
        
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }
        
        body {
            background-color: #f0f2f5;
            font-family: 'Inter', 'Segoe UI', system-ui, -apple-system, sans-serif;
            min-height: 100vh;
        }
        
        /* Sidebar Styles */
        .sidebar {
            width: 280px;
            background: linear-gradient(180deg, var(--primary-dark) 0%, var(--primary-color) 100%);
            color: white;
            position: fixed;
            height: 100vh;
            z-index: 1000;
            box-shadow: var(--shadow-lg);
            overflow-y: auto;
            transition: var(--transition);
        }
        
        .sidebar::-webkit-scrollbar {
            width: 5px;
        }
        
        .sidebar::-webkit-scrollbar-track {
            background: rgba(255,255,255,0.1);
        }
        
        .sidebar::-webkit-scrollbar-thumb {
            background: rgba(255,255,255,0.3);
            border-radius: 5px;
        }
        
        .sidebar-header {
            padding: 1.5rem 1.5rem 1rem;
            border-bottom: 1px solid rgba(255,255,255,0.15);
        }
        
        .brand {
            display: flex;
            align-items: center;
            gap: 12px;
            font-weight: 700;
            font-size: 1.3rem;
        }
        
        .brand-icon {
            background: rgba(255,255,255,0.2);
            width: 42px;
            height: 42px;
            border-radius: 12px;
            display: flex;
            align-items: center;
            justify-content: center;
        }
        
        .doctor-profile {
            padding: 1.5rem;
            text-align: center;
            border-bottom: 1px solid rgba(255,255,255,0.15);
        }
        
        .doctor-avatar {
            width: 90px;
            height: 90px;
            border-radius: 50%;
            background: linear-gradient(135deg, rgba(255,255,255,0.25), rgba(255,255,255,0.1));
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 2.2rem;
            margin: 0 auto 1rem;
            border: 3px solid rgba(255,255,255,0.3);
            backdrop-filter: blur(10px);
        }
        
        .nav-menu {
            list-style: none;
            padding: 1rem 0;
        }
        
        .nav-item {
            margin-bottom: 0.25rem;
        }
        
        .nav-link {
            display: flex;
            align-items: center;
            gap: 14px;
            padding: 0.85rem 1.5rem;
            color: rgba(255,255,255,0.9);
            text-decoration: none;
            transition: var(--transition);
            margin: 0 0.75rem;
            border-radius: 12px;
        }
        
        .nav-link:hover {
            background: rgba(255,255,255,0.15);
            color: white;
            transform: translateX(5px);
        }
        
        .nav-link.active {
            background: rgba(255,255,255,0.2);
            color: white;
            position: relative;
        }
        
        .nav-link.active::before {
            content: '';
            position: absolute;
            left: 0;
            top: 50%;
            transform: translateY(-50%);
            width: 4px;
            height: 60%;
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
            margin-left: 280px;
            padding: 24px 32px;
            min-height: 100vh;
        }
        
        /* Cards */
        .card {
            border-radius: 16px;
            border: none;
            box-shadow: var(--shadow-sm);
            margin-bottom: 24px;
            transition: var(--transition);
            background: white;
            overflow: hidden;
        }
        
        .card:hover {
            transform: translateY(-2px);
            box-shadow: var(--shadow-md);
        }
        
        .card-header {
            background: white;
            border-bottom: 1px solid #e9ecef;
            padding: 1rem 1.25rem;
            font-weight: 600;
        }
        
        .card-header.bg-primary-custom {
            background: linear-gradient(135deg, var(--primary-color), var(--dark-green));
            color: white;
            border-bottom: none;
        }
        
        /* Doctor Info Banner */
        .doctor-info-banner {
            background: linear-gradient(135deg, var(--primary-color), var(--dark-green));
            color: white;
            border-radius: 20px;
            padding: 1.5rem 2rem;
            margin-bottom: 1.5rem;
        }
        
        /* Leave Indicator */
        .leave-indicator {
            background: linear-gradient(135deg, #e74c3c, #c0392b);
            color: white;
            padding: 1rem 1.5rem;
            border-radius: 16px;
            margin-bottom: 1.5rem;
            display: flex;
            align-items: center;
            justify-content: space-between;
            flex-wrap: wrap;
        }
        
        /* Slot Grid */
        .slot-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(100px, 1fr));
            gap: 10px;
            margin-top: 1rem;
        }
        
        .slot {
            padding: 10px;
            text-align: center;
            border-radius: 10px;
            font-weight: 500;
            transition: var(--transition);
            cursor: pointer;
            border: 1px solid #e0e0e0;
        }
        
        .slot-available {
            background-color: #e8f5e9;
            color: #2e7d32;
            border-color: #c8e6c9;
        }
        
        .slot-available:hover {
            background-color: var(--primary-color);
            color: white;
            transform: scale(1.02);
        }
        
        .slot-booked {
            background-color: #ffebee;
            color: #c62828;
            border-color: #ffcdd2;
            cursor: not-allowed;
            opacity: 0.8;
        }
        
        /* Appointment Row */
        .appointment-row {
            border-left: 4px solid var(--primary-color);
            margin-bottom: 12px;
            padding: 12px;
            background: #f8f9fa;
            border-radius: 12px;
            transition: var(--transition);
        }
        
        .appointment-row:hover {
            background: #f1f3f5;
        }
        
        .appointment-row.arrived {
            background: #e8f5e9;
            border-left-color: var(--success-color);
        }
        
        .priority-high {
            border-left-color: var(--danger-color);
        }
        
        .priority-medium {
            border-left-color: var(--warning-color);
        }
        
        .priority-low {
            border-left-color: var(--success-color);
        }
        
        /* Status Badges */
        .badge-status {
            padding: 4px 10px;
            border-radius: 20px;
            font-size: 0.75rem;
            font-weight: 500;
        }
        
        .badge-confirmed {
            background: #e8f5e9;
            color: #2e7d32;
        }
        
        .badge-pending {
            background: #fff3e0;
            color: #ef6c00;
        }
        
        .badge-completed {
            background: #e3f2fd;
            color: #1565c0;
        }
        
        /* Calendar */
        .calendar-grid {
            display: grid;
            grid-template-columns: repeat(7, 1fr);
            gap: 6px;
        }
        
        .calendar-day {
            padding: 10px 5px;
            text-align: center;
            border-radius: 12px;
            background: #f8f9fa;
            min-height: 70px;
            position: relative;
            font-size: 0.85rem;
        }
        
        .calendar-day.leave {
            background: #fff3e0;
            color: #e65100;
        }
        
        .calendar-day.today {
            background: var(--primary-color);
            color: white;
        }
        
        .calendar-day-number {
            font-weight: 600;
            font-size: 1rem;
            margin-bottom: 4px;
        }
        
        .leave-badge-small {
            font-size: 0.7rem;
            padding: 2px 6px;
            border-radius: 12px;
            background: rgba(0,0,0,0.1);
            display: inline-block;
        }
        
        /* Date Navigation */
        .date-nav {
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 16px;
            margin-bottom: 1.5rem;
        }
        
        .date-display {
            font-size: 1.1rem;
            font-weight: 600;
            background: white;
            padding: 8px 24px;
            border-radius: 40px;
            box-shadow: var(--shadow-sm);
            border: 1px solid #e0e0e0;
        }
        
        /* Stat Cards */
        .stat-card {
            background: white;
            border-radius: 16px;
            padding: 1rem;
            text-align: center;
            box-shadow: var(--shadow-sm);
            transition: var(--transition);
        }
        
        .stat-card:hover {
            transform: translateY(-3px);
            box-shadow: var(--shadow-md);
        }
        
        .stat-value {
            font-size: 1.8rem;
            font-weight: 700;
            color: var(--primary-color);
        }
        
        /* Buttons */
        .btn-primary-custom {
            background: var(--primary-color);
            border: none;
            color: white;
            padding: 8px 20px;
            border-radius: 10px;
            transition: var(--transition);
        }
        
        .btn-primary-custom:hover {
            background: var(--primary-dark);
            transform: translateY(-1px);
        }
        
        .btn-outline-primary-custom {
            border: 1px solid var(--primary-color);
            color: var(--primary-color);
            background: transparent;
            border-radius: 10px;
            transition: var(--transition);
        }
        
        .btn-outline-primary-custom:hover {
            background: var(--primary-color);
            color: white;
        }
        
        /* Responsive */
        @media (max-width: 992px) {
            .sidebar {
                width: 80px;
            }
            .sidebar .nav-text,
            .sidebar .brand-text,
            .sidebar .doctor-profile h6,
            .sidebar .doctor-profile p {
                display: none;
            }
            .sidebar .doctor-avatar {
                width: 50px;
                height: 50px;
                font-size: 1.2rem;
            }
            .sidebar .nav-link {
                justify-content: center;
                padding: 0.85rem;
            }
            .main-content {
                margin-left: 80px;
                padding: 16px;
            }
        }
        
        @media (max-width: 768px) {
            .main-content {
                padding: 12px;
            }
            .slot-grid {
                grid-template-columns: repeat(auto-fill, minmax(80px, 1fr));
            }
        }
    </style>
</head>
<body>
    <!-- Sidebar -->
    <div class="sidebar">
        <div class="sidebar-header">
            <div class="brand">
                <div class="brand-icon">
                    <i class="fas fa-hospital-user"></i>
                </div>
                <span class="brand-text">CareSuite</span>
            </div>
        </div>
        
        <div class="doctor-profile">
            <div class="doctor-avatar">
                <i class="fas fa-user-md"></i>
            </div>
            <h6 class="mb-1 fw-bold">Dr. <%= doctorName %></h6>
            <p class="small mb-1 opacity-75"><i class="fas fa-stethoscope me-1"></i> <%= specialization %></p>
            <p class="small mb-0 opacity-75"><i class="fas fa-building me-1"></i> <%= hospitalName %></p>
        </div>
        
        <ul class="nav-menu">
            <li class="nav-item">
                <a href="doctorDashboard.jsp" class="nav-link">
                    <i class="fas fa-calendar-check nav-icon"></i>
                    <span class="nav-text">Dashboard</span>
                </a>
            </li>
            <li class="nav-item">
                <a href="#" class="nav-link">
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
                <a href="doctors_shedule.jsp" class="nav-link active">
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
            <li class="nav-item mt-4 pt-2 border-top border-white-20 mx-3">
                <a href="logout.jsp" class="nav-link">
                    <i class="fas fa-sign-out-alt nav-icon"></i>
                    <span class="nav-text">Logout</span>
                </a>
            </li>
        </ul>
    </div>
    
    <!-- Main Content -->
    <div class="main-content">
        <!-- Doctor Info Banner -->
        <div class="doctor-info-banner">
            <div class="row align-items-center">
                <div class="col-md-8">
                    <h3 class="mb-2"><i class="fas fa-user-md me-2"></i> Dr. <%= doctorName %></h3>
                    <p class="mb-1"><i class="fas fa-briefcase me-2"></i> <%= specialization %></p>
                    <p class="mb-0"><i class="fas fa-hospital me-2"></i> <%= hospitalName %></p>
                </div>
                <div class="col-md-4 text-md-end mt-3 mt-md-0">
                    <button class="btn btn-light me-2" onclick="showLeaveForm()">
                        <i class="fas fa-calendar-plus me-1"></i> Apply Leave
                    </button>
                    <button class="btn btn-outline-light" onclick="window.print()">
                        <i class="fas fa-print me-1"></i> Print
                    </button>
                </div>
            </div>
        </div>
        
        <!-- Date Navigation -->
        <div class="date-nav">
            <button class="btn btn-outline-primary-custom" onclick="changeDate(-1)">
                <i class="fas fa-chevron-left"></i>
            </button>
            <div class="date-display">
                <i class="fas fa-calendar-alt me-2"></i>
                <%= selectedDate %>
                <%
                    try {
                        SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd");
                        java.util.Date date = sdf.parse(selectedDate);
                        SimpleDateFormat dayFormat = new SimpleDateFormat("EEEE");
                        out.print(" <span class='text-muted'>(" + dayFormat.format(date) + ")</span>");
                    } catch (Exception e) {}
                %>
            </div>
            <button class="btn btn-outline-primary-custom" onclick="changeDate(1)">
                <i class="fas fa-chevron-right"></i>
            </button>
            <input type="date" class="form-control" id="datePicker" value="<%= selectedDate %>" 
                   style="width: 150px; border-radius: 10px;" onchange="goToDate()">
        </div>
        
        <!-- Leave Indicator -->
        <% if (isOnLeave) { %>
        <div class="leave-indicator">
            <div>
                <i class="fas fa-calendar-times fa-2x me-3"></i>
                <strong>You are on leave today!</strong>
                <span class="ms-2"><%= leaveType.replace("_", " ") %> - <%= leaveReason %></span>
            </div>
            <span class="badge bg-light text-dark mt-2 mt-sm-0"><%= leaveStatus %></span>
        </div>
        <% } %>
        
        <div class="row">
            <!-- Left Column -->
            <div class="col-lg-8">
                <!-- Regular Schedule Card -->
                <div class="card">
                    <div class="card-header bg-primary-custom">
                        <h5 class="mb-0"><i class="fas fa-clock me-2"></i> Regular Schedule</h5>
                    </div>
                    <div class="card-body">
                        <% if (regularStartTime != null && !regularStartTime.isEmpty()) { %>
                            <div class="row text-center">
                                <div class="col-6">
                                    <p class="text-muted mb-1">Working Hours</p>
                                    <h4 class="text-primary"><%= regularStartTime.substring(0,5) %> - <%= regularEndTime.substring(0,5) %></h4>
                                </div>
                                <div class="col-6">
                                    <p class="text-muted mb-1">Slot Duration</p>
                                    <h4 class="text-primary">10 minutes</h4>
                                </div>
                            </div>
                        <% } else { %>
                            <div class="alert alert-warning mb-0">
                                <i class="fas fa-exclamation-triangle me-2"></i>
                                No regular schedule configured. Please contact administrator.
                            </div>
                        <% } %>
                    </div>
                </div>
                
                <!-- Today's Appointments -->
                <% if (!isOnLeave) { %>
                <div class="card">
                    <div class="card-header bg-primary-custom d-flex justify-content-between align-items-center">
                        <h5 class="mb-0"><i class="fas fa-calendar-check me-2"></i> Today's Appointments</h5>
                        <span class="badge bg-white text-primary"><%= appointments.size() %></span>
                    </div>
                    <div class="card-body">
                        <% if (appointments.isEmpty()) { %>
                            <div class="text-center py-5">
                                <i class="fas fa-calendar-day fa-3x text-muted mb-3"></i>
                                <h5>No appointments scheduled</h5>
                                <p class="text-muted">All time slots are available for booking.</p>
                            </div>
                        <% } else { %>
                            <div class="table-responsive">
                                <table class="table table-hover align-middle">
                                    <thead class="table-light">
                                        <tr>
                                            <th>Time</th>
                                            <th>Patient</th>
                                            <th>Reason</th>
                                            <th>Priority</th>
                                            <th>Status</th>
                                            <th>Arrived</th>
                                            <th>Actions</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <% for (Map<String, String> appointment : appointments) { 
                                            String priorityClass = "";
                                            String priorityBadge = "";
                                            switch(appointment.get("priority")) {
                                                case "high": 
                                                    priorityClass = "priority-high";
                                                    priorityBadge = "danger";
                                                    break;
                                                case "medium": 
                                                    priorityClass = "priority-medium";
                                                    priorityBadge = "warning";
                                                    break;
                                                case "low": 
                                                    priorityClass = "priority-low";
                                                    priorityBadge = "success";
                                                    break;
                                            }
                                            boolean isArrived = "1".equals(appointment.get("patient_arrived"));
                                        %>
                                        <tr class="<%= priorityClass %>">
                                            <td><strong><%= appointment.get("appointment_time").substring(0,5) %></strong></td>
                                            <td>
                                                <i class="fas fa-user-circle me-1"></i>
                                                <%= appointment.get("patient_name") %>
                                            </td>
                                            <td><%= appointment.get("reason").length() > 30 ? appointment.get("reason").substring(0,30) + "..." : appointment.get("reason") %></td>
                                            <td>
                                                <span class="badge bg-<%= priorityBadge %>"><%= appointment.get("priority") %></span>
                                            </td>
                                            <td>
                                                <span class="badge-status badge-<%= appointment.get("status") %>">
                                                    <%= appointment.get("status") %>
                                                </span>
                                            </td>
                                            <td>
                                                <% if (isArrived) { %>
                                                    <span class="badge bg-success"><i class="fas fa-check-circle"></i> Arrived</span>
                                                <% } else { %>
                                                    <span class="badge bg-secondary">Not yet</span>
                                                <% } %>
                                            </td>
                                            <td>
                                                <button class="btn btn-sm btn-outline-primary me-1" onclick="viewAppointment(<%= appointment.get("id") %>)" title="View Details">
                                                    <i class="fas fa-eye"></i>
                                                </button>
                                                <% if (!isArrived) { %>
                                                <button class="btn btn-sm btn-outline-success" onclick="markArrived(<%= appointment.get("id") %>)" title="Mark Arrived">
                                                    <i class="fas fa-check-double"></i>
                                                </button>
                                                <% } %>
                                            </td>
                                        </tr>
                                        <% } %>
                                    </tbody>
                                </table>
                            </div>
                            
                            <!-- Stats Row -->
                            <div class="row mt-3 g-3">
                                <div class="col-4">
                                    <div class="stat-card">
                                        <div class="stat-value"><%= appointments.size() %></div>
                                        <div class="text-muted small">Total</div>
                                    </div>
                                </div>
                                <div class="col-4">
                                    <div class="stat-card">
                                        <div class="stat-value"><%= patientsArrivedCount %></div>
                                        <div class="text-muted small">Arrived</div>
                                    </div>
                                </div>
                                <div class="col-4">
                                    <div class="stat-card">
                                        <div class="stat-value">
                                            <%= appointments.stream().filter(a -> "high".equals(a.get("priority"))).count() %>
                                        </div>
                                        <div class="text-muted small">High Priority</div>
                                    </div>
                                </div>
                            </div>
                        <% } %>
                    </div>
                </div>
                
                <!-- Available Time Slots -->
                <% if (regularStartTime != null && regularEndTime != null) { %>
                <div class="card">
                    <div class="card-header bg-primary-custom">
                        <h5 class="mb-0"><i class="fas fa-grid me-2"></i> Available Time Slots</h5>
                    </div>
                    <div class="card-body">
                        <div class="slot-grid">
                            <% for (Map<String, String> slot : availableSlots) { 
                                boolean isAvailable = "true".equals(slot.get("available"));
                            %>
                            <div class="slot <%= isAvailable ? "slot-available" : "slot-booked" %>"
                                 onclick="<%= isAvailable ? "bookSlot('" + slot.get("time_display") + "')" : "" %>">
                                <%= slot.get("time_display") %>
                                <% if (!isAvailable) { %>
                                    <i class="fas fa-lock ms-1"></i>
                                <% } %>
                            </div>
                            <% } %>
                            <% if (availableSlots.isEmpty()) { %>
                                <div class="col-12 text-center py-4">
                                    <i class="fas fa-hourglass-end fa-2x text-muted mb-2"></i>
                                    <p class="text-muted mb-0">No slots available for this day</p>
                                </div>
                            <% } %>
                        </div>
                    </div>
                </div>
                <% } %>
                <% } %>
            </div>
            
            <!-- Right Column -->
            <div class="col-lg-4">
                <!-- Stats Cards -->
                <div class="row g-3 mb-4">
                    <div class="col-6">
                        <div class="stat-card">
                            <i class="fas fa-calendar-day fa-2x text-primary mb-2"></i>
                            <div class="stat-value"><%= todayAppointmentsCount %></div>
                            <div class="text-muted small">Today's Appointments</div>
                        </div>
                    </div>
                    <div class="col-6">
                        <div class="stat-card">
                            <i class="fas fa-users fa-2x text-success mb-2"></i>
                            <div class="stat-value"><%= patientsArrivedCount %></div>
                            <div class="text-muted small">Patients Arrived</div>
                        </div>
                    </div>
                    <div class="col-6">
                        <div class="stat-card">
                            <i class="fas fa-spinner fa-2x text-warning mb-2"></i>
                            <div class="stat-value"><%= pendingLeavesCount %></div>
                            <div class="text-muted small">Pending Leaves</div>
                        </div>
                    </div>
                    <div class="col-6">
                        <div class="stat-card">
                            <i class="fas fa-calendar-week fa-2x text-info mb-2"></i>
                            <div class="stat-value"><%= upcomingAppointmentsCount %></div>
                            <div class="text-muted small">Upcoming (7 days)</div>
                        </div>
                    </div>
                </div>
                
                <!-- Leave Calendar -->
                <div class="card">
                    <div class="card-header bg-primary-custom">
                        <h5 class="mb-0"><i class="fas fa-calendar-alt me-2"></i> Leave Calendar</h5>
                    </div>
                    <div class="card-body">
                        <div class="calendar-grid">
                            <div class="text-center small fw-bold text-muted">Sun</div>
                            <div class="text-center small fw-bold text-muted">Mon</div>
                            <div class="text-center small fw-bold text-muted">Tue</div>
                            <div class="text-center small fw-bold text-muted">Wed</div>
                            <div class="text-center small fw-bold text-muted">Thu</div>
                            <div class="text-center small fw-bold text-muted">Fri</div>
                            <div class="text-center small fw-bold text-muted">Sat</div>
                        </div>
                        <div class="calendar-grid mt-2">
                            <% 
                                Calendar cal = Calendar.getInstance();
                                if (selectedDate != null && !selectedDate.isEmpty()) {
                                    try {
                                        SimpleDateFormat sdfParse = new SimpleDateFormat("yyyy-MM-dd");
                                        cal.setTime(sdfParse.parse(selectedDate));
                                    } catch (Exception e) {}
                                }
                                
                                int year = cal.get(Calendar.YEAR);
                                int month = cal.get(Calendar.MONTH);
                                
                                Calendar firstDayCal = Calendar.getInstance();
                                firstDayCal.set(year, month, 1);
                                int firstDayOfWeek = firstDayCal.get(Calendar.DAY_OF_WEEK);
                                int daysInMonth = firstDayCal.getActualMaximum(Calendar.DAY_OF_MONTH);
                                
                                int dayCounter = 1;
                                boolean monthStarted = false;
                                
                                // Create a map for quick leave lookup
                                Map<String, Map<String, String>> leaveMap = new HashMap<>();
                                for (Map<String, String> leave : leaveCalendar) {
                                    leaveMap.put(leave.get("date"), leave);
                                }
                                
                                for (int i = 0; i < 6; i++) {
                                    for (int j = 0; j < 7; j++) {
                                        if (!monthStarted && j + 1 == firstDayOfWeek) {
                                            monthStarted = true;
                                        }
                                        
                                        String dayClass = "calendar-day";
                                        String leaveBadge = "";
                                        String dayNumber = "";
                                        
                                        if (monthStarted && dayCounter <= daysInMonth) {
                                            String checkDate = String.format("%d-%02d-%02d", year, month + 1, dayCounter);
                                            boolean isLeaveDay = leaveMap.containsKey(checkDate);
                                            boolean isToday = false;
                                            
                                            // Check if today
                                            LocalDate today = LocalDate.now();
                                            if (dayCounter == today.getDayOfMonth() && month == today.getMonthValue() - 1 && year == today.getYear()) {
                                                dayClass += " today";
                                                isToday = true;
                                            }
                                            
                                            if (isLeaveDay) {
                                                dayClass += " leave";
                                                Map<String, String> leave = leaveMap.get(checkDate);
                                                leaveType = leave.get("type");
                                                String leaveChar = leaveType.equals("full_day") ? "F" : (leaveType.equals("half_day") ? "H" : "C");
                                                leaveBadge = "<span class='leave-badge-small ms-1'>" + leaveChar + "</span>";
                                            }
                                            
                                            dayNumber = "<div class='calendar-day-number'>" + dayCounter + leaveBadge + "</div>";
                                            dayCounter++;
                                        } else {
                                            dayNumber = "<div class='calendar-day-number text-muted'>-</div>";
                                        }
                                        
                                        out.println("<div class='" + dayClass + "'>" + dayNumber + "</div>");
                                    }
                                    if (dayCounter > daysInMonth) break;
                                }
                            %>
                        </div>
                        <div class="mt-3 d-flex justify-content-center gap-3 small">
                            <span><span class="badge bg-success me-1">F</span> Full Day</span>
                            <span><span class="badge bg-warning me-1">H</span> Half Day</span>
                            <span><span class="badge bg-info me-1">C</span> Custom</span>
                        </div>
                    </div>
                </div>
                
                <!-- Quick Actions -->
                <div class="card">
                    <div class="card-header bg-primary-custom">
                        <h5 class="mb-0"><i class="fas fa-bolt me-2"></i> Quick Actions</h5>
                    </div>
                    <div class="card-body">
                        <div class="d-grid gap-2">
                            <button class="btn btn-primary-custom" onclick="showLeaveForm()">
                                <i class="fas fa-calendar-plus me-2"></i> Apply for Leave
                            </button>
                            <button class="btn btn-outline-primary-custom" onclick="refreshSchedule()">
                                <i class="fas fa-sync-alt me-2"></i> Refresh Schedule
                            </button>
                            <button class="btn btn-outline-primary-custom" onclick="sendDailyReport()">
                                <i class="fas fa-envelope me-2"></i> Send Daily Report
                            </button>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
    
    <!-- Leave Application Modal -->
    <div class="modal fade" id="leaveModal" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog modal-lg">
            <div class="modal-content">
                <div class="modal-header" style="background: linear-gradient(135deg, var(--primary-color), var(--dark-green)); color: white;">
                    <h5 class="modal-title"><i class="fas fa-calendar-plus me-2"></i>Apply for Leave</h5>
                    <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
                </div>
                <form id="leaveForm" action="LeaveServlet" method="post">
                    <input type="hidden" name="action" value="apply_leave">
                    <input type="hidden" name="doctor_id" value="<%= doctorId %>">
                    
                    <div class="modal-body">
                        <div class="row">
                            <div class="col-md-6 mb-3">
                                <label class="form-label fw-bold">Leave Date *</label>
                                <input type="date" class="form-control" name="leave_date" required>
                            </div>
                            <div class="col-md-6 mb-3">
                                <label class="form-label fw-bold">Leave Type *</label>
                                <select class="form-select" name="leave_type" id="leaveType" required onchange="toggleTimeFields()">
                                    <option value="full_day">Full Day</option>
                                    <option value="half_day">Half Day</option>
                                    <option value="custom">Custom Hours</option>
                                </select>
                            </div>
                        </div>
                        
                        <div class="row" id="timeFields" style="display: none;">
                            <div class="col-md-6 mb-3">
                                <label class="form-label">Start Time</label>
                                <input type="time" class="form-control" name="start_time">
                            </div>
                            <div class="col-md-6 mb-3">
                                <label class="form-label">End Time</label>
                                <input type="time" class="form-control" name="end_time">
                            </div>
                        </div>
                        
                        <div class="mb-3">
                            <label class="form-label fw-bold">Reason for Leave *</label>
                            <textarea class="form-control" name="reason" rows="3" placeholder="Please specify the reason..." required></textarea>
                        </div>
                        
                        <div class="alert alert-info">
                            <i class="fas fa-info-circle me-2"></i>
                            Leave applications require admin approval. Please apply at least 3 days in advance.
                        </div>
                    </div>
                    <div class="modal-footer">
                        <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cancel</button>
                        <button type="submit" class="btn btn-primary-custom">Submit Application</button>
                    </div>
                </form>
            </div>
        </div>
    </div>
    
    <!-- Scripts -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/js/bootstrap.bundle.min.js"></script>
    <script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
    
    <script>
        // Date Navigation Functions
        function changeDate(days) {
            let currentDate = new Date('<%= selectedDate %>');
            currentDate.setDate(currentDate.getDate() + days);
            let newDate = currentDate.toISOString().split('T')[0];
            window.location.href = 'doctors_shedule.jsp?date=' + newDate;
        }
        
        function goToDate() {
            let date = document.getElementById('datePicker').value;
            window.location.href = 'doctors_shedule.jsp?date=' + date;
        }
        
        // Leave Modal Functions
        function showLeaveForm() {
            let modal = new bootstrap.Modal(document.getElementById('leaveModal'));
            modal.show();
            
            // Set minimum date to tomorrow
            let tomorrow = new Date();
            tomorrow.setDate(tomorrow.getDate() + 1);
            let minDate = tomorrow.toISOString().split('T')[0];
            document.querySelector('input[name="leave_date"]').min = minDate;
        }
        
        function toggleTimeFields() {
            let leaveType = document.getElementById('leaveType').value;
            let timeFields = document.getElementById('timeFields');
            let startTime = document.querySelector('input[name="start_time"]');
            let endTime = document.querySelector('input[name="end_time"]');
            
            if (leaveType === 'full_day') {
                timeFields.style.display = 'none';
                startTime.required = false;
                endTime.required = false;
            } else {
                timeFields.style.display = 'flex';
                startTime.required = true;
                endTime.required = true;
                
                if (leaveType === 'half_day') {
                    startTime.value = '09:00';
                    endTime.value = '13:00';
                } else {
                    startTime.value = '';
                    endTime.value = '';
                }
            }
        }
        
        // Appointment Actions
        function viewAppointment(appointmentId) {
            window.open('appointment_details.jsp?id=' + appointmentId, '_blank');
        }
        
        function markArrived(appointmentId) {
            if (confirm('Mark this patient as arrived?')) {
                $.ajax({
                    url: 'UpdateAppointmentServlet',
                    type: 'POST',
                    data: { appointment_id: appointmentId, action: 'mark_arrived' },
                    dataType: 'json',
                    success: function(data) {
                        if (data.success) {
                            alert('Patient marked as arrived successfully!');
                            location.reload();
                        } else {
                            alert('Error: ' + data.message);
                        }
                    },
                    error: function() {
                        alert('Network error. Please try again.');
                    }
                });
            }
        }
        
        function bookSlot(time) {
            if (confirm('Book appointment at ' + time + '?')) {
                window.open('book_appointment.jsp?date=<%= selectedDate %>&time=' + time, '_blank');
            }
        }
        
        // Other Actions
        function refreshSchedule() {
            location.reload();
        }
        
        function sendDailyReport() {
            $.ajax({
                url: 'ReportServlet',
                type: 'POST',
                data: { 
                    doctor_id: <%= doctorId %>, 
                    date: '<%= selectedDate %>', 
                    type: 'daily_report' 
                },
                dataType: 'json',
                success: function(data) {
                    alert(data.message || 'Daily report sent successfully!');
                },
                error: function() {
                    alert('Failed to send report. Please try again.');
                }
            });
        }
        
        // Leave Form Submission
        document.getElementById('leaveForm')?.addEventListener('submit', function(e) {
            e.preventDefault();
            
            let formData = new FormData(this);
            let submitBtn = this.querySelector('button[type="submit"]');
            let originalText = submitBtn.innerHTML;
            
            submitBtn.innerHTML = '<span class="spinner-border spinner-border-sm me-2"></span> Submitting...';
            submitBtn.disabled = true;
            
            $.ajax({
                url: 'LeaveServlet',
                type: 'POST',
                data: formData,
                processData: false,
                contentType: false,
                dataType: 'json',
                success: function(data) {
                    if (data.success) {
                        alert('Leave application submitted successfully! It is now pending approval.');
                        bootstrap.Modal.getInstance(document.getElementById('leaveModal')).hide();
                        location.reload();
                    } else {
                        alert('Error: ' + data.message);
                        submitBtn.innerHTML = originalText;
                        submitBtn.disabled = false;
                    }
                },
                error: function() {
                    alert('Network error. Please try again.');
                    submitBtn.innerHTML = originalText;
                    submitBtn.disabled = false;
                }
            });
        });
        
        // Auto-refresh every 5 minutes
        setInterval(refreshSchedule, 300000);
    </script>
</body>
</html>
