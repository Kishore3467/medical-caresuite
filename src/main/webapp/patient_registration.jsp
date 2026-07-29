<%@ page import="java.sql.*, java.util.*" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
// Check if user is logged in as receptionist
if (session == null || session.getAttribute("user_id") == null || !"receptionist".equals(session.getAttribute("role"))) {
    response.sendRedirect("login.jsp");
    return;
}

int userId = (int) session.getAttribute("user_id");
String receptionistName = "";
int hospitalId = 0;
String hospitalName = "";
String message = null;
String error = null;

// Handle POST request for patient registration
if ("POST".equalsIgnoreCase(request.getMethod())) {
    String name = request.getParameter("name");
    String gender = request.getParameter("gender");
    String ageStr = request.getParameter("age");
    String contact = request.getParameter("contact");
    String bloodGroup = request.getParameter("blood_group");
    String email = request.getParameter("email");
    
    // Optional fields
    String emergencyContact = request.getParameter("emergency_contact");
    String address = request.getParameter("address");
    String medicalHistory = request.getParameter("medical_history");

    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        Connection con = DriverManager.getConnection(
            "jdbc:mysql://findmyflat-db-poc.mysql.database.azure.com:3306/mediconnect?useSSL=true&requireSSL=true&verifyServerCertificate=false&allowPublicKeyRetrieval=true",
            "fmfadmin",
            "@Azure#2025Db!"
        );

        // First, insert into users table with minimal info (for system login if needed later)
        PreparedStatement psUser = con.prepareStatement(
            "INSERT INTO users(name, email, password, role, status) VALUES (?, ?, 'hospital@123', 'patient', 'active')",
            Statement.RETURN_GENERATED_KEYS
        );
        psUser.setString(1, name);
        psUser.setString(2, email != null && !email.trim().isEmpty() ? email : null);
        psUser.executeUpdate();

        ResultSet rs = psUser.getGeneratedKeys();
        int generatedUserId = 0;
        if (rs.next()) {
            generatedUserId = rs.getInt(1);
        }
        rs.close();
        psUser.close();

        // Insert into patients table with all details
        PreparedStatement psPatient = con.prepareStatement(
            "INSERT INTO patients(user_id, name, email, contact, blood_group, gender, age) " +
            "VALUES (?, ?, ?, ?, ?, ?, ?)"
        );
        psPatient.setInt(1, generatedUserId);
        psPatient.setString(2, name);
        psPatient.setString(3, email != null && !email.trim().isEmpty() ? email : null);
        psPatient.setString(4, contact);
        psPatient.setString(5, bloodGroup != null && !bloodGroup.trim().isEmpty() ? bloodGroup : null);
        psPatient.setString(6, gender);
        psPatient.setInt(7, Integer.parseInt(ageStr));
        
        psPatient.executeUpdate();
        psPatient.close();

        message = "Patient registered successfully!";
        con.close();
    } catch (Exception e) {
        e.printStackTrace();
        error = "Error: " + e.getMessage();
    }
}

// Get receptionist and hospital info
Connection infoCon = null;
PreparedStatement infoPs = null;
ResultSet infoRs = null;

try {
    Class.forName("com.mysql.cj.jdbc.Driver");
    infoCon = DriverManager.getConnection(
        "jdbc:mysql://findmyflat-db-poc.mysql.database.azure.com:3306/mediconnect?useSSL=true&requireSSL=true&verifyServerCertificate=false&allowPublicKeyRetrieval=true",
        "fmfadmin",
        "@Azure#2025Db!"
    );
    
    // Get receptionist info with hospital details
    infoPs = infoCon.prepareStatement(
        "SELECT r.id, r.name, r.hospital_id, h.name AS hospital_name " +
        "FROM receptionists r " +
        "JOIN hospitals h ON r.hospital_id = h.id " +
        "WHERE r.user_id=?"
    );
    infoPs.setInt(1, userId);
    infoRs = infoPs.executeQuery();
    if (infoRs.next()) {
        receptionistName = infoRs.getString("name");
        hospitalId = infoRs.getInt("hospital_id");
        hospitalName = infoRs.getString("hospital_name");
    }
    
} catch (Exception e) {
    e.printStackTrace();
} finally {
    try { if (infoRs != null) infoRs.close(); } catch (Exception e) {}
    try { if (infoPs != null) infoPs.close(); } catch (Exception e) {}
    try { if (infoCon != null) infoCon.close(); } catch (Exception e) {}
}
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Patient Registration | MediConnect</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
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

        /* Sidebar */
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

/* Mobile Responsive */
@media (max-width: 992px) {
    .sidebar { width: 80px; }
    .sidebar .nav-text, 
    .sidebar .brand-text,
    .receptionist-profile .small,
    .receptionist-profile h6 { display: none; }
    .main-content { margin-left: 80px; }
    .nav-link { justify-content: center; padding: 0.875rem; }
    .nav-link i { margin-right: 0; }
    .brand { justify-content: center; }
    .receptionist-avatar { width: 50px; height: 50px; font-size: 1.25rem; }
}

