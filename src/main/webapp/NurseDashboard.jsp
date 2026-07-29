<%@ page language="java" contentType="text/html; charset=UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ page import="javax.servlet.http.HttpSession" %>
<%@ page import="org.json.JSONArray" %>
<%@ page import="java.util.List" %>
<%@ page import="org.json.JSONObject" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="java.math.BigDecimal" %>




<%
if (session == null || session.getAttribute("user_id") == null || !"nurse".equals(session.getAttribute("role"))) {
    response.sendRedirect("login.jsp");
    return;
}

int userId = (int) session.getAttribute("user_id");
String nurseName = "";
int hospitalId = 0;
String hospitalName = "";
String eventsJson = "[]";
String errorMessage = null;

Connection con = null;
PreparedStatement psNurse = null;
PreparedStatement psAppointments = null;
PreparedStatement psStats = null;
ResultSet rsNurse = null;
ResultSet rsAppointments = null;
ResultSet rsStats = null;

try {
    Class.forName("com.mysql.cj.jdbc.Driver");
    con = DriverManager.getConnection(
    	    "jdbc:mysql://findmyflat-db-poc.mysql.database.azure.com:3306/mediconnect" +
    	    "?useSSL=true&requireSSL=true&verifyServerCertificate=false&allowPublicKeyRetrieval=true",
    	    "fmfadmin",
    	    "@Azure#2025Db!"
    	);


    // Get nurse info with hospital details
    psNurse = con.prepareStatement(
        "SELECT n.id, n.name, n.hospital_id, h.name AS hospital_name " +
        "FROM nurses n " +
        "JOIN hospitals h ON n.hospital_id = h.id " +
        "WHERE n.user_id=?"
    );
    psNurse.setInt(1, userId);
    rsNurse = psNurse.executeQuery();
    if (rsNurse.next()) {
        nurseName = rsNurse.getString("name");
        hospitalId = rsNurse.getInt("hospital_id");
        hospitalName = rsNurse.getString("hospital_name");
    }
    
    //get arrived patients
    PreparedStatement ps = con.prepareStatement("SELECT * FROM appointments WHERE patient_arrived = 1");
	ResultSet rs = ps.executeQuery();
	

    // Fetch all appointments for that hospital with enhanced details
	// Fetch all appointments for that hospital with enhanced details including vital signs
	psAppointments = con.prepareStatement(
    "SELECT " +
    "a.id, a.appointment_date, a.appointment_time, a.patient_arrived, a.status, " +

    /* unified patient name */
    "COALESCE(p.name, wp.patient_name) AS patient_name, " +

    "d.name AS doctor_name, d.specialization AS doctor_specialty, " +
    "h.name AS hospital_name, h.location AS hospital_address, " +

    "pr.prescription AS prescription_text, " +
    "COALESCE(pr.age, wp.age) AS age, " +
    "pr.weight, pr.height, pr.temperature, pr.pulse_rate, " +
    "pr.respiratory_rate, pr.blood_pressure, pr.sugar_level, pr.bmi, " +

    /* identify type */
    "CASE WHEN a.patient_id IS NULL THEN 'WALK-IN' ELSE 'REGISTERED' END AS patient_type " +

    "FROM appointments a " +

    /* REGISTERED */
    "LEFT JOIN patients p ON a.patient_id = p.id " +

    /* WALK-IN */
    "LEFT JOIN walkin_patients wp ON a.id = wp.appointment_id " +

    "JOIN doctors d ON a.doctor_id = d.id " +
    "JOIN hospitals h ON a.hospital_id = h.id " +
    "LEFT JOIN prescriptions pr ON a.id = pr.appointment_id " +

    "WHERE a.hospital_id = ? " +
    "AND a.appointment_date >= CURDATE() - INTERVAL 30 DAY " +

    "ORDER BY a.appointment_date DESC, a.appointment_time ASC"
);


	psAppointments.setInt(1, hospitalId);
	rsAppointments = psAppointments.executeQuery();

	JSONArray eventsArray = new JSONArray();
	while (rsAppointments.next()) {
	    JSONObject event = new JSONObject();
	    
	    String patientName = rsAppointments.getString("patient_name");
	    String doctorName = rsAppointments.getString("doctor_name");
	    String status = rsAppointments.getString("status");
	    String appointmentDate = rsAppointments.getDate("appointment_date").toString();
	    int appointmentId = rsAppointments.getInt("id");
	    
	    // Create event title
	    String title = patientName + " with Dr. " + doctorName;
	    
	    // Set color based on status
	    String color;
	    switch(status.toLowerCase()) {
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
	            color = "#F59E0B"; // yellow for pending
	    }
	    
	    // Combine date and time for full calendar
	    String startDateTime = appointmentDate;
	    
	    // Create extended properties with vital signs
	    JSONObject extendedProps = new JSONObject()
	        .put("patientName", patientName)
	        .put("doctorName", doctorName)
	        .put("specialty", rsAppointments.getString("doctor_specialty"))
	        .put("patientArrived", rsAppointments.getInt("patient_arrived"))
	        .put("status", status)
	        .put("hospitalName", rsAppointments.getString("hospital_name"))
	        .put("hospitalAddress", rsAppointments.getString("hospital_address"))
	        .put("prescription", rsAppointments.getString("prescription_text"));
	    
	    // Add vital signs data if available
	    if (rsAppointments.getObject("age") != null) {

    extendedProps
        .put("vitalAge", rsAppointments.getInt("age"))
        .put("weight", rsAppointments.getDouble("weight"))
        .put("height", rsAppointments.getDouble("height"))
        .put("bloodPressure", rsAppointments.getString("blood_pressure"))
        .put("bloodSugar", rsAppointments.getString("sugar_level"))
        .put("bmi", rsAppointments.getDouble("bmi"));

    // ✅ NEW VITALS (ADD THESE)
    BigDecimal temperature = rsAppointments.getBigDecimal("temperature");
    Integer pulseRate = rsAppointments.getInt("pulse_rate");
    if (rsAppointments.wasNull()) pulseRate = null;

    Integer respiratoryRate = rsAppointments.getInt("respiratory_rate");
    if (rsAppointments.wasNull()) respiratoryRate = null;

    extendedProps
        .put("temperature", temperature)
        .put("pulseRate", pulseRate)
        .put("respiratoryRate", respiratoryRate);

    // BMI category
    Double bmi = rsAppointments.getDouble("bmi");
    if (!rsAppointments.wasNull()) {
        String bmiCategory;
        if (bmi < 18.5) bmiCategory = "Underweight";
        else if (bmi < 25) bmiCategory = "Normal";
        else if (bmi < 30) bmiCategory = "Overweight";
        else bmiCategory = "Obese";
        extendedProps.put("bmiCategory", bmiCategory);
    }
}

	    
	    event.put("id", appointmentId);
	    event.put("title", title);
	    event.put("start", startDateTime);
	    event.put("backgroundColor", color);
	    event.put("borderColor", color);
	    event.put("textColor", "#FFFFFF");
	    event.put("extendedProps", extendedProps);
	    
	    eventsArray.put(event);
	}
	eventsJson = eventsArray.toString();

} catch (Exception e) {
    e.printStackTrace();
    errorMessage = "Error loading appointments: " + e.getMessage();
} finally {
    try { if (rsAppointments != null) rsAppointments.close(); } catch (Exception e) {}
    try { if (psAppointments != null) psAppointments.close(); } catch (Exception e) {}
    try { if (rsNurse != null) rsNurse.close(); } catch (Exception e) {}
    try { if (psNurse != null) psNurse.close(); } catch (Exception e) {}
    try { if (con != null) con.close(); } catch (Exception e) {}
}
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Nurse Dashboard | Healthcare Management System</title>
    
    <!-- Bootstrap CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/css/bootstrap.min.css" rel="stylesheet">
    <!-- Font Awesome -->
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <!-- FullCalendar -->
    <link href='https://cdn.jsdelivr.net/npm/fullcalendar@6.1.8/index.global.min.css' rel='stylesheet' />
    <!-- Custom CSS -->
    <style>
:root {
    --primary: #2e7d32; /* Deep green */
    --primary-light: #e8f5e9;
    --primary-dark: #1b5e20;
    --secondary: #4caf50; /* Light green */
    --accent: #8bc34a; /* Lime green */
    --success: #4caf50; /* Green */
    --warning: #ff9800; /* Orange */
    --danger: #f44336; /* Red */
    --light: #f8f9fa;
    --dark: #212529;
    --text: #333333;
    --text-muted: #6c757d;
    --border: #dee2e6;
    --shadow: 0 4px 6px rgba(46, 125, 50, 0.07);
    --shadow-lg: 0 10px 15px rgba(46, 125, 50, 0.1);
    --radius: 8px;
    --transition: all 0.3s ease;
}

body {
    font-family: 'Segoe UI', system-ui, -apple-system, sans-serif;
    background-color: #f5f7fa;
    color: var(--text);
    line-height: 1.6;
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
    border-radius:2px;
}

.sidebar-brand i {
    font-size: 2rem;
    color: #ffffff;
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
    border-left: 3px solid #ffffff;
}

.nav-link i {
    width: 20px;
    text-align: center;
    font-size: 1.1rem;
}

/* Main Content */
.main-content {
    margin-left: 260px;
    padding: 1.5rem;
    transition: var(--transition);
    background: #ffffff;
}

