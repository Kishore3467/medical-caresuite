<%@ page import="java.sql.*, java.util.*, java.text.*" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import ="javax.servlet.http.*" %>
<%@ page import="jakarta.mail.*, jakarta.mail.internet.*" %>

<%@ page import="javax.servlet.http.Part, java.util.*, java.io.*, java.sql.*" %>



<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Confirm Appointment</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/flatpickr/dist/flatpickr.min.css">
    <script src="https://cdn.jsdelivr.net/npm/flatpickr"></script>
    
    <style>
        :root {
            --primary: #8CB369;
            --primary-hover: #5B8C5A;
            --background-light: #FFFFFF;
            --background-dark: #111827;
            --surface-light: #F9FAFB;
            --surface-dark: #1F2937;
            --text-light: #111827;
            --text-dark: #F9FAFB;
            --text-gray-light: #6B7280;
            --text-gray-dark: #D1D5DB;
            --border-light: #E5E7EB;
            --border-dark: #374151;
            --white: #FFFFFF;
            --black: #000000;
            --shadow-color: rgba(0, 0, 0, 0.1);
        }
        
        body {
            background: linear-gradient(135deg, var(--primary) 0%, #5B8C5A 100%);
            min-height: 100vh;
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
        }
        
        .confirmation-card {
            background: var(--background-light);
            border-radius: 20px;
            box-shadow: 0 20px 40px rgba(0, 0, 0, 0.1);
            border: none;
            overflow: hidden;
        }
        
        .success-screen {
            background: linear-gradient(135deg, var(--primary), var(--primary-hover));
            color: var(--white);
            text-align: center;
            padding: 3rem 2rem;
            border-radius: 15px;
            display: none;
        }
        
        .checkmark-circle {
            width: 100px;
            height: 100px;
            background: var(--white);
            border-radius: 50%;
            margin: 0 auto 2rem;
            display: flex;
            align-items: center;
            justify-content: center;
            animation: scaleIn 0.5s ease-out;
        }
        
        .checkmark {
            color: var(--primary);
            font-size: 3rem;
            animation: bounceIn 0.6s ease-out;
        }
        
        .pulse-effect {
            animation: pulse 2s infinite;
        }
        
        @keyframes scaleIn {
            from { transform: scale(0); opacity: 0; }
            to { transform: scale(1); opacity: 1; }
        }
        
        @keyframes bounceIn {
            0% { transform: scale(0.3); opacity: 0; }
            50% { transform: scale(1.1); }
            70% { transform: scale(0.9); }
            100% { transform: scale(1); opacity: 1; }
        }
        
        @keyframes pulse {
            0% { transform: scale(1); }
            50% { transform: scale(1.05); }
            100% { transform: scale(1); }
        }
        
        .appointment-details {
            background: var(--surface-light);
            border-radius: 10px;
            padding: 1.5rem;
            margin: 1.5rem 0;
            border-left: 4px solid var(--primary);
        }
        
        .detail-item {
            display: flex;
            justify-content: between;
            margin-bottom: 0.5rem;
            padding: 0.5rem 0;
            border-bottom: 1px solid var(--border-light);
        }
        
        .detail-label {
            font-weight: 600;
            color: var(--text-light);
            min-width: 150px;
        }
        
        .detail-value {
            color: var(--text-gray-light);
        }
        
        .btn-primary {
            background: linear-gradient(135deg, var(--primary), var(--primary-hover));
            border: none;
            padding: 12px 30px;
            border-radius: 50px;
            font-weight: 600;
            transition: all 0.3s ease;
        }
        
        .btn-primary:hover {
            background: linear-gradient(135deg, var(--primary-hover), #4a7549);
            transform: translateY(-2px);
            box-shadow: 0 5px 15px rgba(140, 179, 105, 0.3);
        }
        
        .confetti {
            position: fixed;
            width: 10px;
            height: 10px;
            background: var(--primary);
            opacity: 0;
        }
        
        .countdown {
            font-size: 0.9rem;
            color: var(--text-gray-light);
            margin-top: 1rem;
        }
    </style>
    <style>
/* Add these styles to your existing CSS */

/* Calendar Container Styles */
.flatpickr-calendar {
    border-radius: 12px;
    box-shadow: 0 10px 25px rgba(0, 0, 0, 0.15);
    border: 1px solid var(--border-light);
    font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif !important;
}

.flatpickr-months {
    border-radius: 12px 12px 0 0;
    background: linear-gradient(135deg, var(--primary) 0%, var(--primary-hover) 100%);
    padding: 15px 10px;
}

.flatpickr-month {
    color: var(--white) !important;
    fill: var(--white) !important;
}

.flatpickr-weekdays {
    background: var(--surface-light);
    padding: 10px 0;
    border-bottom: 1px solid var(--border-light);
}

.flatpickr-weekday {
    color: var(--text-light) !important;
    font-weight: 600 !important;
    font-size: 0.9rem;
}
/* FORCE 7 COLUMNS – FIX CALENDAR GRID */
/* ===== DAY CELL SIZE + GAP (CORRECT) ===== */
.flatpickr-days {
    display: flex !important;
    flex-wrap: wrap !important;
}

.flatpickr-day {
    margin: 6px !important;   /* ✅ GAP BETWEEN DATES */
    width: calc((100% / 7) - 12px) !important;
    max-width: calc((100% / 7) - 12px) !important;
    flex-basis: calc((100% / 7) - 12px) !important;
    height: 44px;
    line-height: 44px;
    border-radius: 10px;
}



.flatpickr-day:hover {
    transform: translateY(-2px);
    box-shadow: 0 4px 8px rgba(0, 0, 0, 0.1);
}

/* Status Indicator Dots */
.flatpickr-day .status-indicator {
    position: absolute;
    bottom: 4px;
    right: 4px;
    width: 8px;
    height: 8px;
    border-radius: 50%;
    border: 1px solid var(--white);
    box-shadow: 0 0 2px rgba(0, 0, 0, 0.3);
}

/* Available Status */
.flatpickr-day.available {
    background: green !important;
    color: var(--white) !important;
    font-weight: 600;
}

.flatpickr-day.available:hover {
    background: linear-gradient(135deg, #218838 0%, #1aa179 100%) !important;
}

.flatpickr-day.available .status-indicator {
    background-color: var(--white);
    border-color: #28a745;
}

/* Limited Status */
.flatpickr-day.limited {
    background: linear-gradient(135deg, #ffc107 0%, #ffd54f 100%) !important;
    color: var(--text-light) !important;
    font-weight: 600;
}

.flatpickr-day.limited:hover {
    background: linear-gradient(135deg, #e0a800 0%, #ffca28 100%) !important;
}

.flatpickr-day.limited .status-indicator {
    background-color: #dc3545;
    border-color: #ffc107;
}

/* Full Status */
.flatpickr-day.full {
    background: linear-gradient(135deg, #dc3545 0%, #e57373 100%) !important;
    color: var(--white) !important;
    opacity: 0.7;
    text-decoration: line-through;
    cursor: not-allowed !important;
}

.flatpickr-day.full:hover {
    background: linear-gradient(135deg, #c82333 0%, #ef5350 100%) !important;
    transform: none !important;
    box-shadow: none !important;
}

.flatpickr-day.full .status-indicator {
    background-color: var(--white);
    border-color: #dc3545;
}

/* Leave Status */
.flatpickr-day.leave {
    background: red !important;
    color: var(--white) !important;
    opacity: 0.6;
    text-decoration: line-through;
    cursor: not-allowed !important;
}

.flatpickr-day.leave:hover {
    background: linear-gradient(135deg, #5a6268 0%, #919ca6 100%) !important;
    transform: none !important;
    box-shadow: none !important;
}

.flatpickr-day.leave .status-indicator {
    background-color: var(--white);
    border-color: #6c757d;
}

/* Unknown Status */
.flatpickr-day.unknown {
    background: var(--surface-light) !important;
    color: var(--text-gray-light) !important;
}

.flatpickr-day.unknown:hover {
    background: var(--border-light) !important;
}

.flatpickr-day.unknown .status-indicator {
    background-color: var(--text-gray-light);
    border-color: var(--surface-light);
}

/* Selected Date */
.flatpickr-day.selected {
    background: linear-gradient(135deg, var(--primary) 0%, var(--primary-hover) 100%) !important;
    border-color: var(--primary) !important;
    color: var(--white) !important;
    font-weight: 600;
    box-shadow: 0 4px 12px rgba(140, 179, 105, 0.3);
}

.flatpickr-day.selected:hover {
    background: linear-gradient(135deg, var(--primary-hover) 0%, #4a7549 100%) !important;
}

.flatpickr-day.selected .status-indicator {
    background-color: var(--white);
    border-color: var(--white);
    transform: scale(1.2);
}

/* Today */
.flatpickr-day.today {
    border-color: var(--primary) !important;
    font-weight: 700;
}

.flatpickr-day.today:not(.selected) {
    background: transparent !important;
    color: var(--primary) !important;
}

/* Disabled Dates */
.flatpickr-day.disabled,
.flatpickr-day.disabled:hover {
    color: var(--text-gray-light) !important;
    background: var(--surface-light) !important;
    cursor: not-allowed !important;
    text-decoration: line-through;
    opacity: 0.5;
    transform: none !important;
    box-shadow: none !important;
}

/* Calendar Legend Styles */
.calendar-legend {
    background: var(--background-light);
    border: 1px solid var(--border-light);
    border-radius: 10px;
    margin-top: 1rem;
    padding: 1.25rem;
    box-shadow: 0 4px 12px rgba(0, 0, 0, 0.05);
}

.calendar-legend h6 {
    color: var(--text-light);
    font-weight: 600;
    margin-bottom: 1rem;
    display: flex;
    align-items: center;
    gap: 8px;
}

.calendar-legend h6 i {
    color: var(--primary);
}

.legend-container {
    display: flex;
    flex-wrap: wrap;
    gap: 1rem;
    margin-bottom: 1rem;
}

.legend-item {
    display: flex;
    align-items: center;
    gap: 8px;
    padding: 6px 12px;
    background: var(--surface-light);
    border-radius: 6px;
    font-size: 0.85rem;
    color: var(--text-light);
    transition: all 0.2s ease;
}

.legend-item:hover {
    background: var(--border-light);
    transform: translateY(-1px);
}

.legend-indicator {
    width: 16px;
    height: 16px;
    border-radius: 50%;
    border: 2px solid var(--white);
    box-shadow: 0 2px 4px rgba(0, 0, 0, 0.1);
}

.legend-indicator.available {
    background: linear-gradient(135deg, #28a745 0%, #20c997 100%);
}

.legend-indicator.limited {
    background: linear-gradient(135deg, #ffc107 0%, #ffd54f 100%);
}

.legend-indicator.full {
    background: linear-gradient(135deg, #dc3545 0%, #e57373 100%);
}

.legend-indicator.leave {
    background: linear-gradient(135deg, #6c757d 0%, #adb5bd 100%);
}

.legend-indicator.unknown {
    background: var(--surface-light);
    border-color: var(--border-light);
}

/* Date Information Display */
#dateInfo {
    padding: 12px;
    background: var(--surface-light);
    border-radius: 8px;
    border-left: 4px solid var(--primary);
    margin-top: 10px;
    animation: fadeIn 0.3s ease;
}

#dateInfo .text-success {
    color: #28a745 !important;
}

#dateInfo .text-warning {
    color: #ffc107 !important;
}

#dateInfo .text-danger {
    color: #dc3545 !important;
}

#dateInfo .text-secondary {
    color: #6c757d !important;
}

#dateInfo i {
    margin-right: 8px;
    font-size: 1.1em;
}

/* Calendar Navigation Buttons */
.flatpickr-prev-month,
.flatpickr-next-month {
    color: var(--white) !important;
    fill: var(--white) !important;
    padding: 8px !important;
    border-radius: 6px;
    transition: all 0.2s ease;
}

.flatpickr-prev-month:hover,
.flatpickr-next-month:hover {
    background: rgba(255, 255, 255, 0.2) !important;
}

/* Input Field Styling */
#appointmentDate {
    background: var(--background-light);
    border: 2px solid var(--border-light);
    border-radius: 10px;
    padding: 12px 16px;
    font-size: 1rem;
    transition: all 0.3s ease;
}

#appointmentDate:focus {
    border-color: var(--primary);
    box-shadow: 0 0 0 0.25rem rgba(140, 179, 105, 0.25);
    outline: none;
}

#appointmentDate::placeholder {
    color: var(--text-gray-light);
}

/* Animation for status updates */
@keyframes pulseStatus {
    0% { transform: scale(1); }
    50% { transform: scale(1.1); }
    100% { transform: scale(1); }
}

.flatpickr-day.available .status-indicator {
    animation: pulseStatus 2s infinite;
}

@keyframes fadeIn {
    from { opacity: 0; transform: translateY(-5px); }
    to { opacity: 1; transform: translateY(0); }
}

/* Responsive adjustments */
@media (max-width: 768px) {
    .flatpickr-day {
        height: 40px;
        max-width: 40px;
        line-height: 35px;
        font-size: 0.9rem;
    }
    
    .calendar-legend {
        padding: 1rem;
    }
    
    .legend-container {
        gap: 0.75rem;
    }
    
    .legend-item {
        padding: 4px 8px;
        font-size: 0.8rem;
    }
}

/* Dark mode support (optional) */
@media (prefers-color-scheme: dark) {
    .flatpickr-calendar {
        background: var(--surface-dark);
        border-color: var(--border-dark);
    }
    
    .flatpickr-weekdays {
        background: var(--border-dark);
    }
    
    .flatpickr-weekday {
        color: var(--text-gray-dark) !important;
    }
    
    .calendar-legend {
        background: var(--surface-dark);
        border-color: var(--border-dark);
        color: var(--text-dark);
    }
    
    .legend-item {
        background: var(--border-dark);
        color: var(--text-dark);
    }
}

/* Custom scrollbar for calendar */
.flatpickr-calendar::-webkit-scrollbar {
    width: 8px;
}

.flatpickr-calendar::-webkit-scrollbar-track {
    background: var(--surface-light);
    border-radius: 4px;
}

.flatpickr-calendar::-webkit-scrollbar-thumb {
    background: var(--text-gray-light);
    border-radius: 4px;
}

.flatpickr-calendar::-webkit-scrollbar-thumb:hover {
    background: var(--text-light);
}
</style>
</head>
<body>

<%
    HttpSession sessionObj = request.getSession(false);
    if (sessionObj == null || sessionObj.getAttribute("user_id") == null || !"patient".equals(sessionObj.getAttribute("role"))) {
        response.sendRedirect("login.jsp");
        return;
    }
    
    int patientId = (int) sessionObj.getAttribute("user_id");
    String doctorIdParam = request.getParameter("doctor_id");
    String hospitalIdParam = request.getParameter("hospital_id");

    if (doctorIdParam == null || hospitalIdParam == null) {
        return;
    }

    int doctorId = Integer.parseInt(doctorIdParam);
    int hospitalId = Integer.parseInt(hospitalIdParam);
    int patient_ID =0;
    int appointmentId = -1;
    

    Connection conn = null;
    PreparedStatement ps = null;
    ResultSet rs = null;
    
    String doctorName = "", specialization = "", hospitalName = "";
    Time startTime = null, endTime = null;
    String bookedSlot = "";
    String appointmentDate = "";
    boolean isBooked = false;

    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        conn = DriverManager.getConnection(
                "jdbc:mysql://findmyflat-db-poc.mysql.database.azure.com:3306/mediconnect" +
                "?useSSL=true&requireSSL=true&verifyServerCertificate=false&allowPublicKeyRetrieval=true",
                "fmfadmin",
                "@Azure#2025Db!"
            );
        
        // Get patient ID
        ps = conn.prepareStatement("SELECT id FROM patients WHERE user_id = ?");
        ps.setInt(1, patientId);
        rs = ps.executeQuery();
        if (rs.next()) {
            patient_ID = rs.getInt("id");
        }
        rs.close(); ps.close();
        
        // Doctor info
        ps = conn.prepareStatement("SELECT name, specialization FROM doctors WHERE id = ?");
        ps.setInt(1, doctorId);
        rs = ps.executeQuery();
        if (rs.next()) {
            doctorName = rs.getString("name");
            specialization = rs.getString("specialization");
        }
        rs.close(); ps.close();

        // Hospital info
        ps = conn.prepareStatement("SELECT name FROM hospitals WHERE id = ?");
        ps.setInt(1, hospitalId);
        rs = ps.executeQuery();
        if (rs.next()) {
            hospitalName = rs.getString("name");
        }
        rs.close(); ps.close();

        // Slot info
        ps = conn.prepareStatement("SELECT start_time, end_time FROM doctor_slots WHERE doctor_id=? AND hospital_id=?");
        ps.setInt(1, doctorId);
        ps.setInt(2, hospitalId);
        rs = ps.executeQuery();
        if (rs.next()) {
            startTime = rs.getTime("start_time");
            endTime = rs.getTime("end_time");
        }
        rs.close(); ps.close();

        // Check if this is a POST request (booking confirmation)
        if ("POST".equalsIgnoreCase(request.getMethod()) && request.getParameter("book") != null) {
            appointmentDate = request.getParameter("appointment_date");

            // Get latest booked time for this doctor/date
            ps = conn.prepareStatement(
                "SELECT appointment_time FROM appointments WHERE doctor_id=? AND hospital_id=? AND appointment_date=? ORDER BY appointment_time DESC LIMIT 1");
            ps.setInt(1, doctorId);
            ps.setInt(2, hospitalId);
            ps.setString(3, appointmentDate);
            
            rs = ps.executeQuery();

            java.sql.Time newAppointmentTime;

            if (rs.next()) {
                java.sql.Time lastTime = rs.getTime("appointment_time");
                Calendar cal = Calendar.getInstance();
                cal.setTime(lastTime);
                cal.add(Calendar.MINUTE, 10);
                newAppointmentTime = new java.sql.Time(cal.getTimeInMillis());
            } else {
                newAppointmentTime = startTime; // first appointment
            }

            rs.close(); ps.close();

            // Insert booking
            ps = conn.prepareStatement(
                "INSERT INTO appointments (patient_id, doctor_id, hospital_id, appointment_date, appointment_time, status) VALUES (?, ?, ?, ?, ?, 'pending')",
                Statement.RETURN_GENERATED_KEYS);
            ps.setInt(1, patient_ID);
            ps.setInt(2, doctorId);
            ps.setInt(3, hospitalId);
            ps.setString(4, appointmentDate);
            ps.setTime(5, newAppointmentTime);
            ps.executeUpdate();
            
            // Get Generated Appointment ID
            ResultSet generatedKeys = ps.getGeneratedKeys();
            if (generatedKeys.next()) {
                appointmentId = generatedKeys.getInt(1);
                request.setAttribute("appointmentId", appointmentId);
            }
            generatedKeys.close();

            bookedSlot = newAppointmentTime.toString();
            isBooked = true;
            
            // ---- EMAIL NOTIFICATION ----
            try {
                // Get patient email
                PreparedStatement psEmail = conn.prepareStatement("SELECT email, name FROM users WHERE id=?");
                psEmail.setInt(1, patientId);
                ResultSet rsEmail = psEmail.executeQuery();
                String patientEmail = "", patientName = "";
                if (rsEmail.next()) {
                    patientEmail = rsEmail.getString("email");
                    patientName = rsEmail.getString("name");
                }
                rsEmail.close();
                psEmail.close();

                // Get doctor email
                psEmail = conn.prepareStatement("SELECT email, name FROM doctors WHERE id=?");
                psEmail.setInt(1, doctorId);
                rsEmail = psEmail.executeQuery();
                String doctorEmail = "", doctorNameMail = "";
                if (rsEmail.next()) {
                    doctorEmail = rsEmail.getString("email");
                    doctorNameMail = rsEmail.getString("name");
                }
                rsEmail.close();
                psEmail.close();

                // SMTP setup
                String host = "smtp.gmail.com";
                String port = "587";
                final String user = "devopstrioglobal@gmail.com";
                final String pass = "mdki ibrw zbas essn";
                
                Properties props = new Properties();
                props.put("mail.smtp.host", host);
                props.put("mail.smtp.port", port);
                props.put("mail.smtp.auth", "true");
                props.put("mail.smtp.starttls.enable", "true");
                
                Session mailSession = Session.getInstance(props, new jakarta.mail.Authenticator() {
                    @Override
                    protected jakarta.mail.PasswordAuthentication getPasswordAuthentication() {
                        return new jakarta.mail.PasswordAuthentication(user, pass);
                    }
                });

                // Send HTML emails using your theme
                sendPatientEmail(mailSession, user, patientEmail, patientName, doctorName, specialization, 
                                appointmentDate, bookedSlot, hospitalName, doctorNameMail, patientEmail);
                
                sendDoctorEmail(mailSession, user, doctorEmail, doctorNameMail, patientName, 
                              appointmentDate, bookedSlot, hospitalName, patientEmail);

            } catch (Exception mailEx) {
                out.println("<div class='alert alert-warning mt-3'>Email not sent: " + mailEx.getMessage() + "</div>");
            }

        }

    } catch (Exception e) {
        out.println("<div class='alert alert-danger mt-3'>Error: " + e.getMessage() + "</div>");
        e.printStackTrace();
    } finally {
        if (rs != null) rs.close();
        if (ps != null) ps.close();
        if (conn != null) conn.close();
    }
    
    // Method to send HTML email to patient
    
%>
<%!
    void sendPatientEmail(Session mailSession, String fromEmail, String toEmail, String patientName, 
                          String doctorName, String specialization, String appointmentDate, 
                          String bookedSlot, String hospitalName, String doctorNameMail, String patientEmail)
                          throws Exception {

        Message message = new MimeMessage(mailSession);
        message.setFrom(new InternetAddress(fromEmail, "CareSuite Healthcare"));
        message.setRecipients(Message.RecipientType.TO, InternetAddress.parse(toEmail));
        message.setSubject("Appointment Confirmed with Dr. " + doctorName + " - CareSuite");

        String htmlContent = createPatientEmailTemplate(
            patientName, doctorName, specialization, appointmentDate, bookedSlot, hospitalName
        );

        message.setContent(htmlContent, "text/html; charset=utf-8");
        Transport.send(message);
    }

    void sendDoctorEmail(Session mailSession, String fromEmail, String toEmail, String doctorName, 
                         String patientName, String appointmentDate, String bookedSlot, 
                         String hospitalName, String patientEmail) throws Exception {

        Message message = new MimeMessage(mailSession);
        message.setFrom(new InternetAddress(fromEmail, "CareSuite Healthcare"));
        message.setRecipients(Message.RecipientType.TO, InternetAddress.parse(toEmail));
        message.setSubject("New Appointment: " + patientName + " - " + appointmentDate);

        String htmlContent = createDoctorEmailTemplate(
            doctorName, patientName, appointmentDate, bookedSlot, hospitalName, patientEmail
        );

        message.setContent(htmlContent, "text/html; charset=utf-8");
        Transport.send(message);
    }

    String createPatientEmailTemplate(String patientName, String doctorName, String specialization,
                                      String appointmentDate, String bookedSlot, String hospitalName) {
    	return "<!DOCTYPE html>" +
                "<html lang=\"en\">" +
                "<head>" +
                "    <meta charset=\"UTF-8\">" +
                "    <meta name=\"viewport\" content=\"width=device-width, initial-scale=1.0\">" +
                "    <title>Appointment Confirmation</title>" +
                "    <style>" +
                "        * {" +
                "            margin: 0;" +
                "            padding: 0;" +
                "            box-sizing: border-box;" +
                "        }" +
                "        body {" +
                "            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;" +
                "            line-height: 1.6;" +
                "            color: #111827;" +
                "            background-color: #F9FAFB;" +
                "        }" +
                "        .email-container {" +
                "            max-width: 600px;" +
                "            margin: 0 auto;" +
                "            background: #FFFFFF;" +
                "            border-radius: 12px;" +
                "            overflow: hidden;" +
                "            box-shadow: 0 4px 20px rgba(0, 0, 0, 0.1);" +
                "        }" +
                "        .header {" +
                "            background: linear-gradient(135deg, #8CB369 0%, #5B8C5A 100%);" +
                "            color: #FFFFFF;" +
                "            padding: 40px 30px;" +
                "            text-align: center;" +
                "        }" +
                "        .logo {" +
                "            font-size: 28px;" +
                "            font-weight: 700;" +
                "            margin-bottom: 15px;" +
                "            letter-spacing: 1px;" +
                "        }" +
                "        .logo-icon {" +
                "            color: #FFFFFF;" +
                "            font-size: 32px;" +
                "            margin-right: 10px;" +
                "        }" +
                "        .greeting {" +
                "            font-size: 24px;" +
                "            margin: 20px 0 10px;" +
                "        }" +
                "        .content {" +
                "            padding: 40px 30px;" +
                "        }" +
                "        .confirmation-message {" +
                "            font-size: 18px;" +
                "            color: #111827;" +
                "            margin-bottom: 30px;" +
                "            font-weight: 500;" +
                "        }" +
                "        .appointment-card {" +
                "            background: #F9FAFB;" +
                "            border-radius: 10px;" +
                "            padding: 25px;" +
                "            margin: 25px 0;" +
                "            border-left: 4px solid #8CB369;" +
                "        }" +
                "        .detail-row {" +
                "            display: flex;" +
                "            margin-bottom: 15px;" +
                "            padding-bottom: 15px;" +
                "            border-bottom: 1px solid #E5E7EB;" +
                "        }" +
                "        .detail-label {" +
                "            font-weight: 600;" +
                "            color: #111827;" +
                "            min-width: 150px;" +
                "        }" +
                "        .detail-value {" +
                "            color: #6B7280;" +
                "        }" +
                "        .status-badge {" +
                "            display: inline-block;" +
                "            padding: 8px 16px;" +
                "            background: #E8F5E9;" +
                "            color: #2E7D32;" +
                "            border-radius: 20px;" +
                "            font-weight: 600;" +
                "            font-size: 14px;" +
                "        }" +
                "        .instructions {" +
                "            background: #E8F5E9;" +
                "            padding: 20px;" +
                "            border-radius: 10px;" +
                "            margin: 25px 0;" +
                "        }" +
                "        .instructions h3 {" +
                "            color: #2E7D32;" +
                "            margin-bottom: 15px;" +
                "        }" +
                "        .instructions ul {" +
                "            list-style: none;" +
                "            padding-left: 0;" +
                "        }" +
                "        .instructions li {" +
                "            padding: 8px 0;" +
                "            position: relative;" +
                "            padding-left: 30px;" +
                "        }" +
                "        .instructions li:before {" +
                "            content: '✓';" +
                "            position: absolute;" +
                "            left: 0;" +
                "            color: #8CB369;" +
                "            font-weight: bold;" +
                "        }" +
                "        .cta-button {" +
                "            display: inline-block;" +
                "            background: linear-gradient(135deg, #8CB369 0%, #5B8C5A 100%);" +
                "            color: #FFFFFF;" +
                "            padding: 15px 35px;" +
                "            text-decoration: none;" +
                "            border-radius: 50px;" +
                "            font-weight: 600;" +
                "            font-size: 16px;" +
                "            margin: 20px 0;" +
                "            text-align: center;" +
                "            transition: all 0.3s ease;" +
                "        }" +
                "        .cta-button:hover {" +
                "            transform: translateY(-2px);" +
                "            box-shadow: 0 5px 15px rgba(140, 179, 105, 0.3);" +
                "        }" +
                "        .footer {" +
                "            background: #F9FAFB;" +
                "            padding: 25px 30px;" +
                "            text-align: center;" +
                "            color: #6B7280;" +
                "            border-top: 1px solid #E5E7EB;" +
                "        }" +
                "        .contact-info {" +
                "            margin-top: 15px;" +
                "            font-size: 14px;" +
                "        }" +
                "        .contact-info a {" +
                "            color: #8CB369;" +
                "            text-decoration: none;" +
                "        }" +
                "        @media (max-width: 600px) {" +
                "            .content {" +
                "                padding: 25px 20px;" +
                "            }" +
                "            .detail-row {" +
                "                flex-direction: column;" +
                "            }" +
                "            .detail-label {" +
                "                margin-bottom: 5px;" +
                "            }" +
                "        }" +
                "    </style>" +
                "</head>" +
                "<body>" +
                "    <div class=\"email-container\">" +
                "        <div class=\"header\">" +
                "            <div class=\"logo\">" +
                "                <i class=\"fas fa-heartbeat logo-icon\"></i>" +
                "                CareSuite" +
                "            </div>" +
                "            <div class=\"greeting\">Appointment Confirmed!</div>" +
                "        </div>" +
                "        <div class=\"content\">" +
                "            <div class=\"confirmation-message\">" +
                "                Dear " + patientName + ",<br>" +
                "                Your appointment has been successfully booked with Dr. " + doctorName + "." +
                "            </div>" +
                "            " +
                "            <div class=\"appointment-card\">" +
                "                <div class=\"detail-row\">" +
                "                    <div class=\"detail-label\">Doctor:</div>" +
                "                    <div class=\"detail-value\">Dr. " + doctorName + " (" + specialization + ")</div>" +
                "                </div>" +
                "                <div class=\"detail-row\">" +
                "                    <div class=\"detail-label\">Date & Time:</div>" +
                "                    <div class=\"detail-value\">" + appointmentDate + " at " + bookedSlot + "</div>" +
                "                </div>" +
                "                <div class=\"detail-row\">" +
                "                    <div class=\"detail-label\">Hospital:</div>" +
                "                    <div class=\"detail-value\">" + hospitalName + "</div>" +
                "                </div>" +
                "                <div class=\"detail-row\">" +
                "                    <div class=\"detail-label\">Status:</div>" +
                "                    <div class=\"detail-value\">" +
                "                        <span class=\"status-badge\">Confirmed</span>" +
                "                    </div>" +
                "                </div>" +
                "            </div>" +
                "            " +
                "            <div class=\"instructions\">" +
                "                <h3><i class=\"fas fa-info-circle\"></i> Important Instructions:</h3>" +
                "                <ul>" +
                "                    <li>Please arrive 15 minutes before your appointment time</li>" +
                "                    <li>Bring your ID and any previous medical records</li>" +
                "                    <li>Carry your health insurance card if applicable</li>" +
                "                    <li>Inform us if you need to cancel or reschedule</li>" +
                "                </ul>" +
                "            </div>" +
                "            " +
                "            <div style=\"text-align: center;\">" +
                "                <p>Need to make changes to your appointment?</p>" +
                "                <a href=\"[YOUR_WEBSITE_URL]/appointments.jsp\" class=\"cta-button\">" +
                "                    <i class=\"fas fa-calendar-alt\"></i> Manage Appointments" +
                "                </a>" +
                "            </div>" +
                "        </div>" +
                "        " +
                "        <div class=\"footer\">" +
                "            <p>Thank you for choosing CareSuite for your healthcare needs.</p>" +
                "            <div class=\"contact-info\">" +
                "                <p>Need help? Contact our support team:</p>" +
                "                <p>📧 <a href=\"mailto:support@caresuite.com\">support@caresuite.com</a> | 📞 +1 (555) 123-4567</p>" +
                "            </div>" +
                "            <p style=\"margin-top: 15px; font-size: 12px; color: #9CA3AF;\">" +
                "                This is an automated message. Please do not reply to this email." +
                "            </p>" +
                "        </div>" +
                "    </div>" +
                "</body>" +
                "</html>"; // keep your full template
    }

    String createDoctorEmailTemplate(String doctorName, String patientName, String appointmentDate,
                                     String bookedSlot, String hospitalName, String patientEmail) {
    	return "<!DOCTYPE html>" +
                "<html lang=\"en\">" +
                "<head>" +
                "    <meta charset=\"UTF-8\">" +
                "    <meta name=\"viewport\" content=\"width=device-width, initial-scale=1.0\">" +
                "    <title>New Appointment Notification</title>" +
                "    <style>" +
                "        * {" +
                "            margin: 0;" +
                "            padding: 0;" +
                "            box-sizing: border-box;" +
                "        }" +
                "        body {" +
                "            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;" +
                "            line-height: 1.6;" +
                "            color: #111827;" +
                "            background-color: #F9FAFB;" +
                "        }" +
                "        .email-container {" +
                "            max-width: 600px;" +
                "            margin: 0 auto;" +
                "            background: #FFFFFF;" +
                "            border-radius: 12px;" +
                "            overflow: hidden;" +
                "            box-shadow: 0 4px 20px rgba(0, 0, 0, 0.1);" +
                "        }" +
                "        .header {" +
                "            background: linear-gradient(135deg, #8CB369 0%, #5B8C5A 100%);" +
                "            color: #FFFFFF;" +
                "            padding: 40px 30px;" +
                "            text-align: center;" +
                "        }" +
                "        .logo {" +
                "            font-size: 28px;" +
                "            font-weight: 700;" +
                "            margin-bottom: 15px;" +
                "            letter-spacing: 1px;" +
                "        }" +
                "        .logo-icon {" +
                "            color: #FFFFFF;" +
                "            font-size: 32px;" +
                "            margin-right: 10px;" +
                "        }" +
                "        .greeting {" +
                "            font-size: 24px;" +
                "            margin: 20px 0 10px;" +
                "        }" +
                "        .content {" +
                "            padding: 40px 30px;" +
                "        }" +
                "        .notification-message {" +
                "            font-size: 18px;" +
                "            color: #111827;" +
                "            margin-bottom: 30px;" +
                "            font-weight: 500;" +
                "        }" +
                "        .appointment-card {" +
                "            background: #F9FAFB;" +
                "            border-radius: 10px;" +
                "            padding: 25px;" +
                "            margin: 25px 0;" +
                "            border-left: 4px solid #8CB369;" +
                "        }" +
                "        .detail-row {" +
                "            display: flex;" +
                "            margin-bottom: 15px;" +
                "            padding-bottom: 15px;" +
                "            border-bottom: 1px solid #E5E7EB;" +
                "        }" +
                "        .detail-label {" +
                "            font-weight: 600;" +
                "            color: #111827;" +
                "            min-width: 150px;" +
                "        }" +
                "        .detail-value {" +
                "            color: #6B7280;" +
                "        }" +
                "        .patient-info {" +
                "            background: #E8F5E9;" +
                "            padding: 20px;" +
                "            border-radius: 10px;" +
                "            margin: 25px 0;" +
                "        }" +
                "        .patient-info h3 {" +
                "            color: #2E7D32;" +
                "            margin-bottom: 15px;" +
                "        }" +
                "        .footer {" +
                "            background: #F9FAFB;" +
                "            padding: 25px 30px;" +
                "            text-align: center;" +
                "            color: #6B7280;" +
                "            border-top: 1px solid #E5E7EB;" +
                "        }" +
                "        .contact-info {" +
                "            margin-top: 15px;" +
                "            font-size: 14px;" +
                "        }" +
                "        @media (max-width: 600px) {" +
                "            .content {" +
                "                padding: 25px 20px;" +
                "            }" +
                "            .detail-row {" +
                "                flex-direction: column;" +
                "            }" +
                "            .detail-label {" +
                "                margin-bottom: 5px;" +
                "            }" +
                "        }" +
                "    </style>" +
                "</head>" +
                "<body>" +
                "    <div class=\"email-container\">" +
                "        <div class=\"header\">" +
                "            <div class=\"logo\">" +
                "                <i class=\"fas fa-user-md logo-icon\"></i>" +
                "                CareSuite" +
                "            </div>" +
                "            <div class=\"greeting\">New Appointment Scheduled</div>" +
                "        </div>" +
                "        <div class=\"content\">" +
                "            <div class=\"notification-message\">" +
                "                Dear Dr. " + doctorName + ",<br>" +
                "                A new appointment has been scheduled for you." +
                "            </div>" +
                "            " +
                "            <div class=\"appointment-card\">" +
                "                <div class=\"detail-row\">" +
                "                    <div class=\"detail-label\">Patient:</div>" +
                "                    <div class=\"detail-value\">" + patientName + "</div>" +
                "                </div>" +
                "                <div class=\"detail-row\">" +
                "                    <div class=\"detail-label\">Date & Time:</div>" +
                "                    <div class=\"detail-value\">" + appointmentDate + " at " + bookedSlot + "</div>" +
                "                </div>" +
                "                <div class=\"detail-row\">" +
                "                    <div class=\"detail-label\">Hospital:</div>" +
                "                    <div class=\"detail-value\">" + hospitalName + "</div>" +
                "                </div>" +
                "                <div class=\"detail-row\">" +
                "                    <div class=\"detail-label\">Patient Email:</div>" +
                "                    <div class=\"detail-value\">" + patientEmail + "</div>" +
                "                </div>" +
                "                <div class=\"detail-row\">" +
                "                    <div class=\"detail-label\">Status:</div>" +
                "                    <div class=\"detail-value\">Pending Confirmation</div>" +
                "                </div>" +
                "            </div>" +
                "            " +
                "            <div class=\"patient-info\">" +
                "                <h3><i class=\"fas fa-calendar-check\"></i> Appointment Reminder</h3>" +
                "                <p>Please make sure to update your schedule and prepare any necessary documents for this appointment.</p>" +
                "            </div>" +
                "            " +
                "            <div style=\"text-align: center; margin-top: 30px;\">" +
                "                <p style=\"font-size: 14px; color: #6B7280;\">" +
                "                    You can view and manage all your appointments in the CareSuite Doctor Portal." +
                "                </p>" +
                "            </div>" +
                "        </div>" +
                "        " +
                "        <div class=\"footer\">" +
                "            <p>CareSuite Healthcare Management System</p>" +
                "            <div class=\"contact-info\">" +
                "                <p>For technical support: 📧 support@caresuite.com | 📞 +1 (555) 123-4567</p>" +
                "            </div>" +
                "            <p style=\"margin-top: 15px; font-size: 12px; color: #9CA3AF;\">" +
                "                This is an automated notification from CareSuite." +
                "            </p>" +
                "        </div>" +
                "    </div>" +
                "</body>" +
                "</html>"; // keep your full template
    }
%>


<div class="container mt-5">
    <% if (!isBooked) { %>
        <!-- Booking Form -->
        <div class="row justify-content-center">
            <div class="col-md-6">
                <div class="confirmation-card p-4">
                    <div class="text-center mb-4">
                        <i class="fas fa-calendar-check fa-3x" style="color: var(--primary); margin-bottom: 1rem;"></i>
                        <h3 class="fw-bold" style="color: var(--text-light);">Confirm Your Appointment</h3>
                        <p class="text-muted">Please review the details and select your preferred date</p>
                    </div>
                    
                    <div class="appointment-details">
                        <div class="detail-item">
                            <span class="detail-label">Doctor:</span>
                            <span class="detail-value">Dr. <%= doctorName %></span>
                        </div>
                        <div class="detail-item">
                            <span class="detail-label">Specialization:</span>
                            <span class="detail-value"><%= specialization %></span>
                        </div>
                        <div class="detail-item">
                            <span class="detail-label">Hospital:</span>
                            <span class="detail-value"><%= hospitalName %></span>
                        </div>
                        <div class="detail-item">
                            <span class="detail-label">Available Hours:</span>
                            <span class="detail-value"><%= startTime %> – <%= endTime %></span>
                        </div>
                    </div>
                    
                    <form method="post">
                        <input type="hidden" name="doctor_id" value="<%= doctorId %>">
                        <input type="hidden" name="hospital_id" value="<%= hospitalId %>">
                        <div class="mb-4">
                            <label class="form-label fw-semibold" style="color: var(--text-light);">Select Appointment Date</label>
                            <input type="text"
                                   id="appointmentDate"
                                   class="form-control form-control-lg"
                                   name="appointment_date"
                                   placeholder="Select appointment date"
                                   required>
                            <div class="form-text">Please select a date for your appointment</div>
                        </div>
                       
                        <button type="submit" name="book" class="btn btn-primary w-100 py-3">
                            <i class="fas fa-calendar-check me-2"></i>Confirm & Book Appointment
                        </button>
                    </form>
                </div>
            </div>
        </div>
    <% } else { %>
        <!-- Success Screen -->
        <div class="row justify-content-center">
            <div class="col-md-6">
                <div class="success-screen" id="successScreen">
                    <div class="checkmark-circle pulse-effect">
                        <i class="fas fa-check checkmark"></i>
                    </div>
                    <h3 class="mb-3">Appointment Confirmed!</h3>
                    <p class="mb-4">Your appointment has been successfully booked</p>
                    
                    <div class="appointment-details bg-white text-dark">
                        <div class="detail-item">
                            <span class="detail-label">Doctor:</span>
                            <span class="detail-value">Dr. <%= doctorName %></span>
                        </div>
                        <div class="detail-item">
                            <span class="detail-label">Date & Time:</span>
                            <span class="detail-value"><%= appointmentDate %> at <%= bookedSlot %></span>
                        </div>
                        <div class="detail-item">
                            <span class="detail-label">Hospital:</span>
                            <span class="detail-value"><%= hospitalName %></span>
                        </div>
                        <div class="detail-item">
                            <span class="detail-label">Status:</span>
                            <span class="detail-value text-success">Pending Confirmation</span>
                        </div>
                    </div>
                    
                    <div class="countdown">
                        <i class="fas fa-clock me-2"></i>
                        Redirecting to dashboard in <span id="countdown">5</span> seconds...
                    </div>
                </div>
            </div>
        </div>
        
        <!-- Confetti Elements -->
        <div id="confettiContainer"></div>
        
        <!-- Success Sound -->
        <audio id="successSound" preload="auto">
            <source src="sounds/success.mp3" type="audio/mpeg">
        </audio>
    <% } %>
</div>

<% if (isBooked) { %>
<script>
    document.addEventListener('DOMContentLoaded', function() {
        // Show success screen with animation
        const successScreen = document.getElementById('successScreen');
        successScreen.style.display = 'block';
        
        // Play success sound
        const successSound = document.getElementById('successSound');
        successSound.play().catch(e => console.log('Audio play failed:', e));
        
        // Create confetti effect
        createConfetti();
        
        // Countdown and redirect
        let countdown = 5;
        const countdownElement = document.getElementById('countdown');
        
        const countdownInterval = setInterval(function() {
            countdown--;
            countdownElement.textContent = countdown;
            
            if (countdown <= 0) {
                clearInterval(countdownInterval);
                window.location.href = 'image.jsp?appointmentId=<%= request.getAttribute("appointmentId") %>';
            }
        }, 1000);
        
        // Function to create confetti
        function createConfetti() {
            const container = document.getElementById('confettiContainer');
            const colors = ['#8CB369', '#5B8C5A', '#4a7549', '#3a5d38', '#2a4528'];
            
            for (let i = 0; i < 50; i++) {
                const confetti = document.createElement('div');
                confetti.className = 'confetti';
                confetti.style.left = Math.random() * 100 + 'vw';
                confetti.style.background = colors[Math.floor(Math.random() * colors.length)];
                confetti.style.animation = `confettiFall ${Math.random() * 3 + 2}s linear forwards`;
                container.appendChild(confetti);
                
                // Add confetti animation
                const style = document.createElement('style');
                style.textContent = `
                    @keyframes confettiFall {
                        0% {
                            transform: translateY(-100px) rotate(0deg);
                            opacity: 1;
                        }
                        100% {
                            transform: translateY(100vh) rotate(360deg);
                            opacity: 0;
                        }
                    }
                `;
                document.head.appendChild(style);
            }
        }
    });
</script>
<% } %>
<script>
let availabilityData = {};

// Fetch availability data
fetch('GetDoctorAvailabilityServlet?doctorId=<%= doctorId %>&hospitalId=<%= hospitalId %>')
  .then(res => res.json())
  .then(data => {
      availabilityData = data;
      console.log('Availability data loaded:', data);
      initCalendar();
  })
  .catch(error => {
      console.error('Error loading availability:', error);
      initCalendar();
  });

function initCalendar() {
  const calendar = flatpickr("#appointmentDate", {
    minDate: "today",
    dateFormat: "Y-m-d",
    altInput: true,
    altFormat: "F j, Y",
    onChange: function(selectedDates, dateStr, instance) {
        updateDateInfo(dateStr);
    },
    onDayCreate: function(dObj, dStr, fp, dayElem) {
    	const dateStr = fp.formatDate(dayElem.dateObj, "Y-m-d");

        const info = availabilityData[dateStr];
        
        if (info) {
            dayElem.classList.remove('available', 'limited', 'full', 'leave');
            
            if (info.status === "AVAILABLE") {
                dayElem.classList.add('available');
                dayElem.title = "Available - Good slots remaining";
                dayElem.style.backgroundColor = "#28a745";
                dayElem.style.color = "white";
                dayElem.style.fontWeight = "bold";
                dayElem.innerHTML += '<span class="status-indicator available-dot"></span>';
            } 
            else if (info.status === "LIMITED") {
                dayElem.classList.add('limited');
                dayElem.title = "Limited slots - Book soon";
                dayElem.style.backgroundColor = "#ffc107";
                dayElem.style.color = "#212529";
                dayElem.style.fontWeight = "bold";
                dayElem.innerHTML += '<span class="status-indicator limited-dot"></span>';
            }
            else if (info.status === "FULL") {
                dayElem.classList.add('full');
                dayElem.title = "Fully booked";
                dayElem.style.backgroundColor = "#dc3545";
                dayElem.style.color = "white";
                dayElem.style.opacity = "0.6";
                dayElem.style.textDecoration = "line-through";
                dayElem.innerHTML += '<span class="status-indicator full-dot"></span>';
            }
            else if (info.status === "LEAVE") {
                dayElem.classList.add('leave');
                dayElem.title = "Doctor on leave";
                dayElem.style.backgroundColor = "#6c757d";
                dayElem.style.color = "white";
                dayElem.style.opacity = "0.6";
                dayElem.style.textDecoration = "line-through";
                dayElem.innerHTML += '<span class="status-indicator leave-dot"></span>';
            }
        } else {
            dayElem.classList.add('unknown');
            dayElem.title = "Availability unknown";
            dayElem.style.backgroundColor = "#f8f9fa";
            dayElem.innerHTML += '<span class="status-indicator unknown-dot"></span>';
        }
    }
  });

  addCalendarLegend();
}

function updateDateInfo(dateStr) {
    const info = availabilityData[dateStr];
    const legend = document.getElementById('dateInfo');
    
    if (!legend) return;
    
    if (info) {
        let message = "";
        let className = "";
        
        switch(info.status) {
            case "AVAILABLE":
                message = `<i class="fas fa-check-circle text-success"></i> ${info.availableSlots} slots available`;
                className = "text-success";
                break;
            case "LIMITED":
                message = `<i class="fas fa-exclamation-triangle text-warning"></i> Only ${info.availableSlots} slots left`;
                className = "text-warning";
                break;
            case "FULL":
                message = `<i class="fas fa-times-circle text-danger"></i> Fully booked`;
                className = "text-danger";
                break;
            case "LEAVE":
                message = `<i class="fas fa-calendar-times text-secondary"></i> Doctor on leave`;
                className = "text-secondary";
                break;
        }
        
        legend.innerHTML = `<span class="${className} fw-bold">${message}</span>`;
    } else {
        legend.innerHTML = `<span class="text-muted"><i class="fas fa-question-circle"></i> Availability unknown for this date</span>`;
    }
}

function addCalendarLegend() {
    if (document.querySelector('.calendar-legend')) return;
    
    const legendHTML = `
        <div class="calendar-legend">
            <h6><i class="fas fa-info-circle"></i> Date Availability Legend</h6>
            <div class="legend-container">
                <div class="legend-item">
                    <span class="legend-indicator available"></span>
                    <span>Available (Good slots)</span>
                </div>
                <div class="legend-item">
                    <span class="legend-indicator limited"></span>
                    <span>Limited slots</span>
                </div>
                <div class="legend-item">
                    <span class="legend-indicator full"></span>
                    <span>Fully booked</span>
                </div>
                <div class="legend-item">
                    <span class="legend-indicator leave"></span>
                    <span>Doctor on leave</span>
                </div>
                <div class="legend-item">
                    <span class="legend-indicator unknown"></span>
                    <span>Unknown</span>
                </div>
            </div>
            <div id="dateInfo" class="small"></div>
        </div>
    `;
    
    const dateInput = document.querySelector('#appointmentDate');
    if (dateInput && dateInput.parentNode) {
        dateInput.parentNode.insertAdjacentHTML('afterend', legendHTML);
    }
}

// Add CSS for status indicators
const style = document.createElement('style');
style.textContent = `
    .status-indicator {
        position: absolute;
        bottom: 2px;
        right: 2px;
        width: 6px;
        height: 6px;
        border-radius: 50%;
    }
    .available-dot { background-color: #28a745; }
    .limited-dot { background-color: #ffc107; }
    .full-dot { background-color: #dc3545; }
    .leave-dot { background-color: #6c757d; }
    .unknown-dot { background-color: #adb5bd; }
    
    .calendar-legend {
        font-size: 0.85rem;
    }
    .legend-item {
        display: inline-flex;
        align-items: center;
        gap: 5px;
    }
    
    .flatpickr-day {
        position: relative;
    }
    .flatpickr-day.available:hover {
        background-color: #218838 !important;
    }
    .flatpickr-day.limited:hover {
        background-color: #e0a800 !important;
    }
    .flatpickr-day.selected {
        background-color: var(--primary) !important;
        border-color: var(--primary) !important;
    }
    .flatpickr-day.disabled {
        color: var(--text-gray-light) !important;
        cursor: not-allowed;
    }
`;
document.head.appendChild(style);
</script>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>