<%@ page language="java" contentType="text/html; charset=UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ page import="javax.servlet.http.HttpSession" %>
<%@ page import="org.json.JSONArray" %>
<%@ page import="org.json.JSONObject" %>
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
String eventsJson = "[]";
String hospitalName = "";
String errorMessage = null;
int primaryHospitalId = 0;

// Get selected hospital from request parameter
String selectedHospitalParam = request.getParameter("hospital");
int selectedHospitalId = -1; // -1 means all hospitals

if (selectedHospitalParam != null && !selectedHospitalParam.isEmpty()) {
    try {
        selectedHospitalId = Integer.parseInt(selectedHospitalParam);
    } catch (NumberFormatException e) {
        selectedHospitalId = -1;
    }
}

// Store hospitals for dropdown
List<Map<String, String>> hospitalList = new ArrayList<>();

try {
    userId = (int) session.getAttribute("user_id");
} catch (Exception e) {
    response.sendRedirect("login.jsp");
    return;
}

Connection con = null;
PreparedStatement psDoctor = null;
PreparedStatement psAppointments = null;
PreparedStatement psStats = null;
PreparedStatement psHospitals = null;
ResultSet rsDoctor = null;
ResultSet rsAppointments = null;
ResultSet rsStats = null;
ResultSet rsHospitals = null;

