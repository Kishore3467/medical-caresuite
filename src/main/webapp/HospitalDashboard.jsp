<%@ page language="java" contentType="text/html; charset=UTF-8" %>
<%@ page import="java.sql.*, java.util.*" %>
<%@ page import="com.hospital.util.DBConnection" %>
<%@ page import="javax.servlet.http.HttpSession" %>
<%
    // ===== AJAX: Room Number Check =====
    if ("checkRoomNumber".equals(request.getParameter("action"))) {

        response.setContentType("application/json");
        String roomNumber = request.getParameter("room_number");
        int hId = Integer.parseInt(request.getParameter("hospital_id"));

        boolean exists = false;
        Connection ajaxCon = null;

        try {
            ajaxCon = DBConnection.getConnection();
            PreparedStatement psAjax = ajaxCon.prepareStatement(
                "SELECT room_id FROM rooms WHERE hospital_id=? AND room_number=?"
            );
            psAjax.setInt(1, hId);
            psAjax.setString(2, roomNumber);

            ResultSet rsAjax = psAjax.executeQuery();
            if (rsAjax.next()) {
                exists = true;
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            if (ajaxCon != null) try { ajaxCon.close(); } catch(Exception e){}
        }

        out.print("{\"exists\":" + exists + "}");
        return; // ⛔ STOP JSP rendering here
    }
%>


<%
//--- Session & role check ---
if(session == null || session.getAttribute("user_id") == null || !"hospital".equals(session.getAttribute("role"))) {
    response.sendRedirect("login.jsp");
    return;
}

Integer hid = (Integer) session.getAttribute("hospital_id");
if(hid == null) {
    response.sendRedirect("login.jsp");
    return;
}

// ✅ FIX: define hospitalId EARLY
int hospitalId = hid.intValue();

// ===== Subscription validation =====
boolean hasActiveSubscription = false;

Connection subCon = null;
try {
    subCon = DBConnection.getConnection();
    PreparedStatement psSub = subCon.prepareStatement(
        "SELECT 1 FROM hospital_subscriptions " +
        "WHERE hospital_id=? AND status='ACTIVE' AND end_date >= CURDATE()"
    );
    psSub.setInt(1, hospitalId);

    ResultSet rsSub = psSub.executeQuery();
    if (rsSub.next()) {
        hasActiveSubscription = true;
    }

    rsSub.close();
    psSub.close();
} catch (Exception e) {
    e.printStackTrace();
} finally {
    if (subCon != null) try { subCon.close(); } catch(Exception e) {}
}

// ❌ No active subscription → redirect
if (!hasActiveSubscription) {
    response.sendRedirect(
        "subscription_issue.jsp?role=hospital&issue=inactive"
    );
    return;
}
    
    
    String hospitalName = "";

    // Lists for doctors and nurses
    List<Map<String,String>> doctorList = new ArrayList<>();
    List<Map<String,String>> nurseList = new ArrayList<>();
    List<Map<String,String>> appointmentList = new ArrayList<>();
    List<Map<String,String>> Receptionists = new ArrayList<>();
    List<Map<String,String>> labStaffList = new ArrayList<>();
    List<Map<String,String>> pharmacistList = new ArrayList<>();
    List<Map<String,String>> pharmacyBillerList = new ArrayList<>();
    int labStaffCount = 0;
    int pharmacistCount = 0;
    int billerCount = 0;
    int appointmentCount = 0; // today's appointments
    
    Connection con = null;
    try {
        con = DBConnection.getConnection();
        
        // Fetch hospital name
        PreparedStatement ps = con.prepareStatement("SELECT name FROM hospitals WHERE id=?");
        ps.setInt(1, hospitalId);
        ResultSet rs = ps.executeQuery();
        if(rs.next()) hospitalName = rs.getString("name");
     // ✅ ADD THIS LINE
        session.setAttribute("hospitalName", hospitalName);

        // Fetch doctors
       PreparedStatement psDoctors = con.prepareStatement(
    "SELECT d.id, d.name, d.email, d.specialization, " +
    "CASE WHEN dm.is_primary = 1 THEN 0 ELSE 1 END AS doctor_type " +
    "FROM doctors d " +
    "JOIN doctor_hospital_mapping dm ON d.id = dm.doctor_id " +
    "WHERE dm.hospital_id = ? AND dm.status = 'active'"
);
        psDoctors.setInt(1, hospitalId);
        ResultSet rsDoctors = psDoctors.executeQuery();
        while(rsDoctors.next()) {
            Map<String,String> doc = new HashMap<>();
            doc.put("name", rsDoctors.getString("name"));
            doc.put("email", rsDoctors.getString("email"));
            doc.put("specialization", rsDoctors.getString("specialization"));
            doc.put("type", String.valueOf(rsDoctors.getInt("doctor_type"))); // 0 or 1
            doctorList.add(doc);
        }

        // Fetch nurses
        PreparedStatement psNurses = con.prepareStatement("SELECT * FROM nurses WHERE hospital_id=?");
        psNurses.setInt(1, hospitalId);
        ResultSet rsNurses = psNurses.executeQuery();
        while(rsNurses.next()) {
            Map<String,String> nurse = new HashMap<>();
            nurse.put("name", rsNurses.getString("name"));
            nurse.put("email", rsNurses.getString("email"));
            nurseList.add(nurse);
        }
        
     // Fetch receptionists
        PreparedStatement psReceptionists = con.prepareStatement("SELECT * FROM receptionists WHERE hospital_id=?");
        psReceptionists.setInt(1, hospitalId);
        ResultSet rsReceptionists = psReceptionists.executeQuery();
        while (rsReceptionists.next()) {
            Map<String,String> receptionist = new HashMap<>();
            receptionist.put("name", rsReceptionists.getString("name"));
            receptionist.put("email", rsReceptionists.getString("email"));
            Receptionists.add(receptionist);
        }
        
        //fetch labstaff
        PreparedStatement psLabStaff = con.prepareStatement(
		    "SELECT ls.name, ls.email, ls.designation, l.name AS lab_name " +
		    "FROM lab_staff ls " +
		    "JOIN laboratories l ON ls.lab_id = l.id " +
		    "WHERE ls.hospital_id = ?"
		);
		psLabStaff.setInt(1, hospitalId);
		
		ResultSet rsLabStaff = psLabStaff.executeQuery();
		while (rsLabStaff.next()) {
		    Map<String,String> staff = new HashMap<>();
		    staff.put("name", rsLabStaff.getString("name"));
		    staff.put("email", rsLabStaff.getString("email"));
		    staff.put("designation", rsLabStaff.getString("designation"));
		    staff.put("lab_name", rsLabStaff.getString("lab_name"));
		    labStaffList.add(staff);
		}
		labStaffCount = labStaffList.size();
		rsLabStaff.close();
		psLabStaff.close();
		
		//fetch pharmacists
		PreparedStatement psPharmacists = con.prepareStatement(
			    "SELECT name, email, license_number " +
			    "FROM pharmacists WHERE hospital_id=?"
			);
			psPharmacists.setInt(1, hospitalId);
			
			ResultSet rsPharmacists = psPharmacists.executeQuery();
			while (rsPharmacists.next()) {
			    Map<String,String> p = new HashMap<>();
			    p.put("name", rsPharmacists.getString("name"));
			    p.put("email", rsPharmacists.getString("email"));
			    p.put("license_number", rsPharmacists.getString("license_number"));
			    pharmacistList.add(p);
			}
			pharmacistCount = pharmacistList.size();
			rsPharmacists.close();
			psPharmacists.close();
			
		//fetch pharmacyt_billers
		PreparedStatement psBillers = con.prepareStatement(
			    "SELECT u.name, u.email, ph.name AS pharmacy_name " +
			    "FROM pharmacy_biller_mapping pb " +
			    "JOIN users u ON pb.user_id = u.id " +
			    "JOIN pharmacies ph ON pb.pharmacy_id = ph.id " +
			    "WHERE pb.hospital_id=? AND pb.status='active'"
			);
			psBillers.setInt(1, hospitalId);
			
			ResultSet rsBillers = psBillers.executeQuery();
			while (rsBillers.next()) {
			    Map<String,String> b = new HashMap<>();
			    b.put("name", rsBillers.getString("name"));
			    b.put("email", rsBillers.getString("email"));
			    b.put("pharmacy_name", rsBillers.getString("pharmacy_name"));
			    pharmacyBillerList.add(b);
			}
			billerCount = pharmacyBillerList.size();
			rsBillers.close();
			psBillers.close();



		
        
        PreparedStatement psAppointments = con.prepareStatement(
                "SELECT a.id, a.appointment_date, a.status, " +
                "p.name AS patient_name, d.name AS doctor_name " +
                "FROM appointments a " +
                "JOIN patients p ON a.patient_id = p.id " +
                "JOIN doctors d ON a.doctor_id = d.id " +
                "WHERE a.hospital_id = ? " +
                "ORDER BY a.appointment_date, a.id ASC"
            );
            psAppointments.setInt(1, hospitalId);
            ResultSet rsAppointments = psAppointments.executeQuery();
            
            while(rsAppointments.next()) {
                Map<String,String> appt = new HashMap<>();
                appt.put("id", String.valueOf(rsAppointments.getInt("id")));
                appt.put("patient", rsAppointments.getString("patient_name"));
                appt.put("doctor", rsAppointments.getString("doctor_name"));
                appt.put("date", rsAppointments.getDate("appointment_date").toString());
                appt.put("status", rsAppointments.getString("status"));
                appointmentList.add(appt);
            }
            
            appointmentCount = appointmentList.size(); // update dashboard stat
        } catch(Exception e) {
        e.printStackTrace();
    } finally {
        if(con != null) try { con.close(); } catch(Exception e) {}
    }
    
    int doctorCount = doctorList.size();
    int nurseCount = nurseList.size();
    int receptionistCount = Receptionists.size();
%>
<%
    // Fetch subscription information from session or database
    String activePlan = (String) session.getAttribute("activePlan");
    String planCode = (String) session.getAttribute("planCode");
    java.time.LocalDateTime planEndDate = (java.time.LocalDateTime) session.getAttribute("planEndDate");
    
    // If not in session, fetch from database
    if (activePlan == null) {
        
        PreparedStatement subPs = null;
        ResultSet subRs = null;
        
        try {
            subCon = DBConnection.getConnection();
            subPs = subCon.prepareStatement(
                "SELECT plan_name, plan_code, end_date, status " +
                "FROM hospital_subscriptions " +
                "WHERE hospital_id = ? AND status = 'ACTIVE' " +
                "ORDER BY id DESC LIMIT 1"
            );
            subPs.setInt(1, hospitalId);
            subRs = subPs.executeQuery();
            
            if (subRs.next()) {
                activePlan = subRs.getString("plan_name");
                planCode = subRs.getString("plan_code");
                planEndDate = subRs.getTimestamp("end_date").toLocalDateTime();
                
                // Store in session for future use
                session.setAttribute("activePlan", activePlan);
                session.setAttribute("planCode", planCode);
                session.setAttribute("planEndDate", planEndDate);
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            if (subRs != null) try { subRs.close(); } catch(Exception e) {}
            if (subPs != null) try { subPs.close(); } catch(Exception e) {}
            if (subCon != null) try { subCon.close(); } catch(Exception e) {}
        }
    }
    
    // Calculate days remaining
    int daysRemaining = 0;
    String expiryClass = "";
    if (planEndDate != null) {
        java.time.LocalDateTime now = java.time.LocalDateTime.now();
        daysRemaining = (int) java.time.Duration.between(now, planEndDate).toDays();
        
        if (daysRemaining < 0) {
            expiryClass = "danger";
        } else if (daysRemaining < 7) {
            expiryClass = "warning";
        }
    }
    
    // Get plan icon based on plan code
    String planIcon = "fa-crown";
    String planColor = "gold";
    if (planCode != null) {
        switch (planCode) {
            case "FLEX":
                planIcon = "fa-calendar-alt";
                planColor = "#8CB369";
                break;
            case "CLINICAL":
                planIcon = "fa-star";
                planColor = "#ffc107";
                break;
            case "INFINITE":
                planIcon = "fa-crown";
                planColor = "#ffd700";
                break;
        }
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>CareSuite | <%= hospitalName %> Dashboard</title>
    
    <!-- Bootstrap 5 -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <!-- Font Awesome -->
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
    <script src="js/hospital-validation.js"></script>
    
    <link rel="stylesheet" href="hospital.css">
    <style>
        
</style>
</head>
<body>
    <!-- Header -->
    <header class="main-header">
        <div class="header-content">
            <div class="logo-container">
                <button class="menu-toggle" id="menuToggle">
                    <i class="fas fa-bars"></i>
                </button>
                <div class="log">
                     <img src="uploads/logo.png" alt="CareSuite Logo" style="width: 60px; height: 60px; object-fit: contain;border-radius: 50%;">
                </div>
                <div class="hospital-info">
                    <h1><%= hospitalName %></h1>
                    <p>CareSuite Hospital Management System</p>
                </div>
            </div>
            
            <div class="user-controls">
    <!-- Subscription Status Badge -->
    <% if (activePlan != null) { %>
        <div class="subscription-dropdown">
            <div class="subscription-badge">
                <div class="subscription-icon" style="background: <%= planColor %>;">
                    <i class="fas <%= planIcon %>"></i>
                </div>
                <div class="subscription-info">
                    <div class="subscription-plan">
                        <i class="fas <%= planIcon %>"></i> <%= activePlan %>
                    </div>
                    <div class="subscription-expiry <%= expiryClass %>">
                        <i class="far fa-clock"></i>
                        <% if (daysRemaining < 0) { %>
                            Expired
                        <% } else { %>
                            <%= daysRemaining %> days left
                        <% } %>
                    </div>
                </div>
            </div>
            
            <!-- Subscription Dropdown -->
            <div class="subscription-dropdown-content">
                <div class="subscription-dropdown-header">
                    <h4><%= activePlan %></h4>
                    <p><i class="far fa-calendar-alt"></i> 
                        <% if (planEndDate != null) { %>
                            Valid till: <%= planEndDate.toLocalDate().toString() %>
                        <% } %>
                    </p>
                </div>
                
                <a href="plans.jsp" class="subscription-dropdown-item">
                    <i class="fas fa-crown"></i>
                    <span>Upgrade Plan</span>
                </a>
                
                
                
                <% if (daysRemaining < 7 && daysRemaining >= 0) { %>
                    <div class="subscription-dropdown-item">
                        <button class="subscription-renew-btn" onclick="renewSubscription()">
                            <i class="fas fa-sync-alt"></i> Renew Now
                        </button>
                    </div>
                <% } %>
                
                <% if (daysRemaining < 0) { %>
                    <div class="subscription-dropdown-item">
                        <button class="subscription-renew-btn" onclick="reactivateSubscription()">
                            <i class="fas fa-power-off"></i> Reactivate
                        </button>
                    </div>
                <% } %>
            </div>
        </div>
    <% } else { %>
        <!-- No Active Plan -->
        <div class="subscription-badge" onclick="window.location.href='pricing.jsp'" style="cursor: pointer;">
            <div class="subscription-icon" style="background: #ff9800;">
                <i class="fas fa-exclamation"></i>
            </div>
            <div class="subscription-info">
                <div class="subscription-plan">
                    <i class="fas fa-exclamation-triangle"></i> No Active Plan
                </div>
                <div class="subscription-expiry warning">
                    <i class="fas fa-arrow-right"></i> Subscribe Now
                </div>
            </div>
        </div>
    <% } %>
    
    
    
    <div class="user-profile" id="userProfile">
        <div class="user-avatar">
            <i class="fas fa-user-md"></i>
        </div>
        <div>
            <div style="font-weight: 600;">Hospital Admin</div>
            <div style="font-size: 0.85rem; opacity: 0.9;">Administrator</div>
        </div>
       
    </div>
</div>
        </div>
    </header>

    <!-- Sidebar -->
    <nav class="sidebar" id="sidebar">
        <ul class="nav-menu">
            <li class="nav-item">
                <a class="nav-link active" data-section="dashboard">
                    <i class="fas fa-tachometer-alt nav-icon"></i>
                    <span>Dashboard</span>
                </a>
            </li>
            <li class="nav-item">
                <a class="nav-link" data-section="addDoctor">
                    <i class="fas fa-user-md nav-icon"></i>
                    <span>Add Doctor</span>
                </a>
            </li>
            <li class="nav-item">
                <a class="nav-link" data-section="addNurse">
                    <i class="fas fa-user-nurse nav-icon"></i>
                    <span>Add Nurse</span>
                </a>
            </li>
            <li class="nav-item">
                <a class="nav-link" data-section="addReceptionist">
                    <i class="fas fa-headset nav-icon"></i>
                    <span>Add Receptionist</span>
                </a>
            </li>
            <li class="nav-item">
    <a class="nav-link" data-bs-toggle="collapse" href="#pharmacyMenu" role="button">
        <i class="fas fa-pills nav-icon"></i>
        <span>Manage Pharmacies</span>
        <i class="fas fa-chevron-down ms-auto"></i>
    </a>

    <ul class="collapse nav flex-column ms-4" id="pharmacyMenu">
    
    	<li class="nav-item">
    <a class="nav-link" data-section="pharmacyInventory">
        <i class="fas fa-capsules nav-icon"></i>
        <span>Pharmacy Inventory</span>
    </a>
</li>
        <li class="nav-item">
            <a class="nav-link" data-section="addPharmacy">
                <i class="fas fa-plus-circle nav-icon"></i>
                <span>Add Pharmacy</span>
            </a>
        </li>

        <li class="nav-item">
            <a class="nav-link" data-section="addPharmacist">
                <i class="fas fa-user-md nav-icon"></i>
                <span>Add Pharmacist</span>
            </a>
        </li>

        <li class="nav-item">
            <a class="nav-link" data-section="addPharmacyBiller">
                <i class="fas fa-cash-register nav-icon"></i>
                <span>Add Pharmacy Biller</span>
            </a>
        </li>
    </ul>
</li>
<li class="nav-item">
    <a class="nav-link" data-bs-toggle="collapse" href="#labMenu" role="button">
        <i class="fas fa-vials nav-icon"></i>
        <span>Lab Management</span>
        <i class="fas fa-chevron-down ms-auto"></i>
    </a>
	
    <ul class="collapse nav flex-column ms-4" id="labMenu">
    
    	<li class="nav-item">
    <a class="nav-link" data-section="labAnalytics">
        <i class="fas fa-chart-bar nav-icon"></i>
        <span>Lab Analytics</span>
    </a>
</li>
        <li class="nav-item">
            <a class="nav-link" data-section="addLab">
                <i class="fas fa-flask nav-icon"></i>
                <span>Add Lab</span>
            </a>
        </li>

        <li class="nav-item">
            <a class="nav-link" data-section="addLabAssistant">
                <i class="fas fa-user-nurse nav-icon"></i>
                <span>Add Lab Assistant</span>
            </a>
        </li>
    </ul>
</li>
<li class="nav-item">
    <a class="nav-link" data-section="supportStaff">
        <i class="fas fa-users nav-icon"></i>
        <span>Support Staff</span>
    </a>
</li>



                        
            <li class="nav-item">
                <a class="nav-link" data-section="viewStaff">
                    <i class="fas fa-users nav-icon"></i>
                    <span>View Staff</span>
                </a>
            </li>
            
            <li class="nav-item">
    <a class="nav-link" data-section="roomManagement">
        <i class="fas fa-bed nav-icon"></i>
        <span>Room Management</span>
    </a>
</li>
<li class="nav-item">
    <a class="nav-link" data-section="manageLeaves">
        <i class="fas fa-calendar-times nav-icon"></i>
        <span>Manage Leaves</span>
    </a>
</li>
            <li class="nav-item">
                <a class="nav-link" data-section="appointments">
                    <i class="fas fa-calendar-check nav-icon"></i>
                    <span>Appointments</span>
                </a>
            </li>
            <li class="nav-item">
                <a class="nav-link" data-section="reports">
                    <i class="fas fa-chart-bar nav-icon"></i>
                    <span>Reports & Analytics</span>
                </a>
            </li>
            <li class="nav-item">
    <a class="nav-link" data-section="hospitalProfile">
        <i class="fas fa-hospital nav-icon"></i>
        <span>Hospital Profile</span>
    </a>
</li>
            <li class="nav-item">
                <a href="logout.jsp" class="nav-link">
                    <i class="fas fa-sign-out-alt nav-icon"></i>
                    <span>Logout</span>
                </a>
            </li>
        </ul>
    </nav>

    <!-- Main Content -->
    <main class="main-content" id="mainContent">
        <!-- Dashboard Section -->
        <section id="dashboard" class="content-section active">
            <div class="section-header">
                <h2><i class="fas fa-tachometer-alt"></i> Hospital Dashboard</h2>
                <div class="text-muted">Welcome to CareSuite Management System</div>
            </div>

            <!-- Stats Overview -->
            <div class="dashboard-stats">
                <div class="stat-card">
                    <div class="stat-icon doctor">
                        <i class="fas fa-user-md"></i>
                    </div>
                    <div class="stat-info">
                        <h3><%= doctorCount %></h3>
                        <p>Total Doctors</p>
                    </div>
                </div>
                <div class="stat-card">
                    <div class="stat-icon nurse">
                        <i class="fas fa-user-nurse"></i>
                    </div>
                    <div class="stat-info">
                        <h3><%= nurseCount %></h3>
                        <p>Total Nurses</p>
                    </div>
                </div>
                <div class="stat-card">
                    <div class="stat-icon receptionist">
                        <i class="fas fa-headset"></i>
                    </div>
                    <div class="stat-info">
                        <h3><%= receptionistCount %></h3>
                        <p>Receptionists</p>
                    </div>
                </div>
                <div class="stat-card">
                    <div class="stat-icon appointment">
                        <i class="fas fa-calendar-check"></i>
                    </div>
                    <div class="stat-info">
                        <h3><%= appointmentCount %></h3>
                        <p>Total Appointments</p>
                    </div>
                </div>
            </div>

            <!-- Quick Actions -->
            <div class="content-card">
                <h3 class="form-title"><i class="fas fa-bolt"></i> Quick Actions</h3>
                <div class="quick-actions">
                    <div class="action-card" data-section="addDoctor">
                        <div class="action-icon">
                            <i class="fas fa-user-md"></i>
                        </div>
                        <h5>Add New Doctor</h5>
                        <p class="text-muted small">Invite a doctor to join</p>
                    </div>
                    <div class="action-card" data-section="viewStaff">
                        <div class="action-icon">
                            <i class="fas fa-users"></i>
                        </div>
                        <h5>View All Staff</h5>
                        <p class="text-muted small">Manage hospital staff</p>
                    </div>
                    <div class="action-card" data-section="appointments">
                        <div class="action-icon">
                            <i class="fas fa-calendar-alt"></i>
                        </div>
                        <h5>Check Appointments</h5>
                        <p class="text-muted small">View patient schedule</p>
                    </div>
                    <div class="action-card" data-section="reports">
                        <div class="action-icon">
                            <i class="fas fa-chart-line"></i>
                        </div>
                        <h5>View Reports</h5>
                        <p class="text-muted small">Hospital analytics</p>
                    </div>
                </div>
            </div>

            <!-- Recent Activity -->
            <div class="content-card">
                <h3 class="form-title"><i class="fas fa-history"></i> Recent Activity</h3>
                <div class="alert-message alert-info">
                    <i class="fas fa-info-circle"></i>
                    <div>
                        <strong>System Updated</strong>
                        <p>CareSuite v2.1 has been deployed with new features.</p>
                    </div>
                </div>
                <ul class="list-group list-group-flush">
                    <li class="list-group-item d-flex justify-content-between align-items-center">
                        <div>
                            <i class="fas fa-user-plus text-success me-2"></i>
                            <span>New doctor registration - Dr. Sarah Johnson</span>
                        </div>
                        <span class="text-muted small">2 hours ago</span>
                    </li>
                    <li class="list-group-item d-flex justify-content-between align-items-center">
                        <div>
                            <i class="fas fa-calendar-plus text-primary me-2"></i>
                            <span>5 new appointments scheduled for today</span>
                        </div>
                        <span class="text-muted small">5 hours ago</span>
                    </li>
                    <li class="list-group-item d-flex justify-content-between align-items-center">
                        <div>
                            <i class="fas fa-user-shield text-warning me-2"></i>
                            <span>Security update applied to system</span>
                        </div>
                        <span class="text-muted small">Yesterday</span>
                    </li>
                </ul>
            </div>
        </section>

        <!-- Add Doctor Section -->
        <!-- Add Doctor Section -->
<section id="addDoctor" class="content-section">
    <div class="section-header">
        <h2><i class="fas fa-user-md"></i> Add Doctor</h2>
        <div class="text-muted">Add a new doctor or assign an existing doctor to your hospital</div>
    </div>

    <div class="form-container">
        <div class="form-card">
            <form action="InviteStaffServlet" method="post" id="doctorForm">

                <input type="hidden" name="role" value="doctor">
                <input type="hidden" name="hospital_id" value="<%= hospitalId %>">

                <!-- Doctor Mode -->
                <div class="form-group">
                    <label class="form-label">Doctor Type</label>
                    <select name="doctor_mode" id="doctorMode"
                            class="form-select" onchange="toggleDoctorMode()" required>
                        <option value="new">New Doctor</option>
                        <option value="existing">Existing Doctor</option>
                    </select>
                </div>

                <!-- Existing Doctor -->
                <div class="form-group d-none" id="existingDoctorBlock">
                    <label class="form-label">Doctor ID</label>
                    <div class="input-group">
                        <input type="number" name="doctor_id" id="existingDoctorId"
                               class="form-control"
                               placeholder="Enter existing Doctor ID"
                               onkeyup="checkDoctorSlotsLive()"
                               onchange="checkDoctorSlotsLive()">
                        <span class="input-group-text" id="doctorIdSpinner" style="display: none;">
                            <i class="fas fa-spinner fa-spin"></i>
                        </span>
                    </div>
                    <small class="text-muted">
                        This doctor must already exist in the system
                    </small>
                    
                    <!-- Doctor Info Card (shows when doctor is found) -->
                    <div id="doctorInfoCard" class="mt-3" style="display: none;">
                        <div class="card border-success">
                            <div class="card-header bg-success text-white">
                                <i class="fas fa-user-md me-2"></i>Doctor Information
                            </div>
                            <div class="card-body">
                                <div class="row">
                                    <div class="col-md-6">
                                        <p class="mb-1"><strong>Name:</strong> <span id="doctorInfoName">-</span></p>
                                        <p class="mb-1"><strong>Specialization:</strong> <span id="doctorInfoSpecialization">-</span></p>
                                    </div>
                                    <div class="col-md-6">
                                        <p class="mb-1"><strong>Email:</strong> <span id="doctorInfoEmail">-</span></p>
                                        <p class="mb-1"><strong>Status:</strong> <span id="doctorInfoStatus" class="badge bg-success">Active</span></p>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                    
                    <!-- Time Slot Status Message -->
                    <div id="slotStatusMessage" class="mt-2" style="display: none;">
                        <div id="slotsLoading" class="alert alert-info d-none">
                            <i class="fas fa-spinner fa-spin"></i> Checking time slots...
                        </div>
                        <div id="slotsAvailable" class="alert alert-success d-none">
                            <i class="fas fa-check-circle"></i> 
                            <span id="availableMessage">No existing time slots found. You can add new slots.</span>
                        </div>
                        <div id="slotsUnavailable" class="alert alert-warning d-none">
                            <i class="fas fa-exclamation-triangle"></i> 
                            <span id="unavailableMessage">This doctor already has time slots configured for this hospital</span>
                        </div>
                        <div id="slotsError" class="alert alert-danger d-none">
                            <i class="fas fa-times-circle"></i> 
                            <span id="errorMessage">Error checking time slots</span>
                        </div>
                    </div>
                    
                    <!-- Existing Slots Display (if any) -->
                    <div id="existingSlotsList" class="mt-3" style="display: none;">
                        <h6 class="fw-semibold">Existing Time Slots:</h6>
                        <div class="table-responsive">
                            <table class="table table-sm table-bordered" id="slotsTable">
                                <thead class="table-light">
                                    <tr>
                                        <th>Start Time</th>
                                        <th>End Time</th>
                                        <th>Status</th>
                                    </tr>
                                </thead>
                                <tbody id="slotsTableBody">
                                </tbody>
                            </table>
                        </div>
                    </div>
                    
                    <!-- Conflict Warning (if new time overlaps with existing) -->
                    <div id="timeConflictWarning" class="alert alert-danger mt-3" style="display: none;">
                        <i class="fas fa-exclamation-circle"></i>
                        <span id="conflictMessage">Time conflict detected! The selected time overlaps with existing slot(s).</span>
                    </div>
                </div>

                <!-- New Doctor Fields -->
                <div id="newDoctorBlock">
                    <div class="row">
                        <div class="col-md-6">
                            <div class="form-group">
                                <label class="form-label">Full Name</label>
                                <input type="text" name="name"
                                       class="form-control"
                                       placeholder="Dr. John Smith">
                            </div>
                        </div>

                        <div class="col-md-6">
                            <div class="form-group">
                                <label class="form-label">Email Address</label>
                                <input type="email" name="email"
                                       class="form-control"
                                       placeholder="doctor@example.com">
                            </div>
                        </div>
                    </div>

                    <div class="form-group">
                        <label class="form-label">Qualification</label>
                        <input type="text" name="qualification"
                               class="form-control"
                               placeholder="MBBS, MD (Cardiology)">
                    </div>

                    <div class="row">
                        <div class="col-md-6">
                            <div class="form-group">
                                <label class="form-label">Specialization</label>
                                <select name="specialization" class="form-select">
                                    <option value="">Select Specialization</option>
                                    <option value="Cardiology">Cardiology</option>
                                    <option value="Neurology">Neurology</option>
                                    <option value="Orthopedics">Orthopedics</option>
                                    <option value="Pediatrics">Pediatrics</option>
                                    <option value="Dermatology">Dermatology</option>
                                    <option value="Radiology">Radiology</option>
                                    <option value="Surgery">Surgery</option>
                                    <option value="Oncology">Oncology</option>
                                </select>
                            </div>
                        </div>

                        <div class="col-md-6">
                            <div class="form-group">
                                <label class="form-label">Phone Number</label>
                                <input type="tel" name="phone"
                                       class="form-control"
                                       placeholder="+91 9876543210">
                            </div>
                        </div>
                    </div>
                </div>

                <!-- Shared (Hospital-wise) Fields -->
                <div class="form-group">
                    <label class="form-label">Consultation Fee</label>
                    <input type="number" step="0.01" name="consultation_fee"
                           class="form-control" placeholder="500" required>
                </div>

                <div class="row">
                    <div class="col-md-6">
                        <div class="form-group">
                            <label class="form-label">Available From</label>
                            <input type="time" name="start_time" id="startTime"
                                   class="form-control" required
                                   onchange="validateTimeSlot()">
                        </div>
                    </div>

                    <div class="col-md-6">
                        <div class="form-group">
                            <label class="form-label">Available Till</label>
                            <input type="time" name="end_time" id="endTime"
                                   class="form-control" required
                                   onchange="validateTimeSlot()">
                        </div>
                    </div>
                </div>

                <div class="form-group">
                    <label class="form-label">Available for Online Consultation</label>
                    <select name="available_online" class="form-select">
                        <option value="1">Yes</option>
                        <option value="0">No</option>
                    </select>
                </div>

                <div class="form-group">
                    <label class="form-label">Additional Notes (Optional)</label>
                    <textarea name="notes" class="form-control"
                              rows="3"
                              placeholder="Any additional information..."></textarea>
                </div>

                <button type="submit" class="btn-CareSuite" id="submitBtn">
                    <i class="fas fa-paper-plane me-2"></i> Submit
                </button>

            </form>
        </div>
    </div>
</section>

<!-- JavaScript for Live Time Slot Validation -->
<script>
// Store doctor slot data in a global variable (populated from JSP)
const doctorSlotData = {
    <% 
    // Query to get all doctor slots for this hospital
    Connection slotCon = null;
    PreparedStatement slotPs = null;
    ResultSet slotRs = null;
    Map<Integer, List<Map<String, String>>> doctorSlotsMap = new HashMap<>();
    Map<Integer, Map<String, String>> doctorInfoMap = new HashMap<>();
    
    try {
        slotCon = DBConnection.getConnection();
        slotPs = slotCon.prepareStatement(
        	    "SELECT ds.doctor_id, ds.start_time, ds.hospital_id, ds.end_time, " +
        	    "d.name, d.email, d.specialization, " +
        	    "h.name AS hospital_name " +
        	    "FROM doctor_slots ds " +
        	    "JOIN doctors d ON ds.doctor_id = d.id " +
        	    "JOIN hospitals h ON ds.hospital_id = h.id"
        	);
        
        slotRs = slotPs.executeQuery();
        
        while(slotRs.next()) {
            int docId = slotRs.getInt("doctor_id");
            if (!doctorSlotsMap.containsKey(docId)) {
                doctorSlotsMap.put(docId, new ArrayList<>());
            }
            Map<String, String> slot = new HashMap<>();
            slot.put("start", slotRs.getString("start_time"));
            slot.put("end", slotRs.getString("end_time"));
            doctorSlotsMap.get(docId).add(slot);
            
            // Store doctor info
            if (!doctorInfoMap.containsKey(docId)) {
                Map<String, String> info = new HashMap<>();
                info.put("name", slotRs.getString("name"));
                info.put("email", slotRs.getString("email"));
                info.put("specialization", slotRs.getString("specialization"));
                info.put("hid", String.valueOf(slotRs.getInt("hospital_id")));
                info.put("hospital_name", slotRs.getString("hospital_name"));
                
                doctorInfoMap.put(docId, info);
            }
        }
    } catch(Exception e) {
        e.printStackTrace();
    } finally {
        if(slotRs != null) try { slotRs.close(); } catch(Exception e) {}
        if(slotPs != null) try { slotPs.close(); } catch(Exception e) {}
        if(slotCon != null) try { slotCon.close(); } catch(Exception e) {}
    }
    %>
    
    // Convert the map to JavaScript object
    slots: {
        <% for(Map.Entry<Integer, List<Map<String, String>>> entry : doctorSlotsMap.entrySet()) { %>
            <%= entry.getKey() %>: {
                slots: [
                    <% for(int i = 0; i < entry.getValue().size(); i++) { 
                        Map<String, String> slot = entry.getValue().get(i); %>
                        {
                            start: "<%= slot.get("start") %>",
                            end: "<%= slot.get("end") %>"
                        }<%= (i < entry.getValue().size() - 1) ? "," : "" %>
                    <% } %>
                ],
                info: {
                    name: "<%= doctorInfoMap.containsKey(entry.getKey()) ? doctorInfoMap.get(entry.getKey()).get("name") : "" %>",
                    email: "<%= doctorInfoMap.containsKey(entry.getKey()) ? doctorInfoMap.get(entry.getKey()).get("email") : "" %>",
                    specialization: "<%= doctorInfoMap.containsKey(entry.getKey()) ? doctorInfoMap.get(entry.getKey()).get("specialization") : "" %>",
                    hid: "<%= doctorInfoMap.containsKey(entry.getKey()) ? doctorInfoMap.get(entry.getKey()).get("hid") : "" %>",   // ✅ ADD THIS
                    hospital_name: "<%= doctorInfoMap.get(entry.getKey()).get("hospital_name") %>"		
                }
            }<%= (entry.getKey() != doctorSlotsMap.size()) ? "," : "" %>
        <% } %>
    }
};

let currentDoctorId = null;
let typingTimer;
const doneTypingInterval = 500; // ms

function toggleDoctorMode() {
    const mode = document.getElementById("doctorMode").value;
    const newBlock = document.getElementById("newDoctorBlock");
    const existingBlock = document.getElementById("existingDoctorBlock");
    const slotStatus = document.getElementById("slotStatusMessage");

    if (mode === "existing") {
        newBlock.classList.add("d-none");
        existingBlock.classList.remove("d-none");
        resetSlotUI();
        // Enable time inputs by default
        enableTimeInputs();
    } else {
        newBlock.classList.remove("d-none");
        existingBlock.classList.add("d-none");
        resetSlotUI();
    }
}

function checkDoctorSlotsLive() {
    const doctorId = document.getElementById('existingDoctorId').value;
    
    // Clear previous timeout
    clearTimeout(typingTimer);
    
    if (!doctorId || doctorId.trim() === '') {
        resetSlotUI();
        return;
    }
    
    // Show spinner
    document.getElementById('doctorIdSpinner').style.display = 'inline-block';
    
    // Set timeout to check after user stops typing
    typingTimer = setTimeout(() => {
        performSlotCheck(doctorId);
    }, doneTypingInterval);
}

function performSlotCheck(doctorId) {
    // Hide spinner
    document.getElementById('doctorIdSpinner').style.display = 'none';
    
    const slotStatus = document.getElementById('slotStatusMessage');
    const slotsLoading = document.getElementById('slotsLoading');
    const slotsAvailable = document.getElementById('slotsAvailable');
    const slotsUnavailable = document.getElementById('slotsUnavailable');
    const slotsError = document.getElementById('slotsError');
    const existingSlotsList = document.getElementById('existingSlotsList');
    const doctorInfoCard = document.getElementById('doctorInfoCard');
    const timeConflictWarning = document.getElementById('timeConflictWarning');
    
    // Reset UI
    slotStatus.style.display = 'block';
    slotsLoading.classList.add('d-none');
    slotsAvailable.classList.add('d-none');
    slotsUnavailable.classList.add('d-none');
    slotsError.classList.add('d-none');
    existingSlotsList.style.display = 'none';
    doctorInfoCard.style.display = 'none';
    timeConflictWarning.style.display = 'none';
    
    // Check if doctor exists in our data
    const doctorData = doctorSlotData.slots[doctorId];
    
    if (doctorData) {
        // Doctor found - show info card
        document.getElementById('doctorInfoName').textContent = doctorData.info.name || 'N/A';
        document.getElementById('doctorInfoEmail').textContent = doctorData.info.email || 'N/A';
        document.getElementById('doctorInfoSpecialization').textContent = doctorData.info.specialization || 'N/A';
        doctorInfoCard.style.display = 'block';
        
        const slots = doctorData.slots;
        currentDoctorId = doctorId;
        
        if (slots && slots.length > 0) {
            // Doctor has existing slots
            slotsUnavailable.classList.remove('d-none');
            const hospitalName = doctorData.info.hospital_name || 'this hospital';

            document.getElementById('unavailableMessage').innerHTML =
                'This doctor already has ' + slots.length +
                ' time slot(s) configured for ' + hospitalName;
            // Display the slots
            displayExistingSlots(slots);
            existingSlotsList.style.display = 'block';
            enableTimeInputs();
            
        } else {
            // No existing slots
            slotsAvailable.classList.remove('d-none');
            existingSlotsList.style.display = 'none';
            
            // Enable time inputs
            enableTimeInputs();
        }
    } else {
        // Doctor not found in this hospital
        slotsError.classList.remove('d-none');
        document.getElementById('errorMessage').innerHTML = 'Doctor ID not found or not mapped to this hospital';
        disableTimeInputs();
    }
}

function displayExistingSlots(slots) {
    const slotsTableBody = document.getElementById('slotsTableBody');
    slotsTableBody.innerHTML = '';
    
    slots.forEach(slot => {
        const row = document.createElement('tr');
        row.innerHTML = '<td>' + formatTime(slot.start) + '</td>' +
                       '<td>' + formatTime(slot.end) + '</td>' +
                       '<td><span class="badge bg-secondary">Configured</span></td>';
        slotsTableBody.appendChild(row);
    });
}

function validateTimeSlot() {
    const startTime = document.getElementById('startTime').value;
    const endTime = document.getElementById('endTime').value;
    const timeConflictWarning = document.getElementById('timeConflictWarning');
    
    if (!startTime || !endTime || !currentDoctorId) {
        return;
    }
    
    // Check if end time is after start time
    if (startTime >= endTime) {
        timeConflictWarning.style.display = 'block';
        document.getElementById('conflictMessage').innerHTML = 
            'End time must be after start time';
        return;
    }
    
    // Check for conflicts with existing slots
    const doctorData = doctorSlotData.slots[currentDoctorId];
    if (doctorData && doctorData.slots) {
        const hasConflict = doctorData.slots.some(slot => {
            return (startTime >= slot.start && startTime < slot.end) ||
                   (endTime > slot.start && endTime <= slot.end) ||
                   (startTime <= slot.start && endTime >= slot.end);
        });
        
        if (hasConflict) {
            timeConflictWarning.style.display = 'block';
            document.getElementById('conflictMessage').innerHTML = 
                'Time conflict detected! The selected time overlaps with existing slot(s).';
            return;
        }
    }
    
    // No conflicts
    timeConflictWarning.style.display = 'none';
}

function disableTimeInputs() {
    document.getElementById('startTime').disabled = true;
    document.getElementById('endTime').disabled = true;
    document.getElementById('startTime').classList.add('bg-light');
    document.getElementById('endTime').classList.add('bg-light');
}

function enableTimeInputs() {
    document.getElementById('startTime').disabled = false;
    document.getElementById('endTime').disabled = false;
    document.getElementById('startTime').classList.remove('bg-light');
    document.getElementById('endTime').classList.remove('bg-light');
}

function resetSlotUI() {
    const slotStatus = document.getElementById('slotStatusMessage');
    slotStatus.style.display = 'none';
    document.getElementById('slotsLoading').classList.add('d-none');
    document.getElementById('slotsAvailable').classList.add('d-none');
    document.getElementById('slotsUnavailable').classList.add('d-none');
    document.getElementById('slotsError').classList.add('d-none');
    document.getElementById('existingSlotsList').style.display = 'none';
    document.getElementById('doctorInfoCard').style.display = 'none';
    document.getElementById('timeConflictWarning').style.display = 'none';
    document.getElementById('doctorIdSpinner').style.display = 'none';
    currentDoctorId = null;
    enableTimeInputs();
}

function formatTime(timeStr) {
    if (!timeStr) return '-';
    try {
        const [hours, minutes] = timeStr.split(':');
        const hour = parseInt(hours);
        const ampm = hour >= 12 ? 'PM' : 'AM';
        const hour12 = hour % 12 || 12;
        return hour12 + ':' + minutes + ' ' + ampm;
    } catch (e) {
        return timeStr;
    }
}

// Add form submission validation
document.getElementById('doctorForm').addEventListener('submit', function(e) {
    const mode = document.getElementById('doctorMode').value;
    const doctorId = document.getElementById('existingDoctorId').value;
    const startTime = document.getElementById('startTime').value;
    const endTime = document.getElementById('endTime').value;
    const timeConflictWarning = document.getElementById('timeConflictWarning');
    
    if (mode === 'existing') {
        if (!doctorId || doctorId.trim() === '') {
            e.preventDefault();
            alert('Please enter a Doctor ID');
            return false;
        }
        
        // Check if time inputs are disabled (meaning slots exist)
        if (document.getElementById('startTime').disabled) {
            if (!confirm('This doctor already has time slots configured. Are you sure you want to submit without adding new time slots?')) {
                e.preventDefault();
                return false;
            }
        }
        
        // Check for time conflicts
        if (timeConflictWarning.style.display === 'block') {
            e.preventDefault();
            alert('Please resolve time conflicts before submitting');
            return false;
        }
        
        // Validate time range
        if (startTime && endTime && startTime >= endTime) {
            e.preventDefault();
            alert('End time must be after start time');
            return false;
        }
    }
    return true;
});

// Initialize on page load
document.addEventListener('DOMContentLoaded', function() {
    // Set default time values
    const defaultStart = '09:00';
    const defaultEnd = '17:00';
    
    document.getElementById('startTime').value = defaultStart;
    document.getElementById('endTime').value = defaultEnd;
    
    // Add input listeners for real-time validation
    document.getElementById('startTime').addEventListener('change', validateTimeSlot);
    document.getElementById('endTime').addEventListener('change', validateTimeSlot);
});
</script>

<style>
/* Additional styles for time slot display */
#slotsTable {
    font-size: 0.9rem;
    margin-top: 10px;
}

#slotsTable th {
    background-color: var(--primary-light);
    color: var(--primary-dark);
    font-weight: 600;
}

#slotsTable td {
    padding: 0.5rem;
}

