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

try {
    Class.forName("com.mysql.cj.jdbc.Driver");
    Connection con = DriverManager.getConnection(
        "jdbc:mysql://findmyflat-db-poc.mysql.database.azure.com:3306/mediconnect" +
        "?useSSL=true&requireSSL=true&verifyServerCertificate=false&allowPublicKeyRetrieval=true",
        "fmfadmin",
        "@Azure#2025Db!"
    );

    // Get patient name
    PreparedStatement psPatient = con.prepareStatement("SELECT id,name FROM patients WHERE user_id=?");
    psPatient.setInt(1, userId);
    ResultSet rsPatient = psPatient.executeQuery();
    if(rsPatient.next()) {
        patientName = rsPatient.getString("name");
        patient_ID = rsPatient.getInt("id");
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
    <title>My Lab Reports - Healthcare System</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <style>
        :root {
    /* Primary Medical Greens (names unchanged) */
    --primary-blue: #2e7d32;
    --light-blue: #4caf50;
    --soft-blue: #66bb6a;
    --pale-blue: #e8f5e9;
    --dark-blue: #1b5e20;
    --medi-primary-light: #4caf50;
    --medi-primary-dark: #1b5e20;
    --medi-primary: #2e7d32;
    --medi-white: #ffffff;

    /* Secondary */
    --cyan: #26a69a;

    /* Neutrals */
    --white: #ffffff;
    --light-gray: #f8f9fa;
    --medium-gray: #e9ecef;

    /* Text & Borders */
    --text-color: #212529;
    --border-color: #e9ecef;

    /* Elevation & Motion (green-tinted, not blue) */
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
    width:60px;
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
            border-left: 4px solid var(--primary-blue);
            transition: var(--transition);
        }

        .welcome-card:hover {
            transform: translateY(-2px);
            box-shadow: 0 8px 16px rgba(25, 118, 210, 0.15);
        }

        .lab-report-card {
            background: var(--white);
            border-radius: var(--card-radius);
            box-shadow: var(--shadow);
            padding: 1.5rem;
            margin-bottom: 1.5rem;
            transition: var(--transition);
            border: 1px solid var(--pale-blue);
            border-left: 4px solid var(--light-blue);
        }

        .lab-report-card:hover {
            transform: translateY(-3px);
            box-shadow: 0 8px 20px rgba(33, 150, 243, 0.2);
            border-color: var(--soft-blue);
        }

        .card-title {
            color: var(--dark-blue);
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

        .status-requested {
            background-color: #ff9800;
            color: white;
        }

        .status-sample_collected {
            background-color: #9c27b0;
            color: white;
        }

        .status-processing {
            background-color: #2196f3;
            color: white;
        }

        .status-completed {
            background-color: #4caf50;
            color: white;
        }

        .priority-badge {
            padding: 0.25rem 0.5rem;
            border-radius: 4px;
            font-size: 0.75rem;
            font-weight: 500;
        }

        .priority-normal {
            background-color: #e8f5e9;
            color: #2e7d32;
            border: 1px solid #c8e6c9;
        }

        .priority-urgent {
            background-color: #fff3e0;
            color: #ef6c00;
            border: 1px solid #ffcc80;
        }

        .priority-stat {
            background-color: #ffebee;
            color: #c62828;
            border: 1px solid #ffcdd2;
        }

        .medical-icon {
            color: var(--primary-blue);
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
            border: 1px solid var(--pale-blue);
        }

        .test-item {
            background: linear-gradient(135deg, #e3f2fd, #f5f9ff);
            border-radius: 10px;
            padding: 1rem;
            margin-bottom: 0.5rem;
            border-left: 4px solid var(--light-blue);
            transition: var(--transition);
        }

        .test-item:hover {
            background: linear-gradient(135deg, #f5f9ff, #e3f2fd);
        }

        .download-btn {
            background: linear-gradient(135deg, var(--primary-blue), var(--cyan));
            color: white;
            border: none;
            padding: 0.5rem 1.5rem;
            border-radius: 8px;
            font-weight: 500;
            transition: var(--transition);
        }

        .download-btn:hover {
            transform: translateY(-2px);
            box-shadow: 0 6px 12px rgba(33, 150, 243, 0.3);
            background: linear-gradient(135deg, var(--dark-blue), var(--primary-blue));
            color: white;
        }

        .btn-primary {
            background: linear-gradient(135deg, var(--primary-blue), var(--cyan));
            border: none;
            padding: 0.75rem 1.5rem;
            border-radius: 8px;
            font-weight: 500;
            transition: var(--transition);
        }

        .btn-primary:hover {
            background: linear-gradient(135deg, var(--dark-blue), var(--primary-blue));
            transform: translateY(-2px);
            box-shadow: 0 6px 12px rgba(25, 118, 210, 0.3);
        }

        .btn-outline-primary {
            color: var(--primary-blue);
            border-color: var(--primary-blue);
        }

        .btn-outline-primary:hover {
            background: var(--primary-blue);
            border-color: var(--primary-blue);
            color: white;
        }

        .empty-state {
            text-align: center;
            padding: 4rem 2rem;
            background: var(--white);
            border-radius: var(--card-radius);
            box-shadow: var(--shadow);
            border: 2px dashed var(--pale-blue);
        }

        .empty-state i {
            font-size: 4rem;
            color: var(--soft-blue);
            margin-bottom: 1.5rem;
        }

        .report-header {
            background: linear-gradient(135deg, var(--pale-blue), #e3f2fd);
            border-radius: 10px;
            padding: 1.2rem;
            margin-bottom: 1.5rem;
            border: 1px solid var(--soft-blue);
        }

        .test-details {
            background: linear-gradient(135deg, #f8fbff, #f5f9ff);
            border: 1px solid var(--pale-blue);
            border-radius: 10px;
            padding: 1.2rem;
            margin-bottom: 1rem;
            transition: var(--transition);
        }

        .test-details:hover {
            background: linear-gradient(135deg, #f5f9ff, #e3f2fd);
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
            background-color: var(--pale-blue);
            color: var(--dark-blue);
            border: none;
            border-radius: 6px;
            padding: 9px;
            min-height: 30px;
            text-align: center;
            display: flex;
            align-items: center;
            box-shadow: 0 2px 4px rgba(0, 0, 0, 0.1);
        }

        .test-name {
            font-weight: 600;
            color: var(--dark-blue);
            margin-bottom: 0.5rem;
            font-size: 1.1rem;
        }

        .test-result {
            color: #5a6c7d;
            font-size: 0.9rem;
            background: var(--white);
            padding: 0.5rem;
            border-radius: 6px;
            border-left: 3px solid var(--cyan);
        }

        .stat-number {
            font-size: 2.5rem;
            font-weight: 700;
            margin-bottom: 0.5rem;
        }

        .text-primary {
            color: var(--primary-blue) !important;
        }

        .text-success {
            color: #4caf50 !important;
        }

        .text-info {
            color: var(--cyan) !important;
        }

        .text-warning {
            color: #ff9800 !important;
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
            border-color: var(--soft-blue);
            box-shadow: 0 0 0 0.25rem rgba(33, 150, 243, 0.25);
        }

        .form-label {
            color: var(--dark-blue);
            font-weight: 500;
        }

        .result-value {
            font-weight: 600;
            color: var(--dark-blue);
            font-size: 1.1rem;
        }

        .normal-range {
            color: #4caf50;
            font-size: 0.9rem;
        }

        .abnormal-range {
            color: #f44336;
            font-size: 0.9rem;
        }

        @media (max-width: 768px) {
            .dashboard-header {
                padding: 1.5rem 0;
            }
            
            .welcome-card {
                padding: 1rem;
            }
            
            .lab-report-card {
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
            background: var(--soft-blue);
            border-radius: 4px;
        }

        ::-webkit-scrollbar-thumb:hover {
            background: var(--light-blue);
        }

        /* Lab pattern background for cards */
        .lab-pattern {
            background-image: 
                radial-gradient(circle at 10px 10px, rgba(144, 202, 249, 0.1) 1px, transparent 2px),
                radial-gradient(circle at 30px 30px, rgba(144, 202, 249, 0.1) 1px, transparent 2px);
            background-size: 40px 40px;
        }

        .stat-card {
            background: var(--white);
            border-radius: var(--card-radius);
            padding: 1.5rem;
            text-align: center;
            box-shadow: var(--shadow);
            border-top: 4px solid var(--primary-blue);
            transition: var(--transition);
        }

        .stat-card:hover {
            transform: translateY(-5px);
            box-shadow: 0 10px 20px rgba(25, 118, 210, 0.15);
        }
        
       

        /* Remove default bootstrap arrow spacing */
        .medi-user-toggle::after {
            margin-left: 4px;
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
            color: #1565c0;
            padding: 10px 16px;
            transition: background 0.2s ease;
        }

        .medi-user-menu .logout-item:hover {
            background-color: #fff5f5;
            color: #c53030;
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
                        <i class="fas fa-vial me-2"></i>My Lab Reports
                    </h1>
                    <p class="lead mb-0">Access and manage your laboratory test results</p>
                </div>
                <div class="col-md-4 text-end">
                    <div class="welcome-card d-inline-block text-dark">
                        <i class="fas fa-microscope fa-2x me-2" style="color: var(--primary-blue);"></i>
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
            <div class="col-md-3">
                <div class="stat-card">
                    <div class="stat-number text-primary" id="totalRequests">0</div>
                    <div class="stat-label">Total Requests</div>
                    <i class="fas fa-clipboard-list fa-2x mt-3" style="color: var(--soft-blue);"></i>
                </div>
            </div>
            <div class="col-md-3">
                <div class="stat-card">
                    <div class="stat-number text-success" id="completedTests">0</div>
                    <div class="stat-label">Completed Tests</div>
                    <i class="fas fa-check-circle fa-2x mt-3" style="color: #4caf50;"></i>
                </div>
            </div>
            <div class="col-md-3">
                <div class="stat-card">
                    <div class="stat-number text-info" id="pendingTests">0</div>
                    <div class="stat-label">Pending Tests</div>
                    <i class="fas fa-clock fa-2x mt-3" style="color: var(--cyan);"></i>
                </div>
            </div>
            <div class="col-md-3">
                <div class="stat-card">
                    <div class="stat-number text-warning" id="urgentTests">0</div>
                    <div class="stat-label">Urgent Tests</div>
                    <i class="fas fa-exclamation-triangle fa-2x mt-3" style="color: #ff9800;"></i>
                </div>
            </div>
        </div>

        <!-- Filter Section -->
        <div class="filter-section">
            <h4 class="card-title mb-3">
                <i class="fas fa-filter me-2" style="color: var(--primary-blue);"></i>Filter Lab Reports
            </h4>
            <form method="GET" class="row g-3">
                <div class="col-md-3">
                    <label class="form-label fw-semibold">Date From</label>
                    <input type="date" name="date_from" class="form-control" 
                           value="<%= request.getParameter("date_from") != null ? request.getParameter("date_from") : "" %>">
                </div>
                <div class="col-md-3">
                    <label class="form-label fw-semibold">Date To</label>
                    <input type="date" name="date_to" class="form-control" 
                           value="<%= request.getParameter("date_to") != null ? request.getParameter("date_to") : "" %>">
                </div>
                <div class="col-md-3">
                    <label class="form-label fw-semibold">Status</label>
                    <select name="status" class="form-control">
                        <option value="">All Status</option>
                        <option value="requested" <%= "requested".equals(request.getParameter("status")) ? "selected" : "" %>>Requested</option>
                        <option value="sample_collected" <%= "sample_collected".equals(request.getParameter("status")) ? "selected" : "" %>>Sample Collected</option>
                        <option value="processing" <%= "processing".equals(request.getParameter("status")) ? "selected" : "" %>>Processing</option>
                        <option value="completed" <%= "completed".equals(request.getParameter("status")) ? "selected" : "" %>>Completed</option>
                    </select>
                </div>
                <div class="col-md-3 d-flex align-items-end">
                    <button type="submit" class="btn btn-primary w-100 me-2">
                        <i class="fas fa-search me-2"></i>Apply Filters
                    </button>
                    <a href="MyLabReports.jsp" class="btn btn-outline-secondary">
                        <i class="fas fa-refresh me-2"></i>Clear
                    </a>
                </div>
            </form>
        </div>

        <!-- Lab Reports Section -->
        <div class="row">
            <div class="col-12">
                <h3 class="mb-3">
                    <i class="fas fa-history me-2" style="color: var(--primary-blue);"></i>Lab Report History
                </h3>
                
                <div id="labReportsList">
                    <%
                        Connection con = null;
                        PreparedStatement ps = null;
                        ResultSet rs = null;
                        
                        String dateFrom = request.getParameter("date_from");
                        String dateTo = request.getParameter("date_to");
                        String statusFilter = request.getParameter("status");
                        
                        int totalRequests = 0;
                        int completedTests = 0;
                        int pendingTests = 0;
                        int urgentTests = 0;
                        
                        try {
                            Class.forName("com.mysql.cj.jdbc.Driver");
                            con = DriverManager.getConnection(
                                "jdbc:mysql://findmyflat-db-poc.mysql.database.azure.com:3306/mediconnect" +
                                "?useSSL=true&requireSSL=true&verifyServerCertificate=false&allowPublicKeyRetrieval=true",
                                "fmfadmin",
                                "@Azure#2025Db!"
                            );
                            
                            // Build query for lab requests
                            StringBuilder query = new StringBuilder(
                                "SELECT lr.*, h.name as hospital_name, lab.name as lab_name, " +
                                "d.name as doctor_name, lr.created_by, lr.requested_date, " +
                                "(SELECT COUNT(*) FROM lab_request_items lri WHERE lri.lab_request_id = lr.id) as total_tests, " +
                                "(SELECT COUNT(*) FROM lab_request_items lri WHERE lri.lab_request_id = lr.id AND lri.status = 'completed') as completed_tests " +
                                "FROM lab_requests lr " +
                                "JOIN hospitals h ON lr.hospital_id = h.id " +
                                "JOIN laboratories lab ON lr.lab_id = lab.id " +
                                "LEFT JOIN doctors d ON lr.created_by = d.id " +
                                "WHERE lr.patient_id = ? "
                            );
                            
                            if (dateFrom != null && !dateFrom.isEmpty()) {
                                query.append(" AND DATE(lr.requested_date) >= ?");
                            }
                            
                            if (dateTo != null && !dateTo.isEmpty()) {
                                query.append(" AND DATE(lr.requested_date) <= ?");
                            }
                            
                            if (statusFilter != null && !statusFilter.isEmpty()) {
                                query.append(" AND lr.status = ?");
                            }
                            
                            query.append(" ORDER BY lr.requested_date DESC");
                            
                            ps = con.prepareStatement(query.toString());
                            int paramIndex = 1;
                            ps.setInt(paramIndex++, patient_ID);
                            
                            if (dateFrom != null && !dateFrom.isEmpty()) {
                                ps.setString(paramIndex++, dateFrom);
                            }
                            
                            if (dateTo != null && !dateTo.isEmpty()) {
                                ps.setString(paramIndex++, dateTo);
                            }
                            
                            if (statusFilter != null && !statusFilter.isEmpty()) {
                                ps.setString(paramIndex++, statusFilter);
                            }
                            
                            rs = ps.executeQuery();
                            
                            boolean hasReports = false;
                            
                            while (rs.next()) {
                                hasReports = true;
                                totalRequests++;
                                
                                int completedCount = rs.getInt("completed_tests");
                                int totalCount = rs.getInt("total_tests");
                                
                                completedTests += completedCount;
                                pendingTests += (totalCount - completedCount);
                                
                                if ("urgent".equals(rs.getString("priority")) || "stat".equals(rs.getString("priority"))) {
                                    urgentTests++;
                                }
                                
                                // Get test details for this request
                                PreparedStatement psTests = con.prepareStatement(
                                    "SELECT lri.*, lt.test_name, lt.category, lt.unit, lt.normal_range, lt.sample_type " +
                                    "FROM lab_request_items lri " +
                                    "JOIN lab_tests lt ON lri.test_id = lt.id " +
                                    "WHERE lri.lab_request_id = ? " +
                                    "ORDER BY lt.test_name"
                                );
                                psTests.setInt(1, rs.getInt("id"));
                                ResultSet rsTests = psTests.executeQuery();
                    %>
                    
                    <div class="lab-report-card lab-pattern">
                        <div class="report-header">
                            <div class="d-flex justify-content-between align-items-start">
                                <div>
                                    <h5 class="card-title mb-1">
                                        <i class="fas fa-flask me-2"></i>
                                        Lab Request #<%= rs.getString("request_id") %>
                                    </h5>
                                    <div class="d-flex gap-2 mt-2">
                                        <span class="status-badge status-<%= rs.getString("status") %>">
                                            <i class="fas fa-<%= getStatusIcon(rs.getString("status")) %> me-1"></i>
                                            <%= formatStatus(rs.getString("status")) %>
                                        </span>
                                        <span class="priority-badge priority-<%= rs.getString("priority") %>">
                                            <i class="fas fa-<%= getPriorityIcon(rs.getString("priority")) %> me-1"></i>
                                            <%= rs.getString("priority").toUpperCase() %>
                                        </span>
                                    </div>
                                </div>
                                <div class="text-end">
                                    <small class="text-muted d-block">
                                        <i class="fas fa-calendar-check me-1"></i>
                                        <%= new SimpleDateFormat("MMM dd, yyyy").format(rs.getTimestamp("requested_date")) %>
                                    </small>
                                    <small class="text-muted">
                                        <i class="fas fa-clock me-1"></i>
                                        <%= new SimpleDateFormat("hh:mm a").format(rs.getTimestamp("requested_date")) %>
                                    </small>
                                </div>
                            </div>
                        </div>
                        
                        <div class="row mb-3">
                            <div class="col-md-4">
                                <strong><i class="fas fa-hospital me-2" style="color: var(--primary-blue);"></i>Hospital:</strong>
                                <span class="ms-2"><%= rs.getString("hospital_name") %></span>
                            </div>
                            <div class="col-md-4">
                                <strong><i class="fas fa-microscope me-2" style="color: var(--cyan);"></i>Laboratory:</strong>
                                <span class="ms-2"><%= rs.getString("lab_name") %></span>
                            </div>
                            <div class="col-md-4">
                                <strong><i class="fas fa-user-md me-2" style="color: var(--primary-blue);"></i>Requested By:</strong>
                                <span class="ms-2"><%= rs.getString("doctor_name") != null ? "Dr. " + rs.getString("doctor_name") : "N/A" %></span>
                            </div>
                        </div>
                        
                        <% if (rs.getString("instructions") != null && !rs.getString("instructions").trim().isEmpty()) { %>
                        <div class="alert alert-light border mb-3">
                            <strong><i class="fas fa-info-circle me-2"></i>Special Instructions:</strong>
                            <%= rs.getString("instructions") %>
                        </div>
                        <% } %>
                        
                        <div class="mb-3">
                            <strong><i class="fas fa-vial me-2" style="color: var(--light-blue);"></i>Test Details:</strong>
                            <div class="mt-2">
                                <% 
                                    boolean hasTests = false;
                                    while (rsTests.next()) {
                                        hasTests = true;
                                        String resultValue = rsTests.getString("result_value");
                                        boolean hasResult = resultValue != null && !resultValue.trim().isEmpty();
                                %>
                                <div class="test-details">
                                    <div class="test-name">
                                        <i class="fas fa-vial-virus me-2" style="color: var(--light-blue);"></i>
                                        <%= rsTests.getString("test_name") %>
                                        <span class="badge bg-light text-dark ms-2"><%= rsTests.getString("category") %></span>
                                    </div>
                                    <div class="row mt-2">
                                        <div class="col-md-6">
                                            <small class="text-muted">
                                                <i class="fas fa-tint me-1"></i>
                                                Sample: <%= rsTests.getString("sample_type") != null ? rsTests.getString("sample_type") : "N/A" %>
                                            </small>
                                            <small class="text-muted d-block">
                                                <i class="fas fa-hourglass-half me-1"></i>
                                                Status: 
                                                <span class="badge <%= rsTests.getString("status").equals("completed") ? "bg-success" : rsTests.getString("status").equals("processing") ? "bg-info" : "bg-warning" %>">
                                                    <%= formatStatus(rsTests.getString("status")) %>
                                                </span>
                                            </small>
                                        </div>
                                        <div class="col-md-6">
                                            <% if (hasResult) { %>
                                                <div class="test-result">
                                                    <div class="result-value">
                                                        Result: <%= resultValue %>
                                                        <%= rsTests.getString("unit") != null ? rsTests.getString("unit") : "" %>
                                                    </div>
                                                    <% if (rsTests.getString("normal_range") != null) { %>
                                                    <div class="mt-1">
                                                        <i class="fas fa-chart-line me-1"></i>
                                                        Normal Range: <%= rsTests.getString("normal_range") %>
                                                    </div>
                                                    <% } %>
                                                </div>
                                            <% } else { %>
                                                <div class="alert alert-warning border">
                                                    <i class="fas fa-clock me-2"></i>Test result pending
                                                </div>
                                            <% } %>
                                        </div>
                                    </div>
                                    <% if (rsTests.getString("remarks") != null && !rsTests.getString("remarks").trim().isEmpty()) { %>
                                    <div class="mt-2">
                                        <small class="text-muted">
                                            <i class="fas fa-comment-medical me-1"></i>
                                            Remarks: <%= rsTests.getString("remarks") %>
                                        </small>
                                    </div>
                                    <% } %>
                                </div>
                                <% 
                                    }
                                    rsTests.close();
                                    psTests.close();
                                    
                                    if (!hasTests) {
                                %>
                                <div class="alert alert-light border">
                                    <i class="fas fa-info-circle me-2"></i>No tests found for this request
                                </div>
                                <% } %>
                            </div>
                        </div>
                        <!-- Add this inside the lab-report-card div, after the test details section -->
<div class="mb-3">
    <strong><i class="fas fa-images me-2" style="color: var(--primary-blue);"></i>Report Images:</strong>
    <div class="mt-2" id="images-<%= rs.getString("request_id") %>">
        <%
            // Check if there are images for this lab request
            PreparedStatement psImages = con.prepareStatement(
                "SELECT id, image_name, uploaded_at FROM lab_report_images WHERE lab_request_id = ? ORDER BY uploaded_at DESC"
            );
            psImages.setInt(1, rs.getInt("id"));
            ResultSet rsImages = psImages.executeQuery();
            
            boolean hasImages = false;
            while (rsImages.next()) {
                hasImages = true;
        %>
        <div class="test-details" style="background: linear-gradient(135deg, #fff3e0, #fff8e1); border-left: 4px solid #ff9800;">
            <div class="d-flex justify-content-between align-items-center">
                <div>
                    <i class="fas fa-file-image me-2" style="color: #ff9800;"></i>
                    <strong><%= rsImages.getString("image_name") != null ? rsImages.getString("image_name") : "Report Image" %></strong>
                    <br>
                    <small class="text-muted">
                        <i class="fas fa-calendar-alt me-1"></i>
                        Uploaded: <%= new SimpleDateFormat("MMM dd, yyyy hh:mm a").format(rsImages.getTimestamp("uploaded_at")) %>
                    </small>
                </div>
                <div>
                    <button class="btn btn-sm btn-primary" onclick="viewImage(<%= rsImages.getInt("id") %>, '<%= rsImages.getString("image_name") != null ? rsImages.getString("image_name") : "Report Image" %>')">
                        <i class="fas fa-eye me-1"></i>View
                    </button>
                    <button class="btn btn-sm btn-success ms-2" onclick="downloadImage(<%= rsImages.getInt("id") %>, '<%= rsImages.getString("image_name") != null ? rsImages.getString("image_name") : "report_image" %>')">
                        <i class="fas fa-download me-1"></i>Download
                    </button>
                </div>
            </div>
        </div>
        <%
            }
            rsImages.close();
            psImages.close();
            
            if (!hasImages) {
        %>
        <div class="alert alert-light border">
            <i class="fas fa-info-circle me-2"></i>No images uploaded for this report yet.
        </div>
        <%
            }
        %>
    </div>
</div>
                        <div class="d-flex justify-content-between align-items-center mt-4 pt-3 border-top">
                            <div>
                                <small class="text-muted">
                                    <i class="fas fa-clipboard-check me-1"></i>
                                    Tests: <%= totalCount %> total, <%= completedCount %> completed
                                </small>
                            </div>
                            <div>
                                <% if ("completed".equals(rs.getString("status"))) { %>
                                
                                <% } %>
                                
                            </div>
                        </div>
                    </div>
                    
                    <%
                            }
                            
                            if (!hasReports) {
                    %>
                    <div class="empty-state">
                        <i class="fas fa-flask"></i>
                        <h4 class="mt-3 mb-2" style="color: var(--dark-blue);">No Lab Reports Found</h4>
                        <p class="mb-4">You don't have any lab reports yet. Lab reports will appear here after your doctor requests tests.</p>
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
                        Error loading lab reports: <%= e.getMessage() %>
                    </div>
                    <%
                        } finally {
                            if (rs != null) try { rs.close(); } catch (Exception e) {}
                            if (ps != null) try { ps.close(); } catch (Exception e) {}
                            if (con != null) try { con.close(); } catch (Exception e) {}
                        }
                    %>
                </div>
            </div>
        </div>
    </div>
    <!-- Image View Modal -->
<div class="modal fade" id="imageViewModal" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered modal-lg">
        <div class="modal-content">
            <div class="modal-header" style="background: linear-gradient(135deg, var(--primary-blue), var(--cyan));">
                <h5 class="modal-title text-white" id="imageModalTitle">
                    <i class="fas fa-file-image me-2"></i>Report Image
                </h5>
                <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
            </div>
            <div class="modal-body text-center" id="imageModalBody">
                <div class="text-center p-5">
                    <div class="spinner-border text-primary" role="status">
                        <span class="visually-hidden">Loading...</span>
                    </div>
                    <p class="mt-3">Loading image...</p>
                </div>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">
                    <i class="fas fa-times me-1"></i>Close
                </button>
                <button type="button" class="btn btn-success" id="downloadImageBtn">
                    <i class="fas fa-download me-1"></i>Download Image
                </button>
            </div>
        </div>
    </div>
</div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/js/bootstrap.bundle.min.js"></script>
    <script>
    // Update statistics counters
    document.addEventListener('DOMContentLoaded', function() {
        document.getElementById('totalRequests').textContent = <%= totalRequests %>;
        document.getElementById('completedTests').textContent = <%= completedTests %>;
        document.getElementById('pendingTests').textContent = <%= pendingTests %>;
        document.getElementById('urgentTests').textContent = <%= urgentTests %>;
        
        // Add animation to cards
        const cards = document.querySelectorAll('.lab-report-card');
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
    
    function downloadReport(requestId) {
        alert('Downloading lab report for request #' + requestId + '...');
    }
    
    function viewReport(requestId) {
        alert('Viewing detailed report for request #' + requestId + '...');
    }
    
    // Store current image ID and name for download
    let currentImageId = null;
    let currentImageName = null;

    function escapeHtml(text) {
        if (!text) return '';
        const div = document.createElement('div');
        div.textContent = text;
        return div.innerHTML;
    }

    function viewImage(imageId, imageName) {
        currentImageId = imageId;
        currentImageName = imageName;
        
        // Use absolute path to servlet
        const servletUrl = window.location.origin + window.location.pathname.substring(0, window.location.pathname.lastIndexOf('/')) + '/LabReportImageServlet';
        
        // Show modal with loading state
        const modalBody = document.getElementById('imageModalBody');
        const modalTitle = document.getElementById('imageModalTitle');
        modalTitle.innerHTML = '<i class="fas fa-file-image me-2"></i>' + escapeHtml(imageName);
        modalBody.innerHTML = '<div class="text-center p-5">' +
            '<div class="spinner-border text-primary" role="status">' +
            '<span class="visually-hidden">Loading...</span>' +
            '</div>' +
            '<p class="mt-3">Loading image...</p>' +
            '</div>';
        
        // Show modal
        const modal = new bootstrap.Modal(document.getElementById('imageViewModal'));
        modal.show();
        
        // Load image
        const img = new Image();
        img.onload = function() {
            modalBody.innerHTML = '<div class="text-center">' +
                '<img src="' + img.src + '" class="img-fluid rounded" style="max-height: 70vh;" alt="' + escapeHtml(imageName) + '">' +
                '<div class="mt-3">' +
                '<small class="text-muted">Click download button to save this image</small>' +
                '</div>' +
                '</div>';
        };
        img.onerror = function() {
            modalBody.innerHTML = '<div class="text-center p-5 text-danger">' +
                '<i class="fas fa-exclamation-triangle fa-3x mb-3"></i>' +
                '<p>Failed to load image. Please try again.</p>' +
                '<p class="small text-muted">Image ID: ' + imageId + '</p>' +
                '</div>';
            console.error('Failed to load image from: ' + servletUrl + '?action=view&id=' + imageId);
        };
        img.src = servletUrl + '?action=view&id=' + imageId;
    }

    function downloadImage(imageId, imageName) {
        // Use absolute path to servlet
        const servletUrl = window.location.origin + window.location.pathname.substring(0, window.location.pathname.lastIndexOf('/')) + '/LabReportImageServlet';
        
        // Create a temporary link to download the image
        const link = document.createElement('a');
        link.href = servletUrl + '?action=download&id=' + imageId;
        link.download = imageName;
        document.body.appendChild(link);
        link.click();
        document.body.removeChild(link);
        
        // Show success toast
        showToast('Success', 'Download started: ' + imageName, 'success');
    }

    // Helper function to show toast notifications
    function showToast(title, message, type) {
        const toastId = 'toast-' + Date.now();
        const bgColor = type === 'success' ? 'bg-success' : 
                        type === 'error' ? 'bg-danger' : 'bg-info';
        
        const toastHTML = '<div id="' + toastId + '" class="toast" role="alert" aria-live="assertive" aria-atomic="true">' +
            '<div class="toast-header ' + bgColor + ' text-white">' +
            '<strong class="me-auto">' + escapeHtml(title) + '</strong>' +
            '<button type="button" class="btn-close btn-close-white" data-bs-dismiss="toast"></button>' +
            '</div>' +
            '<div class="toast-body">' + escapeHtml(message) + '</div>' +
            '</div>';
        
        // Create toast container if it doesn't exist
        if (!document.getElementById('toastContainer')) {
            const toastContainer = document.createElement('div');
            toastContainer.id = 'toastContainer';
            toastContainer.className = 'position-fixed bottom-0 end-0 p-3';
            toastContainer.style.zIndex = '99999';
            document.body.appendChild(toastContainer);
        }
        
        document.getElementById('toastContainer').innerHTML = toastHTML;
        const toast = new bootstrap.Toast(document.getElementById(toastId));
        toast.show();
        
        // Auto remove after 3 seconds
        setTimeout(() => {
            const toastElement = document.getElementById(toastId);
            if (toastElement) toastElement.remove();
        }, 3000);
    }

    // Add this to the download button click handler in the modal footer
    document.addEventListener('DOMContentLoaded', function() {
        const downloadImageBtn = document.getElementById('downloadImageBtn');
        if (downloadImageBtn) {
            downloadImageBtn.addEventListener('click', function() {
                if (currentImageId) {
                    downloadImage(currentImageId, currentImageName);
                }
            });
        }
    });
</script>
</body>
</html>

<%!
    // Helper method to get icon based on status
    public String getStatusIcon(String status) {
        switch(status) {
            case "requested": return "hourglass-start";
            case "sample_collected": return "tint";
            case "processing": return "spinner";
            case "completed": return "check-circle";
            default: return "question-circle";
        }
    }
    
    // Helper method to format status display
    public String formatStatus(String status) {
        switch(status) {
            case "requested": return "Requested";
            case "sample_collected": return "Sample Collected";
            case "processing": return "Processing";
            case "completed": return "Completed";
            case "pending": return "Pending";
            default: return status;
        }
    }
    
    // Helper method to get icon based on priority
    public String getPriorityIcon(String priority) {
        switch(priority) {
            case "normal": return "clock";
            case "urgent": return "exclamation-circle";
            case "stat": return "bolt";
            default: return "clock";
        }
    }
%>