/* Header */
.dashboard-header {
    background: linear-gradient(135deg, #ffffff, #f8fff8);
    border-radius: var(--radius);
    box-shadow: var(--shadow);
    padding: 1.5rem;
    margin-bottom: 1.5rem;
    border-left: 5px solid var(--primary);
}

.dashboard-header h1 {
    color: var(--primary-dark);
    font-weight: 700;
}

.user-profile {
    display: flex;
    align-items: center;
    gap: 1rem;
    background: var(--primary-light);
    padding: 0.75rem 1.25rem;
    border-radius: var(--radius);
    border: 1px solid #c8e6c9;
}

.user-avatar {
    width: 50px;
    height: 50px;
    border-radius: 50%;
    background-color: var(--primary);
    display: flex;
    align-items: center;
    justify-content: center;
    color: white;
    font-size: 1.25rem;
}

/* Cards */
.card {
    border: none;
    border-radius: var(--radius);
    box-shadow: var(--shadow);
    transition: var(--transition);
    margin-bottom: 1.5rem;
    border-top: 3px solid var(--primary);
}

.card:hover {
    box-shadow: var(--shadow-lg);
    transform: translateY(-2px);
    border-top-color: var(--accent);
}

.card-header {
    background: linear-gradient(to right, #f8fff8, white);
    border-bottom: 2px solid var(--primary-light);
    padding: 1rem 1.5rem;
    font-weight: 600;
    color: var(--primary-dark);
    display: flex;
    align-items: center;
}

.card-header i {
    color: var(--primary);
}

/* Stats Cards */
.stats-grid {
    display: grid;
    grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
    gap: 1.5rem;
    margin-bottom: 1.5rem;
}

.stat-card {
    background: white;
    border-radius: var(--radius);
    padding: 1.5rem;
    box-shadow: var(--shadow);
    display: flex;
    align-items: center;
    gap: 1rem;
    transition: var(--transition);
    border-left: 4px solid var(--primary);
}

.stat-card:hover {
    transform: translateY(-3px);
    box-shadow: var(--shadow-lg);
    border-left-color: var(--accent);
}

.stat-icon {
    width: 60px;
    height: 60px;
    border-radius: 50%;
    display: flex;
    align-items: center;
    justify-content: center;
    font-size: 1.5rem;
}

.stat-icon.primary {
    background-color: rgba(46, 125, 50, 0.1);
    color: var(--primary);
}

.stat-icon.success {
    background-color: rgba(76, 175, 80, 0.1);
    color: var(--success);
}

.stat-icon.warning {
    background-color: rgba(255, 152, 0, 0.1);
    color: var(--warning);
}

.stat-icon.danger {
    background-color: rgba(244, 67, 54, 0.1);
    color: var(--danger);
}

.stat-content h3 {
    margin: 0;
    font-size: 1.75rem;
    font-weight: 700;
    color: var(--primary-dark);
}

.stat-content p {
    margin: 0;
    color: var(--text-muted);
    font-size: 0.875rem;
}

/* Calendar */
.calendar-container {
    background: white;
    border-radius: var(--radius);
    box-shadow: var(--shadow);
    padding: 1.5rem;
    margin-bottom: 1.5rem;
    border: 1px solid var(--primary-light);
}

/* Appointment List */
.appointment-item {
    display: flex;
    align-items: center;
    padding: 1rem;
    border-bottom: 1px solid var(--border);
    transition: var(--transition);
    background: #f8fff8;
    margin: 0.25rem;
    border-radius: 6px;
}

.appointment-item:hover {
    background-color: var(--primary-light);
    transform: translateX(3px);
}

.appointment-time {
    background-color: var(--primary);
    color: white;
    padding: 0.75rem;
    border-radius: var(--radius);
    text-align: center;
    min-width: 90px;
    margin-right: 1rem;
    font-weight: 600;
}

.appointment-time .time {
    font-weight: 700;
    font-size: 1.1rem;
}

.appointment-time .date {
    font-size: 0.8rem;
    opacity: 0.9;
}

.appointment-details h6 {
    margin: 0 0 0.25rem 0;
    font-weight: 600;
    color: var(--primary-dark);
}

/* Appointment Status */
.appointment-status {
    display: inline-block;
    padding: 0.35rem 1rem;
    border-radius: 20px;
    font-size: 0.75rem;
    font-weight: 600;
    text-transform: uppercase;
}

.status-confirmed {
    background-color: #e8f5e9;
    color: var(--success);
    border: 1px solid #c8e6c9;
}

.status-pending {
    background-color: #fff3e0;
    color: #f57c00;
    border: 1px solid #ffcc80;
}

.status-completed {
    background-color: #e3f2fd;
    color: #1976d2;
    border: 1px solid #90caf9;
}

.status-cancelled {
    background-color: #ffebee;
    color: var(--danger);
    border: 1px solid #ffcdd2;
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

.btn-secondary {
    background: #6c757d;
    border: none;
    padding: 0.75rem 1.5rem;
    border-radius: var(--radius);
    font-weight: 500;
    transition: var(--transition);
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

/* Forms */
.form-control, .form-select {
    border-radius: var(--radius);
    padding: 0.75rem;
    border: 1px solid #c8e6c9;
    transition: var(--transition);
}

.form-control:focus, .form-select:focus {
    border-color: var(--primary);
    box-shadow: 0 0 0 0.2rem rgba(46, 125, 50, 0.15);
}

/* FullCalendar Customization */
.fc {
    font-family: 'Segoe UI', system-ui, -apple-system, sans-serif;
}

.fc-toolbar-title {
    font-weight: 600;
    color: var(--primary-dark);
}

.fc-button-primary {
    background-color: var(--primary) !important;
    border-color: var(--primary) !important;
}

.fc-button-primary:hover {
    background-color: var(--primary-dark) !important;
    border-color: var(--primary-dark) !important;
}

.fc-event {
    border-color: var(--primary) !important;
}

.fc-daygrid-day-number {
    color: var(--primary-dark);
}

/* Modals */
.modal-header {
    background: linear-gradient(to right, var(--primary-light), white);
    border-bottom: 2px solid var(--primary);
    color: var(--primary-dark);
}

.modal-title i {
    color: var(--primary);
}

/* Chat Widget */
#groupChatWidget {
    border-color: var(--primary);
    border-top: 3px solid var(--primary);
}

#chatHeader {
    background: linear-gradient(135deg, var(--primary), var(--primary-dark));
    color: white;
}

.chat-control-btn {
    background: rgba(255, 255, 255, 0.2);
    border: none;
    color: white;
    transition: var(--transition);
}

.chat-control-btn:hover {
    background: rgba(255, 255, 255, 0.3);
    transform: scale(1.1);
}

.connection-status {
    background: var(--success);
    color: white;
}

.connection-status.disconnected {
    background: var(--danger);
}

#chatBody > div:not(.my-message) {
    background: white;
    border: 1px solid #e8f5e9;
    border-left: 3px solid var(--primary);
}

#chatBody > div.my-message {
    background: linear-gradient(135deg, var(--primary), var(--primary-dark));
    color: white;
    border-right: 3px solid var(--accent);
}

#chatSendBtn {
    background: linear-gradient(135deg, var(--primary), var(--primary-dark));
    color: white;
    border: none;
    border-radius: var(--radius);
    padding: 8px 20px;
    font-weight: 600;
    transition: var(--transition);
}

#chatSendBtn:hover {
    background: linear-gradient(135deg, var(--primary-dark), #155c1a);
    transform: translateY(-1px);
}

/* Responsive */
@media (max-width: 992px) {
    .sidebar {
        width: 80px;
    }
    
    .sidebar .nav-text {
        display: none;
    }
    
    .main-content {
        margin-left: 80px;
    }
    
    .sidebar-header .brand-text {
        display: none;
    }
}

@media (max-width: 768px) {
    .sidebar {
        width: 0;
        overflow: hidden;
    }
    
    .main-content {
        margin-left: 0;
    }
    
    .stats-grid {
        grid-template-columns: 1fr;
    }
    
    .dashboard-header {
        flex-direction: column;
        text-align: center;
    }
    
    .user-profile {
        margin-top: 1rem;
        justify-content: center;
    }
}

/* Print styles */
@media print {
    .no-print {
        display: none !important;
    }
    
    .sidebar {
        display: none;
    }
    
    .main-content {
        margin-left: 0;
        padding: 0;
    }
    
    .card {
        box-shadow: none;
        border: 1px solid #ddd;
    }
}

/* Animations */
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

/* Custom scrollbar */
::-webkit-scrollbar {
    width: 8px;
    height: 8px;
}

::-webkit-scrollbar-track {
    background: #f1f1f1;
    border-radius: 4px;
}

::-webkit-scrollbar-thumb {
    background: var(--primary);
    border-radius: 4px;
}

::-webkit-scrollbar-thumb:hover {
    background: var(--primary-dark);
}

/* Badges and Labels */
.badge-success {
    background-color: var(--success) !important;
}

.badge-primary {
    background-color: var(--primary) !important;
}

.badge-warning {
    background-color: var(--warning) !important;
}

.badge-danger {
    background-color: var(--danger) !important;
}

/* Tables */
.table {
    border-color: var(--border);
}

.table thead th {
    background-color: var(--primary-light);
    color: var(--primary-dark);
    border-bottom: 2px solid var(--primary);
    font-weight: 600;
}

.table-hover tbody tr:hover {
    background-color: var(--primary-light);
}

/* Alerts */
.alert-success {
    background-color: #e8f5e9;
    border-color: #c8e6c9;
    color: var(--success);
}

.alert-info {
    background-color: #e3f2fd;
    border-color: #90caf9;
    color: #1976d2;
}

.alert-warning {
    background-color: #fff3e0;
    border-color: #ffcc80;
    color: #f57c00;
}

.alert-danger {
    background-color: #ffebee;
    border-color: #ffcdd2;
    color: var(--danger);
}

/* Tabs */
.nav-tabs .nav-link {
    color: var(--text-muted);
    border: none;
    border-bottom: 2px solid transparent;
}

.nav-tabs .nav-link.active {
    color: var(--primary);
    border-bottom: 2px solid var(--primary);
    background: transparent;
}

/* Progress bars */
.progress {
    background-color: var(--primary-light);
    border-radius: var(--radius);
}

.progress-bar {
    background-color: var(--primary);
    border-radius: var(--radius);
}

/* Pagination */
.page-link {
    color: var(--primary);
    border-color: var(--border);
}