.bg-light {
    background-color: #e9ecef !important;
    cursor: not-allowed;
}

.alert {
    border-radius: 8px;
    padding: 0.75rem 1rem;
    margin-bottom: 0.5rem;
}

.alert i {
    margin-right: 0.5rem;
}

.input-group-text {
    background-color: transparent;
    border-left: none;
}

#doctorInfoCard .card-header {
    padding: 0.5rem 1rem;
    font-weight: 600;
}

#doctorInfoCard .card-body {
    padding: 1rem;
    background-color: #f8f9fa;
}

#doctorInfoCard p {
    margin-bottom: 0.5rem;
    font-size: 0.9rem;
}

#timeConflictWarning {
    animation: pulse 2s infinite;
}

@keyframes pulse {
    0% { opacity: 1; }
    50% { opacity: 0.8; }
    100% { opacity: 1; }
}

/* Loading spinner animation */
.fa-spinner {
    animation: spin 1s linear infinite;
}

@keyframes spin {
    0% { transform: rotate(0deg); }
    100% { transform: rotate(360deg); }
}
</style>

        <!-- Add Nurse Section -->
           <section id="addNurse" class="content-section">
    <div class="section-header">
        <h2><i class="fas fa-user-nurse"></i> Add New Nurse</h2>
        <div class="text-muted">Invite a nurse and assign shift</div>
    </div>

    <div class="form-container">
        <div class="form-card">
            <form action="InviteNurseServlet"
                  method="post"
                  enctype="multipart/form-data"
                  id="nurseForm">

                <input type="hidden" name="hospital_id" value="<%= hospitalId %>">

                <!-- Basic Info -->
                <div class="row">
                    <div class="col-md-6">
                        <div class="form-group">
                            <label class="form-label required">Full Name</label>
                            <input type="text" name="name" class="form-control" required>
                            <div class="error-message text-danger small mt-1" style="display: none;"></div>
                        </div>
                    </div>
                    <div class="col-md-6">
                        <div class="form-group">
                            <label class="form-label required">Email</label>
                            <input type="email" name="email" class="form-control" required>
                            <div class="error-message text-danger small mt-1" style="display: none;"></div>
                        </div>
                    </div>
                </div>

                <!-- Professional Info -->
                <div class="row mt-3">
                    <div class="col-md-6">
                        <div class="form-group">
                            <label class="form-label">Qualification</label>
                            <input type="text" name="qualification" class="form-control"
                                   placeholder="GNM / BSc Nursing">
                            <div class="error-message text-danger small mt-1" style="display: none;"></div>
                        </div>
                    </div>
                    <div class="col-md-6">
                        <div class="form-group">
                            <label class="form-label">Experience (Years)</label>
                            <input type="number" name="experience_years" class="form-control" min="0">
                            <div class="error-message text-danger small mt-1" style="display: none;"></div>
                        </div>
                    </div>
                </div>

                <div class="row mt-3">
                    <div class="col-md-6">
                        <div class="form-group">
                            <label class="form-label required">Department</label>
                            <select name="designation" class="form-select" required>
                                <option value="">Select</option>
                                <option value="Emergency">Emergency</option>
                                <option value="ICU">ICU</option>
                                <option value="Surgery">Surgery</option>
                                <option value="Pediatrics">Pediatrics</option>
                                <option value="Maternity">Maternity</option>
                                <option value="General Ward">General Ward</option>
                            </select>
                            <div class="error-message text-danger small mt-1" style="display: none;"></div>
                        </div>
                    </div>
                    <div class="col-md-6">
                        <div class="form-group">
                            <label class="form-label required">Phone</label>
                            <input type="tel" name="phone" class="form-control" required>
                            <div class="error-message text-danger small mt-1" style="display: none;"></div>
                        </div>
                    </div>
                </div>

                <!-- Personal Info -->
                <div class="row mt-3">
                    <div class="col-md-6">
                        <div class="form-group">
                            <label class="form-label">Date of Birth</label>
                            <input type="date" name="dob" class="form-control">
                            <div class="error-message text-danger small mt-1" style="display: none;"></div>
                        </div>
                    </div>
                    <div class="col-md-6">
                        <div class="form-group">
                            <label class="form-label">Profile Image</label>
                            <input type="file" name="profile_image"
                                   class="form-control"
                                   accept="image/*">
                            <div class="error-message text-danger small mt-1" style="display: none;"></div>
                        </div>
                    </div>
                </div>

                <div class="mt-3">
                    <div class="form-group">
                        <label class="form-label">Address</label>
                        <textarea name="address" class="form-control" rows="2"></textarea>
                        <div class="error-message text-danger small mt-1" style="display: none;"></div>
                    </div>
                </div>

                <!-- Shift Info -->
                <div class="row mt-3">
                    <div class="col-md-12">
                        <div class="form-group">
                            <label class="form-label required">Shift</label>
                            <select name="shift" class="form-select" required>
                                <option value="">Select Shift</option>
                                <option value="MORNING">Morning (06:00 – 14:00)</option>
                                <option value="EVENING">Evening (14:00 – 22:00)</option>
                                <option value="NIGHT">Night (22:00 – 06:00)</option>
                            </select>
                            <div class="error-message text-danger small mt-1" style="display: none;"></div>
                        </div>
                    </div>
                </div>

                <button class="btn-CareSuite mt-4" type="submit">
                    <i class="fas fa-paper-plane me-2"></i> Add Nurse
                </button>
            </form>
        </div>
    </div>
</section>     

        <!-- Add Receptionist Section -->
        <section id="addReceptionist" class="content-section">
    <div class="section-header">
        <h2><i class="fas fa-headset"></i> Add New Receptionist</h2>
        <div class="text-muted">Invite a receptionist and assign shift</div>
    </div>

    <div class="form-container">
        <div class="form-card">
            <form action="InviteReceptionistServlet"
                  method="post"
                  enctype="multipart/form-data"
                  id="receptionistForm">

                <input type="hidden" name="hospital_id" value="<%= hospitalId %>">

                <!-- Basic Info -->
                <div class="row">
                    <div class="col-md-6">
                        <div class="form-group">
                            <label class="form-label required">Full Name</label>
                            <input type="text" name="name" class="form-control" required>
                            <div class="error-message text-danger small mt-1" style="display: none;">
                                <i class="fas fa-exclamation-circle me-1"></i>
                                <span class="error-text"></span>
                            </div>
                        </div>
                    </div>
                    <div class="col-md-6">
                        <div class="form-group">
                            <label class="form-label required">Email</label>
                            <input type="email" name="email" class="form-control" required>
                            <div class="error-message text-danger small mt-1" style="display: none;">
                                <i class="fas fa-exclamation-circle me-1"></i>
                                <span class="error-text"></span>
                            </div>
                        </div>
                    </div>
                </div>

                <div class="row mt-3">
                    <div class="col-md-6">
                        <div class="form-group">
                            <label class="form-label required">Phone Number</label>
                            <input type="tel" name="phone" class="form-control" required 
                                   maxlength="10" pattern="[6-9][0-9]{9}" 
                                   placeholder="9876543210">
                            <small class="form-text text-muted">10-digit mobile number (starts with 6-9)</small>
                            <div class="error-message text-danger small mt-1" style="display: none;">
                                <i class="fas fa-exclamation-circle me-1"></i>
                                <span class="error-text"></span>
                            </div>
                        </div>
                    </div>
                    <div class="col-md-6">
                        <div class="form-group">
                            <label class="form-label">Qualification</label>
                            <input type="text" name="qualification" class="form-control"
                                   placeholder="Diploma / Any">
                            <div class="error-message text-danger small mt-1" style="display: none;">
                                <i class="fas fa-exclamation-circle me-1"></i>
                                <span class="error-text"></span>
                            </div>
                        </div>
                    </div>
                </div>

                <!-- Professional Info -->
                <div class="row mt-3">
                    <div class="col-md-6">
                        <div class="form-group">
                            <label class="form-label">Experience (Years)</label>
                            <input type="number" name="experience_years" class="form-control" 
                                   min="0" max="50" step="1">
                            <div class="error-message text-danger small mt-1" style="display: none;">
                                <i class="fas fa-exclamation-circle me-1"></i>
                                <span class="error-text"></span>
                            </div>
                        </div>
                    </div>
                    <div class="col-md-6">
                        <div class="form-group">
                            <label class="form-label">Profile Image</label>
                            <input type="file" name="profile_image" class="form-control" 
                                   accept="image/jpeg,image/png,image/jpg,image/gif">
                            <small class="form-text text-muted">Max size: 10MB (JPG, PNG, GIF)</small>
                            <div class="error-message text-danger small mt-1" style="display: none;">
                                <i class="fas fa-exclamation-circle me-1"></i>
                                <span class="error-text"></span>
                            </div>
                        </div>
                    </div>
                </div>

                <!-- Address -->
                <div class="mt-3">
                    <div class="form-group">
                        <label class="form-label">Address</label>
                        <textarea name="address" class="form-control" rows="2" 
                                  placeholder="Enter full address"></textarea>
                        <div class="error-message text-danger small mt-1" style="display: none;">
                            <i class="fas fa-exclamation-circle me-1"></i>
                            <span class="error-text"></span>
                        </div>
                    </div>
                </div>

                <!-- Shift Info -->
                <div class="row mt-3">
                    <div class="col-md-12">
                        <div class="form-group">
                            <label class="form-label required">Shift</label>
                            <select name="shift" class="form-select" required>
                                <option value="">Select Shift</option>
                                <option value="MORNING">Morning (08:00 – 16:00)</option>
                                <option value="EVENING">Evening (16:00 – 00:00)</option>
                                <option value="NIGHT">Night (00:00 – 08:00)</option>
                            </select>
                            <div class="error-message text-danger small mt-1" style="display: none;">
                                <i class="fas fa-exclamation-circle me-1"></i>
                                <span class="error-text"></span>
                            </div>
                        </div>
                    </div>
                </div>

                <button type="submit" class="btn-CareSuite mt-4">
                    <i class="fas fa-paper-plane me-2"></i> Add Receptionist
                </button>

            </form>
        </div>
    </div>
</section>

