<%@ page language="java" contentType="text/html; charset=UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ page import="javax.servlet.http.HttpSession" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="java.util.Date" %>
<%@ page import="java.util.Set, java.util.HashSet" %>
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
String patientEmail = "";
String patientGender = "";
int patientAge = 0;

try {
    Class.forName("com.mysql.cj.jdbc.Driver");
    Connection con = DriverManager.getConnection(
    	    "jdbc:mysql://findmyflat-db-poc.mysql.database.azure.com:3306/mediconnect" +
    	    "?useSSL=true&requireSSL=true&verifyServerCertificate=false&allowPublicKeyRetrieval=true",
    	    "fmfadmin",
    	    "@Azure#2025Db!"
    	);

    // Get patient details
    PreparedStatement psPatient = con.prepareStatement("SELECT id, name, email,gender, age FROM patients WHERE user_id=?");
    psPatient.setInt(1, userId);
    ResultSet rsPatient = psPatient.executeQuery();
    if(rsPatient.next()) {
        patientName = rsPatient.getString("name");
        patient_ID = rsPatient.getInt("id");
        patientEmail = rsPatient.getString("email");
        patientGender = rsPatient.getString("gender");
        patientAge = rsPatient.getInt("age");
    }
    rsPatient.close();
    
    con.close();
} catch(Exception e) {
    e.printStackTrace();
}
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>My Medical Reports - Healthcare System</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <style>
        
		:root {
    /* Primary Medical Greens */
    --primary-green: #2e7d32;
    --light-green: #4caf50;
    --soft-green: #66bb6a;
    --mint-green: #e8f5e9;
    --dark-green: #1b5e20;
    --medi-primary-light: #4caf50;
    --medi-primary-dark: #1b5e20;
    --medi-primary: #2e7d32;
    --medi-white: #ffffff;

    /* Secondary */
    --teal: #26a69a;

    /* Neutrals */
    --white: #ffffff;
    --light-gray: #f8f9fa;
    --medium-gray: #e9ecef;

    /* Text & Borders */
    --text-color: #212529;
    --border-color: #e9ecef;

    /* Elevation & Motion */
    --shadow: 0 2px 10px rgba(46, 125, 50, 0.08);
    --card-radius: 12px;
    --transition: all 0.3s ease;
}
        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            background: linear-gradient(135deg, #f5fbf5 0%, #e8f5e9 100%);
            color: var(--text-color);
            min-height: 100vh;
        }

        /* ============================================
   EDGE-TO-EDGE NAVBAR STYLES
   ============================================ */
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

/* Remove container padding to make it edge-to-edge */
.medi-navbar .container-fluid {
    padding-left: 0;
    padding-right: 0;
    max-width: 100%;
    width: 100%;
}

/* Logo styling */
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

/* Navbar Toggler (Mobile Menu Button) */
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

/* Navigation tabs container */
.medi-nav-tabs {
    gap: 0.25rem;
    margin: 0;
    padding: 0;
}

/* Navigation links */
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

/* User dropdown toggle */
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

/* User dropdown menu */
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