.page-link:hover {
    background-color: var(--primary-light);
    color: var(--primary-dark);
    border-color: var(--primary);
}

.page-item.active .page-link {
    background-color: var(--primary);
    border-color: var(--primary);
}

/* Dropdowns */
.dropdown-menu {
    border: 1px solid var(--border);
    box-shadow: var(--shadow);
    border-radius: var(--radius);
}

.dropdown-item:focus, .dropdown-item:hover {
    background-color: var(--primary-light);
    color: var(--primary-dark);
}

.dropdown-divider {
    border-color: var(--border);
}

/* Tooltips */
.tooltip-inner {
    background-color: var(--primary-dark);
    border-radius: var(--radius);
}

.tooltip-arrow::before {
    border-top-color: var(--primary-dark) !important;
}

/* Popovers */
.popover {
    border: 1px solid var(--border);
    box-shadow: var(--shadow);
    border-radius: var(--radius);
}

.popover-header {
    background-color: var(--primary-light);
    color: var(--primary-dark);
    border-bottom: 1px solid var(--border);
}

/* Toasts */
.toast {
    border: 1px solid var(--border);
    box-shadow: var(--shadow);
    border-radius: var(--radius);
}

.toast-header {
    background-color: var(--primary-light);
    color: var(--primary-dark);
    border-bottom: 1px solid var(--border);
}

/* Breadcrumb */
.breadcrumb {
    background-color: var(--primary-light);
    border-radius: var(--radius);
    padding: 0.75rem 1rem;
}

.breadcrumb-item.active {
    color: var(--primary-dark);
    font-weight: 600;
}

.breadcrumb-item a {
    color: var(--primary);
    text-decoration: none;
}

.breadcrumb-item a:hover {
    color: var(--primary-dark);
    text-decoration: underline;
}

/* Spinners */
.spinner-border.text-primary {
    color: var(--primary) !important;
}

/* Loaders */
.loader {
    border: 3px solid var(--primary-light);
    border-top: 3px solid var(--primary);
    border-radius: 50%;
    animation: spin 1s linear infinite;
}

@keyframes spin {
    0% { transform: rotate(0deg); }
    100% { transform: rotate(360deg); }
}

/* Custom checkboxes and radios */
.form-check-input:checked {
    background-color: var(--primary);
    border-color: var(--primary);
}

.form-check-input:focus {
    border-color: var(--primary);
    box-shadow: 0 0 0 0.2rem rgba(46, 125, 50, 0.25);
}

/* Range sliders */
.form-range::-webkit-slider-thumb {
    background-color: var(--primary);
}

.form-range::-moz-range-thumb {
    background-color: var(--primary);
}

.form-range:focus::-webkit-slider-thumb {
    box-shadow: 0 0 0 1px #fff, 0 0 0 0.25rem rgba(46, 125, 50, 0.25);
}

.form-range:focus::-moz-range-thumb {
    box-shadow: 0 0 0 1px #fff, 0 0 0 0.25rem rgba(46, 125, 50, 0.25);
}

/* File input */
.form-file-input:focus ~ .form-file-label {
    border-color: var(--primary);
    box-shadow: 0 0 0 0.2rem rgba(46, 125, 50, 0.25);
}

.form-file-label {
    border: 1px solid #c8e6c9;
    border-radius: var(--radius);
}

.form-file-label::after {
    background-color: var(--primary-light);
    color: var(--primary-dark);
    border-left: 1px solid #c8e6c9;
}

/* Input groups */
.input-group-text {
    background-color: var(--primary-light);
    border: 1px solid #c8e6c9;
    color: var(--primary-dark);
}

/* List groups */
.list-group-item {
    border-color: var(--border);
}

.list-group-item.active {
    background-color: var(--primary);
    border-color: var(--primary);
}

.list-group-item-action:hover, .list-group-item-action:focus {
    background-color: var(--primary-light);
    color: var(--primary-dark);
}

/* Close button */
.btn-close:focus {
    box-shadow: 0 0 0 0.25rem rgba(46, 125, 50, 0.25);
}

/* Code blocks */
code {
    color: var(--primary);
    background-color: var(--primary-light);
    padding: 0.2rem 0.4rem;
    border-radius: 3px;
}

pre {
    background-color: var(--primary-light);
    border: 1px solid #c8e6c9;
    border-radius: var(--radius);
    padding: 1rem;
    overflow-x: auto;
}

/* Blockquotes */
blockquote {
    border-left: 4px solid var(--primary);
    padding-left: 1rem;
    margin-left: 0;
    color: var(--text-muted);
    font-style: italic;
}

/* Images */
.img-thumbnail {
    border: 1px solid #c8e6c9;
    border-radius: var(--radius);
    background-color: var(--primary-light);
}

/* Figures */
.figure-caption {
    color: var(--text-muted);
}

/* Accordion */
.accordion-button:not(.collapsed) {
    background-color: var(--primary-light);
    color: var(--primary-dark);
}

.accordion-button:focus {
    border-color: var(--primary);
    box-shadow: 0 0 0 0.25rem rgba(46, 125, 50, 0.25);
}

.accordion-button::after {
    background-image: url("data:image/svg+xml,%3csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 16 16' fill='%232e7d32'%3e%3cpath fill-rule='evenodd' d='M1.646 4.646a.5.5 0 0 1 .708 0L8 10.293l5.646-5.647a.5.5 0 0 1 .708.708l-6 6a.5.5 0 0 1-.708 0l-6-6a.5.5 0 0 1 0-.708z'/%3e%3c/svg%3e");
}

.accordion-button:not(.collapsed)::after {
    background-image: url("data:image/svg+xml,%3csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 16 16' fill='%232e7d32'%3e%3cpath fill-rule='evenodd' d='M1.646 4.646a.5.5 0 0 1 .708 0L8 10.293l5.646-5.647a.5.5 0 0 1 .708.708l-6 6a.5.5 0 0 1-.708 0l-6-6a.5.5 0 0 1 0-.708z'/%3e%3c/svg%3e");
}

/* Carousel */
.carousel-control-prev-icon,
.carousel-control-next-icon {
    background-color: var(--primary);
    border-radius: 50%;
    padding: 10px;
}

.carousel-indicators button {
    background-color: var(--primary);
}

.carousel-indicators button.active {
    background-color: var(--primary-dark);
}

/* Offcanvas */
.offcanvas-header {
    background-color: var(--primary-light);
    border-bottom: 1px solid var(--border);
}

.offcanvas-title {
    color: var(--primary-dark);
    font-weight: 600;
}

/* Placeholders */
.placeholder {
    background-color: var(--primary-light);
}

/* Links */
a {
    color: var(--primary);
    text-decoration: none;
    transition: var(--transition);
}

a:hover {
    color: var(--primary-dark);
    text-decoration: underline;
}

/* Headings */
h1, h2, h3, h4, h5, h6 {
    color: var(--primary-dark);
    font-weight: 600;
}

/* Text colors */
.text-primary {
    color: var(--primary) !important;
}

.text-success {
    color: var(--success) !important;
}

.text-warning {
    color: var(--warning) !important;
}

.text-danger {
    color: var(--danger) !important;
}

/* Background colors */
.bg-primary {
    background-color: var(--primary) !important;
}

.bg-success {
    background-color: var(--success) !important;
}

.bg-warning {
    background-color: var(--warning) !important;
}

.bg-danger {
    background-color: var(--danger) !important;
}

.bg-light {
    background-color: var(--primary-light) !important;
}

/* Borders */
.border-primary {
    border-color: var(--primary) !important;
}

.border-success {
    border-color: var(--success) !important;
}

.border-warning {
    border-color: var(--warning) !important;
}

.border-danger {
    border-color: var(--danger) !important;
}

/* Shadows */
.shadow-sm {
    box-shadow: var(--shadow) !important;
}

.shadow {
    box-shadow: var(--shadow) !important;
}

.shadow-lg {
    box-shadow: var(--shadow-lg) !important;
}

/* Focus states */
:focus {
    outline: 2px solid var(--primary);
    outline-offset: 2px;
}

/* Disabled states */
:disabled,
.disabled {
    opacity: 0.6;
    cursor: not-allowed;
}

/* Loading states */
.loading {
    position: relative;
    pointer-events: none;
}

.loading::after {
    content: '';
    position: absolute;
    top: 0;
    left: 0;
    right: 0;
    bottom: 0;
    background: rgba(255, 255, 255, 0.7);
    border-radius: inherit;
    z-index: 1;
}

.loading::before {
    content: '';
    position: absolute;
    top: 50%;
    left: 50%;
    width: 20px;
    height: 20px;
    margin: -10px 0 0 -10px;
    border: 2px solid var(--primary);
    border-top-color: transparent;
    border-radius: 50%;
    animation: spin 1s linear infinite;
    z-index: 2;
}

/* Success states */
.success {
    background-color: #e8f5e9;
    border-color: #c8e6c9;
    color: var(--success);
}

/* Error states */
.error {
    background-color: #ffebee;
    border-color: #ffcdd2;
    color: var(--danger);
}

/* Warning states */
.warning {
    background-color: #fff3e0;
    border-color: #ffcc80;
    color: #f57c00;
}

/* Info states */
.info {
    background-color: #e3f2fd;
    border-color: #90caf9;
    color: #1976d2;
}

/* Highlight */
.highlight {
    background-color: #fff9c4;
    border: 1px solid #fff59d;
    border-radius: 3px;
    padding: 2px 4px;
}

/* Selection */
::selection {
    background-color: rgba(46, 125, 50, 0.3);
    color: var(--primary-dark);
}

::-moz-selection {
    background-color: rgba(46, 125, 50, 0.3);
    color: var(--primary-dark);
}

/* Placeholder text */
::placeholder {
    color: #9e9e9e;
    opacity: 1;
}

:-ms-input-placeholder {
    color: #9e9e9e;
}

::-ms-input-placeholder {
    color: #9e9e9e;
}

