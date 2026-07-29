<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%@ page import="javax.servlet.http.HttpSession" %>
<%@ page import="org.json.JSONArray" %>
<%@ page import="org.json.JSONObject" %>
<%@ page import="java.util.*" %>
<%@ page import="java.text.SimpleDateFormat" %>

<%
// Handle form submissions for updates
if ("POST".equalsIgnoreCase(request.getMethod())) {
    String action = request.getParameter("action");
    String appointmentIdStr = request.getParameter("appointment_id");
    
    if (action != null && appointmentIdStr != null) {
        int appointmentId = Integer.parseInt(appointmentIdStr);
        Connection updateCon = null;
        PreparedStatement updatePs = null;
        
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            updateCon = DriverManager.getConnection(
                "jdbc:mysql://findmyflat-db-poc.mysql.database.azure.com:3306/mediconnect" +
                "?useSSL=true&requireSSL=true&verifyServerCertificate=false&allowPublicKeyRetrieval=true",
                "fmfadmin",
                "@Azure#2025Db!"
            );
            
            switch(action) {
                case "update_status":
                    String newStatus = request.getParameter("status");
                    updatePs = updateCon.prepareStatement(
                        "UPDATE appointments SET status = ? WHERE id = ?"
                    );
                    updatePs.setString(1, newStatus);
                    updatePs.setInt(2, appointmentId);
                    updatePs.executeUpdate();
                    session.setAttribute("success", "Appointment status updated successfully!");
                    break;
                    
                case "mark_arrived":
                    updatePs = updateCon.prepareStatement(
                        "UPDATE appointments SET patient_arrived = TRUE WHERE id = ?"
                    );
                    updatePs.setInt(1, appointmentId);
                    updatePs.executeUpdate();
                    session.setAttribute("success", "Patient marked as arrived!");
                    break;
                    
                case "cancel":
                    String cancelReason = request.getParameter("cancel_reason");
                    updatePs = updateCon.prepareStatement(
                        "UPDATE appointments SET status = 'cancelled', cancellation_reason = ? WHERE id = ?"
                    );
                    updatePs.setString(1, cancelReason);
                    updatePs.setInt(2, appointmentId);
                    updatePs.executeUpdate();
                    session.setAttribute("success", "Appointment cancelled successfully!");
                    break;
                    
                case "reschedule":
                    String newDate = request.getParameter("new_date");
                    String newTime = request.getParameter("new_time");
                    String rescheduleReason = request.getParameter("reschedule_reason");
                    
                    updatePs = updateCon.prepareStatement(
                        "UPDATE appointments SET appointment_date = ?, appointment_time = ?, " +
                        "status = 'rescheduled', reschedule_reason = ? WHERE id = ?"
                    );
                    updatePs.setDate(1, java.sql.Date.valueOf(newDate));
                    updatePs.setTime(2, java.sql.Time.valueOf(newTime + ":00"));
                    updatePs.setString(3, rescheduleReason);
                    updatePs.setInt(4, appointmentId);
                    updatePs.executeUpdate();
                    session.setAttribute("success", "Appointment rescheduled successfully!");
                    break;
                    
                case "create":
                    int patientId = Integer.parseInt(request.getParameter("patient_id"));
                    int doctorId = Integer.parseInt(request.getParameter("doctor_id"));
                    String appointmentDate = request.getParameter("appointment_date");
                    String appointmentTime = request.getParameter("appointment_time");
                    String priority = request.getParameter("priority");
                    String reason = request.getParameter("reason");
                    
                    // Get hospital_id from session
                    int hospitalId = (int) session.getAttribute("hospital_id");
                    
                    // Check if slot is available
                    PreparedStatement checkPs = updateCon.prepareStatement(
                        "SELECT COUNT(*) FROM appointments WHERE doctor_id = ? " +
                        "AND appointment_date = ? AND appointment_time = ? AND status != 'cancelled'"
                    );
                    checkPs.setInt(1, doctorId);
                    checkPs.setDate(2, java.sql.Date.valueOf(appointmentDate));
                    checkPs.setTime(3, java.sql.Time.valueOf(appointmentTime));
                    ResultSet checkRs = checkPs.executeQuery();
                    checkRs.next();
                    int count = checkRs.getInt(1);
                    checkRs.close();
                    checkPs.close();
                    
                    if (count == 0) {
                        // Slot available, create appointment
                        updatePs = updateCon.prepareStatement(
                            "INSERT INTO appointments (patient_id, doctor_id, hospital_id, " +
                            "appointment_date, appointment_time, status, priority, reason) " +
                            "VALUES (?, ?, ?, ?, ?, 'scheduled', ?, ?)"
                        );
                        updatePs.setInt(1, patientId);
                        updatePs.setInt(2, doctorId);
                        updatePs.setInt(3, hospitalId);
                        updatePs.setDate(4, java.sql.Date.valueOf(appointmentDate));
                        updatePs.setTime(5, java.sql.Time.valueOf(appointmentTime));
                        updatePs.setString(6, priority);
                        updatePs.setString(7, reason);
                        updatePs.executeUpdate();
                        session.setAttribute("success", "Appointment scheduled successfully!");
                    } else {
                        session.setAttribute("error", "Selected time slot is already booked!");
                    }
                    break;
            }
            
        } catch (Exception e) {
            e.printStackTrace();
            session.setAttribute("error", "Error: " + e.getMessage());
        } finally {
            try { if (updatePs != null) updatePs.close(); } catch (Exception e) {}
            try { if (updateCon != null) updateCon.close(); } catch (Exception e) {}
        }
        
        // Redirect to avoid form resubmission
        response.sendRedirect("Manage_Appointments.jsp");
        return;
    }
}

// Session validation
if (session == null || session.getAttribute("user_id") == null || !"receptionist".equals(session.getAttribute("role"))) {
    response.sendRedirect("login.jsp");
    return;
}

int userId = (int) session.getAttribute("user_id");
String receptionistName = "";
int hospitalId = 0;
String hospitalName = "";
String errorMessage = (String) session.getAttribute("error");
String successMessage = (String) session.getAttribute("success");

// Clear messages after displaying
session.removeAttribute("error");
session.removeAttribute("success");

// Database connection for initial data
Connection con = null;
PreparedStatement ps = null;
ResultSet rs = null;

List<Map<String, Object>> appointmentsList = new ArrayList<>();
List<Map<String, Object>> doctorsList = new ArrayList<>();
List<Map<String, Object>> patientsList = new ArrayList<>();

try {
    Class.forName("com.mysql.cj.jdbc.Driver");
    con = DriverManager.getConnection(
        "jdbc:mysql://findmyflat-db-poc.mysql.database.azure.com:3306/mediconnect" +
        "?useSSL=true&requireSSL=true&verifyServerCertificate=false&allowPublicKeyRetrieval=true",
        "fmfadmin",
        "@Azure#2025Db!"
    );
    
    // Get receptionist info
    ps = con.prepareStatement(
        "SELECT r.id, r.name, r.hospital_id, h.name AS hospital_name " +
        "FROM receptionists r " +
        "JOIN hospitals h ON r.hospital_id = h.id " +
        "WHERE r.user_id=?"
    );
    ps.setInt(1, userId);
    rs = ps.executeQuery();
    if (rs.next()) {
        receptionistName = rs.getString("name");
        hospitalId = rs.getInt("hospital_id");
        hospitalName = rs.getString("hospital_name");
        session.setAttribute("hospital_id", hospitalId);
    }
    rs.close();
    ps.close();
    
    // Fetch appointments
    ps = con.prepareStatement(
        "SELECT a.*, " +
        "p.name AS patient_name, p.contact AS patient_phone, " +
        "d.name AS doctor_name, d.specialization AS doctor_specialty, " +
        "h.name AS hospital_name " +
        "FROM appointments a " +
        "JOIN patients p ON a.patient_id = p.id " +
        "JOIN doctors d ON a.doctor_id = d.id " +
        "JOIN hospitals h ON a.hospital_id = h.id " +
        "WHERE a.hospital_id = ? " +
        "ORDER BY a.appointment_date DESC, a.appointment_time DESC"
    );
    ps.setInt(1, hospitalId);
    rs = ps.executeQuery();
    
    while (rs.next()) {
        Map<String, Object> appointment = new HashMap<>();
        appointment.put("id", rs.getInt("id"));
        appointment.put("appointment_date", rs.getDate("appointment_date"));
        appointment.put("appointment_time", rs.getTime("appointment_time"));
        appointment.put("status", rs.getString("status"));
        appointment.put("patient_arrived", rs.getBoolean("patient_arrived"));
        appointment.put("patient_id", rs.getInt("patient_id"));
        appointment.put("patient_name", rs.getString("patient_name"));
        appointment.put("patient_phone", rs.getString("patient_phone"));
        appointment.put("doctor_id", rs.getInt("doctor_id"));
        appointment.put("doctor_name", rs.getString("doctor_name"));
        appointment.put("doctor_specialty", rs.getString("doctor_specialty"));
        appointment.put("hospital_name", rs.getString("hospital_name"));
        appointment.put("reason", rs.getString("reason"));
        appointment.put("priority", rs.getString("priority"));
        appointment.put("cancellation_reason", rs.getString("cancellation_reason"));
        appointmentsList.add(appointment);
    }
    rs.close();
    ps.close();
    
    // Fetch doctors
    ps = con.prepareStatement(
        "SELECT id, name, specialization FROM doctors WHERE hospital_id = ? ORDER BY name"
    );
    ps.setInt(1, hospitalId);
    rs = ps.executeQuery();
    
    while (rs.next()) {
        Map<String, Object> doctor = new HashMap<>();
        doctor.put("id", rs.getInt("id"));
        doctor.put("name", rs.getString("name"));
        doctor.put("specialization", rs.getString("specialization"));
        doctorsList.add(doctor);
    }
    rs.close();
    ps.close();
    
    // Fetch patients
    ps = con.prepareStatement("SELECT id, name, contact FROM patients ORDER BY name");
    rs = ps.executeQuery();
    
    while (rs.next()) {
        Map<String, Object> patient = new HashMap<>();
        patient.put("id", rs.getInt("id"));
        patient.put("name", rs.getString("name"));
        patient.put("phone", rs.getString("contact"));
        patientsList.add(patient);
    }
    
} catch (Exception e) {
    e.printStackTrace();
    errorMessage = "Error loading data: " + e.getMessage();
} finally {
    try { if (rs != null) rs.close(); } catch (Exception e) {}
    try { if (ps != null) ps.close(); } catch (Exception e) {}
    try { if (con != null) con.close(); } catch (Exception e) {}
}