/* ============================================
   RESPONSIVE NAVBAR STYLES
   ============================================ */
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

        .dashboard-header {
            background: green;
            color: white;
            padding: 2rem 0;
            margin-bottom: 2rem;
            border-radius: 0 0 var(--card-radius) var(--card-radius);
            position: relative;
            overflow: hidden;
        }

        

        .welcome-card {
            background: var(--white);
            border-radius: var(--card-radius);
            box-shadow: var(--shadow);
            padding: 1.5rem;
            margin-bottom: 1.5rem;
            border-left: 4px solid var(--primary-green);
            transition: var(--transition);
        }

        .welcome-card:hover {
            transform: translateY(-2px);
            box-shadow: 0 8px 16px rgba(46, 125, 50, 0.15);
        }

        .prescription-card {
            background: var(--white);
            border-radius: var(--card-radius);
            box-shadow: var(--shadow);
            padding: 1.5rem;
            margin-bottom: 1.5rem;
            transition: var(--transition);
            border: 1px solid var(--mint-green);
            border-left: 4px solid var(--light-green);
        }

        .prescription-card:hover {
            transform: translateY(-3px);
            box-shadow: 0 8px 20px rgba(76, 175, 80, 0.2);
            border-color: var(--soft-green);
        }

        .card-title {
            color: var(--dark-green);
            font-weight: 600;
            margin-bottom: 1rem;
            display: flex;
            align-items: center;
            gap: 0.5rem;
        }

        .status-badge {
            padding: 0.35rem 0.75rem;
            border-radius: 20px;
            font-size: 0.875rem;
            font-weight: 500;
        }

        .status-completed {
            background-color: var(--light-green);
            color: white;
        }

        .status-pending {
            background-color: #ffb74d;
            color: #5d4037;
        }

        .medical-icon {
            color: var(--primary-green);
        }

        .logout-btn {
            background: rgba(255, 255, 255, 0.2);
            border: 1px solid rgba(255, 255, 255, 0.3);
            color: white;
            border-radius: 6px;
            padding: 0.5rem 1rem;
            transition: var(--transition);
        }

        .logout-btn:hover {
            background: rgba(255, 255, 255, 0.3);
            color: white;
            transform: translateY(-1px);
        }

        .filter-section {
            background: var(--white);
            border-radius: var(--card-radius);
            box-shadow: var(--shadow);
            padding: 1.5rem;
            margin-bottom: 1.5rem;
            border: 1px solid var(--mint-green);
        }

        .medicine-item {
            background: linear-gradient(135deg, #f1f8e9, #e8f5e9);
            border-radius: 10px;
            padding: 1rem;
            margin-bottom: 0.5rem;
            border-left: 4px solid var(--light-green);
            transition: var(--transition);
        }

        .medicine-item:hover {
            background: linear-gradient(135deg, #e8f5e9, #c8e6c9);
        }

        .download-btn {
            background: linear-gradient(135deg, var(--primary-green), var(--teal));
            color: white;
            border: none;
            padding: 0.5rem 1.5rem;
            border-radius: 8px;
            font-weight: 500;
            transition: var(--transition);
        }

        .download-btn:hover {
            transform: translateY(-2px);
            box-shadow: 0 6px 12px rgba(76, 175, 80, 0.3);
            background: linear-gradient(135deg, var(--dark-green), var(--primary-green));
            color: white;
        }

        .btn-primary {
            background: linear-gradient(135deg, var(--primary-green), var(--teal));
            border: none;
            padding: 0.75rem 1.5rem;
            border-radius: 8px;
            font-weight: 500;
            transition: var(--transition);
        }

        .btn-primary:hover {
            background: linear-gradient(135deg, var(--dark-green), var(--primary-green));
            transform: translateY(-2px);
            box-shadow: 0 6px 12px rgba(46, 125, 50, 0.3);
        }

        .btn-outline-primary {
            color: var(--primary-green);
            border-color: var(--primary-green);
        }

        .btn-outline-primary:hover {
            background: var(--primary-green);
            border-color: var(--primary-green);
            color: white;
        }

        .empty-state {
            text-align: center;
            padding: 4rem 2rem;
            background: var(--white);
            border-radius: var(--card-radius);
            box-shadow: var(--shadow);
            border: 2px dashed var(--mint-green);
        }

        .empty-state i {
            font-size: 4rem;
            color: var(--soft-green);
            margin-bottom: 1.5rem;
        }

        .prescription-header {
            background: linear-gradient(135deg, var(--mint-green), #e8f5e9);
            border-radius: 10px;
            padding: 1.2rem;
            margin-bottom: 1.5rem;
            border: 1px solid var(--soft-green);
        }

        .medicine-details {
            background: linear-gradient(135deg, #f9fdf9, #f5fbf5);
            border: 1px solid var(--mint-green);
            border-radius: 10px;
            padding: 1.2rem;
            margin-bottom: 1rem;
            transition: var(--transition);
        }

        .medicine-details:hover {
            background: linear-gradient(135deg, #f5fbf5, #e8f5e9);
            transform: translateX(5px);
        }

        .nav-tabs-custom .nav-link {
            color: white;
            font-weight: 500;
            border: none;
            transition: var(--transition);
            padding: 9px;
            min-height: 30px;
            text-align: center;
            display: flex;
            align-items: center;
            border-radius: 6px;
            margin: 0 2px;
        }

        .nav-tabs-custom .nav-link:hover {
            background: rgba(255, 255, 255, 0.15);
            color: white;
            border: none;
            border-radius: 6px;
        }

        .nav-tabs-custom .nav-link.active {
            background-color: var(--mint-green);
            color: var(--dark-green);
            border: none;
            border-radius: 6px;
            padding: 9px;
            min-height: 30px;
            text-align: center;
            display: flex;
            align-items: center;
            box-shadow: 0 2px 4px rgba(0, 0, 0, 0.1);
        }

        .medicine-name {
            font-weight: 600;
            color: var(--dark-green);
            margin-bottom: 0.5rem;
            font-size: 1.1rem;
        }

        .medicine-instruction {
            color: #5a6c7d;
            font-size: 0.9rem;
            background: var(--white);
            padding: 0.5rem;
            border-radius: 6px;
            border-left: 3px solid var(--teal);
        }

        .stat-number {
            font-size: 2.5rem;
            font-weight: 700;
            margin-bottom: 0.5rem;
        }

        .text-primary {
            color: var(--primary-green) !important;
        }

        .text-success {
            color: var(--light-green) !important;
        }

        .text-info {
            color: var(--teal) !important;
        }

        .alert {
            border-radius: var(--card-radius);
            border: none;
            box-shadow: var(--shadow);
        }

        .alert-danger {
            background: linear-gradient(135deg, #ffebee, #ffcdd2);
            color: #c62828;
            border-left: 4px solid #f44336;
        }

        .form-control:focus {
            border-color: var(--soft-green);
            box-shadow: 0 0 0 0.25rem rgba(76, 175, 80, 0.25);
        }

        .form-label {
            color: var(--dark-green);
            font-weight: 500;
        }

        @media (max-width: 768px) {
            .dashboard-header {
                padding: 1.5rem 0;
            }
            
            .welcome-card {
                padding: 1rem;
            }
            
            .prescription-card {
                padding: 1rem;
            }
            
            .stat-number {
                font-size: 2rem;
            }
        }

        /* Custom scrollbar */
        ::-webkit-scrollbar {
            width: 8px;
        }

        ::-webkit-scrollbar-track {
            background: var(--light-gray);
        }

        ::-webkit-scrollbar-thumb {
            background: var(--soft-green);
            border-radius: 4px;
        }

        ::-webkit-scrollbar-thumb:hover {
            background: var(--light-green);
        }

        /* Medical pattern background for cards */
        .medical-pattern {
            background-image: 
                radial-gradient(circle at 10px 10px, rgba(129, 199, 132, 0.1) 1px, transparent 2px),
                radial-gradient(circle at 30px 30px, rgba(129, 199, 132, 0.1) 1px, transparent 2px);
            background-size: 40px 40px;
        }

        .stat-card {
            background: var(--white);
            border-radius: var(--card-radius);
            padding: 1.5rem;
            text-align: center;
            box-shadow: var(--shadow);
            border-top: 4px solid var(--primary-green);
            transition: var(--transition);
        }

        .stat-card:hover {
            transform: translateY(-5px);
            box-shadow: 0 10px 20px rgba(46, 125, 50, 0.15);
        }
        
       

/* Dropdown menu */
.medi-user-menu {
    min-width: 160px;
    border-radius: 10px;
    border: 1px solid #e2e8f0;
    box-shadow: 0 10px 25px rgba(0, 0, 0, 0.08);
    padding: 6px 0;
}

/* Logout item */
.medi-user-menu .logout-item {
    font-weight: 500;
    color: #276749;
    padding: 10px 16px;
    transition: background 0.2s ease;
}

.medi-user-menu .logout-item:hover {
    background-color: #fff5f5;
    color: #c53030;
}

/* Prescription Modal Styles */
.text-medi-primary {
    color: var(--primary-green);
}

.prescription-body {
    background: var(--white);
}

.info-section {
    transition: var(--transition);
}

.info-section:hover {
    transform: translateY(-2px);
    box-shadow: 0 4px 8px rgba(0,0,0,0.1);
}

.vital-item {
    transition: var(--transition);
}

.vital-item:hover {
    transform: translateY(-3px);
    box-shadow: 0 4px 12px rgba(0,0,0,0.1);
}

.prescription-text pre {
    font-family: 'Courier New', monospace;
    font-size: 1rem;
    line-height: 1.6;
    white-space: pre-wrap;
    word-wrap: break-word;
}

@media print {
    .no-print {
        display: none !important;
    }
    
    .modal-content {
        border: none !important;
    }
    
    .prescription-body {
        padding: 0 !important;
    }
}
    </style>
</head>
<body>

    <%@ include file="loader.jsp" %>
    
    <!-- Navigation Bar -->
    <!-- Medi Connect Navigation - Edge to Edge with Logo -->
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
            <!-- Navigation Tabs -->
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

            <!-- User Dropdown -->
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
    <div class="dashboard-header">
        <div class="container">
            <div class="row align-items-center">
                <div class="col-md-8">
                    <h1 class="display-5 fw-bold">
                        <i class="fas fa-file-prescription me-2"></i>My Prescriptions
                    </h1>
                    <p class="lead mb-0">Access and manage your medical prescriptions in one place</p>
                </div>
                <div class="col-md-4 text-end">
                    <div class="welcome-card d-inline-block text-dark">
                        <i class="fas fa-user-md fa-2x me-2" style="color: var(--primary-green);"></i>
                        <div class="d-inline-block">
                            <strong>Welcome, <%= patientName %></strong>
                            <div class="small">Your Health Partner</div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <div class="container">
        <!-- Quick Stats -->
        <div class="row mb-4">
            <div class="col-md-4">
                <div class="stat-card">
                    <div class="stat-number text-primary" id="totalPrescriptions">0</div>
                    <div class="stat-label">Total Prescriptions</div>
                    <i class="fas fa-file-medical fa-2x mt-3" style="color: var(--soft-green);"></i>
                </div>
            </div>
            <div class="col-md-4">
                <div class="stat-card">
                    <div class="stat-number text-success" id="activePrescriptions">0</div>
                    <div class="stat-label">Active Medications</div>
                    <i class="fas fa-capsules fa-2x mt-3" style="color: var(--light-green);"></i>
                </div>
            </div>
            <div class="col-md-4">
                <div class="stat-card">
                    <div class="stat-number text-info" id="doctorsCount">0</div>
                    <div class="stat-label">Doctors Visited</div>
                    <i class="fas fa-user-md fa-2x mt-3" style="color: var(--teal);"></i>
                </div>
            </div>
        </div>

        <!-- Filter Section -->
        <div class="filter-section">
            <h4 class="card-title mb-3">
                <i class="fas fa-filter me-2" style="color: var(--primary-green);"></i>Filter Prescriptions
            </h4>
            <form method="GET" class="row g-3">
                <div class="col-md-4">
                    <label class="form-label fw-semibold">Date From</label>
                    <input type="date" name="date_from" class="form-control" 
                           value="<%= request.getParameter("date_from") != null ? request.getParameter("date_from") : "" %>">
                </div>
                <div class="col-md-4">
                    <label class="form-label fw-semibold">Date To</label>
                    <input type="date" name="date_to" class="form-control" 
                           value="<%= request.getParameter("date_to") != null ? request.getParameter("date_to") : "" %>">
                </div>
                <div class="col-md-4 d-flex align-items-end">
                    <button type="submit" class="btn btn-primary w-100 me-2">
                        <i class="fas fa-search me-2"></i>Apply Filters
                    </button>
                    <a href="MyReports.jsp" class="btn btn-outline-secondary">
                        <i class="fas fa-refresh me-2"></i>Clear
                    </a>
                </div>
            </form>
        </div>

        <!-- Prescriptions Section -->
        <div class="row">
            <div class="col-12">
                <h3 class="mb-3">
                    <i class="fas fa-history me-2" style="color: var(--primary-green);"></i>Prescription History
                </h3>
                
                <div id="prescriptionsList">
                    <%
                        Connection con = null;
                        PreparedStatement ps = null;
                        ResultSet rs = null;
                        
                        String dateFrom = request.getParameter("date_from");
                        String dateTo = request.getParameter("date_to");
                        
                        int totalPrescriptions = 0;
                        int activePrescriptions = 0;
                        int doctorsCount = 0;
                        
                        try {
                            Class.forName("com.mysql.cj.jdbc.Driver");
                            con = DriverManager.getConnection(
                                "jdbc:mysql://findmyflat-db-poc.mysql.database.azure.com:3306/mediconnect" +
                                "?useSSL=true&requireSSL=true&verifyServerCertificate=false&allowPublicKeyRetrieval=true",
                                "fmfadmin",
                                "@Azure#2025Db!"
                            );
                            
                            // Build query based on filters
                            StringBuilder query = new StringBuilder(
                                "SELECT p.*, d.name as doctor_name, d.specialization, d.email as doctor_email, " +
                                "h.name as hospital_name, h.location as hospital_address, " +
                                "a.appointment_date, a.appointment_time, a.status, " +
                                "p.age, p.weight, p.height, p.blood_pressure, p.sugar_level, p.bmi " +
                                "FROM prescriptions p " +
                                "JOIN doctors d ON p.doctor_id = d.id " +
                                "JOIN hospitals h ON p.hospital_id = h.id " +
                                "JOIN appointments a ON p.appointment_id = a.id " +
                                "WHERE p.patient_id = ? "
                            );
                            
                            if (dateFrom != null && !dateFrom.isEmpty()) {
                                query.append(" AND a.appointment_date >= ?");
                            }
                            
                            if (dateTo != null && !dateTo.isEmpty()) {
                                query.append(" AND a.appointment_date <= ?");
                            }
                            
                            query.append(" ORDER BY p.created_at DESC");
                            
                            ps = con.prepareStatement(query.toString());
                            int paramIndex = 1;
                            ps.setInt(paramIndex++, patient_ID);
                            
                            if (dateFrom != null && !dateFrom.isEmpty()) {
                                ps.setString(paramIndex++, dateFrom);
                            }
                            
                            if (dateTo != null && !dateTo.isEmpty()) {
                                ps.setString(paramIndex++, dateTo);
                            }
                            
                            rs = ps.executeQuery();
                            
                            boolean hasPrescriptions = false;
                            Set<Integer> uniqueDoctors = new HashSet<>();
                            
                            while (rs.next()) {
                                hasPrescriptions = true;
                                totalPrescriptions++;
                                uniqueDoctors.add(rs.getInt("doctor_id"));
                                
                                // Consider prescriptions from last 30 days as active
                                Date createdDate = rs.getTimestamp("created_at");
                                Date thirtyDaysAgo = new Date(System.currentTimeMillis() - (30L * 24 * 60 * 60 * 1000));
                                if (createdDate.after(thirtyDaysAgo)) {
                                    activePrescriptions++;
                                }
                    %>
                    
                    <div class="prescription-card medical-pattern" data-prescription-id="<%= rs.getInt("id") %>">
                        <div class="prescription-header">
                            <div class="d-flex justify-content-between align-items-start">
                                <div>
                                    <h5 class="card-title mb-1">
                                        <i class="fas fa-prescription me-2"></i>
                                        Prescription #<%= String.format("%06d", rs.getInt("id")) %>
                                    </h5>
                                    <span class="status-badge <%= "completed".equals(rs.getString("status")) ? "status-completed" : "status-pending" %>">
                                        <i class="fas fa-<%= "completed".equals(rs.getString("status")) ? "check-circle" : "clock" %> me-1"></i>
                                        <%= "completed".equals(rs.getString("status")) ? "Completed" : "Pending" %>
                                    </span>
                                </div>
                                <div class="text-end">
                                    <small class="text-muted d-block">
                                        <i class="fas fa-calendar-check me-1"></i>
                                        <%= rs.getDate("appointment_date") %>
                                    </small>
                                    <small class="text-muted">
                                        <i class="fas fa-clock me-1"></i>
                                        <%= new SimpleDateFormat("MMM dd, yyyy 'at' hh:mm a").format(rs.getTimestamp("created_at")) %>
                                    </small>
                                </div>
                            </div>
                        </div>
                        
                        <div class="row mb-3">
                            <div class="col-md-6">
                                <strong><i class="fas fa-user-md me-2" style="color: var(--primary-green);"></i>Prescribed By:</strong>
                                <span class="ms-2">Dr. <%= rs.getString("doctor_name") %></span>
                            </div>
                            <div class="col-md-6">
                                <strong><i class="fas fa-hospital me-2" style="color: var(--teal);"></i>Hospital:</strong>
                                <span class="ms-2"><%= rs.getString("hospital_name") %></span>
                            </div>
                        </div>
                        
                        <div class="mb-3">
                            <strong><i class="fas fa-pills me-2" style="color: var(--light-green);"></i>Medications:</strong>
                            <div class="mt-2">
                                <% 
                                    String prescriptionText = rs.getString("prescription");
                                    if (prescriptionText != null && !prescriptionText.trim().isEmpty()) {
                                        String[] medications = prescriptionText.split("\n");
                                        int medCount = 0;
                                        for (String medication : medications) {
                                            if (!medication.trim().isEmpty() && medCount < 3) {
                                %>
                                <div class="medicine-details">
                                    <div class="medicine-name">
                                        <i class="fas fa-pill me-2" style="color: var(--light-green);"></i>
                                        <%= medication.trim() %>
                                    </div>
                                    <div class="medicine-instruction mt-2">
                                        <i class="fas fa-info-circle me-1" style="color: var(--teal);"></i>
                                        Follow doctor's instructions for dosage and timing
                                    </div>
                                </div>
                                <% 
                                            medCount++;
                                        }
                                    }
                                    if (medications.length > 3) {
                                %>
                                <div class="text-muted mt-2">
                                    <i class="fas fa-plus-circle me-1"></i> +<%= medications.length - 3 %> more medications
                                </div>
                                <% 
                                    }
                                } else {
                                %>
                                <div class="alert alert-light border">
                                    <i class="fas fa-info-circle me-2"></i>No medications prescribed in this consultation
                                </div>
                                <% } %>
                            </div>
                        </div>
                        
                        <div class="d-flex justify-content-between align-items-center mt-4 pt-3 border-top">
                            <div>
                                <small class="text-muted">
                                    <i class="fas fa-id-card me-1"></i>
                                    Appointment ID: #A<%= String.format("%06d", rs.getInt("appointment_id")) %>
                                </small>
                            </div>
                            <div>
                                <button class="btn download-btn me-2" onclick="viewPrescriptionModal(<%= rs.getInt("id") %>)">
                                    <i class="fas fa-eye me-1"></i>View Details
                                </button>
                            </div>
                        </div>
                    </div>
                    
                    <%
                            }
                            
                            doctorsCount = uniqueDoctors.size();
                            
                            if (!hasPrescriptions) {
                    %>
                    <div class="empty-state">
                        <i class="fas fa-file-prescription"></i>
                        <h4 class="mt-3 mb-2" style="color: var(--dark-green);">No Prescriptions Found</h4>
                        <p class="mb-4">You don't have any prescriptions yet. Prescriptions will appear here after your doctor visits.</p>
                        <a href="Bookappointment.jsp" class="btn btn-primary px-4">
                            <i class="fas fa-calendar-plus me-2"></i>Book an Appointment
                        </a>
                    </div>
                    <%
                            }
                            
                        } catch (Exception e) {
                            e.printStackTrace();
                    %>
                    <div class="alert alert-danger">
                        <i class="fas fa-exclamation-triangle me-2"></i>
                        Error loading prescriptions: <%= e.getMessage() %>
                    </div>
                    <%
                        } finally {
                            if (rs != null) rs.close();
                            if (ps != null) ps.close();
                            if (con != null) con.close();
                        }
                    %>
                </div>
            </div>
        </div>
    </div>

    <!-- Prescription Details Modal -->
    <div class="modal fade" id="prescriptionDetailsModal" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered modal-xl">
            <div class="modal-content" id="prescriptionModalContent">
                <div class="modal-header border-bottom-0 no-print" style="background: linear-gradient(135deg, var(--primary-green), var(--teal));">
                    <h5 class="modal-title text-white">
                        <i class="fas fa-file-medical-alt me-2"></i>Patient Medical Record
                    </h5>
                    <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
                </div>
                <div class="modal-body p-0" id="prescriptionModalBody">
                    <div class="text-center p-5">
                        <div class="spinner-border text-primary" role="status">
                            <span class="visually-hidden">Loading...</span>
                        </div>
                        <p class="mt-3">Loading prescription details...</p>
                    </div>
                </div>
                <div class="modal-footer border-top-0 no-print">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">
                        <i class="fas fa-times me-1"></i> Close
                    </button>
                    <button type="button" class="btn btn-success" onclick="printPrescriptionModal()">
                        <i class="fas fa-print me-1"></i> Print Record
                    </button>
                    <button type="button" class="btn btn-primary" onclick="downloadPrescriptionModal()">
                        <i class="fas fa-download me-1"></i> Download PDF
                    </button>
                </div>
            </div>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/js/bootstrap.bundle.min.js"></script>
    <script src="https://cdnjs.cloudflare.com/ajax/libs/html2canvas/1.4.1/html2canvas.min.js"></script>
    <script src="https://cdnjs.cloudflare.com/ajax/libs/jspdf/2.5.1/jspdf.umd.min.js"></script>
    
    <script>
    // Pass Java variables to JavaScript
    var patientNameJs = '<%= patientName %>';
    var patientGenderJs = '<%= patientGender %>';
    var totalPrescriptionsJs = <%= totalPrescriptions %>;
    var activePrescriptionsJs = <%= activePrescriptions %>;
    var doctorsCountJs = <%= doctorsCount %>;
    
    // Store prescription data for modal
    let prescriptionDataCache = {};
    
    // Update statistics counters
    document.addEventListener('DOMContentLoaded', function() {
        document.getElementById('totalPrescriptions').textContent = totalPrescriptionsJs;
        document.getElementById('activePrescriptions').textContent = activePrescriptionsJs;
        document.getElementById('doctorsCount').textContent = doctorsCountJs;
        
        // Add animation to cards
        const cards = document.querySelectorAll('.prescription-card');
        cards.forEach((card, index) => {
            card.style.opacity = '0';
            card.style.transform = 'translateY(20px)';
            
            setTimeout(() => {
                card.style.transition = 'opacity 0.5s ease, transform 0.5s ease';
                card.style.opacity = '1';
                card.style.transform = 'translateY(0)';
            }, index * 100);
        });
    });
    
    function viewPrescriptionModal(prescriptionId) {
        // Check if we have cached data
        if (prescriptionDataCache[prescriptionId]) {
            renderPrescriptionModal(prescriptionDataCache[prescriptionId]);
            return;
        }
        
        // Show loading state
        const modalBody = document.getElementById('prescriptionModalBody');
        modalBody.innerHTML = '<div class="text-center p-5">' +
            '<div class="spinner-border text-primary" role="status">' +
            '<span class="visually-hidden">Loading...</span>' +
            '</div>' +
            '<p class="mt-3">Loading prescription details...</p>' +
            '</div>';
        
        // Show modal
        const modal = new bootstrap.Modal(document.getElementById('prescriptionDetailsModal'));
        modal.show();
        
        // Fetch prescription details
        fetch('GetPrescriptionDetailsServlet?prescription_id=' + prescriptionId)
            .then(response => response.json())
            .then(data => {
                if (data.success) {
                    prescriptionDataCache[prescriptionId] = data;
                    renderPrescriptionModal(data);
                } else {
                    modalBody.innerHTML = '<div class="text-center p-5 text-danger">' +
                        '<i class="fas fa-exclamation-triangle fa-3x mb-3"></i>' +
                        '<p>Failed to load prescription details: ' + (data.message || 'Unknown error') + '</p>' +
                        '</div>';
                }
            })
            .catch(error => {
                console.error('Error:', error);
                modalBody.innerHTML = '<div class="text-center p-5 text-danger">' +
                    '<i class="fas fa-exclamation-triangle fa-3x mb-3"></i>' +
                    '<p>Failed to load prescription details. Please try again.</p>' +
                    '</div>';
            });
    }
    
    function renderPrescriptionModal(data) {
        const modalBody = document.getElementById('prescriptionModalBody');
        
        // Helper function to escape HTML in JavaScript
        function escapeHtmlJs(text) {
            if (!text) return '';
            const div = document.createElement('div');
            div.textContent = text;
            return div.innerHTML;
        }
        
        // Format medications
        let medicationsHtml = '';
        if (data.prescription_text) {
            const medications = data.prescription_text.split('\n');
            medications.forEach(med => {
                if (med.trim()) {
                    medicationsHtml += 
                        '<div class="medicine-details">' +
                            '<div class="medicine-name">' +
                                '<i class="fas fa-pill me-2" style="color: var(--light-green);"></i>' +
                                escapeHtmlJs(med.trim()) +
                            '</div>' +
                            '<div class="medicine-instruction mt-2">' +
                                '<i class="fas fa-info-circle me-1" style="color: var(--teal);"></i>' +
                                ' Follow doctor\'s instructions for dosage and timing' +
                            '</div>' +
                        '</div>';
                }
            });
        }
        
        // Format BMI category class
        let bmiCategoryClass = '';
        if (data.bmi_category) {
            if (data.bmi_category === 'Normal') bmiCategoryClass = 'text-success';
            else if (data.bmi_category === 'Underweight') bmiCategoryClass = 'text-warning';
            else if (data.bmi_category === 'Overweight') bmiCategoryClass = 'text-warning';
            else if (data.bmi_category === 'Obese') bmiCategoryClass = 'text-danger';
        }
        
        // Format appointment ID
        let appointmentIdFormatted = '';
        if (data.appointment_id) {
            appointmentIdFormatted = '#A' + String(data.appointment_id).padStart(6, '0');
        } else {
            appointmentIdFormatted = '-';
        }
        
        const modalHtml = 
            '<div class="prescription-body p-4">' +
                '<!-- Header - Medical Center -->' +
                '<div class="prescription-header" style="background: linear-gradient(135deg, var(--primary-green), var(--teal)); color: white; padding: 25px 30px; border-radius: 8px 8px 0 0; margin: -1rem -1rem 1rem -1rem;">' +
                    '<div class="row align-items-center">' +
                        '<div class="col-md-2 text-center">' +
                            '<div class="hospital-logo" style="background: white; width: 80px; height: 80px; border-radius: 50%; display: flex; align-items: center; justify-content: center; margin: 0 auto; box-shadow: 0 4px 8px rgba(0,0,0,0.2);">' +
                                '<i class="fas fa-hospital" style="font-size: 2rem; color: var(--primary-green);"></i>' +
                            '</div>' +
                        '</div>' +
                        '<div class="col-md-8 text-center">' +
                            '<h2 class="mb-1" style="font-weight: 700; font-size: 1.8rem;">' + escapeHtmlJs(data.hospital_name || 'MEDI CONNECT HOSPITAL') + '</h2>' +
                            '<p class="mb-0" style="font-size: 0.9rem; opacity: 0.9;">Compassionate Healthcare Solutions</p>' +
                        '</div>' +
                        '<div class="col-md-2 text-center">' +
                            '<div class="rx-symbol" style="background: rgba(255,255,255,0.2); padding: 10px; border-radius: 8px;">' +
                                '<span style="font-size: 2rem; font-weight: bold;">Rx</span>' +
                            '</div>' +
                        '</div>' +
                    '</div>' +
                '</div>' +

                '<!-- Patient & Doctor Info -->' +
                '<div class="row mb-4">' +
                    '<div class="col-md-6">' +
                        '<div class="info-section" style="background: #e3f2fd; padding: 15px; border-radius: 6px; border-left: 4px solid #1a76d2;">' +
                            '<h5 style="color: #1a76d2; font-weight: 600; margin-bottom: 10px;">' +
                                '<i class="fas fa-user-injured me-2"></i>PATIENT INFORMATION' +
                            '</h5>' +
                            '<table class="table table-borderless table-sm mb-0">' +
                                '<tr><td style="width: 40%; font-weight: 600;">Name:</td><td style="font-weight: 500;">' + escapeHtmlJs(data.patient_name || patientNameJs) + '</td></tr>' +
                                '<tr><td style="font-weight: 600;">Age:</td><td>' + (data.age || data.patient_age || '-') + ' years</td></tr>' +
                                '<tr><td style="font-weight: 600;">Gender:</td><td>' + (data.patient_gender || patientGenderJs) + '</td></tr>' +
                            '</table>' +
                        '</div>' +
                    '</div>' +
                    '<div class="col-md-6">' +
                        '<div class="info-section" style="background: #f3e5f5; padding: 15px; border-radius: 6px; border-left: 4px solid #8e24aa;">' +
                            '<h5 style="color: #8e24aa; font-weight: 600; margin-bottom: 10px;">' +
                                '<i class="fas fa-user-md me-2"></i>PRESCRIBING DOCTOR' +
                            '</h5>' +
                            '<table class="table table-borderless table-sm mb-0">' +
                                '<tr><td style="width: 40%; font-weight: 600;">Name:</td><td style="font-weight: 500;">Dr. ' + escapeHtmlJs(data.doctor_name || '-') + '</td></tr>' +
                                '<tr><td style="font-weight: 600;">Specialty:</td><td>' + escapeHtmlJs(data.specialization || '-') + '</td></tr>' +
                                '<tr><td style="font-weight: 600;">Email:</td><td>' + escapeHtmlJs(data.doctor_email || '-') + '</td></tr>' +
                            '</table>' +
                        '</div>' +
                    '</div>' +
                '</div>' +

                '<!-- Vital Signs -->' +
                '<div class="row mb-4">' +
                    '<div class="col-12">' +
                        '<div class="vitals-section" style="background: #fff8e1; padding: 20px; border-radius: 8px; border: 2px solid #ffa000;">' +
                            '<h5 style="color: #ff6f00; font-weight: 600; margin-bottom: 15px;">' +
                                '<i class="fas fa-heartbeat me-2"></i>VITAL SIGNS & MEASUREMENTS' +
                            '</h5>' +
                            '<div class="row">' +
                                '<div class="col-md-3 mb-3">' +
                                    '<div class="vital-item text-center p-3" style="background: white; border-radius: 8px; border-left: 4px solid #4caf50;">' +
                                        '<div class="vital-icon mb-2"><i class="fas fa-user fa-2x text-success"></i></div>' +
                                        '<h6 class="mb-1">Age</h6>' +
                                        '<div class="vital-value" style="font-size: 1.2rem; font-weight: 600;">' + (data.age || '-') + '</div>' +
                                        '<small class="text-muted">Years</small>' +
                                    '</div>' +
                                '</div>' +
                                '<div class="col-md-3 mb-3">' +
                                    '<div class="vital-item text-center p-3" style="background: white; border-radius: 8px; border-left: 4px solid #2196f3;">' +
                                        '<div class="vital-icon mb-2"><i class="fas fa-weight fa-2x text-primary"></i></div>' +
                                        '<h6 class="mb-1">Weight</h6>' +
                                        '<div class="vital-value" style="font-size: 1.2rem; font-weight: 600;">' + (data.weight || '-') + '</div>' +
                                        '<small class="text-muted">kg</small>' +
                                    '</div>' +
                                '</div>' +
                                '<div class="col-md-3 mb-3">' +
                                    '<div class="vital-item text-center p-3" style="background: white; border-radius: 8px; border-left: 4px solid #9c27b0;">' +
                                        '<div class="vital-icon mb-2"><i class="fas fa-ruler-vertical fa-2x text-purple"></i></div>' +
                                        '<h6 class="mb-1">Height</h6>' +
                                        '<div class="vital-value" style="font-size: 1.2rem; font-weight: 600;">' + (data.height || '-') + '</div>' +
                                        '<small class="text-muted">cm</small>' +
                                    '</div>' +
                                '</div>' +
                                '<div class="col-md-3 mb-3">' +
                                    '<div class="vital-item text-center p-3" style="background: white; border-radius: 8px; border-left: 4px solid #ff9800;">' +
                                        '<div class="vital-icon mb-2"><i class="fas fa-calculator fa-2x text-warning"></i></div>' +
                                        '<h6 class="mb-1">BMI</h6>' +
                                        '<div class="vital-value" style="font-size: 1.2rem; font-weight: 600;">' + (data.bmi || '-') + '</div>' +
                                        '<small class="text-muted ' + bmiCategoryClass + '">' + (data.bmi_category || '-') + '</small>' +
                                    '</div>' +
                                '</div>' +
                            '</div>' +
                            '<div class="row mt-3">' +
                                '<div class="col-md-6 mb-3">' +
                                    '<div class="vital-item text-center p-3" style="background: #ffebee; border-radius: 6px;">' +
                                        '<h6 class="mb-1">Blood Pressure</h6>' +
                                        '<div class="vital-value" style="font-size: 1.2rem; font-weight: 600; color: #d32f2f;">' + (data.blood_pressure || '-') + '</div>' +
                                        '<small class="text-muted">mmHg</small>' +
                                    '</div>' +
                                '</div>' +
                                '<div class="col-md-6 mb-3">' +
                                    '<div class="vital-item text-center p-3" style="background: #e0f2f1; border-radius: 6px;">' +
                                        '<h6 class="mb-1">Blood Sugar</h6>' +
                                        '<div class="vital-value" style="font-size: 1.2rem; font-weight: 600; color: #00796b;">' + (data.sugar_level || '-') + '</div>' +
                                        '<small class="text-muted">mg/dL</small>' +
                                    '</div>' +
                                '</div>' +
                            '</div>' +
                        '</div>' +
                    '</div>' +
                '</div>' +

                '<!-- Prescription Meta -->' +
                '<div class="row mb-4">' +
                    '<div class="col-12">' +
                        '<div class="prescription-meta" style="background: #fff3e0; padding: 12px; border-radius: 6px; text-align: center; border: 1px dashed #ff9800;">' +
                            '<div class="row">' +
                                '<div class="col-md-3"><strong style="color: #ff9800;">Date Issued:</strong><br><span style="font-weight: 500;">' + (data.created_at || '-') + '</span></div>' +
                                '<div class="col-md-3"><strong style="color: #ff9800;">Prescription ID:</strong><br><span style="font-weight: 500;">RX-' + (data.prescription_id || '-') + '</span></div>' +
                                '<div class="col-md-3"><strong style="color: #ff9800;">Appointment ID:</strong><br><span style="font-weight: 500;">' + appointmentIdFormatted + '</span></div>' +
                                '<div class="col-md-3"><strong style="color: #ff9800;">Hospital:</strong><br><span style="font-weight: 500;">' + escapeHtmlJs(data.hospital_name || '-') + '</span></div>' +
                            '</div>' +
                        '</div>' +
                    '</div>' +
                '</div>' +

                '<!-- Prescription Content -->' +
                '<div class="prescription-content mb-4">' +
                    '<div class="section-header" style="background: #1a76d2; color: white; padding: 10px 15px; border-radius: 6px 6px 0 0;">' +
                        '<h5 class="mb-0"><i class="fas fa-prescription me-2"></i>MEDICAL PRESCRIPTION</h5>' +
                    '</div>' +
                    '<div class="prescription-text" style="border: 2px solid #1a76d2; border-top: none; padding: 20px; min-height: 200px; background: #fafafa; border-radius: 0 0 6px 6px;">' +
                        (medicationsHtml || '<div class="text-muted">No prescription details available.</div>') +
                    '</div>' +
                '</div>' +

                '<!-- Instructions & Signature -->' +
                '<div class="row">' +
                    '<div class="col-md-8">' +
                        '<div class="instructions" style="background: #e8f5e8; padding: 15px; border-radius: 6px; border-left: 4px solid #4caf50;">' +
                            '<h6 style="color: #2e7d32; font-weight: 600; margin-bottom: 10px;">' +
                                '<i class="fas fa-exclamation-circle me-2"></i>IMPORTANT INSTRUCTIONS' +
                            '</h6>' +
                            '<ul class="mb-0" style="padding-left: 20px; font-size: 0.9rem;">' +
                                '<li>Take medication as directed by your physician</li>' +
                                '<li>Do not share prescription with others</li>' +
                                '<li>Store in a cool, dry place away from children</li>' +
                                '<li>Contact your doctor if side effects occur</li>' +
                                '<li>Follow up as scheduled with your healthcare provider</li>' +
                            '</ul>' +
                        '</div>' +
                    '</div>' +
                    '<div class="col-md-4">' +
                        '<div class="signature-area text-center" style="padding: 15px; border: 1px dashed #666; border-radius: 6px;">' +
                            '<div style="margin-bottom: 10px;">' +
                                '<svg width="200" height="50" style="margin-bottom: 5px;">' +
                                    '<text x="0" y="35" font-family="\'Brush Script MT\', cursive" font-size="28" fill="#1a76d2">Dr. ' + escapeHtmlJs(data.doctor_name || '-') + '</text>' +
                                '</svg>' +
                            '</div>' +
                            '<hr style="margin: 5px 0;">' +
                            '<p class="mb-0" style="font-size: 0.8rem; font-weight: 600;">Dr. ' + escapeHtmlJs(data.doctor_name || '-') + '</p>' +
                            '<p class="mb-0" style="font-size: 0.7rem; color: #666;">' + escapeHtmlJs(data.specialization || 'Licensed Physician') + '</p>' +
                        '</div>' +
                    '</div>' +
                '</div>' +
            '</div>' +

            '<!-- Footer -->' +
            '<div class="prescription-footer text-center py-3" style="background: #f5f5f5; border-top: 2px solid #1a76d2; border-radius: 0 0 8px 8px;">' +
                '<p class="mb-0" style="font-size: 0.8rem; color: #666;">' +
                    '<i class="fas fa-shield-alt me-1"></i>' +
                    'This is an electronically generated medical record. No physical signature required.' +
                    '<br>' +
                    '<strong>For medical emergencies, call 911 immediately.</strong>' +
                '</p>' +
            '</div>';
        
        modalBody.innerHTML = modalHtml;
    }
    
    function printPrescriptionModal() {
        const printContents = document.getElementById('prescriptionModalBody').innerHTML;
        const originalContents = document.body.innerHTML;
        
        document.body.innerHTML = '<div style="padding: 20px; max-width: 1200px; margin: 0 auto;">' + printContents + '</div>';
        window.print();
        document.body.innerHTML = originalContents;
        location.reload();
    }
    
    function downloadPrescriptionModal() {
        const element = document.getElementById('prescriptionModalBody');
        const modalContent = document.getElementById('prescriptionModalContent');
        
        // Store original styles
        const originalOverflow = document.body.style.overflow;
        document.body.style.overflow = 'hidden';
        
        html2canvas(element, {
            scale: 2,
            backgroundColor: '#ffffff',
            logging: false
        }).then(canvas => {
            const imgData = canvas.toDataURL('image/png');
            const { jsPDF } = window.jspdf;
            const pdf = new jsPDF('p', 'mm', 'a4');
            const imgWidth = 210;
            const imgHeight = (canvas.height * imgWidth) / canvas.width;
            let position = 0;
            
            pdf.addImage(imgData, 'PNG', 0, position, imgWidth, imgHeight);
            pdf.save('prescription.pdf');
            
            // Restore styles
            document.body.style.overflow = originalOverflow;
        }).catch(error => {
            console.error('Error generating PDF:', error);
            alert('Failed to generate PDF. Please try again.');
            document.body.style.overflow = originalOverflow;
        });
    }
</script>
</body>
</html>