<!-- Pharmacy Inventory Section -->
<section id="pharmacyInventory" class="content-section">
    <div class="section-header">
        <h2><i class="fas fa-capsules"></i> Pharmacy Inventory & Sales</h2>
        <div class="text-muted">Medicine stock levels, sales analytics, and inventory management</div>
    </div>

    <%
        // Database variables for pharmacy data
        Connection pharmaCon = null;
        PreparedStatement pharmaPs = null;
        ResultSet pharmaRs = null;
        
        // Inventory Stats
        int totalMedicines = 0;
        int totalStockQuantity = 0;
        double totalInventoryValue = 0.0;
        int lowStockCount = 0; // medicines with quantity < 20
        int expiredCount = 0; // medicines expiring in next 30 days
        
        // Sales Stats
        int totalSalesCount = 0;
        double totalSalesValue = 0.0;
        double avgSaleValue = 0.0;
        
        // Category Distribution
        Map<String, Integer> categoryCount = new LinkedHashMap<>();
        Map<String, Integer> categoryStock = new LinkedHashMap<>();
        Map<String, Double> categoryValue = new LinkedHashMap<>();
        
        // Top Medicines by Stock Value
        List<Map<String, String>> topMedicines = new ArrayList<>();
        
        // Pharmacy-wise Distribution
        Map<String, Integer> pharmacyMedicines = new LinkedHashMap<>();
        
        try {
            pharmaCon = DBConnection.getConnection();
            
            // 1. Get inventory statistics
            pharmaPs = pharmaCon.prepareStatement(
                "SELECT " +
                "COUNT(DISTINCT m.medicine_id) as total_medicines, " +
                "SUM(COALESCE(s.quantity, 0)) as total_stock, " +
                "SUM(COALESCE(s.quantity * m.price, 0)) as inventory_value, " +
                "SUM(CASE WHEN COALESCE(s.quantity, 0) < 20 THEN 1 ELSE 0 END) as low_stock " +
                "FROM medicines m " +
                "LEFT JOIN medicine_stock s ON m.medicine_id = s.medicine_id " +
                "WHERE m.pharmacy_id IN (SELECT id FROM pharmacies WHERE hospital_id = ?) " +
                "AND m.status = 'ACTIVE'"
            );
            pharmaPs.setInt(1, hospitalId);
            pharmaRs = pharmaPs.executeQuery();
            
            if(pharmaRs.next()) {
                totalMedicines = pharmaRs.getInt("total_medicines");
                totalStockQuantity = pharmaRs.getInt("total_stock");
                totalInventoryValue = pharmaRs.getDouble("inventory_value");
                lowStockCount = pharmaRs.getInt("low_stock");
            }
            pharmaRs.close();
            pharmaPs.close();
            
            // 2. Get medicines expiring soon
            pharmaPs = pharmaCon.prepareStatement(
                "SELECT COUNT(*) as expiring_soon " +
                "FROM medicines " +
                "WHERE pharmacy_id IN (SELECT id FROM pharmacies WHERE hospital_id = ?) " +
                "AND expiry_date BETWEEN CURDATE() AND DATE_ADD(CURDATE(), INTERVAL 30 DAY) " +
                "AND status = 'ACTIVE'"
            );
            pharmaPs.setInt(1, hospitalId);
            pharmaRs = pharmaPs.executeQuery();
            if(pharmaRs.next()) {
                expiredCount = pharmaRs.getInt("expiring_soon");
            }
            pharmaRs.close();
            pharmaPs.close();
            
            // 3. Get category distribution
            pharmaPs = pharmaCon.prepareStatement(
                "SELECT m.category, " +
                "COUNT(DISTINCT m.medicine_id) as medicine_count, " +
                "SUM(COALESCE(s.quantity, 0)) as total_quantity, " +
                "SUM(COALESCE(s.quantity * m.price, 0)) as category_value " +
                "FROM medicines m " +
                "LEFT JOIN medicine_stock s ON m.medicine_id = s.medicine_id " +
                "WHERE m.pharmacy_id IN (SELECT id FROM pharmacies WHERE hospital_id = ?) " +
                "AND m.status = 'ACTIVE' " +
                "GROUP BY m.category " +
                "ORDER BY category_value DESC"
            );
            pharmaPs.setInt(1, hospitalId);
            pharmaRs = pharmaPs.executeQuery();
            
            while(pharmaRs.next()) {
                String category = pharmaRs.getString("category");
                categoryCount.put(category, pharmaRs.getInt("medicine_count"));
                categoryStock.put(category, pharmaRs.getInt("total_quantity"));
                categoryValue.put(category, pharmaRs.getDouble("category_value"));
            }
            pharmaRs.close();
            pharmaPs.close();
            
            // 4. Get top 10 medicines by stock value
            pharmaPs = pharmaCon.prepareStatement(
                "SELECT m.medicine_name, m.category, m.price, " +
                "COALESCE(s.quantity, 0) as stock, " +
                "COALESCE(s.batch_no, 'N/A') as batch_no, " +
                "COALESCE(s.quantity * m.price, 0) as stock_value " +
                "FROM medicines m " +
                "LEFT JOIN medicine_stock s ON m.medicine_id = s.medicine_id " +
                "WHERE m.pharmacy_id IN (SELECT id FROM pharmacies WHERE hospital_id = ?) " +
                "AND m.status = 'ACTIVE' " +
                "ORDER BY stock_value DESC, stock DESC " +
                "LIMIT 10"
            );
            pharmaPs.setInt(1, hospitalId);
            pharmaRs = pharmaPs.executeQuery();
            
            while(pharmaRs.next()) {
                Map<String, String> medicine = new HashMap<>();
                medicine.put("name", pharmaRs.getString("medicine_name"));
                medicine.put("category", pharmaRs.getString("category"));
                medicine.put("price", String.format("%.2f", pharmaRs.getDouble("price")));
                medicine.put("stock", String.valueOf(pharmaRs.getInt("stock")));
                medicine.put("batch", pharmaRs.getString("batch_no"));
                medicine.put("value", String.format("%.2f", pharmaRs.getDouble("stock_value")));
                topMedicines.add(medicine);
            }
            pharmaRs.close();
            pharmaPs.close();
            
            // 5. Get pharmacy-wise distribution
            pharmaPs = pharmaCon.prepareStatement(
                "SELECT p.name as pharmacy_name, " +
                "COUNT(DISTINCT m.medicine_id) as medicine_count " +
                "FROM pharmacies p " +
                "LEFT JOIN medicines m ON p.id = m.pharmacy_id " +
                "WHERE p.hospital_id = ? AND p.status = 'active' " +
                "GROUP BY p.id, p.name " +
                "ORDER BY p.name"
            );
            pharmaPs.setInt(1, hospitalId);
            pharmaRs = pharmaPs.executeQuery();
            
            while(pharmaRs.next()) {
                pharmacyMedicines.put(pharmaRs.getString("pharmacy_name"), pharmaRs.getInt("medicine_count"));
            }
            
        } catch(Exception e) {
            e.printStackTrace();
        } finally {
            if(pharmaRs != null) try { pharmaRs.close(); } catch(Exception e) {}
            if(pharmaPs != null) try { pharmaPs.close(); } catch(Exception e) {}
            if(pharmaCon != null) try { pharmaCon.close(); } catch(Exception e) {}
        }
        
        // Calculate percentages
        double lowStockPercent = totalMedicines > 0 ? (lowStockCount * 100.0 / totalMedicines) : 0;
        double expiredPercent = totalMedicines > 0 ? (expiredCount * 100.0 / totalMedicines) : 0;
    %>

    <!-- Inventory Stats -->
    <div class="dashboard-stats">
        <div class="stat-card">
            <div class="stat-icon" style="background: rgba(46, 125, 50, 0.1); color: var(--primary-green);">
                <i class="fas fa-pills"></i>
            </div>
            <div class="stat-info">
                <h3><%= totalMedicines %></h3>
                <p>Total Medicines</p>
            </div>
        </div>
        
        <div class="stat-card">
            <div class="stat-icon" style="background: rgba(38, 166, 154, 0.1); color: var(--secondary-teal);">
                <i class="fas fa-boxes"></i>
            </div>
            <div class="stat-info">
                <h3><%= totalStockQuantity %></h3>
                <p>Total Stock Units</p>
            </div>
        </div>
        
        <div class="stat-card">
            <div class="stat-icon" style="background: rgba(41, 182, 246, 0.1); color: var(--accent-blue);">
                <i class="fas fa-money-bill-wave"></i>
            </div>
            <div class="stat-info">
                <h3>₹<%= String.format("%.2f", totalInventoryValue) %></h3>
                <p>Inventory Value</p>
            </div>
        </div>
        
        <div class="stat-card">
            <div class="stat-icon" style="background: rgba(255, 152, 0, 0.1); color: var(--accent-orange);">
                <i class="fas fa-exclamation-triangle"></i>
            </div>
            <div class="stat-info">
                <h3><%= lowStockCount %></h3>
                <p>Low Stock Items</p>
            </div>
        </div>
    </div>

    <!-- Charts and Inventory Details -->
    <div class="row">
        <!-- Left Column -->
        <div class="col-lg-8">
            <!-- Category Distribution Pie Chart -->
            <div class="content-card">
                <h3 class="form-title"><i class="fas fa-chart-pie"></i> Medicine Category Distribution</h3>
                <div style="height: 300px;">
                    <canvas id="categoryDistributionChart"></canvas>
                </div>
                <script>
                    // Prepare data for category distribution
                    const categoryLabels = [<%= categoryCount.keySet().stream().map(c -> "'" + c + "'").collect(java.util.stream.Collectors.joining(", ")) %>];
                    const categoryData = [<%= categoryCount.values().stream().map(String::valueOf).collect(java.util.stream.Collectors.joining(", ")) %>];
                    
                    // Generate distinct colors for categories
                    const categoryColors = [
                        '#2e7d32', '#4caf50', '#8bc34a', '#cddc39', // Greens
                        '#2196f3', '#03a9f4', '#00bcd4', '#009688', // Blues/Teals
                        '#ff9800', '#ff5722', '#795548', '#9e9e9e', // Oranges/Browns
                        '#9c27b0', '#673ab7', '#3f51b5', '#e91e63'  // Purples/Pinks
                    ];
                    
                    setTimeout(() => {
                        const ctx = document.getElementById('categoryDistributionChart').getContext('2d');
                        new Chart(ctx, {
                            type: 'pie',
                            data: {
                                labels: categoryLabels,
                                datasets: [{
                                    data: categoryData,
                                    backgroundColor: categoryColors.slice(0, categoryLabels.length),
                                    borderWidth: 1,
                                    borderColor: '#fff'
                                }]
                            },
                            options: {
                                responsive: true,
                                maintainAspectRatio: false,
                                plugins: {
                                    legend: {
                                        position: 'right',
                                        labels: {
                                            padding: 20,
                                            boxWidth: 12
                                        }
                                    },
                                    tooltip: {
                                        callbacks: {
                                            label: function(context) {
                                                const label = context.label || '';
                                                const value = context.raw || 0;
                                                const total = context.dataset.data.reduce((a, b) => a + b, 0);
                                                const percentage = Math.round((value / total) * 100);
                                                return `${label}: ${value} medicines (${percentage}%)`;
                                            }
                                        }
                                    }
                                }
                            }
                        });
                    }, 100);
                </script>
            </div>

            <!-- Top Medicines by Stock Value -->
            <div class="content-card">
                <h3 class="form-title"><i class="fas fa-star"></i> Top Medicines by Stock Value</h3>
                <div class="table-responsive">
                    <table class="data-table">
                        <thead>
                            <tr>
                                <th>Medicine Name</th>
                                <th>Category</th>
                                <th>Batch No</th>
                                <th>Price (₹)</th>
                                <th>Stock</th>
                                <th>Stock Value (₹)</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% if(topMedicines.isEmpty()) { %>
                                <tr>
                                    <td colspan="6" class="text-center py-4">
                                        <div class="empty-state">
                                            <i class="fas fa-pills"></i>
                                            <h4>No Medicines Found</h4>
                                            <p>Add medicines to your pharmacy inventory</p>
                                        </div>
                                    </td>
                                </tr>
                            <% } else {
                                for(Map<String, String> med : topMedicines) { 
                                    int stock = Integer.parseInt(med.get("stock"));
                                    String stockClass = stock < 10 ? "badge-cancelled" : 
                                                       stock < 20 ? "badge-pending" : "badge-confirmed";
                            %>
                                <tr>
                                    <td><strong><%= med.get("name") %></strong></td>
                                    <td><span class="badge bg-secondary"><%= med.get("category") %></span></td>
                                    <td><code><%= med.get("batch") %></code></td>
                                    <td>₹<%= med.get("price") %></td>
                                    <td>
                                        <span class="status-badge <%= stockClass %>">
                                            <%= med.get("stock") %> units
                                        </span>
                                    </td>
                                    <td class="fw-bold" style="color: var(--primary-green);">
                                        ₹<%= med.get("value") %>
                                    </td>
                                </tr>
                            <% } } %>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>

        <!-- Right Column -->
        <div class="col-lg-4">
            <!-- Stock Health Status -->
            <div class="content-card">
                <h3 class="form-title"><i class="fas fa-heartbeat"></i> Stock Health Status</h3>
                <div class="mt-3">
                    <div class="mb-3">
                        <div class="d-flex justify-content-between">
                            <span>Normal Stock (> 20 units)</span>
                            <span class="badge bg-success"><%= totalMedicines - lowStockCount %></span>
                        </div>
                        <div class="progress" style="height: 10px;">
                            <div class="progress-bar bg-success" 
                                 style="width: <%= (totalMedicines - lowStockCount) * 100.0 / totalMedicines %>%">
                            </div>
                        </div>
                        <small class="text-muted"><%= String.format("%.1f", 100 - lowStockPercent) %>% of total</small>
                    </div>
                    
                    <div class="mb-3">
                        <div class="d-flex justify-content-between">
                            <span>Low Stock (< 20 units)</span>
                            <span class="badge bg-warning"><%= lowStockCount %></span>
                        </div>
                        <div class="progress" style="height: 10px;">
                            <div class="progress-bar bg-warning" 
                                 style="width: <%= lowStockPercent %>%">
                            </div>
                        </div>
                        <small class="text-muted"><%= String.format("%.1f", lowStockPercent) %>% of total</small>
                    </div>
                    
                    <div class="mb-3">
                        <div class="d-flex justify-content-between">
                            <span>Expiring Soon (30 days)</span>
                            <span class="badge bg-danger"><%= expiredCount %></span>
                        </div>
                        <div class="progress" style="height: 10px;">
                            <div class="progress-bar bg-danger" 
                                 style="width: <%= expiredPercent %>%">
                            </div>
                        </div>
                        <small class="text-muted"><%= String.format("%.1f", expiredPercent) %>% of total</small>
                    </div>
                </div>
            </div>

            <!-- Pharmacy-wise Distribution -->
            <div class="content-card">
                <h3 class="form-title"><i class="fas fa-hospital"></i> Pharmacy-wise Distribution</h3>
                <div style="height: 200px;">
                    <canvas id="pharmacyDistributionChart"></canvas>
                </div>
                <script>
                    const pharmacyLabels = [<%= pharmacyMedicines.keySet().stream().map(p -> "'" + p + "'").collect(java.util.stream.Collectors.joining(", ")) %>];
                    const pharmacyData = [<%= pharmacyMedicines.values().stream().map(String::valueOf).collect(java.util.stream.Collectors.joining(", ")) %>];
                    
                    setTimeout(() => {
                        const ctx = document.getElementById('pharmacyDistributionChart').getContext('2d');
                        new Chart(ctx, {
                            type: 'doughnut',
                            data: {
                                labels: pharmacyLabels,
                                datasets: [{
                                    data: pharmacyData,
                                    backgroundColor: ['#2e7d32', '#4caf50', '#8bc34a', '#cddc39'],
                                    borderWidth: 2,
                                    borderColor: '#fff'
                                }]
                            },
                            options: {
                                responsive: true,
                                maintainAspectRatio: false,
                                plugins: {
                                    legend: {
                                        position: 'bottom'
                                    }
                                }
                            }
                        });
                    }, 100);
                </script>
            </div>

            <!-- Quick Actions -->
            <div class="content-card">
                <h3 class="form-title"><i class="fas fa-bolt"></i> Quick Actions</h3>
                <div class="list-group list-group-flush">
                    <a href="#" class="list-group-item list-group-item-action">
                        <i class="fas fa-plus-circle text-success me-2"></i>
                        Add New Medicine
                    </a>
                    <a href="#" class="list-group-item list-group-item-action">
                        <i class="fas fa-sync-alt text-primary me-2"></i>
                        Update Stock Levels
                    </a>
                    <a href="#" class="list-group-item list-group-item-action">
                        <i class="fas fa-file-export text-info me-2"></i>
                        Export Inventory Report
                    </a>
                    <a href="#" class="list-group-item list-group-item-action">
                        <i class="fas fa-exclamation-triangle text-warning me-2"></i>
                        View Low Stock Items
                    </a>
                    <a href="#" class="list-group-item list-group-item-action">
                        <i class="fas fa-calendar-times text-danger me-2"></i>
                        Check Expiring Medicines
                    </a>
                </div>
            </div>
        </div>
    </div>

    <!-- Inventory Summary Table -->
    <div class="content-card">
        <h3 class="form-title"><i class="fas fa-table"></i> Category-wise Inventory Summary</h3>
        <div class="table-responsive">
            <table class="data-table">
                <thead>
                    <tr>
                        <th>Category</th>
                        <th>No. of Medicines</th>
                        <th>Total Stock Units</th>
                        <th>Average Price (₹)</th>
                        <th>Total Value (₹)</th>
                        <th>% of Total Value</th>
                    </tr>
                </thead>
                <tbody>
                    <% if(categoryCount.isEmpty()) { %>
                        <tr>
                            <td colspan="6" class="text-center py-4">
                                <div class="empty-state">
                                    <i class="fas fa-pills"></i>
                                    <h4>No Category Data Available</h4>
                                    <p>Add medicines with categories to see distribution</p>
                                </div>
                            </td>
                        </tr>
                    <% } else {
                        for(Map.Entry<String, Integer> entry : categoryCount.entrySet()) {
                            String category = entry.getKey();
                            int count = entry.getValue();
                            int stock = categoryStock.getOrDefault(category, 0);
                            double value = categoryValue.getOrDefault(category, 0.0);
                            double avgPrice = count > 0 ? value / stock : 0;
                            double percentValue = totalInventoryValue > 0 ? (value * 100.0 / totalInventoryValue) : 0;
                    %>
                        <tr>
                            <td><strong><%= category %></strong></td>
                            <td><%= count %></td>
                            <td><%= stock %></td>
                            <td>₹<%= String.format("%.2f", avgPrice) %></td>
                            <td class="fw-bold">₹<%= String.format("%.2f", value) %></td>
                            <td>
                                <div class="progress" style="height: 8px;">
                                    <div class="progress-bar bg-success" 
                                         style="width: <%= percentValue %>%"></div>
                                </div>
                                <small><%= String.format("%.1f", percentValue) %>%</small>
                            </td>
                        </tr>
                    <% } } %>
                </tbody>
                <tfoot>
                    <tr class="fw-bold" style="background-color: rgba(46, 125, 50, 0.05);">
                        <td>TOTAL</td>
                        <td><%= totalMedicines %></td>
                        <td><%= totalStockQuantity %></td>
                        <td>-</td>
                        <td style="color: var(--primary-green);">₹<%= String.format("%.2f", totalInventoryValue) %></td>
                        <td>100%</td>
                    </tr>
                </tfoot>
            </table>
        </div>
    </div>

    <!-- Search and Filter -->
    <div class="content-card">
        <h3 class="form-title"><i class="fas fa-search"></i> Search Medicine Inventory</h3>
        <form id="inventorySearchForm" class="row g-3">
            <div class="col-md-4">
                <label class="form-label">Medicine Name</label>
                <input type="text" class="form-control" placeholder="Search by name...">
            </div>
            <div class="col-md-3">
                <label class="form-label">Category</label>
                <select class="form-select">
                    <option value="">All Categories</option>
                    <% for(String category : categoryCount.keySet()) { %>
                        <option value="<%= category %>"><%= category %></option>
                    <% } %>
                </select>
            </div>
            <div class="col-md-3">
                <label class="form-label">Stock Status</label>
                <select class="form-select">
                    <option value="">All</option>
                    <option value="low">Low Stock (< 20)</option>
                    <option value="normal">Normal Stock</option>
                    <option value="expiring">Expiring Soon</option>
                </select>
            </div>
            <div class="col-md-2 d-flex align-items-end">
                <button type="submit" class="btn-CareSuite w-100">
                    <i class="fas fa-search me-2"></i> Search
                </button>
            </div>
        </form>
    </div>
</section>

<section id="addPharmacy" class="content-section">
    <div class="section-header">
        <h2><i class="fas fa-pills"></i> Add New Pharmacy</h2>
        <div class="text-muted">Create pharmacy under this hospital</div>
    </div>

    <div class="form-container">
        <div class="form-card">
            <form action="AddPharmacyServlet" method="post" id="pharmacyForm">

                <!-- Hospital ID -->
                <input type="hidden" name="hospital_id" value="<%= hospitalId %>">

                <div class="form-group">
                    <label class="form-label required">Pharmacy Name</label>
                    <input type="text"
                           name="name"
                           id="pharmacyName"
                           class="form-control"
                           placeholder="e.g. CareSuite Pharmacy"
                           required
                           maxlength="100">
                    <small class="form-text text-muted">Pharmacy name should be unique and at least 3 characters</small>
                    <div class="error-message text-danger small mt-1" style="display: none;">
                        <i class="fas fa-exclamation-circle me-1"></i>
                        <span class="error-text"></span>
                    </div>
                </div>

                <div class="form-group mt-3">
                    <label class="form-label required">Location</label>
                    <input type="text"
                           name="location"
                           id="pharmacyLocation"
                           class="form-control"
                           placeholder="e.g., Ground Floor, Block A, Near Main Reception"
                           required
                           maxlength="200">
                    <small class="form-text text-muted">Enter complete location details (e.g., floor, wing, landmark)</small>
                    <div class="error-message text-danger small mt-1" style="display: none;">
                        <i class="fas fa-exclamation-circle me-1"></i>
                        <span class="error-text"></span>
                    </div>
                </div>

                <!-- Status (default active) -->
                <input type="hidden" name="status" value="active">

                <div class="d-flex justify-content-between mt-4">
                    <button type="button" class="btn btn-secondary" onclick="resetPharmacyForm()">
                        <i class="fas fa-redo me-2"></i> Clear Form
                    </button>
                    <button type="submit" class="btn-CareSuite">
                        <i class="fas fa-save me-2"></i> Create Pharmacy
                    </button>
                </div>

            </form>
        </div>
    </div>
</section>
<section id="addPharmacist" class="content-section">
    <div class="section-header">
        <h2><i class="fas fa-user-md"></i> Add Pharmacist</h2>
        <div class="text-muted">Create pharmacist under a pharmacy</div>
    </div>

    <%
        List<Map<String,String>> pharmacyList = new ArrayList<>();
        Connection pCon = null;
        PreparedStatement pPs = null;
        ResultSet pRs = null;

        try {
            pCon = DBConnection.getConnection();
            pPs = pCon.prepareStatement(
                "SELECT id, name FROM pharmacies WHERE hospital_id=? AND status='active'"
            );
            pPs.setInt(1, hospitalId);
            pRs = pPs.executeQuery();

            while(pRs.next()) {
                Map<String,String> p = new HashMap<>();
                p.put("id", pRs.getString("id"));
                p.put("name", pRs.getString("name"));
                pharmacyList.add(p);
            }
        } catch(Exception e) {
            e.printStackTrace();
        } finally {
            try { if(pRs!=null) pRs.close(); } catch(Exception ignored){}
            try { if(pPs!=null) pPs.close(); } catch(Exception ignored){}
            try { if(pCon!=null) pCon.close(); } catch(Exception ignored){}
        }
    %>

    <div class="form-container">
        <div class="form-card">
            <form action="AddPharmacistServlet" method="post" id="pharmacistForm">

                <input type="hidden" name="hospital_id" value="<%= hospitalId %>">

                <div class="form-group">
                    <label class="form-label required">Select Pharmacy</label>
                    <select name="pharmacy_id" class="form-select" required>
                        <option value="">Select Pharmacy</option>
                        <% for(Map<String,String> p : pharmacyList) { %>
                            <option value="<%= p.get("id") %>">
                                <%= p.get("name") %>
                            </option>
                        <% } %>
                    </select>
                    <div class="error-message text-danger small mt-1" style="display: none;">
                        <i class="fas fa-exclamation-circle me-1"></i>
                        <span class="error-text"></span>
                    </div>
                </div>

                <div class="form-group mt-3">
                    <label class="form-label required">Full Name</label>
                    <input type="text" name="name" class="form-control" required 
                           maxlength="100" placeholder="e.g., John Doe">
                    <small class="form-text text-muted">Enter pharmacist's full name</small>
                    <div class="error-message text-danger small mt-1" style="display: none;">
                        <i class="fas fa-exclamation-circle me-1"></i>
                        <span class="error-text"></span>
                    </div>
                </div>

                <div class="form-group mt-3">
                    <label class="form-label required">Email</label>
                    <input type="email" name="email" class="form-control" required 
                           placeholder="pharmacist@example.com">
                    <small class="form-text text-muted">Valid email address for communication</small>
                    <div class="error-message text-danger small mt-1" style="display: none;">
                        <i class="fas fa-exclamation-circle me-1"></i>
                        <span class="error-text"></span>
                    </div>
                </div>

                <div class="form-group mt-3">
                    <label class="form-label">Phone Number</label>
                    <input type="tel" name="phone" class="form-control" 
                           maxlength="10" pattern="[6-9][0-9]{9}"
                           placeholder="9876543210">
                    <small class="form-text text-muted">Optional: 10-digit mobile number (starts with 6-9)</small>
                    <div class="error-message text-danger small mt-1" style="display: none;">
                        <i class="fas fa-exclamation-circle me-1"></i>
                        <span class="error-text"></span>
                    </div>
                </div>

                <div class="form-group mt-3">
                    <label class="form-label">License Number</label>
                    <input type="text" name="license_number" class="form-control" 
                           maxlength="50" placeholder="e.g., PH-12345-2024">
                    <small class="form-text text-muted">Optional: Pharmacist license registration number</small>
                    <div class="error-message text-danger small mt-1" style="display: none;">
                        <i class="fas fa-exclamation-circle me-1"></i>
                        <span class="error-text"></span>
                    </div>
                </div>

                <div class="d-flex justify-content-between mt-4">
                    <button type="button" class="btn btn-secondary" onclick="resetPharmacistForm()">
                        <i class="fas fa-redo me-2"></i> Clear Form
                    </button>
                    <button type="submit" class="btn-CareSuite">
                        <i class="fas fa-save me-2"></i> Add Pharmacist
                    </button>
                </div>

            </form>
        </div>
    </div>
</section>
<section id="addPharmacyBiller" class="content-section">
    <div class="section-header">
        <h2><i class="fas fa-cash-register"></i> Add Pharmacy Biller</h2>
        <div class="text-muted">Assign biller to pharmacy</div>
    </div>

    <div class="form-container">
        <div class="form-card">
            <form action="AddPharmacyBillerServlet" method="post" id="pharmacyBillerForm">

                <input type="hidden" name="hospital_id" value="<%= hospitalId %>">

                <div class="form-group">
                    <label class="form-label required">Select Pharmacy</label>
                    <select name="pharmacy_id" class="form-select" required>
                        <option value="">Select Pharmacy</option>
                        <% for(Map<String,String> p : pharmacyList) { %>
                            <option value="<%= p.get("id") %>">
                                <%= p.get("name") %>
                            </option>
                        <% } %>
                    </select>
                    <div class="error-message text-danger small mt-1" style="display: none;">
                        <i class="fas fa-exclamation-circle me-1"></i>
                        <span class="error-text"></span>
                    </div>
                </div>

                <div class="form-group mt-3">
                    <label class="form-label required">Full Name</label>
                    <input type="text" name="name" class="form-control" required 
                           maxlength="100" placeholder="e.g., Sarah Johnson">
                    <div class="error-message text-danger small mt-1" style="display: none;">
                        <i class="fas fa-exclamation-circle me-1"></i>
                        <span class="error-text"></span>
                    </div>
                </div>

                <div class="form-group mt-3">
                    <label class="form-label required">Email</label>
                    <input type="email" name="email" class="form-control" required 
                           maxlength="100" placeholder="biller@example.com">
                    <div class="error-message text-danger small mt-1" style="display: none;">
                        <i class="fas fa-exclamation-circle me-1"></i>
                        <span class="error-text"></span>
                    </div>
                </div>

                <div class="d-flex justify-content-between mt-4">
                    <button type="button" class="btn btn-secondary" onclick="resetPharmacyBillerForm()">
                        <i class="fas fa-redo me-2"></i> Clear Form
                    </button>
                    <button type="submit" class="btn-CareSuite" id="submitBillerBtn">
                        <i class="fas fa-save me-2"></i> Add Pharmacy Biller
                    </button>
                </div>

            </form>
        </div>
    </div>
</section>