@media (max-width: 768px) {
    .sidebar { 
        transform: translateX(-100%);
        width: 280px;
    }
    .sidebar.show { transform: translateX(0); }
    .main-content { margin-left: 0; }
    
    .mobile-menu-btn {
        position: fixed;
        top: 1rem;
        left: 1rem;
        z-index: 1001;
        background: #10B981;
        color: white;
        border: none;
        border-radius: 6px;
        width: 48px;
        height: 48px;
        display: flex;
        align-items: center;
        justify-content: center;
        font-size: 1.25rem;
        box-shadow: 0 10px 15px rgba(0, 0, 0, 0.1);
    }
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

        /* Registration Card */
        .registration-card {
            background: linear-gradient(135deg, #FFFFFF 0%, #F9FAFB 100%);
            border-radius: var(--radius);
            box-shadow: var(--shadow-lg);
            border: 1px solid var(--border);
            overflow: hidden;
        }

        .card-header {
            background: linear-gradient(135deg, #FFFFFF 0%, #F0FDF4 100%);
            border-bottom: 2px solid var(--primary-light);
            padding: 1.5rem 2rem;
        }

        .card-body {
            padding: 2rem;
        }

        /* Form Elements */
        .form-label {
            font-weight: 600;
            color: var(--dark);
            margin-bottom: 0.5rem;
            font-size: 0.95rem;
        }

        .form-control, .form-select {
            border: 2px solid var(--border);
            border-radius: var(--radius-sm);
            padding: 0.75rem 1rem;
            font-size: 0.95rem;
            transition: var(--transition);
            background: white;
        }

        .form-control:focus, .form-select:focus {
            border-color: var(--primary);
            box-shadow: 0 0 0 3px rgba(16, 185, 129, 0.1);
            outline: none;
        }

        .required::after {
            content: " *";
            color: var(--danger);
        }

        /* Buttons */
        .btn {
            border-radius: var(--radius-sm);
            font-weight: 500;
            padding: 0.75rem 1.5rem;
            transition: var(--transition);
            border: none;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            gap: 0.5rem;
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

        .btn-secondary {
            background: linear-gradient(135deg, #6B7280, #4B5563);
            border: none;
            color: white;
        }

        .btn-secondary:hover {
            background: linear-gradient(135deg, #4B5563, #374151);
            transform: translateY(-2px);
            box-shadow: 0 8px 20px rgba(107, 114, 128, 0.3);
        }

        /* Alerts */
        .alert {
            border-radius: var(--radius);
            border: none;
            padding: 1rem 1.5rem;
            box-shadow: var(--shadow);
            margin-bottom: 1.5rem;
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

        /* Responsive */
        @media (max-width: 1200px) {
            .sidebar { width: 250px; }
            .main-content { margin-left: 250px; }
        }

        @media (max-width: 992px) {
            .sidebar { width: 80px; }
            .sidebar .nav-text, 
            .sidebar .brand-text { display: none; }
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
            .main-content { 
                margin-left: 0; 
                padding: 1rem;
            }
            .mobile-menu-btn { display: flex; }
            .dashboard-header {
                padding: 1.25rem;
            }
            .card-body {
                padding: 1.5rem;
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
                <a href="Manage_Appointments.jsp" class="nav-link">
                    <i class="fas fa-calendar-plus nav-icon"></i>
                    <span class="nav-text">Manage Appointments</span>
                </a>
            </li>
            <li class="nav-item">
                <a href="patient_registration.jsp" class="nav-link active">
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
                    <h1 class="h3 mb-1">Patient Registration</h1>
                    <p class="text-muted mb-0"><%= hospitalName %></p>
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

        <!-- Success/Error Messages -->
        <% if (message != null) { %>
            <div class="alert alert-success alert-dismissible fade show" role="alert">
                <i class="fas fa-check-circle me-2"></i>
                <%= message %>
                <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
            </div>
        <% } %>

        <% if (error != null) { %>
            <div class="alert alert-danger alert-dismissible fade show" role="alert">
                <i class="fas fa-exclamation-triangle me-2"></i>
                <%= error %>
                <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
            </div>
        <% } %>

        <!-- Registration Form -->
        <div class="registration-card">
            <div class="card-header">
                <h5 class="mb-0">
                    <i class="fas fa-user-plus me-2"></i>Register New Patient
                </h5>
                <p class="text-muted mb-0 mt-1">Enter patient details for hospital registration</p>
            </div>
            <div class="card-body">
                <form method="post" id="patientForm">
                    <div class="row g-4">
                        <!-- Personal Information -->
                        <div class="col-12">
                            <h6 class="text-primary mb-3">
                                <i class="fas fa-user me-2"></i>Personal Information
                            </h6>
                        </div>
                        
                        <div class="col-md-6">
                            <label class="form-label required">Full Name</label>
                            <input type="text" name="name" class="form-control" placeholder="Enter patient's full name" required>
                        </div>

                        <div class="col-md-6">
                            <label class="form-label required">Gender</label>
                            <select name="gender" class="form-select" required>
                                <option value="">Select Gender</option>
                                <option value="Male">Male</option>
                                <option value="Female">Female</option>
                                <option value="Other">Other</option>
                            </select>
                        </div>

                        <div class="col-md-6">
                            <label class="form-label required">Age</label>
                            <input type="number" name="age" class="form-control" min="0" max="120" placeholder="Enter age" required>
                        </div>

                        <div class="col-md-6">
                            <label class="form-label">Blood Group</label>
                            <select name="blood_group" class="form-select">
                                <option value="">Select Blood Group</option>
                                <option value="A+">A+</option>
                                <option value="A-">A-</option>
                                <option value="B+">B+</option>
                                <option value="B-">B-</option>
                                <option value="AB+">AB+</option>
                                <option value="AB-">AB-</option>
                                <option value="O+">O+</option>
                                <option value="O-">O-</option>
                            </select>
                        </div>

                        <!-- Contact Information -->
                        <div class="col-12 mt-4">
                            <h6 class="text-primary mb-3">
                                <i class="fas fa-address-book me-2"></i>Contact Information
                            </h6>
                        </div>

                        <div class="col-md-6">
                            <label class="form-label required">Phone Number</label>
                            <input type="tel" name="contact" class="form-control" 
                                   pattern="[0-9]{10}" maxlength="10" 
                                   placeholder="10-digit phone number" required>
                            <small class="text-muted">Format: 9876543210</small>
                        </div>

                        

                        <div class="col-md-6">
                            <label class="form-label">Email Address</label>
                            <input type="email" name="email" class="form-control" 
                                   placeholder="patient@example.com">
                            <small class="text-muted">Optional - for appointment reminders</small>
                        </div>

                        <div class="col-md-6">
                            <label class="form-label">Address</label>
                            <textarea name="address" class="form-control" rows="2" 
                                      placeholder="Full address"></textarea>
                        </div>

                        <!-- Medical Information -->
                        

                        

                        <!-- Form Actions -->
                        <div class="col-12 mt-5">
                            <div class="d-flex justify-content-end gap-3">
                                <button type="reset" class="btn btn-secondary">
                                    <i class="fas fa-redo me-2"></i>Clear Form
                                </button>
                                <button type="submit" class="btn btn-primary">
                                    <i class="fas fa-save me-2"></i>Register Patient
                                </button>
                            </div>
                        </div>
                    </div>
                </form>

                <!-- Quick Information -->
                <div class="row mt-5">
                    <div class="col-12">
                        <div class="alert alert-info">
                            <h6 class="mb-2">
                                <i class="fas fa-info-circle me-2"></i>Important Information
                            </h6>
                            <ul class="mb-0 ps-3">
                                <li>Fields marked with <span class="text-danger">*</span> are required</li>
                                <li>Email is optional but recommended for appointment reminders</li>
                                <li>Emergency contact helps in case of emergencies</li>
                                <li>Default password for patient login: <code>hospital@123</code></li>
                                <li>Patient will receive a registration ID after successful registration</li>
                            </ul>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        // Toggle sidebar on mobile
        function toggleSidebar() {
            document.getElementById('sidebar').classList.toggle('show');
        }

        // Form validation
        document.getElementById('patientForm').addEventListener('submit', function(e) {
            const phone = document.querySelector('input[name="contact"]');
            const emergencyContact = document.querySelector('input[name="emergency_contact"]');
            const age = document.querySelector('input[name="age"]');
            
            // Validate phone number format
            if (phone.value && !/^\d{10}$/.test(phone.value)) {
                e.preventDefault();
                alert('Please enter a valid 10-digit phone number.');
                phone.focus();
                return false;
            }
            
            // Validate emergency contact format
            
            
            // Validate age
            if (age.value < 0 || age.value > 120) {
                e.preventDefault();
                alert('Please enter a valid age between 0 and 120.');
                age.focus();
                return false;
            }
            
            // Confirm registration
            if (!confirm('Are you sure you want to register this patient?')) {
                e.preventDefault();
                return false;
            }
            
            return true;
        });

        // Clear form confirmation
        document.querySelector('button[type="reset"]').addEventListener('click', function(e) {
            if (!confirm('Are you sure you want to clear all form fields?')) {
                e.preventDefault();
            }
        });

        // Auto-format phone numbers
        const phoneInputs = document.querySelectorAll('input[type="tel"]');
        phoneInputs.forEach(input => {
            input.addEventListener('input', function(e) {
                let value = e.target.value.replace(/\D/g, '');
                if (value.length > 10) {
                    value = value.substring(0, 10);
                }
                e.target.value = value;
            });
        });
    </script>
</body>
</html>