/* Autofill */
input:-webkit-autofill,
input:-webkit-autofill:hover,
input:-webkit-autofill:focus,
input:-webkit-autofill:active {
    -webkit-box-shadow: 0 0 0 30px var(--primary-light) inset !important;
    -webkit-text-fill-color: var(--primary-dark) !important;
}

/* Print styles enhancement */
@media print {
    body {
        background: white !important;
        color: black !important;
    }
    
    .card {
        border: 1px solid #ddd !important;
        box-shadow: none !important;
    }
    
    .btn,
    .nav-link,
    .form-control,
    .form-select,
    .dropdown,
    .modal-footer {
        display: none !important;
    }
    
    a {
        color: black !important;
        text-decoration: none !important;
    }
    
    .text-primary,
    .text-success,
    .text-warning,
    .text-danger {
        color: black !important;
    }
    
    .bg-primary,
    .bg-success,
    .bg-warning,
    .bg-danger {
        background-color: white !important;
        color: black !important;
    }
}

/* Accessibility improvements */
@media (prefers-reduced-motion: reduce) {
    *,
    *::before,
    *::after {
        animation-duration: 0.01ms !important;
        animation-iteration-count: 1 !important;
        transition-duration: 0.01ms !important;
    }
}

@media (prefers-contrast: high) {
    :root {
        --primary: #1b5e20;
        --primary-dark: #0d3c11;
        --text: #000000;
    }
    
    .sidebar {
        background: var(--primary-dark);
    }
    
    .nav-link {
        color: white;
    }
}

@media (prefers-color-scheme: dark) {
    :root {
        --primary: #4caf50;
        --primary-light: #1e3a1f;
        --primary-dark: #81c784;
        --text: #ffffff;
        --text-muted: #b0bec5;
        --border: #37474f;
        --light: #263238;
        --dark: #ffffff;
    }
    
    body {
        background-color: #121212;
        color: var(--text);
    }
    
    .card {
        background-color: #1e1e1e;
        border-color: var(--border);
    }
    
    .card-header {
        background-color: #2d2d2d;
        border-color: var(--border);
    }
    
    .form-control,
    .form-select {
        background-color: #2d2d2d;
        border-color: var(--border);
        color: var(--text);
    }
    
    .table {
        color: var(--text);
    }
    
    .table thead th {
        background-color: var(--primary-light);
        border-color: var(--border);
    }
    
    .modal-content {
        background-color: #1e1e1e;
        color: var(--text);
    }
    
    .modal-header {
        background-color: #2d2d2d;
        border-color: var(--border);
    }
}

/* RTL support */
[dir="rtl"] {
    .sidebar {
        right: 0;
        left: auto;
    }
    
    .main-content {
        margin-right: 260px;
        margin-left: 0;
    }
    
    .nav-link:hover,
    .nav-link.active {
        transform: translateX(-5px);
        border-right: 3px solid #ffffff;
        border-left: none;
    }
    
    .appointment-item:hover {
        transform: translateX(-3px);
    }
    
    .stat-card {
        border-right: 4px solid var(--primary);
        border-left: none;
    }
    
    .stat-card:hover {
        border-right-color: var(--accent);
    }
    
    .card {
        border-top: 3px solid var(--primary);
    }
    
    .appointment-time {
        margin-left: 1rem;
        margin-right: 0;
    }
    
    .user-profile {
        flex-direction: row-reverse;
    }
    
    .nav-link i {
        margin-right: 0;
        margin-left: 12px;
    }
    
    @media (max-width: 992px) {
        .sidebar {
            right: 0;
            left: auto;
        }
        
        .main-content {
            margin-right: 80px;
            margin-left: 0;
        }
    }
    
    @media (max-width: 768px) {
        .sidebar {
            right: 0;
            left: auto;
        }
        
        .main-content {
            margin-right: 0;
        }
    }
}

/* High DPI screens */
@media (-webkit-min-device-pixel-ratio: 2), (min-resolution: 192dpi) {
    body {
        -webkit-font-smoothing: antialiased;
        -moz-osx-font-smoothing: grayscale;
    }
    
    .card,
    .btn,
    .form-control,
    .modal-content {
        border-width: 0.5px;
    }
}

/* Touch devices */
@media (hover: none) and (pointer: coarse) {
    .btn,
    .nav-link,
    .form-control,
    .form-select {
        min-height: 44px;
    }
    
    .dropdown-item {
        padding: 12px 16px;
    }
    
    .form-check-input {
        width: 24px;
        height: 24px;
    }
    
    .form-check-label {
        padding-left: 8px;
    }
}
</style>
 <style>
/* ===== CHAT WIDGET AS CARD ===== */
#groupChatWidget {
    font-family: 'Segoe UI', 'Helvetica Neue', Arial, sans-serif;
    background: white;
    border-radius: 8px;
    box-shadow: 0 2px 8px rgba(0, 0, 0, 0.08);
    display: flex;
    flex-direction: column;
    height: 500px;
    margin-bottom: 20px;
    overflow: hidden;
}

/* ===== CHAT HEADER ===== */
#chatHeader {
    background: linear-gradient(135deg, #0d6efd 0%, #0d4fa3 100%);
    color: white;
    padding: 12px 15px;
    font-weight: 600;
    font-size: 15px;
    display: flex;
    align-items: center;
    justify-content: space-between;
    border-bottom: 1px solid rgba(255, 255, 255, 0.1);
}

#chatHeader i {
    font-size: 16px;
    margin-right: 8px;
}

.chat-header-controls {
    display: flex;
    align-items: center;
    gap: 8px;
}

.chat-control-btn {
    background: rgba(255, 255, 255, 0.2);
    border: none;
    color: white;
    width: 22px;
    height: 22px;
    border-radius: 4px;
    display: flex;
    align-items: center;
    justify-content: center;
    cursor: pointer;
    font-size: 12px;
    transition: all 0.2s;
}

.chat-control-btn:hover {
    background: rgba(255, 255, 255, 0.3);
}

/* Connection status indicator */
.connection-status {
    font-size: 10px;
    padding: 2px 8px;
    border-radius: 10px;
    background: #198754;
    color: white;
    display: flex;
    align-items: center;
    gap: 4px;
}

.connection-status:before {
    content: "●";
    font-size: 6px;
}

.connection-status.disconnected {
    background: #dc3545;
}

/* ===== CHAT BODY (MESSAGE AREA) ===== */
#chatBody {
    flex: 1;
    overflow-y: auto;
    padding: 15px;
    background: #f8f9fa;
    display: flex;
    flex-direction: column;
    gap: 12px;
    min-height: 300px;
}

/* Custom scrollbar */
#chatBody::-webkit-scrollbar {
    width: 5px;
}

#chatBody::-webkit-scrollbar-track {
    background: #f1f1f1;
    border-radius: 3px;
}

#chatBody::-webkit-scrollbar-thumb {
    background: #adb5bd;
    border-radius: 3px;
}

#chatBody::-webkit-scrollbar-thumb:hover {
    background: #6c757d;
}

/* ===== MESSAGE BUBBLES ===== */
#chatBody > div {
    max-width: 85%;
    padding: 10px 14px;
    border-radius: 14px;
    line-height: 1.4;
    font-size: 13px;
    position: relative;
    word-wrap: break-word;
    animation: messageAppear 0.3s ease;
    margin-bottom: 4px;
}

@keyframes messageAppear {
    from { opacity: 0; transform: translateY(5px); }
    to { opacity: 1; transform: translateY(0); }
}

/* Other people's messages */
#chatBody > div:not(.my-message) {
    background: white;
    border: 1px solid #e9ecef;
    align-self: flex-start;
    border-bottom-left-radius: 4px;
    box-shadow: 0 1px 2px rgba(0, 0, 0, 0.03);
}

/* Your messages */
#chatBody > div.my-message {
    background: linear-gradient(135deg, #0d6efd 0%, #0b5ed7 100%);
    color: white;
    align-self: flex-end;
    border-bottom-right-radius: 4px;
    margin-left: auto;
}

/* Sender name styling */
#chatBody > div b {
    display: block;
    font-size: 11px;
    margin-bottom: 3px;
    opacity: 0.9;
    font-weight: 600;
}

/* Your sender name */
#chatBody > div.my-message b {
    color: rgba(255, 255, 255, 0.95);
}

/* Other sender name */
#chatBody > div:not(.my-message) b {
    color: #495057;
}

/* ===== TYPING INDICATOR ===== */
#typingIndicator {
    background: white;
    border: 1px solid #e9ecef;
    border-radius: 14px;
    padding: 8px 12px;
    align-self: flex-start;
    width: 50px;
    display: none;
}

.typing-dots {
    display: flex;
    gap: 3px;
    justify-content: center;
}

.typing-dots span {
    width: 6px;
    height: 6px;
    background: #6c757d;
    border-radius: 50%;
    animation: typingBounce 1.4s infinite ease-in-out;
}

.typing-dots span:nth-child(1) { animation-delay: -0.32s; }
.typing-dots span:nth-child(2) { animation-delay: -0.16s; }

@keyframes typingBounce {
    0%, 80%, 100% { transform: scale(0.6); opacity: 0.5; }
    40% { transform: scale(1); opacity: 1; }
}

/* ===== CHAT INPUT AREA ===== */
#chatInputBox {
    border-top: 1px solid #dee2e6;
    padding: 12px;
    background: white;
    display: flex;
    gap: 8px;
    align-items: center;
}

#chatMessage {
    flex: 1;
    padding: 8px 12px;
    border: 1px solid #ced4da;
    border-radius: 6px;
    font-size: 13px;
    outline: none;
    transition: all 0.2s;
    background: #f8f9fa;
}

#chatMessage:focus {
    border-color: #0d6efd;
    background: white;
    box-shadow: 0 0 0 3px rgba(13, 110, 253, 0.1);
}