<!-- Lab Analytics Section -->
<section id="labAnalytics" class="content-section">
    <div class="section-header">
        <h2><i class="fas fa-chart-bar"></i> Lab Analytics & Management</h2>
        <div class="text-muted">Lab test statistics, request analytics, and performance metrics</div>
    </div>

    <%
        // Database variables for lab data - using unique names
        Connection labAnalyticsDB = null;
        PreparedStatement labAnalyticsStmt = null;
        ResultSet labAnalyticsResult = null;
        
        // Lab Stats
        int analyticsTotalLabs = 0;
        int analyticsTotalTests = 0;
        int analyticsTotalRequests = 0;
        int analyticsCompletedTests = 0;
        int analyticsPendingTests = 0;
        double analyticsTotalRevenue = 0.0;
        
        // Lab Staff Stats
        int analyticsTotalStaff = 0;
        
        // Test Category Distribution
        Map<String, Integer> analyticsCategoryCount = new LinkedHashMap<>();
        Map<String, Double> analyticsCategoryRevenue = new LinkedHashMap<>();
        Map<String, Integer> analyticsCategoryRequests = new LinkedHashMap<>();
        
        // Lab-wise Performance
        Map<String, Integer> analyticsLabRequestCount = new LinkedHashMap<>();
        Map<String, Integer> analyticsLabTestCount = new LinkedHashMap<>();
        Map<String, Double> analyticsLabRevenue = new LinkedHashMap<>();
        
        // Top Tests by Revenue
        List<Map<String, String>> analyticsTopTests = new ArrayList<>();
        
        // Recent Lab Requests
        List<Map<String, String>> analyticsRecentLabRequests = new ArrayList<>();
        
        // Efficiency Metrics
        double analyticsAvgTurnaround = 0.0;
        double analyticsCompletionRate = 0.0;
        
        try {
            labAnalyticsDB = DBConnection.getConnection();
            
            // 1. Get lab statistics
            labAnalyticsStmt = labAnalyticsDB.prepareStatement(
                "SELECT " +
                "COUNT(DISTINCT l.id) as total_labs, " +
                "COUNT(DISTINCT lt.id) as total_tests, " +
                "COUNT(DISTINCT lr.id) as total_requests " +
                "FROM laboratories l " +
                "LEFT JOIN lab_tests lt ON l.id = lt.lab_id AND lt.status = 'active' " +
                "LEFT JOIN lab_requests lr ON l.id = lr.lab_id " +
                "WHERE l.hospital_id = ? AND l.status = 'active'"
            );
            labAnalyticsStmt.setInt(1, hospitalId);
            labAnalyticsResult = labAnalyticsStmt.executeQuery();
            
            if(labAnalyticsResult.next()) {
                analyticsTotalLabs = labAnalyticsResult.getInt("total_labs");
                analyticsTotalTests = labAnalyticsResult.getInt("total_tests");
                analyticsTotalRequests = labAnalyticsResult.getInt("total_requests");
            }
            labAnalyticsResult.close();
            labAnalyticsStmt.close();
            
            // 2. Get completed and pending tests
            labAnalyticsStmt = labAnalyticsDB.prepareStatement(
                "SELECT " +
                "SUM(CASE WHEN lri.status = 'completed' THEN 1 ELSE 0 END) as completed, " +
                "SUM(CASE WHEN lri.status = 'pending' THEN 1 ELSE 0 END) as pending " +
                "FROM lab_request_items lri " +
                "JOIN lab_requests lr ON lri.lab_request_id = lr.id " +
                "WHERE lr.hospital_id = ?"
            );
            labAnalyticsStmt.setInt(1, hospitalId);
            labAnalyticsResult = labAnalyticsStmt.executeQuery();
            
            if(labAnalyticsResult.next()) {
                analyticsCompletedTests = labAnalyticsResult.getInt("completed");
                analyticsPendingTests = labAnalyticsResult.getInt("pending");
            }
            labAnalyticsResult.close();
            labAnalyticsStmt.close();
            
            // 3. Get total test revenue
            labAnalyticsStmt = labAnalyticsDB.prepareStatement(
                "SELECT SUM(lt.price) as total_revenue " +
                "FROM lab_request_items lri " +
                "JOIN lab_tests lt ON lri.test_id = lt.id " +
                "JOIN lab_requests lr ON lri.lab_request_id = lr.id " +
                "WHERE lr.hospital_id = ? AND lri.status = 'completed'"
            );
            labAnalyticsStmt.setInt(1, hospitalId);
            labAnalyticsResult = labAnalyticsStmt.executeQuery();
            
            if(labAnalyticsResult.next()) {
                analyticsTotalRevenue = labAnalyticsResult.getDouble("total_revenue");
            }
            labAnalyticsResult.close();
            labAnalyticsStmt.close();
            
            // 4. Get lab staff count
            labAnalyticsStmt = labAnalyticsDB.prepareStatement(
                "SELECT COUNT(*) as total_staff " +
                "FROM lab_staff " +
                "WHERE hospital_id = ? AND status = 'active'"
            );
            labAnalyticsStmt.setInt(1, hospitalId);
            labAnalyticsResult = labAnalyticsStmt.executeQuery();
            
            if(labAnalyticsResult.next()) {
                analyticsTotalStaff = labAnalyticsResult.getInt("total_staff");
            }
            labAnalyticsResult.close();
            labAnalyticsStmt.close();
            
            // 5. Get test category distribution
            labAnalyticsStmt = labAnalyticsDB.prepareStatement(
                "SELECT lt.category, " +
                "COUNT(DISTINCT lt.id) as test_count, " +
                "SUM(lt.price) as category_revenue, " +
                "COUNT(lri.id) as request_count " +
                "FROM lab_tests lt " +
                "LEFT JOIN lab_request_items lri ON lt.id = lri.test_id " +
                "WHERE lt.hospital_id = ? AND lt.status = 'active' " +
                "GROUP BY lt.category " +
                "ORDER BY category_revenue DESC"
            );
            labAnalyticsStmt.setInt(1, hospitalId);
            labAnalyticsResult = labAnalyticsStmt.executeQuery();
            
            while(labAnalyticsResult.next()) {
                String category = labAnalyticsResult.getString("category");
                analyticsCategoryCount.put(category, labAnalyticsResult.getInt("test_count"));
                analyticsCategoryRevenue.put(category, labAnalyticsResult.getDouble("category_revenue"));
                analyticsCategoryRequests.put(category, labAnalyticsResult.getInt("request_count"));
            }
            labAnalyticsResult.close();
            labAnalyticsStmt.close();
            
            // 6. Get lab-wise performance
            labAnalyticsStmt = labAnalyticsDB.prepareStatement(
                "SELECT l.name as lab_name, " +
                "COUNT(DISTINCT lr.id) as request_count, " +
                "COUNT(DISTINCT lt.id) as test_count, " +
                "SUM(CASE WHEN lri.status = 'completed' THEN lt.price ELSE 0 END) as revenue " +
                "FROM laboratories l " +
                "LEFT JOIN lab_requests lr ON l.id = lr.lab_id " +
                "LEFT JOIN lab_tests lt ON l.id = lt.lab_id " +
                "LEFT JOIN lab_request_items lri ON lr.id = lri.lab_request_id " +
                "WHERE l.hospital_id = ? AND l.status = 'active' " +
                "GROUP BY l.id, l.name " +
                "ORDER BY revenue DESC"
            );
            labAnalyticsStmt.setInt(1, hospitalId);
            labAnalyticsResult = labAnalyticsStmt.executeQuery();
            
            while(labAnalyticsResult.next()) {
                String labName = labAnalyticsResult.getString("lab_name");
                analyticsLabRequestCount.put(labName, labAnalyticsResult.getInt("request_count"));
                analyticsLabTestCount.put(labName, labAnalyticsResult.getInt("test_count"));
                analyticsLabRevenue.put(labName, labAnalyticsResult.getDouble("revenue"));
            }
            labAnalyticsResult.close();
            labAnalyticsStmt.close();
            
            // 7. Get top 10 tests by revenue
            labAnalyticsStmt = labAnalyticsDB.prepareStatement(
                "SELECT lt.test_name, lt.category, lt.price, " +
                "COUNT(lri.id) as times_requested, " +
                "SUM(CASE WHEN lri.status = 'completed' THEN lt.price ELSE 0 END) as total_revenue " +
                "FROM lab_tests lt " +
                "LEFT JOIN lab_request_items lri ON lt.id = lri.test_id " +
                "WHERE lt.hospital_id = ? AND lt.status = 'active' " +
                "GROUP BY lt.id, lt.test_name, lt.category, lt.price " +
                "ORDER BY total_revenue DESC, times_requested DESC " +
                "LIMIT 10"
            );
            labAnalyticsStmt.setInt(1, hospitalId);
            labAnalyticsResult = labAnalyticsStmt.executeQuery();
            
            while(labAnalyticsResult.next()) {
                Map<String, String> test = new HashMap<>();
                test.put("name", labAnalyticsResult.getString("test_name"));
                test.put("category", labAnalyticsResult.getString("category"));
                test.put("price", String.format("%.2f", labAnalyticsResult.getDouble("price")));
                test.put("requests", String.valueOf(labAnalyticsResult.getInt("times_requested")));
                test.put("revenue", String.format("%.2f", labAnalyticsResult.getDouble("total_revenue")));
                analyticsTopTests.add(test);
            }
            labAnalyticsResult.close();
            labAnalyticsStmt.close();
            
            // 8. Get recent lab requests (last 10)
            labAnalyticsStmt = labAnalyticsDB.prepareStatement(
                "SELECT lr.request_id, lr.status, lr.requested_date, " +
                "p.name as patient_name, l.name as lab_name, " +
                "COUNT(lri.id) as test_count " +
                "FROM lab_requests lr " +
                "JOIN patients p ON lr.patient_id = p.id " +
                "JOIN laboratories l ON lr.lab_id = l.id " +
                "LEFT JOIN lab_request_items lri ON lr.id = lri.lab_request_id " +
                "WHERE lr.hospital_id = ? " +
                "GROUP BY lr.id, lr.request_id, lr.status, lr.requested_date, p.name, l.name " +
                "ORDER BY lr.requested_date DESC " +
                "LIMIT 10"
            );
            labAnalyticsStmt.setInt(1, hospitalId);
            labAnalyticsResult = labAnalyticsStmt.executeQuery();
            
            while(labAnalyticsResult.next()) {
                Map<String, String> labReq = new HashMap<>();
                labReq.put("request_id", labAnalyticsResult.getString("request_id"));
                labReq.put("patient_name", labAnalyticsResult.getString("patient_name"));
                labReq.put("lab_name", labAnalyticsResult.getString("lab_name"));
                labReq.put("status", labAnalyticsResult.getString("status"));
                labReq.put("test_count", String.valueOf(labAnalyticsResult.getInt("test_count")));
                labReq.put("requested_date", labAnalyticsResult.getTimestamp("requested_date").toString());
                analyticsRecentLabRequests.add(labReq);
            }
            labAnalyticsResult.close();
            labAnalyticsStmt.close();
            
            // 9. Get efficiency metrics
            labAnalyticsStmt = labAnalyticsDB.prepareStatement(
                "SELECT AVG(lt.turnaround_time) as avg_turnaround " +
                "FROM lab_request_items lri " +
                "JOIN lab_tests lt ON lri.test_id = lt.id " +
                "JOIN lab_requests lr ON lri.lab_request_id = lr.id " +
                "WHERE lr.hospital_id = ? AND lri.status = 'completed'"
            );
            labAnalyticsStmt.setInt(1, hospitalId);
            labAnalyticsResult = labAnalyticsStmt.executeQuery();
            
            if(labAnalyticsResult.next()) {
                analyticsAvgTurnaround = labAnalyticsResult.getDouble("avg_turnaround");
            }
            labAnalyticsResult.close();
            labAnalyticsStmt.close();
            
            // Calculate completion rate
            int totalTestItems = analyticsCompletedTests + analyticsPendingTests;
            analyticsCompletionRate = totalTestItems > 0 ? (analyticsCompletedTests * 100.0 / totalTestItems) : 0;
            
        } catch(Exception e) {
            e.printStackTrace();
        } finally {
            if(labAnalyticsResult != null) try { labAnalyticsResult.close(); } catch(Exception e) {}
            if(labAnalyticsStmt != null) try { labAnalyticsStmt.close(); } catch(Exception e) {}
            if(labAnalyticsDB != null) try { labAnalyticsDB.close(); } catch(Exception e) {}
        }
        
        // Calculate percentages
        double analyticsLabCompletionPercent = analyticsTotalRequests > 0 ? (analyticsCompletedTests * 100.0 / analyticsTotalRequests) : 0;
        double analyticsLabPendingPercent = analyticsTotalRequests > 0 ? (analyticsPendingTests * 100.0 / analyticsTotalRequests) : 0;
    %>

    <!-- Lab Stats Cards -->
    <div class="dashboard-stats">
        <div class="stat-card">
            <div class="stat-icon" style="background: rgba(46, 125, 50, 0.1); color: var(--primary-green);">
                <i class="fas fa-flask"></i>
            </div>
            <div class="stat-info">
                <h3><%= analyticsTotalLabs %></h3>
                <p>Total Labs</p>
            </div>
        </div>
        
        <div class="stat-card">
            <div class="stat-icon" style="background: rgba(38, 166, 154, 0.1); color: var(--secondary-teal);">
                <i class="fas fa-vials"></i>
            </div>
            <div class="stat-info">
                <h3><%= analyticsTotalTests %></h3>
                <p>Available Tests</p>
            </div>
        </div>
        
        <div class="stat-card">
            <div class="stat-icon" style="background: rgba(41, 182, 246, 0.1); color: var(--accent-blue);">
                <i class="fas fa-file-medical"></i>
            </div>
            <div class="stat-info">
                <h3><%= analyticsTotalRequests %></h3>
                <p>Total Requests</p>
            </div>
        </div>
        
        <div class="stat-card">
            <div class="stat-icon" style="background: rgba(255, 152, 0, 0.1); color: var(--accent-orange);">
                <i class="fas fa-money-bill-wave"></i>
            </div>
            <div class="stat-info">
                <h3>₹<%= String.format("%.2f", analyticsTotalRevenue) %></h3>
                <p>Total Revenue</p>
            </div>
        </div>
    </div>

    <!-- Charts and Lab Details -->
    <div class="row">
        <!-- Left Column -->
        <div class="col-lg-8">
            <!-- Test Category Distribution Pie Chart -->
            <div class="content-card">
                <h3 class="form-title"><i class="fas fa-chart-pie"></i> Test Category Distribution</h3>
                <div style="height: 300px;">
                    <canvas id="testCategoryChart"></canvas>
                </div>
                <script>
                    // Prepare data for test category distribution
                    const testCategoryLabels = [<%= analyticsCategoryCount.keySet().stream().map(c -> "'" + c + "'").collect(java.util.stream.Collectors.joining(", ")) %>];
                    const testCategoryData = [<%= analyticsCategoryCount.values().stream().map(String::valueOf).collect(java.util.stream.Collectors.joining(", ")) %>];
                    
                    // Generate distinct colors for categories
                    const testCategoryColors = [
                        '#2e7d32', '#4caf50', '#8bc34a', '#cddc39', // Greens
                        '#2196f3', '#03a9f4', '#00bcd4', '#009688', // Blues/Teals
                        '#ff9800', '#ff5722', '#795548', '#9e9e9e', // Oranges/Browns
                        '#9c27b0', '#673ab7', '#3f51b5', '#e91e63'  // Purples/Pinks
                    ];
                    
                    setTimeout(() => {
                        const ctx = document.getElementById('testCategoryChart').getContext('2d');
                        new Chart(ctx, {
                            type: 'pie',
                            data: {
                                labels: testCategoryLabels,
                                datasets: [{
                                    data: testCategoryData,
                                    backgroundColor: testCategoryColors.slice(0, testCategoryLabels.length),
                                    borderWidth: 1,
                                    borderColor: '#fff'
                                }]
                            },
                            options: {
                                responsive: true,
                                maintainAspectRatio: false,
                                plugins: {
                                    legend: {
                                        position: 'right',
                                        labels: {
                                            padding: 20,
                                            boxWidth: 12
                                        }
                                    },
                                    tooltip: {
                                        callbacks: {
                                            label: function(context) {
                                                const label = context.label || '';
                                                const value = context.raw || 0;
                                                const total = context.dataset.data.reduce((a, b) => a + b, 0);
                                                const percentage = Math.round((value / total) * 100);
                                                return `${label}: ${value} tests (${percentage}%)`;
                                            }
                                        }
                                    }
                                }
                            }
                        });
                    }, 100);
                </script>
            </div>

            <!-- Top Tests by Revenue -->
            <div class="content-card">
                <h3 class="form-title"><i class="fas fa-star"></i> Top Tests by Revenue</h3>
                <div class="table-responsive">
                    <table class="data-table">
                        <thead>
                            <tr>
                                <th>Test Name</th>
                                <th>Category</th>
                                <th>Price (₹)</th>
                                <th>Times Requested</th>
                                <th>Total Revenue (₹)</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% if(analyticsTopTests.isEmpty()) { %>
                                <tr>
                                    <td colspan="5" class="text-center py-4">
                                        <div class="empty-state">
                                            <i class="fas fa-vials"></i>
                                            <h4>No Test Data Found</h4>
                                            <p>Add lab tests to see analytics</p>
                                        </div>
                                    </td>
                                </tr>
                            <% } else {
                                for(Map<String, String> test : analyticsTopTests) { 
                            %>
                                <tr>
                                    <td><strong><%= test.get("name") %></strong></td>
                                    <td><span class="badge bg-secondary"><%= test.get("category") %></span></td>
                                    <td>₹<%= test.get("price") %></td>
                                    <td>
                                        <span class="badge bg-info">
                                            <%= test.get("requests") %>
                                        </span>
                                    </td>
                                    <td class="fw-bold" style="color: var(--primary-green);">
                                        ₹<%= test.get("revenue") %>
                                    </td>
                                </tr>
                            <% } } %>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>

        <!-- Right Column -->
        <div class="col-lg-4">
            <!-- Request Status Distribution -->
            <div class="content-card">
                <h3 class="form-title"><i class="fas fa-chart-pie"></i> Request Status Distribution</h3>
                <div style="height: 200px;">
                    <canvas id="requestStatusChart"></canvas>
                </div>
                <script>
                    const requestStatusData = {
                        labels: ['Completed', 'Pending'],
                        datasets: [{
                            data: [<%= analyticsCompletedTests %>, <%= analyticsPendingTests %>],
                            backgroundColor: ['#2e7d32', '#ffc107'],
                            borderWidth: 2,
                            borderColor: '#fff'
                        }]
                    };
                    
                    setTimeout(() => {
                        const ctx = document.getElementById('requestStatusChart').getContext('2d');
                        new Chart(ctx, {
                            type: 'doughnut',
                            data: requestStatusData,
                            options: {
                                responsive: true,
                                maintainAspectRatio: false,
                                plugins: {
                                    legend: {
                                        position: 'bottom'
                                    },
                                    tooltip: {
                                        callbacks: {
                                            label: function(context) {
                                                const label = context.label || '';
                                                const value = context.raw || 0;
                                                const total = context.dataset.data.reduce((a, b) => a + b, 0);
                                                const percentage = Math.round((value / total) * 100);
                                                return `${label}: ${value} (${percentage}%)`;
                                            }
                                        }
                                    }
                                }
                            }
                        });
                    }, 100);
                </script>
            </div>

            <!-- Lab Performance Metrics -->
            <div class="content-card">
                <h3 class="form-title"><i class="fas fa-tachometer-alt"></i> Lab Performance Metrics</h3>
                <div class="mt-3">
                    <div class="mb-3">
                        <div class="d-flex justify-content-between">
                            <span>Completion Rate</span>
                            <span class="badge bg-success"><%= String.format("%.1f", analyticsCompletionRate) %>%</span>
                        </div>
                        <div class="progress" style="height: 10px;">
                            <div class="progress-bar bg-success" 
                                 style="width: <%= analyticsCompletionRate %>%">
                            </div>
                        </div>
                    </div>
                    
                    <div class="mb-3">
                        <div class="d-flex justify-content-between">
                            <span>Avg. Turnaround Time</span>
                            <span class="badge bg-primary"><%= String.format("%.1f", analyticsAvgTurnaround) %> hours</span>
                        </div>
                        <div class="progress" style="height: 10px;">
                            <div class="progress-bar bg-primary" 
                                 style="width: <%= Math.min(100, analyticsAvgTurnaround * 10) %>%">
                            </div>
                        </div>
                        <small class="text-muted">Lower is better</small>
                    </div>
                    
                    <div class="mb-3">
                        <div class="d-flex justify-content-between">
                            <span>Lab Staff Efficiency</span>
                            <span class="badge bg-info">
                                <%= analyticsTotalStaff > 0 ? String.format("%.1f", (analyticsTotalRequests * 1.0 / analyticsTotalStaff)) : "0" %> req/staff
                            </span>
                        </div>
                        <div class="progress" style="height: 10px;">
                            <div class="progress-bar bg-info" 
                                 style="width: <%= analyticsTotalStaff > 0 ? Math.min(100, (analyticsTotalRequests * 10.0 / analyticsTotalStaff)) : 0 %>%">
                            </div>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Quick Lab Actions -->
            <div class="content-card">
                <h3 class="form-title"><i class="fas fa-bolt"></i> Quick Lab Actions</h3>
                <div class="list-group list-group-flush">
                    <a href="#" class="list-group-item list-group-item-action" data-section="addLab">
                        <i class="fas fa-plus-circle text-success me-2"></i>
                        Add New Lab
                    </a>
                    <a href="#" class="list-group-item list-group-item-action" data-section="addLabAssistant">
                        <i class="fas fa-user-plus text-primary me-2"></i>
                        Add Lab Staff
                    </a>
                    <a href="#" class="list-group-item list-group-item-action">
                        <i class="fas fa-plus-square text-info me-2"></i>
                        Add New Test
                    </a>
                    <a href="#" class="list-group-item list-group-item-action">
                        <i class="fas fa-file-export text-warning me-2"></i>
                        Export Lab Reports
                    </a>
                    <a href="#" class="list-group-item list-group-item-action">
                        <i class="fas fa-calendar-check text-danger me-2"></i>
                        View Pending Tests
                    </a>
                </div>
            </div>
        </div>
    </div>

    <!-- Lab-wise Performance Table -->
    <div class="content-card">
        <h3 class="form-title"><i class="fas fa-table"></i> Lab-wise Performance</h3>
        <div class="table-responsive">
            <table class="data-table">
                <thead>
                    <tr>
                        <th>Lab Name</th>
                        <th>Total Tests</th>
                        <th>Total Requests</th>
                        <th>Completed Tests</th>
                        <th>Pending Tests</th>
                        <th>Total Revenue (₹)</th>
                        <th>Efficiency Score</th>
                    </tr>
                </thead>
                <tbody>
                    <% if(analyticsLabRequestCount.isEmpty()) { %>
                        <tr>
                            <td colspan="7" class="text-center py-4">
                                <div class="empty-state">
                                    <i class="fas fa-flask"></i>
                                    <h4>No Lab Data Available</h4>
                                    <p>Add labs to see performance metrics</p>
                                </div>
                            </td>
                        </tr>
                    <% } else {
                        for(Map.Entry<String, Integer> entry : analyticsLabRequestCount.entrySet()) {
                            String labName = entry.getKey();
                            int requests = entry.getValue();
                            int tests = analyticsLabTestCount.getOrDefault(labName, 0);
                            double revenue = analyticsLabRevenue.getOrDefault(labName, 0.0);
                            
                            // Simulate completed vs pending
                            int completed = (int)(requests * analyticsCompletionRate / 100);
                            int pending = requests - completed;
                            
                            // Calculate efficiency score
                            double efficiency = analyticsTotalStaff > 0 ? 
                                ((completed * 10.0) + (revenue / 1000.0) - (pending * 5.0)) / analyticsTotalStaff : 0;
                            efficiency = Math.max(0, Math.min(100, efficiency));
                            
                            String efficiencyClass = efficiency >= 80 ? "bg-success" : 
                                                   efficiency >= 60 ? "bg-warning" : "bg-danger";
                    %>
                        <tr>
                            <td><strong><%= labName %></strong></td>
                            <td><%= tests %></td>
                            <td><%= requests %></td>
                            <td>
                                <span class="badge bg-success">
                                    <%= completed %>
                                </span>
                            </td>
                            <td>
                                <span class="badge bg-warning">
                                    <%= pending %>
                                </span>
                            </td>
                            <td class="fw-bold">₹<%= String.format("%.2f", revenue) %></td>
                            <td>
                                <span class="badge <%= efficiencyClass %> text-white">
                                    <%= String.format("%.0f", efficiency) %>%
                                </span>
                            </td>
                        </tr>
                    <% } } %>
                </tbody>
                <tfoot>
                    <tr class="fw-bold" style="background-color: rgba(46, 125, 50, 0.05);">
                        <td>TOTAL</td>
                        <td><%= analyticsTotalTests %></td>
                        <td><%= analyticsTotalRequests %></td>
                        <td><%= analyticsCompletedTests %></td>
                        <td><%= analyticsPendingTests %></td>
                        <td style="color: var(--primary-green);">₹<%= String.format("%.2f", analyticsTotalRevenue) %></td>
                        <td><%= String.format("%.0f", analyticsCompletionRate) %>%</td>
                    </tr>
                </tfoot>
            </table>
        </div>
    </div>

    <!-- Recent Lab Requests -->
    <div class="content-card">
        <h3 class="form-title"><i class="fas fa-history"></i> Recent Lab Requests</h3>
        <div class="table-responsive">
            <table class="data-table">
                <thead>
                    <tr>
                        <th>Request ID</th>
                        <th>Patient Name</th>
                        <th>Lab</th>
                        <th>Test Count</th>
                        <th>Status</th>
                        <th>Requested Date</th>
                        <th>Actions</th>
                    </tr>
                </thead>
                <tbody>
                    <% if(analyticsRecentLabRequests.isEmpty()) { %>
                        <tr>
                            <td colspan="7" class="text-center py-4">
                                <div class="empty-state">
                                    <i class="fas fa-file-medical"></i>
                                    <h4>No Recent Requests</h4>
                                    <p>No lab requests have been made recently</p>
                                </div>
                            </td>
                        </tr>
                    <% } else {
                        for(Map<String, String> labReq : analyticsRecentLabRequests) { 
                            String status = labReq.get("status");
                            String statusClass = "badge-pending";
                            if("completed".equalsIgnoreCase(status)) {
                                statusClass = "badge-confirmed";
                            } else if("requested".equalsIgnoreCase(status)) {
                                statusClass = "badge-pending";
                            }
                    %>
                        <tr>
                            <td><code><%= labReq.get("request_id") %></code></td>
                            <td><strong><%= labReq.get("patient_name") %></strong></td>
                            <td><%= labReq.get("lab_name") %></td>
                            <td>
                                <span class="badge bg-info">
                                    <%= labReq.get("test_count") %> tests
                                </span>
                            </td>
                            <td>
                                <span class="status-badge <%= statusClass %>">
                                    <%= status.toUpperCase() %>
                                </span>
                            </td>
                            <td><%= labReq.get("requested_date") %></td>
                            <td>
                                <div class="btn-group btn-group-sm">
                                    <button class="btn btn-outline-primary" 
                                            onclick="viewLabRequestDetails('<%= labReq.get("request_id") %>')">
                                        <i class="fas fa-eye"></i>
                                    </button>
                                    <button class="btn btn-outline-success" 
                                            onclick="updateLabRequestStatus('<%= labReq.get("request_id") %>')">
                                        <i class="fas fa-edit"></i>
                                    </button>
                                </div>
                            </td>
                        </tr>
                    <% } } %>
                </tbody>
            </table>
        </div>
    </div>

    <!-- Search and Filter Lab Tests -->
    <div class="content-card">
        <h3 class="form-title"><i class="fas fa-search"></i> Search Lab Tests & Requests</h3>
        <form id="labSearchForm" class="row g-3">
            <div class="col-md-3">
                <label class="form-label">Test Name</label>
                <input type="text" class="form-control" placeholder="Search test...">
            </div>
            <div class="col-md-2">
                <label class="form-label">Category</label>
                <select class="form-select">
                    <option value="">All Categories</option>
                    <% for(String category : analyticsCategoryCount.keySet()) { %>
                        <option value="<%= category %>"><%= category %></option>
                    <% } %>
                </select>
            </div>
            <div class="col-md-2">
                <label class="form-label">Lab</label>
                <select class="form-select">
                    <option value="">All Labs</option>
                    <% for(String lab : analyticsLabRequestCount.keySet()) { %>
                        <option value="<%= lab %>"><%= lab %></option>
                    <% } %>
                </select>
            </div>
            <div class="col-md-2">
                <label class="form-label">Status</label>
                <select class="form-select">
                    <option value="">All Status</option>
                    <option value="completed">Completed</option>
                    <option value="pending">Pending</option>
                    <option value="requested">Requested</option>
                </select>
            </div>
            <div class="col-md-3 d-flex align-items-end">
                <button type="submit" class="btn-CareSuite w-100">
                    <i class="fas fa-search me-2"></i> Search
                </button>
            </div>
        </form>
    </div>
