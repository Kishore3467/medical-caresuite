<%@ page import="java.sql.*, java.util.*, java.text.*" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import ="javax.servlet.http.*" %>
<%@ page import="jakarta.mail.*, jakarta.mail.internet.*" %>
<%@ page import="java.math.BigDecimal" %>

<%@ page import="javax.servlet.http.Part, java.util.*, java.io.*, java.sql.*" %>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Confirm Appointment - Payment</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/flatpickr/dist/flatpickr.min.css">
    <script src="https://cdn.jsdelivr.net/npm/flatpickr"></script>
    <!-- Razorpay Checkout -->
    <script src="https://checkout.razorpay.com/v1/checkout.js"></script>
    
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
            justify-content: space-between;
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
        
        .fee-amount {
            color: var(--primary);
            font-weight: 700;
            font-size: 1.2rem;
        }
        
        .total-section {
            background: linear-gradient(135deg, rgba(140, 179, 105, 0.1) 0%, rgba(91, 140, 90, 0.1) 100%);
            border-radius: 10px;
            padding: 1rem;
            margin-top: 1rem;
            border: 1px dashed var(--primary);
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
        
        .btn-primary:disabled {
            opacity: 0.6;
            cursor: not-allowed;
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
        
        /* Calendar Styles */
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
        
        .flatpickr-days {
            display: flex !important;
            flex-wrap: wrap !important;
        }

        .flatpickr-day {
            margin: 6px !important;
            width: calc((100% / 7) - 12px) !important;
            max-width: calc((100% / 7) - 12px) !important;
            flex-basis: calc((100% / 7) - 12px) !important;
            height: 44px;
            line-height: 44px;
            border-radius: 10px;
            position: relative;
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

        .flatpickr-day.available {
            background: #28a745 !important;
            color: var(--white) !important;
            font-weight: 600;
        }

        .flatpickr-day.limited {
            background: #ffc107 !important;
            color: var(--text-light) !important;
            font-weight: 600;
        }

        .flatpickr-day.full {
            background: #dc3545 !important;
            color: var(--white) !important;
            opacity: 0.7;
            text-decoration: line-through;
            cursor: not-allowed !important;
        }

        .flatpickr-day.leave {
            background: #6c757d !important;
            color: var(--white) !important;
            opacity: 0.6;
            text-decoration: line-through;
            cursor: not-allowed !important;
        }

        .flatpickr-day.selected {
            background: linear-gradient(135deg, var(--primary) 0%, var(--primary-hover) 100%) !important;
            border-color: var(--primary) !important;
            color: var(--white) !important;
            font-weight: 600;
            box-shadow: 0 4px 12px rgba(140, 179, 105, 0.3);
        }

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

        .legend-indicator {
            width: 16px;
            height: 16px;
            border-radius: 50%;
            border: 2px solid var(--white);
            box-shadow: 0 2px 4px rgba(0, 0, 0, 0.1);
        }

        .legend-indicator.available {
            background: #28a745;
        }

        .legend-indicator.limited {
            background: #ffc107;
        }

        .legend-indicator.full {
            background: #dc3545;
        }

        .legend-indicator.leave {
            background: #6c757d;
        }

        #dateInfo {
            padding: 12px;
            background: var(--surface-light);
            border-radius: 8px;
            border-left: 4px solid var(--primary);
            margin-top: 10px;
            animation: fadeIn 0.3s ease;
        }
        
        .payment-badge {
            background: #E8F5E9;
            color: #2E7D32;
            padding: 5px 10px;
            border-radius: 20px;
            font-size: 0.85rem;
            font-weight: 600;
        }
        
        .payment-processing {
            position: fixed;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            background: rgba(0, 0, 0, 0.5);
            display: none;
            justify-content: center;
            align-items: center;
            z-index: 9999;
        }
        
        .payment-spinner {
            background: white;
            padding: 30px;
            border-radius: 15px;
            text-align: center;
        }
        
        .spinner-border {
            color: var(--primary);
            width: 3rem;
            height: 3rem;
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
    int patient_ID = 0;
    int appointmentId = -1;
    
    // Razorpay configuration - Replace with your actual keys
    String razorpayKeyId = "rzp_live_RQyQuv9T5qsyyv"; // Your Razorpay Key ID
    
    Connection conn = null;
    PreparedStatement ps = null;
    ResultSet rs = null;
    
    String doctorName = "", specialization = "", hospitalName = "", doctorEmail = "";
    Time startTime = null, endTime = null;
    String bookedSlot = "";
    String appointmentDate = "";
    boolean isBooked = false;
    boolean paymentSuccess = false;
    
    // Variables for consultation fee
    BigDecimal consultationFee = BigDecimal.ZERO;
    DecimalFormat currencyFormat = new DecimalFormat("#,###.00");
    
    // Patient details for Razorpay
    String patientName = "", patientEmail = "", patientPhone = "";

    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        conn = DriverManager.getConnection(
                "jdbc:mysql://findmyflat-db-poc.mysql.database.azure.com:3306/mediconnect" +
                "?useSSL=true&requireSSL=true&verifyServerCertificate=false&allowPublicKeyRetrieval=true",
                "fmfadmin",
                "@Azure#2025Db!"
            );
        
        // Get patient details
        ps = conn.prepareStatement(
            "SELECT p.id, u.name, u.email, p.contact FROM patients p " +
            "JOIN users u ON p.user_id = u.id WHERE p.user_id = ?"
        );
        ps.setInt(1, patientId);
        rs = ps.executeQuery();
        if (rs.next()) {
            patient_ID = rs.getInt("id");
            patientName = rs.getString("name");
            patientEmail = rs.getString("email");
            patientPhone = rs.getString("contact");
        }
        rs.close(); ps.close();
        
        // Doctor info with consultation fee
        ps = conn.prepareStatement("SELECT name, specialization, consultation_fee, email FROM doctors WHERE id = ?");
        ps.setInt(1, doctorId);
        rs = ps.executeQuery();
        if (rs.next()) {
            doctorName = rs.getString("name");
            specialization = rs.getString("specialization");
            consultationFee = rs.getBigDecimal("consultation_fee");
            doctorEmail = rs.getString("email");
            if (consultationFee == null) {
                consultationFee = BigDecimal.ZERO;
            }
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

        // Check if this is a payment success callback
        String paymentId = request.getParameter("razorpay_payment_id");
        String razorpayOrderId = request.getParameter("razorpay_order_id");
        String signature = request.getParameter("razorpay_signature");
        
        if (paymentId != null && razorpayOrderId != null && signature != null) {
            // Payment successful - proceed with booking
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

            // Insert booking with consultation fee and payment details
            ps = conn.prepareStatement(
                "INSERT INTO appointments (patient_id, doctor_id, hospital_id, appointment_date, appointment_time, consultation_fee, payment_id, payment_status, status) VALUES (?, ?, ?, ?, ?, ?, ?, 'paid', 'confirmed')",
                Statement.RETURN_GENERATED_KEYS);
            ps.setInt(1, patient_ID);
            ps.setInt(2, doctorId);
            ps.setInt(3, hospitalId);
            ps.setString(4, appointmentDate);
            ps.setTime(5, newAppointmentTime);
            ps.setBigDecimal(6, consultationFee);
            ps.setString(7, paymentId);
            ps.executeUpdate();
            
            // Get Generated Appointment ID
            ResultSet generatedKeys = ps.getGeneratedKeys();
            if (generatedKeys.next()) {
                appointmentId = generatedKeys.getInt(1);
                request.setAttribute("appointmentId", appointmentId);
            }
            generatedKeys.close();

            bookedSlot = newAppointmentTime.toString();
            paymentSuccess = true;
            isBooked = true;
            
            // ---- EMAIL NOTIFICATION ----
            try {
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
                appointmentDate, bookedSlot, hospitalName, doctorEmail, patientEmail, 
                consultationFee, currencyFormat, paymentId, String.valueOf(appointmentId));
                
                sendDoctorEmail(mailSession, user, doctorEmail, doctorName, patientName, 
                              appointmentDate, bookedSlot, hospitalName, patientEmail, consultationFee, currencyFormat, paymentId);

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
        String bookedSlot, String hospitalName, String doctorEmail, String patientEmail,
        BigDecimal consultationFee, DecimalFormat currencyFormat, String paymentId,
        String appointmentId) throws Exception {

        Message message = new MimeMessage(mailSession);
        message.setFrom(new InternetAddress(fromEmail, "CareSuite Healthcare"));
        message.setRecipients(Message.RecipientType.TO, InternetAddress.parse(toEmail));
        message.setSubject("Appointment Confirmed with Dr. " + doctorName + " - Payment Successful");

        String htmlContent = createPatientEmailTemplate(
        	    patientName, doctorName, specialization, appointmentDate, bookedSlot, hospitalName, 
        	    consultationFee, currencyFormat, paymentId, appointmentId  // Added appointmentId here
        	);

        message.setContent(htmlContent, "text/html; charset=utf-8");
        Transport.send(message);
    }

    void sendDoctorEmail(Session mailSession, String fromEmail, String toEmail, String doctorName, 
                         String patientName, String appointmentDate, String bookedSlot, 
                         String hospitalName, String patientEmail, BigDecimal consultationFee, 
                         DecimalFormat currencyFormat, String paymentId) throws Exception {

        Message message = new MimeMessage(mailSession);
        message.setFrom(new InternetAddress(fromEmail, "CareSuite Healthcare"));
        message.setRecipients(Message.RecipientType.TO, InternetAddress.parse(toEmail));
        message.setSubject("New Appointment: " + patientName + " - Payment Received");

        String htmlContent = createDoctorEmailTemplate(
            doctorName, patientName, appointmentDate, bookedSlot, hospitalName, patientEmail, consultationFee, currencyFormat, paymentId
        );

        message.setContent(htmlContent, "text/html; charset=utf-8");
        Transport.send(message);
    }

    String createPatientEmailTemplate(String patientName, String doctorName, String specialization,
            String appointmentDate, String bookedSlot, String hospitalName,
            BigDecimal consultationFee, DecimalFormat currencyFormat, 
            String paymentId, String appointmentId) throws Exception {

// Parse date and time for calendar integration
SimpleDateFormat dateFormat = new SimpleDateFormat("yyyy-MM-dd");
SimpleDateFormat timeFormat = new SimpleDateFormat("HH:mm:ss");
SimpleDateFormat calendarDateFormat = new SimpleDateFormat("yyyyMMdd");
SimpleDateFormat calendarTimeFormat = new SimpleDateFormat("HHmmss");

java.util.Date date = dateFormat.parse(appointmentDate);
java.util.Date time = timeFormat.parse(bookedSlot);

// Combine date and time
Calendar startCal = Calendar.getInstance();
startCal.setTime(date);
Calendar timeCal = Calendar.getInstance();
timeCal.setTime(time);
startCal.set(Calendar.HOUR_OF_DAY, timeCal.get(Calendar.HOUR_OF_DAY));
startCal.set(Calendar.MINUTE, timeCal.get(Calendar.MINUTE));

// End time (appointment duration: 30 minutes)
Calendar endCal = (Calendar) startCal.clone();
endCal.add(Calendar.MINUTE, 30);

// Format for calendar links
String startDateStr = calendarDateFormat.format(startCal.getTime());
String startTimeStr = calendarTimeFormat.format(startCal.getTime());
String endTimeStr = calendarTimeFormat.format(endCal.getTime());

String startDateTime = startDateStr + "T" + startTimeStr + "00";
String endDateTime = startDateStr + "T" + endTimeStr + "00";

// Create event details
String eventTitle = "Appointment with Dr. " + doctorName;
String eventDescription = "Consultation with Dr. " + doctorName + " (" + specialization + ")\\n\\n" +
      "Payment ID: " + paymentId + "\\n" +
      "Amount Paid: ₹ " + currencyFormat.format(consultationFee);
String eventLocation = hospitalName.replace(" ", "+");

// Google Calendar link
String googleCalendarLink = "https://calendar.google.com/calendar/render?action=TEMPLATE" +
"&text=" + java.net.URLEncoder.encode(eventTitle, "UTF-8") +
"&dates=" + startDateTime + "/" + endDateTime +
"&details=" + java.net.URLEncoder.encode(eventDescription.replace("\\n", "\n"), "UTF-8") +
"&location=" + eventLocation +
"&sf=true&output=xml";

// Outlook Calendar link
String outlookCalendarLink = "https://outlook.live.com/calendar/0/deeplink/compose" +
"?subject=" + java.net.URLEncoder.encode(eventTitle, "UTF-8") +
"&startdt=" + startCal.getTime().toInstant().toString() +
"&enddt=" + endCal.getTime().toInstant().toString() +
"&body=" + java.net.URLEncoder.encode(eventDescription.replace("\\n", "\n"), "UTF-8") +
"&location=" + eventLocation +
"&allday=false";

// iCal format for downloadable .ics file
String icalContent = "BEGIN:VCALENDAR\n" +
"VERSION:2.0\n" +
"PRODID:-//CareSuite//Healthcare//EN\n" +
"BEGIN:VEVENT\n" +
"UID:" + paymentId + "@caresuite.com\n" +
"DTSTAMP:" + startDateTime + "Z\n" +
"DTSTART:" + startDateTime + "Z\n" +
"DTEND:" + endDateTime + "Z\n" +
"SUMMARY:Appointment with Dr. " + doctorName + "\n" +
"DESCRIPTION:Consultation with Dr. " + doctorName + " (" + specialization + ")\\n\\nPayment ID: " + paymentId + "\\nAmount: ₹ " + currencyFormat.format(consultationFee) + "\n" +
"LOCATION:" + hospitalName + "\n" +
"STATUS:CONFIRMED\n" +
"SEQUENCE:0\n" +
"BEGIN:VALARM\n" +
"TRIGGER:-PT30M\n" +
"ACTION:DISPLAY\n" +
"DESCRIPTION:Reminder: Appointment with Dr. " + doctorName + " in 30 minutes\n" +
"END:VALARM\n" +
"END:VEVENT\n" +
"END:VCALENDAR";

// Encode iCal content for data URI
String encodedIcal = java.net.URLEncoder.encode(icalContent, "UTF-8").replace("+", "%20");

String formattedFee = currencyFormat.format(consultationFee);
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
"        .fee-amount {" +
"            color: #8CB369;" +
"            font-weight: 700;" +
"            font-size: 1.2rem;" +
"        }" +
"        .total-section {" +
"            background: linear-gradient(135deg, rgba(140, 179, 105, 0.1) 0%, rgba(91, 140, 90, 0.1) 100%);" +
"            border-radius: 10px;" +
"            padding: 1rem;" +
"            margin-top: 1rem;" +
"            border: 1px dashed #8CB369;" +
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
"        .payment-success {" +
"            background: #28a745;" +
"            color: white;" +
"            padding: 5px 10px;" +
"            border-radius: 5px;" +
"            font-weight: 600;" +
"        }" +
"        .calendar-widget {" +
"            background: #FFFFFF;" +
"            border-radius: 12px;" +
"            padding: 25px;" +
"            margin: 30px 0;" +
"            border: 2px solid #E5E7EB;" +
"            box-shadow: 0 4px 12px rgba(0, 0, 0, 0.05);" +
"        }" +
"        .calendar-widget h3 {" +
"            color: #111827;" +
"            font-size: 18px;" +
"            margin-bottom: 20px;" +
"            display: flex;" +
"            align-items: center;" +
"            gap: 10px;" +
"        }" +
"        .calendar-widget h3 i {" +
"            color: #8CB369;" +
"            font-size: 24px;" +
"        }" +
"        .calendar-buttons {" +
"            display: flex;" +
"            flex-wrap: wrap;" +
"            gap: 12px;" +
"            margin-bottom: 20px;" +
"        }" +
"        .calendar-btn {" +
"            flex: 1;" +
"            min-width: 160px;" +
"            display: inline-flex;" +
"            align-items: center;" +
"            justify-content: center;" +
"            gap: 10px;" +
"            padding: 14px 20px;" +
"            border-radius: 50px;" +
"            text-decoration: none;" +
"            font-weight: 600;" +
"            font-size: 15px;" +
"            transition: all 0.3s ease;" +
"            border: 1px solid #E5E7EB;" +
"            background: #F9FAFB;" +
"            color: #111827;" +
"        }" +
"        .calendar-btn:hover {" +
"            transform: translateY(-2px);" +
"            box-shadow: 0 5px 15px rgba(0, 0, 0, 0.1);" +
"        }" +
"        .calendar-btn.google {" +
"            background: #4285F4;" +
"            color: white;" +
"            border: none;" +
"        }" +
"        .calendar-btn.google:hover {" +
"            background: #3367D6;" +
"        }" +
"        .calendar-btn.outlook {" +
"            background: #0078D4;" +
"            color: white;" +
"            border: none;" +
"        }" +
"        .calendar-btn.outlook:hover {" +
"            background: #106EBE;" +
"        }" +
"        .calendar-btn.ical {" +
"            background: #8CB369;" +
"            color: white;" +
"            border: none;" +
"        }" +
"        .calendar-btn.ical:hover {" +
"            background: #5B8C5A;" +
"        }" +
"        .calendar-btn i {" +
"            font-size: 18px;" +
"        }" +
"        .reminder-info {" +
"            background: #F3F4F6;" +
"            border-radius: 8px;" +
"            padding: 15px;" +
"            margin-top: 20px;" +
"            font-size: 14px;" +
"            color: #4B5563;" +
"            display: flex;" +
"            align-items: center;" +
"            gap: 10px;" +
"        }" +
"        .reminder-info i {" +
"            color: #8CB369;" +
"            font-size: 20px;" +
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
"            .calendar-buttons {" +
"                flex-direction: column;" +
"            }" +
"            .calendar-btn {" +
"                width: 100%;" +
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
"            <div class=\"greeting\">Payment Successful! Appointment Confirmed</div>" +
"        </div>" +
"        <div class=\"content\">" +
"            <div class=\"confirmation-message\">" +
"                Dear " + patientName + ",<br>" +
"                Your payment has been received and appointment is confirmed with Dr. " + doctorName + "." +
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
"                    <div class=\"detail-label\">Duration:</div>" +
"                    <div class=\"detail-value\">30 minutes</div>" +
"                </div>" +
"                <div class=\"detail-row\">" +
"                    <div class=\"detail-label\">Hospital:</div>" +
"                    <div class=\"detail-value\">" + hospitalName + "</div>" +
"                </div>" +
"                <div class=\"total-section\">" +
"                    <div class=\"detail-row\" style=\"border-bottom: none;\">" +
"                        <div class=\"detail-label\">Amount Paid:</div>" +
"                        <div class=\"detail-value fee-amount\">₹ " + formattedFee + "</div>" +
"                    </div>" +
"                </div>" +
"                <div class=\"detail-row\">" +
"                    <div class=\"detail-label\">Payment ID:</div>" +
"                    <div class=\"detail-value\"><small>" + paymentId + "</small></div>" +
"                </div>" +
"                <div class=\"detail-row\">" +
"                    <div class=\"detail-label\">Payment Status:</div>" +
"                    <div class=\"detail-value\">" +
"                        <span class=\"payment-success\">PAID</span>" +
"                    </div>" +
"                </div>" +
"                <div class=\"detail-row\">" +
"                    <div class=\"detail-label\">Appointment Status:</div>" +
"                    <div class=\"detail-value\">" +
"                        <span class=\"status-badge\">Confirmed</span>" +
"                    </div>" +
"                </div>" +
"            </div>" +
"            " +
"            <!-- Calendar Widget -->" +
"            <div class=\"calendar-widget\">" +
"                <h3>" +
"                    <i class=\"fas fa-calendar-plus\"></i>" +
"                    Add to Calendar" +
"                </h3>" +
"                <div class=\"calendar-buttons\">" +
"                    <a href=\"" + googleCalendarLink + "\" target=\"_blank\" class=\"calendar-btn google\">" +
"                        <i class=\"fab fa-google\"></i> Google Calendar" +
"                    </a>" +
"                    <a href=\"" + outlookCalendarLink + "\" target=\"_blank\" class=\"calendar-btn outlook\">" +
"                        <i class=\"fab fa-microsoft\"></i> Outlook" +
"                    </a>" +
"                    <a href=\"data:text/calendar;charset=utf-8," + encodedIcal + "\" download=\"appointment_" + appointmentId + ".ics\" class=\"calendar-btn ical\">" +
"                        <i class=\"fas fa-download\"></i> Download .ics" +
"                    </a>" +
"                </div>" +
"                <div class=\"reminder-info\">" +
"                    <i class=\"fas fa-bell\"></i>" +
"                    <span>You'll receive a reminder 30 minutes before your appointment</span>" +
"                </div>" +
"            </div>" +
"            " +
"            <div class=\"instructions\">" +
"                <h3><i class=\"fas fa-info-circle\"></i> Important Instructions:</h3>" +
"                <ul>" +
"                    <li>Please arrive 15 minutes before your appointment time</li>" +
"                    <li>Bring your ID and any previous medical records</li>" +
"                    <li>Carry your health insurance card if applicable</li>" +
"                    <li>Inform us if you need to cancel or reschedule (48 hours notice required)</li>" +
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
"</html>";
}

    String createDoctorEmailTemplate(String doctorName, String patientName, String appointmentDate,
                                     String bookedSlot, String hospitalName, String patientEmail,
                                     BigDecimal consultationFee, DecimalFormat currencyFormat, String paymentId) {
        String formattedFee = currencyFormat.format(consultationFee);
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
                "        .fee-amount {" +
                "            color: #8CB369;" +
                "            font-weight: 700;" +
                "            font-size: 1.2rem;" +
                "        }" +
                "        .total-section {" +
                "            background: linear-gradient(135deg, rgba(140, 179, 105, 0.1) 0%, rgba(91, 140, 90, 0.1) 100%);" +
                "            border-radius: 10px;" +
                "            padding: 1rem;" +
                "            margin-top: 1rem;" +
                "            border: 1px dashed #8CB369;" +
                "        }" +
                "        .payment-success {" +
                "            background: #28a745;" +
                "            color: white;" +
                "            padding: 5px 10px;" +
                "            border-radius: 5px;" +
                "            font-weight: 600;" +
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
                "            <div class=\"greeting\">New Appointment Scheduled - Payment Received</div>" +
                "        </div>" +
                "        <div class=\"content\">" +
                "            <div class=\"notification-message\">" +
                "                Dear Dr. " + doctorName + ",<br>" +
                "                A new appointment has been scheduled with payment completed." +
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
                "                <div class=\"total-section\">" +
                "                    <div class=\"detail-row\" style=\"border-bottom: none;\">" +
                "                        <div class=\"detail-label\">Consultation Fee:</div>" +
                "                        <div class=\"detail-value fee-amount\">₹ " + formattedFee + "</div>" +
                "                    </div>" +
                "                </div>" +
                "                <div class=\"detail-row\">" +
                "                    <div class=\"detail-label\">Payment ID:</div>" +
                "                    <div class=\"detail-value\"><small>" + paymentId + "</small></div>" +
                "                </div>" +
                "                <div class=\"detail-row\">" +
                "                    <div class=\"detail-label\">Payment Status:</div>" +
                "                    <div class=\"detail-value\">" +
                "                        <span class=\"payment-success\">PAID</span>" +
                "                    </div>" +
                "                </div>" +
                "                <div class=\"detail-row\">" +
                "                    <div class=\"detail-label\">Appointment Status:</div>" +
                "                    <div class=\"detail-value\">Confirmed</div>" +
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
                "</html>";
    }
%>

<!-- Payment Processing Overlay -->
<div class="payment-processing" id="paymentProcessing">
    <div class="payment-spinner">
        <div class="spinner-border mb-3" role="status">
            <span class="visually-hidden">Processing...</span>
        </div>
        <h5>Processing Payment...</h5>
        <p class="text-muted">Please do not close this window</p>
    </div>
</div>

<div class="container mt-5">
    <% if (!isBooked) { %>
        <!-- Booking Form -->
        <div class="row justify-content-center">
            <div class="col-md-6">
                <div class="confirmation-card p-4">
                    <div class="text-center mb-4">
                        <i class="fas fa-calendar-check fa-3x" style="color: var(--primary); margin-bottom: 1rem;"></i>
                        <h3 class="fw-bold" style="color: var(--text-light);">Confirm Your Appointment</h3>
                        <p class="text-muted">Please review the details and complete payment</p>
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
                        <div class="detail-item total-section">
                            <span class="detail-label">Consultation Fee:</span>
                            <span class="detail-value fee-amount">₹ <%= currencyFormat.format(consultationFee) %></span>
                        </div>
                    </div>
                    
                    <form id="bookingForm" method="post" action="confirm_appointment.jsp">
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
                       
                        <button type="button" id="payBtn" class="btn btn-primary w-100 py-3" onclick="initiatePayment()" disabled>
                            <i class="fas fa-credit-card me-2"></i>Pay via UPI • ₹ <%= currencyFormat.format(consultationFee) %>
                        </button>
                        
                        <p class="text-muted mt-3 text-center" style="font-size:14px;">
                            <i class="fas fa-google-pay me-1"></i> Google Pay • PhonePe • Paytm • BHIM
                        </p>
                    </form>
                </div>
            </div>
        </div>
    <% } else if (isBooked && paymentSuccess) { %>
        <!-- Success Screen -->
        <div class="row justify-content-center">
            <div class="col-md-6">
                <div class="success-screen" id="successScreen">
                    <div class="checkmark-circle pulse-effect">
                        <i class="fas fa-check checkmark"></i>
                    </div>
                    <h3 class="mb-3">Payment Successful!</h3>
                    <p class="mb-4">Your appointment has been confirmed</p>
                    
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
                        <div class="detail-item total-section">
                            <span class="detail-label">Amount Paid:</span>
                            <span class="detail-value fee-amount">₹ <%= currencyFormat.format(consultationFee) %></span>
                        </div>
                        <div class="detail-item">
                            <span class="detail-label">Payment ID:</span>
                            <span class="detail-value"><small><%= request.getParameter("razorpay_payment_id") %></small></span>
                        </div>
                        <div class="detail-item">
                            <span class="detail-label">Payment Status:</span>
                            <span class="detail-value text-success"><i class="fas fa-check-circle"></i> Paid</span>
                        </div>
                        <div class="detail-item">
                            <span class="detail-label">Appointment Status:</span>
                            <span class="detail-value text-success">Confirmed</span>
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

<% if (isBooked && paymentSuccess) { %>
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
                window.location.href = 'patient-dashboard.jsp';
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
let selectedDate = '';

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
        selectedDate = dateStr;
        updateDateInfo(dateStr);
        checkDateAvailability(dateStr);
    },
    onDayCreate: function(dObj, dStr, fp, dayElem) {
        const dateStr = fp.formatDate(dayElem.dateObj, "Y-m-d");

        const info = availabilityData[dateStr];
        
        if (info) {
            dayElem.classList.remove('available', 'limited', 'full', 'leave');
            
            if (info.status === "AVAILABLE") {
                dayElem.classList.add('available');
                dayElem.title = "Available - Good slots remaining";
                dayElem.innerHTML += '<span class="status-indicator"></span>';
            } 
            else if (info.status === "LIMITED") {
                dayElem.classList.add('limited');
                dayElem.title = "Limited slots - Book soon";
                dayElem.innerHTML += '<span class="status-indicator"></span>';
            }
            else if (info.status === "FULL") {
                dayElem.classList.add('full');
                dayElem.title = "Fully booked";
                dayElem.innerHTML += '<span class="status-indicator"></span>';
            }
            else if (info.status === "LEAVE") {
                dayElem.classList.add('leave');
                dayElem.title = "Doctor on leave";
                dayElem.innerHTML += '<span class="status-indicator"></span>';
            }
        } else {
            dayElem.classList.add('unknown');
            dayElem.title = "Availability unknown";
            dayElem.innerHTML += '<span class="status-indicator"></span>';
        }
    }
  });

  addCalendarLegend();
}

function checkDateAvailability(dateStr) {
    const info = availabilityData[dateStr];
    const payBtn = document.getElementById('payBtn');
    
    if (info && (info.status === "AVAILABLE" || info.status === "LIMITED")) {
        payBtn.disabled = false;
        payBtn.classList.add('pulse-effect');
    } else {
        payBtn.disabled = true;
        payBtn.classList.remove('pulse-effect');
        if (info) {
            alert('Selected date is not available for booking. Please choose another date.');
        }
    }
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

function initiatePayment() {
    if (!selectedDate) {
        alert('Please select an appointment date');
        return;
    }
    
    const info = availabilityData[selectedDate];
    if (!info || (info.status !== "AVAILABLE" && info.status !== "LIMITED")) {
        alert('Selected date is not available for booking');
        return;
    }
    
    // Show payment processing overlay
    document.getElementById('paymentProcessing').style.display = 'flex';
    
    // Razorpay options
    var options = {
        key: "<%= razorpayKeyId %>",
        amount: <%= consultationFee.multiply(new BigDecimal(100)).intValue() %>, // Amount in paise
        currency: "INR",
        name: "CareSuite Healthcare",
        description: "Consultation with Dr. <%= doctorName %>",
        image: "uploads/d1.png", // Add your logo URL
        
        // Enable only UPI methods
        method: {
            upi: true,
            card: false,
            netbanking: false,
            wallet: false
        },
        
        prefill: {
            name: "<%= patientName %>",
            email: "<%= patientEmail %>",
            contact: "<%= patientPhone != null ? patientPhone : "" %>"
        },
        
        notes: {
            doctor_id: "<%= doctorId %>",
            hospital_id: "<%= hospitalId %>",
            patient_id: "<%= patient_ID %>",
            appointment_date: selectedDate
        },
        
        theme: {
            color: "#8CB369"
        },
        
        handler: function (response) {
            // Payment successful - redirect to confirmation page with payment details
            window.location.href = 'confirmAppointment.jsp?doctor_id=<%= doctorId %>&hospital_id=<%= hospitalId %>&appointment_date=' + encodeURIComponent(selectedDate) + '&razorpay_payment_id=' + response.razorpay_payment_id + '&razorpay_order_id=' + response.razorpay_order_id + '&razorpay_signature=' + response.razorpay_signature;
        },
        
        modal: {
            ondismiss: function() {
                // Payment cancelled or closed
                document.getElementById('paymentProcessing').style.display = 'none';
            }
        }
    };
    
    var rzp = new Razorpay(options);
    rzp.open();
}
</script>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>