<%@ page language="java" contentType="text/html; charset=UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ page import="javax.servlet.http.HttpSession" %>
<%@ page import="org.json.JSONArray" %>
<%@ page import="org.json.JSONObject" %>
<%@ page import="java.util.*" %>

<%
if (session == null || session.getAttribute("user_id") == null || !"receptionist".equals(session.getAttribute("role"))) {
    response.sendRedirect("login.jsp");
    return;
}

int userId = (int) session.getAttribute("user_id");
String receptionistName = "";
int hospitalId = 0;
String hospitalName = "";
String eventsJson = "[]";
String doctorsJson = "[]";
String errorMessage = null;

Connection con = null;
PreparedStatement psReceptionist = null;
PreparedStatement psAppointments = null;
PreparedStatement psDoctors = null;
ResultSet rsReceptionist = null;
ResultSet rsAppointments = null;
ResultSet rsDoctors = null;

try {
    Class.forName("com.mysql.cj.jdbc.Driver");
    con = DriverManager.getConnection(
    	    "jdbc:mysql://findmyflat-db-poc.mysql.database.azure.com:3306/mediconnect" +
    	    "?useSSL=true&requireSSL=true&verifyServerCertificate=false&allowPublicKeyRetrieval=true",
    	    "fmfadmin",
    	    "@Azure#2025Db!"
    	);

    // Get receptionist info with hospital details
    psReceptionist = con.prepareStatement(
        "SELECT r.id, r.name, r.hospital_id, h.name AS hospital_name " +
        "FROM receptionists r " +
        "JOIN hospitals h ON r.hospital_id = h.id " +
        "WHERE r.user_id=?"
    );
    psReceptionist.setInt(1, userId);
    rsReceptionist = psReceptionist.executeQuery();
    if (rsReceptionist.next()) {
        receptionistName = rsReceptionist.getString("name");
        hospitalId = rsReceptionist.getInt("hospital_id");
        hospitalName = rsReceptionist.getString("hospital_name");
    }
    
    // Get all doctors for this hospital
    psDoctors = con.prepareStatement(
        "SELECT id, name, specialization FROM doctors WHERE hospital_id = ? ORDER BY name"
    );
    psDoctors.setInt(1, hospitalId);
    rsDoctors = psDoctors.executeQuery();
    
    JSONArray doctorsArray = new JSONArray();
    JSONObject allDoctorsOption = new JSONObject();
    allDoctorsOption.put("id", 0);
    allDoctorsOption.put("name", "All Doctors");
    allDoctorsOption.put("specialization", "");
    doctorsArray.put(allDoctorsOption);
    
    while (rsDoctors.next()) {
        JSONObject doctor = new JSONObject();
        doctor.put("id", rsDoctors.getInt("id"));
        doctor.put("name", rsDoctors.getString("name"));
        doctor.put("specialization", rsDoctors.getString("specialization"));
        doctorsArray.put(doctor);
    }
    doctorsJson = doctorsArray.toString();

    // Fetch all appointments for that hospital with enhanced details
    psAppointments = con.prepareStatement(
        "SELECT a.id, a.appointment_date, a.status, a.patient_arrived, a.doctor_id, " +
        "p.name AS patient_name, " +
        "d.name AS doctor_name, d.specialization AS doctor_specialty, " +
        "h.name AS hospital_name, h.location AS hospital_address, " +
        "pr.prescription AS prescription_text " +
        "FROM appointments a " +
        "JOIN patients p ON a.patient_id = p.id " +
        "JOIN doctors d ON a.doctor_id = d.id " +
        "JOIN hospitals h ON a.hospital_id = h.id " +
        "LEFT JOIN prescriptions pr ON a.id = pr.appointment_id " +
        "WHERE a.hospital_id = ? AND a.appointment_date >= CURDATE() - INTERVAL 30 DAY " +
        "ORDER BY a.appointment_date DESC, a.id DESC"
    );
    psAppointments.setInt(1, hospitalId);
    rsAppointments = psAppointments.executeQuery();

    JSONArray eventsArray = new JSONArray();
    while (rsAppointments.next()) {
        JSONObject event = new JSONObject();
        
        String patientName = rsAppointments.getString("patient_name");
        String doctorName = rsAppointments.getString("doctor_name");
        String status = rsAppointments.getString("status");
        boolean patientArrived = rsAppointments.getBoolean("patient_arrived");
        String appointmentDate = rsAppointments.getDate("appointment_date").toString();
        int appointmentId = rsAppointments.getInt("id");
        int doctorId = rsAppointments.getInt("doctor_id");
        
        // Create event title
        String title = patientName + " with Dr. " + doctorName;
        
        // Set color based on status and arrival
        String color;
        if (patientArrived) {
            color = "#10B981"; // green for arrived
        } else {
            switch(status.toLowerCase()) {
                case "confirmed":
                    color = "#3B82F6"; // blue
                    break;
                case "cancelled":
                    color = "#EF4444"; // red
                    break;
                case "completed":
                    color = "#6B7280"; // gray
                    break;
                default:
                    color = "#F59E0B"; // yellow for pending
            }
        }
        
        event.put("id", appointmentId);
        event.put("title", title);
        event.put("start", appointmentDate);
        event.put("backgroundColor", color);
        event.put("borderColor", color);
        event.put("textColor", "#FFFFFF");
        event.put("extendedProps", new JSONObject()
            .put("patientName", patientName)
            .put("doctorName", doctorName)
            .put("doctorId", doctorId)
            .put("specialty", rsAppointments.getString("doctor_specialty"))
            .put("status", status)
            .put("patientArrived", patientArrived)
            .put("hospitalName", rsAppointments.getString("hospital_name"))
            .put("hospitalAddress", rsAppointments.getString("hospital_address"))
            .put("prescription", rsAppointments.getString("prescription_text")) 
        );
        
        eventsArray.put(event);
    }
    eventsJson = eventsArray.toString();

} catch (Exception e) {
    e.printStackTrace();
    errorMessage = "Error loading appointments: " + e.getMessage();
} finally {
    try { if (rsAppointments != null) rsAppointments.close(); } catch (Exception e) {}
    try { if (psAppointments != null) psAppointments.close(); } catch (Exception e) {}
    try { if (rsDoctors != null) rsDoctors.close(); } catch (Exception e) {}
    try { if (psDoctors != null) psDoctors.close(); } catch (Exception e) {}
    try { if (rsReceptionist != null) rsReceptionist.close(); } catch (Exception e) {}
    try { if (psReceptionist != null) psReceptionist.close(); } catch (Exception e) {}
    try { if (con != null) con.close(); } catch (Exception e) {}
}
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Receptionist Dashboard | Healthcare Management System</title>
    
    <!-- Bootstrap CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/css/bootstrap.min.css" rel="stylesheet">
    <!-- Font Awesome -->
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <!-- FullCalendar -->
    <link href='https://cdn.jsdelivr.net/npm/fullcalendar@6.1.8/index.global.min.css' rel='stylesheet' />
    <!-- Select2 CSS -->
    <link href="https://cdn.jsdelivr.net/npm/select2@4.1.0-rc.0/dist/css/select2.min.css" rel="stylesheet" />
    <!-- Custom CSS -->
    <style>
        :root {
    /* Primary Medical Green */
    --primary: #2e7d32;
    --primary-light: #4caf50;
    --primary-dark: #1b5e20;
    --primary-extra-dark: #0f3d1f;

    /* Secondary & Accent */
    --secondary: #26a69a;   /* Teal */
    --accent: #29b6f6;      /* Accent blue */

    /* Status Colors */
    --success: #4caf50;
    --warning: #ffc107;
    --danger: #f44336;
    --info: #29b6f6;

    /* Neutrals */
    --light: #f8f9fa;
    --dark: #212529;
    --text: #212529;
    --text-muted: #6c757d;
    --border: #e9ecef;

    /* Elevation (medical, green-tinted) */
    --shadow: 0 2px 10px rgba(46, 125, 50, 0.08);
    --shadow-lg: 0 4px 20px rgba(46, 125, 50, 0.12);
    --shadow-xl: 0 8px 30px rgba(46, 125, 50, 0.15);

    /* Radius */
    --radius: 10px;
    --radius-sm: 6px;

    /* Motion */
    --transition: all 0.3s ease;
}

        body {
            font-family: 'Inter', 'Segoe UI', system-ui, -apple-system, sans-serif;
            background: linear-gradient(135deg, #F0FDF4 0%, #F9FAFB 100%);
            color: var(--text);
            line-height: 1.6;
            min-height: 100vh;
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

        ::-webkit-scrollbar-thumb:hover {
            background: var(--primary-dark);
        }

        /* Sidebar */
        .sidebar {
            background:var(--primary-dark);
            color: white;
            height: 100vh;
            position: fixed;
            width: 280px;
            box-shadow: 0 20px 25px rgba(0, 0, 0, 0.15);
            z-index: 1000;
            transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
            border-right: 1px solid rgba(255, 255, 255, 0.1);
        }

        .sidebar-header {
            padding: 1.5rem;
            border-bottom: 1px solid rgba(255, 255, 255, 0.15);
            background: rgba(255, 255, 255, 0.05);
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

        /* Receptionist Profile */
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

        .receptionist-profile h6 {
            color: white;
            font-size: 1.1rem;
            margin-bottom: 0.5rem;
            font-weight: 600;
        }

        .receptionist-profile .small {
            color: rgba(255, 255, 255, 0.9);
            font-size: 0.85rem;
            line-height: 1.4;
        }

        .receptionist-profile .opacity-90 {
            opacity: 0.9;
        }

        .receptionist-profile .opacity-75 {
            opacity: 0.75;
        }

        /* Navigation Menu */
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

        .nav-icon {
            font-size: 1.1rem;
            width: 24px;
            text-align: center;
        }

        .nav-text {
            font-weight: 500;
            font-size: 0.95rem;
        }

        .border-white-10 {
            border-color: rgba(255, 255, 255, 0.1) !important;
        }

        /* Main Content */
        .main-content {
            margin-left: 280px;
            padding: 2rem;
            transition: var(--transition);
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
        }

        .user-profile:hover {
            transform: translateY(-2px);
            box-shadow: var(--shadow);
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

        .stat-icon.primary { 
            background: linear-gradient(135deg, #10B981, #059669);
            color: white; 
        }
        .stat-icon.success { 
            background: linear-gradient(135deg, #10B981, #059669);
            color: white; 
        }
        .stat-icon.warning { 
            background: linear-gradient(135deg, #F59E0B, #D97706);
            color: white; 
        }
        .stat-icon.danger { 
            background: linear-gradient(135deg, #EF4444, #DC2626);
            color: white; 
        }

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

        .stat-content p {
            color: var(--text-muted);
            margin-bottom: 0;
            font-size: 0.9rem;
            font-weight: 500;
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
        }

        .card:hover {
            box-shadow: var(--shadow-lg);
        }

        .card-header {
            background: linear-gradient(135deg, #FFFFFF 0%, #F0FDF4 100%);
            border-bottom: 2px solid var(--primary-light);
            padding: 1.25rem 1.5rem;
            font-weight: 600;
            color: var(--dark);
            font-size: 1.1rem;
            border-radius: var(--radius) var(--radius) 0 0;
        }

        .card-header i {
            color: var(--primary);
            margin-right: 0.5rem;
        }

        /* Calendar */
        .fc {
            --fc-button-bg-color: var(--primary);
            --fc-button-border-color: var(--primary);
            --fc-button-hover-bg-color: var(--primary-dark);
            --fc-button-hover-border-color: var(--primary-dark);
            --fc-button-active-bg-color: var(--primary-extra-dark);
            --fc-button-active-border-color: var(--primary-extra-dark);
            --fc-event-bg-color: var(--primary);
            --fc-event-border-color: var(--primary);
            --fc-page-bg-color: transparent;
        }

        .fc .fc-button {
            border-radius: var(--radius-sm) !important;
            font-weight: 500;
            text-transform: capitalize;
        }

        .fc .fc-toolbar-title {
            font-weight: 600;
            color: var(--dark);
        }

        /* Updated Doctor Filter Section Styles - Fix for Select2 Dropdown */

/* Main filter section container */
.filter-section {
    background: linear-gradient(135deg, #FFFFFF 0%, #F9FAFB 100%);
    border-radius: var(--radius);
    padding: 1.25rem 1.5rem;
    margin-bottom: 1.5rem;
    border: 1px solid var(--border);
    box-shadow: var(--shadow);
    display: flex;
    align-items: center;
    gap: 1.5rem;
    flex-wrap: wrap;
}

.filter-label {
    font-weight: 600;
    color: var(--dark);
    margin-bottom: 0;
    display: flex;
    align-items: center;
    gap: 0.5rem;
}

.filter-label i {
    color: var(--primary);
    font-size: 1.1rem;
}

/* Doctor select container */
.doctor-select {
    min-width: 320px;
    flex: 1;
    max-width: 450px;
}

/* Select2 Container Overrides */
.doctor-select .select2-container {
    width: 100% !important;
}

.doctor-select .select2-container--default .select2-selection--single {
    height: 48px;
    border: 2px solid #e2e8f0;
    border-radius: 12px;
    background: white;
    padding: 0.5rem 1rem;
    transition: all 0.3s ease;
    box-shadow: 0 1px 2px rgba(0, 0, 0, 0.05);
}

.doctor-select .select2-container--default .select2-selection--single:hover {
    border-color: var(--primary-light);
}

.doctor-select .select2-container--default .select2-selection--single:focus,
.doctor-select .select2-container--default.select2-container--open .select2-selection--single {
    border-color: var(--primary);
    box-shadow: 0 0 0 3px rgba(46, 125, 50, 0.1);
    outline: none;
}

.doctor-select .select2-container--default .select2-selection--single .select2-selection__rendered {
    color: #1e293b;
    line-height: 32px;
    font-size: 0.95rem;
    font-weight: 500;
    padding-left: 0.5rem;
}

.doctor-select .select2-container--default .select2-selection--single .select2-selection__placeholder {
    color: #94a3b8;
    font-weight: 400;
}

.doctor-select .select2-container--default .select2-selection--single .select2-selection__arrow {
    height: 46px;
    right: 12px;
}

.doctor-select .select2-container--default .select2-selection--single .select2-selection__arrow b {
    border-color: #64748b transparent transparent transparent;
    border-width: 6px 5px 0 5px;
}

.doctor-select .select2-container--default.select2-container--open .select2-selection--single .select2-selection__arrow b {
    border-color: transparent transparent var(--primary) transparent;
    border-width: 0 5px 6px 5px;
}

/* Dropdown menu styling */
.doctor-select .select2-dropdown {
    border: 1px solid #e2e8f0;
    border-radius: 12px;
    box-shadow: 0 10px 25px -5px rgba(0, 0, 0, 0.1), 0 8px 10px -6px rgba(0, 0, 0, 0.02);
    overflow: hidden;
    margin-top: 6px;
}

.doctor-select .select2-results__options {
    max-height: 320px;
    overflow-y: auto;
}

/* Custom scrollbar for dropdown */
.doctor-select .select2-results__options::-webkit-scrollbar {
    width: 6px;
}

.doctor-select .select2-results__options::-webkit-scrollbar-track {
    background: #f1f5f9;
    border-radius: 10px;
}

.doctor-select .select2-results__options::-webkit-scrollbar-thumb {
    background: #cbd5e1;
    border-radius: 10px;
}

.doctor-select .select2-results__options::-webkit-scrollbar-thumb:hover {
    background: #94a3b8;
}

.doctor-select .select2-results__option {
    padding: 12px 16px;
    font-size: 0.9rem;
    color: #1e293b;
    transition: all 0.2s ease;
    border-bottom: 1px solid #f1f5f9;
}

.doctor-select .select2-results__option:last-child {
    border-bottom: none;
}

.doctor-select .select2-results__option--highlighted {
    background: linear-gradient(135deg, #f0fdf4 0%, #e8f5e9 100%) !important;
    color: var(--primary-dark) !important;
}

.doctor-select .select2-results__option--selected {
    background-color: #e8f5e9 !important;
    color: var(--primary-dark) !important;
    font-weight: 600;
    position: relative;
}

.doctor-select .select2-results__option--selected:after {
    content: "✓";
    position: absolute;
    right: 16px;
    color: var(--primary);
    font-weight: bold;
}

.doctor-select .select2-results__option[id*="0"] {
    font-weight: 600;
    color: var(--primary);
    background-color: #f8fafc;
}

/* Search box inside dropdown */
.doctor-select .select2-search--dropdown {
    padding: 8px 12px;
    border-bottom: 1px solid #e2e8f0;
    background: white;
}

.doctor-select .select2-search__field {
    border: 1px solid #e2e8f0 !important;
    border-radius: 8px !important;
    padding: 8px 12px !important;
    font-size: 0.85rem !important;
    width: 100%;
}

.doctor-select .select2-search__field:focus {
    border-color: var(--primary) !important;
    outline: none;
    box-shadow: 0 0 0 2px rgba(46, 125, 50, 0.1);
}

/* Active filter badge styling */
.active-filter {
    background: linear-gradient(135deg, #e8f5e9 0%, #c8e6c9 100%);
    border: 1px solid var(--primary-light);
    border-radius: 40px;
    padding: 0.5rem 1rem;
    color: var(--primary-dark);
    font-weight: 500;
    font-size: 0.85rem;
    display: inline-flex;
    align-items: center;
    gap: 0.5rem;
    box-shadow: 0 1px 2px rgba(0, 0, 0, 0.05);
}

.active-filter i:first-child {
    color: var(--primary);
    font-size: 0.8rem;
}

.clear-filter {
    color: #64748b;
    cursor: pointer;
    transition: all 0.2s ease;
    font-size: 0.9rem;
}

.clear-filter:hover {
    color: var(--danger);
    transform: scale(1.1);
}

/* Responsive adjustments */
@media (max-width: 768px) {
    .filter-section {
        flex-direction: column;
        align-items: stretch;
        gap: 1rem;
    }
    
    .doctor-select {
        min-width: auto;
        max-width: 100%;
    }
    
    .active-filter {
        justify-content: center;
    }
}

/* Loading state for select2 */
.doctor-select .select2-container--default .select2-selection--single .select2-selection__clear {
    font-size: 1.1rem;
    color: #94a3b8;
    margin-right: 8px;
}

.doctor-select .select2-container--default .select2-selection--single .select2-selection__clear:hover {
    color: var(--danger);
}

/* Disabled state */
.doctor-select .select2-container--default.select2-container--disabled .select2-selection--single {
    background-color: #f8fafc;
    border-color: #e2e8f0;
    cursor: not-allowed;
}

.doctor-select .select2-container--default.select2-container--disabled .select2-selection--single .select2-selection__rendered {
    color: #94a3b8;
}

/* Option group styling (if needed) */
.doctor-select .select2-results__option-group {
    font-weight: 700;
    color: var(--primary-dark);
    background: #f8fafc;
    padding: 8px 16px;
    font-size: 0.8rem;
    letter-spacing: 0.5px;
}

/* Custom styling for doctor options */
.doctor-select .select2-results__option .doctor-name {
    font-weight: 600;
    color: #1e293b;
}

.doctor-select .select2-results__option .doctor-specialty {
    font-size: 0.75rem;
    color: #64748b;
    margin-left: 6px;
}

/* Animation for dropdown */
.doctor-select .select2-dropdown {
    animation: dropdownFadeIn 0.2s ease;
}

@keyframes dropdownFadeIn {
    from {
        opacity: 0;
        transform: translateY(-8px);
    }
    to {
        opacity: 1;
        transform: translateY(0);
    }
}
        /* Appointment List */
        .appointment-item {
            display: flex;
            align-items: center;
            padding: 1.25rem;
            border-bottom: 1px solid var(--border);
            transition: var(--transition);
            background: white;
        }

        .appointment-item:hover {
            background: var(--primary-light);
            transform: translateX(5px);
            border-left: 4px solid var(--primary);
        }

        .appointment-item:last-child {
            border-bottom: none;
        }

        .appointment-time {
            background: linear-gradient(135deg, var(--primary), var(--primary-dark));
            color: white;
            padding: 0.75rem 1rem;
            border-radius: var(--radius-sm);
            text-align: center;
            min-width: 90px;
            margin-right: 1.25rem;
            box-shadow: 0 4px 12px rgba(16, 185, 129, 0.3);
        }

        .appointment-time .time {
            font-weight: 700;
            font-size: 1.1rem;
            margin-bottom: 0.25rem;
        }

        .appointment-time .date {
            font-size: 0.8rem;
            opacity: 0.9;
        }

        .appointment-details {
            flex: 1;
        }

        .appointment-details h6 {
            font-weight: 600;
            color: var(--dark);
            margin-bottom: 0.25rem;
        }

        .appointment-details p {
            color: var(--text);
            margin-bottom: 0.25rem;
            font-size: 0.9rem;
        }

        .appointment-details small {
            color: var(--text-muted);
            font-size: 0.8rem;
        }

        /* Status Badges */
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

        .status-arrived { 
            background: linear-gradient(135deg, #10B981, #059669);
            color: white; 
        }
        .status-confirmed { 
            background: linear-gradient(135deg, #3B82F6, #1D4ED8);
            color: white; 
        }
        .status-pending { 
            background: linear-gradient(135deg, #F59E0B, #D97706);
            color: white; 
        }
        .status-completed { 
            background: linear-gradient(135deg, #6B7280, #4B5563);
            color: white; 
        }
        .status-cancelled { 
            background: linear-gradient(135deg, #EF4444, #DC2626);
            color: white; 
        }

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
            border: none;
        }

        .btn-primary:hover {
            background: linear-gradient(135deg, var(--primary-dark), var(--primary-extra-dark));
            transform: translateY(-2px);
            box-shadow: 0 8px 20px rgba(16, 185, 129, 0.3);
        }

        .btn-success {
            background: linear-gradient(135deg, #10B981, #059669);
            border: none;
        }

        .btn-success:hover {
            background: linear-gradient(135deg, #059669, #047857);
            transform: translateY(-2px);
            box-shadow: 0 8px 20px rgba(16, 185, 129, 0.3);
        }

        .btn-warning {
            background: linear-gradient(135deg, #F59E0B, #D97706);
            border: none;
            color: white;
        }

        .btn-warning:hover {
            background: linear-gradient(135deg, #D97706, #B45309);
            transform: translateY(-2px);
            box-shadow: 0 8px 20px rgba(245, 158, 11, 0.3);
        }

        .btn-arrived {
            background: linear-gradient(135deg, #10B981, #059669);
            color: white;
            border: none;
            padding: 0.625rem 1.5rem;
            border-radius: var(--radius-sm);
            font-weight: 500;
            transition: var(--transition);
            box-shadow: 0 4px 12px rgba(16, 185, 129, 0.3);
        }

        .btn-arrived:hover {
            transform: translateY(-2px);
            box-shadow: 0 8px 20px rgba(16, 185, 129, 0.4);
            background: linear-gradient(135deg, #059669, #047857);
        }

        .btn-arrived:disabled {
            background: linear-gradient(135deg, #6B7280, #4B5563);
            cursor: not-allowed;
            transform: none;
            box-shadow: none;
        }

        /* Badges */
        .badge {
            padding: 0.35rem 0.75rem;
            font-weight: 600;
            border-radius: 20px;
        }

        .bg-primary {
            background: linear-gradient(135deg, var(--primary), var(--primary-dark)) !important;
        }

        /* Alerts */
        .alert {
            border-radius: var(--radius);
            border: none;
            padding: 1rem 1.5rem;
            box-shadow: var(--shadow);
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

        /* Modal */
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

        .modal-title {
            font-weight: 600;
            color: var(--dark);
        }

        .modal-body {
            padding: 1.5rem;
        }

        .modal-footer {
            border-top: 1px solid var(--border);
            padding: 1.25rem 1.5rem;
            background: var(--light);
            border-radius: 0 0 var(--radius) var(--radius);
        }

        /* Quick Actions */
        .d-grid .btn {
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 0.5rem;
            padding: 1rem;
            font-weight: 500;
            margin-bottom: 0.75rem;
            border-radius: var(--radius-sm);
            transition: var(--transition);
        }

        .d-grid .btn:last-child {
            margin-bottom: 0;
        }

        /* Responsive */
        @media (max-width: 1200px) {
            .sidebar { width: 250px; }
            .main-content { margin-left: 250px; }
        }

        @media (max-width: 992px) {
            .sidebar { width: 80px; }
            .sidebar .nav-text, 
            .sidebar .brand-text,
            .user-info { display: none; }
            .main-content { margin-left: 80px; }
            .nav-link { justify-content: center; }
            .nav-link i { margin-right: 0; }
        }

        @media (max-width: 768px) {
            .sidebar { 
                transform: translateX(-100%);
                width: 280px;
            }
            .sidebar.show { transform: translateX(0); }
            .main-content { margin-left: 0; }
            .stats-grid { grid-template-columns: 1fr; }
            .doctor-select { min-width: 100%; }
            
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
            }
        }
    </style>
    <!-- Select2 CSS -->
    <link href="https://cdn.jsdelivr.net/npm/select2@4.1.0-rc.0/dist/css/select2.min.css" rel="stylesheet" />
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
                <a href="receptionist_dashboard.jsp" class="nav-link active">
                    <i class="fas fa-home nav-icon"></i>
                    <span class="nav-text">Dashboard</span>
                </a>
            </li>
            <li class="nav-item">
                <a href="Manage_Appointments.jsp" class="nav-link">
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
            <div class="d-flex justify-content-between align-items-center">
                <div>
                    <h1 class="h3 mb-1">Receptionist Dashboard</h1>
                    <p class="text-muted mb-0">Welcome back, <strong><%= receptionistName %></strong></p>
                    <small class="text-muted"><i class="fas fa-hospital me-1"></i> <%= hospitalName %></small>
                </div>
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

        <!-- Stats Cards -->
        <div class="stats-grid">
            <div class="stat-card">
                <div class="stat-icon primary">
                    <i class="fas fa-calendar-day"></i>
                </div>
                <div class="stat-content">
                    <h3 id="todayAppointments">0</h3>
                    <p>Today's Appointments</p>
                </div>
            </div>
            <div class="stat-card">
                <div class="stat-icon success">
                    <i class="fas fa-user-check"></i>
                </div>
                <div class="stat-content">
                    <h3 id="arrivedPatients">0</h3>
                    <p>Patients Arrived</p>
                </div>
            </div>
            <div class="stat-card">
                <div class="stat-icon warning">
                    <i class="fas fa-clock"></i>
                </div>
                <div class="stat-content">
                    <h3 id="pendingArrivals">0</h3>
                    <p>Pending Arrivals</p>
                </div>
            </div>
            <div class="stat-card">
                <div class="stat-icon danger">
                    <i class="fas fa-user-md"></i>
                </div>
                <div class="stat-content">
                    <h3 id="activeDoctors">0</h3>
                    <p>Active Doctors</p>
                </div>
            </div>
        </div>

        <!-- Error Alert -->
        <% if (errorMessage != null) { %>
            <div class="alert alert-danger alert-dismissible fade show" role="alert">
                <i class="fas fa-exclamation-triangle me-2"></i>
                <%= errorMessage %>
                <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
            </div>
        <% } %>

        <!-- Success Alert -->
        <div id="successAlert" class="alert alert-success alert-dismissible fade show" style="display: none;" role="alert">
            <i class="fas fa-check-circle me-2"></i>
            <span id="successMessage"></span>
            <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
        </div>

        <div class="row">
            <!-- Left Column -->
            <div class="col-lg-8">
                <!-- Doctor Filter Section -->
                <div class="filter-section">
                    <div class="filter-label">
                        <i class="fas fa-user-md"></i>
                        <span>Filter by Doctor:</span>
                    </div>
                    <div class="doctor-select">
                        <select id="doctorFilter" class="" style="width: 100%;">
                            <!-- Options will be loaded dynamically -->
                        </select>
                    </div>
                    <div id="activeFilter" class="active-filter" style="display: none;">
                        <i class="fas fa-filter"></i>
                        <span id="selectedDoctorName">All Doctors</span>
                        <i class="fas fa-times-circle clear-filter ms-2" onclick="clearDoctorFilter()"></i>
                    </div>
                </div>

                <!-- Calendar -->
                <div class="card">
                    <div class="card-header">
                        <i class="fas fa-calendar-alt me-2"></i>Appointment Schedule
                    </div>
                    <div class="card-body p-3">
                        <div id="calendar"></div>
                    </div>
                </div>
            </div>

            <!-- Right Column -->
            <div class="col-lg-4">
                <!-- Today's Appointments -->
                <div class="card">
                    <div class="card-header d-flex justify-content-between align-items-center">
                        <div>
                            <i class="fas fa-list me-2"></i>Today's Appointments
                        </div>
                        <span class="badge bg-primary" id="todayCountBadge">0</span>
                    </div>
                    <div class="card-body p-0">
                        <div class="list-group list-group-flush" id="todayAppointmentsList">
                            <!-- Appointments will be loaded dynamically -->
                        </div>
                    </div>
                </div>

                <!-- Quick Actions -->
                <div class="card">
                    <div class="card-header">
                        <i class="fas fa-bolt me-2"></i>Quick Actions
                    </div>
                    <div class="card-body">
                        <div class="d-grid gap-2">
                            <a href="patient_registration.jsp" class="btn btn-primary">
                                <i class="fas fa-user-plus me-2"></i>Register New Patient
                            </a>
                            <a href="Manage_Appointments.jsp" class="btn btn-success">
                                <i class="fas fa-calendar-plus me-2"></i>Schedule Appointment
                            </a>
                            <button class="btn btn-warning" onclick="refreshData()">
                                <i class="fas fa-sync-alt me-2"></i>Refresh Data
                            </button>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <!-- Appointment Details Modal -->
    <div class="modal fade" id="appointmentModal" tabindex="-1" aria-labelledby="appointmentModalLabel" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered">
            <div class="modal-content">
                <div class="modal-header">
                    <h5 class="modal-title" id="appointmentModalLabel">Appointment Details</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>
                <div class="modal-body">
                    <div class="row">
                        <div class="col-12 mb-3">
                            <label class="form-label fw-semibold">Patient:</label>
                            <p class="mb-0" id="modalPatient"></p>
                            <small class="text-muted" id="modalPatientPhone"></small>
                        </div>
                        <div class="col-12 mb-3">
                            <label class="form-label fw-semibold">Doctor:</label>
                            <p class="mb-0" id="modalDoctor"></p>
                            <small class="text-muted" id="modalSpecialty"></small>
                        </div>
                        <div class="col-12 mb-3">
                            <label class="form-label fw-semibold">Appointment Date:</label>
                            <p class="mb-0" id="modalDateTime"></p>
                        </div>
                        <div class="col-12 mb-3">
                            <label class="form-label fw-semibold">Status:</label>
                            <span class="appointment-status" id="modalStatus"></span>
                        </div>
                        <div class="col-12 mb-3">
                            <label class="form-label fw-semibold">Arrival Status:</label>
                            <div id="arrivalStatusSection">
                                <span class="arrival-badge" id="modalArrivalStatus"></span>
                            </div>
                        </div>
                    </div>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Close</button>
                    <button type="button" class="btn btn-success" id="markArrivedBtn">
                        <i class="fas fa-user-check me-1"></i> Mark as Arrived
                    </button>
                </div>
            </div>
        </div>
    </div>

    <!-- jQuery -->
    <script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
    <!-- Bootstrap JS -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/js/bootstrap.bundle.min.js"></script>
    <!-- FullCalendar -->
    <script src="https://cdn.jsdelivr.net/npm/fullcalendar@6.1.8/index.global.min.js"></script>
    <!-- Select2 JS -->
    <script src="https://cdn.jsdelivr.net/npm/select2@4.1.0-rc.0/dist/js/select2.min.js"></script>

    <script>
        // Global variables
        let calendar = null;
        let allEvents = <%= eventsJson %>;
        let doctors = <%= doctorsJson %>;
        let currentDoctorFilter = 0; // 0 means all doctors
        
        document.addEventListener('DOMContentLoaded', function() {
            initializeDoctorFilter();
            initializeCalendar();
            loadTodayAppointments();
            calculateStats();
        });

        function initializeDoctorFilter() {
            // Initialize Select2
            $('#doctorFilter').select2({
                placeholder: 'Select a doctor to filter',
                allowClear: true,
                width: '100%',
                data: doctors.map(function(doctor) {
                    let name = doctor.name ? doctor.name : 'Unknown';
                    let spec = doctor.specialization ? doctor.specialization : 'General';

                    return {
                        id: doctor.id,
                        text: doctor.id === 0 
                            ? 'All Doctors'
                            : 'Dr. ' + name + ' (' + spec + ')'
                    };
                })

            });

            // Handle filter change
            $('#doctorFilter').on('select2:select', function(e) {
                const doctorId = e.params.data.id;
                currentDoctorFilter = parseInt(doctorId);
                
                // Update active filter display
                const selectedDoctor = doctors.find(d => d.id == doctorId);
                if (selectedDoctor) {
                    if (doctorId == 0) {
                        $('#selectedDoctorName').text('All Doctors');
                        $('#activeFilter').hide();
                    } else {
                        $('#selectedDoctorName').text(`Dr. ${selectedDoctor.name} - ${selectedDoctor.specialization}`);
                        $('#activeFilter').show();
                    }
                }
                
                filterCalendarByDoctor(currentDoctorFilter);
            });

            // Handle filter clear
            $('#doctorFilter').on('select2:clear', function() {
                clearDoctorFilter();
            });
        }

        function initializeCalendar() {
            const calendarEl = document.getElementById('calendar');
            
            calendar = new FullCalendar.Calendar(calendarEl, {
                initialView: 'dayGridMonth',
                height: 'auto',
                headerToolbar: { 
                    left: 'prev,next today', 
                    center: 'title', 
                    right: 'dayGridMonth,timeGridWeek,timeGridDay' 
                },
                events: allEvents,
                eventClick: function(info) {
                    showAppointmentDetails(info.event);
                },
                eventDidMount: function(info) {
                    const props = info.event.extendedProps;
                    let statusText = props.status;
                    if (props.patientArrived) {
                        statusText += ' • Arrived';
                    }
                    info.el.setAttribute('title', info.event.title + " - " + statusText);
                    
                    // Add custom styling
                    info.el.style.boxShadow = '0 4px 12px rgba(0, 0, 0, 0.1)';
                    info.el.style.borderRadius = '6px';
                    info.el.style.border = 'none';
                    info.el.style.padding = '4px';
                },
                dayCellDidMount: function(info) {
                    if (info.date.toDateString() === new Date().toDateString()) {
                        info.el.style.backgroundColor = 'var(--primary-light)';
                    }
                }
            });

            calendar.render();
            
            // Apply initial filter if any
            if (currentDoctorFilter !== 0) {
                filterCalendarByDoctor(currentDoctorFilter);
            }
        }

        function filterCalendarByDoctor(doctorId) {
            if (!calendar) return;
            
            let filteredEvents;
            
            if (doctorId === 0) {
                // Show all events
                filteredEvents = allEvents;
            } else {
                // Filter events by doctor ID
                filteredEvents = allEvents.filter(event => 
                    event.extendedProps && event.extendedProps.doctorId == doctorId
                );
            }
            
            // Update calendar events
            calendar.removeAllEvents();
            calendar.addEventSource(filteredEvents);
            
            // Update today's appointments with filter
            loadTodayAppointments(doctorId);
            
            // Update stats with filter
            calculateStats(doctorId);
            
            // Show success message
			let doctorName = 'All Doctors';

if (doctorId !== 0) {
    const selectedDoctor = doctors.find(function(d) {
        return d.id == doctorId;
    });

    if (selectedDoctor) {
        doctorName = 'Dr. ' + selectedDoctor.name;
    }
}

showSuccess('Showing appointments for ' + doctorName);

        }

        function clearDoctorFilter() {
            $('#doctorFilter').val(null).trigger('change');
            currentDoctorFilter = 0;
            $('#activeFilter').hide();
            filterCalendarByDoctor(0);
        }

        function loadTodayAppointments(doctorId = 0) {
            const today = new Date().toISOString().split('T')[0];
            
            let filteredEvents = allEvents;
            if (doctorId !== 0) {
                filteredEvents = allEvents.filter(event => 
                    event.extendedProps && event.extendedProps.doctorId == doctorId
                );
            }
            
            const todayAppointments = filteredEvents.filter(event => event.start === today);
            
            const container = document.getElementById('todayAppointmentsList');
            const badge = document.getElementById('todayCountBadge');
            
            badge.textContent = todayAppointments.length;
            
            if (todayAppointments.length === 0) {
                container.innerHTML = `
                    <div class="appointment-item">
                        <div class="appointment-details text-center text-muted py-4">
                            <i class="fas fa-calendar-times fa-2x mb-3"></i>
                            <p class="mb-0">No appointments for today</p>
                            <small class="text-muted">Check back later or schedule new appointments</small>
                        </div>
                    </div>
                `;
                return;
            }
            
            container.innerHTML = todayAppointments.map(event => {
                const props = event.extendedProps;
                const date = new Date(event.start);
                const timeString = date.toLocaleTimeString('en-US', { hour: '2-digit', minute: '2-digit' });
                const dateString = date.toLocaleDateString('en-US', { month: 'short', day: 'numeric' });
                
                let statusClass = 'status-' + props.status;
                if (props.patientArrived) {
                    statusClass = 'status-arrived';
                }
                
                return `
                    <div class="appointment-item" onclick="showAppointmentDetailsManual(${event.id})" style="cursor: pointer;">
                        <div class="appointment-time">
                            <div class="time">${timeString}</div>
                            <div class="date">${dateString}</div>
                        </div>
                        <div class="appointment-details">
                            <h6>${props.patientName}</h6>
                            <p class="mb-1">Dr. ${props.doctorName}</p>
                            <small class="text-muted">${props.specialty}</small>
                        </div>
                        <span class="appointment-status ${statusClass}">
                            ${props.patientArrived ? 'Arrived' : props.status}
                        </span>
                    </div>
                `;
            }).join('');
        }

        function showAppointmentDetails(event) {
            const props = event.extendedProps;
            const date = new Date(event.start);
            const dateTimeString = date.toLocaleString('en-US', {
                weekday: 'long',
                year: 'numeric',
                month: 'long',
                day: 'numeric',
                hour: '2-digit',
                minute: '2-digit'
            });

            document.getElementById('modalPatient').textContent = props.patientName;
            document.getElementById('modalPatientPhone').textContent = props.patientPhone || 'Phone not available';
            document.getElementById('modalDoctor').textContent = props.doctorName;
            document.getElementById('modalSpecialty').textContent = props.specialty;
            document.getElementById('modalDateTime').textContent = dateTimeString;

            const statusElement = document.getElementById('modalStatus');
            statusElement.textContent = props.status.charAt(0).toUpperCase() + props.status.slice(1);
            statusElement.className = 'appointment-status status-' + props.status;

            const arrivalElement = document.getElementById('modalArrivalStatus');
            if (props.patientArrived) {
                arrivalElement.textContent = 'Patient Arrived ✓';
                arrivalElement.className = 'arrived-badge';
                document.getElementById('markArrivedBtn').disabled = true;
                document.getElementById('markArrivedBtn').innerHTML = '<i class="fas fa-check me-1"></i> Already Arrived';
            } else {
                arrivalElement.textContent = 'Waiting for Arrival';
                arrivalElement.className = 'appointment-status status-pending';
                document.getElementById('markArrivedBtn').disabled = false;
                document.getElementById('markArrivedBtn').innerHTML = '<i class="fas fa-user-check me-1"></i> Mark as Arrived';
            }

            document.getElementById('markArrivedBtn').onclick = function() {
                markPatientArrived(event.id, props.patientName, props.doctorName);
            };

            const modal = new bootstrap.Modal(document.getElementById('appointmentModal'));
            modal.show();
        }

        function showAppointmentDetailsManual(appointmentId) {
            const event = allEvents.find(e => e.id === appointmentId);
            if (event) {
                showAppointmentDetails({
                    id: event.id,
                    extendedProps: event.extendedProps,
                    start: event.start
                });
            }
        }

        function markPatientArrived(appointmentId, patientName, doctorName) {
            if (confirm(`Mark ${patientName} as arrived for appointment with Dr. ${doctorName}?`)) {
                $.ajax({
                    url: 'updateArrivalStatus.jsp',
                    type: 'POST',
                    data: {
                        appointment_id: appointmentId,
                        patient_arrived: true
                    },
                    success: function(response) {
                        if (response.success) {
                            showSuccess(`Patient ${patientName} marked as arrived. Doctor can now add prescription.`);
                            
                            // Close modal and refresh data
                            bootstrap.Modal.getInstance(document.getElementById('appointmentModal')).hide();
                            setTimeout(() => {
                                location.reload();
                            }, 1500);
                        } else {
                            alert('Error updating arrival status: ' + response.message);
                        }
                    },
                    error: function() {
                        alert('Error updating arrival status. Please try again.');
                    }
                });
            }
        }

        function calculateStats(doctorId = 0) {
            const today = new Date().toISOString().split('T')[0];

            let filteredEvents = allEvents;
            if (doctorId !== 0) {
                filteredEvents = allEvents.filter(event => 
                    event.extendedProps && event.extendedProps.doctorId == doctorId
                );
            }

            let todayCount = 0, arrivedCount = 0, pendingArrivals = 0;
            const activeDoctors = new Set();

            filteredEvents.forEach(event => {
                const eventDate = new Date(event.start).toISOString().split('T')[0];
                if (eventDate === today) {
                    todayCount++;
                    if (event.extendedProps.patientArrived) {
                        arrivedCount++;
                    } else {
                        pendingArrivals++;
                    }
                    activeDoctors.add(event.extendedProps.doctorName);
                }
            });

            document.getElementById('todayAppointments').textContent = todayCount;
            document.getElementById('arrivedPatients').textContent = arrivedCount;
            document.getElementById('pendingArrivals').textContent = pendingArrivals;
            document.getElementById('activeDoctors').textContent = activeDoctors.size;
        }

        function showSuccess(message) {
            document.getElementById('successMessage').textContent = message;
            document.getElementById('successAlert').style.display = 'block';
            
            setTimeout(() => {
                document.getElementById('successAlert').style.display = 'none';
            }, 5000);
        }

        function refreshData() {
            showSuccess('Refreshing data...');
            setTimeout(() => {
                location.reload();
            }, 500);
        }

        function toggleSidebar() {
            const sidebar = document.getElementById('sidebar');
            sidebar.classList.toggle('show');
        }

        // Auto-refresh every 2 minutes
        setInterval(refreshData, 120000);
    </script>
</body>
</html>