</section>

<script>
// Lab Analytics Functions
function viewLabRequestDetails(requestId) {
    alert('Viewing details for request: ' + requestId);
    // In real implementation, fetch and show request details
}

function updateLabRequestStatus(requestId) {
    const newStatus = prompt('Enter new status (completed/pending):');
    if(newStatus) {
        fetch('UpdateLabRequestStatusServlet?request_id=' + requestId + '&status=' + newStatus, {
            method: 'POST'
        })
        .then(response => {
            if(response.ok) {
                alert('Request status updated successfully');
                location.reload();
            } else {
                alert('Failed to update request status');
            }
        })
        .catch(error => {
            console.error('Error:', error);
            alert('Failed to update request status');
        });
    }
}

// Initialize lab analytics charts
document.addEventListener('DOMContentLoaded', function() {
    // Additional chart for lab revenue distribution
    if(document.getElementById('labRevenueChart')) {
        const labRevenueLabels = [<%= analyticsLabRevenue.keySet().stream().map(l -> "'" + l + "'").collect(java.util.stream.Collectors.joining(", ")) %>];
        const labRevenueData = [<%= analyticsLabRevenue.values().stream().map(v -> String.format("%.2f", v)).collect(java.util.stream.Collectors.joining(", ")) %>];
        
        const ctx = document.getElementById('labRevenueChart').getContext('2d');
        new Chart(ctx, {
            type: 'bar',
            data: {
                labels: labRevenueLabels,
                datasets: [{
                    label: 'Revenue (₹)',
                    data: labRevenueData,
                    backgroundColor: '#2e7d32',
                    borderColor: '#1b5e20',
                    borderWidth: 1
                }]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                plugins: {
                    legend: {
                        display: false
                    }
                },
                scales: {
                    y: {
                        beginAtZero: true,
                        title: {
                            display: true,
                            text: 'Revenue (₹)'
                        }
                    }
                }
            }
        });
    }
});
</script>
<section id="addLab" class="content-section">
    <div class="section-header">
        <h2><i class="fas fa-flask"></i> Add Lab</h2>
        <p class="text-muted">Create a new lab under this hospital</p>
    </div>

    <div class="form-container">
        <div class="form-card">
            <form action="AddLabServlet" method="post" id="labForm">

                <input type="hidden" name="hospital_id" value="<%= hospitalId %>">

                <div class="form-group">
                    <label class="form-label required">Lab Name</label>
                    <input type="text" name="lab_name" class="form-control" required 
                           maxlength="100" placeholder="e.g., Central Pathology Lab, Radiology Department">
                    <small class="form-text text-muted">Lab name should be unique and at least 3 characters</small>
                    <div class="error-message text-danger small mt-1" style="display: none;">
                        <i class="fas fa-exclamation-circle me-1"></i>
                        <span class="error-text"></span>
                    </div>
                </div>

                <div class="form-group mt-3">
                    <label class="form-label required">Location</label>
                    <input type="text" name="location" class="form-control" required
                           maxlength="200" placeholder="e.g., Ground Floor, Block B, Near Reception">
                    <small class="form-text text-muted">Enter complete location details (floor, wing, building)</small>
                    <div class="error-message text-danger small mt-1" style="display: none;">
                        <i class="fas fa-exclamation-circle me-1"></i>
                        <span class="error-text"></span>
                    </div>
                </div>

                <div class="form-group mt-3">
                    <label class="form-label">Lab Type</label>
                    <select name="lab_type" class="form-select">
                        <option value="">Select Lab Type</option>
                        <option value="PATHOLOGY">Pathology Lab</option>
                        <option value="RADIOLOGY">Radiology Department</option>
                        <option value="CARDIOLOGY">Cardiology Lab</option>
                        <option value="NEUROLOGY">Neurology Lab</option>
                        <option value="MICROBIOLOGY">Microbiology Lab</option>
                        <option value="BIOCHEMISTRY">Biochemistry Lab</option>
                        <option value="HEMATOLOGY">Hematology Lab</option>
                        <option value="OTHER">Other</option>
                    </select>
                    <div class="error-message text-danger small mt-1" style="display: none;">
                        <i class="fas fa-exclamation-circle me-1"></i>
                        <span class="error-text"></span>
                    </div>
                </div>

                <div class="form-group mt-3">
                    <label class="form-label">Contact Number (Optional)</label>
                    <input type="tel" name="contact_number" class="form-control" 
                           maxlength="10" pattern="[6-9][0-9]{9}"
                           placeholder="9876543210">
                    <small class="form-text text-muted">Optional: 10-digit contact number for the lab</small>
                    <div class="error-message text-danger small mt-1" style="display: none;">
                        <i class="fas fa-exclamation-circle me-1"></i>
                        <span class="error-text"></span>
                    </div>
                </div>

                <div class="form-group mt-3">
                    <label class="form-label">Description (Optional)</label>
                    <textarea name="description" class="form-control" rows="3"
                              placeholder="Brief description of lab services, equipment, specializations..."></textarea>
                    <div class="error-message text-danger small mt-1" style="display: none;">
                        <i class="fas fa-exclamation-circle me-1"></i>
                        <span class="error-text"></span>
                    </div>
                </div>

                <div class="d-flex justify-content-between mt-4">
                    <button type="button" class="btn btn-secondary" onclick="resetLabForm()">
                        <i class="fas fa-redo me-2"></i> Clear Form
                    </button>
                    <button type="submit" class="btn-CareSuite" id="submitLabBtn">
                        <i class="fas fa-save me-2"></i> Create Lab
                    </button>
                </div>

            </form>
        </div>
    </div>
</section>

<%
List<Integer> labIds = new ArrayList<>();
List<String> labNames = new ArrayList<>();




Connection labCon1 = null;
PreparedStatement labPs = null;
ResultSet labRs = null;

try {
    labCon1 = com.hospital.util.DBConnection.getConnection();
    labPs = labCon1.prepareStatement(
        "SELECT id, name FROM laboratories " +
        "WHERE hospital_id = ? AND status = 'active'"
    );
    labPs.setInt(1, hospitalId);

    labRs = labPs.executeQuery();
    while (labRs.next()) {
        labIds.add(labRs.getInt("id"));
        labNames.add(labRs.getString("name"));
    }

} catch (Exception e) {
    e.printStackTrace();
} finally {
    try { if (labRs != null) labRs.close(); } catch (Exception ignored) {}
    try { if (labPs != null) labPs.close(); } catch (Exception ignored) {}
    try { if (labCon1 != null) labCon1.close(); } catch (Exception ignored) {}
}
%>


<section id="addLabAssistant" class="content-section">
    <div class="section-header">
        <h2><i class="fas fa-user-nurse"></i> Add Lab Assistant</h2>
        <p class="text-muted">Assign lab assistant to a lab</p>
    </div>

    <div class="form-container">
        <div class="form-card">
            <form action="AddLabAssistantServlet" method="post" id="labAssistantForm">

                <input type="hidden" name="hospital_id" value="<%= hospitalId %>">

                <div class="form-group">
                    <label class="form-label required">Select Lab</label>
                    <select name="lab_id" class="form-select" required>
                        <option value="">Select Lab</option>
                        <% if(labIds != null && !labIds.isEmpty()) {
                            for (int i = 0; i < labIds.size(); i++) { %>
                                <option value="<%= labIds.get(i) %>">
                                    <%= labNames.get(i) %>
                                </option>
                            <% }
                        } else { %>
                            <option value="" disabled>No labs available. Please add a lab first.</option>
                        <% } %>
                    </select>
                    <small class="form-text text-muted">Select the lab where this assistant will work</small>
                    <div class="error-message text-danger small mt-1" style="display: none;">
                        <i class="fas fa-exclamation-circle me-1"></i>
                        <span class="error-text"></span>
                    </div>
                </div>

                <div class="form-group mt-3">
                    <label class="form-label required">Full Name</label>
                    <input type="text" name="name" class="form-control" required 
                           maxlength="100" placeholder="e.g., John Doe">
                    <small class="form-text text-muted">Enter lab assistant's full name</small>
                    <div class="error-message text-danger small mt-1" style="display: none;">
                        <i class="fas fa-exclamation-circle me-1"></i>
                        <span class="error-text"></span>
                    </div>
                </div>

                <div class="form-group mt-3">
                    <label class="form-label required">Email</label>
                    <input type="email" name="email" class="form-control" required 
                           maxlength="100" placeholder="lab.assistant@example.com">
                    <small class="form-text text-muted">Valid email address for login and communication</small>
                    <div class="error-message text-danger small mt-1" style="display: none;">
                        <i class="fas fa-exclamation-circle me-1"></i>
                        <span class="error-text"></span>
                    </div>
                </div>

                <div class="form-group mt-3">
                    <label class="form-label">Phone Number (Optional)</label>
                    <input type="tel" name="phone" class="form-control" 
                           maxlength="10" pattern="[6-9][0-9]{9}"
                           placeholder="9876543210">
                    <small class="form-text text-muted">Optional: 10-digit mobile number (starts with 6-9)</small>
                    <div class="error-message text-danger small mt-1" style="display: none;">
                        <i class="fas fa-exclamation-circle me-1"></i>
                        <span class="error-text"></span>
                    </div>
                </div>

                <div class="form-group mt-3">
                    <label class="form-label">Designation (Optional)</label>
                    <select name="designation" class="form-select">
                        <option value="">Select Designation</option>
                        <option value="Lab Technician">Lab Technician</option>
                        <option value="Lab Assistant">Lab Assistant</option>
                        <option value="Phlebotomist">Phlebotomist</option>
                        <option value="Radiology Technician">Radiology Technician</option>
                        <option value="Pathology Assistant">Pathology Assistant</option>
                        <option value="Medical Lab Technologist">Medical Lab Technologist</option>
                    </select>
                    <div class="error-message text-danger small mt-1" style="display: none;">
                        <i class="fas fa-exclamation-circle me-1"></i>
                        <span class="error-text"></span>
                    </div>
                </div>

                <div class="form-group mt-3">
                    <label class="form-label">Qualification (Optional)</label>
                    <input type="text" name="qualification" class="form-control" 
                           maxlength="200" placeholder="e.g., B.Sc Medical Lab Technology, Diploma in Lab Tech">
                    <div class="error-message text-danger small mt-1" style="display: none;">
                        <i class="fas fa-exclamation-circle me-1"></i>
                        <span class="error-text"></span>
                    </div>
                </div>

                <div class="form-group mt-3">
                    <label class="form-label">Experience (Years) (Optional)</label>
                    <input type="number" name="experience_years" class="form-control" 
                           min="0" max="50" step="1" placeholder="e.g., 3">
                    <div class="error-message text-danger small mt-1" style="display: none;">
                        <i class="fas fa-exclamation-circle me-1"></i>
                        <span class="error-text"></span>
                    </div>
                </div>

                <div class="d-flex justify-content-between mt-4">
                    <button type="button" class="btn btn-secondary" onclick="resetLabAssistantForm()">
                        <i class="fas fa-redo me-2"></i> Clear Form
                    </button>
                    <button type="submit" class="btn-CareSuite" id="submitLabAssistantBtn">
                        <i class="fas fa-save me-2"></i> Add Lab Assistant
                    </button>
                </div>

            </form>
        </div>
    </div>
</section>

<section id="supportStaff" class="content-section">
    <div class="section-header">
        <h2><i class="fas fa-users"></i> Support Staff Management</h2>
        <div class="text-muted">Manage housekeeping, security & helpers</div>
    </div>

    <!-- Add Support Staff -->
    <div class="content-card">
        <h3 class="form-title"><i class="fas fa-user-plus"></i> Add Support Staff</h3>

        <form action="AddSupportStaffServlet" method="post">
            <input type="hidden" name="hospital_id" value="<%= hospitalId %>">

            <div class="row">
                <div class="col-md-6">
                    <label class="form-label">Full Name</label>
                    <input type="text" name="name" class="form-control" required>
                </div>

                <div class="col-md-6">
                    <label class="form-label">Phone</label>
                    <input type="tel" name="phone" class="form-control" required>
                </div>
            </div>

            <div class="row mt-3">
                <div class="col-md-4">
                    <label class="form-label">Role</label>
                    <select name="role" class="form-select" required>
                        <option value="">Select</option>
                        <option>Cleaner</option>
                        <option>Ward Boy</option>
                        <option>Security</option>
                        <option>Driver</option>
                        <option>Maintenance</option>
                    </select>
                </div>

                <div class="col-md-4">
                    <label class="form-label">Department</label>
                    <select name="department" class="form-select">
                        <option>General</option>
                        <option>ICU</option>
                        <option>Ward</option>
                        <option>OT</option>
                        <option>Emergency</option>
                    </select>
                </div>

                <div class="col-md-4">
                    <label class="form-label">Shift</label>
                    <select name="shift" class="form-select" required>
                        <option>MORNING</option>
                        <option>EVENING</option>
                        <option>NIGHT</option>
                    </select>
                </div>
            </div>

            <button class="btn-CareSuite mt-4">
                <i class="fas fa-save me-2"></i> Add Staff
            </button>
        </form>
    </div>
    <div class="content-card">
    <h3 class="form-title"><i class="fas fa-users"></i> Support Staff List</h3>

    <table class="data-table">
        <thead>
            <tr>
                <th>Name</th>
                <th>Role</th>
                <th>Department</th>
                <th>Shift</th>
                <th>Status</th>
            </tr>
        </thead>
        <tbody>
        <% 
            Connection ssCon = DBConnection.getConnection();
            PreparedStatement ssPs = ssCon.prepareStatement(
                "SELECT * FROM support_staff WHERE hospital_id=?"
            );
            ssPs.setInt(1, hospitalId);
            ResultSet ssRs = ssPs.executeQuery();

            while(ssRs.next()) {
        %>
            <tr>
                <td><%= ssRs.getString("name") %></td>
                <td><%= ssRs.getString("staff_type") %></td>
                <td><%= ssRs.getString("department") %></td>
                <td><%= ssRs.getString("shift") %></td>
                <td>
                    <%
					    String status = ssRs.getString("status"); // active / inactive
					    boolean isActive = "active".equalsIgnoreCase(status);
					%>
					
					<span class="status-badge <%= isActive ? "badge-confirmed" : "badge-cancelled" %>">
					    <%= isActive ? "Active" : "Inactive" %>
					</span>

                </td>
            </tr>
        <% } ssCon.close(); %>
        </tbody>
    </table>
</div>
</section>
    
  

        <!-- View Staff Section -->
        <section id="viewStaff" class="content-section">
            <div class="section-header">
                <h2><i class="fas fa-users"></i> Hospital Staff</h2>
                <div class="text-muted">Manage all hospital staff members</div>
            </div>

            <!-- Doctors -->
            <div class="content-card">
                <h3 class="form-title"><i class="fas fa-user-md"></i> Doctors (<%= doctorCount %>)</h3>
                <div class="table-responsive">
    <table class="data-table">
        <thead>
            <tr>
                <th>Name</th>
                <th>Email</th>
                <th>Specialization</th>
                <th>Doctor Type</th> <!-- NEW -->
                <th>Status</th>
            </tr>
        </thead>
        <tbody>
            <%
                if(doctorList.isEmpty()) {
            %>
                <tr>
                    <td colspan="5" class="text-center py-4"> <!-- updated colspan -->
                        <div class="empty-state">
                            <i class="fas fa-user-md"></i>
                            <h4>No Doctors Found</h4>
                            <p>Add your first doctor using the "Add Doctor" section</p>
                        </div>
                    </td>
                </tr>
            <%
                } else {
                    for(Map<String,String> doctor : doctorList) {
                        int type = Integer.parseInt(doctor.get("type"));
            %>
                <tr>
                    <td><strong><%= doctor.get("name") %></strong></td>
                    <td><%= doctor.get("email") %></td>
                    <td>
                        <span class="status-badge badge-confirmed">
                            <%= doctor.get("specialization") %>
                        </span>
                    </td>

                    <!-- ✅ NEW COLUMN -->
                    <td>
                        <% if(type == 0) { %>
                            <span class="status-badge badge-confirmed">Own</span>
                        <% } else { %>
                            <span class="status-badge badge-pending">External</span>
                        <% } %>
                    </td>

                    <td>
                        <span class="status-badge badge-confirmed">Active</span>
                    </td>
                </tr>
            <%
                    }
                }
            %>
        </tbody>
    </table>
</div>
            </div>

            <!-- Nurses -->
            <div class="content-card">
                <h3 class="form-title"><i class="fas fa-user-nurse"></i> Nurses (<%= nurseCount %>)</h3>
                <div class="table-responsive">
                    <table class="data-table">
                        <thead>
                            <tr>
                                <th>Name</th>
                                <th>Email</th>
                                <th>Status</th>
                            </tr>
                        </thead>
                        <tbody>
                            <%
                                if(nurseList.isEmpty()) {
                            %>
                                <tr>
                                    <td colspan="3" class="text-center py-4">
                                        <div class="empty-state">
                                            <i class="fas fa-user-nurse"></i>
                                            <h4>No Nurses Found</h4>
                                            <p>Add your first nurse using the "Add Nurse" section</p>
                                        </div>
                                    </td>
                                </tr>
                            <%
                                } else {
                                    for(Map<String,String> nurse : nurseList) {
                            %>
                                <tr>
                                    <td><strong><%= nurse.get("name") %></strong></td>
                                    <td><%= nurse.get("email") %></td>
                                    <td><span class="status-badge badge-confirmed">Active</span></td>
                                </tr>
                            <%
                                    }
                                }
                            %>
                        </tbody>
                    </table>
                </div>
            </div>

            <!-- Receptionists -->
            <div class="content-card">
                <h3 class="form-title"><i class="fas fa-headset"></i> Receptionists (<%= receptionistCount %>)</h3>
                <div class="table-responsive">
                    <table class="data-table">
                        <thead>
                            <tr>
                                <th>Name</th>
                                <th>Email</th>
                                <th>Status</th>
                            </tr>
                        </thead>
                        <tbody>
                            <%
                                if(Receptionists.isEmpty()) {
                            %>
                                <tr>
                                    <td colspan="3" class="text-center py-4">
                                        <div class="empty-state">
                                            <i class="fas fa-headset"></i>
                                            <h4>No Receptionists Found</h4>
                                            <p>Add your first receptionist using the "Add Receptionist" section</p>
                                        </div>
                                    </td>
                                </tr>
                            <%
                                } else {
                                    for(Map<String,String> receptionist : Receptionists) {
                            %>
                                <tr>
                                    <td><strong><%= receptionist.get("name") %></strong></td>
                                    <td><%= receptionist.get("email") %></td>
                                    <td><span class="status-badge badge-confirmed">Active</span></td>
                                </tr>
                            <%
                                    }
                                }
                            %>
                        </tbody>
                    </table>
                </div>
            </div>
            <!-- Lab Staff -->
<div class="content-card">
    <h3 class="form-title">
        <i class="fas fa-vials"></i> Lab Staff (<%= labStaffCount %>)
    </h3>
    <div class="table-responsive">
        <table class="data-table">
            <thead>
                <tr>
                    <th>Name</th>
                    <th>Email</th>
                    <th>Lab</th>
                    <th>Designation</th>
                    <th>Status</th>
                </tr>
            </thead>
            <tbody>
                <%
                    if(labStaffList.isEmpty()) {
                %>
                    <tr>
                        <td colspan="5" class="text-center py-4">
                            <div class="empty-state">
                                <i class="fas fa-vials"></i>
                                <h4>No Lab Staff Found</h4>
                                <p>Add lab staff using the "Add Lab Assistant" section</p>
                            </div>
                        </td>
                    </tr>
                <%
                    } else {
                        for(Map<String,String> staff : labStaffList) {
                %>
                    <tr>
                        <td><strong><%= staff.get("name") %></strong></td>
                        <td><%= staff.get("email") %></td>
                        <td><%= staff.get("lab_name") %></td>
                        <td>
                            <span class="status-badge badge-info">
                                <%= staff.get("designation") %>
                            </span>
                        </td>
                        <td>
                            <span class="status-badge badge-confirmed">Active</span>
                        </td>
                    </tr>
                <%
                        }
                    }
                %>
            </tbody>
        </table>
    </div>
</div>
<!-- Pharmacists -->
<div class="content-card">
    <h3 class="form-title">
        <i class="fas fa-pills"></i> Pharmacists (<%= pharmacistCount %>)
    </h3>
    <div class="table-responsive">
        <table class="data-table">
            <thead>
                <tr>
                    <th>Name</th>
                    <th>Email</th>
                    <th>License</th>
                    <th>Status</th>
                </tr>
            </thead>
            <tbody>
                <%
                    if(pharmacistList.isEmpty()) {
                %>
                    <tr>
                        <td colspan="4" class="text-center py-4">
                            <div class="empty-state">
                                <i class="fas fa-pills"></i>
                                <h4>No Pharmacists Found</h4>
                                <p>Add pharmacists using the "Add Pharmacist" section</p>
                            </div>
                        </td>
                    </tr>
                <%
                    } else {
                        for(Map<String,String> pharmacist : pharmacistList) {
                %>
                    <tr>
                        <td><strong><%= pharmacist.get("name") %></strong></td>
                        <td><%= pharmacist.get("email") %></td>
                        <td><%= pharmacist.get("license_number") %></td>
                        <td>
                            <span class="status-badge badge-confirmed">Active</span>
                        </td>
                    </tr>
                <%
                        }
                    }
                %>
            </tbody>
        </table>
    </div>
</div>
<!-- Pharmacy Billers -->
<div class="content-card">
    <h3 class="form-title">
        <i class="fas fa-cash-register"></i> Pharmacy Billers (<%= billerCount %>)
    </h3>
    <div class="table-responsive">
        <table class="data-table">
            <thead>
                <tr>
                    <th>Name</th>
                    <th>Email</th>
                    <th>Pharmacy</th>
                    <th>Status</th>
                </tr>
            </thead>
            <tbody>
                <%
                    if(pharmacyBillerList.isEmpty()) {
                %>
                    <tr>
                        <td colspan="4" class="text-center py-4">
                            <div class="empty-state">
                                <i class="fas fa-cash-register"></i>
                                <h4>No Pharmacy Billers Found</h4>
                                <p>Add billers using the "Add Pharmacy Biller" section</p>
                            </div>
                        </td>
                    </tr>
                <%
                    } else {
                        for(Map<String,String> biller : pharmacyBillerList) {
                %>
                    <tr>
                        <td><strong><%= biller.get("name") %></strong></td>
                        <td><%= biller.get("email") %></td>
                        <td><%= biller.get("pharmacy_name") %></td>
                        <td>
                            <span class="status-badge badge-confirmed">Active</span>
                        </td>
                    </tr>
                <%
                        }
                    }
                %>
            </tbody>
        </table>
    </div>
</div>


            
        </section>
        
        <!-- Manage Leaves Section -->
		<!-- Manage Leaves Section -->