#chatSendBtn {
    background: #0d6efd;
    color: white;
    border: none;
    border-radius: 6px;
    padding: 8px 16px;
    font-weight: 500;
    font-size: 13px;
    cursor: pointer;
    transition: all 0.2s;
    min-width: 60px;
}

#chatSendBtn:hover {
    background: #0b5ed7;
}

#chatSendBtn:disabled {
    background: #6c757d;
    cursor: not-allowed;
}

/* Timestamp styling */
.message-time {
    font-size: 9px;
    opacity: 0.6;
    margin-top: 2px;
    display: block;
    text-align: right;
}

/* Notification badge */
.chat-notification {
    background: #dc3545;
    color: white;
    font-size: 10px;
    min-width: 16px;
    height: 16px;
    border-radius: 8px;
    display: flex;
    align-items: center;
    justify-content: center;
    position: absolute;
    top: -5px;
    right: -5px;
    display: none;
}

/* Collapsed state */
#groupChatWidget.collapsed {
    height: 48px;
}

#groupChatWidget.collapsed #chatBody,
#groupChatWidget.collapsed #chatInputBox {
    display: none;
}

/* ===== RESPONSIVE DESIGN ===== */
@media (max-width: 768px) {
    #groupChatWidget {
        height: 400px;
    }
    
    #chatBody {
        padding: 12px;
    }
    
    #chatBody > div {
        max-width: 90%;
        font-size: 12px;
        padding: 8px 12px;
    }
}

/* ================= MEDICAL ICON ANIMATIONS ================= */

/* ❤️ Heartbeat (Pulse) */
.heartbeat-icon {
    animation: heartbeat 1.2s infinite ease-in-out;
    transform-origin: center;
}

@keyframes heartbeat {
    0%   { transform: scale(1); }
    14%  { transform: scale(1.3); }
    28%  { transform: scale(1); }
    42%  { transform: scale(1.3); }
    70%  { transform: scale(1); }
    100% { transform: scale(1); }
}

/* 🫁 Breathing (Lungs) */
.breathe-icon {
    animation: breathe 3s infinite ease-in-out;
}

@keyframes breathe {
    0%   { transform: scale(1); }
    50%  { transform: scale(1.15); }
    100% { transform: scale(1); }
}

/* 🌡️ Temperature Pulse */
.pulse-icon {
    animation: tempPulse 2s infinite ease-in-out;
}

@keyframes tempPulse {
    0%   { transform: scale(1); opacity: 0.9; }
    50%  { transform: scale(1.2); opacity: 1; }
    100% { transform: scale(1); opacity: 0.9; }
}

</style>   
</head>
<body>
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
                <a href="NurseDashboard.jsp" class="nav-link active">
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
                <a href=nurse_profile.jsp class="nav-link">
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
        <!-- Header -->
        <div class="dashboard-header">
            <div class="d-flex justify-content-between align-items-center">
                <div>
                    <h1 class="h3 mb-1">Nurse Dashboard</h1>
                    <p class="text-muted mb-0">Welcome back, <%= nurseName %></p>
                </div>
                <div class="user-profile">
                    <div class="user-avatar">
                        <i class="fas fa-user-nurse"></i>
                    </div>
                    <div class="user-info">
                        <h6 class="mb-0"><%= nurseName %></h6>
                        <small class="text-muted"><%= hospitalName %></small>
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
                    <h3 id="todayAppointments">0</h3>
                    <p>Today's Appointments</p>
                </div>
            </div>
            <div class="stat-card">
                <div class="stat-icon warning">
                    <i class="fas fa-clock"></i>
                </div>
                <div class="stat-content">
                    <h3 id="pendingAppointments">0</h3>
                    <p>Pending Appointments</p>
                </div>
            </div>
            <div class="stat-card">
                <div class="stat-icon success">
                    <i class="fas fa-check-circle"></i>
                </div>
                <div class="stat-content">
                    <h3 id="confirmedAppointments">0</h3>
                    <p>Confirmed Appointments</p>
                </div>
            </div>
            <div class="stat-card">
                <div class="stat-icon danger">
                    <i class="fas fa-user-md"></i>
                </div>
                <div class="stat-content">
                    <h3 id="totalDoctors">0</h3>
                    <p>Doctors in Hospital</p>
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

        <div class="row">
            <!-- Left Column -->
            <div class="col-lg-8">
                <!-- Calendar -->
                <div class="card">
                    <div class="card-header">
                        <i class="fas fa-calendar-alt me-2"></i>Appointment Schedule
                    </div>
                    <div class="card-body">
                        <div id="calendar"></div>
                    </div>
                </div>
            </div>

            <!-- Right Column -->
            <div class="col-lg-4">
                <!-- Today's Appointments -->
                <div class="card">
                    <div class="card-header">
                        <i class="fas fa-list me-2"></i>Today's Appointments
                    </div>
                    <div class="card-body p-0">
    <div class="list-group list-group-flush">
        
		<%
Connection conn = null;
PreparedStatement ps = null;
ResultSet rs = null;

try {
    Class.forName("com.mysql.cj.jdbc.Driver");
    conn = DriverManager.getConnection(
        "jdbc:mysql://findmyflat-db-poc.mysql.database.azure.com:3306/mediconnect" +
        "?useSSL=true&requireSSL=true&verifyServerCertificate=false&allowPublicKeyRetrieval=true",
        "fmfadmin",
        "@Azure#2025Db!"
    );

    String sql =
        "SELECT " +
        "a.id AS appointment_id, " +
        "a.appointment_date, " +
        "a.appointment_time, " +
        "p.name AS patient_name, " +
        "d.name AS doctor_name, " +
        "d.specialization, " +
        "a.status " +
        "FROM appointments a " +
        "JOIN patients p ON a.patient_id = p.id " +
        "JOIN doctors d ON a.doctor_id = d.id " +
        "WHERE a.appointment_date = CURDATE() " +
        "AND a.hospital_id = ? " +
        "ORDER BY a.appointment_time ASC";

    ps = conn.prepareStatement(sql);
    ps.setInt(1, hospitalId);

    rs = ps.executeQuery();

    boolean hasAppointments = false;

    while (rs.next()) {
        hasAppointments = true;

        String doctor = rs.getString("doctor_name");
        String patient = rs.getString("patient_name");
        String status = rs.getString("status");

        java.sql.Date appointmentDate = rs.getDate("appointment_date");
        java.sql.Time appointmentTime = rs.getTime("appointment_time");

        SimpleDateFormat dateFormat = new SimpleDateFormat("MMM dd");
        SimpleDateFormat timeFormat = new SimpleDateFormat("HH:mm");

        String formattedDate = dateFormat.format(appointmentDate);
        String formattedTime = timeFormat.format(appointmentTime);
%>
        <div class="appointment-item">
            <div class="appointment-time">
                <div class="time"><%= formattedTime %></div>
                <div class="date"><%= formattedDate %></div>
            </div>
            <div class="appointment-details">
                <h6><%= patient %></h6>
                <p>Dr. <%= doctor %></p>
            </div>
            <span class="appointment-status <%= "status-" + status %>"><%= status %></span>
        </div>
        <%
                }
                
                if(!hasAppointments) { // if no data then show message
        %>
        <div class="text-center py-3">
            <p class="text-muted mb-0">---No appointments today---</p>
        </div>
        <%
                }

            } catch(Exception e) {
                e.printStackTrace();
        %>
        <div class="appointment-item">
            <div class="appointment-details">
                <p class="text-danger">Error fetching appointments</p>
            </div>
        </div>
        <%
            } finally {
                if(rs != null) rs.close();
                if(ps != null) ps.close();
                if(conn != null) conn.close();
            }
        %>
    </div>
</div>
                    
                </div>

                <!-- Group Chat -->
                
                <!-- Team Chat Widget -->
