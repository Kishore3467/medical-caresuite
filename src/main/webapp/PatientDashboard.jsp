<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%@ page import="javax.servlet.http.HttpSession" %>
<%@ page import="org.json.JSONArray" %>
<%@ page import="org.json.JSONObject" %>

<%
String currentPage = request.getRequestURI();
%>
<%
if(session == null || session.getAttribute("user_id") == null || !"patient".equals(session.getAttribute("role"))) {
    response.sendRedirect("login.jsp");
    return;
}

int userId = (int) session.getAttribute("user_id");
int patient_ID = 0;
String patientName = "";
String eventsJson = "[]";

try {
    Class.forName("com.mysql.cj.jdbc.Driver");
    Connection con = DriverManager.getConnection(
        "jdbc:mysql://findmyflat-db-poc.mysql.database.azure.com:3306/mediconnect" +
        "?useSSL=true&requireSSL=true&verifyServerCertificate=false&allowPublicKeyRetrieval=true",
        "fmfadmin",
        "@Azure#2025Db!"
    );

    // Patient name
    PreparedStatement psPatient = con.prepareStatement("SELECT id,name FROM patients WHERE user_id=?");
    psPatient.setInt(1, userId);
    ResultSet rsPatient = psPatient.executeQuery();
    if(rsPatient.next()) {
        patientName = rsPatient.getString("name");
        patient_ID = rsPatient.getInt("id");
    }

    // Appointments for calendar
    PreparedStatement psAppointments = con.prepareStatement(
        "SELECT " +
        "  a.id, " +
        "  a.appointment_date, " +
        "  a.status, " +
        "  a.patient_arrived, " +
        "  a.doctor_id, " +
        "  a.hospital_id, " +
        "  d.name AS doctor_name, " +
        "  d.email AS doctor_email, " +
        "  d.specialization, " +
        "  h.name AS hospital_name, " +
        "  h.location AS hospital_address, " +
        "  pr.prescription AS prescription_text, " +
        "  pr.age, pr.weight, pr.height, pr.blood_pressure, pr.sugar_level, pr.bmi " +
        "FROM appointments a " +
        "JOIN doctors d ON a.doctor_id = d.id " +
        "JOIN hospitals h ON a.hospital_id = h.id " +
        "LEFT JOIN prescriptions pr ON a.id = pr.appointment_id " +
        "WHERE a.patient_id = ? " +
        "ORDER BY a.patient_id ASC, a.appointment_date ASC"
    );
    psAppointments.setInt(1, patient_ID);
    ResultSet rsAppointments = psAppointments.executeQuery();

    JSONArray eventsArray = new JSONArray();

    while (rsAppointments.next()) {
        JSONObject event = new JSONObject();

        int appointmentId = rsAppointments.getInt("id");
        String doctorName = rsAppointments.getString("doctor_name");
        String specialization = rsAppointments.getString("specialization");
        String status = rsAppointments.getString("status");
        String appointmentDate = rsAppointments.getDate("appointment_date").toString();
        String prescription = rsAppointments.getString("prescription_text");

        // 🏷️ Event title
        String title = doctorName + " - " + specialization + " (" + status + ")";

        // 🎨 Color logic
        String color;
        switch (status.toLowerCase()) {
            case "confirmed":
                color = "#2e8b57";
                break;
            case "cancelled":
                color = "#dc3545";
                break;
            case "completed":
                color = "#198754";
                break;
            default:
                color = "#6c757d";
        }

        // 📋 Extended info
        JSONObject extendedProps = new JSONObject()
            .put("appointmentId", appointmentId)
            .put("doctorId", rsAppointments.getInt("doctor_id"))
            .put("doctorName", doctorName)
            .put("doctorEmail", rsAppointments.getString("doctor_email"))
            .put("specialization", specialization)
            .put("status", status)
            .put("hospitalName", rsAppointments.getString("hospital_name"))
            .put("hospitalAddress", rsAppointments.getString("hospital_address"))
            .put("hospitalId", rsAppointments.getInt("hospital_id"))
            .put("prescription", prescription)
            .put("patientArrived", rsAppointments.getInt("patient_arrived"));

        // 🧠 Add vitals if available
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

    con.close();
} catch(Exception e) {
    e.printStackTrace();
}
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Patient Dashboard | CareSuite</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <link href='https://cdn.jsdelivr.net/npm/fullcalendar@6.1.8/index.global.min.css' rel='stylesheet' />
    <style>
        :root {
            --medi-primary: #2E7D32;
            --medi-primary-light: #e9f5ef;
            --medi-primary-dark: #1e6b47;
            --medi-secondary: #f8f9fa;
            --medi-white: #ffffff;
            --medi-text: #333333;
            --medi-gray: #6c757d;
            --medi-light-gray: #dee2e6;
            --medi-shadow: 0 4px 6px rgba(46, 139, 87, 0.1);
            --medi-border: 1px solid #dee2e6;
            --medi-radius: 10px;
            --medi-transition: all 0.3s ease;
        }

        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            background-color: #f8fafc;
            color: var(--medi-text);
            min-height: 100vh;
        }

        .medi-navbar {
            background: var(--medi-white);
            box-shadow: 0 2px 10px rgba(0, 0, 0, 0.08);
            padding: 0.75rem 0;
            border-bottom: 3px solid var(--medi-primary);
            position: sticky;
            top: 0;
            z-index: 1030;
            margin: 0;
        }

        .medi-navbar .container-fluid {
            padding-left: 0;
            padding-right: 0;
            max-width: 100%;
            width: 100%;
        }

        .medi-logo {
            display: flex;
            align-items: center;
            text-decoration: none;
            margin-left: 1.5rem;
            transition: all 0.3s ease;
        }

        .medi-logo:hover {
            transform: scale(1.02);
            text-decoration: none;
        }

        .medi-logo-img {
            width: 60px;
            height: 60px;
            object-fit: contain;
            margin-right: 0.75rem;
        }

        .medi-logo-text {
            color: var(--medi-primary);
            font-size: 1.5rem;
            font-weight: 800;
            letter-spacing: -0.5px;
            background: linear-gradient(135deg, var(--medi-primary), var(--medi-primary-dark));
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            background-clip: text;
        }

        .navbar-toggler {
            margin-right: 1.25rem;
            border: none;
            padding: 0.5rem;
            background: transparent;
        }

        .navbar-toggler:focus {
            box-shadow: none;
            outline: none;
        }

        .navbar-toggler-icon {
            background-image: url("data:image/svg+xml,%3csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 30 30'%3e%3cpath stroke='rgba(46, 125, 50, 1)' stroke-linecap='round' stroke-miterlimit='10' stroke-width='2' d='M4 7h22M4 15h22M4 23h22'/%3e%3c/svg%3e");
        }

        .medi-nav-tabs {
            gap: 0.25rem;
            margin: 0;
            padding: 0;
        }

        .medi-nav-link {
            color: var(--medi-gray) !important;
            font-weight: 600;
            padding: 0.6rem 1.2rem !important;
            border-radius: 12px !important;
            margin: 0 0.125rem;
            transition: all 0.3s ease;
            font-size: 0.9rem;
            position: relative;
        }

        .medi-nav-link i {
            font-size: 0.95rem;
            margin-right: 0.5rem;
        }

        .medi-nav-link:hover {
            background-color: var(--medi-primary-light) !important;
            color: var(--medi-primary) !important;
            transform: translateY(-2px);
        }

        .medi-nav-link.active {
            background: linear-gradient(135deg, var(--medi-primary), var(--medi-primary-dark)) !important;
            color: white !important;
            box-shadow: 0 4px 12px rgba(46, 125, 50, 0.3);
        }

        .medi-nav-link.active::after {
            content: '';
            position: absolute;
            bottom: -8px;
            left: 50%;
            transform: translateX(-50%);
            width: 30px;
            height: 3px;
            background: var(--medi-primary);
            border-radius: 3px;
        }

        .medi-user-toggle {
            display: flex;
            align-items: center;
            gap: 0.5rem;
            font-weight: 600;
            color: var(--medi-primary);
            padding: 0.5rem 1rem;
            border-radius: 40px;
            transition: all 0.3s ease;
            border: 2px solid var(--medi-primary-light);
            background: white;
            text-decoration: none;
            margin-right: 1.5rem;
        }

        .medi-user-toggle:hover,
        .medi-user-toggle:focus {
            background-color: var(--medi-primary-light);
            color: var(--medi-primary-dark);
            border-color: var(--medi-primary);
            text-decoration: none;
        }

        .medi-user-toggle i {
            font-size: 1.2rem;
        }

        .medi-user-menu {
            border: none;
            border-radius: 1rem;
            box-shadow: 0 10px 25px rgba(0, 0, 0, 0.1);
            padding: 0.5rem;
            min-width: 200px;
            margin-top: 0.5rem;
        }

        .medi-user-menu .dropdown-item {
            border-radius: 0.5rem;
            padding: 0.6rem 1rem;
            transition: all 0.2s ease;
            font-weight: 500;
        }

        .medi-user-menu .dropdown-item:hover {
            background-color: var(--medi-primary-light);
        }

        .medi-user-menu .dropdown-item i {
            width: 20px;
        }

        .medi-user-menu .logout-item {
            font-weight: 500;
            color: #e53e3e;
        }

        .medi-user-menu .logout-item:hover {
            background-color: #fff5f5;
            color: #c53030;
        }

        @media (max-width: 992px) {
            .medi-nav-link {
                padding: 0.5rem 1rem !important;
                font-size: 0.85rem;
            }
            .medi-logo-text {
                font-size: 1.2rem;
            }
            .medi-logo-img {
                width: 40px;
                height: 40px;
            }
            .medi-logo {
                margin-left: 1rem;
            }
            .medi-user-toggle {
                margin-right: 1rem;
            }
        }

        @media (max-width: 768px) {
            .medi-navbar .navbar-collapse {
                padding: 1rem;
                background: white;
                border-top: 1px solid var(--medi-border);
                margin-top: 0.75rem;
            }
            .medi-nav-tabs {
                width: 100%;
                gap: 0.5rem;
            }
            .medi-nav-link {
                text-align: center;
                justify-content: center;
                display: flex;
                align-items: center;
            }
            .medi-user-toggle {
                margin: 0.5rem 0;
                justify-content: center;
                width: 100%;
            }
            .medi-user-menu {
                width: 100%;
            }
        }

        @media (max-width: 576px) {
            .medi-logo-text {
                font-size: 1rem;
            }
            .medi-logo-img {
                width: 35px;
                height: 35px;
            }
            .medi-logo {
                margin-left: 0.75rem;
            }
            .navbar-toggler {
                margin-right: 0.75rem;
            }
        }

        .medi-dashboard-header {
            background: linear-gradient(135deg, var(--medi-primary), var(--medi-primary-dark));
            color: var(--medi-white);
            padding: 2.5rem 0;
            margin-bottom: 2rem;
            position: relative;
            overflow: hidden;
        }

        .medi-dashboard-header::before {
            content: "";
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            bottom: 0;
            background: url("data:image/svg+xml,%3Csvg width='100' height='100' viewBox='0 0 100 100' xmlns='http://www.w3.org/2000/svg'%3E%3Cpath d='M11 18c3.866 0 7-3.134 7-7s-3.134-7-7-7-7 3.134-7 7 3.134 7 7 7zm48 25c3.866 0 7-3.134 7-7s-3.134-7-7-7-7 3.134-7 7 3.134 7 7 7zm-43-7c1.657 0 3-1.343 3-3s-1.343-3-3-3-3 1.343-3 3 1.343 3 3 3zm63 31c1.657 0 3-1.343 3-3s-1.343-3-3-3-3 1.343-3 3 1.343 3 3 3zM34 90c1.657 0 3-1.343 3-3s-1.343-3-3-3-3 1.343-3 3 1.343 3 3 3zm56-76c1.657 0 3-1.343 3-3s-1.343-3-3-3-3 1.343-3 3 1.343 3 3 3zM12 86c2.21 0 4-1.79 4-4s-1.79-4-4-4-4 1.79-4 4 1.79 4 4 4zm28-65c2.21 0 4-1.79 4-4s-1.79-4-4-4-4 1.79-4 4 1.79 4 4 4zm23-11c2.76 0 5-2.24 5-5s-2.24-5-5-5-5 2.24-5 5 2.24 5 5 5zm-6 60c2.21 0 4-1.79 4-4s-1.79-4-4-4-4 1.79-4 4 1.79 4 4 4zm29 22c2.76 0 5-2.24 5-5s-2.24-5-5-5-5 2.24-5 5 2.24 5 5 5zM32 63c2.76 0 5-2.24 5-5s-2.24-5-5-5-5 2.24-5 5 2.24 5 5 5zm57-13c2.76 0 5-2.24 5-5s-2.24-5-5-5-5 2.24-5 5 2.24 5 5 5zm-9-21c1.105 0 2-.895 2-2s-.895-2-2-2-2 .895-2 2 .895 2 2 2zM60 91c1.105 0 2-.895 2-2s-.895-2-2-2-2 .895-2 2 .895 2 2 2zM35 41c1.105 0 2-.895 2-2s-.895-2-2-2-2 .895-2 2 .895 2 2 2zM12 60c1.105 0 2-.895 2-2s-.895-2-2-2-2 .895-2 2 .895 2 2 2z' fill='%23ffffff' fill-opacity='0.05' fill-rule='evenodd'/%3E%3C/svg%3E");
        }

        .medi-stats-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(220px, 1fr));
            gap: 1.5rem;
            margin-bottom: 2.5rem;
        }

        .medi-stat-card {
            background: var(--medi-white);
            border-radius: var(--medi-radius);
            padding: 1.5rem;
            box-shadow: var(--medi-shadow);
            border: none;
            transition: var(--medi-transition);
            position: relative;
            overflow: hidden;
            border-left: 4px solid var(--medi-primary);
        }

        .medi-stat-card:hover {
            transform: translateY(-5px);
            box-shadow: 0 8px 15px rgba(46, 139, 87, 0.15);
        }

        .stat-icon-wrapper {
            width: 48px;
            height: 48px;
            border-radius: 10px;
            display: flex;
            align-items: center;
            justify-content: center;
            margin-bottom: 1rem;
            font-size: 1.25rem;
        }

        .stat-total { background: linear-gradient(135deg, #2e8b57, #4caf50); color: white; }
        .stat-upcoming { background: linear-gradient(135deg, #2196f3, #21cbf3); color: white; }
        .stat-pending { background: linear-gradient(135deg, #ff9800, #ffb74d); color: white; }
        .stat-completed { background: linear-gradient(135deg, #9c27b0, #ba68c8); color: white; }

        .medi-stat-number {
            font-size: 1.8rem;
            font-weight: 700;
            color: var(--medi-text);
            margin-bottom: 0.25rem;
            line-height: 1;
        }

        .medi-stat-label {
            font-size: 0.9rem;
            color: var(--medi-gray);
            font-weight: 500;
            margin-bottom: 0.5rem;
        }

        .stat-progress {
            height: 4px;
            background-color: var(--medi-primary-light);
            border-radius: 2px;
            overflow: hidden;
            margin-top: 0.5rem;
        }

        .stat-progress-bar {
            height: 100%;
            background: var(--medi-primary);
            border-radius: 2px;
            transition: width 1s ease;
        }

        .calendar-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 1.5rem;
            padding-bottom: 1rem;
            border-bottom: 2px solid var(--medi-primary-light);
        }

        .calendar-view-buttons {
            display: flex;
            gap: 0.5rem;
        }

        .calendar-view-btn {
            padding: 0.375rem 0.75rem;
            border-radius: 6px;
            border: 2px solid var(--medi-primary);
            background: white;
            color: var(--medi-primary);
            font-weight: 500;
            transition: all 0.2s ease;
            font-size: 0.875rem;
        }

        .calendar-view-btn:hover {
            background: var(--medi-primary-light);
        }

        .calendar-view-btn.active {
            background: var(--medi-primary);
            color: white;
        }

        .fc-theme-standard {
            border-radius: var(--medi-radius);
            overflow: hidden;
            border: 1px solid var(--medi-light-gray);
        }

        .fc .fc-toolbar-title {
            color: var(--medi-primary);
            font-weight: 600;
            font-size: 1.25rem;
        }

        .fc .fc-button-primary {
            background-color: var(--medi-primary) !important;
            border-color: var(--medi-primary) !important;
            border-radius: 6px !important;
            padding: 0.375rem 0.75rem !important;
            font-weight: 500;
            font-size: 0.875rem;
        }

        .fc .fc-button-primary:hover {
            background-color: var(--medi-primary-dark) !important;
            border-color: var(--medi-primary-dark) !important;
        }

        .fc .fc-daygrid-day-number {
            font-weight: 600;
            color: var(--medi-text);
            padding: 4px !important;
        }

        .fc .fc-daygrid-day.fc-day-today {
            background-color: rgba(46, 139, 87, 0.1) !important;
        }

        .fc .fc-daygrid-day.fc-day-today .fc-daygrid-day-number {
            background: var(--medi-primary);
            color: white;
            width: 28px;
            height: 28px;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
        }

        .fc-event {
            border-radius: 6px !important;
            border: none !important;
            padding: 4px 6px !important;
            margin: 2px 0 !important;
            box-shadow: 0 2px 4px rgba(0,0,0,0.1);
            transition: all 0.2s ease;
        }

        .fc-event:hover {
            transform: translateX(3px);
            box-shadow: 0 4px 8px rgba(0,0,0,0.15);
        }

        .fc-event .fc-event-title {
            font-weight: 500;
            font-size: 0.75rem;
        }

        .fc-daygrid-event-dot {
            display: none !important;
        }

        .calendar-legend {
            display: flex;
            justify-content: center;
            flex-wrap: wrap;
            gap: 1rem;
            margin-top: 1rem;
            padding-top: 1rem;
            border-top: 1px solid var(--medi-light-gray);
        }

        .legend-item {
            display: flex;
            align-items: center;
            gap: 0.5rem;
            font-size: 0.875rem;
        }

        .legend-color {
            width: 12px;
            height: 12px;
            border-radius: 2px;
        }

        .legend-confirmed { background: #2e8b57; }
        .legend-pending { background: #6c757d; }
        .legend-completed { background: #198754; }
        .legend-cancelled { background: #dc3545; }

        .medi-card {
            background: var(--medi-white);
            border-radius: var(--medi-radius);
            box-shadow: var(--medi-shadow);
            border: var(--medi-border);
            transition: var(--medi-transition);
            height: 100%;
            padding: 1.5rem;
            margin-bottom: 1.5rem;
        }

        .medi-card:hover {
            transform: translateY(-5px);
            box-shadow: 0 8px 15px rgba(46, 139, 87, 0.15);
        }

        .medi-card-title {
            color: var(--medi-primary);
            font-weight: 600;
            margin-bottom: 1rem;
            display: flex;
            align-items: center;
            gap: 0.5rem;
            font-size: 1.2rem;
        }

        .medi-card-title i {
            color: var(--medi-primary);
        }

        .medi-status-badge {
            display: inline-block;
            padding: 0.25rem 0.75rem;
            border-radius: 20px;
            font-size: 0.875rem;
            font-weight: 500;
            background-color: var(--medi-light-gray);
            color: var(--medi-text);
        }

        .medi-status-pending {
            background-color: #ffc107;
            color: #212529;
        }

        .medi-status-confirmed {
            background-color: var(--medi-primary);
            color: white;
        }

        .medi-status-completed {
            background-color: #198754;
            color: white;
        }

        .medi-status-cancelled {
            background-color: #dc3545;
            color: white;
        }

        .medi-btn {
            padding: 0.5rem 1.5rem;
            border-radius: 8px;
            font-weight: 600;
            border: none;
            transition: var(--medi-transition);
        }

        .medi-btn-primary {
            background-color: var(--medi-primary);
            color: white;
        }

        .medi-btn-primary:hover {
            background-color: var(--medi-primary-dark);
            color: white;
        }

        .medi-btn-outline {
            background-color: transparent;
            border: 2px solid var(--medi-primary);
            color: var(--medi-primary);
        }

        .medi-btn-outline:hover {
            background-color: var(--medi-primary-light);
        }

        .medi-meeting-alert {
            position: fixed;
            right: -400px;
            bottom: 20px;
            width: 360px;
            background: linear-gradient(135deg, var(--medi-primary), var(--medi-primary-dark));
            color: var(--medi-white);
            border-left: 4px solid var(--medi-primary-dark);
            border-radius: 8px;
            box-shadow: 0 8px 24px rgba(46, 139, 87, 0.3);
            transition: right 0.4s ease, opacity 0.3s ease;
            z-index: 99999;
            opacity: 0;
        }
        
        .medi-meeting-alert.show {
            right: 20px;
            opacity: 1;
        }

        .medi-meeting-header {
            display: flex;
            align-items: center;
            justify-content: space-between;
            padding: 1rem;
            background: rgba(255, 255, 255, 0.1);
            border-bottom: 1px solid rgba(255, 255, 255, 0.2);
        }

        .medi-meeting-btn {
            flex: 1;
            padding: 0.75rem;
            border-radius: 6px;
            font-weight: 600;
            border: none;
            cursor: pointer;
            transition: all 0.2s ease;
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 8px;
        }

        .medi-meeting-btn-primary {
            background: rgba(255, 255, 255, 0.2);
            color: white;
        }

        .medi-meeting-btn-primary:hover {
            background: rgba(255, 255, 255, 0.3);
        }

        .medi-meeting-btn-secondary {
            background: var(--medi-white);
            color: var(--medi-primary);
        }

        .medi-meeting-btn-secondary:hover {
            background: #f0f0f0;
        }

        .medi-welcome-badge {
            background: var(--medi-white);
            border-radius: var(--medi-radius);
            padding: 1rem;
            display: inline-flex;
            align-items: center;
            gap: 0.75rem;
            box-shadow: var(--medi-shadow);
        }

        .medi-welcome-icon {
            width: 50px;
            height: 50px;
            background: var(--medi-primary-light);
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            color: var(--medi-primary);
            font-size: 1.5rem;
        }

        .medi-footer {
            text-align: center;
            padding: 1.5rem;
            background: var(--medi-white);
            color: var(--medi-gray);
            border-top: 2px solid var(--medi-primary-light);
            margin-top: 3rem;
        }

        .medi-calendar-container {
            background: var(--medi-white);
            border-radius: var(--medi-radius);
            box-shadow: var(--medi-shadow);
            padding: 1.5rem;
            margin-bottom: 2rem;
        }

        .fc-event {
            animation: fadeIn 0.3s ease-out;
        }

        @keyframes fadeIn {
            from { opacity: 0; transform: translateY(-10px); }
            to { opacity: 1; transform: translateY(0); }
        }

        .fc-day-today {
            position: relative;
        }

        .fc-day-today::after {
            content: "";
            position: absolute;
            top: 2px;
            right: 2px;
            width: 6px;
            height: 6px;
            background: var(--medi-primary);
            border-radius: 50%;
        }

        .fc-daygrid-day-top {
            justify-content: center;
        }

        .fc-timegrid-slots table {
            background: var(--medi-white);
        }

        .fc-timegrid-axis-cushion {
            font-weight: 600;
            color: var(--medi-primary);
        }

        #pageLoader.blur-background {
            position: fixed;
            inset: 0;
            background: rgba(255, 255, 255, 0.95);
            backdrop-filter: blur(10px);
            -webkit-backdrop-filter: blur(10px);
            z-index: 9999;
            display: flex;
            justify-content: center;
            align-items: center;
            flex-direction: column;
        }

        .ecg-container {
            text-align: center;
            position: relative;
            width: 100%;
            max-width: 600px;
            padding: 40px 20px;
        }

        #aiFloatingBtn {
            position: fixed;
            bottom: 25px;
            right: 25px;
            width: 60px;
            height: 60px;
            background: linear-gradient(135deg, #2e8b57, #1e6b47);
            color: white;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 26px;
            cursor: pointer;
            box-shadow: 0 10px 30px rgba(46,139,87,0.4);
            z-index: 99999;
            transition: transform 0.3s ease;
        }

        #aiFloatingBtn:hover {
            transform: scale(1.1);
        }

        #aiOptionsBox {
            position: fixed;
            bottom: 100px;
            right: 25px;
            background: white;
            border-radius: 12px;
            box-shadow: 0 15px 40px rgba(0,0,0,0.15);
            padding: 10px;
            display: none;
            z-index: 99999;
        }

        #aiOptionsBox button {
            width: 100%;
            background: none;
            border: none;
            padding: 12px;
            font-weight: 600;
            text-align: left;
            border-radius: 8px;
            cursor: pointer;
        }

        #aiOptionsBox button:hover {
            background: #e9f5ef;
        }
        
        @media print {
            .no-print, .medi-navbar, .medi-dashboard-header, .medi-stats-grid, .medi-calendar-container, 
            .medi-footer, #aiFloatingBtn, #aiOptionsBox, .medi-meeting-alert, .modal-footer, .modal-header {
                display: none !important;
            }
            .modal-content {
                margin: 0 !important;
                border: none !important;
                box-shadow: none !important;
            }
            .modal {
                position: static !important;
                display: block !important;
            }
            .modal-dialog {
                max-width: 100% !important;
                margin: 0 !important;
            }
        }
        
        /* Signature styling */
        .signature-area {
            background: #fef9e6;
        }
        .doctor-signature-img {
            max-width: 180px;
            height: auto;
            margin-bottom: 5px;
        }
        .signature-placeholder {
            font-family: 'Brush Script MT', cursive;
            font-size: 24px;
            color: #1a76d2;
            border-bottom: 1px dashed #1a76d2;
            display: inline-block;
            min-width: 150px;
        }
    </style>
</head>
<body>

    <!-- Page Loader -->
    <div id="pageLoader" class="blur-background">
        <div class="ecg-container">
            <div class="ecg-line-container">
                <div class="ecg-bg-line"></div>
                <div class="ecg-bg-line delay-1"></div>
                <div class="ecg-bg-line delay-2"></div>
                <svg viewBox="0 0 500 100" class="ecg-main-line">
                    <polyline
                        points="0,50 40,50 55,20 70,80 85,50 120,50 150,50 170,25 190,75 210,50 260,50 280,70 300,30 320,70 340,50 380,50 400,20 420,80 440,50 500,50"
                        fill="none"
                        stroke="#38a169"
                        stroke-width="4"
                        stroke-linecap="round" />
                </svg>
            </div>
            <div class="simple-text">
                <span class="typed-text"></span>
                <span class="blinking-cursor">|</span>
            </div>
        </div>
    </div>
    
    <!-- Medi Connect Navigation -->
    <nav class="navbar navbar-expand-lg medi-navbar">
        <div class="container-fluid px-0">
            <a class="medi-logo" href="PatientDashboard.jsp">
                <img src="uploads/caresuite_logo.png" class="medi-logo-img" alt="CareSuite Logo" 
                     onerror="this.onerror=null; this.src='https://via.placeholder.com/48x48?text=CS'">
                <div class="medi-logo-text">CareSuite</div>
            </a>
            
            <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#navbarNav" 
                    aria-controls="navbarNav" aria-expanded="false" aria-label="Toggle navigation">
                <span class="navbar-toggler-icon"></span>
            </button>
            
            <div class="collapse navbar-collapse" id="navbarNav">
                <ul class="navbar-nav mx-auto medi-nav-tabs">
                    <li class="nav-item">
                        <a class="nav-link medi-nav-link <%= currentPage.contains("PatientDashboard.jsp") ? "active" : "" %>" 
                           href="PatientDashboard.jsp">
                            <i class="fas fa-home me-1"></i>Dashboard
                        </a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link medi-nav-link <%= currentPage.contains("Bookappointment.jsp") ? "active" : "" %>" 
                           href="Bookappointment.jsp">
                            <i class="fas fa-calendar-plus me-1"></i>Book Appointment
                        </a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link medi-nav-link <%= currentPage.contains("MyAppointments.jsp") ? "active" : "" %>" 
                           href="MyAppointments.jsp">
                            <i class="fas fa-list-alt me-1"></i>My Appointments
                        </a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link medi-nav-link <%= currentPage.contains("MyReports.jsp") ? "active" : "" %>" 
                           href="MyReports.jsp">
                            <i class="fas fa-file-medical me-1"></i>Medical Reports
                        </a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link medi-nav-link <%= currentPage.contains("My_lab_reports.jsp") ? "active" : "" %>" 
                           href="My_lab_reports.jsp">
                            <i class="fas fa-flask me-1"></i>Lab Reports
                        </a>
                    </li>
                </ul>

                <div class="dropdown medi-user-dropdown">
                    <a class="medi-user-toggle dropdown-toggle" href="#" id="userDropdown" 
                       data-bs-toggle="dropdown" aria-expanded="false">
                        <i class="fas fa-user-circle me-1"></i>
                        <span><%= patientName %></span>
                    </a>
                    <ul class="dropdown-menu medi-user-menu dropdown-menu-end" aria-labelledby="userDropdown">
                        <li>
                            <a class="dropdown-item" href="PatientEditProfile.jsp">
                                <i class="fas fa-user-edit me-2 text-success"></i> My Profile
                            </a>
                        </li>
                        <li>
                            <a class="dropdown-item" href="change-password.jsp">
                                <i class="fas fa-key me-2 text-warning"></i> Change Password
                            </a>
                        </li>
                        <li><hr class="dropdown-divider"></li>
                        <li>
                            <a class="dropdown-item logout-item" href="logout.jsp">
                                <i class="fas fa-sign-out-alt me-2"></i> Logout
                            </a>
                        </li>
                    </ul>
                </div>
            </div>
        </div>
    </nav>

    <!-- Dashboard Header -->
    <div class="medi-dashboard-header">
        <div class="container">
            <div class="row align-items-center">
                <div class="col-md-8">
                    <h1 class="display-6 fw-bold mb-2">Welcome, <%= patientName %></h1>
                    <p class="mb-0 opacity-90">Manage your healthcare appointments and medical records</p>
                </div>
                <div class="col-md-4 text-end">
                    <div class="medi-welcome-badge">
                        <div class="medi-welcome-icon">
                            <i class="fas fa-user-injured"></i>
                        </div>
                        <div style="color:green;">
                            <strong>Patient Portal</strong>
                            <div class="small">ID: PAT<%= String.format("%06d", userId) %></div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
    
    <!-- Main Content -->
    <div class="container">
        <div class="medi-stats-grid">
            <div class="medi-stat-card">
                <div class="stat-icon-wrapper stat-total">
                    <i class="fas fa-calendar-check"></i>
                </div>
                <div class="medi-stat-number" id="totalAppointments">0</div>
                <div class="medi-stat-label">Total Appointments</div>
                <div class="stat-progress">
                    <div class="stat-progress-bar" id="totalProgress" style="width: 0%"></div>
                </div>
            </div>
            <div class="medi-stat-card">
                <div class="stat-icon-wrapper stat-upcoming">
                    <i class="fas fa-clock"></i>
                </div>
                <div class="medi-stat-number" id="upcomingAppointments">0</div>
                <div class="medi-stat-label">Upcoming Appointments</div>
                <div class="stat-progress">
                    <div class="stat-progress-bar" id="upcomingProgress" style="width: 0%"></div>
                </div>
            </div>
            <div class="medi-stat-card">
                <div class="stat-icon-wrapper stat-pending">
                    <i class="fas fa-hourglass-half"></i>
                </div>
                <div class="medi-stat-number" id="pendingAppointments">0</div>
                <div class="medi-stat-label">Pending Approval</div>
                <div class="stat-progress">
                    <div class="stat-progress-bar" id="pendingProgress" style="width: 0%"></div>
                </div>
            </div>
            <div class="medi-stat-card">
                <div class="stat-icon-wrapper stat-completed">
                    <i class="fas fa-check-circle"></i>
                </div>
                <div class="medi-stat-number" id="completedAppointments">0</div>
                <div class="medi-stat-label">Completed</div>
                <div class="stat-progress">
                    <div class="stat-progress-bar" id="completedProgress" style="width: 0%"></div>
                </div>
            </div>
        </div>

        <div class="medi-calendar-container">
            <div class="calendar-header">
                <h3 class="medi-card-title mb-0">
                    <i class="fas fa-calendar-alt"></i> Appointment Calendar
                </h3>
                <div class="calendar-view-buttons">
                    <button class="calendar-view-btn active" onclick="switchView('dayGridMonth')">
                        <i class="fas fa-calendar-alt me-1"></i> Month
                    </button>
                    <button class="calendar-view-btn" onclick="switchView('timeGridWeek')">
                        <i class="fas fa-calendar-week me-1"></i> Week
                    </button>
                    <button class="calendar-view-btn" onclick="switchView('timeGridDay')">
                        <i class="fas fa-calendar-day me-1"></i> Day
                    </button>
                    <button class="calendar-view-btn" onclick="calendar.today()">
                        <i class="fas fa-home me-1"></i> Today
                    </button>
                </div>
            </div>
            <div id='calendar'></div>
            <div class="calendar-legend">
                <div class="legend-item">
                    <div class="legend-color legend-confirmed"></div>
                    <span>Confirmed</span>
                </div>
                <div class="legend-item">
                    <div class="legend-color legend-pending"></div>
                    <span>Pending</span>
                </div>
                <div class="legend-item">
                    <div class="legend-color legend-completed"></div>
                    <span>Completed</span>
                </div>
                <div class="legend-item">
                    <div class="legend-color legend-cancelled"></div>
                    <span>Cancelled</span>
                </div>
            </div>
        </div>
    </div>

    <!-- Appointment Details Modal -->
    <div class="modal fade" id="appointmentModal" tabindex="-1">
        <div class="modal-dialog modal-dialog-centered">
            <div class="modal-content">
                <div class="modal-header">
                    <h5 class="modal-title text-medi-primary">Appointment Details</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                </div>
                <div class="modal-body">
                    <div class="row">
                        <div class="col-12 mb-3">
                            <label class="form-label fw-semibold">Doctor:</label>
                            <p class="mb-0" id="modalDoctor">-</p>
                        </div>
                        <div class="col-12 mb-3">
                            <label class="form-label fw-semibold">Specialization:</label>
                            <p class="mb-0" id="modalSpecialty">-</p>
                        </div>
                        <div class="col-12 mb-3">
                            <label class="form-label fw-semibold">Hospital:</label>
                            <p class="mb-0" id="modalHospital">-</p>
                        </div>
                        <div class="col-12 mb-3">
                            <label class="form-label fw-semibold">Appointment Date:</label>
                            <p class="mb-0" id="modalDate">-</p>
                        </div>
                        <div class="col-12 mb-3">
                            <label class="form-label fw-semibold">Status:</label>
                            <span class="medi-status-badge" id="modalStatus">-</span>
                        </div>
                    </div>
                </div>
                <div class="modal-footer">
                    <button type="button" class="medi-btn" style="background: #dc3545; color: white;" id="cancelAppointmentBtn">
                        <i class="fas fa-calendar-times me-1"></i> Cancel Appointment
                    </button>
                    <button type="button" class="medi-btn medi-btn-outline" data-bs-dismiss="modal">Close</button>
                    <button type="button" class="medi-btn medi-btn-primary" onclick="viewPrescription()">
                        <i class="fas fa-file-prescription me-1"></i> View Prescription
                    </button>
                    <button type="button" class="medi-btn medi-btn-primary" id="joinVideoCallBtn">
                        <i class="fas fa-video me-1"></i> Join Video Call
                    </button>
                </div>
            </div>
        </div>
    </div>

    <!-- Cancel Appointment Confirmation Modal -->
    <div class="modal fade" id="cancelAppointmentModal" tabindex="-1">
        <div class="modal-dialog modal-dialog-centered">
            <div class="modal-content">
                <div class="modal-header">
                    <h5 class="modal-title text-medi-primary">
                        <i class="fas fa-exclamation-triangle text-warning me-2"></i>Cancel Appointment
                    </h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                </div>
                <div class="modal-body">
                    <div class="alert alert-warning" role="alert">
                        <h6 class="alert-heading">
                            <i class="fas fa-video me-1"></i> Consider Video Consultation
                        </h6>
                        <p class="mb-2">
                            If you cannot visit in person, you can still attend your appointment via 
                            <strong>Video Consultation</strong> from the comfort of your home.
                        </p>
                        <button type="button" class="btn btn-outline-primary btn-sm mt-2" onclick="goToVideoCall()">
                            <i class="fas fa-video me-1"></i> Join Video Consultation
                        </button>
                    </div>
                    <hr>
                    <p><strong>Are you sure you want to cancel this appointment?</strong></p>
                    <div class="mb-3">
                        <label class="form-label fw-semibold">Reason for Cancellation (Optional):</label>
                        <textarea class="form-control" id="cancelReason" rows="3" 
                                  placeholder="Please provide a reason for cancellation..."></textarea>
                    </div>
                    <div class="alert alert-info">
                        <small>
                            <i class="fas fa-info-circle me-1"></i>
                            <strong>Note:</strong> Cancelled appointments can be rescheduled. 
                            A confirmation email will be sent to your registered email address.
                        </small>
                    </div>
                </div>
                <div class="modal-footer">
                    <button type="button" class="medi-btn medi-btn-outline" data-bs-dismiss="modal">
                        <i class="fas fa-times me-1"></i> Keep Appointment
                    </button>
                    <button type="button" class="medi-btn" style="background: #dc3545; color: white;" 
                            id="confirmCancelBtn" onclick="confirmCancelAppointment()">
                        <i class="fas fa-calendar-times me-1"></i> Cancel Appointment
                    </button>
                </div>
            </div>
        </div>
    </div>

    <!-- Prescription Modal with Fixed Signature Area -->
    <div class="modal fade" id="prescriptionModal" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered modal-xl">
            <div class="modal-content" id="prescriptionTemplate">
                <div class="modal-header border-bottom-0 no-print">
                    <h5 class="modal-title text-medi-primary">
                        <i class="fas fa-file-medical-alt me-2"></i>Patient Medical Record
                    </h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                </div>
                <div class="modal-body p-0">
                    <!-- Header -->
                    <div class="prescription-header" style="background: linear-gradient(135deg, var(--medi-primary), var(--medi-primary-dark)); color: white; padding: 25px 30px; border-radius: 8px 8px 0 0;">
                        <div class="row align-items-center">
                            <div class="col-md-2 text-center">
                                <div class="hospital-logo" style="background: white; width: 80px; height: 80px; border-radius: 50%; display: flex; align-items: center; justify-content: center; margin: 0 auto; box-shadow: 0 4px 8px rgba(0,0,0,0.2);">
                                    <i class="fas fa-hospital" style="font-size: 2rem; color: var(--medi-primary);"></i>
                                </div>
                            </div>
                            <div class="col-md-8 text-center">
                                <h2 class="mb-1" style="font-weight: 700; font-size: 1.8rem;" id="presHospitalName">MEDI CONNECT HOSPITAL</h2>
                                <p class="mb-0" style="font-size: 0.9rem; opacity: 0.9;">Compassionate Healthcare Solutions</p>
                            </div>
                            <div class="col-md-2 text-center">
                                <div class="rx-symbol" style="background: rgba(255,255,255,0.2); padding: 10px; border-radius: 8px;">
                                    <span style="font-size: 2rem; font-weight: bold;">Rx</span>
                                </div>
                            </div>
                        </div>
                    </div>

                    <!-- Prescription Body -->
                    <div class="prescription-body p-4" style="border: 2px solid var(--medi-primary); border-top: none; border-radius: 0 0 8px 8px;">
                        <div class="row mb-4">
                            <div class="col-md-6">
                                <div class="info-section" style="background: #e3f2fd; padding: 15px; border-radius: 6px; border-left: 4px solid #1a76d2;">
                                    <h5 style="color: #1a76d2; font-weight: 600; margin-bottom: 10px;">
                                        <i class="fas fa-user-injured me-2"></i>PATIENT INFORMATION
                                    </h5>
                                    <table class="table table-borderless table-sm mb-0">
                                        <tr><td style="width: 40%; font-weight: 600;">Name:</td><td id="presPatientName" style="font-weight: 500;">-</td></tr>
                                        <tr><td style="font-weight: 600;">Age:</td><td id="presPatientAge">-</td></tr>
                                        <tr><td style="font-weight: 600;">Gender:</td><td id="presPatientGender">-</td></tr>
                                        <tr><td style="font-weight: 600;">Contact:</td><td id="presPatientContact">-</td></tr>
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

                        <!-- Vital Signs Section -->
                        <div class="row mb-4">
                            <div class="col-12">
                                <div class="vitals-section" style="background: #fff8e1; padding: 20px; border-radius: 8px; border: 2px solid #ffa000;">
                                    <h5 style="color: #ff6f00; font-weight: 600; margin-bottom: 15px;">
                                        <i class="fas fa-heartbeat me-2"></i>VITAL SIGNS & MEASUREMENTS
                                    </h5>
                                    <div class="row">
                                        <div class="col-md-3 mb-3">
                                            <div class="vital-item text-center p-3" style="background: white; border-radius: 8px; border-left: 4px solid #4caf50;">
                                                <div class="vital-icon mb-2"><i class="fas fa-user fa-2x text-success"></i></div>
                                                <h6 class="mb-1">Age</h6>
                                                <div class="vital-value" id="vitalAge" style="font-size: 1.2rem; font-weight: 600;">-</div>
                                                <small class="text-muted">Years</small>
                                            </div>
                                        </div>
                                        <div class="col-md-3 mb-3">
                                            <div class="vital-item text-center p-3" style="background: white; border-radius: 8px; border-left: 4px solid #2196f3;">
                                                <div class="vital-icon mb-2"><i class="fas fa-weight fa-2x text-primary"></i></div>
                                                <h6 class="mb-1">Weight</h6>
                                                <div class="vital-value" id="vitalWeight" style="font-size: 1.2rem; font-weight: 600;">-</div>
                                                <small class="text-muted">kg</small>
                                            </div>
                                        </div>
                                        <div class="col-md-3 mb-3">
                                            <div class="vital-item text-center p-3" style="background: white; border-radius: 8px; border-left: 4px solid #9c27b0;">
                                                <div class="vital-icon mb-2"><i class="fas fa-ruler-vertical fa-2x text-purple"></i></div>
                                                <h6 class="mb-1">Height</h6>
                                                <div class="vital-value" id="vitalHeight" style="font-size: 1.2rem; font-weight: 600;">-</div>
                                                <small class="text-muted">cm</small>
                                            </div>
                                        </div>
                                        <div class="col-md-3 mb-3">
                                            <div class="vital-item text-center p-3" style="background: white; border-radius: 8px; border-left: 4px solid #ff9800;">
                                                <div class="vital-icon mb-2"><i class="fas fa-calculator fa-2x text-warning"></i></div>
                                                <h6 class="mb-1">BMI</h6>
                                                <div class="vital-value" id="vitalBMI" style="font-size: 1.2rem; font-weight: 600;">-</div>
                                                <small class="text-muted" id="vitalBMICategory">-</small>
                                            </div>
                                        </div>
                                    </div>
                                    <div class="row mt-3">
                                        <div class="col-md-6 mb-3">
                                            <div class="vital-item text-center p-3" style="background: #ffebee; border-radius: 6px;">
                                                <h6 class="mb-1">Blood Pressure</h6>
                                                <div class="vital-value" id="vitalBP" style="font-size: 1.2rem; font-weight: 600; color: #d32f2f;">-</div>
                                                <small class="text-muted">mmHg</small>
                                            </div>
                                        </div>
                                        <div class="col-md-6 mb-3">
                                            <div class="vital-item text-center p-3" style="background: #e0f2f1; border-radius: 6px;">
                                                <h6 class="mb-1">Blood Sugar</h6>
                                                <div class="vital-value" id="vitalSugar" style="font-size: 1.2rem; font-weight: 600; color: #00796b;">-</div>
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
                                <div class="prescription-meta" style="background: #fff3e0; padding: 12px; border-radius: 6px; text-align: center; border: 1px dashed #ff9800;">
                                    <div class="row">
                                        <div class="col-md-3"><strong style="color: #ff9800;">Date Issued:</strong><br><span id="presDate" style="font-weight: 500;">-</span></div>
                                        <div class="col-md-3"><strong style="color: #ff9800;">Prescription ID:</strong><br><span id="prescriptionId" style="font-weight: 500;">-</span></div>
                                        <div class="col-md-3"><strong style="color: #ff9800;">Valid Until:</strong><br><span id="validUntil" style="font-weight: 500;">-</span></div>
                                        <div class="col-md-3"><strong style="color: #ff9800;">Appointment ID:</strong><br><span id="presAppointmentId" style="font-weight: 500;">-</span></div>
                                    </div>
                                </div>
                            </div>
                        </div>

                        <!-- Prescription Content -->
                        <div class="prescription-content mb-4">
                            <div class="section-header" style="background: #1a76d2; color: white; padding: 10px 15px; border-radius: 6px 6px 0 0;">
                                <h5 class="mb-0"><i class="fas fa-prescription me-2"></i>MEDICAL PRESCRIPTION</h5>
                            </div>
                            <div class="prescription-text" style="border: 2px solid #1a76d2; border-top: none; padding: 20px; min-height: 200px; background: #fafafa; border-radius: 0 0 6px 6px;">
                                <pre id="prescriptionText" style="white-space: pre-wrap; font-family: 'Courier New', monospace; font-size: 1rem; line-height: 1.6; margin: 0;"></pre>
                            </div>
                        </div>

                        <!-- Instructions & Signature - FIXED SIGNATURE AREA -->
                        <div class="row">
                            <div class="col-md-8">
                                <div class="instructions" style="background: #e8f5e8; padding: 15px; border-radius: 6px; border-left: 4px solid #4caf50;">
                                    <h6 style="color: #2e7d32; font-weight: 600; margin-bottom: 10px;">
                                        <i class="fas fa-exclamation-circle me-2"></i>IMPORTANT INSTRUCTIONS
                                    </h6>
                                    <ul class="mb-0" style="padding-left: 20px; font-size: 0.9rem;">
                                        <li>Take medication as directed by your physician</li>
                                        <li>Do not share prescription with others</li>
                                        <li>Store in a cool, dry place away from children</li>
                                        <li>Contact your doctor if side effects occur</li>
                                        <li>Follow up as scheduled with your healthcare provider</li>
                                    </ul>
                                </div>
                            </div>
                            <div class="col-md-4">
                                <div class="signature-area text-center" style="background: #fef9e6; padding: 15px; border: 2px dashed #1a76d2; border-radius: 12px;">
                                    <div style="margin-bottom: 10px;">
                                        <svg width="200" height="60" style="margin-bottom: 5px;">
                                            <path id="doctorSignaturePath" d="M10,35 Q40,25 70,35 T130,35 T190,35" stroke="#1a76d2" stroke-width="2" fill="none" stroke-dasharray="5 3"/>
                                            <text id="doctorSignatureText" x="15" y="45" font-family="'Brush Script MT', cursive" font-size="26" fill="#1a76d2" font-weight="500">Dr. </text>
                                        </svg>
                                    </div>
                                    <hr style="margin: 8px 0; border-top: 1px solid #1a76d2;">
                                    <p class="mb-0" style="font-size: 0.9rem; font-weight: 700; color: #1a76d2;" id="signatureDoctorName">-</p>
                                    <p class="mb-0" style="font-size: 0.75rem; color: #666;">Licensed Physician</p>
                                    <p class="mb-0" style="font-size: 0.7rem; color: #888;" id="signatureDoctorSpecialty">-</p>
                                </div>
                            </div>
                        </div>
                    </div>

                    <!-- Footer -->
                    <div class="prescription-footer text-center py-3" style="background: #f5f5f5; border-top: 2px solid #1a76d2; border-radius: 0 0 8px 8px;">
                        <p class="mb-0" style="font-size: 0.8rem; color: #666;">
                            <i class="fas fa-shield-alt me-1"></i>
                            This is an electronically generated medical record. No physical signature required.
                            <br>
                            <strong>For medical emergencies, call 911 immediately.</strong>
                        </p>
                    </div>
                </div>
                <div class="modal-footer border-top-0 no-print">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">
                        <i class="fas fa-times me-1"></i> Close
                    </button>
                    <button type="button" class="btn btn-success" onclick="printPrescription()">
                        <i class="fas fa-print me-1"></i> Print Record
                    </button>
                    <button type="button" class="btn btn-primary" id="downloadPdfBtn" onclick="downloadPrescriptionPDF()">
                        <i class="fas fa-download me-1"></i> Download PDF
                    </button>
                </div>
            </div>
        </div>
    </div>

    <!-- JavaScript Libraries -->
    <script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/js/bootstrap.bundle.min.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/fullcalendar@6.1.8/index.global.min.js"></script>
    <script src="https://cdnjs.cloudflare.com/ajax/libs/html2canvas/1.4.1/html2canvas.min.js"></script>
    <script src="https://cdnjs.cloudflare.com/ajax/libs/jspdf/2.5.1/jspdf.umd.min.js"></script>

    <script>
    let currentEvent = null;
    let calendar;
    let currentAppointmentDetails = null;
    let isCancelling = false;

    document.addEventListener('DOMContentLoaded', function() {
        const events = <%= eventsJson %>;
        
        calendar = new FullCalendar.Calendar(document.getElementById('calendar'), {
            initialView: 'dayGridMonth',
            headerToolbar: {
                left: 'prev,next today',
                center: 'title',
                right: 'dayGridMonth,timeGridWeek,timeGridDay'
            },
            events: events,
            eventClick: function(info) {
                showAppointmentDetails(info.event);
            },
            eventDidMount: function(info) {
                info.el.addEventListener('mouseenter', function() {
                    this.style.transform = 'translateX(3px)';
                    this.style.boxShadow = '0 4px 8px rgba(0,0,0,0.15)';
                });
                info.el.addEventListener('mouseleave', function() {
                    this.style.transform = 'translateX(0)';
                    this.style.boxShadow = '0 2px 4px rgba(0,0,0,0.1)';
                });
            }
        });
        calendar.render();
        calculateStatistics(events);
    });

    function isPastAppointment(appointmentDate) {
        const today = new Date();
        today.setHours(0, 0, 0, 0);
        const appointmentDateObj = new Date(appointmentDate);
        appointmentDateObj.setHours(0, 0, 0, 0);
        return appointmentDateObj < today;
    }

    function showAppointmentDetails(event) {
        const props = event.extendedProps;
        const date = new Date(event.start);
        const formattedDate = date.toLocaleDateString('en-US', { 
            weekday: 'long', 
            year: 'numeric', 
            month: 'long', 
            day: 'numeric' 
        });

        document.getElementById('modalDoctor').textContent = 'Dr. ' + props.doctorName;
        document.getElementById('modalSpecialty').textContent = props.specialization;
        document.getElementById('modalHospital').textContent = props.hospitalName;
        document.getElementById('modalDate').textContent = formattedDate;
        
        const statusElement = document.getElementById('modalStatus');
        statusElement.textContent = props.status;
        statusElement.className = 'medi-status-badge ';
        
        if (props.status === 'pending') statusElement.classList.add('medi-status-pending');
        else if (props.status === 'confirmed') statusElement.classList.add('medi-status-confirmed');
        else if (props.status === 'completed') statusElement.classList.add('medi-status-completed');
        else if (props.status === 'cancelled') statusElement.classList.add('medi-status-cancelled');

        document.getElementById("appointmentModal").setAttribute("data-appointment-id", event.id);
        currentEvent = event;
        
        currentAppointmentDetails = {
            id: event.id,
            doctorName: props.doctorName,
            appointmentDate: formattedDate,
            status: props.status,
            rawDate: event.start,
            event: event
        };
        
        const isPast = isPastAppointment(event.start);
        const cancelBtn = document.getElementById('cancelAppointmentBtn');
        const joinVideoBtn = document.getElementById('joinVideoCallBtn');
        
        if (props.status === 'cancelled' || props.status === 'completed' || isPast) {
            cancelBtn.style.display = 'none';
        } else {
            cancelBtn.style.display = 'inline-block';
            cancelBtn.disabled = false;
            cancelBtn.innerHTML = '<i class="fas fa-calendar-times me-1"></i> Cancel Appointment';
            cancelBtn.onclick = null;
            cancelBtn.onclick = function(e) {
                e.preventDefault();
                e.stopPropagation();
                showCancelConfirmation();
            };
        }
        
        if (props.status === 'cancelled' || props.status === 'completed' || isPast) {
            joinVideoBtn.style.display = 'none';
        } else {
            joinVideoBtn.style.display = 'inline-block';
            joinVideoBtn.onclick = function() {
                const appointmentId = document.getElementById("appointmentModal").getAttribute("data-appointment-id");
                if (!appointmentId) {
                    showToast('Error', 'Appointment not loaded.', 'error');
                    return;
                }
                const originalText = joinVideoBtn.innerHTML;
                joinVideoBtn.innerHTML = '<span class="spinner-border spinner-border-sm me-1"></span> Loading...';
                joinVideoBtn.disabled = true;
                $.ajax({
                    url: "GetMeetingRoomServlet",
                    type: "GET",
                    data: { appointment_id: appointmentId },
                    dataType: "json",
                    timeout: 5000,
                    success: function(response) {
                        if (response.status === "not_found") {
                            showToast('Info', 'Doctor has not started the consultation yet.', 'info');
                            joinVideoBtn.innerHTML = originalText;
                            joinVideoBtn.disabled = false;
                            return;
                        }
                        if (response.status === "error") {
                            showToast('Error', 'Error fetching meeting room.', 'error');
                            joinVideoBtn.innerHTML = originalText;
                            joinVideoBtn.disabled = false;
                            return;
                        }
                        if (response.status === "success") {
                            window.location.href = "video-call.jsp?room=" + response.room_id;
                        }
                    },
                    error: function() {
                        showToast('Error', 'Server error occurred.', 'error');
                        joinVideoBtn.innerHTML = originalText;
                        joinVideoBtn.disabled = false;
                    }
                });
            };
        }

        const modal = new bootstrap.Modal(document.getElementById('appointmentModal'));
        modal.show();
    }

    function calculateStatistics(events) {
        const today = new Date().toISOString().split('T')[0];
        let total = events.length;
        let upcoming = 0;
        let pending = 0;
        let completed = 0;

        events.forEach(event => {
            const eventDate = new Date(event.start).toISOString().split('T')[0];
            const status = event.extendedProps.status;
            if (eventDate >= today && status !== 'cancelled') upcoming++;
            if (status === 'pending') pending++;
            if (status === 'completed') completed++;
        });

        animateCount('totalAppointments', total);
        animateCount('upcomingAppointments', upcoming);
        animateCount('pendingAppointments', pending);
        animateCount('completedAppointments', completed);
        
        setTimeout(() => {
            updateProgressBar('totalProgress', total > 0 ? 100 : 0);
            updateProgressBar('upcomingProgress', total > 0 ? (upcoming / total) * 100 : 0);
            updateProgressBar('pendingProgress', total > 0 ? (pending / total) * 100 : 0);
            updateProgressBar('completedProgress', total > 0 ? (completed / total) * 100 : 0);
        }, 500);
    }

    function animateCount(elementId, finalValue) {
        let current = 0;
        const increment = finalValue / 20;
        const element = document.getElementById(elementId);
        if (!element) return;
        const timer = setInterval(() => {
            current += increment;
            if (current >= finalValue) {
                element.textContent = finalValue;
                clearInterval(timer);
            } else {
                element.textContent = Math.floor(current);
            }
        }, 30);
    }

    function updateProgressBar(elementId, percentage) {
        const progressBar = document.getElementById(elementId);
        if (progressBar) {
            setTimeout(() => {
                progressBar.style.width = percentage + '%';
            }, 100);
        }
    }

    function switchView(viewName) {
        if (calendar) {
            calendar.changeView(viewName);
            document.querySelectorAll('.calendar-view-btn').forEach(btn => {
                btn.classList.remove('active');
            });
            if (event && event.target) {
                event.target.classList.add('active');
            }
        }
    }

    function showCancelConfirmation() {
        if (!currentAppointmentDetails) {
            showToast('Error', 'No appointment selected.', 'error');
            return;
        }
        
        if (isPastAppointment(currentAppointmentDetails.rawDate)) {
            showToast('Warning', 'Cannot cancel past appointments.', 'warning');
            return;
        }
        
        if (currentAppointmentDetails.status === 'cancelled' || currentAppointmentDetails.status === 'completed') {
            showToast('Warning', 'This appointment cannot be cancelled.', 'warning');
            return;
        }
        
        const appointmentModal = bootstrap.Modal.getInstance(document.getElementById('appointmentModal'));
        if (appointmentModal) appointmentModal.hide();
        
        document.getElementById('cancelReason').value = '';
        const confirmBtn = document.getElementById('confirmCancelBtn');
        confirmBtn.disabled = false;
        confirmBtn.innerHTML = '<i class="fas fa-calendar-times me-1"></i> Cancel Appointment';
        confirmBtn.onclick = null;
        confirmBtn.onclick = function() {
            confirmCancelAppointment();
        };
        
        const cancelModal = new bootstrap.Modal(document.getElementById('cancelAppointmentModal'));
        cancelModal.show();
    }

    function goToVideoCall() {
        if (currentEvent) {
            const appointmentId = document.getElementById("appointmentModal").getAttribute("data-appointment-id");
            if (!appointmentId) {
                showToast('Error', 'Appointment not loaded.', 'error');
                return;
            }
            const joinBtn = document.getElementById('joinVideoCallBtn');
            const originalText = joinBtn.innerHTML;
            joinBtn.innerHTML = '<span class="spinner-border spinner-border-sm me-1"></span> Loading...';
            joinBtn.disabled = true;
            $.ajax({
                url: "GetMeetingRoomServlet",
                type: "GET",
                data: { appointment_id: appointmentId },
                dataType: "json",
                timeout: 5000,
                success: function(response) {
                    if (response.status === "not_found") {
                        showToast('Info', 'Doctor has not started the consultation yet.', 'info');
                        joinBtn.innerHTML = originalText;
                        joinBtn.disabled = false;
                        return;
                    }
                    if (response.status === "error") {
                        showToast('Error', 'Error fetching meeting room.', 'error');
                        joinBtn.innerHTML = originalText;
                        joinBtn.disabled = false;
                        return;
                    }
                    if (response.status === "success") {
                        window.location.href = "video-call.jsp?room=" + response.room_id;
                    }
                },
                error: function() {
                    showToast('Error', 'Server error occurred.', 'error');
                    joinBtn.innerHTML = originalText;
                    joinBtn.disabled = false;
                }
            });
        }
    }

    function confirmCancelAppointment() {
        if (isCancelling) {
            showToast('Info', 'Cancellation already in progress...', 'info');
            return;
        }
        
        if (!currentAppointmentDetails) {
            showToast('Error', 'No appointment selected.', 'error');
            return;
        }
        
        const cancelReason = document.getElementById('cancelReason').value;
        const appointmentId = currentAppointmentDetails.id;
        const confirmBtn = document.getElementById('confirmCancelBtn');
        
        isCancelling = true;
        const originalText = confirmBtn.innerHTML;
        confirmBtn.innerHTML = '<span class="spinner-border spinner-border-sm me-2"></span> Cancelling...';
        confirmBtn.disabled = true;
        
        const cancelModal = bootstrap.Modal.getInstance(document.getElementById('cancelAppointmentModal'));
        if (cancelModal) cancelModal.hide();
        
        $.ajax({
            url: 'CancelAppointmentServlet',
            type: 'POST',
            data: {
                appointment_id: appointmentId,
                cancel_reason: cancelReason,
                doctor_name: currentAppointmentDetails.doctorName,
                appointment_date: currentAppointmentDetails.appointmentDate,
                patient_name: '<%= patientName %>'
            },
            dataType: 'json',
            timeout: 8000,
            success: function(response) {
                isCancelling = false;
                if (response.success) {
                    updateAppointmentAsCancelled(appointmentId);
                    showToast('Success', 'Appointment cancelled successfully!', 'success');
                } else {
                    showToast('Error', response.message || 'Failed to cancel appointment.', 'error');
                    confirmBtn.innerHTML = originalText;
                    confirmBtn.disabled = false;
                }
            },
            error: function(xhr, status, error) {
                isCancelling = false;
                console.error('Cancel error:', status, error);
                if (confirm('Server error. Cancel locally? (Will update on refresh)')) {
                    updateAppointmentAsCancelled(appointmentId);
                    showToast('Success', 'Appointment cancelled locally.', 'success');
                } else {
                    showToast('Error', 'Cancellation failed. Please try again.', 'error');
                }
                confirmBtn.innerHTML = originalText;
                confirmBtn.disabled = false;
            }
        });
    }
    
    function updateAppointmentAsCancelled(appointmentId) {
        if (calendar) {
            const events = calendar.getEvents();
            const targetEvent = events.find(e => e.id == appointmentId);
            if (targetEvent) {
                targetEvent.setProp('backgroundColor', '#dc3545');
                targetEvent.setProp('borderColor', '#dc3545');
                targetEvent.setExtendedProp('status', 'cancelled');
                const newTitle = targetEvent.title.replace(/\([^)]*\)/, '(cancelled)');
                targetEvent.setProp('title', newTitle);
            }
            setTimeout(() => {
                const updatedEvents = calendar.getEvents();
                calculateStatistics(updatedEvents);
            }, 100);
        }
        currentAppointmentDetails = null;
        currentEvent = null;
    }

    // Fixed Toast function with proper HTML injection
    function showToast(title, message, type) {
        // Remove existing toasts
        const existingToasts = document.querySelectorAll('.custom-toast');
        existingToasts.forEach(toast => toast.remove());
        
        const toastId = 'toast-' + Date.now();
        let bgColor, icon;
        
        switch(type) {
            case 'success':
                bgColor = '#28a745';
                icon = 'fa-check-circle';
                break;
            case 'error':
                bgColor = '#dc3545';
                icon = 'fa-exclamation-circle';
                break;
            case 'warning':
                bgColor = '#ffc107';
                icon = 'fa-exclamation-triangle';
                break;
            default:
                bgColor = '#17a2b8';
                icon = 'fa-info-circle';
        }
        
        const toastHTML = '<div id="' + toastId + '" class="custom-toast" style="position: fixed; bottom: 20px; right: 20px; z-index: 99999; min-width: 280px; max-width: 350px; background: white; border-radius: 8px; box-shadow: 0 4px 12px rgba(0,0,0,0.15); animation: slideInToast 0.3s ease-out; overflow: hidden;">' +
            '<div style="background: ' + bgColor + '; padding: 12px 15px; color: white; display: flex; align-items: center; justify-content: space-between;">' +
                '<div style="display: flex; align-items: center; gap: 10px;">' +
                    '<i class="fas ' + icon + '" style="font-size: 18px;"></i>' +
                    '<strong style="font-size: 14px;">' + title + '</strong>' +
                '</div>' +
                '<button onclick="this.closest(\'.custom-toast\').remove()" style="background: none; border: none; color: white; font-size: 18px; cursor: pointer;">&times;</button>' +
            '</div>' +
            '<div style="padding: 12px 15px; font-size: 13px; color: #333;">' + message + '</div>' +
        '</div>';
        
        document.body.insertAdjacentHTML('beforeend', toastHTML);
        
        // Auto remove after 3 seconds
        setTimeout(function() {
            const toastElement = document.getElementById(toastId);
            if (toastElement) {
                toastElement.style.opacity = '0';
                toastElement.style.transition = 'opacity 0.3s';
                setTimeout(function() {
                    if (toastElement) toastElement.remove();
                }, 300);
            }
        }, 3000);
    }

    // Add CSS for toast animation
    const toastStyle = document.createElement('style');
    toastStyle.textContent = `
        @keyframes slideInToast {
            from { transform: translateX(100%); opacity: 0; }
            to { transform: translateX(0); opacity: 1; }
        }
        .custom-toast {
            transition: opacity 0.3s ease;
        }
    `;
    document.head.appendChild(toastStyle);

    // Meeting Alert System
    $(document).ready(function () {
        function checkLiveMeeting() {
            $.ajax({
                url: "CheckLiveMeetingServlet",
                type: "GET",
                dataType: "json",
                timeout: 5000,
                success: function(res) {
                    if (res.status === "live") {
                        $("#meetingAlert").addClass("show");
                        $("#meetingAlert").attr("data-room-id", res.room);
                        $("#joinNowBtn").off().on("click", function () {
                            window.location.href = "video-call.jsp?room=" + res.room;
                        });
                    } else {
                        $("#meetingAlert").removeClass("show");
                    }
                }
            });
        }

        $("#closeBtn").on("click", function () {
            $("#meetingAlert").removeClass("show");
        });

        $("#dismissBtn").on("click", function () {
            $("#meetingAlert").removeClass("show");
            const roomId = $("#meetingAlert").attr("data-room-id");
            if (roomId) {
                $.ajax({
                    url: "UpdateMeetingStatusServlet",
                    type: "POST",
                    data: { room_id: roomId, status: "user_rejected" }
                });
            }
        });

        setInterval(checkLiveMeeting, 20000);
        checkLiveMeeting();
    });

    // Prescription functions
    function viewPrescription() {
        if (currentEvent) showPrescriptionModal(currentEvent);
    }

    function showPrescriptionModal(event) {
        const props = event.extendedProps;

        function safeSetText(elementId, text) {
            const element = document.getElementById(elementId);
            if (element) element.textContent = text || '-';
        }

        safeSetText('presHospitalName', props.hospitalName || 'MEDICAL CENTER HOSPITAL');
        safeSetText('presPatientName', '<%= patientName %>');
        safeSetText('presAppointmentId', '#' + event.id);
        safeSetText('presDoctorName', props.doctorName || 'Not specified');
        safeSetText('presDoctorSpecialty', props.specialization || 'General Physician');
        safeSetText('presDoctorLicense', 'MD-' + (props.doctorId || '0000'));
        
        const signatureText = document.getElementById('doctorSignatureText');
        if (signatureText) {
            signatureText.textContent = 'Dr. ' + (props.doctorName || '');
        }
        safeSetText('signatureDoctorName', 'Dr. ' + (props.doctorName || 'Physician'));
        safeSetText('signatureDoctorSpecialty', props.specialization || 'General Medicine');
        
        const presId = 'RX-' + event.id + '-' + new Date().getTime();
        safeSetText('prescriptionId', presId);

        const appointmentDate = new Date(event.start);
        safeSetText('presDate', appointmentDate.toLocaleDateString());
        const validUntil = new Date(appointmentDate);
        validUntil.setDate(validUntil.getDate() + 30);
        safeSetText('validUntil', validUntil.toLocaleDateString());

        const prescriptionText = props.prescription || "No prescription details available.\n\nPlease consult with the doctor for medication instructions.";
        safeSetText('prescriptionText', prescriptionText);

        populateVitalSigns(props);

        const modal = new bootstrap.Modal(document.getElementById('prescriptionModal'));
        modal.show();
    }

    function populateVitalSigns(props) {
        function safeSetText(elementId, text) {
            const element = document.getElementById(elementId);
            if (element) element.textContent = text || '-';
        }

        safeSetText('presPatientAge', props.vitalAge || '-');
        safeSetText('presPatientGender', 'Not specified');
        safeSetText('presPatientContact', props.patientEmail || 'N/A');
        safeSetText('vitalAge', props.vitalAge || '-');
        safeSetText('vitalWeight', props.weight || '-');
        safeSetText('vitalHeight', props.height || '-');
        safeSetText('vitalBMI', props.bmi || '-');
        safeSetText('vitalBMICategory', props.bmiCategory || '-');
        safeSetText('vitalBP', props.bloodPressure || '-');
        safeSetText('vitalSugar', props.bloodSugar || '-');
    }

    function printPrescription() {
        const printContents = document.getElementById('prescriptionTemplate').innerHTML;
        const originalContents = document.body.innerHTML;
        document.body.innerHTML = printContents;
        window.print();
        document.body.innerHTML = originalContents;
        location.reload();
    }
    
    // SIMPLE WORKING PDF DOWNLOAD FUNCTION
    async function downloadPrescriptionPDF() {
        const modalContent = document.getElementById('prescriptionTemplate');
        
        showToast('Info', 'Generating PDF, please wait...', 'info');
        
        try {
            // Capture the content
            const canvas = await html2canvas(modalContent, {
                scale: 2,
                backgroundColor: '#ffffff',
                logging: false
            });
            
            // Create PDF
            const { jsPDF } = window.jspdf;
            const imgData = canvas.toDataURL('image/png');
            const pdf = new jsPDF('p', 'mm', 'a4');
            
            const imgWidth = 190;
            const imgHeight = (canvas.height * imgWidth) / canvas.width;
            
            pdf.addImage(imgData, 'PNG', 10, 10, imgWidth, imgHeight);
            
            // Download
            let appointmentId = document.getElementById('presAppointmentId');
            let fileName = 'Prescription';
            if (appointmentId) {
                fileName = 'Prescription_' + appointmentId.textContent.replace('#', '');
            }
            const date = new Date().toISOString().slice(0, 10);
            pdf.save(fileName + '_' + date + '.pdf');
            
            showToast('Success', 'PDF downloaded successfully!', 'success');
            
        } catch (error) {
            console.error('PDF error:', error);
            showToast('Error', 'Failed to generate PDF. Please try again.', 'error');
        }
    }
</script>

    <!-- Meeting Alert -->
    <div class="medi-meeting-alert" id="meetingAlert">
        <div class="medi-meeting-header">
            <div class="meeting-title">
                <i class="fas fa-video me-2"></i>
                Live Consultation Started
            </div>
            <button class="btn-close btn-close-white" id="closeBtn"></button>
        </div>
        <div class="p-3">
            <div class="mb-2">
                <strong>Your doctor is waiting</strong>
                <div class="small">Join the video consultation now</div>
            </div>
            <div class="d-flex gap-2">
                <button class="medi-meeting-btn medi-meeting-btn-primary" id="dismissBtn">Dismiss</button>
                <button class="medi-meeting-btn medi-meeting-btn-secondary" id="joinNowBtn">
                    <i class="fas fa-play me-1"></i> Join Now
                </button>
            </div>
        </div>
    </div>

    <!-- Footer -->
    <footer class="medi-footer">
        <div class="container">
            <p class="mb-0">
                <i class="fas fa-heartbeat me-1" style="color: var(--medi-primary);"></i>
                &copy; 2023 CareSuite. Providing compassionate healthcare solutions.
            </p>
        </div>
    </footer>

    <!-- Loader Script -->
    <script>
        window.addEventListener("load", function() {
            const loader = document.getElementById("pageLoader");
            const typedText = document.querySelector('.typed-text');
            const text = "CareSuite❤️";
            let charIndex = 0;
            
            function typeWriter() {
                if (charIndex < text.length) {
                    typedText.textContent += text.charAt(charIndex);
                    charIndex++;
                    setTimeout(typeWriter, charIndex === 1 ? 300 : 150);
                }
            }
            
            setTimeout(typeWriter, 800);
            
            setTimeout(function() {
                loader.style.transition = 'all 0.5s ease';
                loader.style.opacity = '0';
                loader.style.transform = 'translateY(-20px)';
                setTimeout(() => {
                    loader.style.display = 'none';
                    loader.remove();
                }, 500);
            }, 3000);
        });
    </script>

    <!-- AI Floating Button -->
    <div id="aiFloatingBtn" title="AI Assistant">
        <i class="fas fa-robot"></i>
    </div>

    <div id="aiOptionsBox">
        <button onclick="openMedAIPage()">
            <i class="fas fa-comments"></i> Chat with MedAI
        </button>
        <button onclick="openMedicineFinder()">
            <i class="fas fa-pills"></i> Medicine Finder AI
        </button>
    </div>
    
    <script>
        document.getElementById("aiFloatingBtn").onclick = () => {
            const box = document.getElementById("aiOptionsBox");
            box.style.display = box.style.display === "block" ? "none" : "block";
        };
        
        function openMedAIPage() {
            window.location.href = "new.jsp";
        }
        
        function openMedicineFinder() {
            window.location.href = "drugAnalyzer.jsp";
        }
    </script>
</body>
</html>