<section id="manageLeaves" class="content-section">
    <div class="section-header">
        <h2><i class="fas fa-calendar-times"></i> Manage Doctor Leaves</h2>
        <div class="text-muted">View and manage leave requests from doctors with pending appointment counts</div>
    </div>

    <%
        // Database variables for leaves
        Connection leavesCon = null;
        PreparedStatement leavesPs = null;
        ResultSet leavesRs = null;
        
        List<Map<String, String>> pendingLeaves = new ArrayList<>();
        List<Map<String, String>> approvedLeaves = new ArrayList<>();
        List<Map<String, String>> rejectedLeaves = new ArrayList<>();
        Map<Integer, Integer> doctorPendingAppointments = new HashMap<>(); // Map to store pending appointments count per doctor
        int totalPending = 0;
        int totalApproved = 0;
        int totalRejected = 0;
        
        try {
            leavesCon = DBConnection.getConnection();
            
            // First, get pending appointments count for all doctors
            PreparedStatement pendingAppPs = leavesCon.prepareStatement(
                "SELECT d.id as doctor_id, COUNT(a.id) as pending_count " +
                "FROM doctors d " +
                "LEFT JOIN appointments a ON d.id = a.doctor_id " +
                "AND a.status = 'pending' " +
                "AND a.appointment_date >= CURDATE() " +
                "WHERE d.hospital_id = ? " +
                "GROUP BY d.id"
            );
            pendingAppPs.setInt(1, hospitalId);
            ResultSet pendingAppRs = pendingAppPs.executeQuery();
            
            while(pendingAppRs.next()) {
                doctorPendingAppointments.put(
                    pendingAppRs.getInt("doctor_id"), 
                    pendingAppRs.getInt("pending_count")
                );
            }
            pendingAppRs.close();
            pendingAppPs.close();
            
            // Fetch all leaves for doctors in this hospital
            leavesPs = leavesCon.prepareStatement(
                "SELECT dl.*, d.name as doctor_name, d.email as doctor_email, " +
                "d.specialization as doctor_specialization " +
                "FROM doctor_leaves dl " +
                "JOIN doctors d ON dl.doctor_id = d.id " +
                "WHERE dl.hospital_id = ? " +
                "ORDER BY dl.leave_date DESC, dl.created_at DESC"
            );
            leavesPs.setInt(1, hospitalId);
            leavesRs = leavesPs.executeQuery();
            
            while(leavesRs.next()) {
                Map<String, String> leave = new HashMap<>();
                leave.put("id", String.valueOf(leavesRs.getInt("id")));
                leave.put("doctor_id", String.valueOf(leavesRs.getInt("doctor_id")));
                leave.put("doctor_name", leavesRs.getString("doctor_name"));
                leave.put("doctor_email", leavesRs.getString("doctor_email"));
                leave.put("doctor_specialization", leavesRs.getString("doctor_specialization"));
                leave.put("leave_date", leavesRs.getDate("leave_date").toString());
                leave.put("leave_type", leavesRs.getString("leave_type"));
                leave.put("start_time", leavesRs.getString("start_time"));
                leave.put("end_time", leavesRs.getString("end_time"));
                leave.put("reason", leavesRs.getString("reason"));
                leave.put("status", leavesRs.getString("status"));
                leave.put("created_at", leavesRs.getTimestamp("created_at").toString());
                
                String status = leavesRs.getString("status");
                if("pending".equalsIgnoreCase(status)) {
                    pendingLeaves.add(leave);
                    totalPending++;
                } else if("approved".equalsIgnoreCase(status)) {
                    approvedLeaves.add(leave);
                    totalApproved++;
                } else if("rejected".equalsIgnoreCase(status)) {
                    rejectedLeaves.add(leave);
                    totalRejected++;
                }
            }
        } catch(Exception e) {
            e.printStackTrace();
        } finally {
            if(leavesRs != null) try { leavesRs.close(); } catch(Exception e) {}
            if(leavesPs != null) try { leavesPs.close(); } catch(Exception e) {}
            if(leavesCon != null) try { leavesCon.close(); } catch(Exception e) {}
        }
        
        int totalLeaves = totalPending + totalApproved + totalRejected;
    %>

    <!-- Leave Stats -->
    <div class="dashboard-stats">
        <div class="stat-card">
            <div class="stat-icon" style="background: rgba(255, 193, 7, 0.1); color: #ffc107;">
                <i class="fas fa-clock"></i>
            </div>
            <div class="stat-info">
                <h3><%= totalPending %></h3>
                <p>Pending Requests</p>
            </div>
        </div>
        
        <div class="stat-card">
            <div class="stat-icon" style="background: rgba(46, 125, 50, 0.1); color: var(--primary-green);">
                <i class="fas fa-check-circle"></i>
            </div>
            <div class="stat-info">
                <h3><%= totalApproved %></h3>
                <p>Approved Leaves</p>
            </div>
        </div>
        
        <div class="stat-card">
            <div class="stat-icon" style="background: rgba(244, 67, 54, 0.1); color: var(--danger-red);">
                <i class="fas fa-times-circle"></i>
            </div>
            <div class="stat-info">
                <h3><%= totalRejected %></h3>
                <p>Rejected Leaves</p>
            </div>
        </div>
        
        <div class="stat-card">
            <div class="stat-icon" style="background: rgba(41, 182, 246, 0.1); color: var(--accent-blue);">
                <i class="fas fa-calendar-alt"></i>
            </div>
            <div class="stat-info">
                <h3><%= totalLeaves %></h3>
                <p>Total Requests</p>
            </div>
        </div>
    </div>

    <!-- Pending Leave Requests -->
    <div class="content-card">
        <h3 class="form-title">
            <i class="fas fa-clock text-warning"></i> Pending Leave Requests (<%= totalPending %>)
        </h3>
        
        <% if(pendingLeaves.isEmpty()) { %>
            <div class="empty-state">
                <i class="fas fa-check-circle text-success"></i>
                <h4>No Pending Requests</h4>
                <p>All leave requests have been processed</p>
            </div>
        <% } else { %>
            <div class="table-responsive">
                <table class="data-table">
                    <thead>
                        <tr>
                            <th>Doctor</th>
                            <th>Specialization</th>
                            <th>Leave Date</th>
                            <th>Leave Type</th>
                            <th>Time (If Half Day)</th>
                            <th>Reason</th>
                            <th>Pending Appointments</th>
                            <th>Requested On</th>
                            <th>Actions</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% for(Map<String, String> leave : pendingLeaves) { 
                            String leaveType = leave.get("leave_type");
                            String timeInfo = "";
                            int doctorId = Integer.parseInt(leave.get("doctor_id"));
                            int pendingCount = doctorPendingAppointments.getOrDefault(doctorId, 0);
                            
                            if("half_day".equals(leaveType)) {
                                String startTime = leave.get("start_time");
                                String endTime = leave.get("end_time");
                                timeInfo = (startTime != null ? startTime : "") + " - " + 
                                          (endTime != null ? endTime : "");
                            } else {
                                timeInfo = "Full Day";
                            }
                            
                            // Determine badge class based on pending appointments
                            String pendingBadgeClass = "badge-confirmed";
                            if(pendingCount > 10) {
                                pendingBadgeClass = "badge-cancelled";
                            } else if(pendingCount > 5) {
                                pendingBadgeClass = "badge-pending";
                            }
                        %>
                            <tr>
                                <td>
                                    <div class="d-flex align-items-center">
                                        <div class="user-avatar" style="width: 36px; height: 36px; font-size: 0.8rem;">
                                            <i class="fas fa-user-md"></i>
                                        </div>
                                        <div class="ms-2">
                                            <strong><%= leave.get("doctor_name") %></strong><br>
                                            <small class="text-muted"><%= leave.get("doctor_email") %></small>
                                        </div>
                                    </div>
                                </td>
                                <td>
                                    <span class="badge bg-info">
                                        <%= leave.get("doctor_specialization") %>
                                    </span>
                                </td>
                                <td>
                                    <strong><%= leave.get("leave_date") %></strong>
                                </td>
                                <td>
                                    <span class="badge <%= "full_day".equals(leaveType) ? "bg-primary" : "bg-warning" %>">
                                        <%= leaveType.toUpperCase().replace("_", " ") %>
                                    </span>
                                </td>
                                <td><%= timeInfo %></td>
                                <td><%= leave.get("reason") %></td>
                                <td>
                                    <span class="status-badge <%= pendingBadgeClass %>">
                                        <i class="fas fa-calendar-alt me-1"></i>
                                        <%= pendingCount %> pending
                                    </span>
                                </td>
                                <td><%= leave.get("created_at") %></td>
                                <td>
                                    <div class="btn-group btn-group-sm">
                                        <button class="btn btn-success" 
                                                onclick="approveLeave(<%= leave.get("id") %>, '<%= leave.get("doctor_name") %>', <%= pendingCount %>)"
                                                <%= pendingCount > 0 ? "" : "" %>>
                                            <i class="fas fa-check"></i> Approve
                                        </button>
                                        <button class="btn btn-danger" 
                                                onclick="rejectLeave(<%= leave.get("id") %>, '<%= leave.get("doctor_name") %>')">
                                            <i class="fas fa-times"></i> Reject
                                        </button>
                                    </div>
                                </td>
                            </tr>
                        <% } %>
                    </tbody>
                </table>
            </div>
        <% } %>
    </div>

    <!-- Approved Leaves -->
    <div class="content-card">
        <h3 class="form-title">
            <i class="fas fa-check-circle text-success"></i> Approved Leaves (<%= totalApproved %>)
        </h3>
        
        <% if(approvedLeaves.isEmpty()) { %>
            <div class="empty-state">
                <i class="fas fa-calendar-check text-muted"></i>
                <h4>No Approved Leaves</h4>
                <p>No leaves have been approved yet</p>
            </div>
        <% } else { %>
            <div class="table-responsive">
                <table class="data-table">
                    <thead>
                        <tr>
                            <th>Doctor</th>
                            <th>Specialization</th>
                            <th>Leave Date</th>
                            <th>Leave Type</th>
                            <th>Reason</th>
                            <th>Approved On</th>
                            <th>Status</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% for(Map<String, String> leave : approvedLeaves) { %>
                            <tr>
                                <td>
                                    <div class="d-flex align-items-center">
                                        <div class="user-avatar" style="width: 36px; height: 36px; font-size: 0.8rem;">
                                            <i class="fas fa-user-md"></i>
                                        </div>
                                        <div class="ms-2">
                                            <strong><%= leave.get("doctor_name") %></strong>
                                        </div>
                                    </div>
                                </td>
                                <td><%= leave.get("doctor_specialization") %></td>
                                <td><%= leave.get("leave_date") %></td>
                                <td>
                                    <span class="badge bg-success">
                                        <%= leave.get("leave_type").toUpperCase().replace("_", " ") %>
                                    </span>
                                </td>
                                <td><%= leave.get("reason") %></td>
                                <td><%= leave.get("updated_at") %></td>
                                <td>
                                    <span class="status-badge badge-confirmed">
                                        Approved
                                    </span>
                                </td>
                            </tr>
                        <% } %>
                    </tbody>
                </table>
            </div>
        <% } %>
    </div>

    <!-- Rejected Leaves -->
    <div class="content-card">
        <h3 class="form-title">
            <i class="fas fa-times-circle text-danger"></i> Rejected Leaves (<%= totalRejected %>)
        </h3>
        
        <% if(rejectedLeaves.isEmpty()) { %>
            <div class="empty-state">
                <i class="fas fa-calendar-times text-muted"></i>
                <h4>No Rejected Leaves</h4>
                <p>No leaves have been rejected yet</p>
            </div>
        <% } else { %>
            <div class="table-responsive">
                <table class="data-table">
                    <thead>
                        <tr>
                            <th>Doctor</th>
                            <th>Specialization</th>
                            <th>Leave Date</th>
                            <th>Leave Type</th>
                            <th>Reason</th>
                            <th>Rejected On</th>
                            <th>Status</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% for(Map<String, String> leave : rejectedLeaves) { %>
                            <tr>
                                <td>
                                    <div class="d-flex align-items-center">
                                        <div class="user-avatar" style="width: 36px; height: 36px; font-size: 0.8rem;">
                                            <i class="fas fa-user-md"></i>
                                        </div>
                                        <div class="ms-2">
                                            <strong><%= leave.get("doctor_name") %></strong>
                                        </div>
                                    </div>
                                </td>
                                <td><%= leave.get("doctor_specialization") %></td>
                                <td><%= leave.get("leave_date") %></td>
                                <td>
                                    <span class="badge bg-secondary">
                                        <%= leave.get("leave_type").toUpperCase().replace("_", " ") %>
                                    </span>
                                </td>
                                <td><%= leave.get("reason") %></td>
                                <td><%= leave.get("updated_at") %></td>
                                <td>
                                    <span class="status-badge badge-cancelled">
                                        Rejected
                                    </span>
                                </td>
                            </tr>
                        <% } %>
                    </tbody>
                </table>
            </div>
        <% } %>
    </div>

    <!-- Summary of Doctors with Pending Appointments -->
    <div class="content-card">
        <h3 class="form-title">
            <i class="fas fa-chart-bar"></i> Doctor Appointment Summary
        </h3>
        <div class="table-responsive">
            <table class="data-table">
                <thead>
                    <tr>
                        <th>Doctor</th>
                        <th>Specialization</th>
                        <th>Pending Appointments</th>
                        <th>Current Leave Status</th>
                        <th>Action</th>
                    </tr>
                </thead>
                <tbody>
                    <%
                        // Get all doctors with their pending appointments
                        Connection doctorSummaryCon = null;
                        PreparedStatement doctorSummaryPs = null;
                        ResultSet doctorSummaryRs = null;
                        
                        try {
                            doctorSummaryCon = DBConnection.getConnection();
                            doctorSummaryPs = doctorSummaryCon.prepareStatement(
                                "SELECT d.id, d.name, d.specialization, " +
                                "COUNT(a.id) as pending_count, " +
                                "MAX(CASE WHEN dl.status = 'pending' THEN dl.leave_date END) as pending_leave_date " +
                                "FROM doctors d " +
                                "LEFT JOIN appointments a ON d.id = a.doctor_id " +
                                "AND a.status = 'pending' " +
                                "AND a.appointment_date >= CURDATE() " +
                                "LEFT JOIN doctor_leaves dl ON d.id = dl.doctor_id " +
                                "AND dl.status = 'pending' " +
                                "WHERE d.hospital_id = ? " +
                                "GROUP BY d.id, d.name, d.specialization " +
                                "HAVING pending_count > 0 OR pending_leave_date IS NOT NULL " +
                                "ORDER BY pending_count DESC"
                            );
                            doctorSummaryPs.setInt(1, hospitalId);
                            doctorSummaryRs = doctorSummaryPs.executeQuery();
                            
                            boolean hasSummaryData = false;
                            while(doctorSummaryRs.next()) {
                                hasSummaryData = true;
                                int docId = doctorSummaryRs.getInt("id");
                                String docName = doctorSummaryRs.getString("name");
                                String specialization = doctorSummaryRs.getString("specialization");
                                int pendingCount = doctorSummaryRs.getInt("pending_count");
                                String pendingLeaveDate = doctorSummaryRs.getString("pending_leave_date");
                    %>
                                <tr>
                                    <td><strong><%= docName %></strong></td>
                                    <td><span class="badge bg-info"><%= specialization %></span></td>
                                    <td>
                                        <span class="status-badge <%= pendingCount > 10 ? "badge-cancelled" : (pendingCount > 5 ? "badge-pending" : "badge-confirmed") %>">
                                            <%= pendingCount %> pending
                                        </span>
                                    </td>
                                    <td>
                                        <% if(pendingLeaveDate != null) { %>
                                            <span class="status-badge badge-pending">
                                                <i class="fas fa-clock me-1"></i> Leave requested for <%= pendingLeaveDate %>
                                            </span>
                                        <% } else { %>
                                            <span class="status-badge badge-confirmed">
                                                <i class="fas fa-check me-1"></i> No pending leaves
                                            </span>
                                        <% } %>
                                    </td>
                                    <td>
                                        <button class="btn btn-sm btn-outline-primary" 
                                                onclick="viewDoctorAppointments(<%= docId %>)">
                                            <i class="fas fa-eye me-1"></i> View Appointments
                                        </button>
                                    </td>
                                </tr>
                    <%
                            }
                            if(!hasSummaryData) {
                    %>
                                <tr>
                                    <td colspan="5" class="text-center py-3">
                                        <div class="text-muted">
                                            <i class="fas fa-info-circle me-2"></i>
                                            No doctors with pending appointments or leave requests
                                        </div>
                                    </td>
                                </tr>
                    <%
                            }
                        } catch(Exception e) {
                            e.printStackTrace();
                        } finally {
                            if(doctorSummaryRs != null) try { doctorSummaryRs.close(); } catch(Exception e) {}
                            if(doctorSummaryPs != null) try { doctorSummaryPs.close(); } catch(Exception e) {}
                            if(doctorSummaryCon != null) try { doctorSummaryCon.close(); } catch(Exception e) {}
                        }
                    %>
                </tbody>
            </table>
        </div>
    </div>

    <!-- Bulk Actions and Filters -->
    <div class="content-card">
        <h3 class="form-title">
            <i class="fas fa-filter"></i> Filter & Search Leaves
        </h3>
        
        <form id="leaveFilterForm" class="row g-3">
            <div class="col-md-2">
                <label class="form-label">Doctor Name</label>
                <input type="text" class="form-control" placeholder="Search doctor...">
            </div>
            <div class="col-md-2">
                <label class="form-label">Status</label>
                <select class="form-select">
                    <option value="">All Status</option>
                    <option value="pending">Pending</option>
                    <option value="approved">Approved</option>
                    <option value="rejected">Rejected</option>
                </select>
            </div>
            <div class="col-md-2">
                <label class="form-label">Leave Type</label>
                <select class="form-select">
                    <option value="">All Types</option>
                    <option value="full_day">Full Day</option>
                    <option value="half_day">Half Day</option>
                </select>
            </div>
            <div class="col-md-2">
                <label class="form-label">Pending Appointments</label>
                <select class="form-select">
                    <option value="">All</option>
                    <option value="high">High (>10)</option>
                    <option value="medium">Medium (5-10)</option>
                    <option value="low">Low (<5)</option>
                </select>
            </div>
            <div class="col-md-2">
                <label class="form-label">From Date</label>
                <input type="date" class="form-control">
            </div>
            <div class="col-md-2 d-flex align-items-end">
                <button type="submit" class="btn-CareSuite w-100">
                    <i class="fas fa-search me-2"></i> Search
                </button>
            </div>
        </form>
    </div>
</section>

        <!-- Appointments Section -->
        <section id="appointments" class="content-section">
            <div class="section-header">
                <h2><i class="fas fa-calendar-check"></i> Appointments</h2>
                <div class="text-muted">Manage patient appointments</div>
            </div>

            <div class="content-card">
                <div class="d-flex justify-content-between align-items-center mb-3">
                    <h4>All Appointments (<%= appointmentCount %>)</h4>
                    <div class="btn-group">
                        <button class="btn-CareSuite btn-sm">
                            <i class="fas fa-plus me-1"></i> New Appointment
                        </button>
                    </div>
                </div>

                <%
                    if(appointmentList.isEmpty()) {
                %>
                    <div class="empty-state">
                        <i class="fas fa-calendar-times"></i>
                        <h4>No Appointments Found</h4>
                        <p>No appointments have been scheduled yet</p>
                    </div>
                <%
                    } else {
                %>
                    <div class="table-responsive">
                        <table class="data-table">
                            <thead>
                                <tr>
                                    <th>ID</th>
                                    <th>Patient</th>
                                    <th>Doctor</th>
                                    <th>Date</th>
                                    <th>Status</th>
                                </tr>
                            </thead>
                            <tbody>
                                <%
                                    for(Map<String,String> appt : appointmentList) {
                                        String statusClass = "badge-pending";
                                        if("confirmed".equalsIgnoreCase(appt.get("status"))) {
                                            statusClass = "badge-confirmed";
                                        } else if("cancelled".equalsIgnoreCase(appt.get("status"))) {
                                            statusClass = "badge-cancelled";
                                        }
                                %>
                                    <tr>
                                        <td>#<%= appt.get("id") %></td>
                                        <td><strong><%= appt.get("patient") %></strong></td>
                                        <td><%= appt.get("doctor") %></td>
                                        <td><%= appt.get("date") %></td>
                                        <td><span class="status-badge <%= statusClass %>"><%= appt.get("status") %></span></td>
                                    </tr>
                                <%
                                    }
                                %>
                            </tbody>
                        </table>
                    </div>
                <%
                    }
                %>
            </div>
        </section>

        <!-- Additional Sections (Placeholders) -->
        <!-- Reports Section -->