// Calculate stats
int todayAppointments = 0;
int arrivedCount = 0;
int pendingCount = 0;
java.sql.Date todayDate = new java.sql.Date(System.currentTimeMillis());

for (Map<String, Object> app : appointmentsList) {
    java.sql.Date appDate = (java.sql.Date) app.get("appointment_date");
    if (todayDate.equals(appDate)) {
        todayAppointments++;
    }
    if ((Boolean) app.get("patient_arrived")) {
        arrivedCount++;
    }
    if ("pending".equals(app.get("status"))) {
        pendingCount++;
    }
}

Set<Integer> doctorIds = new HashSet<>();
for (Map<String, Object> app : appointmentsList) {
    doctorIds.add((Integer) app.get("doctor_id"));
}
int activeDoctors = doctorIds.size();
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Manage Appointments | Healthcare Management System</title>
    
    <!-- Bootstrap CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/css/bootstrap.min.css" rel="stylesheet">
    <!-- Font Awesome -->
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <!-- Select2 for dropdowns -->
    <link href="https://cdn.jsdelivr.net/npm/select2@4.1.0-rc.0/dist/css/select2.min.css" rel="stylesheet" />
    <!-- FullCalendar -->
    <link href='https://cdn.jsdelivr.net/npm/fullcalendar@6.1.8/index.global.min.css' rel='stylesheet' />
    
    <style>
        :root {
            --primary: #2e7d32;
            --primary-light: #4caf50;
            --primary-dark: #1b5e20;
            --primary-extra-dark: #0f3d1f;
            --secondary: #26a69a;
            --accent: #29b6f6;
            --success: #4caf50;
            --warning: #ffc107;
            --danger: #f44336;
            --info: #29b6f6;
            --light: #f8f9fa;
            --dark: #212529;
            --text: #212529;
            --text-muted: #6c757d;
            --border: #e9ecef;
            --shadow: 0 2px 10px rgba(46, 125, 50, 0.08);
            --shadow-lg: 0 4px 20px rgba(46, 125, 50, 0.12);
            --shadow-xl: 0 8px 30px rgba(46, 125, 50, 0.15);
            --radius: 12px;
            --radius-sm: 8px;
            --transition: all 0.3s ease;
        }

        * {
            box-sizing: border-box;
        }

        body {
            font-family: 'Inter', 'Segoe UI', system-ui, -apple-system, sans-serif;
            background: linear-gradient(135deg, #F0FDF4 0%, #F9FAFB 100%);
            color: var(--text);
            line-height: 1.6;
            min-height: 100vh;
            overflow-x: hidden;
        }

        /* Custom Scrollbar */
        ::-webkit-scrollbar {
            width: 8px;
            height: 8px;
        }
        ::-webkit-scrollbar-track {
            background: var(--light);
            border-radius: 10px;
        }
        ::-webkit-scrollbar-thumb {
            background: var(--primary);
            border-radius: 10px;
        }

        /* Sidebar */
        .sidebar {
            background: var(--primary-dark);
            color: white;
            height: 100vh;
            position: fixed;
            width: 280px;
            box-shadow: 0 20px 25px rgba(0, 0, 0, 0.15);
            z-index: 1000;
            transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
            border-right: 1px solid rgba(255, 255, 255, 0.1);
            overflow-y: auto;
        }

        .sidebar-header {
            padding: 1.5rem;
            border-bottom: 1px solid rgba(255, 255, 255, 0.15);
            background: rgba(255, 255, 255, 0.05);
            position: sticky;
            top: 0;
            z-index: 2;
        }

        .brand {
            display: flex;
            align-items: center;
            gap: 0.75rem;
        }

        .brand-icon {
            width: 40px;
            height: 40px;
            border-radius: 12px;
            background: linear-gradient(135deg, rgba(255, 255, 255, 0.2), rgba(255, 255, 255, 0.1));
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1.25rem;
            box-shadow: 0 4px 12px rgba(0, 0, 0, 0.1);
            backdrop-filter: blur(10px);
        }

        .brand-text {
            font-size: 1.25rem;
            font-weight: 700;
            background: linear-gradient(135deg, #FFFFFF 0%, #D1FAE5 100%);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            background-clip: text;
            letter-spacing: -0.5px;
        }

        .receptionist-profile {
            padding: 1.5rem;
            text-align: center;
            border-bottom: 1px solid rgba(255, 255, 255, 0.15);
            background: rgba(255, 255, 255, 0.05);
        }

        .receptionist-avatar {
            width: 80px;
            height: 80px;
            border-radius: 50%;
            background: linear-gradient(135deg, rgba(255, 255, 255, 0.2), rgba(255, 255, 255, 0.1));
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 2rem;
            margin: 0 auto 1rem;
            box-shadow: 0 8px 20px rgba(0, 0, 0, 0.2);
            border: 3px solid rgba(255, 255, 255, 0.2);
            backdrop-filter: blur(10px);
        }

        .nav-menu {
            list-style: none;
            padding: 1rem 0;
            margin: 0;
        }

        .nav-item {
            margin: 0.25rem 0;
        }

        .nav-link {
            color: rgba(255, 255, 255, 0.85);
            text-decoration: none;
            padding: 0.875rem 1.5rem;
            margin: 0 0.5rem;
            border-radius: 8px;
            display: flex;
            align-items: center;
            gap: 1rem;
            transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
            position: relative;
            overflow: hidden;
        }

        .nav-link::before {
            content: '';
            position: absolute;
            left: 0;
            top: 0;
            height: 100%;
            width: 4px;
            background: white;
            transform: translateX(-100%);
            transition: transform 0.3s ease;
        }

        .nav-link:hover {
            background: rgba(255, 255, 255, 0.12);
            color: white;
            transform: translateX(5px);
            box-shadow: 0 4px 12px rgba(16, 185, 129, 0.2);
        }

        .nav-link:hover::before {
            transform: translateX(0);
        }

        .nav-link.active {
            background: rgba(255, 255, 255, 0.15);
            color: white;
            box-shadow: 0 4px 12px rgba(16, 185, 129, 0.3);
        }

        .nav-link.active::before {
            transform: translateX(0);
        }

        /* Main Content */
        .main-content {
            margin-left: 280px;
            padding: 2rem;
            transition: var(--transition);
            min-height: 100vh;
            position: relative;
        }

        /* Mobile Menu Button */
        .mobile-menu-btn {
            position: fixed;
            top: 1rem;
            left: 1rem;
            z-index: 1001;
            background: var(--primary);
            color: white;
            border: none;
            border-radius: var(--radius-sm);
            width: 48px;
            height: 48px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1.25rem;
            box-shadow: var(--shadow-lg);
            display: none;
        }

        /* Header */
        .dashboard-header {
            background: linear-gradient(135deg, #FFFFFF 0%, #F0FDF4 100%);
            border-radius: var(--radius);
            box-shadow: var(--shadow);
            padding: 1.75rem 2rem;
            margin-bottom: 2rem;
            border: 1px solid var(--primary-light);
            position: relative;
            overflow: hidden;
            z-index: 1;
        }

        .dashboard-header::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            width: 100%;
            height: 4px;
            background: linear-gradient(90deg, var(--primary), var(--primary-dark));
        }

        .user-profile {
            display: flex;
            align-items: center;
            gap: 1rem;
            padding: 0.75rem 1.25rem;
            background: var(--primary-light);
            border-radius: var(--radius);
            border: 1px solid var(--border);
            transition: var(--transition);
            position: relative;
            z-index: 1;
        }

        .user-avatar {
            width: 48px;
            height: 48px;
            border-radius: 50%;
            background: linear-gradient(135deg, var(--primary), var(--primary-dark));
            display: flex;
            align-items: center;
            justify-content: center;
            color: white;
            font-size: 1.25rem;
            box-shadow: 0 4px 12px rgba(16, 185, 129, 0.3);
        }

        /* Stats Cards */
        .stats-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(240px, 1fr));
            gap: 1.5rem;
            margin-bottom: 2rem;
        }

        .stat-card {
            background: linear-gradient(135deg, #FFFFFF 0%, #F0FDF4 100%);
            border-radius: var(--radius);
            padding: 1.75rem;
            box-shadow: var(--shadow);
            display: flex;
            align-items: center;
            gap: 1.5rem;
            transition: var(--transition);
            border: 1px solid var(--border);
            position: relative;
            overflow: hidden;
            z-index: 1;
        }

        .stat-card::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            background: linear-gradient(135deg, rgba(16, 185, 129, 0.05) 0%, rgba(16, 185, 129, 0.02) 100%);
            z-index: 0;
        }

        .stat-card:hover {
            transform: translateY(-5px);
            box-shadow: var(--shadow-xl);
            border-color: var(--primary);
        }

        .stat-icon {
            width: 70px;
            height: 70px;
            border-radius: 20px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1.75rem;
            position: relative;
            z-index: 1;
            box-shadow: 0 8px 16px rgba(0, 0, 0, 0.1);
        }

        .stat-icon.primary { background: linear-gradient(135deg, #10B981, #059669); color: white; }
        .stat-icon.success { background: linear-gradient(135deg, #10B981, #059669); color: white; }
        .stat-icon.warning { background: linear-gradient(135deg, #F59E0B, #D97706); color: white; }
        .stat-icon.danger { background: linear-gradient(135deg, #EF4444, #DC2626); color: white; }

        .stat-content {
            position: relative;
            z-index: 1;
        }

        .stat-content h3 {
            font-size: 2rem;
            font-weight: 700;
            color: var(--dark);
            margin-bottom: 0.25rem;
            background: linear-gradient(135deg, var(--primary), var(--primary-dark));
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            background-clip: text;
        }

        /* Cards */
        .card {
            border: none;
            border-radius: var(--radius);
            box-shadow: var(--shadow);
            margin-bottom: 1.5rem;
            background: linear-gradient(135deg, #FFFFFF 0%, #F9FAFB 100%);
            border: 1px solid var(--border);
            transition: var(--transition);
            position: relative;
            z-index: 1;
            overflow: visible !important;
        }

        .card-header {
            background: linear-gradient(135deg, #FFFFFF 0%, #F0FDF4 100%);
            border-bottom: 2px solid var(--primary-light);
            padding: 1.25rem 1.5rem;
            font-weight: 600;
            color: var(--dark);
            font-size: 1.1rem;
            border-radius: var(--radius) var(--radius) 0 0;
            position: relative;
            z-index: 1;
        }

        .card-body {
            overflow: visible !important;
            position: relative;
            z-index: 1;
            padding: 0;
        }

        /* Appointment Status Badges */
        .appointment-status {
            display: inline-block;
            padding: 0.35rem 1rem;
            border-radius: 20px;
            font-size: 0.75rem;
            font-weight: 600;
            text-transform: uppercase;
            letter-spacing: 0.5px;
            box-shadow: 0 2px 4px rgba(0, 0, 0, 0.1);
        }

        .status-scheduled { background: linear-gradient(135deg, #3B82F6, #1D4ED8); color: white; }
        .status-confirmed { background: linear-gradient(135deg, #10B981, #059669); color: white; }
        .status-pending { background: linear-gradient(135deg, #F59E0B, #D97706); color: white; }
        .status-completed { background: linear-gradient(135deg, #6B7280, #4B5563); color: white; }
        .status-cancelled { background: linear-gradient(135deg, #EF4444, #DC2626); color: white; }
        .status-rescheduled { background: linear-gradient(135deg, #8B5CF6, #7C3AED); color: white; }

        .priority-high { background: linear-gradient(135deg, #EF4444, #DC2626); color: white; }
        .priority-medium { background: linear-gradient(135deg, #F59E0B, #D97706); color: white; }
        .priority-low { background: linear-gradient(135deg, #3B82F6, #1D4ED8); color: white; }

        .arrived-badge {
            background: linear-gradient(135deg, #10B981, #059669);
            color: white;
            padding: 0.5rem 1rem;
            border-radius: 20px;
            font-size: 0.75rem;
            font-weight: 600;
            box-shadow: 0 4px 12px rgba(16, 185, 129, 0.3);
        }

        /* Buttons */
        .btn {
            border-radius: var(--radius-sm);
            font-weight: 500;
            padding: 0.625rem 1.5rem;
            transition: var(--transition);
            border: none;
        }

        .btn-primary {
            background: linear-gradient(135deg, var(--primary), var(--primary-dark));
        }

        .btn-primary:hover {
            background: linear-gradient(135deg, var(--primary-dark), var(--primary-extra-dark));
            transform: translateY(-2px);
            box-shadow: 0 8px 20px rgba(16, 185, 129, 0.3);
        }

        .btn-sm {
            padding: 0.375rem 0.75rem;
            font-size: 0.875rem;
        }

        /* Table Styling */
        .appointments-table-container {
            overflow-x: auto;
            position: relative;
        }

        .appointments-table {
            width: 100%;
            border-collapse: collapse;
            min-width: 800px;
        }

        .appointments-table thead tr {
            background: linear-gradient(135deg, var(--primary-light), #E0F2FE);
        }

        .appointments-table th {
            padding: 1rem 1.25rem;
            text-align: left;
            font-weight: 600;
            color: var(--primary-dark);
            border-bottom: 2px solid var(--primary-light);
            font-size: 0.875rem;
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }

        .appointments-table td {
            padding: 1rem 1.25rem;
            vertical-align: middle;
            border-bottom: 1px solid var(--border);
            background: white;
        }

        .appointments-table tbody tr {
            transition: var(--transition);
            border-left: 4px solid transparent;
        }

        .appointments-table tbody tr:hover {
            background: linear-gradient(135deg, rgba(16, 185, 129, 0.05), rgba(16, 185, 129, 0.02));
            border-left: 4px solid var(--primary);
        }

        /* Actions Dropdown */
        .actions-dropdown {
            position: relative;
            display: inline-block;
        }

        .actions-btn {
            background: linear-gradient(135deg, var(--primary), var(--primary-dark));
            border: none;
            color: white;
            padding: 0.5rem 1rem;
            border-radius: var(--radius-sm);
            font-size: 0.875rem;
            cursor: pointer;
            transition: var(--transition);
            display: inline-flex;
            align-items: center;
            gap: 0.5rem;
        }

        .actions-btn:hover {
            background: linear-gradient(135deg, var(--primary-dark), var(--primary-extra-dark));
            transform: translateY(-1px);
        }

        .actions-dropdown-menu {
            position: absolute;
            top: 100%;
            right: 0;
            margin-top: 0.5rem;
            background: white;
            border-radius: var(--radius-sm);
            box-shadow: 0 15px 40px rgba(0, 0, 0, 0.2);
            min-width: 220px;
            z-index: 10000;
            display: none;
            border: 1px solid var(--border);
            overflow: hidden;
        }

        .actions-dropdown-menu.show {
            display: block;
        }

        .dropdown-item-custom {
            display: flex;
            align-items: center;
            gap: 0.75rem;
            padding: 0.75rem 1rem;
            color: var(--text);
            text-decoration: none;
            transition: all 0.2s ease;
            cursor: pointer;
            background: none;
            border: none;
            width: 100%;
            text-align: left;
            font-size: 0.875rem;
        }

        .dropdown-item-custom:hover {
            background: linear-gradient(135deg, #F0FDF4 0%, #E8F5E9 100%);
            padding-left: 1.25rem;
        }

        .dropdown-item-custom.text-danger:hover {
            background: linear-gradient(135deg, #FEE2E2 0%, #FECACA 100%);
            color: #DC2626 !important;
        }

        .dropdown-divider-custom {
            height: 1px;
            background: var(--border);
            margin: 0.5rem 0;
        }

        /* Modal z-index fixes */
        .modal {
            z-index: 100000 !important;
        }

        .modal-backdrop {
            z-index: 99990 !important;
        }

        .modal-content {
            border-radius: var(--radius);
            border: none;
            box-shadow: var(--shadow-xl);
            background: linear-gradient(135deg, #FFFFFF 0%, #F9FAFB 100%);
        }

        .modal-header {
            background: linear-gradient(135deg, #FFFFFF 0%, #F0FDF4 100%);
            border-bottom: 2px solid var(--primary-light);
            border-radius: var(--radius) var(--radius) 0 0;
            padding: 1.5rem;
        }

        /* FIX: Select2 dropdown z-index to appear above modal */
        .select2-container--bootstrap-5 .select2-dropdown {
            z-index: 100050 !important;
        }
        
        .select2-container--bootstrap-5 .select2-selection {
            border: 2px solid #c8e6c9 !important;
            border-radius: 10px !important;
            min-height: 42px !important;
        }
        
        .select2-container--bootstrap-5 .select2-selection:hover {
            border-color: var(--primary) !important;
        }
        
        .select2-container--bootstrap-5.select2-container--open .select2-selection {
            border-color: var(--primary) !important;
            box-shadow: 0 0 0 3px rgba(46, 125, 50, 0.1) !important;
        }

        /* Filter Card Styles */
        .filter-card {
            background: linear-gradient(135deg, #FFFFFF 0%, #F0FDF4 100%);
            border-radius: var(--radius);
            box-shadow: var(--shadow);
            padding: 1.5rem;
            margin-bottom: 2rem;
            border: 1px solid var(--primary-light);
            position: relative;
            z-index: 1;
        }

        .filter-card .form-select {
            border: 2px solid #c8e6c9;
            border-radius: 10px;
            padding: 0.6rem 0.75rem;
            background-color: white;
            transition: all 0.3s ease;
        }

        .filter-card .form-select:hover {
            border-color: var(--primary);
            background-color: #f8fff8;
        }

        .filter-card .form-select:focus {
            border-color: var(--primary);
            box-shadow: 0 0 0 3px rgba(46, 125, 50, 0.1);
            outline: none;
        }

        .filter-card .form-control {
            border: 2px solid #c8e6c9;
            border-radius: 10px;
            padding: 0.6rem 0.75rem;
            transition: all 0.3s ease;
        }

        .filter-card .form-control:hover {
            border-color: var(--primary);
            background-color: #f8fff8;
        }

        .filter-card .form-control:focus {
            border-color: var(--primary);
            box-shadow: 0 0 0 3px rgba(46, 125, 50, 0.1);
            outline: none;
        }

        .filter-card .form-label {
            font-weight: 600;
            color: var(--primary-dark);
            margin-bottom: 0.5rem;
            font-size: 0.85rem;
        }

        /* Alerts */
        .alert {
            border-radius: var(--radius);
            border: none;
            padding: 1rem 1.5rem;
            box-shadow: var(--shadow);
            position: relative;
            z-index: 1;
        }

        .alert-success {
            background: linear-gradient(135deg, #D1FAE5, #A7F3D0);
            border-left: 4px solid var(--primary);
            color: var(--primary-extra-dark);
        }

        .alert-danger {
            background: linear-gradient(135deg, #FEE2E2, #FECACA);
            border-left: 4px solid var(--danger);
            color: #991B1B;
        }

        /* Calendar Styling */
        #calendar {
            position: relative;
            z-index: 1 !important;
        }

        .fc .fc-event {
            cursor: pointer;
            border-radius: 6px !important;
            border: none !important;
            padding: 4px 6px !important;
            margin: 2px 0 !important;
            box-shadow: 0 2px 4px rgba(0,0,0,0.1);
            transition: all 0.2s ease;
        }

        .fc .fc-event:hover {
            transform: translateX(3px);
            box-shadow: 0 4px 8px rgba(0,0,0,0.15);
        }

        /* Responsive */
        @media (max-width: 1200px) {
            .sidebar { width: 250px; }
            .main-content { margin-left: 250px; }
        }

        @media (max-width: 992px) {
            .sidebar { width: 250px; }
            .main-content { margin-left: 250px; }
            .mobile-menu-btn { display: flex; }
        }

        @media (max-width: 768px) {
            .sidebar { transform: translateX(-100%); width: 280px; }
            .sidebar.show { transform: translateX(0); box-shadow: 0 0 50px rgba(0,0,0,0.3); }
            .main-content { margin-left: 0; padding: 1rem; }
            .stats-grid { grid-template-columns: 1fr; }
            
            .actions-dropdown-menu {
                position: fixed !important;
                top: auto !important;
                left: 50% !important;
                transform: translateX(-50%) !important;
                width: 90%;
                max-width: 300px;
                right: auto !important;
            }
        }
    </style>
</head>
<body>
    <!-- Mobile Menu Button -->
    <button class="mobile-menu-btn d-lg-none" onclick="toggleSidebar()">
        <i class="fas fa-bars"></i>
    </button>

    <!-- Sidebar -->
    <div class="sidebar" id="sidebar">
        <div class="sidebar-header">
            <div class="brand">
                <div class="brand-icon">
                    <img src="uploads/logo.png" alt="CareSuite Logo" style="width: 40px; height: 40px; object-fit: contain;border-radius: 50%;">
                </div>
                <span class="brand-text">CareSuite</span>
            </div>
        </div>
        
        <div class="receptionist-profile">
            <div class="receptionist-avatar">
                <i class="fas fa-user-tie"></i>
            </div>
            <h6 class="mb-2 fw-bold"><%= receptionistName %></h6>
            <p class="small mb-0 opacity-90"><i class="fas fa-user-tag me-1"></i> Receptionist</p>
            <p class="small mt-2 mb-0 opacity-75">
                <i class="fas fa-hospital me-1"></i> <%= hospitalName != null ? hospitalName : "Hospital" %>
            </p>
        </div>
        
        <ul class="nav-menu">
            <li class="nav-item">
                <a href="receptionist_dashboard.jsp" class="nav-link">
                    <i class="fas fa-home nav-icon"></i>
                    <span class="nav-text">Dashboard</span>
                </a>
            </li>
            <li class="nav-item">
                <a href="Manage_Appointments.jsp" class="nav-link active">
                    <i class="fas fa-calendar-plus nav-icon"></i>
                    <span class="nav-text">Manage Appointments</span>
                </a>
            </li>
            <li class="nav-item">
                <a href="patient_registration.jsp" class="nav-link">
                    <i class="fas fa-user-plus nav-icon"></i>
                    <span class="nav-text">Patient Registration</span>
                </a>
            </li>
            <li class="nav-item">
                <a href="room_allocation.jsp" class="nav-link">
                    <i class="fas fa-bed nav-icon"></i>
                    <span class="nav-text">Room Allocation</span>
                </a>
            </li>
            <li class="nav-item">
                <a href="receptionists_reports.jsp" class="nav-link">
                    <i class="fas fa-chart-bar nav-icon"></i>
                    <span class="nav-text">Reports</span>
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
        <!-- Header -->
        <div class="dashboard-header">
            <div class="d-flex justify-content-between align-items-center flex-wrap gap-3">
                <div>
                    <h1 class="h3 mb-1">Manage Appointments</h1>
                    <p class="text-muted mb-0"><%= hospitalName %></p>
                </div>
                <div class="d-flex align-items-center flex-wrap gap-2">
                    <button class="btn btn-primary" data-bs-toggle="modal" data-bs-target="#newAppointmentModal">
                        <i class="fas fa-plus-circle me-2"></i>New Appointment
                    </button>
                    <button class="btn btn-outline-primary" data-bs-toggle="modal" data-bs-target="#calendarViewModal">
                        <i class="fas fa-calendar-alt me-2"></i>Calendar View
                    </button>
                    <div class="user-profile">
                        <div class="user-avatar">
                            <i class="fas fa-user-tie"></i>
                        </div>
                        <div class="user-info">
                            <h6 class="mb-0"><%= receptionistName %></h6>
                            <small class="text-muted">Receptionist</small>
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <!-- Stats Cards -->
        <div class="stats-grid">
            <div class="stat-card">
                <div class="stat-icon primary">
                    <i class="fas fa-calendar-check"></i>
                </div>
                <div class="stat-content">
                    <h3><%= todayAppointments %></h3>
                    <p>Today's Appointments</p>
                </div>
            </div>
            <div class="stat-card">
                <div class="stat-icon success">
                    <i class="fas fa-user-check"></i>
                </div>
                <div class="stat-content">
                    <h3><%= arrivedCount %></h3>
                    <p>Patients Arrived</p>
                </div>
            </div>
            <div class="stat-card">
                <div class="stat-icon warning">
                    <i class="fas fa-clock"></i>
                </div>
                <div class="stat-content">
                    <h3><%= pendingCount %></h3>
                    <p>Pending Confirmation</p>
                </div>
            </div>
            <div class="stat-card">
                <div class="stat-icon danger">
                    <i class="fas fa-user-md"></i>
                </div>
                <div class="stat-content">
                    <h3><%= activeDoctors %></h3>
                    <p>Active Doctors</p>
                </div>
            </div>
        </div>

        <!-- Alerts -->
        <% if (errorMessage != null && !errorMessage.isEmpty()) { %>
            <div class="alert alert-danger alert-dismissible fade show" role="alert">
                <i class="fas fa-exclamation-triangle me-2"></i>
                <%= errorMessage %>
                <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
            </div>
        <% } %>

        <% if (successMessage != null && !successMessage.isEmpty()) { %>
            <div class="alert alert-success alert-dismissible fade show" role="alert">
                <i class="fas fa-check-circle me-2"></i>
                <%= successMessage %>
                <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
            </div>
        <% } %>

        <!-- Enhanced Filter Options with Date Range -->
        <div class="filter-card">
            <div class="row g-3">
                <div class="col-md-3">
                    <label class="form-label fw-semibold"><i class="fas fa-filter me-1"></i> Status</label>
                    <select class="form-select" id="statusFilter">
                        <option value="">All Status</option>
                        <option value="scheduled">Scheduled</option>
                        <option value="confirmed">Confirmed</option>
                        <option value="pending">Pending</option>
                        <option value="completed">Completed</option>
                        <option value="cancelled">Cancelled</option>
                        <option value="rescheduled">Rescheduled</option>
                    </select>
                </div>
                <div class="col-md-3">
                    <label class="form-label fw-semibold"><i class="fas fa-user-md me-1"></i> Doctor</label>
                    <select class="form-select" id="doctorFilter">
                        <option value="">All Doctors</option>
                        <% for (Map<String, Object> doctor : doctorsList) { %>
                        <option value="<%= doctor.get("id") %>">
                            Dr. <%= doctor.get("name") %>
                        </option>
                        <% } %>
                    </select>
                </div>
                <div class="col-md-3">
                    <label class="form-label fw-semibold"><i class="fas fa-calendar-day me-1"></i> From Date</label>
                    <input type="date" class="form-control" id="dateFromFilter">
                </div>
                <div class="col-md-3">
                    <label class="form-label fw-semibold"><i class="fas fa-calendar-day me-1"></i> To Date</label>
                    <input type="date" class="form-control" id="dateToFilter">
                </div>
                <div class="col-md-12 d-flex justify-content-end gap-2 mt-2">
                    <button class="btn btn-outline-secondary" id="resetFilters">
                        <i class="fas fa-redo me-2"></i>Reset All Filters
                    </button>
                    <button class="btn btn-primary" id="applyFiltersBtn">
                        <i class="fas fa-search me-2"></i>Apply Filters
                    </button>
                </div>
            </div>
        </div>

        <!-- Appointments Table -->
        <div class="card">
            <div class="card-header d-flex justify-content-between align-items-center flex-wrap gap-2">
                <div class="d-flex align-items-center">
                    <i class="fas fa-list me-2"></i>All Appointments
                    <span class="badge bg-primary ms-2" id="appointmentsCount"><%= appointmentsList.size() %></span>
                </div>
                <div class="d-flex gap-2">
                    <button class="btn btn-sm btn-outline-primary" id="exportFilteredBtn">
                        <i class="fas fa-download me-1"></i> Export Filtered
                    </button>
                </div>
            </div>
            <div class="card-body">
                <div class="appointments-table-container">
                    <table class="appointments-table" id="appointmentsTable">
                        <thead>
                            <tr>
                                <th>Date & Time</th>
                                <th>Patient</th>
                                <th>Doctor</th>
                                <th>Priority</th>
                                <th>Status</th>
                                <th>Arrival</th>
                                <th style="width: 120px;">Actions</th>
                            </tr>
                        </thead>
                        <tbody id="appointmentsTableBody">
                            <% 
                            SimpleDateFormat displayDateFormat = new SimpleDateFormat("MMM dd, yyyy");
                            SimpleDateFormat displayTimeFormat = new SimpleDateFormat("hh:mm a");
                            
                            for (Map<String, Object> appointment : appointmentsList) {
                                java.sql.Date appointmentDate = (java.sql.Date) appointment.get("appointment_date");
                                Time appointmentTime = (Time) appointment.get("appointment_time");
                                String status = (String) appointment.get("status");
                                boolean patientArrived = (Boolean) appointment.get("patient_arrived");
                                String priority = (String) appointment.get("priority");
                                String priorityClass = priority != null ? priority.toLowerCase() : "low";
                                String statusClass = status != null ? status.toLowerCase() : "scheduled";
                            %>
                            <tr class="appointment-row" 
                                data-appointment-id="<%= appointment.get("id") %>"
                                data-status="<%= status != null ? status : "" %>" 
                                data-doctor="<%= appointment.get("doctor_id") %>" 
                                data-date="<%= appointmentDate != null ? appointmentDate.toString() : "" %>">
                                <td class="date-time-cell">
                                    <% if (appointmentDate != null) { %>
                                        <strong><%= displayDateFormat.format(appointmentDate) %></strong><br>
                                        <small class="text-muted"><%= appointmentTime != null ? displayTimeFormat.format(appointmentTime) : "Time TBD" %></small>
                                    <% } else { %>
                                        <span class="text-muted">Date not set</span>
                                    <% } %>
                                </td>
                                <td>
                                    <strong><%= appointment.get("patient_name") != null ? appointment.get("patient_name") : "N/A" %></strong><br>
                                    <small class="text-muted"><%= appointment.get("patient_phone") != null ? appointment.get("patient_phone") : "N/A" %></small>
                                </td>
                                <td>
                                    <strong>Dr. <%= appointment.get("doctor_name") != null ? appointment.get("doctor_name") : "N/A" %></strong><br>
                                    <small class="text-muted"><%= appointment.get("doctor_specialty") != null ? appointment.get("doctor_specialty") : "N/A" %></small>
                                </td>
                                <td>
                                    <span class="appointment-status priority-<%= priorityClass %>">
                                        <%= priority != null ? priority.substring(0, 1).toUpperCase() + priority.substring(1) : "Medium" %>
                                    </span>
                                </td>
                                <td>
                                    <span class="appointment-status status-<%= statusClass %>">
                                        <%= status != null ? status.substring(0, 1).toUpperCase() + status.substring(1) : "Scheduled" %>
                                    </span>
                                </td>
                                <td>
                                    <% if (patientArrived) { %>
                                        <span class="arrived-badge"><i class="fas fa-check-circle me-1"></i>Arrived</span>
                                    <% } else { %>
                                        <span class="text-muted"><i class="fas fa-clock me-1"></i>Not Arrived</span>
                                    <% } %>
                                </td>
                                <td class="actions-cell">
                                    <div class="actions-dropdown" data-appointment-id="<%= appointment.get("id") %>">
                                        <button type="button" class="actions-btn dropdown-trigger">
                                            <i class="fas fa-cog"></i> Actions
                                            <i class="fas fa-chevron-down ms-1" style="font-size: 10px;"></i>
                                        </button>
                                        <div class="actions-dropdown-menu">
                                            <% if ("pending".equals(status) && !patientArrived) { %>
                                                <form method="POST" class="action-form">
                                                    <input type="hidden" name="appointment_id" value="<%= appointment.get("id") %>">
                                                    <input type="hidden" name="action" value="update_status">
                                                    <button type="submit" name="status" value="confirmed" class="dropdown-item-custom">
                                                        <i class="fas fa-check-circle text-success" style="width: 18px;"></i> Confirm Appointment
                                                    </button>
                                                </form>
                                                <form method="POST" class="action-form">
                                                    <input type="hidden" name="appointment_id" value="<%= appointment.get("id") %>">
                                                    <input type="hidden" name="action" value="update_status">
                                                    <button type="submit" name="status" value="completed" class="dropdown-item-custom">
                                                        <i class="fas fa-flag-checkered text-info" style="width: 18px;"></i> Mark as Completed
                                                    </button>
                                                </form>
                                                <div class="dropdown-divider-custom"></div>
                                            <% } %>
                                            
                                            <% if (!"completed".equals(status) && !"cancelled".equals(status) && !patientArrived) { %>
                                                <form method="POST" class="action-form">
                                                    <input type="hidden" name="appointment_id" value="<%= appointment.get("id") %>">
                                                    <input type="hidden" name="action" value="mark_arrived">
                                                    <button type="submit" class="dropdown-item-custom">
                                                        <i class="fas fa-user-check text-success" style="width: 18px;"></i> Mark as Arrived
                                                    </button>
                                                </form>
                                                <div class="dropdown-divider-custom"></div>
                                            <% } %>
                                            
                                            <% if (!"completed".equals(status) && !"cancelled".equals(status) && !patientArrived) { %>
                                                <button type="button" class="dropdown-item-custom reschedule-trigger"
                                                        data-appointment-id="<%= appointment.get("id") %>"
                                                        data-appointment-date="<%= appointmentDate != null ? appointmentDate.toString() : "" %>">
                                                    <i class="fas fa-calendar-alt text-primary" style="width: 18px;"></i> Reschedule
                                                </button>
                                                <div class="dropdown-divider-custom"></div>
                                            <% } %>
                                            
                                            <button type="button" class="dropdown-item-custom view-details-trigger"
                                                    data-appointment-id="<%= appointment.get("id") %>">
                                                <i class="fas fa-eye text-info" style="width: 18px;"></i> View Details
                                            </button>
                                            
                                            <% if (!"completed".equals(status) && !"cancelled".equals(status) && !patientArrived) { %>
                                                <div class="dropdown-divider-custom"></div>
                                                <button type="button" class="dropdown-item-custom text-danger cancel-trigger"
                                                        data-appointment-id="<%= appointment.get("id") %>">
                                                    <i class="fas fa-times-circle" style="width: 18px;"></i> Cancel Appointment
                                                </button>
                                            <% } %>
                                        </div>
                                    </div>
                                </td>
                            </tr>
                            <% } %>
                            
                            <% if (appointmentsList.isEmpty()) { %>
                            <tr>
                                <td colspan="7" class="text-center text-muted py-5">
                                    <i class="fas fa-calendar-times fa-3x mb-3"></i>
                                    <h5 class="mb-2">No appointments found</h5>
                                    <p class="mb-3">Schedule a new appointment to get started</p>
                                    <button class="btn btn-primary" data-bs-toggle="modal" data-bs-target="#newAppointmentModal">
                                        <i class="fas fa-plus-circle me-2"></i>Schedule New Appointment
                                    </button>
                                </td>
                            </tr>
                            <% } %>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>
    </div>

    <!-- New Appointment Modal -->
    <div class="modal fade" id="newAppointmentModal" tabindex="-1" aria-hidden="true" data-bs-backdrop="static">
        <div class="modal-dialog modal-lg">
            <div class="modal-content">
                <form method="POST" id="appointmentForm">
                    <div class="modal-header">
                        <h5 class="modal-title"><i class="fas fa-plus-circle me-2"></i>Schedule New Appointment</h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                    </div>
                    <div class="modal-body">
                        <input type="hidden" name="action" value="create">
                        
                        <div class="row g-3">
                            <div class="col-md-6">
                                <label class="form-label">Patient <span class="text-danger">*</span></label>
                                <select class="form-select" name="patient_id" id="patientSelect" required style="width: 100%;">
                                    <option value="">Select Patient</option>
                                    <% for (Map<String, Object> patient : patientsList) { %>
                                    <option value="<%= patient.get("id") %>">
                                        <%= patient.get("name") %> (<%= patient.get("phone") %>)
                                    </option>
                                    <% } %>
                                </select>
                            </div>
                            
                            <div class="col-md-6">
                                <label class="form-label">Doctor <span class="text-danger">*</span></label>
                                <select class="form-select" name="doctor_id" id="doctorSelect" required style="width: 100%;">
                                    <option value="">Select Doctor</option>
                                    <% for (Map<String, Object> doctor : doctorsList) { %>
                                    <option value="<%= doctor.get("id") %>">
                                        Dr. <%= doctor.get("name") %> (<%= doctor.get("specialization") %>)
                                    </option>
                                    <% } %>
                                </select>
                            </div>
                            
                            <div class="col-md-6">
                                <label class="form-label">Appointment Date <span class="text-danger">*</span></label>
                                <input type="date" class="form-control" name="appointment_date" id="appointmentDate" required
                                       min="<%= new java.sql.Date(System.currentTimeMillis()) %>">
                            </div>
                            
                            <div class="col-md-6">
                                <label class="form-label">Appointment Time <span class="text-danger">*</span></label>
                                <select class="form-select" name="appointment_time" id="appointmentTimeSelect" required style="width: 100%;">
                                    <option value="">Select Time</option>
                                    <option value="09:00">09:00 AM</option>
                                    <option value="09:30">09:30 AM</option>
                                    <option value="10:00">10:00 AM</option>
                                    <option value="10:30">10:30 AM</option>
                                    <option value="11:00">11:00 AM</option>
                                    <option value="11:30">11:30 AM</option>
                                    <option value="12:00">12:00 PM</option>
                                    <option value="14:00">02:00 PM</option>
                                    <option value="14:30">02:30 PM</option>
                                    <option value="15:00">03:00 PM</option>
                                    <option value="15:30">03:30 PM</option>
                                    <option value="16:00">04:00 PM</option>
                                    <option value="16:30">04:30 PM</option>
                                    <option value="17:00">05:00 PM</option>
                                </select>
                            </div>
                            
                            <div class="col-md-6">
                                <label class="form-label">Priority</label>
                                <select class="form-select" name="priority" style="width: 100%;">
                                    <option value="low">Low</option>
                                    <option value="medium" selected>Medium</option>
                                    <option value="high">High</option>
                                </select>
                            </div>
                            
                            <div class="col-md-6">
                                <label class="form-label">Reason for Visit</label>
                                <input type="text" class="form-control" name="reason" placeholder="e.g., Regular Checkup, Follow-up">
                            </div>
                        </div>
                    </div>
                    <div class="modal-footer">
                        <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cancel</button>
                        <button type="submit" class="btn btn-primary">Schedule Appointment</button>
                    </div>
                </form>
            </div>
        </div>
    </div>

    <!-- Reschedule Modal -->
    <div class="modal fade" id="rescheduleModal" tabindex="-1" aria-hidden="true" data-bs-backdrop="static">
        <div class="modal-dialog">
            <div class="modal-content">
                <form method="POST">
                    <input type="hidden" name="action" value="reschedule">
                    <input type="hidden" name="appointment_id" id="rescheduleAppointmentId">
                    
                    <div class="modal-header">
                        <h5 class="modal-title"><i class="fas fa-calendar-alt me-2"></i>Reschedule Appointment</h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                    </div>
                    <div class="modal-body">
                        <div class="mb-3">
                            <label class="form-label">New Date <span class="text-danger">*</span></label>
                            <input type="date" class="form-control" name="new_date" id="rescheduleDate" required>
                        </div>
                        <div class="mb-3">
                            <label class="form-label">New Time <span class="text-danger">*</span></label>
                            <select class="form-select" name="new_time" id="rescheduleTime" required>
                                <option value="">Select Time</option>
                                <option value="09:00">09:00 AM</option>
                                <option value="09:30">09:30 AM</option>
                                <option value="10:00">10:00 AM</option>
                                <option value="10:30">10:30 AM</option>
                                <option value="11:00">11:00 AM</option>
                                <option value="11:30">11:30 AM</option>
                                <option value="12:00">12:00 PM</option>
                                <option value="14:00">02:00 PM</option>
                                <option value="14:30">02:30 PM</option>
                                <option value="15:00">03:00 PM</option>
                                <option value="15:30">03:30 PM</option>
                                <option value="16:00">04:00 PM</option>
                                <option value="16:30">04:30 PM</option>
                                <option value="17:00">05:00 PM</option>
                            </select>
                        </div>
                        <div class="mb-3">
                            <label class="form-label">Reason for Rescheduling</label>
                            <textarea class="form-control" name="reschedule_reason" rows="2" placeholder="Please provide a reason for rescheduling..."></textarea>
                        </div>
                    </div>
                    <div class="modal-footer">
                        <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cancel</button>
                        <button type="submit" class="btn btn-primary">Confirm Reschedule</button>
                    </div>
                </form>
            </div>
        </div>
    </div>

    <!-- Cancel Appointment Modal -->
    <div class="modal fade" id="cancelModal" tabindex="-1" aria-hidden="true" data-bs-backdrop="static">
        <div class="modal-dialog">
            <div class="modal-content">
                <form method="POST">
                    <input type="hidden" name="action" value="cancel">
                    <input type="hidden" name="appointment_id" id="cancelAppointmentId">
                    
                    <div class="modal-header">
                        <h5 class="modal-title"><i class="fas fa-times-circle me-2"></i>Cancel Appointment</h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                    </div>
                    <div class="modal-body">
                        <div class="alert alert-warning mb-3">
                            <i class="fas fa-exclamation-triangle me-2"></i>
                            Are you sure you want to cancel this appointment? This action cannot be undone.
                        </div>
                        <div class="mb-3">
                            <label class="form-label">Cancellation Reason <span class="text-danger">*</span></label>
                            <select class="form-select" name="cancel_reason" required>
                                <option value="">Select Reason</option>
                                <option value="Patient Request">Patient Request</option>
                                <option value="Doctor Unavailable">Doctor Unavailable</option>
                                <option value="Emergency">Emergency</option>
                                <option value="No Show">No Show</option>
                                <option value="Other">Other</option>
                            </select>
                        </div>
                        <div class="mb-3">
                            <label class="form-label">Additional Notes</label>
                            <textarea class="form-control" name="cancel_notes" rows="2" placeholder="Any additional notes..."></textarea>
                        </div>
                    </div>
                    <div class="modal-footer">
                        <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Go Back</button>
                        <button type="submit" class="btn btn-danger">Yes, Cancel Appointment</button>
                    </div>
                </form>
            </div>
        </div>
    </div>

    <!-- View Details Modal -->
    <div class="modal fade" id="viewModal" tabindex="-1" aria-hidden="true" data-bs-backdrop="static">
        <div class="modal-dialog modal-lg">
            <div class="modal-content">
                <div class="modal-header">
                    <h5 class="modal-title"><i class="fas fa-eye me-2"></i>Appointment Details</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>
                <div class="modal-body" id="appointmentDetails">
                    <div class="text-center py-4">
                        <i class="fas fa-spinner fa-spin fa-2x text-primary"></i>
                        <p class="mt-2">Loading details...</p>
                    </div>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Close</button>
                </div>
            </div>
        </div>
    </div>

    <!-- Calendar View Modal -->
    <div class="modal fade" id="calendarViewModal" tabindex="-1" aria-hidden="true" data-bs-backdrop="static">
        <div class="modal-dialog modal-xl">
            <div class="modal-content">
                <div class="modal-header">
                    <h5 class="modal-title"><i class="fas fa-calendar-alt me-2"></i>Appointments Calendar</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>
                <div class="modal-body">
                    <div id="calendar"></div>
                </div>
            </div>
        </div>
    </div>

    <!-- Scripts -->
    <script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/js/bootstrap.bundle.min.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/select2@4.1.0-rc.0/dist/js/select2.min.js"></script>
    <script src='https://cdn.jsdelivr.net/npm/fullcalendar@6.1.8/index.global.min.js'></script>
    
    <script>
    document.addEventListener('DOMContentLoaded', function() {
        // ==================== INITIALIZE SELECT2 WITH Z-INDEX FIX ====================
        // Initialize Select2 for modal dropdowns with proper z-index
        if (typeof $.fn.select2 !== 'undefined') {
            // Patient dropdown
            $('#patientSelect').select2({
                theme: 'bootstrap-5',
                width: '100%',
                dropdownParent: $('#newAppointmentModal'),
                placeholder: 'Select Patient'
            });
            
            // Doctor dropdown
            $('#doctorSelect').select2({
                theme: 'bootstrap-5',
                width: '100%',
                dropdownParent: $('#newAppointmentModal'),
                placeholder: 'Select Doctor'
            });
            
            // Time dropdown
            $('#appointmentTimeSelect').select2({
                theme: 'bootstrap-5',
                width: '100%',
                dropdownParent: $('#newAppointmentModal'),
                placeholder: 'Select Time'
            });
            
            // Filter dropdowns (no modal parent needed)
            $('.filter-card .form-select').select2({
                theme: 'bootstrap-5',
                width: '100%'
            });
        }
        
        // ==================== DROPDOWN HANDLING ====================
        function closeAllDropdowns() {
            document.querySelectorAll('.actions-dropdown-menu.show').forEach(function(menu) {
                menu.classList.remove('show');
            });
        }
        
        document.querySelectorAll('.dropdown-trigger').forEach(function(button) {
            button.addEventListener('click', function(e) {
                e.preventDefault();
                e.stopPropagation();
                
                var dropdown = this.closest('.actions-dropdown');
                var menu = dropdown.querySelector('.actions-dropdown-menu');
                
                closeAllDropdowns();
                menu.classList.toggle('show');
            });
        });
        
        document.addEventListener('click', function(e) {
            if (!e.target.closest('.actions-dropdown')) {
                closeAllDropdowns();
            }
        });
        
        document.querySelectorAll('.actions-dropdown-menu').forEach(function(menu) {
            menu.addEventListener('click', function(e) {
                e.stopPropagation();
            });
        });
        
        // ==================== ENHANCED FILTER FUNCTION ====================
        function filterAppointments() {
            var status = document.getElementById('statusFilter').value;
            var doctor = document.getElementById('doctorFilter').value;
            var dateFrom = document.getElementById('dateFromFilter').value;
            var dateTo = document.getElementById('dateToFilter').value;
            
            var rows = document.querySelectorAll('.appointment-row');
            var visibleCount = 0;
            
            rows.forEach(function(row) {
                var show = true;
                var rowStatus = row.getAttribute('data-status');
                var rowDoctor = row.getAttribute('data-doctor');
                var rowDate = row.getAttribute('data-date');
                
                if (status && rowStatus !== status) show = false;
                if (doctor && rowDoctor !== doctor) show = false;
                if (dateFrom && rowDate && rowDate < dateFrom) show = false;
                if (dateTo && rowDate && rowDate > dateTo) show = false;
                
                if (show) {
                    row.style.display = '';
                    visibleCount++;
                } else {
                    row.style.display = 'none';
                }
            });
            
            document.getElementById('appointmentsCount').innerText = visibleCount;
            
            var noResultsRow = document.getElementById('noResultsRow');
            if (visibleCount === 0 && rows.length > 0) {
                if (!noResultsRow) {
                    var tbody = document.getElementById('appointmentsTableBody');
                    var noResult = document.createElement('tr');
                    noResult.id = 'noResultsRow';
                    noResult.innerHTML = '<td colspan="7" class="text-center text-muted py-5">' +
                        '<i class="fas fa-filter fa-3x mb-3"></i>' +
                        '<h5 class="mb-2">No appointments match your filters</h5>' +
                        '<p class="mb-0">Try adjusting your filter criteria</p>' +
                        '</td>';
                    tbody.appendChild(noResult);
                } else {
                    noResultsRow.style.display = '';
                }
            } else if (noResultsRow) {
                noResultsRow.style.display = 'none';
            }
        }
        
        document.getElementById('applyFiltersBtn').addEventListener('click', filterAppointments);
        document.getElementById('statusFilter').addEventListener('change', filterAppointments);
        document.getElementById('doctorFilter').addEventListener('change', filterAppointments);
        document.getElementById('dateFromFilter').addEventListener('change', filterAppointments);
        document.getElementById('dateToFilter').addEventListener('change', filterAppointments);
        
        document.getElementById('resetFilters').addEventListener('click', function() {
            document.getElementById('statusFilter').val('').trigger('change');
            document.getElementById('doctorFilter').val('').trigger('change');
            document.getElementById('dateFromFilter').value = '';
            document.getElementById('dateToFilter').value = '';
            filterAppointments();
        });
        
        // ==================== EXPORT FUNCTION ====================
        document.getElementById('exportFilteredBtn').addEventListener('click', function() {
            var visibleRows = document.querySelectorAll('.appointment-row[style="display: "]');
            if (visibleRows.length === 0) {
                visibleRows = document.querySelectorAll('.appointment-row:not([style*="display: none"])');
            }
            
            if (visibleRows.length === 0) {
                alert('No data to export. Please adjust your filters.');
                return;
            }
            
            var csvData = [];
            csvData.push(['Date', 'Time', 'Patient Name', 'Patient Phone', 'Doctor', 'Specialty', 'Priority', 'Status', 'Arrived']);
            
            visibleRows.forEach(function(row) {
                var dateTimeCell = row.cells[0];
                var dateTimeHtml = dateTimeCell.innerHTML;
                var dateMatch = dateTimeHtml.match(/<strong>(.*?)<\/strong>/);
                var timeMatch = dateTimeHtml.match(/<small[^>]*>(.*?)<\/small>/);
                var date = dateMatch ? dateMatch[1] : '';
                var time = timeMatch ? timeMatch[1] : '';
                
                var patientName = row.cells[1].querySelector('strong')?.innerText || '';
                var patientPhone = row.cells[1].querySelector('small')?.innerText || '';
                var doctorName = row.cells[2].querySelector('strong')?.innerText || '';
                var doctorSpecialty = row.cells[2].querySelector('small')?.innerText || '';
                var priority = row.cells[3].innerText.trim();
                var status = row.cells[4].innerText.trim();
                var arrived = row.cells[5].innerText.trim();
                
                csvData.push([date, time, patientName, patientPhone, doctorName, doctorSpecialty, priority, status, arrived]);
            });
            
            var csvContent = csvData.map(row => row.map(cell => `"${cell}"`).join(',')).join('\n');
            var blob = new Blob([csvContent], { type: 'text/csv;charset=utf-8;' });
            var link = document.createElement('a');
            var url = URL.createObjectURL(blob);
            link.setAttribute('href', url);
            link.setAttribute('download', 'appointments_export.csv');
            link.style.visibility = 'hidden';
            document.body.appendChild(link);
            link.click();
            document.body.removeChild(link);
            URL.revokeObjectURL(url);
        });
        
        // ==================== RESCHEDULE MODAL ====================
        var rescheduleModal = new bootstrap.Modal(document.getElementById('rescheduleModal'));
        document.querySelectorAll('.reschedule-trigger').forEach(function(btn) {
            btn.addEventListener('click', function(e) {
                e.preventDefault();
                e.stopPropagation();
                closeAllDropdowns();
                
                var appointmentId = this.getAttribute('data-appointment-id');
                var appointmentDate = this.getAttribute('data-appointment-date');
                
                document.getElementById('rescheduleAppointmentId').value = appointmentId;
                
                var tomorrow = new Date();
                tomorrow.setDate(tomorrow.getDate() + 1);
                var dateInput = document.getElementById('rescheduleDate');
                dateInput.setAttribute('min', tomorrow.toISOString().split('T')[0]);
                
                if (appointmentDate && appointmentDate !== 'null') {
                    dateInput.value = appointmentDate;
                } else {
                    dateInput.value = '';
                }
                
                rescheduleModal.show();
            });
        });
        
        // ==================== CANCEL MODAL ====================
        var cancelModal = new bootstrap.Modal(document.getElementById('cancelModal'));
        document.querySelectorAll('.cancel-trigger').forEach(function(btn) {
            btn.addEventListener('click', function(e) {
                e.preventDefault();
                e.stopPropagation();
                closeAllDropdowns();
                
                var appointmentId = this.getAttribute('data-appointment-id');
                document.getElementById('cancelAppointmentId').value = appointmentId;
                cancelModal.show();
            });
        });
        
        // ==================== VIEW DETAILS MODAL ====================
        var viewModal = new bootstrap.Modal(document.getElementById('viewModal'));
        
        function loadAppointmentDetails(appointmentId) {
            var row = document.querySelector('tr[data-appointment-id="' + appointmentId + '"]');
            
            if (row) {
                var cells = row.cells;
                var dateTimeHtml = cells[0].innerHTML;
                var patientName = cells[1].querySelector('strong')?.innerText || 'N/A';
                var patientPhone = cells[1].querySelector('small')?.innerText || 'N/A';
                var doctorName = cells[2].querySelector('strong')?.innerText || 'N/A';
                var doctorSpecialty = cells[2].querySelector('small')?.innerText || 'N/A';
                var priorityHtml = cells[3].innerHTML;
                var statusHtml = cells[4].innerHTML;
                var arrivalHtml = cells[5].innerHTML;
                
                var dateMatch = dateTimeHtml.match(/<strong>(.*?)<\/strong>/);
                var timeMatch = dateTimeHtml.match(/<small[^>]*>(.*?)<\/small>/);
                var formattedDateTime = '';
                if (dateMatch) {
                    formattedDateTime = dateMatch[1];
                    if (timeMatch) formattedDateTime += ' at ' + timeMatch[1];
                }
                
                var html = '';
                html += '<div class="row">';
                html += '  <div class="col-md-6">';
                html += '    <div class="card bg-light mb-3">';
                html += '      <div class="card-body">';
                html += '        <h6 class="card-title text-primary mb-3"><i class="fas fa-user me-2"></i>Patient Information</h6>';
                html += '        <p class="mb-2"><strong>Name:</strong> ' + patientName + '</p>';
                html += '        <p class="mb-2"><strong>Phone:</strong> ' + patientPhone + '</p>';
                html += '        <p class="mb-0"><strong>Arrival Status:</strong> ' + arrivalHtml + '</p>';
                html += '      </div>';
                html += '    </div>';
                html += '  </div>';
                html += '  <div class="col-md-6">';
                html += '    <div class="card bg-light mb-3">';
                html += '      <div class="card-body">';
                html += '        <h6 class="card-title text-primary mb-3"><i class="fas fa-user-md me-2"></i>Doctor Information</h6>';
                html += '        <p class="mb-2"><strong>Name:</strong> ' + doctorName + '</p>';
                html += '        <p class="mb-0"><strong>Specialization:</strong> ' + doctorSpecialty + '</p>';
                html += '      </div>';
                html += '    </div>';
                html += '  </div>';
                html += '</div>';
                html += '<div class="card mb-3">';
                html += '  <div class="card-body">';
                html += '    <h6 class="card-title text-primary mb-3"><i class="fas fa-calendar-alt me-2"></i>Appointment Details</h6>';
                html += '    <div class="row">';
                html += '      <div class="col-md-6">';
                html += '        <p class="mb-2"><strong>Date & Time:</strong></p>';
                html += '        <p>' + (formattedDateTime || 'Not specified') + '</p>';
                html += '      </div>';
                html += '      <div class="col-md-6">';
                html += '        <p class="mb-2"><strong>Priority:</strong></p>';
                html += '        <p>' + priorityHtml + '</p>';
                html += '      </div>';
                html += '    </div>';
                html += '    <p class="mb-0"><strong>Status:</strong> ' + statusHtml + '</p>';
                html += '  </div>';
                html += '</div>';
                
                document.getElementById('appointmentDetails').innerHTML = html;
            } else {
                document.getElementById('appointmentDetails').innerHTML = '<div class="text-center py-4"><i class="fas fa-exclamation-triangle fa-2x text-warning"></i><p class="mt-2">Appointment details not found.</p></div>';
            }
        }
        
        document.querySelectorAll('.view-details-trigger').forEach(function(btn) {
            btn.addEventListener('click', function(e) {
                e.preventDefault();
                e.stopPropagation();
                closeAllDropdowns();
                
                var appointmentId = this.getAttribute('data-appointment-id');
                loadAppointmentDetails(appointmentId);
                viewModal.show();
            });
        });
        
        // ==================== CALENDAR ====================
        var calendar = null;
        var calendarModalEl = document.getElementById('calendarViewModal');
        
        if (calendarModalEl) {
            calendarModalEl.addEventListener('shown.bs.modal', function() {
                if (!calendar) {
                    var events = [];
                    <% for (Map<String, Object> appointment : appointmentsList) { 
                        java.sql.Date appDate = (java.sql.Date) appointment.get("appointment_date");
                        Time appTime = (Time) appointment.get("appointment_time");
                        String status = (String) appointment.get("status");
                        String color = "";
                        if (status != null) {
                            switch(status.toLowerCase()) {
                                case "confirmed": color = "#10B981"; break;
                                case "completed": color = "#6B7280"; break;
                                case "pending": color = "#F59E0B"; break;
                                case "cancelled": color = "#EF4444"; break;
                                default: color = "#3B82F6";
                            }
                        } else {
                            color = "#3B82F6";
                        }
                    %>
                    events.push({
                        id: <%= appointment.get("id") %>,
                        title: '<%= appointment.get("patient_name") %> - Dr. <%= appointment.get("doctor_name") %>',
                        start: '<%= appDate != null ? appDate.toString() : "" %>T<%= appTime != null ? appTime.toString() : "09:00:00" %>',
                        backgroundColor: '<%= color %>',
                        borderColor: '<%= color %>',
                        extendedProps: {
                            patient: '<%= appointment.get("patient_name") %>',
                            doctor: 'Dr. <%= appointment.get("doctor_name") %>',
                            status: '<%= status != null ? status : "" %>',
                            phone: '<%= appointment.get("patient_phone") %>',
                            specialty: '<%= appointment.get("doctor_specialty") %>'
                        }
                    });
                    <% } %>
                    
                    var calendarEl = document.getElementById('calendar');
                    calendar = new FullCalendar.Calendar(calendarEl, {
                        initialView: 'dayGridMonth',
                        headerToolbar: {
                            left: 'prev,next today',
                            center: 'title',
                            right: 'dayGridMonth,timeGridWeek,timeGridDay'
                        },
                        events: events,
                        eventClick: function(info) {
                            var event = info.event;
                            var props = event.extendedProps;
                            var dateTime = event.start;
                            var formattedDate = dateTime.toLocaleDateString('en-US', { 
                                weekday: 'long', 
                                year: 'numeric', 
                                month: 'long', 
                                day: 'numeric' 
                            });
                            var formattedTime = dateTime.toLocaleTimeString('en-US', { 
                                hour: '2-digit', 
                                minute: '2-digit' 
                            });
                            
                            alert(
                                'Appointment Details:\n\n' +
                                'Patient: ' + props.patient + '\n' +
                                'Phone: ' + props.phone + '\n' +
                                'Doctor: ' + props.doctor + '\n' +
                                'Specialty: ' + props.specialty + '\n' +
                                'Status: ' + props.status + '\n' +
                                'Date: ' + formattedDate + '\n' +
                                'Time: ' + formattedTime
                            );
                        },
                        height: '70vh'
                    });
                    calendar.render();
                } else {
                    calendar.render();
                }
            });
        }
        
        // ==================== FORM VALIDATION ====================
        var appointmentForm = document.getElementById('appointmentForm');
        if (appointmentForm) {
            appointmentForm.addEventListener('submit', function(e) {
                var dateInput = document.getElementById('appointmentDate');
                if (dateInput && dateInput.value) {
                    var date = new Date(dateInput.value);
                    var today = new Date();
                    today.setHours(0, 0, 0, 0);
                    if (date < today) {
                        e.preventDefault();
                        alert('Appointment date must be today or a future date.');
                    }
                }
            });
        }
        
        // ==================== SIDEBAR TOGGLE ====================
        window.toggleSidebar = function() {
            var sidebar = document.getElementById('sidebar');
            sidebar.classList.toggle('show');
        };
        
        document.addEventListener('click', function(event) {
            if (window.innerWidth <= 992) {
                var sidebar = document.getElementById('sidebar');
                var menuBtn = document.querySelector('.mobile-menu-btn');
                if (sidebar && menuBtn && 
                    !sidebar.contains(event.target) && 
                    !menuBtn.contains(event.target)) {
                    sidebar.classList.remove('show');
                }
            }
        });
        
        // Set default date range to last 30 days
        var today = new Date();
        var thirtyDaysAgo = new Date();
        thirtyDaysAgo.setDate(today.getDate() - 30);
        
        document.getElementById('dateFromFilter').value = thirtyDaysAgo.toISOString().split('T')[0];
        document.getElementById('dateToFilter').value = today.toISOString().split('T')[0];
        
        // Apply initial filter
        filterAppointments();
    });
    </script>
</body>
</html>