try {
    Class.forName("com.mysql.cj.jdbc.Driver");
    con = DriverManager.getConnection(
        "jdbc:mysql://findmyflat-db-poc.mysql.database.azure.com:3306/mediconnect" +
        "?useSSL=true&requireSSL=true&verifyServerCertificate=false&allowPublicKeyRetrieval=true",
        "fmfadmin",
        "@Azure#2025Db!"
    );

    // ✅ Fetch doctor info with hospital details
    psDoctor = con.prepareStatement(
        "SELECT d.id, d.name, d.specialization, h.id AS hospital_id, h.name AS hospital_name " +
        "FROM doctors d " +
        "JOIN hospitals h ON d.hospital_id = h.id " +
        "WHERE d.user_id = ?"
    );
    psDoctor.setInt(1, userId);
    rsDoctor = psDoctor.executeQuery();

    if (rsDoctor.next()) {
        doctorId = rsDoctor.getInt("id");
        doctorName = rsDoctor.getString("name");
        doctorSpecialty = rsDoctor.getString("specialization");
        primaryHospitalId = rsDoctor.getInt("hospital_id");
        hospitalName = rsDoctor.getString("hospital_name");
    }
    
    // ✅ Fetch all hospitals this doctor is mapped to
    psHospitals = con.prepareStatement(
        "SELECT h.id, h.name, h.location, " +
        "CASE WHEN dhm.is_primary = 1 THEN 'Primary' ELSE 'Secondary' END as hospital_type " +
        "FROM doctor_hospital_mapping dhm " +
        "JOIN hospitals h ON dhm.hospital_id = h.id " +
        "WHERE dhm.doctor_id = ? AND dhm.status = 'active' " +
        "ORDER BY dhm.is_primary DESC, h.name ASC"
    );
    psHospitals.setInt(1, doctorId);
    rsHospitals = psHospitals.executeQuery();
    
    while (rsHospitals.next()) {
        Map<String, String> hospital = new HashMap<>();
        hospital.put("id", String.valueOf(rsHospitals.getInt("id")));
        hospital.put("name", rsHospitals.getString("name"));
        hospital.put("location", rsHospitals.getString("location") != null ? rsHospitals.getString("location") : "");
        hospital.put("type", rsHospitals.getString("hospital_type"));
        hospitalList.add(hospital);
    }

    // ✅ If no hospital selected, default to primary
    if (selectedHospitalId == -1 && !hospitalList.isEmpty()) {
        // Find primary hospital
        for (Map<String, String> hospital : hospitalList) {
            if ("Primary".equals(hospital.get("type"))) {
                selectedHospitalId = Integer.parseInt(hospital.get("id"));
                break;
            }
        }
        // If no primary found, use first hospital
        if (selectedHospitalId == -1) {
            selectedHospitalId = Integer.parseInt(hospitalList.get(0).get("id"));
        }
    }
    
    // ✅ Fetch appointments for this doctor (filtered by selected hospital)
    String appointmentQuery = 
        "SELECT a.id, a.appointment_date, a.status, a.patient_arrived, a.hospital_id, " +
        "p.name AS patient_name, p.contact AS patient_email, p.id AS patient_id, " +
        "h.name AS hospital_name, h.location AS hospital_address, " +
        "pr.prescription AS prescription_text, pr.age, pr.weight, pr.height, " +
        "pr.blood_pressure, pr.sugar_level, pr.bmi " +
        "FROM appointments a " +
        "JOIN patients p ON a.patient_id = p.id " +
        "JOIN hospitals h ON a.hospital_id = h.id " +
        "LEFT JOIN prescriptions pr ON a.id = pr.appointment_id " +
        "WHERE a.doctor_id = ? ";
    
    // Add hospital filter
    if (selectedHospitalId != -1) {
        appointmentQuery += " AND a.hospital_id = ? ";
    }
    
    appointmentQuery += " AND a.appointment_date >= CURDATE() - INTERVAL 30 DAY " +
                        "ORDER BY a.appointment_date ASC";
    
    psAppointments = con.prepareStatement(appointmentQuery);
    psAppointments.setInt(1, doctorId);
    if (selectedHospitalId != -1) {
        psAppointments.setInt(2, selectedHospitalId);
    }
    
    rsAppointments = psAppointments.executeQuery();

    JSONArray eventsArray = new JSONArray();

    while (rsAppointments.next()) {
        JSONObject event = new JSONObject();

        int appointmentId = rsAppointments.getInt("id");
        String patientName = rsAppointments.getString("patient_name");
        String status = rsAppointments.getString("status");
        String appointmentDate = rsAppointments.getDate("appointment_date").toString();
        String prescription = rsAppointments.getString("prescription_text");

        // 🏷️ Event title
        String title = patientName + " (" + status + ")";

        // 🎨 Color logic
        String color;
        switch (status.toLowerCase()) {
            case "confirmed":
                color = "#10B981"; // green
                break;
            case "cancelled":
                color = "#EF4444"; // red
                break;
            case "completed":
                color = "#6B7280"; // gray
                break;
            default:
                color = "#F59E0B"; // yellow = pending
        }

        // 📋 Extended event data (with vitals if available)
        JSONObject extendedProps = new JSONObject()
            .put("appointmentId", appointmentId)
            .put("patientId", rsAppointments.getInt("patient_id"))
            .put("patientName", patientName)
            .put("patientEmail", rsAppointments.getString("patient_email"))
            .put("status", status)
            .put("hospitalName", rsAppointments.getString("hospital_name"))
            .put("hospitalAddress", rsAppointments.getString("hospital_address"))
            .put("hospitalId", rsAppointments.getInt("hospital_id"))
            .put("prescription", prescription)
            .put("patientArrived", rsAppointments.getInt("patient_arrived"));

        // 🧠 Add vitals if they exist
        if (rsAppointments.getObject("age") != null) {
            double bmi = rsAppointments.getDouble("bmi");
            String bmiCategory = (bmi < 18.5) ? "Underweight" :
                                 (bmi < 25) ? "Normal" :
                                 (bmi < 30) ? "Overweight" : "Obese";

            extendedProps
                .put("vitalAge", rsAppointments.getInt("age"))
                .put("weight", rsAppointments.getDouble("weight"))
                .put("height", rsAppointments.getDouble("height"))
                .put("bloodPressure", rsAppointments.getString("blood_pressure"))
                .put("bloodSugar", rsAppointments.getString("sugar_level"))
                .put("bmi", bmi)
                .put("bmiCategory", bmiCategory);
        }

        // 🗓️ Final event object
        event.put("id", appointmentId);
        event.put("title", title);
        event.put("start", appointmentDate);
        event.put("backgroundColor", color);
        event.put("borderColor", color);
        event.put("textColor", "#FFFFFF");
        event.put("extendedProps", extendedProps);

        eventsArray.put(event);
    }

    eventsJson = eventsArray.toString();

} catch (Exception e) {
    e.printStackTrace();
    errorMessage = "Error loading doctor dashboard data: " + e.getMessage();
} finally {
    // Close resources
    if (rsAppointments != null) try { rsAppointments.close(); } catch (SQLException e) {}
    if (psAppointments != null) try { psAppointments.close(); } catch (SQLException e) {}
    if (rsDoctor != null) try { rsDoctor.close(); } catch (SQLException e) {}
    if (psDoctor != null) try { psDoctor.close(); } catch (SQLException e) {}
    if (rsHospitals != null) try { rsHospitals.close(); } catch (SQLException e) {}
    if (psHospitals != null) try { psHospitals.close(); } catch (SQLException e) {}
    if (con != null) try { con.close(); } catch (SQLException e) {}
}
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Doctor Dashboard | CareSuite</title>
    
    <!-- Bootstrap CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/css/bootstrap.min.css" rel="stylesheet">
    <!-- Font Awesome -->
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <!-- FullCalendar CSS -->
    <link href='https://cdn.jsdelivr.net/npm/fullcalendar@6.1.8/main.min.css' rel='stylesheet' />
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

    /* Elevation (green-tinted, medical UI) */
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

        /* Hospital Filter Dropdown */
        .hospital-filter {
            min-width: 300px;
        }
        
        .hospital-filter .form-select {
            border-radius: 12px;
            border: 2px solid var(--primary-light);
            padding: 0.75rem 2.5rem 0.75rem 1.5rem;
            font-weight: 500;
            background-color: white;
            cursor: pointer;
            transition: var(--transition);
        }
        
        .hospital-filter .form-select:hover {
            border-color: var(--primary-color);
            box-shadow: var(--shadow);
        }
        
        .hospital-filter .form-select option {
            padding: 0.5rem;
        }
        
        .filter-badge {
            background: var(--primary-light);
            color: var(--primary-dark);
            padding: 0.25rem 0.75rem;
            border-radius: 20px;
            font-size: 0.85rem;
            font-weight: 600;
            margin-left: 0.5rem;
        }

        /* Stats Grid */
        .stats-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(220px, 1fr));
            gap: 1.5rem;
            margin-bottom: 2.5rem;
        }

        .stat-card {
            background: white;
            border-radius: var(--card-radius);
            padding: 1.75rem;
            box-shadow: var(--shadow);
            border-top: 6px solid;
            transition: var(--transition);
            height: 100%;
            position: relative;
            overflow: hidden;
        }

        .stat-card::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            height: 4px;
            background: linear-gradient(90deg, var(--primary-color), transparent);
        }

        .stat-card:hover {
            transform: translateY(-8px);
            box-shadow: var(--shadow-lg);
        }

        .stat-card.today { border-top-color: var(--primary-color); }
        .stat-card.pending { border-top-color: var(--warning-color); }
        .stat-card.confirmed { border-top-color: var(--info-color); }
        .stat-card.total { border-top-color: var(--dark-gray); }

        .stat-icon {
            width: 56px;
            height: 56px;
            border-radius: 14px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1.5rem;
            margin-bottom: 1.25rem;
            transition: var(--transition);
        }

        .stat-card:hover .stat-icon {
            transform: scale(1.1);
        }

        .stat-card.today .stat-icon { background: var(--primary-light); color: var(--primary-color); }
        .stat-card.pending .stat-icon { background: #FEF3C7; color: var(--warning-color); }
        .stat-card.confirmed .stat-icon { background: #DBEAFE; color: var(--info-color); }
        .stat-card.total .stat-icon { background: #F3F4F6; color: var(--dark-gray); }

        .stat-number {
            font-size: 2.25rem;
            font-weight: 800;
            margin-bottom: 0.5rem;
            color: var(--text-dark);
            font-family: 'Segoe UI', system-ui, -apple-system;
        }

        .stat-label {
            font-size: 0.875rem;
            color: var(--dark-gray);
            text-transform: uppercase;
            letter-spacing: 1px;
            font-weight: 600;
        }

        /* Calendar Container */
        .calendar-container {
            background: white;
            border-radius: var(--card-radius);
            box-shadow: var(--shadow-lg);
            padding: 2rem;
            margin-bottom: 2rem;
            border: 1px solid var(--medium-gray);
        }

        .calendar-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 2rem;
            flex-wrap: wrap;
            gap: 1.5rem;
        }

        .calendar-header h3 {
            color: var(--primary-dark);
            font-weight: 700;
            margin: 0;
            display: flex;
            align-items: center;
            gap: 12px;
            font-size: 1.5rem;
        }

        /* FullCalendar Customization */
        .fc {
            font-family: 'Inter', sans-serif;
            --fc-border-color: var(--medium-gray);
            --fc-button-bg-color: var(--primary-color);
            --fc-button-border-color: var(--primary-color);
            --fc-button-hover-bg-color: var(--primary-dark);
            --fc-button-hover-border-color: var(--primary-dark);
            --fc-button-active-bg-color: var(--primary-dark);
            --fc-button-active-border-color: var(--primary-dark);
        }

        .fc-toolbar-title {
            font-weight: 700;
            color: var(--text-dark);
            font-size: 1.5rem;
        }

        .fc-daygrid-day-number {
            color: var(--text-dark);
            font-weight: 600;
            font-size: 0.9rem;
        }

        .fc-event {
            border: none !important;
            border-radius: 10px !important;
            padding: 6px 8px !important;
            font-size: 0.85rem;
            font-weight: 600;
            cursor: pointer;
            transition: var(--transition) !important;
            box-shadow: 0 2px 4px rgba(0, 0, 0, 0.1);
        }

        .fc-event:hover {
            transform: translateY(-2px);
            box-shadow: 0 4px 8px rgba(0, 0, 0, 0.15);
        }

        /* Modal Styles */
        .modal-content {
            border-radius: var(--card-radius);
            border: none;
            box-shadow: var(--shadow-lg);
            overflow: hidden;
        }

        .modal-header {
            background: linear-gradient(135deg, var(--primary-color), var(--primary-dark));
            color: white;
            border-radius: var(--card-radius) var(--card-radius) 0 0;
            padding: 1.5rem 2rem;
            border-bottom: none;
        }

        .modal-header .btn-close {
            filter: invert(1);
            opacity: 0.8;
            transition: var(--transition);
        }

        .modal-header .btn-close:hover {
            opacity: 1;
            transform: rotate(90deg);
        }

        .modal-title {
            font-weight: 700;
            display: flex;
            align-items: center;
            gap: 12px;
            font-size: 1.25rem;
        }

        .modal-body {
            padding: 2rem;
        }

        .modal-footer {
            padding: 1.5rem 2rem;
            border-top: 1px solid var(--medium-gray);
            background: var(--light-gray);
            border-radius: 0 0 var(--card-radius) var(--card-radius);
        }

        /* Appointment Status Badges */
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

        .status-pending:hover { transform: scale(1.05); }
        .status-confirmed:hover { transform: scale(1.05); }
        .status-completed:hover { transform: scale(1.05); }
        .status-cancelled:hover { transform: scale(1.05); }

        /* Button Styles */
        .btn {
            padding: 0.75rem 1.5rem;
            border-radius: 12px;
            font-weight: 600;
            border: none;
            transition: var(--transition);
            display: inline-flex;
            align-items: center;
            gap: 10px;
            font-size: 0.95rem;
        }

        .btn:hover {
            transform: translateY(-2px);
            box-shadow: 0 8px 15px rgba(0, 0, 0, 0.1);
        }

        .btn-primary {
            background: linear-gradient(135deg, var(--primary-color), var(--primary-dark));
            color: white;
            border: none;
        }

        .btn-primary:hover {
            background: linear-gradient(135deg, var(--primary-dark), #047857);
            color: white;
        }

        .btn-success {
            background: linear-gradient(135deg, #22C55E, #16A34A);
            color: white;
        }

        .btn-success:hover {
            background: linear-gradient(135deg, #16A34A, #15803D);
        }

        .btn-info {
            background: linear-gradient(135deg, #0EA5E9, #0284C7);
            color: white;
        }

        .btn-info:hover {
            background: linear-gradient(135deg, #0284C7, #0369A1);
        }

        .btn-outline-secondary {
            border: 2px solid var(--medium-gray);
            color: var(--dark-gray);
            background: transparent;
        }

        .btn-outline-secondary:hover {
            background: var(--medium-gray);
            color: var(--text-dark);
            border-color: var(--medium-gray);
        }

        /* Patient Info Grid */
        .patient-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(220px, 1fr));
            gap: 1.25rem;
            margin-bottom: 2rem;
        }

        .info-card {
            background: var(--light-gray);
            border-radius: 12px;
            padding: 1.25rem;
            border-left: 4px solid var(--primary-color);
            transition: var(--transition);
            border: 1px solid var(--medium-gray);
        }

        .info-card:hover {
            transform: translateY(-3px);
            box-shadow: var(--shadow);
            border-color: var(--primary-color);
        }

        .info-card label {
            font-size: 0.875rem;
            color: var(--dark-gray);
            font-weight: 600;
            margin-bottom: 0.5rem;
            display: block;
        }

        .info-card p {
            font-weight: 600;
            color: var(--text-dark);
            margin: 0;
            font-size: 1.1rem;
        }

        /* Reports Section */
        .reports-section {
            margin: 2rem 0;
        }

        .reports-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(180px, 1fr));
            gap: 1.25rem;
            margin-top: 1rem;
        }

        .report-card {
            border: 2px solid var(--medium-gray);
            border-radius: 12px;
            overflow: hidden;
            transition: var(--transition);
            cursor: pointer;
            position: relative;
            width:230px;
        }

        .report-card:hover {
            border-color: var(--primary-color);
            transform: translateY(-5px);
            box-shadow: var(--shadow-lg);
        }

        .report-preview {
            width: 100%;
            height: 120px;
            object-fit: cover;
            background: linear-gradient(135deg, #f0fdf4, #dcfce7);
            transition: var(--transition);
        }

        .report-card:hover .report-preview {
            transform: scale(1.05);
        }

        .report-overlay {
            position: absolute;
            bottom: 0;
            left: 0;
            right: 0;
            background: rgba(16, 185, 129, 0.9);
            color: white;
            padding: 0.5rem;
            text-align: center;
            font-size: 0.75rem;
            font-weight: 600;
            transform: translateY(100%);
            transition: var(--transition);
        }

        .report-card:hover .report-overlay {
            transform: translateY(0);
        }

        /* Alert Styles */
        .alert {
            border-radius: var(--card-radius);
            border: none;
            padding: 1.25rem 1.5rem;
            margin-bottom: 2rem;
            display: flex;
            align-items: center;
            gap: 12px;
            box-shadow: var(--shadow);
        }

        .alert-danger {
            background: #FEE2E2;
            color: #991B1B;
            border-left: 4px solid #EF4444;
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
            
            .calendar-header {
                flex-direction: column;
                align-items: stretch;
                gap: 1rem;
            }
            
            .header-actions {
                width: 100%;
                justify-content: flex-end;
            }
            
            .hospital-filter {
                min-width: 100%;
            }
        }

        @media (max-width: 576px) {
            .stats-grid {
                grid-template-columns: 1fr;
            }
            
            .patient-grid {
                grid-template-columns: 1fr;
            }
            
            .reports-grid {
                grid-template-columns: repeat(auto-fill, minmax(140px, 1fr));
            }
            
            .modal-dialog {
                margin: 0.5rem;
            }
            
            .modal-body {
                padding: 1.5rem;
            }
        }

        /* Utility Classes */
        .text-primary {
            color: var(--primary-color) !important;
        }

        .text-success {
            color: var(--primary-dark) !important;
        }

        .mb-3 {
            margin-bottom: 1rem !important;
        }

        .mb-4 {
            margin-bottom: 1.5rem !important;
        }

        .mt-3 {
            margin-top: 1rem !important;
        }

        .mt-4 {
            margin-top: 1.5rem !important;
        }

        .fw-semibold {
            font-weight: 600;
        }

        /* Enhanced Image Preview Modal */
        #imagePreviewModal .modal-dialog {
            max-width: 95vw;
            max-height: 95vh;
            margin: 0.5rem auto;
        }

        #imagePreviewModal .modal-content {
            background: rgba(0, 0, 0, 0.9);
            border: 2px solid var(--primary-color);
        }

        #imagePreviewModal .modal-header {
            background: transparent;
            border-bottom: 1px solid rgba(255, 255, 255, 0.2);
            padding: 1rem 1.5rem;
        }

        #imagePreviewModal .modal-title {
            color: white;
            font-size: 1.1rem;
        }

        #imagePreviewModal .btn-close {
            filter: invert(1);
            background-size: 1.25rem;
            opacity: 0.8;
            transition: var(--transition);
        }

        #imagePreviewModal .btn-close:hover {
            opacity: 1;
            transform: rotate(90deg);
        }

        #imagePreviewModal .modal-body {
            padding: 1rem;
            display: flex;
            align-items: center;
            justify-content: center;
            min-height: 70vh;
            max-height: 80vh;
            overflow: hidden;
        }

        #previewImage {
            max-width: 100%;
            max-height: 100%;
            object-fit: contain;
            border-radius: 8px;
            box-shadow: 0 8px 32px rgba(0, 0, 0, 0.3);
            transition: transform 0.3s ease;
        }

        #previewImage:hover {
            transform: scale(1.01);
        }

        /* No Print Class */
        .no-print {
            display: block;
        }

        @media print {
            .no-print {
                display: none !important;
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

        /* Loading Animation */
        @keyframes pulse {
            0%, 100% { opacity: 1; }
            50% { opacity: 0.5; }
        }

        .loading {
            animation: pulse 2s infinite;
        }
        
        /* Hospital Badge */
        .hospital-badge {
            display: inline-block;
            background: var(--primary-light);
            color: var(--primary-dark);
            padding: 0.25rem 0.75rem;
            border-radius: 20px;
            font-size: 0.85rem;
            font-weight: 600;
            margin-left: 0.5rem;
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
                    <a href="#" class="nav-link active">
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
                    <h1><i class="fas fa-heartbeat me-2 text-primary"></i>Welcome, Dr. <%= doctorName %></h1>
                    <p><i class="fas fa-calendar-day me-1"></i> Manage your appointments and patient schedule</p>
                </div>
                <div class="header-actions">
                    <!-- Hospital Filter Dropdown - Simple SQL-based filter -->
                    <div class="hospital-filter">
                        <select class="form-select" id="hospitalFilter" onchange="filterByHospital(this.value)">
                            <option value="all">All Hospitals</option>
                            <% for (Map<String, String> hospital : hospitalList) { 
                                String selected = (selectedHospitalId == Integer.parseInt(hospital.get("id"))) ? "selected" : "";
                            %>
                                <option value="<%= hospital.get("id") %>" <%= selected %>>
                                    <%= hospital.get("name") %> 
                                    <% if ("Primary".equals(hospital.get("type"))) { %>
                                        ⭐ (Primary)
                                    <% } %>
                                </option>
                            <% } %>
                        </select>
                    </div>
                    <button class="btn btn-outline-secondary" onclick="window.location.reload()">
                        <i class="fas fa-sync-alt"></i> Refresh
                    </button>
                    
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

            <!-- Statistics Grid -->
            <div class="stats-grid">
                <div class="stat-card today">
                    <div class="stat-icon">
                        <i class="fas fa-calendar-day"></i>
                    </div>
                    <div class="stat-number" id="todayAppointments">0</div>
                    <div class="stat-label">Today's Appointments</div>
                </div>
                
                <div class="stat-card pending">
                    <div class="stat-icon">
                        <i class="fas fa-clock"></i>
                    </div>
                    <div class="stat-number" id="pendingAppointments">0</div>
                    <div class="stat-label">Pending Appointments</div>
                </div>
                
                <div class="stat-card confirmed">
                    <div class="stat-icon">
                        <i class="fas fa-check-circle"></i>
                    </div>
                    <div class="stat-number" id="confirmedAppointments">0</div>
                    <div class="stat-label">Confirmed Appointments</div>
                </div>
                
                <div class="stat-card total">
                    <div class="stat-icon">
                        <i class="fas fa-user-injured"></i>
                    </div>
                    <div class="stat-number" id="totalPatients">0</div>
                    <div class="stat-label">Total Patients</div>
                </div>
            </div>

            <!-- Calendar Section -->
            <div class="calendar-container">
                <div class="calendar-header">
                    <h3>
                        <i class="fas fa-calendar-alt text-primary"></i> Appointment Calendar
                        <span class="hospital-badge" id="currentHospitalFilter">
                            <% 
                                String filterText = "All Hospitals";
                                if (selectedHospitalId != -1) {
                                    for (Map<String, String> hospital : hospitalList) {
                                        if (selectedHospitalId == Integer.parseInt(hospital.get("id"))) {
                                            filterText = hospital.get("name");
                                            if ("Primary".equals(hospital.get("type"))) {
                                                filterText += " (Primary)";
                                            }
                                            break;
                                        }
                                    }
                                }
                            %>
                            <%= filterText %>
                        </span>
                    </h3>
                    <div class="calendar-actions">
                        <select class="form-select form-select-lg w-auto d-inline-block" style="border-radius: 12px; border: 2px solid var(--primary-light);" onchange="changeCalendarView(this.value)">
                            <option value="dayGridMonth">Month View</option>
                            <option value="timeGridWeek">Week View</option>
                            <option value="timeGridDay">Day View</option>
                        </select>
                    </div>
                </div>
                <div id='calendar'></div>
            </div>
        </div>
    </div>

    <!-- Appointment Details Modal -->
    <div class="modal fade" id="appointmentModal" tabindex="-1" aria-labelledby="appointmentModalLabel" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered modal-lg">
            <div class="modal-content">
                <form action="CloseAppointmentServlet" method="post" id="closeAppointmentForm">

                    <div class="modal-header">
                        <h5 class="modal-title" id="appointmentModalLabel">
                            <i class="fas fa-calendar-check me-2"></i>Appointment Details & Prescription
                        </h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                    </div>
                    <div class="modal-body">
                        <!-- Hidden Inputs -->
                        <input type="hidden" name="appointment_id" id="modalAppointmentId">
                        <input type="hidden" name="doctor_id" value="<%= doctorId %>">
                        <input type="hidden" name="patient_id" id="modalPatientId">
                        <input type="hidden" name="hospital_id" id="modalHospitalId">
                        <input type="hidden" name="selected_tests" id="selectedTests">
                        

                        <!-- Patient Info Grid -->
                        <div class="patient-grid mb-4">
                            <div class="info-card">
                                <label><i class="fas fa-user me-1 text-primary"></i> Patient Name</label>
                                <p id="modalPatient">-</p>
                            </div>
                            <div class="info-card">
                                <label><i class="fas fa-hospital me-1 text-primary"></i> Hospital</label>
                                <p id="modalHospital">-</p>
                            </div>
                            <div class="info-card">
                                <label><i class="fas fa-calendar-alt me-1 text-primary"></i> Appointment Date & Time</label>
                                <p id="modalDateTime">-</p>
                            </div>
                            <div class="info-card">
                                <label><i class="fas fa-tag me-1 text-primary"></i> Status</label>
                                <p><span class="status-badge" id="modalStatus">-</span></p>
                            </div>
                            <div class="info-card">
                                <label><i class="fas fa-envelope me-1 text-primary"></i> Patient Email</label>
                                <p id="modalEmail">-</p>
                            </div>
                            <div class="info-card">
                                <label><i class="fas fa-user-check me-1 text-primary"></i> Patient Arrived</label>
                                <p id="modalArrived">-</p>
                            </div>
                        </div>

                        <!-- Medical Reports Section -->
                        <div class="reports-section">
                            <h6 class="fw-semibold mb-3">
                                <i class="fas fa-file-medical text-primary me-2"></i>Medical Reports
                            </h6>
                            <div id="medicalReportsContainer" class="reports-grid">
                                <p class="text-muted loading"><i class="fas fa-spinner fa-spin me-2"></i> Loading reports...</p>
                            </div>
                        </div>

                        <!-- Prescription Section -->
                        <div class="prescription-section mt-4">
                            <label class="form-label fw-semibold">
                                <i class="fas fa-prescription text-primary me-2"></i>Prescription
                            </label>
                            <textarea class="form-control" name="prescription" id="modalPrescriptionText" rows="6" 
                                      placeholder="Write prescription here (medication, dosage, instructions, follow-up advice)..." 
                                      required style="border-radius: 12px; border: 2px solid var(--primary-light); padding: 1rem;"></textarea>
                            <div class="form-text text-muted mt-2">
                                <i class="fas fa-info-circle me-1"></i> Include medication details, dosage instructions, and follow-up advice.
                            </div>
                        </div>
                        <div id="labRequestSection">
                            <h6 class="fw-semibold mb-3">
                                <i class="fas fa-vials text-primary me-2"></i>Request Lab Tests
                            </h6>
                            <div id="labTestsContainer">
                                <p class="text-muted loading">
                                    <i class="fas fa-spinner fa-spin me-2"></i> Loading lab tests...
                                </p>
                            </div>
                        </div>
                    </div>
                    <div class="modal-footer">
                        <button type="button" class="btn btn-outline-secondary" data-bs-dismiss="modal">
                            <i class="fas fa-times me-1"></i> Close
                        </button>
                        <button type="button" class="btn btn-info" onclick="viewPrescription()">
                            <i class="fas fa-file-medical-alt me-1"></i> View Prescription
                        </button>
                        <button type="button" class="btn btn-success" id="videoCallBtn">
                            <i class="fas fa-video me-1"></i> Video Consultation
                        </button>
                        <button type="button"
                                class="btn btn-success"
                                id="saveCloseBtn"
                                onclick="prepareCloseAppointment()">
                            <i class="fas fa-check-circle me-1"></i>
                            Save & Close Appointment
                        </button>
                    </div>
                </form>
            </div>
        </div>
    </div>

    <!-- Enhanced Prescription Modal -->
    <div class="modal fade" id="prescriptionModal" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered modal-xl">
            <div class="modal-content" id="prescriptionTemplate">
                <!-- Modal content remains the same -->
                <div class="modal-header border-bottom-0 no-print">
                    <h5 class="modal-title">
                        <i class="fas fa-file-medical-alt me-2"></i>Patient Medical Record
                    </h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                </div>
                <div class="modal-body p-0">
                    <!-- Header Section -->
                    <div class="prescription-header" style="background: linear-gradient(135deg, var(--primary-color), var(--primary-dark)); color: white; padding: 25px 30px; border-radius: 8px 8px 0 0;">
                        <div class="row align-items-center">
                            <div class="col-md-2 text-center">
                                <div class="hospital-logo" style="background: white; width: 80px; height: 80px; border-radius: 50%; display: flex; align-items: center; justify-content: center; margin: 0 auto; box-shadow: 0 4px 12px rgba(0,0,0,0.2);">
                                    <i class="fas fa-hospital" style="font-size: 2rem; color: var(--primary-color);"></i>
                                </div>
                            </div>
                            <div class="col-md-8 text-center">
                                <h2 class="mb-1" style="font-weight: 800; font-size: 1.8rem;" id="hospitalName">MEDICAL CENTER HOSPITAL</h2>
                                <p class="mb-0" style="font-size: 0.9rem; opacity: 0.9;" id="hospitalContact">123 Healthcare Avenue, Medical District | Phone: (555) 123-4567</p>
                                <p class="mb-0" style="font-size: 0.9rem; opacity: 0.9;">Email: info@medicalcenter.com | www.medicalcenter.com</p>
                            </div>
                            <div class="col-md-2 text-center">
                                <div class="rx-symbol" style="background: rgba(255,255,255,0.25); padding: 10px; border-radius: 12px; backdrop-filter: blur(5px);">
                                    <span style="font-size: 2rem; font-weight: bold; color: white;">Rx</span>
                                </div>
                            </div>
                        </div>
                    </div>

                    <!-- Patient & Doctor Information -->
                    <div class="prescription-body p-4" style="border: 2px solid var(--primary-color); border-top: none; border-radius: 0 0 12px 12px;">
                        <div class="row mb-4">
                            <div class="col-md-6">
                                <div class="info-section" style="background: var(--primary-light); padding: 20px; border-radius: 10px; border-left: 4px solid var(--primary-color);">
                                    <h5 style="color: var(--primary-dark); font-weight: 700; margin-bottom: 15px;">
                                        <i class="fas fa-user-injured me-2"></i>PATIENT INFORMATION
                                    </h5>
                                    <table class="table table-borderless table-sm mb-0">
                                        <tr>
                                            <td style="width: 40%; font-weight: 700; color: var(--primary-dark);">Name:</td>
                                            <td id="presPatientName" style="font-weight: 600; color: var(--text-dark);">-</td>
                                        </tr>
                                        <tr>
                                            <td style="font-weight: 700; color: var(--primary-dark);">Age:</td>
                                            <td id="presPatientAge">-</td>
                                        </tr>
                                        <tr>
                                            <td style="font-weight: 700; color: var(--primary-dark);">Gender:</td>
                                            <td id="presPatientGender">-</td>
                                        </tr>
                                        <tr>
                                            <td style="font-weight: 700; color: var(--primary-dark);">Contact:</td>
                                            <td id="presPatientContact">-</td>
                                        </tr>
                                    </table>
                                </div>
                            </div>
                            <div class="col-md-6">
                                <div class="info-section" style="background: #f0f9ff; padding: 20px; border-radius: 10px; border-left: 4px solid var(--info-color);">
                                    <h5 style="color: var(--info-color); font-weight: 700; margin-bottom: 15px;">
                                        <i class="fas fa-user-md me-2"></i>PRESCRIBING DOCTOR
                                    </h5>
                                    <table class="table table-borderless table-sm mb-0">
                                        <tr>
                                            <td style="width: 40%; font-weight: 700; color: var(--info-color);">Name:</td>
                                            <td id="presDoctorName" style="font-weight: 600; color: var(--text-dark);"><%= doctorName %></td>
                                        </tr>
                                        <tr>
                                            <td style="font-weight: 700; color: var(--info-color);">Specialty:</td>
                                            <td id="presDoctorSpecialty"><%= doctorSpecialty %></td>
                                        </tr>
                                        <tr>
                                            <td style="font-weight: 700; color: var(--info-color);">License No:</td>
                                            <td id="presDoctorLicense">MD-<%= doctorId %></td>
                                        </tr>
                                    </table>
                                </div>
                            </div>
                        </div>

                        <!-- Vital Signs Section -->
                        <div class="row mb-4">
                            <div class="col-12">
                                <div class="vitals-section" style="background: #fff8e1; padding: 20px; border-radius: 12px; border: 2px solid var(--warning-color);">
                                    <h5 style="color: var(--warning-color); font-weight: 700; margin-bottom: 15px;">
                                        <i class="fas fa-heartbeat me-2"></i>VITAL SIGNS & MEASUREMENTS
                                    </h5>
                                    <div class="row">
                                        <div class="col-md-3 mb-3">
                                            <div class="vital-item text-center p-3" style="background: white; border-radius: 10px; border-left: 4px solid #4caf50; box-shadow: 0 4px 6px rgba(0,0,0,0.05);">
                                                <div class="vital-icon mb-2">
                                                    <i class="fas fa-user fa-2x text-success"></i>
                                                </div>
                                                <h6 class="mb-1">Age</h6>
                                                <div class="vital-value" id="vitalAge" style="font-size: 1.2rem; font-weight: 700;">-</div>
                                                <small class="text-muted">Years</small>
                                            </div>
                                        </div>
                                        <div class="col-md-3 mb-3">
                                            <div class="vital-item text-center p-3" style="background: white; border-radius: 10px; border-left: 4px solid #2196f3; box-shadow: 0 4px 6px rgba(0,0,0,0.05);">
                                                <div class="vital-icon mb-2">
                                                    <i class="fas fa-weight fa-2x text-primary"></i>
                                                </div>
                                                <h6 class="mb-1">Weight</h6>
                                                <div class="vital-value" id="vitalWeight" style="font-size: 1.2rem; font-weight: 700;">-</div>
                                                <small class="text-muted">kg</small>
                                            </div>
                                        </div>
                                        <div class="col-md-3 mb-3">
                                            <div class="vital-item text-center p-3" style="background: white; border-radius: 10px; border-left: 4px solid #9c27b0; box-shadow: 0 4px 6px rgba(0,0,0,0.05);">
                                                <div class="vital-icon mb-2">
                                                    <i class="fas fa-ruler-vertical fa-2x text-purple"></i>
                                                </div>
                                                <h6 class="mb-1">Height</h6>
                                                <div class="vital-value" id="vitalHeight" style="font-size: 1.2rem; font-weight: 700;">-</div>
                                                <small class="text-muted">cm</small>
                                            </div>
                                        </div>
                                        <div class="col-md-3 mb-3">
                                            <div class="vital-item text-center p-3" style="background: white; border-radius: 10px; border-left: 4px solid #ff9800; box-shadow: 0 4px 6px rgba(0,0,0,0.05);">
                                                <div class="vital-icon mb-2">
                                                    <i class="fas fa-calculator fa-2x text-warning"></i>
                                                </div>
                                                <h6 class="mb-1">BMI</h6>
                                                <div class="vital-value" id="vitalBMI" style="font-size: 1.2rem; font-weight: 700;">-</div>
                                                <small class="text-muted" id="vitalBMICategory">-</small>
                                            </div>
                                        </div>
                                    </div>
                                    
                                    <!-- Medical Vitals -->
                                    <div class="row mt-3">
                                        <div class="col-md-6 mb-3">
                                            <div class="vital-item text-center p-3" style="background: #ffebee; border-radius: 8px; box-shadow: 0 4px 6px rgba(0,0,0,0.05);">
                                                <h6 class="mb-1">Blood Pressure</h6>
                                                <div class="vital-value" id="vitalBP" style="font-size: 1.2rem; font-weight: 700; color: #d32f2f;">-</div>
                                                <small class="text-muted">mmHg</small>
                                            </div>
                                        </div>
                                        <div class="col-md-6 mb-3">
                                            <div class="vital-item text-center p-3" style="background: #e0f2f1; border-radius: 8px; box-shadow: 0 4px 6px rgba(0,0,0,0.05);">
                                                <h6 class="mb-1">Blood Sugar</h6>
                                                <div class="vital-value" id="vitalSugar" style="font-size: 1.2rem; font-weight: 700; color: #00796b;">-</div>
                                                <small class="text-muted">mg/dL</small>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </div>

                        <!-- Prescription Date & Details -->
                        <div class="row mb-4">
                            <div class="col-12">
                                <div class="prescription-meta" style="background: var(--primary-light); padding: 15px; border-radius: 10px; text-align: center; border: 2px dashed var(--primary-color);">
                                    <div class="row">
                                        <div class="col-md-3">
                                            <strong style="color: var(--primary-dark);">Date Issued:</strong>
                                            <br><span id="presDate" style="font-weight: 700;">-</span>
                                        </div>
                                        <div class="col-md-3">
                                            <strong style="color: var(--primary-dark);">Prescription ID:</strong>
                                            <br><span id="prescriptionId" style="font-weight: 700;">RX-<%= System.currentTimeMillis() %></span>
                                        </div>
                                        <div class="col-md-3">
                                            <strong style="color: var(--primary-dark);">Valid Until:</strong>
                                            <br><span id="validUntil" style="font-weight: 700;">-</span>
                                        </div>
                                        <div class="col-md-3">
                                            <strong style="color: var(--primary-dark);">Appointment ID:</strong>
                                            <br><span id="appointmentId" style="font-weight: 700;">-</span>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </div>

                        <!-- Prescription Content -->
                        <div class="prescription-content mb-4">
                            <div class="section-header" style="background: linear-gradient(135deg, var(--primary-color), var(--primary-dark)); color: white; padding: 15px 20px; border-radius: 10px 10px 0 0;">
                                <h5 class="mb-0">
                                    <i class="fas fa-prescription me-2"></i>MEDICAL PRESCRIPTION
                                </h5>
                            </div>
                            <div class="prescription-text" style="border: 2px solid var(--primary-color); border-top: none; padding: 25px; min-height: 200px; background: #fafafa; border-radius: 0 0 10px 10px;">
                                <pre id="prescriptionText" style="white-space: pre-wrap; font-family: 'Courier New', monospace; font-size: 1rem; line-height: 1.8; margin: 0; font-weight: 500;"></pre>
                            </div>
                        </div>

                        <!-- Instructions & Signature -->
                        <div class="row">
                            <div class="col-md-8">
                                <div class="instructions" style="background: #e8f5e8; padding: 20px; border-radius: 10px; border-left: 4px solid var(--secondary-color);">
                                    <h6 style="color: var(--secondary-color); font-weight: 700; margin-bottom: 15px;">
                                        <i class="fas fa-exclamation-circle me-2"></i>IMPORTANT INSTRUCTIONS
                                    </h6>
                                    <ul class="mb-0" style="padding-left: 20px; font-size: 0.95rem;">
                                        <li>Take medication as directed by your physician</li>
                                        <li>Do not share prescription with others</li>
                                        <li>Store in a cool, dry place away from children</li>
                                        <li>Contact your doctor if side effects occur</li>
                                        <li>Follow up as scheduled with your healthcare provider</li>
                                    </ul>
                                </div>
                            </div>
                            <div class="col-md-4">
                                <div class="signature-area text-center" style="padding: 20px; border: 2px dashed var(--primary-color); border-radius: 10px; background: white;">
                                    <div style="margin-bottom: 15px;">
                                        <svg id="doctorSignatureSVG" width="200" height="60" style="margin-bottom: 5px;">
                                            <text id="doctorSignatureText" x="0" y="40" font-family="'Brush Script MT', cursive" font-size="32" fill="var(--primary-color)"><%= doctorName %></text>
                                        </svg>
                                    </div>
                                    <hr style="margin: 10px 0; border-color: var(--primary-light);">
                                    <p class="mb-0" style="font-size: 0.9rem; font-weight: 700; color: var(--text-dark);">
                                        <%= doctorName %>
                                    </p>
                                    <p class="mb-0" style="font-size: 0.8rem; color: var(--dark-gray);">
                                        Licensed Physician
                                    </p>
                                    <p class="mb-0 mt-1" style="font-size: 0.75rem; color: var(--dark-gray);">
                                        <i class="fas fa-graduation-cap me-1"></i><%= doctorSpecialty %>
                                    </p>
                                </div>
                            </div>
                        </div>
                    </div>

                    <!-- Footer -->
                    <div class="prescription-footer text-center py-3" style="background: var(--light-gray); border-top: 2px solid var(--primary-color); border-radius: 0 0 12px 12px;">
                        <p class="mb-0" style="font-size: 0.85rem; color: var(--dark-gray);">
                            <i class="fas fa-shield-alt me-1"></i>
                            This is an electronically generated medical record. No physical signature required.
                            <br>
                            <strong style="color: var(--primary-dark);">For medical emergencies, call 911 immediately.</strong>
                        </p>
                    </div>
                </div>
                <div class="modal-footer border-top-0 no-print">
                    <button type="button" class="btn btn-outline-secondary" data-bs-dismiss="modal">
                        <i class="fas fa-times me-1"></i> Close
                    </button>
                    <button type="button" class="btn btn-success" onclick="printPrescription()">
                        <i class="fas fa-print me-1"></i> Print Record
                    </button>
                    <button type="button" class="btn btn-primary" onclick="downloadPrescription()">
                        <i class="fas fa-download me-1"></i> Download PDF
                    </button>
                </div>
            </div>
        </div>
    </div>
    
    <!-- Enhanced Image Preview Modal -->
    <div class="modal fade" id="imagePreviewModal" tabindex="-1" aria-labelledby="imagePreviewLabel" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered modal-xl">
            <div class="modal-content">
                <div class="modal-header">
                    <h5 class="modal-title text-white" id="imagePreviewLabel">
                        <i class="fas fa-file-image me-2"></i>Medical Report Preview
                    </h5>
                    <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>
                <div class="modal-body text-center p-0">
                    <img id="previewImage" style="display:none; max-height:70vh;">
                    <iframe id="previewPdf" style="display:none; width:100%; height:70vh; border:none;"></iframe>
                </div>
                
                <div class="modal-footer">
                    <button type="button" class="btn btn-outline-light" data-bs-dismiss="modal">
                        <i class="fas fa-times me-1"></i> Close
                    </button>
                    <button type="button" class="btn btn-primary" onclick="downloadImage()">
                        <i class="fas fa-download me-1"></i> Download
                    </button>
                </div>
            </div>
        </div>
    </div>

    <!-- Quick Appointment Modal -->
    <div class="modal fade" id="quickAppointmentModal" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered">
            <div class="modal-content">
                <div class="modal-header">
                    <h5 class="modal-title">
                        <i class="fas fa-plus-circle me-2"></i>Schedule New Appointment
                    </h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                </div>
                <div class="modal-body">
                    <p class="text-center py-4">
                        This feature will be available in the next update.
                    </p>
                </div>
            </div>
        </div>
    </div>

    <!-- Scripts -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/js/bootstrap.bundle.min.js"></script>
    <script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
    <script src='https://cdn.jsdelivr.net/npm/fullcalendar@6.1.8/index.global.min.js'></script>
    <script src="https://cdnjs.cloudflare.com/ajax/libs/html2canvas/1.4.1/html2canvas.min.js"></script>
    <script src="https://cdnjs.cloudflare.com/ajax/libs/jspdf/2.5.1/jspdf.umd.min.js"></script>

    <script>
        document.addEventListener('DOMContentLoaded', function() {
            // Initialize calendar
            var calendarEl = document.getElementById('calendar');
            var calendar = new FullCalendar.Calendar(calendarEl, {
                initialView: 'dayGridMonth',
                height: 'auto',
                headerToolbar: { 
                    left: 'prev,next today', 
                    center: 'title', 
                    right: 'dayGridMonth,timeGridWeek,timeGridDay' 
                },
                events: <%= eventsJson %>,
                eventClick: function(info) {
                    showAppointmentDetails(info.event);
                },
                eventDidMount: function(info) {
                    info.el.setAttribute('title', info.event.title + " - " + info.event.extendedProps.status);
                    // Add subtle animation to events
                    info.el.style.animation = 'fadeIn 0.5s ease-out';
                },
                themeSystem: 'standard'
            });
            calendar.render();
            
            // Calculate statistics
            calculateAppointmentStats();
            
            // Auto-refresh every 5 minutes
            setTimeout(function() {
                window.location.reload();
            }, 300000);
        });

        function calculateAppointmentStats() {
            const events = <%= eventsJson %>;
            const today = new Date().toDateString();
            
            let todayCount = 0;
            let pending = 0;
            let confirmed = 0;
            const uniquePatients = new Set();

            events.forEach(event => {
                const eventDate = new Date(event.start).toDateString();
                if (eventDate === today) {
                    todayCount++;
                }
                if (event.extendedProps.status === 'pending') pending++;
                if (event.extendedProps.status === 'confirmed') confirmed++;
                uniquePatients.add(event.extendedProps.patientName);
            });

            document.getElementById('todayAppointments').textContent = todayCount;
            document.getElementById('pendingAppointments').textContent = pending;
            document.getElementById('confirmedAppointments').textContent = confirmed;
            document.getElementById('totalPatients').textContent = uniquePatients.size;
        }

        function getStatusClass(status) {
            switch(status.toLowerCase()) {
                case 'confirmed': return 'status-confirmed';
                case 'pending': return 'status-pending';
                case 'completed': return 'status-completed';
                case 'cancelled': return 'status-cancelled';
                default: return 'status-pending';
            }
        }
        
        function filterByHospital(hospitalId) {
            if (hospitalId === 'all') {
                window.location.href = 'doctorDashboard.jsp';
            } else {
                window.location.href = 'doctorDashboard.jsp?hospital=' + hospitalId;
            }
        }
        
        function showAppointmentDetails(event) {
            const props = event.extendedProps;
            const dateTime = new Date(event.start).toLocaleString();

            // Set hidden form values
            document.getElementById('modalAppointmentId').value = event.id;
            document.getElementById('modalPatientId').value = props.patientId || '';
            document.getElementById('modalHospitalId').value = props.hospitalId || '1';

            // Set display text
            document.getElementById('modalPatient').textContent = props.patientName || 'N/A';
            document.getElementById('modalHospital').textContent = props.hospitalName || 'N/A';
            document.getElementById('modalDateTime').textContent = dateTime;
            document.getElementById('modalEmail').textContent = props.patientEmail || 'N/A';
            document.getElementById('modalArrived').textContent =
                props.patientArrived ? 'Yes ✓' : 'No ✗';

            // Status badge
            const statusElement = document.getElementById('modalStatus');
            const status = props.status ? props.status.toLowerCase() : '';

            statusElement.textContent =
                status ? status.charAt(0).toUpperCase() + status.slice(1) : 'Unknown';
            statusElement.className = 'status-badge ' + getStatusClass(status);

            // Elements
            const prescriptionField = document.getElementById('modalPrescriptionText');
            const saveCloseBtn = document.getElementById('saveCloseBtn');
            const labSection = document.getElementById('labRequestSection');

            // Set prescription value
            prescriptionField.value = props.prescription || '';

            /* --------------------------------------------------
             * 🔐 STATUS-BASED UI CONTROL
             * -------------------------------------------------- */
            if (status === 'completed') {
                // Lock prescription
                prescriptionField.readOnly = true;
                prescriptionField.classList.add('bg-light');

                // Hide Save & Close button
                if (saveCloseBtn) saveCloseBtn.style.display = 'none';

                // Hide lab request section
                labSection.style.display = 'none';

            } else {
                // Editable
                prescriptionField.readOnly = false;
                prescriptionField.classList.remove('bg-light');

                if (saveCloseBtn) saveCloseBtn.style.display = 'inline-flex';

                // Show lab tests ONLY if confirmed
                if (status === 'confirmed') {
                    labSection.style.display = 'block';
                    loadLabTests(props.hospitalId);
                } else {
                    labSection.style.display = 'none';
                }
            }

            // Store event data
            document
                .getElementById('appointmentModal')
                .setAttribute('data-event', JSON.stringify(event));

            // Load reports (always allowed)
            loadMedicalReports(event.id);

            // Show modal
            const modal = new bootstrap.Modal(
                document.getElementById('appointmentModal')
            );
            modal.show();
        }

        
        function loadMedicalReports(appointmentId) {
            const baseUrl = '<%= request.getContextPath() %>/';
            const url = baseUrl + "GetPatientReportsServlet";

            // Show loading state
            const container = document.getElementById('medicalReportsContainer');
            container.innerHTML = '<p class="text-muted loading"><i class="fas fa-spinner fa-spin me-2"></i> Loading reports...</p>';

            $.getJSON(url, { appointmentId: appointmentId })
                .done(function(data) {
                    let html = '';

                    if (!data || data.length === 0) {
                        html = '<div class="col-12 text-center">' +
                               '<div class="info-card" style="background: var(--light-gray); padding: 2rem; border-radius: 12px;">' +
                               '<i class="fas fa-file-medical fa-2x text-muted mb-3"></i>' +
                               '<p class="text-muted mb-0">No medical reports uploaded.</p>' +
                               '</div></div>';
                    } else {
                        html = '<div class="row">';

                        data.forEach(function(report) {
                            const imgUrl =
                                baseUrl + "ImageServlet?id=" + report.id +
                                "&source=" + report.source;

                            const isPdf = report.imageName &&
                                          report.imageName.toLowerCase().endsWith(".pdf");

                            html +=
                                '<div class="col-md-4 col-sm-6 mb-3">' +
                                '<div class="report-card"  onclick="showFullImage(\'' + imgUrl + '\', \'' + report.imageName + '\')">';

                            if (isPdf) {
                                html +=
                                    '<div class="d-flex align-items-center justify-content-center report-preview">' +
                                        '<i class="fas fa-file-pdf fa-3x text-danger"></i>' +
                                    '</div>';
                            } else {
                                html +=
                                    '<img src="' + imgUrl + '&t=' + Date.now() + '" ' +
                                         'class="report-preview" ' +
                                         'alt="Medical Report">';
                            }

                            html +=
                                    '<div class="report-overlay">' +
                                        '<i class="fas fa-expand me-1"></i> Click to View' +
                                    '</div>' +
                                '</div></div>';
                        });


                        html += '</div>';
                    }

                    container.innerHTML = html;
                })
                .fail(function() {
                    container.innerHTML = 
                        '<div class="col-12 text-center">' +
                        '<div class="info-card" style="background: #FEE2E2; padding: 2rem; border-radius: 12px; border-left: 4px solid #EF4444;">' +
                        '<i class="fas fa-exclamation-triangle fa-2x text-danger mb-3"></i>' +
                        '<p class="text-danger mb-0">Failed to load medical reports.</p>' +
                        '</div></div>';
                });
        }

        function showFullImage(imageUrl, imageName) {
            const img = document.getElementById('previewImage');
            const pdf = document.getElementById('previewPdf');

            img.style.display = 'none';
            pdf.style.display = 'none';

            if (imageName && imageName.toLowerCase().endsWith('.pdf')) {
                pdf.src = imageUrl + "&t=" + Date.now();
                pdf.style.display = 'block';
            } else {
                img.src = imageUrl + "&t=" + Date.now();
                img.style.display = 'block';
            }

            new bootstrap.Modal(
                document.getElementById('imagePreviewModal')
            ).show();
        }


        function loadLabTests(hospitalId) {
            const baseUrl = '<%= request.getContextPath() %>/';

            $.getJSON(baseUrl + "GetHospitalLabTestsServlet", { hospitalId: hospitalId })
                .done(function (tests) {
                    console.log("Lab tests:", tests); // 🔍 debug

                    if (!tests || tests.length === 0) {
                        $('#labTestsContainer').html(
                            '<p class="text-muted">No lab tests available.</p>'
                        );
                        return;
                    }

                    let html = '<div class="row">';

                    tests.forEach(function(test) {
                        html +=
                            '<div class="col-md-6 mb-2">' +
                                '<div class="form-check">' +
                                    '<input class="form-check-input lab-test" ' +
                                           'type="checkbox" ' +
                                           'value="' + test.id + '" ' +
                                           'id="lab_' + test.id + '">' +
                                    '<label class="form-check-label" for="lab_' + test.id + '">' +
                                        (test.testName ? test.testName : 'Test Name Missing') +
                                        ' <span class="text-muted">(₹' + test.price + ')</span>' +
                                    '</label>' +
                                '</div>' +
                            '</div>';
                    });


                    html += '</div>';
                    $('#labTestsContainer').html(html);
                })
                .fail(function (xhr) {
                    console.error("Lab test load failed:", xhr.responseText);
                    $('#labTestsContainer').html(
                        '<p class="text-danger">Failed to load lab tests</p>'
                    );
                });
        }



        function downloadImage() {
            const link = document.createElement('a');
            link.href = currentFileUrl;
            link.download = currentFileName || ('medical-report-' + Date.now());
            document.body.appendChild(link);
            link.click();
            document.body.removeChild(link);
        }

        

        function showPrescriptionModal(event) {
            const props = event.extendedProps;

            function safeSetText(elementId, text) {
                const element = document.getElementById(elementId);
                if (element) element.textContent = text;
            }

            // Set basic information
            safeSetText('hospitalName', props.hospitalName || 'MEDICAL CENTER HOSPITAL');
            safeSetText('hospitalContact', props.hospitalAddress || '123 Healthcare Avenue, Medical District | Phone: (555) 123-4567');
            safeSetText('presPatientName', props.patientName || 'Not specified');
            
            safeSetText('presDoctorName', '<%= doctorName %>');
            safeSetText('presDoctorSpecialty', '<%= doctorSpecialty %>');
            safeSetText('doctorSignatureText', '<%= doctorName %>');

            const appointmentDate = new Date(event.start);
            safeSetText('presDate', appointmentDate.toLocaleDateString());

            const validUntil = new Date(appointmentDate);
            validUntil.setDate(validUntil.getDate() + 30);
            safeSetText('validUntil', validUntil.toLocaleDateString());

            safeSetText('appointmentId', '#' + event.id);

            // Populate prescription text
            const prescriptionText = props.prescription || "No prescription details available.\n\nPlease consult with the doctor for medication instructions.";
            safeSetText('prescriptionText', prescriptionText);

            // Populate vital signs
            safeSetText('presPatientAge', props.vitalAge || '-');
            safeSetText('presPatientGender', 'N/A');
            safeSetText('presPatientContact', props.patientEmail || 'N/A');
            safeSetText('vitalAge', props.vitalAge || '-');
            safeSetText('vitalWeight', props.weight || '-');
            safeSetText('vitalHeight', props.height || '-');
            safeSetText('vitalBMI', props.bmi || '-');
            safeSetText('vitalBMICategory', props.bmiCategory || '-');
            safeSetText('vitalBP', props.bloodPressure || '-');
            safeSetText('vitalSugar', props.bloodSugar || '-');

            const modal = new bootstrap.Modal(document.getElementById('prescriptionModal'));
            modal.show();
        }
        
        function printPrescription() {
            const printContents = document.getElementById('prescriptionTemplate').innerHTML;
            const originalContents = document.body.innerHTML;

            document.body.innerHTML = printContents;
            window.print();
            document.body.innerHTML = originalContents;
            location.reload();
        }
        
        function downloadPrescription() {
            const element = document.getElementById('prescriptionTemplate');
            const { jsPDF } = window.jspdf;
            
            // Show loading
            const button = event.target;
            const originalText = button.innerHTML;
            button.innerHTML = '<i class="fas fa-spinner fa-spin me-1"></i> Generating PDF...';
            button.disabled = true;
            
            html2canvas(element, { 
                scale: 2,
                useCORS: true,
                backgroundColor: '#ffffff'
            }).then(canvas => {
                const imgData = canvas.toDataURL('image/png', 1.0);
                const pdf = new jsPDF('p', 'mm', 'a4');

                const imgProps = pdf.getImageProperties(imgData);
                const pdfWidth = pdf.internal.pageSize.getWidth();
                const pdfHeight = (imgProps.height * pdfWidth) / imgProps.width;

                pdf.addImage(imgData, 'PNG', 0, 0, pdfWidth, pdfHeight);
                pdf.save('Prescription-' + document.getElementById('presPatientName').textContent.replace(/\s+/g, '-') + '.pdf');
                
                // Restore button
                button.innerHTML = originalText;
                button.disabled = false;
            });
        }

        function viewPrescription() {
            const eventData = document.getElementById('appointmentModal').getAttribute('data-event');
            if (eventData) {
                const event = JSON.parse(eventData);
                showPrescriptionModal(event);
            }
        }
        
        function changeCalendarView(viewType) {
            const calendar = document.querySelector('#calendar').__fullCalendar;
            calendar.changeView(viewType);
        }
        
        // Video call functionality
        document.getElementById('videoCallBtn').addEventListener('click', function() {
            const eventData = document.getElementById('appointmentModal').getAttribute('data-event');
            
            if (!eventData) {
                alert("No appointment selected!");
                return;
            }

            const event = JSON.parse(eventData);
            const roomId = "MEDICALL_" + event.id + "_" + Date.now();

            $.post("SaveMeetingRoomServlet", {
                appointment_id: event.id,
                room_id: roomId
            })
            .done(function(response) {
                if (response.trim() === "success") {
                    window.location.href = "video-call.jsp?room=" + roomId;
                } else {
                    alert("Error saving meeting room!");
                }
            })
            .fail(function() {
                alert("Server error while saving meeting room.");
            });
        });
        
        // Helper function for appointment actions
        function cancelAppointment(appointmentId) {
            if (confirm('Are you sure you want to cancel this appointment?')) {
                const form = document.createElement('form');
                form.method = 'POST';
                form.style.display = 'none';
                
                const inputId = document.createElement('input');
                inputId.type = 'hidden';
                inputId.name = 'appointment_id';
                inputId.value = appointmentId;
                
                const inputAction = document.createElement('input');
                inputAction.type = 'hidden';
                inputAction.name = 'action';
                inputAction.value = 'update_status';
                
                const inputStatus = document.createElement('input');
                inputStatus.type = 'hidden';
                inputStatus.name = 'status';
                inputStatus.value = 'cancelled';
                
                form.appendChild(inputId);
                form.appendChild(inputAction);
                form.appendChild(inputStatus);
                document.body.appendChild(form);
                form.submit();
            }
        }

        function prepareCloseAppointment() {
            const selected = [];

            document.querySelectorAll('.lab-test:checked').forEach(cb => {
                selected.push(cb.value);
            });

            document.getElementById('selectedTests').value = selected.join(',');
            document.getElementById('closeAppointmentForm').submit();
        }

        // Add CSS animations
        const style = document.createElement('style');
        style.textContent = `
            @keyframes fadeIn {
                from { opacity: 0; transform: translateY(10px); }
                to { opacity: 1; transform: translateY(0); }
            }
            
            @keyframes slideIn {
                from { transform: translateX(-20px); opacity: 0; }
                to { transform: translateX(0); opacity: 1; }
            }
            
            .stat-card {
                animation: slideIn 0.6s ease-out;
                animation-fill-mode: both;
            }
            
            .stat-card:nth-child(1) { animation-delay: 0.1s; }
            .stat-card:nth-child(2) { animation-delay: 0.2s; }
            .stat-card:nth-child(3) { animation-delay: 0.3s; }
            .stat-card:nth-child(4) { animation-delay: 0.4s; }
        `;
        document.head.appendChild(style);
    </script>
</body>
</html>