<div class="card" id="groupChatWidget">
    <div class="card-header">
        <i class="fas fa-comments me-2"></i><%= hospitalName %>
        <div class="chat-header-controls">
            <span class="connection-status" id="chatConnectionStatus">Connected</span>
            <button class="chat-control-btn" id="chatMinimizeBtn" title="Minimize">
                <i class="fas fa-minus"></i>
            </button>
            <span class="chat-notification" id="chatNotification">0</span>
        </div>
    </div>
    
    <!-- Chat History -->
    <div id="chatBody">
        <div id="typingIndicator">
            <div class="typing-dots">
                <span></span>
                <span></span>
                <span></span>
            </div>
        </div>
        
        <!-- Your existing JSP code here -->
        <%
        Connection chatCon = null;
        PreparedStatement psChat = null;
        ResultSet rsChat = null;
        
        try {
            chatCon = com.hospital.util.DBConnection.getConnection();
            psChat = chatCon.prepareStatement(
            	    "SELECT sender_name, message FROM (" +
            	    " SELECT id, sender_name, message FROM hospital_chat " +
            	    " WHERE hospital_id=? ORDER BY id DESC LIMIT 100" +
            	    ") t ORDER BY id ASC"
            	);
            	psChat.setInt(1, hospitalId);


           
            rsChat = psChat.executeQuery();
        
            while (rsChat.next()) {
        %>
                <div>
                    <b><%= rsChat.getString("sender_name") %>:</b>
                    <%= rsChat.getString("message") %>
                </div>
        <%
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            try { if (rsChat != null) rsChat.close(); } catch (Exception ignored) {}
            try { if (psChat != null) psChat.close(); } catch (Exception ignored) {}
            try { if (chatCon != null) chatCon.close(); } catch (Exception ignored) {}
        }
        %>
    </div>

    <!-- Input Area -->
    <div id="chatInputBox">
        <input type="text" id="chatMessage" placeholder="Type your message..." class="form-control">
        <button id="chatSendBtn" class="btn btn-primary">
            <i class="fas fa-paper-plane"></i>
        </button>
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
                        </div>
                        <div class="col-12 mb-3">
                            <label class="form-label fw-semibold">Doctor:</label>
                            <p class="mb-0" id="modalDoctor"></p>
                        </div>
                        <div class="col-12 mb-3">
                            <label class="form-label fw-semibold">Specialty:</label>
                            <p class="mb-0" id="modalSpecialty"></p>
                        </div>
                        <div class="col-12 mb-3">
                            <label class="form-label fw-semibold">Hospital:</label>
                            <p class="mb-0" id="modalHospital"></p>
                        </div>
                        <div class="col-12 mb-3">
                            <label class="form-label fw-semibold">Date & Time:</label>
                            <p class="mb-0" id="modalDateTime"></p>
                        </div>
                        <div class="col-12 mb-3">
                            <label class="form-label fw-semibold">Status:</label>
                            <span class="appointment-status" id="modalStatus"></span>
                        </div>
                        <div class="col-12 mb-3">
                            <label class="form-label fw-semibold">Prescription:</label>
                            <p class="mb-0" id="modalPrescription"></p>
                        </div>
                    </div>
                </div>
                <div class="modal-footer">
                	
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Close</button>
                    
                    
                    <button type="button" class="btn btn-primary" id="viewPrescriptionBtn">
                        <i class="fas fa-file-prescription me-1"></i> View Prescription
                    </button>
                </div>
            </div>
        </div>
    </div>

    <!-- Prescription Modal -->
  	<!-- Enhanced Prescription Modal with Patient Vitals -->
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
                <!-- Header Section -->
                <div class="prescription-header" style="background: linear-gradient(135deg, #1a76d2, #0d47a1); color: white; padding: 25px 30px; border-radius: 8px 8px 0 0;">
                    <div class="row align-items-center">
                        <div class="col-md-2 text-center">
                            <div class="hospital-logo" style="background: white; width: 80px; height: 80px; border-radius: 50%; display: flex; align-items: center; justify-content: center; margin: 0 auto; box-shadow: 0 4px 8px rgba(0,0,0,0.2);">
                                <i class="fas fa-hospital" style="font-size: 2rem; color: #1a76d2;"></i>
                            </div>
                        </div>
                        <div class="col-md-8 text-center">
                            <h2 class="mb-1" style="color:white;font-weight: 700; font-size: 1.8rem;" id="hospitalName">MEDICAL CENTER HOSPITAL</h2>
                            <p class="mb-0" style="font-size: 0.9rem; opacity: 0.9;" id="hospitalContact">123 Healthcare Avenue, Medical District | Phone: (555) 123-4567</p>
                            <p class="mb-0" style="font-size: 0.9rem; opacity: 0.9;">Email: info@medicalcenter.com | www.medicalcenter.com</p>
                        </div>
                        <div class="col-md-2 text-center">
                            <div class="rx-symbol" style="background: rgba(255,255,255,0.2); padding: 10px; border-radius: 8px;">
                                <span style="font-size: 2rem; font-weight: bold;">Rx</span>
                            </div>
                        </div>
                    </div>
                </div>

                <!-- Patient & Doctor Information -->
                <div class="prescription-body p-4" style="border: 2px solid #1a76d2; border-top: none; border-radius: 0 0 8px 8px;">
                    <div class="row mb-4">
                        <div class="col-md-6">
                            <div class="info-section" style="background: #e3f2fd; padding: 15px; border-radius: 6px; border-left: 4px solid #1a76d2;">
                                <h5 style="color: #1a76d2; font-weight: 600; margin-bottom: 10px;">
                                    <i class="fas fa-user-injured me-2"></i>PATIENT INFORMATION
                                </h5>
                                <table class="table table-borderless table-sm mb-0">
                                    <tr>
                                        <td style="width: 40%; font-weight: 600;">Name:</td>
                                        <td id="presPatientName" style="font-weight: 500;">-</td>
                                    </tr>
                                    <tr>
                                        <td style="font-weight: 600;">Appointment ID:</td>
                                        <td id="presAppointmentId">-</td>
                                    </tr>
                                </table>
                            </div>
                        </div>
                        <div class="col-md-6">
                            <div class="info-section" style="background: #f3e5f5; padding: 15px; border-radius: 6px; border-left: 4px solid #8e24aa;">
                                <h5 style="color: #8e24aa; font-weight: 600; margin-bottom: 10px;">
                                    <i class="fas fa-user-md me-2"></i>PRESCRIBING DOCTOR
                                </h5>
                                <table class="table table-borderless table-sm mb-0">
                                    <tr>
                                        <td style="width: 40%; font-weight: 600;">Name:</td>
                                        <td id="presDoctorName" style="font-weight: 500;">-</td>
                                    </tr>
                                    <tr>
                                        <td style="font-weight: 600;">Specialty:</td>
                                        <td id="presDoctorSpecialty">-</td>
                                    </tr>
                                    <tr>
                                        <td style="font-weight: 600;">License No:</td>
                                        <td id="presDoctorLicense">MD-12345</td>
                                    </tr>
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
                                    <!-- Basic Information -->
                                    <div class="col-md-3 mb-3">
                                        <div class="vital-item text-center p-3" style="background: white; border-radius: 8px; border-left: 4px solid #4caf50;">
                                            <div class="vital-icon mb-2">
                                                <i class="fas fa-user fa-2x text-success"></i>
                                            </div>
                                            <h6 class="mb-1">Age</h6>
                                            <div class="vital-value" id="vitalAge" style="font-size: 1.2rem; font-weight: 600;">-</div>
                                            <small class="text-muted">Years</small>
                                        </div>
                                    </div>
                                    <div class="col-md-3 mb-3">
                                        <div class="vital-item text-center p-3" style="background: white; border-radius: 8px; border-left: 4px solid #2196f3;">
                                            <div class="vital-icon mb-2">
                                                <i class="fas fa-weight fa-2x text-primary"></i>
                                            </div>
                                            <h6 class="mb-1">Weight</h6>
                                            <div class="vital-value" id="vitalWeight" style="font-size: 1.2rem; font-weight: 600;">-</div>
                                            <small class="text-muted">kg</small>
                                        </div>
                                    </div>
                                    <div class="col-md-3 mb-3">
                                        <div class="vital-item text-center p-3" style="background: white; border-radius: 8px; border-left: 4px solid #9c27b0;">
                                            <div class="vital-icon mb-2">
                                                <i class="fas fa-ruler-vertical fa-2x text-purple"></i>
                                            </div>
                                            <h6 class="mb-1">Height</h6>
                                            <div class="vital-value" id="vitalHeight" style="font-size: 1.2rem; font-weight: 600;">-</div>
                                            <small class="text-muted">cm</small>
                                        </div>
                                    </div>
                                    <div class="col-md-3 mb-3">
                                        <div class="vital-item text-center p-3" style="background: white; border-radius: 8px; border-left: 4px solid #ff9800;">
                                            <div class="vital-icon mb-2">
                                                <i class="fas fa-calculator fa-2x text-warning"></i>
                                            </div>
                                            <h6 class="mb-1">BMI</h6>
                                            <div class="vital-value" id="vitalBMI" style="font-size: 1.2rem; font-weight: 600;">-</div>
                                            <small class="text-muted" id="vitalBMICategory">-</small>
                                        </div>
                                    </div>
                                </div>
                                <div class="row mt-3">
								    <div class="col-md-4 mb-3">
								        <div class="vital-item text-center p-3" style="background:white;border-radius:8px;border-left:4px solid #e53935;">
								            <i class="fas fa-thermometer-half fa-2x text-danger mb-2 "></i>
								            <h6>Temperature</h6>
								            <div class="vital-value" id="vitalTemperature">-</div>
								            <small class="text-muted">°C</small>
								        </div>
								    </div>
								
								    <div class="col-md-4 mb-3">
								        <div class="vital-item text-center p-3" style="background:white;border-radius:8px;border-left:4px solid #1e88e5;">
								            <i class="fas fa-heartbeat fa-2x text-danger mb-2 heartbeat-icon"></i>
								            <h6>Pulse Rate</h6>
								            <div class="vital-value" id="vitalPulse">-</div>
								            <small class="text-muted">bpm</small>
								        </div>
								    </div>
								
								    <div class="col-md-4 mb-3">
								        <div class="vital-item text-center p-3" style="background:white;border-radius:8px;border-left:4px solid #43a047;">
								            <i class="fas fa-lungs fa-2x text-success mb-2 breathe-icon"></i>
								            <h6>Respiratory Rate</h6>
								            <div class="vital-value" id="vitalRespiration">-</div>
								            <small class="text-muted">breaths/min</small>
								        </div>
								    </div>
								</div>

                                
                                <!-- Medical Vitals -->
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
                                    <div class="col-md-3">
                                        <strong style="color: #ff9800;">Date Issued:</strong>
                                        <br><span id="presDate" style="font-weight: 500;">-</span>
                                    </div>
                                    <div class="col-md-3">
                                        <strong style="color: #ff9800;">Prescription ID:</strong>
                                        <br><span id="prescriptionId" style="font-weight: 500;">RX-<%= System.currentTimeMillis() %></span>
                                    </div>
                                    <div class="col-md-3">
                                        <strong style="color: #ff9800;">Valid Until:</strong>
                                        <br><span id="validUntil" style="font-weight: 500;">-</span>
                                    </div>
                                    <div class="col-md-3">
                                        <strong style="color: #ff9800;">Recorded By:</strong>
                                        <br><span id="recordedBy" style="font-weight: 500;"><%= nurseName %></span>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>

                    <!-- Prescription Content -->
                    <div class="prescription-content mb-4">
                        <div class="section-header" style="background: #1a76d2; color: white; padding: 10px 15px; border-radius: 6px 6px 0 0;">
                            <h5 style="color:white;" class="mb-0" >
                                <i class="fas fa-prescription me-2"></i>MEDICAL PRESCRIPTION
                            </h5>
                        </div>
                        <div class="prescription-text" style="border: 2px solid #1a76d2; border-top: none; padding: 20px; min-height: 200px; background: #fafafa; border-radius: 0 0 6px 6px;">
                            <pre id="prescriptionText" style="white-space: pre-wrap; font-family: 'Courier New', monospace; font-size: 1rem; line-height: 1.6; margin: 0;"></pre>
                        </div>
                    </div>

                    <!-- Instructions & Signature -->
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
                            <div class="signature-area text-center" style="padding: 15px; border: 1px dashed #666; border-radius: 6px;">
                                <div style="margin-bottom: 10px;">
                                    <svg id="doctorSignatureSVG" width="200" height="50" style="margin-bottom: 5px;">
                                        <text id="doctorSignatureText" x="0" y="35" font-family="'Brush Script MT', cursive" font-size="28" fill="#1a76d2"></text>
                                    </svg>
                                </div>
                                <hr style="margin: 5px 0;">
                                <p class="mb-0" style="font-size: 0.8rem; font-weight: 600;">
                                    <span id="signatureDoctorName">-</span>
                                </p>
                                <p class="mb-0" style="font-size: 0.7rem; color: #666;">
                                    Licensed Physician
                                </p>
                                <hr style="margin: 8px 0;">
                                <p class="mb-0" style="font-size: 0.7rem; color: #666;">
                                    Verified by: <strong><%= nurseName %></strong>
                                </p>
                                <p class="mb-0" style="font-size: 0.65rem; color: #888;">
                                    Registered Nurse
                                </p>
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
                <button type="button" class="btn btn-primary" onclick="downloadPrescription()">
                    <i class="fas fa-download me-1"></i> Download PDF
                </button>
            </div>
        </div>
    </div>
</div>

<style>
/* Additional CSS for the enhanced modal */
.vital-item {
    transition: all 0.3s ease;
}

.vital-item:hover {
    transform: translateY(-2px);
    box-shadow: 0 4px 8px rgba(0,0,0,0.1);
}

.vitals-section {
    margin-bottom: 1.5rem;
}

/* Print styles for the enhanced modal */
@media print {
    .vital-item {
        break-inside: avoid;
    }
}
</style> 



    <!-- jQuery -->
    <script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
    <!-- Bootstrap JS -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/js/bootstrap.bundle.min.js"></script>
    <!-- FullCalendar -->
    <script src="https://cdn.jsdelivr.net/npm/fullcalendar@6.1.8/index.global.min.js"></script>
    <!-- html2canvas for PDF screenshot -->
    <script src="https://cdnjs.cloudflare.com/ajax/libs/html2canvas/1.4.1/html2canvas.min.js"></script>
    <!-- jsPDF -->
    <script src="https://cdnjs.cloudflare.com/ajax/libs/jspdf/2.5.1/jspdf.umd.min.js"></script>

    <script>
        document.addEventListener('DOMContentLoaded', function() {
            const calendarEl = document.getElementById('calendar');
            
            const calendar = new FullCalendar.Calendar(calendarEl, {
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
                }
            });

            calendar.render();
            calculateAppointmentStats();
        });

        function calculateAppointmentStats() {
            const events = <%= eventsJson %>;
            const today = new Date().toDateString();

            let todayCount = 0, pending = 0, confirmed = 0;
            const uniqueDoctors = new Set();

            events.forEach(event => {
                const eventDate = new Date(event.start).toDateString();
                if(eventDate === today) todayCount++;
                if(event.extendedProps.status === 'pending') pending++;
                if(event.extendedProps.status === 'confirmed') confirmed++;
                uniqueDoctors.add(event.extendedProps.doctorName);
            });

            document.getElementById('todayAppointments').textContent = todayCount;
            document.getElementById('pendingAppointments').textContent = pending;
            document.getElementById('confirmedAppointments').textContent = confirmed;
            document.getElementById('totalDoctors').textContent = uniqueDoctors.size;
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

        function showAppointmentDetails(event) {
            const props = event.extendedProps;
            const dateTime = new Date(event.start).toLocaleString();

            console.log("Full event object:", event);
            console.log("Debug => patientArrived:", props.patientArrived);
            console.log("Debug => status:", props.status);
            console.log("Debug => event.id:", event.id);

            // Fill modal details
            document.getElementById('modalPatient').textContent = props.patientName;
            document.getElementById('modalDoctor').textContent = props.doctorName;
            document.getElementById('modalSpecialty').textContent = props.specialty;
            document.getElementById('modalHospital').textContent = props.hospitalName;
            document.getElementById('modalDateTime').textContent = dateTime;
            document.getElementById('modalPrescription').textContent = props.prescription || 'No prescription available';

            const statusElement = document.getElementById('modalStatus');
            statusElement.textContent = props.status.charAt(0).toUpperCase() + props.status.slice(1);
            statusElement.className = 'appointment-status ' + getStatusClass(props.status);

            // Handle Update Details / Waiting button dynamically
            const footer = document.querySelector('#appointmentModal .modal-footer');
            let existingBtn = document.getElementById('updateBtnContainer');
            if (existingBtn) existingBtn.remove(); // remove old one if any
            
            let newBtn;
            
            // ✅ CORRECTED LOGIC based on your database
            if (props.patientArrived == 1 && props.status.toLowerCase() === 'confirmed') {
                // Patient has arrived AND status is confirmed - Show "Already Updated"
                newBtn = document.createElement('button');
                newBtn.id = 'updateBtnContainer';
                newBtn.className = 'btn btn-success btn-sm me-2';
                newBtn.innerHTML = '<i class="fas fa-check-circle me-1"></i> Already Updated';
                newBtn.disabled = true;
            } 
            else if (props.patientArrived == 1) {
                // Patient has arrived but status is NOT confirmed - Show "Update Details" button
                newBtn = document.createElement('a');
                newBtn.id = 'updateBtnContainer';
                newBtn.href = "updatedetails.jsp?appointmentId=" + event.id;

                newBtn.className = 'btn btn-warning btn-sm me-2';
                newBtn.innerHTML = '<i class="fas fa-edit me-1"></i> Update Details';
            } 
            else {
                // Patient has NOT arrived - Show "Waiting" button
                newBtn = document.createElement('button');
                newBtn.id = 'updateBtnContainer';
                newBtn.className = 'btn btn-secondary btn-sm me-2';
                newBtn.innerHTML = '<i class="fas fa-clock me-1"></i> Waiting for Patient';
                newBtn.disabled = true;
            }

            // Add the button before the prescription button
            const viewBtn = document.getElementById('viewPrescriptionBtn');
            footer.insertBefore(newBtn, viewBtn);

            // ✅ Store the event data for the prescription modal
            document.getElementById('appointmentModal').setAttribute('data-event', JSON.stringify(event));

            // ✅ Update the View Prescription button click handler
            const viewPrescriptionBtn = document.getElementById('viewPrescriptionBtn');
            viewPrescriptionBtn.onclick = function() {
                const eventData = document.getElementById('appointmentModal').getAttribute('data-event');
                if (eventData) {
                    const eventObj = JSON.parse(eventData);
                    showPrescriptionModal(eventObj);
                }
            };

            // Show modal
            const modal = new bootstrap.Modal(document.getElementById('appointmentModal'));
            modal.show();
        }


        function showPrescriptionModal(event) {
            const props = event.extendedProps;

            // Set basic information
            document.getElementById('hospitalName').textContent = props.hospitalName || 'MEDICAL CENTER HOSPITAL';
            
            document.getElementById('presPatientName').textContent = props.patientName || 'Not specified';
            document.getElementById('presAppointmentId').textContent = '#' + event.id;
            document.getElementById('presDoctorName').textContent = props.doctorName || '-';
            document.getElementById('presDoctorSpecialty').textContent = props.specialty || 'General Medicine';
            document.getElementById('doctorSignatureText').textContent = props.doctorName || '-';
            document.getElementById('signatureDoctorName').textContent = props.doctorName || '-';
            document.getElementById('recordedBy').textContent = '<%= nurseName %>';

            const appointmentDate = new Date(event.start);
            document.getElementById('presDate').textContent = appointmentDate.toLocaleDateString();

            const validUntil = new Date(appointmentDate);
            validUntil.setDate(validUntil.getDate() + 30);
            document.getElementById('validUntil').textContent = validUntil.toLocaleDateString();

            const prescriptionText = props.prescription || "No prescription details available.\n\nPlease consult with the doctor for medication instructions.";
            document.getElementById('prescriptionText').textContent = prescriptionText;

            // Populate vital signs data
            populateVitalSigns(props);

            const modal = new bootstrap.Modal(document.getElementById('prescriptionModal'));
            modal.show();
        }

        function populateVitalSigns(props) {
            // Basic Information
            document.getElementById('vitalAge').textContent = props.vitalAge || '-';
            document.getElementById('vitalWeight').textContent = props.weight || '-';
            document.getElementById('vitalHeight').textContent = props.height || '-';
            document.getElementById('vitalBMI').textContent = props.bmi || '-';
            document.getElementById('vitalBMICategory').textContent = props.bmiCategory || '-';
            
            // Medical Vitals
            document.getElementById('vitalBP').textContent = props.bloodPressure || '-';
            document.getElementById('vitalSugar').textContent = props.bloodSugar || '-';
            
            
         // ✅ NEW VITALS
            document.getElementById('vitalTemperature').textContent =
                props.temperature != null ? props.temperature + ' °C' : '—';

            document.getElementById('vitalPulse').textContent =
                props.pulseRate != null ? props.pulseRate + ' bpm' : '—';

            document.getElementById('vitalRespiration').textContent =
                props.respiratoryRate != null ? props.respiratoryRate + ' /min' : '—';

            // Optional alerts
            if (props.temperature >= 38)
                document.getElementById('vitalTemperature').style.color = 'red';

            if (props.pulseRate > 100)
                document.getElementById('vitalPulse').style.color = 'red';

            if (props.respiratoryRate > 30)
                document.getElementById('vitalRespiration').style.color = 'red';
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

            html2canvas(element, { scale: 2 }).then(canvas => {
                const imgData = canvas.toDataURL('image/png');
                const { jsPDF } = window.jspdf;
                const pdf = new jsPDF('p', 'mm', 'a4');

                const imgProps = pdf.getImageProperties(imgData);
                const pdfWidth = pdf.internal.pageSize.getWidth();
                const pdfHeight = (imgProps.height * pdfWidth) / imgProps.width;

                pdf.addImage(imgData, 'PNG', 0, 0, pdfWidth, pdfHeight);
                pdf.save('Prescription.pdf');
            });
        }
    </script>
    <!-- === Common Real-Time Group Chat Widget (NURSE) === -->


<script>
/* ===== Nurse Chat Context ===== */
const hospitalId = <%= hospitalId %>;
const senderUserId = <%= userId %>;      // nurse user_id
const senderRole = "NURSE";
const senderName = "<%= nurseName %>";

let socket = null;

/* ===== Guard ===== */
if (!hospitalId || hospitalId <= 0) {
    console.warn("WebSocket not started (Nurse): hospitalId missing");
} else {
    connectWebSocket();
}

/* ===== WebSocket ===== */
function connectWebSocket() {

    let wsUrl = "";

    // 🔹 LOCAL development (Tomcat)
    if (
        location.hostname === "localhost" ||
        location.hostname === "127.0.0.1"
    ) {
        wsUrl = "ws://localhost:8080/Healthcare/groupchat?hospitalId=" + hospitalId;
    }
    // 🔹 AZURE / LIVE
    else {
        wsUrl =
            "wss://" +
            location.host +
            "/groupchat?hospitalId=" +
            hospitalId;
    }

    socket = new WebSocket(wsUrl);

    socket.onopen = () => {
        console.log("Chat connected | hospitalId:", hospitalId);
    };

    socket.onmessage = function (event) {
        const msg = JSON.parse(event.data);

        // Safety checks
        if (msg.hospitalId !== hospitalId) return;
        if (!msg.text || msg.text.trim() === "") return;

        const chatBody = document.getElementById("chatBody");
        const div = document.createElement("div");

        // ✅ Your required line (unchanged)
        div.innerHTML = "<b>" + msg.senderName + ":</b> " + msg.text;

        chatBody.appendChild(div);
        chatBody.scrollTop = chatBody.scrollHeight;
    };

    socket.onclose = () => {
        console.log("WS closed. Reconnecting...");
        setTimeout(connectWebSocket, 2000);
    };

    socket.onerror = (e) => {
        console.error("WebSocket error", e);
    };
}


/* ===== Send Message ===== */
document.getElementById("chatSendBtn").onclick = function () {

    if (!socket || socket.readyState !== WebSocket.OPEN) return;

    const text = document.getElementById("chatMessage").value.trim();
    if (!text) return;

    socket.send(JSON.stringify({
        hospitalId,      // server overrides this from session
        senderUserId,
        senderRole,
        senderName,
        text
    }));

    document.getElementById("chatMessage").value = "";
};
</script>

<script>
/* ===== CHAT WIDGET FUNCTIONALITY ===== */

let newMessageCount = 0;
let isChatMinimized = false;

// Initialize when DOM is loaded
document.addEventListener('DOMContentLoaded', function() {
    // Mark existing messages
    markExistingMessages();
    
    // Add Enter key support
    document.getElementById('chatMessage').addEventListener('keypress', function(e) {
        if (e.key === 'Enter' && !e.shiftKey) {
            e.preventDefault();
            sendChatMessage();
        }
    });
    
    // Send button click
    document.getElementById('chatSendBtn').addEventListener('click', sendChatMessage);
    
    // Minimize/maximize button
    document.getElementById('chatMinimizeBtn').addEventListener('click', function() {
        toggleChatMinimize();
    });
    
    // Auto-scroll to bottom initially
    setTimeout(() => {
        scrollToBottom();
    }, 200);
    
    // Add connection status
    addConnectionStatus();
});

// Send chat message
function sendChatMessage() {
    if (!socket || socket.readyState !== WebSocket.OPEN) {
        alert("Not connected to chat server");
        return;
    }

    const text = document.getElementById('chatMessage').value.trim();
    if (!text) return;

    socket.send(JSON.stringify({
        hospitalId,
        senderUserId,
        senderRole,
        senderName,
        text
    }));

    document.getElementById('chatMessage').value = '';
    document.getElementById('chatMessage').focus();
}

// Toggle chat minimize/maximize
function toggleChatMinimize() {
    const chatWidget = document.getElementById('groupChatWidget');
    const minimizeBtn = document.getElementById('chatMinimizeBtn');
    const icon = minimizeBtn.querySelector('i');
    
    if (isChatMinimized) {
        // Expand
        chatWidget.classList.remove('collapsed');
        icon.className = 'fas fa-minus';
        minimizeBtn.title = "Minimize";
        scrollToBottom();
        
        // Reset notification count when opened
        if (newMessageCount > 0) {
            newMessageCount = 0;
            updateNotificationBadge();
        }
    } else {
        // Minimize
        chatWidget.classList.add('collapsed');
        icon.className = 'fas fa-plus';
        minimizeBtn.title = "Maximize";
    }
    
    isChatMinimized = !isChatMinimized;
}

// Update notification badge
function updateNotificationBadge() {
    const badge = document.getElementById('chatNotification');
    const header = document.getElementById('groupChatWidget').querySelector('.card-header');
    
    if (newMessageCount > 0) {
        badge.textContent = newMessageCount > 9 ? '9+' : newMessageCount;
        badge.style.display = 'flex';
        
        // Flash the header if minimized
        if (isChatMinimized) {
            header.style.animation = 'pulse 1s';
            setTimeout(() => {
                header.style.animation = '';
            }, 1000);
        }
    } else {
        badge.style.display = 'none';
    }
}

// Add pulse animation
const style = document.createElement('style');
style.textContent = `
    @keyframes pulse {
        0% { background: linear-gradient(135deg, #0d6efd 0%, #0d4fa3 100%); }
        50% { background: linear-gradient(135deg, #ff6b6b 0%, #ee5a24 100%); }
        100% { background: linear-gradient(135deg, #0d6efd 0%, #0d4fa3 100%); }
    }
`;
document.head.appendChild(style);

// Function to mark existing messages
function markExistingMessages() {
    const messages = document.querySelectorAll('#chatBody > div');
    messages.forEach(div => {
        const senderText = div.querySelector('b');
        if (senderText) {
            const senderName = senderText.textContent.replace(':', '').trim();
            
            // Mark your own messages
            if (senderName === "<%= nurseName %>") {
                div.classList.add('my-message');
            }
            
            // Add timestamp if not present (excluding typing indicator)
            if (!div.id && !div.querySelector('.message-time')) {
                const timeSpan = document.createElement('span');
                timeSpan.className = 'message-time';
                timeSpan.textContent = getCurrentTime();
                div.appendChild(timeSpan);
            }
        }
    });
}

// Get current time in HH:MM format
function getCurrentTime() {
    const now = new Date();
    return now.getHours().toString().padStart(2, '0') + ':' + 
           now.getMinutes().toString().padStart(2, '0');
}

// Scroll to bottom
function scrollToBottom() {
    const chatBody = document.getElementById('chatBody');
    chatBody.scrollTop = chatBody.scrollHeight;
}

// Add connection status
function addConnectionStatus() {
    const controls = document.querySelector('.chat-header-controls');
    if (!document.getElementById('chatConnectionStatus')) {
        const statusSpan = document.createElement('span');
        statusSpan.className = 'connection-status';
        statusSpan.id = 'chatConnectionStatus';
        statusSpan.textContent = ' Connected';
        controls.insertBefore(statusSpan, controls.querySelector('.chat-control-btn'));
    }
}

// Update connection status
function updateConnectionStatus(connected) {
    let statusEl = document.getElementById('chatConnectionStatus');
    if (!statusEl) {
        addConnectionStatus();
        statusEl = document.getElementById('chatConnectionStatus');
    }
    
    if (connected) {
        statusEl.textContent = ' Connected';
        statusEl.classList.remove('disconnected');
    } else {
        statusEl.textContent = ' Disconnected';
        statusEl.classList.add('disconnected');
    }
}

// Hook into WebSocket events
const originalOnMessage = socket.onmessage;
socket.onmessage = function(event) {
    if (originalOnMessage) originalOnMessage.call(this, event);
    
    // Wait for message to be added
    setTimeout(() => {
        // Get the last added message
        const messages = document.querySelectorAll('#chatBody > div');
        const lastMessage = messages[messages.length - 1];
        
        if (lastMessage && !lastMessage.id) { // Not the typing indicator
            const senderText = lastMessage.querySelector('b');
            if (senderText) {
                const senderName = senderText.textContent.replace(':', '').trim();
                
                // Mark if it's your message
                if (senderName === "<%= nurseName %>") {
                    lastMessage.classList.add('my-message');
                } else if (isChatMinimized) {
                    // Increment notification for new messages from others when minimized
                    newMessageCount++;
                    updateNotificationBadge();
                }
                
                // Add timestamp
                const timeSpan = document.createElement('span');
                timeSpan.className = 'message-time';
                timeSpan.textContent = getCurrentTime();
                lastMessage.appendChild(timeSpan);
            }
            
            // Scroll to bottom if chat is expanded
            if (!isChatMinimized) {
                scrollToBottom();
            }
        }
    }, 50);
};

// Hook into WebSocket open/close events
const originalOnOpen = socket.onopen;
socket.onopen = function() {
    if (originalOnOpen) originalOnOpen.call(this);
    updateConnectionStatus(true);
};

const originalOnClose = socket.onclose;
socket.onclose = function() {
    if (originalOnClose) originalOnClose.call(this);
    updateConnectionStatus(false);
    
    // Try to reconnect
    setTimeout(() => {
        if (socket.readyState === WebSocket.CLOSED) {
            connectWebSocket();
        }
    }, 3000);
};
</script>



    
</body>
</html>