<section id="reports" class="content-section">
    <div class="section-header">
        <h2><i class="fas fa-chart-bar"></i> Reports & Analytics</h2>
        <div class="text-muted">Hospital performance metrics and insights</div>
    </div>

    <%
        // Additional variables for reports
        int monthlyAppointments = 0;
        int confirmedAppointments = 0;
        int pendingAppointments = 0;
        int cancelledAppointments = 0;
        Map<String, Integer> monthlyTrend = new LinkedHashMap<>();
        Map<String, Integer> doctorAppointmentCount = new LinkedHashMap<>();
        Map<String, Integer> specializationCount = new LinkedHashMap<>();
        Map<String, Integer> appointmentStatusDistribution = new LinkedHashMap<>();
        double totalRevenue = 0.0;
        String peakHour = "N/A";
        String mostBookedDoctor = "N/A";
        int mostBookedDoctorCount = 0;
        
        Connection reportCon = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        
        try {
            reportCon = DBConnection.getConnection();
            
            // 1. Get current month's appointment count
            ps = reportCon.prepareStatement(
                "SELECT COUNT(*) as count FROM appointments " +
                "WHERE hospital_id = ? AND MONTH(appointment_date) = MONTH(CURDATE()) " +
                "AND YEAR(appointment_date) = YEAR(CURDATE())"
            );
            ps.setInt(1, hospitalId);
            rs = ps.executeQuery();
            if(rs.next()) {
                monthlyAppointments = rs.getInt("count");
            }
            rs.close();
            ps.close();
            
            // 2. Get appointment status distribution
            ps = reportCon.prepareStatement(
                "SELECT status, COUNT(*) as count FROM appointments " +
                "WHERE hospital_id = ? GROUP BY status"
            );
            ps.setInt(1, hospitalId);
            rs = ps.executeQuery();
            while(rs.next()) {
                String status = rs.getString("status");
                int count = rs.getInt("count");
                appointmentStatusDistribution.put(status, count);
                
                if("confirmed".equalsIgnoreCase(status)) confirmedAppointments = count;
                else if("pending".equalsIgnoreCase(status)) pendingAppointments = count;
                else if("cancelled".equalsIgnoreCase(status)) cancelledAppointments = count;
            }
            rs.close();
            ps.close();
            
            // 3. Get monthly trend (last 6 months)
            ps = reportCon.prepareStatement(
                "SELECT DATE_FORMAT(appointment_date, '%Y-%m') as month, " +
                "COUNT(*) as count FROM appointments " +
                "WHERE hospital_id = ? AND appointment_date >= DATE_SUB(CURDATE(), INTERVAL 6 MONTH) " +
                "GROUP BY DATE_FORMAT(appointment_date, '%Y-%m') " +
                "ORDER BY month"
            );
            ps.setInt(1, hospitalId);
            rs = ps.executeQuery();
            while(rs.next()) {
                monthlyTrend.put(rs.getString("month"), rs.getInt("count"));
            }
            rs.close();
            ps.close();
            
            // 4. Get doctor-wise appointment count (top 5)
            ps = reportCon.prepareStatement(
                "SELECT d.name, COUNT(a.id) as appointment_count " +
                "FROM appointments a " +
                "JOIN doctors d ON a.doctor_id = d.id " +
                "WHERE a.hospital_id = ? " +
                "GROUP BY d.name " +
                "ORDER BY appointment_count DESC LIMIT 5"
            );
            ps.setInt(1, hospitalId);
            rs = ps.executeQuery();
            while(rs.next()) {
                doctorAppointmentCount.put(rs.getString("name"), rs.getInt("appointment_count"));
                
                // Find most booked doctor
                if(rs.getInt("appointment_count") > mostBookedDoctorCount) {
                    mostBookedDoctor = rs.getString("name");
                    mostBookedDoctorCount = rs.getInt("appointment_count");
                }
            }
            rs.close();
            ps.close();
            
            // 5. Get specialization distribution
            ps = reportCon.prepareStatement(
                "SELECT specialization, COUNT(*) as count FROM doctors " +
                "WHERE hospital_id = ? GROUP BY specialization"
            );
            ps.setInt(1, hospitalId);
            rs = ps.executeQuery();
            while(rs.next()) {
                specializationCount.put(rs.getString("specialization"), rs.getInt("count"));
            }
            rs.close();
            ps.close();
            
            // 6. Calculate estimated revenue (assuming consultation fee per appointment)
            ps = reportCon.prepareStatement(
                "SELECT SUM(d.consultation_fee) as total_revenue " +
                "FROM appointments a " +
                "JOIN doctors d ON a.doctor_id = d.id " +
                "WHERE a.hospital_id = ? AND a.status = 'confirmed' " +
                "AND MONTH(a.appointment_date) = MONTH(CURDATE())"
            );
            ps.setInt(1, hospitalId);
            rs = ps.executeQuery();
            if(rs.next()) {
                totalRevenue = rs.getDouble("total_revenue");
            }
            rs.close();
            ps.close();
            
            // 7. Find peak hour for appointments
            ps = reportCon.prepareStatement(
                "SELECT HOUR(appointment_time) as hour, COUNT(*) as count " +
                "FROM appointments " +
                "WHERE hospital_id = ? " +
                "GROUP BY HOUR(appointment_time) " +
                "ORDER BY count DESC LIMIT 1"
            );
            ps.setInt(1, hospitalId);
            rs = ps.executeQuery();
            if(rs.next()) {
                int hour = rs.getInt("hour");
                peakHour = hour + ":00 - " + (hour + 1) + ":00";
            }
            
        } catch(Exception e) {
            e.printStackTrace();
        } finally {
            if(rs != null) try { rs.close(); } catch(Exception e) {}
            if(ps != null) try { ps.close(); } catch(Exception e) {}
            if(reportCon != null) try { reportCon.close(); } catch(Exception e) {}
        }
        
        // Calculate percentages
        double confirmedPercent = monthlyAppointments > 0 ? (confirmedAppointments * 100.0 / monthlyAppointments) : 0;
        double pendingPercent = monthlyAppointments > 0 ? (pendingAppointments * 100.0 / monthlyAppointments) : 0;
        double cancelledPercent = monthlyAppointments > 0 ? (cancelledAppointments * 100.0 / monthlyAppointments) : 0;
    %>

    <!-- Quick Stats Row -->
    <div class="dashboard-stats">
        <div class="stat-card">
            <div class="stat-icon appointment">
                <i class="fas fa-calendar-check"></i>
            </div>
            <div class="stat-info">
                <h3><%= monthlyAppointments %></h3>
                <p>This Month's Appointments</p>
            </div>
        </div>
        <div class="stat-card">
            <div class="stat-icon doctor">
                <i class="fas fa-user-md"></i>
            </div>
            <div class="stat-info">
                <h3><%= doctorCount %></h3>
                <p>Active Doctors</p>
            </div>
        </div>
        <div class="stat-card">
            <div class="stat-icon receptionist">
                <i class="fas fa-money-bill-wave"></i>
            </div>
            <div class="stat-info">
                <h3>₹<%= String.format("%.2f", totalRevenue) %></h3>
                <p>Monthly Revenue</p>
            </div>
        </div>
        <div class="stat-card">
            <div class="stat-icon nurse">
                <i class="fas fa-chart-line"></i>
            </div>
            <div class="stat-info">
                <h3><%= String.format("%.1f", confirmedPercent) %>%</h3>
                <p>Confirmation Rate</p>
            </div>
        </div>
    </div>

    <!-- Charts and Detailed Reports -->
    <div class="row">
        <!-- Left Column -->
        <div class="col-lg-8">
            <!-- Appointment Trend Chart -->
            <div class="content-card">
                <h3 class="form-title"><i class="fas fa-chart-line"></i> Appointment Trends (Last 6 Months)</h3>
                <div style="height: 300px;">
                    <canvas id="appointmentTrendChart"></canvas>
                </div>
                <script>
                    // Prepare data for the trend chart
                    const trendLabels = [<%= monthlyTrend.keySet().stream().map(m -> "'" + m + "'").collect(java.util.stream.Collectors.joining(", ")) %>];
                    const trendData = [<%= monthlyTrend.values().stream().map(String::valueOf).collect(java.util.stream.Collectors.joining(", ")) %>];
                    
                    // Create chart after page loads
                    setTimeout(() => {
                        const ctx = document.getElementById('appointmentTrendChart').getContext('2d');
                        new Chart(ctx, {
                            type: 'line',
                            data: {
                                labels: trendLabels,
                                datasets: [{
                                    label: 'Appointments',
                                    data: trendData,
                                    borderColor: '#2e7d32',
                                    backgroundColor: 'rgba(46, 125, 50, 0.1)',
                                    borderWidth: 3,
                                    fill: true,
                                    tension: 0.4
                                }]
                            },
                            options: {
                                responsive: true,
                                maintainAspectRatio: false,
                                plugins: {
                                    legend: {
                                        display: false
                                    }
                                },
                                scales: {
                                    y: {
                                        beginAtZero: true,
                                        grid: {
                                            color: 'rgba(0,0,0,0.05)'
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
                    }, 100);
                </script>
                
            </div>

            <!-- Doctor Performance -->
            <div class="content-card">
                <h3 class="form-title"><i class="fas fa-user-md"></i> Top Performing Doctors</h3>
                <div style="height: 250px;">
                    <canvas id="doctorPerformanceChart"></canvas>
                </div>
                <script>
                    const doctorLabels = [<%= doctorAppointmentCount.keySet().stream().map(d -> "'" + d + "'").collect(java.util.stream.Collectors.joining(", ")) %>];
                    const doctorData = [<%= doctorAppointmentCount.values().stream().map(String::valueOf).collect(java.util.stream.Collectors.joining(", ")) %>];
                    
                    setTimeout(() => {
                        const ctx = document.getElementById('doctorPerformanceChart').getContext('2d');
                        new Chart(ctx, {
                            type: 'bar',
                            data: {
                                labels: doctorLabels,
                                datasets: [{
                                    label: 'Appointments',
                                    data: doctorData,
                                    backgroundColor: '#4caf50',
                                    borderColor: '#2e7d32',
                                    borderWidth: 1
                                }]
                            },
                            options: {
                                responsive: true,
                                maintainAspectRatio: false,
                                plugins: {
                                    legend: {
                                        display: false
                                    }
                                },
                                scales: {
                                    y: {
                                        beginAtZero: true,
                                        grid: {
                                            color: 'rgba(0,0,0,0.05)'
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
                    }, 100);
                </script>
            </div>
        </div>

        <!-- Right Column -->
        <div class="col-lg-4">
            <!-- Status Distribution -->
            <div class="content-card">
                <h3 class="form-title"><i class="fas fa-chart-pie"></i> Appointment Status</h3>
                <div style="height: 250px;">
                    <canvas id="statusDistributionChart"></canvas>
                </div>
                <script>
                    const statusData = {
                        labels: ['Confirmed', 'Pending', 'Cancelled'],
                        datasets: [{
                            data: [<%= confirmedAppointments %>, <%= pendingAppointments %>, <%= cancelledAppointments %>],
                            backgroundColor: ['#2e7d32', '#ffc107', '#f44336'],
                            borderWidth: 1
                        }]
                    };
                    
                    setTimeout(() => {
                        const ctx = document.getElementById('statusDistributionChart').getContext('2d');
                        new Chart(ctx, {
                            type: 'doughnut',
                            data: statusData,
                            options: {
                                responsive: true,
                                maintainAspectRatio: false,
                                plugins: {
                                    legend: {
                                        position: 'bottom'
                                    }
                                }
                            }
                        });
                    }, 100);
                </script>
            </div>

            <!-- Specialization Distribution -->
            <div class="content-card">
                <h3 class="form-title"><i class="fas fa-stethoscope"></i> Specialization Distribution</h3>
                <div class="mt-3">
                    <%
                        if(specializationCount.isEmpty()) {
                    %>
                        <div class="alert alert-info">
                            <i class="fas fa-info-circle"></i> No specialization data available
                        </div>
                    <%
                        } else {
                            for(Map.Entry<String, Integer> entry : specializationCount.entrySet()) {
                    %>
                        <div class="mb-2">
                            <div class="d-flex justify-content-between">
                                <span><%= entry.getKey() %></span>
                                <span class="badge bg-success"><%= entry.getValue() %></span>
                            </div>
                            <div class="progress" style="height: 8px;">
                                <div class="progress-bar bg-success" 
                                     style="width: <%= (entry.getValue() * 100.0 / doctorCount) %>%"></div>
                            </div>
                        </div>
                    <%
                            }
                        }
                    %>
                </div>
            </div>

            <!-- Key Insights -->
            <div class="content-card">
                <h3 class="form-title"><i class="fas fa-lightbulb"></i> Key Insights</h3>
                <div class="list-group list-group-flush">
                    <div class="list-group-item">
                        <i class="fas fa-clock text-primary me-2"></i>
                        <strong>Peak Hour:</strong> <%= peakHour %>
                    </div>
                    <div class="list-group-item">
                        <i class="fas fa-star text-warning me-2"></i>
                        <strong>Most Booked Doctor:</strong> <%= mostBookedDoctor %>
                    </div>
                    <div class="list-group-item">
                        <i class="fas fa-percentage text-success me-2"></i>
                        <strong>Confirmation Rate:</strong> <%= String.format("%.1f", confirmedPercent) %>%
                    </div>
                    <div class="list-group-item">
                        <i class="fas fa-users text-info me-2"></i>
                        <strong>Active Staff:</strong> <%= doctorCount + nurseCount + receptionistCount %>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <!-- Detailed Statistics Table -->
    <div class="content-card">
        <h3 class="form-title"><i class="fas fa-table"></i> Detailed Statistics</h3>
        <div class="table-responsive">
            <table class="data-table">
                <thead>
                    <tr>
                        <th>Metric</th>
                        <th>Count</th>
                        <th>Percentage</th>
                        <th>Trend</th>
                    </tr>
                </thead>
                <tbody>
                    <tr>
                        <td>Confirmed Appointments</td>
                        <td><strong><%= confirmedAppointments %></strong></td>
                        <td><span class="badge bg-success"><%= String.format("%.1f", confirmedPercent) %>%</span></td>
                        <td><i class="fas fa-arrow-up text-success"></i> Positive</td>
                    </tr>
                    <tr>
                        <td>Pending Appointments</td>
                        <td><strong><%= pendingAppointments %></strong></td>
                        <td><span class="badge bg-warning"><%= String.format("%.1f", pendingPercent) %>%</span></td>
                        <td><i class="fas fa-minus text-warning"></i> Needs Action</td>
                    </tr>
                    <tr>
                        <td>Cancelled Appointments</td>
                        <td><strong><%= cancelledAppointments %></strong></td>
                        <td><span class="badge bg-danger"><%= String.format("%.1f", cancelledPercent) %>%</span></td>
                        <td><i class="fas fa-arrow-down text-danger"></i> Negative</td>
                    </tr>
                    <tr>
                        <td>Total Doctors</td>
                        <td><strong><%= doctorCount %></strong></td>
                        <td><span class="badge bg-info">100%</span></td>
                        <td><i class="fas fa-user-plus text-info"></i> Stable</td>
                    </tr>
                    <tr>
                        <td>Monthly Revenue</td>
                        <td><strong>₹<%= String.format("%.2f", totalRevenue) %></strong></td>
                        <td><span class="badge bg-success">
                            <%= monthlyAppointments > 0 ? String.format("%.1f", (totalRevenue / (monthlyAppointments * 500)) * 100) : "0" %>% of target
                        </span></td>
                        <td><i class="fas fa-chart-line text-success"></i> Growing</td>
                    </tr>
                </tbody>
            </table>
        </div>
    </div>

    <!-- Date Range Filter -->
    <div class="content-card">
        <h3 class="form-title"><i class="fas fa-filter"></i> Custom Report Generator</h3>
        <form id="reportFilterForm" class="row g-3">
            <div class="col-md-3">
                <label class="form-label">Start Date</label>
                <input type="date" class="form-control" id="startDate">
            </div>
            <div class="col-md-3">
                <label class="form-label">End Date</label>
                <input type="date" class="form-control" id="endDate">
            </div>
            <div class="col-md-3">
                <label class="form-label">Report Type</label>
                <select class="form-select" id="reportType">
                    <option value="appointments">Appointments</option>
                    <option value="revenue">Revenue</option>
                    <option value="doctors">Doctor Performance</option>
                    <option value="all">Comprehensive</option>
                </select>
            </div>
            <div class="col-md-3 d-flex align-items-end">
                <button type="submit" class="btn-CareSuite w-100">
                    <i class="fas fa-download me-2"></i> Generate Report
                </button>
            </div>
        </form>
        
        <!-- Report Preview (hidden until generated) -->
        <div id="reportPreview" class="mt-4" style="display: none;">
            <div class="alert alert-success">
                <i class="fas fa-check-circle"></i> Report generated successfully!
                <button class="btn btn-sm btn-outline-success float-end">
                    <i class="fas fa-print"></i> Print Report
                </button>
            </div>
        </div>
    </div>
</section>

        <section id="settings" class="content-section">
            <div class="section-header">
                <h2><i class="fas fa-cog"></i> Hospital Settings</h2>
                <div class="text-muted">Manage your hospital preferences</div>
            </div>
            <div class="content-card">
                <div class="empty-state">
                    <i class="fas fa-sliders-h"></i>
                    <h4>Settings Panel</h4>
                    <p>Configure your hospital settings here</p>
                </div>
            </div>
        </section>
        
        <!-- Room Management Section -->
<section id="roomManagement" class="content-section">
    <div class="section-header">
        <h2><i class="fas fa-bed"></i> Room Management</h2>
        <div class="text-muted">Manage hospital rooms, beds, and occupancy</div>
    </div>

    <!-- Room Stats -->
    <div class="dashboard-stats">
        <%
            Connection roomCon = null;
            PreparedStatement roomPs = null;
            ResultSet roomRs = null;
            int totalRooms = 0;
            int totalBeds = 0;
            int availableRooms = 0;
            double totalRevenuePotential = 0.0;
            
            try {
                roomCon = DBConnection.getConnection();
                
                
                // Get room statistics
                roomPs = roomCon.prepareStatement(
                    "SELECT COUNT(*) as total_rooms, " +
                    "SUM(bed_count) as total_beds, " +
                    "SUM(CASE WHEN is_active = 1 THEN 1 ELSE 0 END) as available_rooms, " +
                    "SUM(charge_per_day * bed_count) as revenue_potential " +
                    "FROM rooms WHERE hospital_id = ?"
                );
                roomPs.setInt(1, hospitalId);
                roomRs = roomPs.executeQuery();
                
                if(roomRs.next()) {
                    totalRooms = roomRs.getInt("total_rooms");
                    totalBeds = roomRs.getInt("total_beds");
                    availableRooms = roomRs.getInt("available_rooms");
                    totalRevenuePotential = roomRs.getDouble("revenue_potential");
                }
                
            } catch(Exception e) {
                e.printStackTrace();
            } finally {
                if(roomRs != null) try { roomRs.close(); } catch(Exception e) {}
                if(roomPs != null) try { roomPs.close(); } catch(Exception e) {}
                if(roomCon != null) try { roomCon.close(); } catch(Exception e) {}
            }
            
            // Calculate occupancy percentage
            int occupiedRooms = totalRooms - availableRooms;
            double occupancyRate = totalRooms > 0 ? (occupiedRooms * 100.0 / totalRooms) : 0;
        %>
        
        <div class="stat-card">
            <div class="stat-icon" style="background: rgba(46, 125, 50, 0.1); color: var(--primary-green);">
                <i class="fas fa-door-closed"></i>
            </div>
            <div class="stat-info">
                <h3><%= totalRooms %></h3>
                <p>Total Rooms</p>
            </div>
        </div>
        
        <div class="stat-card">
            <div class="stat-icon" style="background: rgba(38, 166, 154, 0.1); color: var(--secondary-teal);">
                <i class="fas fa-bed"></i>
            </div>
            <div class="stat-info">
                <h3><%= totalBeds %></h3>
                <p>Total Beds</p>
            </div>
        </div>
        
        <div class="stat-card">
            <div class="stat-icon" style="background: rgba(41, 182, 246, 0.1); color: var(--accent-blue);">
                <i class="fas fa-user-check"></i>
            </div>
            <div class="stat-info">
                <h3><%= String.format("%.1f", occupancyRate) %>%</h3>
                <p>Occupancy Rate</p>
            </div>
        </div>
        
        <div class="stat-card">
            <div class="stat-icon" style="background: rgba(255, 152, 0, 0.1); color: var(--accent-orange);">
                <i class="fas fa-money-bill-wave"></i>
            </div>
            <div class="stat-info">
                <h3>₹<%= String.format("%.2f", totalRevenuePotential) %></h3>
                <p>Daily Revenue Potential</p>
            </div>
        </div>
    </div>

    <!-- Add New Room Form -->
    <div class="content-card">
        <h3 class="form-title"><i class="fas fa-plus-circle"></i> Add New Room</h3>
        <form action="AddRoomServlet" method="post">
            <input type="hidden" name="hospital_id" value="<%= hospitalId %>">
            
            <div class="row">
                <div class="col-md-6">
                    <div class="form-group">
                        <label class="form-label required">Room Number</label>
                        <input type="text"
       name="room_number"
       id="roomNumberInput"
       class="form-control"
       placeholder="e.g., 101, ICU-3"
       required>

<small id="roomNumberError"
       class="text-danger d-none">
    Room number already exists for this hospital
</small>
                        
                        <small class="form-text text-muted">Unique identifier for this room</small>
                    </div>
                </div>
                
                <div class="col-md-6">
                    <div class="form-group">
                        <label class="form-label required">Room Type</label>
                        <select name="room_type" class="form-select" required>
                            <option value="">Select Room Type</option>
                            <option value="GENERAL">General Ward</option>
                            <option value="SEMI_PRIVATE">Semi-Private</option>
                            <option value="PRIVATE">Private Room</option>
                            <option value="ICU">ICU (Intensive Care Unit)</option>
                            <option value="WARD">Ward</option>
                        </select>
                    </div>
                </div>
            </div>
            
            <div class="row">
                <div class="col-md-4">
                    <div class="form-group">
                        <label class="form-label">Floor</label>
                        <input type="text" name="floor" class="form-control" 
                               placeholder="e.g., 1, 2, Ground, Basement">
                    </div>
                </div>
                
                <div class="col-md-4">
                    <div class="form-group">
                        <label class="form-label">Bed Count</label>
                        <input type="number" name="bed_count" class="form-control" 
                               min="1" max="20" value="1">
                        <small class="form-text text-muted">Number of beds in this room</small>
                    </div>
                </div>
                
                <div class="col-md-4">
                    <div class="form-group">
                        <label class="form-label required">Charge Per Day (₹)</label>
                        <input type="number" name="charge_per_day" class="form-control" 
                               step="0.01" min="0" placeholder="500.00" required>
                    </div>
                </div>
            </div>
            
            <div class="row">
                <div class="col-md-6">
                    <div class="form-group">
                        <div class="form-check form-switch mt-3">
                            <input class="form-check-input" type="checkbox" 
                                   name="is_active" id="isActive" checked>
                            <label class="form-check-label" for="isActive">
                                Active Room (Available for occupancy)
                            </label>
                        </div>
                    </div>
                </div>
                
                <div class="col-md-6">
                    <div class="form-group">
                        <label class="form-label">Additional Notes</label>
                        <textarea name="notes" class="form-control" rows="2" 
                                  placeholder="Any special equipment or requirements..."></textarea>
                    </div>
                </div>
            </div>
            
            <div class="d-flex justify-content-between mt-4">
                <button type="reset" class="btn btn-secondary">
                    <i class="fas fa-redo me-2"></i> Clear Form
                </button>
                <button type="submit"
        id="addRoomBtn"
        class="btn-CareSuite">
    <i class="fas fa-save me-2"></i> Add Room
</button>
                
            </div>
        </form>
    </div>

    <!-- Rooms List -->
    <div class="content-card">
        <h3 class="form-title"><i class="fas fa-list"></i> All Rooms (<%= totalRooms %>)</h3>
        
        <%
            List<Map<String, String>> roomsList = new ArrayList<>();
            try {
                roomCon = DBConnection.getConnection();
                roomPs = roomCon.prepareStatement(
                    "SELECT room_id, room_number, room_type, floor, bed_count, " +
                    "charge_per_day, is_active, created_at " +
                    "FROM rooms WHERE hospital_id = ? ORDER BY room_type, room_number"
                );
                roomPs.setInt(1, hospitalId);
                roomRs = roomPs.executeQuery();
                
                while(roomRs.next()) {
                    Map<String, String> room = new HashMap<>();
                    room.put("room_id", String.valueOf(roomRs.getInt("room_id")));
                    room.put("room_number", roomRs.getString("room_number"));
                    room.put("room_type", roomRs.getString("room_type"));
                    room.put("floor", roomRs.getString("floor") != null ? roomRs.getString("floor") : "N/A");
                    room.put("bed_count", String.valueOf(roomRs.getInt("bed_count")));
                    room.put("charge_per_day", String.format("%.2f", roomRs.getDouble("charge_per_day")));
                    room.put("is_active", String.valueOf(roomRs.getInt("is_active")));
                    room.put("created_at", roomRs.getTimestamp("created_at").toString());
                    roomsList.add(room);
                }
                
            } catch(Exception e) {
                e.printStackTrace();
            } finally {
                if(roomRs != null) try { roomRs.close(); } catch(Exception e) {}
                if(roomPs != null) try { roomPs.close(); } catch(Exception e) {}
                if(roomCon != null) try { roomCon.close(); } catch(Exception e) {}
            }
        %>
        
        <% if(roomsList.isEmpty()) { %>
            <div class="empty-state">
                <i class="fas fa-bed"></i>
                <h4>No Rooms Found</h4>
                <p>Add your first room using the form above</p>
            </div>
        <% } else { %>
            <div class="table-responsive">
                <table class="data-table">
                    <thead>
                        <tr>
                            <th>Room ID</th>
                            <th>Room Number</th>
                            <th>Type</th>
                            <th>Floor</th>
                            <th>Beds</th>
                            <th>Charge/Day</th>
                            <th>Status</th>
                            <th>Actions</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% for(Map<String, String> room : roomsList) { 
                            String statusClass = "badge-confirmed";
                            String statusText = "Active";
                            if("0".equals(room.get("is_active"))) {
                                statusClass = "badge-cancelled";
                                statusText = "Inactive";
                            }
                            
                            String roomTypeClass = "";
                            String roomType = room.get("room_type");
                            switch(roomType) {
                                case "ICU": roomTypeClass = "bg-danger text-white"; break;
                                case "PRIVATE": roomTypeClass = "bg-primary text-white"; break;
                                case "SEMI_PRIVATE": roomTypeClass = "bg-info text-white"; break;
                                case "WARD": roomTypeClass = "bg-secondary text-white"; break;
                                default: roomTypeClass = "bg-success text-white";
                            }
                        %>
                            <tr>
                                <td>#<%= room.get("room_id") %></td>
                                <td><strong><%= room.get("room_number") %></strong></td>
                                <td>
                                    <span class="badge <%= roomTypeClass %>">
                                        <%= roomType %>
                                    </span>
                                </td>
                                <td><%= room.get("floor") %></td>
                                <td><%= room.get("bed_count") %></td>
                                <td>₹<%= room.get("charge_per_day") %></td>
                                <td>
                                    <span class="status-badge <%= statusClass %>">
                                        <%= statusText %>
                                    </span>
                                </td>
                                <td>
                                    <div class="btn-group btn-group-sm">
                                        <button class="btn btn-outline-primary" 
                                                onclick="editRoom(<%= room.get("room_id") %>)">
                                            <i class="fas fa-edit"></i>
                                        </button>
                                        <button class="btn btn-outline-danger" 
                                                onclick="deleteRoom(<%= room.get("room_id") %>)">
                                            <i class="fas fa-trash"></i>
                                        </button>
                                    </div>
                                </td>
                            </tr>
                        <% } %>
                    </tbody>
                </table>
            </div>
        <% } %>
    </div>

    <!-- Room Type Distribution -->
    <div class="content-card">
        <h3 class="form-title"><i class="fas fa-chart-pie"></i> Room Type Distribution</h3>
        <div class="row">
            <div class="col-md-8">
                <div style="height: 300px;">
                    <canvas id="roomTypeChart"></canvas>
                </div>
            </div>
            <div class="col-md-4">
                <%
                    Map<String, Integer> roomTypeStats = new HashMap<>();
                    try {
                        roomCon = DBConnection.getConnection();
                        roomPs = roomCon.prepareStatement(
                            "SELECT room_type, COUNT(*) as count " +
                            "FROM rooms WHERE hospital_id = ? " +
                            "GROUP BY room_type"
                        );
                        roomPs.setInt(1, hospitalId);
                        roomRs = roomPs.executeQuery();
                        
                        while(roomRs.next()) {
                            roomTypeStats.put(roomRs.getString("room_type"), roomRs.getInt("count"));
                        }
                    } catch(Exception e) {
                        e.printStackTrace();
                    } finally {
                        if(roomRs != null) try { roomRs.close(); } catch(Exception e) {}
                        if(roomPs != null) try { roomPs.close(); } catch(Exception e) {}
                        if(roomCon != null) try { roomCon.close(); } catch(Exception e) {}
                    }
                %>
                
                <div class="list-group">
                    <% for(Map.Entry<String, Integer> entry : roomTypeStats.entrySet()) { 
                        int percentage = totalRooms > 0 ? (entry.getValue() * 100 / totalRooms) : 0;
                    %>
                        <div class="list-group-item d-flex justify-content-between align-items-center">
                            <span><%= entry.getKey() %></span>
                            <span class="badge bg-primary rounded-pill">
                                <%= entry.getValue() %> (<%= percentage %>%)
                            </span>
                        </div>
                    <% } %>
                </div>
            </div>
        </div>
    </div>
    
    <!-- Bulk Actions -->
    </section>

<!-- Edit Room Modal -->
<div class="modal fade" id="editRoomModal" tabindex="-1">
    <div class="modal-dialog modal-lg">
        <div class="modal-content">
            <div class="modal-header">
                <h5 class="modal-title">Edit Room</h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
            </div>
            <div class="modal-body">
                <form id="editRoomForm" action="UpdateRoomServlet" method="post">
                    <input type="hidden" id="editRoomId" name="room_id">
                    
                    <div class="row">
                        <div class="col-md-6">
                            <div class="mb-3">
                                <label class="form-label">Room Number</label>
                                <input type="text" id="editRoomNumber" name="room_number" class="form-control" required>
                            </div>
                        </div>
                        <div class="col-md-6">
                            <div class="mb-3">
                                <label class="form-label">Room Type</label>
                                <select id="editRoomType" name="room_type" class="form-select" required>
                                    <option value="GENERAL">General</option>
                                    <option value="SEMI_PRIVATE">Semi-Private</option>
                                    <option value="PRIVATE">Private</option>
                                    <option value="ICU">ICU</option>
                                    <option value="WARD">Ward</option>
                                </select>
                            </div>
                        </div>
                    </div>
                    
                    <div class="row">
                        <div class="col-md-4">
                            <div class="mb-3">
                                <label class="form-label">Floor</label>
                                <input type="text" id="editFloor" name="floor" class="form-control">
                            </div>
                        </div>
                        <div class="col-md-4">
                            <div class="mb-3">
                                <label class="form-label">Bed Count</label>
                                <input type="number" id="editBedCount" name="bed_count" class="form-control" min="1">
                            </div>
                        </div>
                        <div class="col-md-4">
                            <div class="mb-3">
                                <label class="form-label">Charge Per Day (₹)</label>
                                <input type="number" id="editChargePerDay" name="charge_per_day" class="form-control" step="0.01" required>
                            </div>
                        </div>
                    </div>
                    
                    <div class="mb-3">
                        <div class="form-check">
                            <input class="form-check-input" type="checkbox" id="editIsActive" name="is_active" value="1">
                            <label class="form-check-label" for="editIsActive">
                                Room is Active (Available)
                            </label>
                        </div>
                    </div>
                    
                    <div class="mb-3">
                        <label class="form-label">Notes</label>
                        <textarea id="editNotes" name="notes" class="form-control" rows="3"></textarea>
                    </div>
                </form>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cancel</button>
                <button type="submit" form="editRoomForm" class="btn-CareSuite">Save Changes</button>
            </div>
        </div>
    </div>
</div>

<!-- Import Rooms Modal -->
<div class="modal fade" id="importModal" tabindex="-1">
    <div class="modal-dialog">
        <div class="modal-content">
            <div class="modal-header">
                <h5 class="modal-title">Import Rooms from CSV</h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
            </div>
            <div class="modal-body">
                <form action="ImportRoomsServlet" method="post" enctype="multipart/form-data">
                    <input type="hidden" name="hospital_id" value="<%= hospitalId %>">
                    
                    <div class="mb-3">
                        <label class="form-label">CSV File</label>
                        <input type="file" name="csvFile" class="form-control" accept=".csv" required>
                        <small class="form-text text-muted">
                            CSV format: room_number,room_type,floor,bed_count,charge_per_day,is_active
                        </small>
                    </div>
                    
                    <div class="alert alert-info">
                        <i class="fas fa-info-circle"></i>
                        <strong>Note:</strong> Download the template file first to ensure correct format.
                        <a href="room_import_template.csv" class="btn btn-sm btn-outline-info mt-2">
                            <i class="fas fa-download"></i> Download Template
                        </a>
                    </div>
                    
                    <button type="submit" class="btn-CareSuite w-100">
                        <i class="fas fa-upload me-2"></i> Upload and Import
                    </button>
                </form>
            </div>
        </div>
    </div>
</div>

<!-- Maintenance Modal -->
<div class="modal fade" id="maintenanceModal" tabindex="-1">
    <div class="modal-dialog">
        <div class="modal-content">
            <div class="modal-header">
                <h5 class="modal-title">Schedule Room Maintenance</h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
            </div>
            <div class="modal-body">
                <form action="ScheduleMaintenanceServlet" method="post">
                    <input type="hidden" name="hospital_id" value="<%= hospitalId %>">
                    
                    <div class="mb-3">
                        <label class="form-label">Room</label>
                        <select name="room_id" class="form-select" required>
                            <option value="">Select Room</option>
                            <% for(Map<String, String> room : roomsList) { 
                                if("1".equals(room.get("is_active"))) { %>
                                <option value="<%= room.get("room_id") %>">
                                    <%= room.get("room_number") %> (<%= room.get("room_type") %>)
                                </option>
                            <% } } %>
                        </select>
                    </div>
                    
                    <div class="row">
                        <div class="col-md-6">
                            <div class="mb-3">
                                <label class="form-label">Start Date</label>
                                <input type="date" name="start_date" class="form-control" required>
                            </div>
                        </div>
                        <div class="col-md-6">
                            <div class="mb-3">
                                <label class="form-label">End Date</label>
                                <input type="date" name="end_date" class="form-control" required>
                            </div>
                        </div>
                    </div>
                    
                    <div class="mb-3">
                        <label class="form-label">Maintenance Type</label>
                        <select name="maintenance_type" class="form-select">
                            <option value="CLEANING">Cleaning</option>
                            <option value="REPAIR">Repair</option>
                            <option value="EQUIPMENT">Equipment Maintenance</option>
                            <option value="OTHER">Other</option>
                        </select>
                    </div>
                    
                    <div class="mb-3">
                        <label class="form-label">Description</label>
                        <textarea name="description" class="form-control" rows="3"></textarea>
                    </div>
                    
                    <button type="submit" class="btn-CareSuite w-100">
                        <i class="fas fa-calendar-plus me-2"></i> Schedule Maintenance
                    </button>
                </form>
            </div>
        </div>
    </div>
</div>
<!-- Hospital Profile Section -->
<section id="hospitalProfile" class="content-section">
    <div class="section-header">
        <h2><i class="fas fa-hospital"></i> Hospital Profile</h2>
        <div class="text-muted">View and update hospital information</div>
    </div>

    <%
        // Fetch hospital profile data
        Connection profileCon = null;
        PreparedStatement profilePs = null;
        ResultSet profileRs = null;
        
        // Variables for hospital profile
        String hospitalNameProfile = "";
        String odsCode = "";
        String location = "";
        String specialization = "";
        String orgType = "";
        String phone = "";
        String email = "";
        String description = "";
        String verificationStatus = "";
        String verifiedAt = "";
        
        try {
            profileCon = DBConnection.getConnection();
            profilePs = profileCon.prepareStatement(
                "SELECT * FROM hospitals WHERE id = ?"
            );
            profilePs.setInt(1, hospitalId);
            profileRs = profilePs.executeQuery();
            
            if(profileRs.next()) {
                hospitalNameProfile = profileRs.getString("name");
                odsCode = profileRs.getString("ods_code") != null ? profileRs.getString("ods_code") : "";
                location = profileRs.getString("location") != null ? profileRs.getString("location") : "";
                specialization = profileRs.getString("specialization") != null ? profileRs.getString("specialization") : "";
                orgType = profileRs.getString("organisation_type") != null ? profileRs.getString("organisation_type") : "";
                phone = profileRs.getString("phone") != null ? profileRs.getString("phone") : "";
                email = profileRs.getString("official_email") != null ? profileRs.getString("official_email") : "";
                description = profileRs.getString("description") != null ? profileRs.getString("description") : "";
                verificationStatus = profileRs.getString("verification_status") != null ? profileRs.getString("verification_status") : "";
                verifiedAt = profileRs.getString("verified_at") != null ? profileRs.getTimestamp("verified_at").toString() : "";
            }
        } catch(Exception e) {
            e.printStackTrace();
        } finally {
            if(profileRs != null) try { profileRs.close(); } catch(Exception e) {}
            if(profilePs != null) try { profilePs.close(); } catch(Exception e) {}
            if(profileCon != null) try { profileCon.close(); } catch(Exception e) {}
        }
        
        // Define verification status badges
        String verificationClass = "badge-pending";
        String verificationText = verificationStatus;
        
        if("VERIFIED".equals(verificationStatus)) {
            verificationClass = "badge-confirmed";
        } else if("REJECTED".equals(verificationStatus)) {
            verificationClass = "badge-cancelled";
        }
    %>

    <!-- Profile Overview Card -->
    <div class="content-card">
        <h3 class="form-title"><i class="fas fa-info-circle"></i> Hospital Information</h3>
        <div class="row">
            <!-- Left Column - Basic Info -->
            <div class="col-lg-6">
                <div class="mb-4">
                    <h5 class="fw-semibold mb-3" style="color: var(--primary-green);">
                        <i class="fas fa-building me-2"></i>Basic Details
                    </h5>
                    <table class="table table-borderless">
                        <tbody>
                            <tr>
                                <th width="35%">Hospital Name:</th>
                                <td><strong><%= hospitalNameProfile %></strong></td>
                            </tr>
                            <tr>
                                <th>ODS Code:</th>
                                <td>
                                    <% if(odsCode.isEmpty()) { %>
                                        <span class="text-muted">Not provided</span>
                                    <% } else { %>
                                        <code><%= odsCode %></code>
                                    <% } %>
                                </td>
                            </tr>
                            <tr>
                                <th>Location:</th>
                                <td>
                                    <% if(location.isEmpty()) { %>
                                        <span class="text-muted">Not provided</span>
                                    <% } else { %>
                                        <%= location %>
                                    <% } %>
                                </td>
                            </tr>
                            <tr>
                                <th>Specialization:</th>
                                <td>
                                    <% if(specialization.isEmpty()) { %>
                                        <span class="text-muted">Not specified</span>
                                    <% } else { %>
                                        <span class="badge bg-secondary"><%= specialization %></span>
                                    <% } %>
                                </td>
                            </tr>
                        </tbody>
                    </table>
                </div>
            </div>
            
            <!-- Right Column - Contact & Status -->
            <div class="col-lg-6">
                <div class="mb-4">
                    <h5 class="fw-semibold mb-3" style="color: var(--primary-green);">
                        <i class="fas fa-address-card me-2"></i>Contact & Status
                    </h5>
                    <table class="table table-borderless">
                        <tbody>
                            <tr>
                                <th width="35%">Organization Type:</th>
                                <td>
                                    <% if(orgType.isEmpty()) { %>
                                        <span class="text-muted">Not specified</span>
                                    <% } else { %>
                                        <%= orgType %>
                                    <% } %>
                                </td>
                            </tr>
                            <tr>
                                <th>Phone:</th>
                                <td>
                                    <% if(phone.isEmpty()) { %>
                                        <span class="text-muted">Not provided</span>
                                    <% } else { %>
                                        <i class="fas fa-phone text-primary me-1"></i>
                                        <a href="tel:<%= phone %>"><%= phone %></a>
                                    <% } %>
                                </td>
                            </tr>
                            <tr>
                                <th>Email:</th>
                                <td>
                                    <% if(email.isEmpty()) { %>
                                        <span class="text-muted">Not provided</span>
                                    <% } else { %>
                                        <i class="fas fa-envelope text-primary me-1"></i>
                                        <a href="mailto:<%= email %>"><%= email %></a>
                                    <% } %>
                                </td>
                            </tr>
                            <tr>
                                <th>Verification Status:</th>
                                <td>
                                    <span class="status-badge <%= verificationClass %>">
                                        <%= verificationText %>
                                    </span>
                                    <% if(!"".equals(verifiedAt) && !verifiedAt.isEmpty()) { %>
                                        <br>
                                        <small class="text-muted">Verified on: <%= verifiedAt %></small>
                                    <% } %>
                                </td>
                            </tr>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>
        
        <!-- Description -->
        <div class="mt-4">
            <h5 class="fw-semibold mb-3" style="color: var(--primary-green);">
                <i class="fas fa-align-left me-2"></i>Description
            </h5>
            <div class="p-3 bg-light rounded border">
                <% if(description.isEmpty()) { %>
                    <div class="text-center text-muted py-3">
                        <i class="fas fa-file-alt fa-2x mb-2"></i>
                        <p class="mb-0">No description provided</p>
                    </div>
                <% } else { %>
                    <%= description.replace("\n", "<br>") %>
                <% } %>
            </div>
        </div>
    </div>

    <!-- Edit Profile Form -->
    <div class="content-card">
        <h3 class="form-title"><i class="fas fa-edit"></i> Update Hospital Profile</h3>
        
        <form action="UpdateHospitalProfileServlet" method="post" id="hospitalProfileForm">
            <input type="hidden" name="hospital_id" value="<%= hospitalId %>">
            
            <div class="row">
                <div class="col-md-6">
                    <div class="form-group mb-3">
                        <label class="form-label required">Hospital Name</label>
                        <input type="text" name="name" class="form-control" 
                               value="<%= hospitalNameProfile %>" required>
                    </div>
                </div>
                <div class="col-md-6">
                    <div class="form-group mb-3">
                        <label class="form-label">ODS Code</label>
                        <input type="text" name="ods_code" class="form-control" 
                               value="<%= odsCode %>" 
                               placeholder="e.g., XYZ123">
                    </div>
                </div>
            </div>
            
            <div class="row">
                <div class="col-md-6">
                    <div class="form-group mb-3">
                        <label class="form-label">Location</label>
                        <input type="text" name="location" class="form-control" 
                               value="<%= location %>" 
                               placeholder="e.g., 123 Main St, City, State">
                    </div>
                </div>
                <div class="col-md-6">
                    <div class="form-group mb-3">
                        <label class="form-label">Specialization</label>
                        <select name="specialization" class="form-select">
                            <option value="">Select Specialization</option>
                            <option value="Multi-Specialty" <%= "Multi-Specialty".equals(specialization) ? "selected" : "" %>>Multi-Specialty</option>
                            <option value="Cardiology" <%= "Cardiology".equals(specialization) ? "selected" : "" %>>Cardiology</option>
                            <option value="Orthopedics" <%= "Orthopedics".equals(specialization) ? "selected" : "" %>>Orthopedics</option>
                            <option value="Neurology" <%= "Neurology".equals(specialization) ? "selected" : "" %>>Neurology</option>
                            <option value="Oncology" <%= "Oncology".equals(specialization) ? "selected" : "" %>>Oncology</option>
                            <option value="Pediatrics" <%= "Pediatrics".equals(specialization) ? "selected" : "" %>>Pediatrics</option>
                            <option value="General" <%= "General".equals(specialization) ? "selected" : "" %>>General Hospital</option>
                        </select>
                    </div>
                </div>
            </div>
            
            <div class="row">
                <div class="col-md-6">
                    <div class="form-group mb-3">
                        <label class="form-label">Organization Type</label>
                        <select name="organisation_type" class="form-select">
                            <option value="">Select Type</option>
                            <option value="Private" <%= "Private".equals(orgType) ? "selected" : "" %>>Private</option>
                            <option value="Government" <%= "Government".equals(orgType) ? "selected" : "" %>>Government</option>
                            <option value="Trust" <%= "Trust".equals(orgType) ? "selected" : "" %>>Trust</option>
                            <option value="Charitable" <%= "Charitable".equals(orgType) ? "selected" : "" %>>Charitable</option>
                            <option value="Corporate" <%= "Corporate".equals(orgType) ? "selected" : "" %>>Corporate</option>
                        </select>
                    </div>
                </div>
                <div class="col-md-6">
                    <div class="form-group mb-3">
                        <label class="form-label">Phone Number</label>
                        <input type="tel" name="phone" class="form-control" 
                               value="<%= phone %>" 
                               placeholder="+91 9876543210">
                    </div>
                </div>
            </div>
            
            <div class="row">
                <div class="col-md-6">
                    <div class="form-group mb-3">
                        <label class="form-label">Official Email</label>
                        <input type="email" name="official_email" class="form-control" 
                               value="<%= email %>" 
                               placeholder="admin@hospital.com">
                    </div>
                </div>
                <div class="col-md-6">
                    <div class="form-group mb-3">
                        <label class="form-label">Verification Status</label>
                        <div class="p-2 bg-light rounded border">
                            <span class="status-badge <%= verificationClass %> me-2">
                                <%= verificationText %>
                            </span>
                            <small class="text-muted">
                                <% if("VERIFIED".equals(verificationStatus)) { %>
                                    Your hospital has been verified
                                <% } else if("REJECTED".equals(verificationStatus)) { %>
                                    Verification rejected. Contact support.
                                <% } else { %>
                                    Verification pending
                                <% } %>
                            </small>
                        </div>
                    </div>
                </div>
            </div>
            
            <div class="form-group mb-3">
                <label class="form-label">Description</label>
                <textarea name="description" class="form-control" rows="4" 
                          placeholder="Describe your hospital services, facilities, mission, etc..."><%= description %></textarea>
                <small class="form-text text-muted">This description will be visible to patients and visitors.</small>
            </div>
            
            <!-- Form Actions -->
            <div class="d-flex justify-content-between mt-4">
                <div>
                    <button type="button" class="btn btn-secondary" onclick="reloadProfile()">
                        <i class="fas fa-redo me-2"></i> Reload
                    </button>
                </div>
                <div>
                    <button type="reset" class="btn btn-outline-secondary me-2">
                        <i class="fas fa-eraser me-2"></i> Reset
                    </button>
                    <button type="submit" class="btn-CareSuite">
                        <i class="fas fa-save me-2"></i> Save Changes
                    </button>
                </div>
            </div>
        </form>
    </div>

    <!-- Hospital Statistics -->
    <div class="content-card">
        <h3 class="form-title"><i class="fas fa-chart-bar"></i> Hospital Statistics</h3>
        
        <%
            // Fetch statistics
            Connection statsCon = null;
            PreparedStatement statsPs = null;
            ResultSet statsRs = null;
            
            int totalStaff = doctorCount + nurseCount + receptionistCount;
            int totalPatients = 0;
            int totalDepartments = 0;
            String registrationDate = "";
            
            try {
                statsCon = DBConnection.getConnection();
                
                // Get total patients
                statsPs = statsCon.prepareStatement(
                    "SELECT COUNT(DISTINCT patient_id) as total_patients " +
                    "FROM appointments WHERE hospital_id = ?"
                );
                statsPs.setInt(1, hospitalId);
                statsRs = statsPs.executeQuery();
                if(statsRs.next()) {
                    totalPatients = statsRs.getInt("total_patients");
                }
                statsRs.close();
                statsPs.close();
                
                // Get hospital registration date (from admin user creation)
                statsPs = statsCon.prepareStatement(
                    "SELECT u.created_at " +
                    "FROM users u " +
                    "JOIN hospitals h ON u.id = h.admin_id " +
                    "WHERE h.id = ?"
                );
                statsPs.setInt(1, hospitalId);
                statsRs = statsPs.executeQuery();
                if(statsRs.next()) {
                    registrationDate = statsRs.getTimestamp("created_at").toString();
                }
                
            } catch(Exception e) {
                e.printStackTrace();
            } finally {
                if(statsRs != null) try { statsRs.close(); } catch(Exception e) {}
                if(statsPs != null) try { statsPs.close(); } catch(Exception e) {}
                if(statsCon != null) try { statsCon.close(); } catch(Exception e) {}
            }
            
            // Calculate departments count (from doctors' specializations)
            Set<String> departments = new HashSet<>();
            for(Map<String, String> doctor : doctorList) {
                String dept = doctor.get("specialization");
                if(dept != null && !dept.isEmpty()) {
                    departments.add(dept);
                }
            }
            totalDepartments = departments.size();
        %>
        
        <div class="row text-center">
            <div class="col-md-3 mb-3">
                <div class="p-3 bg-primary-light rounded">
                    <h3 class="fw-bold" style="color: var(--primary-green);"><%= doctorCount %></h3>
                    <p class="mb-0">Doctors</p>
                </div>
            </div>
            <div class="col-md-3 mb-3">
                <div class="p-3 bg-info-light rounded">
                    <h3 class="fw-bold" style="color: var(--accent-blue);"><%= totalStaff %></h3>
                    <p class="mb-0">Total Staff</p>
                </div>
            </div>
            <div class="col-md-3 mb-3">
                <div class="p-3 bg-success-light rounded">
                    <h3 class="fw-bold" style="color: var(--secondary-teal);"><%= totalPatients %></h3>
                    <p class="mb-0">Patients Served</p>
                </div>
            </div>
            <div class="col-md-3 mb-3">
                <div class="p-3 bg-warning-light rounded">
                    <h3 class="fw-bold" style="color: var(--accent-orange);"><%= totalDepartments %></h3>
                    <p class="mb-0">Departments</p>
                </div>
            </div>
        </div>
        
        <div class="mt-4">
            <h5 class="fw-semibold mb-3" style="color: var(--primary-green);">
                <i class="fas fa-history me-2"></i>Registration Information
            </h5>
            <div class="p-3 bg-light rounded">
                <div class="row">
                    <div class="col-md-6">
                        <p class="mb-1"><strong>Registered On:</strong></p>
                        <p><%= registrationDate %></p>
                    </div>
                    <div class="col-md-6">
                        <p class="mb-1"><strong>Hospital ID:</strong></p>
                        <p><code><%= hospitalId %></code></p>
                    </div>
                </div>
                <% if(!"".equals(verifiedAt) && !verifiedAt.isEmpty()) { %>
                    <div class="mt-2">
                        <p class="mb-1"><strong>Verified On:</strong></p>
                        <p><%= verifiedAt %></p>
                    </div>
                <% } %>
            </div>
        </div>
    </div>

    <!-- Profile Image Upload (Optional) -->
    <div class="content-card">
        <h3 class="form-title"><i class="fas fa-image"></i> Hospital Logo/Image</h3>
        <div class="alert alert-info">
            <i class="fas fa-info-circle me-2"></i>
            <strong>Note:</strong> Hospital image functionality will be available in the next update.
            Currently, profile images are stored in the database but cannot be edited through this interface.
        </div>
        
        <div class="text-center">
            <div class="mb-3">
                <i class="fas fa-hospital fa-5x text-muted"></i>
            </div>
            <p class="text-muted">Upload hospital logo, building image, or other relevant photos</p>
            <button type="button" class="btn btn-outline-primary" disabled>
                <i class="fas fa-upload me-2"></i> Upload Image (Coming Soon)
            </button>
        </div>
    </div>

    <!-- Verification Request (for pending/rejected) -->
    <% if(!"VERIFIED".equals(verificationStatus)) { %>
    <div class="content-card">
        <h3 class="form-title"><i class="fas fa-shield-alt"></i> Verification Request</h3>
        
        <% if("PENDING".equals(verificationStatus)) { %>
            <div class="alert alert-warning">
                <i class="fas fa-clock me-2"></i>
                <strong>Verification Pending</strong>
                <p class="mb-0">Your hospital verification request is under review. Please ensure all information is accurate.</p>
            </div>
        <% } else if("REJECTED".equals(verificationStatus)) { %>
            <div class="alert alert-danger">
                <i class="fas fa-times-circle me-2"></i>
                <strong>Verification Rejected</strong>
                <p class="mb-0">Your verification request was rejected. Please update your information and submit again.</p>
            </div>
        <% } %>
        
        <div class="p-3 bg-light rounded">
            <h5 class="fw-semibold mb-3">Verification Requirements</h5>
            <ul class="mb-4">
                <li>Complete hospital profile information</li>
                <li>Valid contact information (phone and email)</li>
                <li>Accurate location details</li>
                <li>At least 2 doctors registered</li>
                <li>Valid license/certification documents (if applicable)</li>
            </ul>
            
            <% if("REJECTED".equals(verificationStatus)) { %>
                <button type="button" class="btn-CareSuite" onclick="submitVerificationRequest()">
                    <i class="fas fa-paper-plane me-2"></i> Submit for Re-verification
                </button>
            <% } else if(!"PENDING".equals(verificationStatus)) { %>
                <button type="button" class="btn-CareSuite" onclick="submitVerificationRequest()">
                    <i class="fas fa-shield-alt me-2"></i> Request Verification
                </button>
            <% } %>
        </div>
    </div>
    <% } %>
</section>

<style>
    /* Add these styles for the hospital profile section */
    .bg-primary-light { background-color: rgba(46, 125, 50, 0.1); }
    .bg-info-light { background-color: rgba(41, 182, 246, 0.1); }
    .bg-success-light { background-color: rgba(38, 166, 154, 0.1); }
    .bg-warning-light { background-color: rgba(255, 152, 0, 0.1); }
    
    .table th {
        font-weight: 600;
        color: var(--dark-gray);
    }
    
    .table td {
        vertical-align: middle;
    }
</style>

<script>
    // Function to submit verification request
    function submitVerificationRequest() {
        if(confirm('Submit hospital for verification? Ensure all information is accurate.')) {
            fetch('RequestVerificationServlet?hospital_id=<%= hospitalId %>')
                .then(response => {
                    if(response.ok) {
                        alert('Verification request submitted successfully!');
                        location.reload();
                    } else {
                        alert('Failed to submit verification request');
                    }
                })
                .catch(error => {
                    console.error('Error:', error);
                    alert('Failed to submit verification request');
                });
        }
    }
    
    // Function to reload profile data
    function reloadProfile() {
        if(confirm('Reload profile data? Any unsaved changes will be lost.')) {
            location.reload();
        }
    }
    
    // Form submission handling
    document.getElementById('hospitalProfileForm').addEventListener('submit', function(e) {
    e.preventDefault();

    const submitBtn = this.querySelector('button[type="submit"]');
    const originalText = submitBtn.innerHTML;

    submitBtn.innerHTML = '<i class="fas fa-spinner fa-spin me-2"></i>Saving...';
    submitBtn.disabled = true;

    fetch('UpdateHospitalProfileServlet', {
        method: 'POST',
        body: new FormData(this),
        credentials: 'same-origin'   // ✅ IMPORTANT
    })
    .then(response => response.json())
    .then(data => {
        if (data.success) {
            alert('Profile updated successfully!');
            location.reload();
        } else {
            alert('Error: ' + data.message);
            submitBtn.innerHTML = originalText;
            submitBtn.disabled = false;
        }
    })
    .catch(error => {
        console.error('Error:', error);
        alert('Failed to update profile');
        submitBtn.innerHTML = originalText;
        submitBtn.disabled = false;
    });
});
</script>
    </main>

    <!-- JavaScript Libraries -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
    
    <script>
        document.addEventListener('DOMContentLoaded', function() {
            // Navigation
            const navLinks = document.querySelectorAll('.nav-link');
            const contentSections = document.querySelectorAll('.content-section');
            const actionCards = document.querySelectorAll('.action-card');
            
            // Mobile menu toggle
            const menuToggle = document.getElementById('menuToggle');
            const sidebar = document.getElementById('sidebar');
            const mainContent = document.getElementById('mainContent');
            
            if(menuToggle) {
                menuToggle.addEventListener('click', function() {
                    sidebar.classList.toggle('active');
                });
            }
            
         // Leave Management Functions
            
            
            // Navigation click handler
            function navigateToSection(sectionId) {
                // Update active nav link
                navLinks.forEach(link => {
                    link.classList.remove('active');
                    if(link.getAttribute('data-section') === sectionId) {
                        link.classList.add('active');
                    }
                });
                
                // Show selected section
                contentSections.forEach(section => {
                    section.classList.remove('active');
                    if(section.id === sectionId) {
                        section.classList.add('active');
                    }
                });
                
                // Close mobile menu if open
                if(window.innerWidth <= 768) {
                    sidebar.classList.remove('active');
                }
                
                // Scroll to top of content
                mainContent.scrollTo({ top: 0, behavior: 'smooth' });
            }
            
            // Attach click events to navigation links
            navLinks.forEach(link => {
                if(link.getAttribute('data-section')) {
                    link.addEventListener('click', function(e) {
                        e.preventDefault();
                        const sectionId = this.getAttribute('data-section');
                        navigateToSection(sectionId);
                    });
                }
            });
            
            // Attach click events to action cards
            actionCards.forEach(card => {
                card.addEventListener('click', function() {
                    const sectionId = this.getAttribute('data-section');
                    navigateToSection(sectionId);
                });
            });
            
            // User profile dropdown
            const userProfile = document.getElementById('userProfile');
            if(userProfile) {
                userProfile.addEventListener('click', function() {
                    // In a real app, this would open a dropdown menu
                    alert('User profile menu would open here');
                });
            }
            
            // Notification bell
            const notificationBell = document.querySelector('.notification-bell');
            if(notificationBell) {
                notificationBell.addEventListener('click', function() {
                    alert('Notifications menu would open here');
                });
            }
            
            // Form submission handling (example)
            const forms = document.querySelectorAll('form');
            
            
            // Initialize with dashboard active
            navigateToSection('dashboard');
        });
    </script>
    <!-- === Common Real-Time Group Chat Widget === -->
	<div id="groupChatWidget">
    <div id="chatHeader">Hospital Team Chat
    <button class="minimize-btn">−</button></div>
    <div id="chatBody">
    <div id="typingIndicator" style="
    font-style: italic;
    font-size: 13px;
    color: #666;
    margin: 5px 10px;
    display: none;">
</div>
    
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
    
    <div id="chatInputBox">
        <input type="text" id="chatMessage" placeholder="Type message...">
        <button id="chatSendBtn">Send</button>
    </div>
</div>



<script>
/* ===== Chat Context ===== */
const hospitalId = <%= hospitalId %>;
const senderUserId = <%= (Integer) session.getAttribute("user_id") %>;
const senderRole = "HOSPITAL_ADMIN";
const senderName = "<%= session.getAttribute("hospitalName") %>";

let socket = null;

/* ===== Guard ===== */
if (!hospitalId || hospitalId <= 0) {
    console.warn("WebSocket not started: hospitalId missing");
} else {
    connectWebSocket();
}

/* ===== WebSocket ===== */
function connectWebSocket() {

    let wsUrl = "";

    // 🔹 Local environment
    if (location.hostname === "localhost" || location.hostname === "127.0.0.1") {
        wsUrl = "ws://localhost:8080/Healthcare/groupchat?hospitalId=" + hospitalId;
    }
    // 🔹 Azure / Live environment
    else {
        wsUrl = "wss://" + location.host + "/groupchat?hospitalId=" + hospitalId;
    }

    socket = new WebSocket(wsUrl);

    socket.onopen = () => {
        console.log("Chat connected | hospitalId:", hospitalId);
    };

    socket.onmessage = (event) => {
        const msg = JSON.parse(event.data);

        // Safety checks
        if (msg.hospitalId !== hospitalId) return;
        if (!msg.text || msg.text.trim() === "") return;

        const chatBody = document.getElementById("chatBody");
        const div = document.createElement("div");

        // ✅ YOUR REQUIRED LINE (UNCHANGED)
        div.innerHTML = "<b>" + msg.senderName + ":</b> " + msg.text;

        chatBody.appendChild(div);
        chatBody.scrollTop = chatBody.scrollHeight;
    };

    socket.onclose = () => {
        console.log("WebSocket closed. Reconnecting...");
        setTimeout(connectWebSocket, 2000);
    };

    socket.onerror = (e) => {
        console.error("WebSocket error", e);
    };
}


/* ===== Send ===== */
document.getElementById("chatSendBtn").onclick = () => {

    if (!socket || socket.readyState !== WebSocket.OPEN) return;

    const text = document.getElementById("chatMessage").value.trim();
    if (!text) return;

    socket.send(JSON.stringify({
        hospitalId,
        senderUserId,
        senderRole,
        senderName,
        text
    }));

    document.getElementById("chatMessage").value = "";
};
</script>


<script>
document.addEventListener('DOMContentLoaded', function() {
    const chatWidget = document.getElementById('groupChatWidget');
    const minimizeBtn = document.querySelector('.minimize-btn');
    const chatHeader = document.getElementById('chatHeader');
    
    // Toggle minimize on button click
    minimizeBtn.addEventListener('click', function(e) {
        e.stopPropagation();
        chatWidget.classList.toggle('minimized');
        minimizeBtn.textContent = chatWidget.classList.contains('minimized') ? '+' : '−';
    });
    
    // Toggle minimize on header click (optional)
    chatHeader.addEventListener('click', function(e) {
        if (e.target !== minimizeBtn && chatWidget.classList.contains('minimized')) {
            chatWidget.classList.remove('minimized');
            minimizeBtn.textContent = '−';
        }
    });
});
//Room Management Functions
function editRoom(roomId) {
    fetch('GetRoomServlet?id=' + roomId)
        .then(response => response.json())
        .then(data => {
            // Populate edit form modal
            const modal = new bootstrap.Modal(document.getElementById('editRoomModal'));
            document.getElementById('editRoomId').value = data.room_id;
            document.getElementById('editRoomNumber').value = data.room_number;
            document.getElementById('editRoomType').value = data.room_type;
            document.getElementById('editFloor').value = data.floor;
            document.getElementById('editBedCount').value = data.bed_count;
            document.getElementById('editChargePerDay').value = data.charge_per_day;
            document.getElementById('editIsActive').checked = data.is_active == 1;
            document.getElementById('editNotes').value = data.notes || '';
            modal.show();
        })
        .catch(error => {
            console.error('Error:', error);
            alert('Failed to load room details');
        });
}

function deleteRoom(roomId) {
    if(confirm('Are you sure you want to delete this room? This action cannot be undone.')) {
        fetch('DeleteRoomServlet?id=' + roomId, {
            method: 'DELETE'
        })
        .then(response => {
            if(response.ok) {
                alert('Room deleted successfully');
                location.reload();
            } else {
                alert('Failed to delete room');
            }
        })
        .catch(error => {
            console.error('Error:', error);
            alert('Failed to delete room');
        });
    }
}

function exportRoomsData() {
    window.location.href = 'ExportRoomsServlet?hospital_id=<%= hospitalId %>';
}

function approveLeave(leaveId, doctorName = 'this doctor') {
    if(confirm(`Approve leave request for Dr. ${doctorName}?`)) {
        updateLeaveStatus(leaveId, 'approved');
    }
}


function rejectLeave(leaveId, doctorName) {
    if(confirm(`Reject leave request for Dr. ${doctorName}?`)) {
        const reason = prompt('Please enter reason for rejection (optional):');
        updateLeaveStatus(leaveId, 'rejected', reason);
    }
}

function updateLeaveStatus(leaveId, status, rejectionReason = '') {
    fetch('UpdateLeaveStatusServlet', {
        method: 'POST',
        headers: {
            'Content-Type': 'application/x-www-form-urlencoded',
        },
        body: new URLSearchParams({
            'leave_id': leaveId,
            'status': status,
            'rejection_reason': rejectionReason
        })
    })
    .then(response => {
        if(response.ok) {
            alert(`Leave request ${status} successfully!`);
            location.reload();
        } else {
            alert(`Failed to ${status} leave request`);
        }
    })
    .catch(error => {
        console.error('Error:', error);
        alert(`Failed to ${status} leave request`);
    });
}

function showImportModal() {
    const modal = new bootstrap.Modal(document.getElementById('importModal'));
    modal.show();
}

function generateReport() {
    const startDate = prompt('Enter start date (YYYY-MM-DD):');
    const endDate = prompt('Enter end date (YYYY-MM-DD):');
    
    if(startDate && endDate) {
        window.location.href = 'RoomReportServlet?hospital_id=<%= hospitalId %>' + 
                              '&start_date=' + startDate + '&end_date=' + endDate;
    }
}

function showMaintenanceModal() {
    const modal = new bootstrap.Modal(document.getElementById('maintenanceModal'));
    modal.show();
}

// Initialize chart for room type distribution
document.addEventListener('DOMContentLoaded', function() {
    // This would be populated with actual data from your database
    const roomTypeData = {
        labels: ['GENERAL', 'SEMI_PRIVATE', 'PRIVATE', 'ICU', 'WARD'],
        datasets: [{
            data: [<%= roomTypeStats.getOrDefault("GENERAL", 0) %>, 
                   <%= roomTypeStats.getOrDefault("SEMI_PRIVATE", 0) %>,
                   <%= roomTypeStats.getOrDefault("PRIVATE", 0) %>,
                   <%= roomTypeStats.getOrDefault("ICU", 0) %>,
                   <%= roomTypeStats.getOrDefault("WARD", 0) %>],
            backgroundColor: [
                '#2e7d32',  // Green
                '#29b6f6',  // Blue
                '#ff9800',  // Orange
                '#f44336',  // Red
                '#9c27b0'   // Purple
            ]
        }]
    };
    
    const ctx = document.getElementById('roomTypeChart');
    if(ctx) {
        new Chart(ctx, {
            type: 'doughnut',
            data: roomTypeData,
            options: {
                responsive: true,
                maintainAspectRatio: false,
                plugins: {
                    legend: {
                        position: 'right'
                    }
                }
            }
        });
    }
});

const roomInput = document.getElementById("roomNumberInput");
const errorMsg = document.getElementById("roomNumberError");
const addBtn = document.getElementById("addRoomBtn");

roomInput.addEventListener("keyup", function () {

    const roomNumber = roomInput.value.trim();

    if (roomNumber.length === 0) {
        roomInput.classList.remove("is-invalid", "is-valid");
        errorMsg.classList.add("d-none");
        addBtn.disabled = false;
        return;
    }

    const params = new URLSearchParams({
        action: "checkRoomNumber",
        hospital_id: "<%= hospitalId %>",
        room_number: roomNumber
    });

    fetch("<%= request.getRequestURI() %>?" + params.toString())
        .then(res => res.json())
        .then(data => {

            if (data.exists) {
                roomInput.classList.add("is-invalid");
                roomInput.classList.remove("is-valid");
                errorMsg.classList.remove("d-none");
                addBtn.disabled = true;
            } else {
                roomInput.classList.remove("is-invalid");
                roomInput.classList.add("is-valid");
                errorMsg.classList.add("d-none");
                addBtn.disabled = false;
            }

        })
        .catch(err => {
            console.error(err);
            addBtn.disabled = true;
        });
});
</script>


	

    
</body>
</html>