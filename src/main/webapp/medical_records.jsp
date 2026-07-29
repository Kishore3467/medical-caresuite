<%@ page language="java" contentType="text/html; charset=UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ page import="javax.servlet.http.HttpSession" %>
<%@ page import="org.json.JSONArray" %>
<%@ page import="org.json.JSONObject" %>

<%
// Session validation
if(session == null || session.getAttribute("user_id") == null || !"nurse".equals(session.getAttribute("role"))) {
    response.sendRedirect("login.jsp");
    return;
}

int userId = (int) session.getAttribute("user_id");
String nurseName = "";
int hospitalId = 0;
String hospitalName = "";
String errorMessage = null;

Connection con = null;
PreparedStatement ps = null;
ResultSet rs = null;

try {
    Class.forName("com.mysql.cj.jdbc.Driver");
    con = DriverManager.getConnection("jdbc:mysql://findmyflat-db-poc.mysql.database.azure.com:3306/mediconnect" +
            "?useSSL=true&requireSSL=true&verifyServerCertificate=false&allowPublicKeyRetrieval=true",
            "fmfadmin",
            "@Azure#2025Db!");
    
    // Get nurse info
    ps = con.prepareStatement("SELECT n.id, n.name, n.hospital_id, h.name AS hospital_name FROM nurses n JOIN hospitals h ON n.hospital_id = h.id WHERE n.user_id=?");
    ps.setInt(1, userId);
    rs = ps.executeQuery();
    
    if(rs.next()) {
        nurseName = rs.getString("name");
        hospitalId = rs.getInt("hospital_id");
        hospitalName = rs.getString("hospital_name");
        session.setAttribute("hospital_id", hospitalId);
    }
} catch(Exception e) {
    e.printStackTrace();
    errorMessage = "Error loading nurse profile: " + e.getMessage();
} finally {
    try { if (rs != null) rs.close(); } catch (Exception e) {}
    try { if (ps != null) ps.close(); } catch (Exception e) {}
    try { if (con != null) con.close(); } catch (Exception e) {}
}
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Nurse Dashboard - Healthcare System</title>
    
    <!-- Bootstrap CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/css/bootstrap.min.css" rel="stylesheet">
    <!-- Font Awesome -->
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <!-- DataTables CSS -->
    <link rel="stylesheet" href="https://cdn.datatables.net/1.13.4/css/dataTables.bootstrap5.min.css">
    <style>
        :root {
            --primary-color: #1a76d2;
            --primary-light: #e3f2fd;
            --secondary-color: #4caf50;
            --accent-color: #ff9800;
            --danger-color: #f44336;
            --warning-color: #ffc107;
            --light-color: #f8f9fa;
            --dark-color: #212529;
            --text-color: #333333;
            --border-color: #dee2e6;
            --shadow: 0 4px 6px rgba(0, 0, 0, 0.1);
            --card-radius: 12px;
            --transition: all 0.3s ease;
        }

        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            background-color: #f5f7fa;
            color: var(--text-color);
            min-height: 100vh;
        }

        /* Sidebar Styles */
        .sidebar {
            position: fixed;
            top: 0;
            left: 0;
            height: 100vh;
            width: 260px;
            background: linear-gradient(180deg, var(--primary-color) 0%, #0d47a1 100%);
            color: white;
            box-shadow: 3px 0 10px rgba(0, 0, 0, 0.1);
            z-index: 1000;
            transition: var(--transition);
        }

        .sidebar-header {
            padding: 1.5rem;
            border-bottom: 1px solid rgba(255, 255, 255, 0.1);
            text-align: center;
        }

        .sidebar-header h4 {
            margin: 0;
            font-weight: 600;
        }

        .sidebar-nav {
            padding: 1rem 0;
        }

        .nav-link {
            color: rgba(255, 255, 255, 0.8);
            padding: 0.75rem 1.5rem;
            margin: 0.25rem 0.5rem;
            border-radius: 8px;
            transition: var(--transition);
            display: flex;
            align-items: center;
            gap: 0.75rem;
            text-decoration: none;
        }

        .nav-link:hover, .nav-link.active {
            background-color: rgba(255, 255, 255, 0.1);
            color: white;
        }

        .nav-link i {
            width: 20px;
            text-align: center;
        }

        .user-info {
            position: absolute;
            bottom: 0;
            left: 0;
            right: 0;
            padding: 1rem;
            background: rgba(0, 0, 0, 0.2);
            text-align: center;
        }

        /* Main Content */
        .main-content {
            margin-left: 260px;
            padding: 1.5rem;
            transition: var(--transition);
        }

        /* Header */
        .dashboard-header {
            background: white;
            border-radius: var(--card-radius);
            box-shadow: var(--shadow);
            padding: 1.5rem;
            margin-bottom: 1.5rem;
        }

        .user-profile {
            display: flex;
            align-items: center;
            gap: 1rem;
        }

        .user-avatar {
            width: 50px;
            height: 50px;
            border-radius: 50%;
            background-color: var(--primary-light);
            display: flex;
            align-items: center;
            justify-content: center;
            color: var(--primary-color);
            font-size: 1.25rem;
        }

        /* Cards */
        .card {
            border: none;
            border-radius: var(--card-radius);
            box-shadow: var(--shadow);
            transition: var(--transition);
            margin-bottom: 1.5rem;
        }

        .card:hover {
            box-shadow: 0 8px 15px rgba(0, 0, 0, 0.15);
        }

        .card-header {
            background-color: white;
            border-bottom: 1px solid var(--border-color);
            padding: 1rem 1.5rem;
            font-weight: 600;
            color: var(--primary-color);
            display: flex;
            align-items: center;
            gap: 0.5rem;
        }

        .card-body {
            padding: 1.5rem;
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
            border-radius: var(--card-radius);
            padding: 1.5rem;
            box-shadow: var(--shadow);
            display: flex;
            align-items: center;
            gap: 1rem;
            transition: var(--transition);
        }

        .stat-card:hover {
            transform: translateY(-3px);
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
            background-color: rgba(26, 118, 210, 0.1);
            color: var(--primary-color);
        }

        .stat-icon.success {
            background-color: rgba(76, 175, 80, 0.1);
            color: var(--secondary-color);
        }

        .stat-icon.warning {
            background-color: rgba(255, 193, 7, 0.1);
            color: var(--warning-color);
        }

        .stat-icon.danger {
            background-color: rgba(244, 67, 54, 0.1);
            color: var(--danger-color);
        }

        .stat-content h3 {
            margin: 0;
            font-size: 1.75rem;
            font-weight: 700;
        }

        .stat-content p {
            margin: 0;
            color: #6c757d;
            font-size: 0.875rem;
        }

        /* Buttons */
        .btn-primary {
            background-color: var(--primary-color);
            border: none;
            padding: 0.75rem 1.5rem;
            border-radius: 8px;
            font-weight: 600;
            transition: var(--transition);
        }

        .btn-primary:hover {
            background-color: #1565c0;
            transform: translateY(-2px);
        }

        .btn-sm {
            padding: 0.25rem 0.75rem;
            font-size: 0.875rem;
        }

        /* Status Badges */
        .status-badge {
            display: inline-block;
            padding: 0.25rem 0.75rem;
            border-radius: 20px;
            font-size: 0.75rem;
            font-weight: 500;
        }

        .status-arrived {
            background-color: #d1fae5;
            color: #065f46;
        }

        .status-waiting {
            background-color: #fef3c7;
            color: #92400e;
        }

        .status-confirmed {
            background-color: #dbeafe;
            color: #1e40af;
        }

        .status-completed {
            background-color: #e5e7eb;
            color: #374151;
        }

        /* Table Styles */
        .table {
            margin-bottom: 0;
        }

        .table th {
            font-weight: 600;
            color: var(--primary-color);
            border-top: none;
        }

        .table td {
            vertical-align: middle;
        }

        /* DataTables Customization */
        .dataTables_wrapper .dataTables_length,
        .dataTables_wrapper .dataTables_filter,
        .dataTables_wrapper .dataTables_info,
        .dataTables_wrapper .dataTables_paginate {
            padding: 1rem;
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
            
            .sidebar-header h4 {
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
        }

        /* Loader */
        .loader {
            display: flex;
            justify-content: center;
            align-items: center;
            height: 200px;
        }

        .spinner-border {
            width: 3rem;
            height: 3rem;
        }
    </style>
</head>
<body>
    <!-- Sidebar -->
    <div class="sidebar">
        <div class="sidebar-header">
            <h4><i class="fas fa-hospital me-2"></i>HealthCare</h4>
        </div>
        
        <div class="sidebar-nav">
            <a href="#" class="nav-link active">
                <i class="fas fa-home"></i>
                <span class="nav-text">Dashboard</span>
            </a>
            <a href="#" class="nav-link" onclick="loadPatientList()">
                <i class="fas fa-users"></i>
                <span class="nav-text">Patients</span>
            </a>
            <a href="#" class="nav-link" onclick="loadAppointments()">
                <i class="fas fa-calendar-check"></i>
                <span class="nav-text">Appointments</span>
            </a>
            <a href="#" class="nav-link" onclick="loadVitalSigns()">
                <i class="fas fa-heartbeat"></i>
                <span class="nav-text">Vital Signs</span>
            </a>
            <a href="#" class="nav-link">
                <i class="fas fa-pills"></i>
                <span class="nav-text">Medication</span>
            </a>
            <a href="#" class="nav-link">
                <i class="fas fa-file-medical"></i>
                <span class="nav-text">Reports</span>
            </a>
        </div>
        
        <div class="user-info">
            <div class="user-avatar mb-2 mx-auto">
                <i class="fas fa-user-nurse"></i>
            </div>
            <h6 class="mb-0"><%= nurseName %></h6>
            <small class="text-white-50"><%= hospitalName %></small>
        </div>
    </div>

    <!-- Main Content -->
    <div class="main-content">
        <!-- Header -->
        <div class="dashboard-header">
            <div class="d-flex justify-content-between align-items-center">
                <div>
                    <h1 class="h3 mb-1">Nurse Dashboard</h1>
                    <p class="text-muted mb-0">Manage patients and appointments</p>
                </div>
                <div class="user-profile">
                    <div class="user-avatar">
                        <i class="fas fa-user-nurse"></i>
                    </div>
                    <div class="user-info">
                        <h6 class="mb-0"><%= nurseName %></h6>
                        <small class="text-muted"><%= hospitalName %></small>
                    </div>
                    <a href="logout.jsp" class="btn btn-outline-danger ms-3">
                        <i class="fas fa-sign-out-alt me-1"></i> Logout
                    </a>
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

        <!-- Stats Cards -->
        <div class="stats-grid">
            <div class="stat-card">
                <div class="stat-icon primary">
                    <i class="fas fa-user-injured"></i>
                </div>
                <div class="stat-content">
                    <h3 id="totalPatients">0</h3>
                    <p>Total Patients</p>
                </div>
            </div>
            <div class="stat-card">
                <div class="stat-icon warning">
                    <i class="fas fa-calendar-day"></i>
                </div>
                <div class="stat-content">
                    <h3 id="todayAppointments">0</h3>
                    <p>Today's Appointments</p>
                </div>
            </div>
            <div class="stat-card">
                <div class="stat-icon danger">
                    <i class="fas fa-clock"></i>
                </div>
                <div class="stat-content">
                    <h3 id="waitingPatients">0</h3>
                    <p>Waiting Patients</p>
                </div>
            </div>
            <div class="stat-card">
                <div class="stat-icon success">
                    <i class="fas fa-check-circle"></i>
                </div>
                <div class="stat-content">
                    <h3 id="arrivedPatients">0</h3>
                    <p>Patients Arrived</p>
                </div>
            </div>
        </div>

        <!-- Content Area -->
        <div class="card">
            <div class="card-header">
                <i class="fas fa-users me-2"></i>
                <span id="tableTitle">Patient List</span>
                <div class="ms-auto">
                    <button class="btn btn-primary btn-sm me-2" onclick="loadPatientList()">
                        <i class="fas fa-user-injured me-1"></i> Patients
                    </button>
                    <button class="btn btn-info btn-sm" onclick="loadAppointments()">
                        <i class="fas fa-calendar-check me-1"></i> Appointments
                    </button>
                </div>
            </div>
            <div class="card-body">
                <div class="table-responsive">
                    <table id="patientsTable" class="table table-hover" style="width:100%">
                        <thead>
                            <tr>
                                <th>ID</th>
                                <th>Patient Name</th>
                                <th>Contact</th>
                                <th>Gender</th>
                                <th>Status</th>
                                <th>Appointment Date</th>
                                <th>Doctor</th>
                                <th>Actions</th>
                            </tr>
                        </thead>
                        <tbody id="tableBody">
                            <!-- Data will be loaded here -->
                        </tbody>
                    </table>
                </div>
            </div>
        </div>
    </div>

    <!-- Prescription Modal (same as doctor dashboard) -->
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
                                <h2 class="mb-1" style="font-weight: 700; font-size: 1.8rem;" id="hospitalName"><%= hospitalName %></h2>
                                <p class="mb-0" style="font-size: 0.9rem; opacity: 0.9;" id="hospitalContact">Healthcare Management System</p>
                                <p class="mb-0" style="font-size: 0.9rem; opacity: 0.9;">Email: admin@healthcare.com | www.healthcare.com</p>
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
                                            <td style="font-weight: 600;">Age:</td>
                                            <td id="presPatientAge">-</td>
                                        </tr>
                                        <tr>
                                            <td style="font-weight: 600;">Gender:</td>
                                            <td id="presPatientGender">-</td>
                                        </tr>
                                        <tr>
                                            <td style="font-weight: 600;">Contact:</td>
                                            <td id="presPatientContact">-</td>
                                        </tr>
                                    </table>
                                </div>
                            </div>
                            <div class="col-md-6">
                                <div class="info-section" style="background: #f3e5f5; padding: 15px; border-radius: 6px; border-left: 4px solid #8e24aa;">
                                    <h5 style="color: #8e24aa; font-weight: 600; margin-bottom: 10px;">
                                        <i class="fas fa-user-md me-2"></i>DOCTOR INFORMATION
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
                                            <td style="font-weight: 600;">Appointment ID:</td>
                                            <td id="presAppointmentId">-</td>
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
                                <h5 class="mb-0">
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
                                            <text id="doctorSignatureText" x="0" y="35" font-family="'Brush Script MT', cursive" font-size="28" fill="#1a76d2">Dr. Signature</text>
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
                </div>
            </div>
        </div>
    </div>

    <!-- jQuery -->
    <script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
    <!-- Bootstrap JS -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/js/bootstrap.bundle.min.js"></script>
    <!-- DataTables JS -->
    <script src="https://cdn.datatables.net/1.13.4/js/jquery.dataTables.min.js"></script>
    <script src="https://cdn.datatables.net/1.13.4/js/dataTables.bootstrap5.min.js"></script>
    <!-- html2canvas for printing -->
    <script src="https://cdnjs.cloudflare.com/ajax/libs/html2canvas/1.4.1/html2canvas.min.js"></script>

    <script>
        // Initialize DataTable
        let dataTable = null;
        
        $(document).ready(function() {
            // Initialize empty DataTable
            dataTable = $('#patientsTable').DataTable({
                "pageLength": 10,
                "lengthMenu": [[5, 10, 25, 50, -1], [5, 10, 25, 50, "All"]],
                "order": [[0, 'desc']],
                "language": {
                    "emptyTable": "No data available in table",
                    "loadingRecords": "Loading...",
                    "processing": "Processing...",
                    "search": "Search:",
                    "zeroRecords": "No matching records found"
                }
            });
            
            // Load patient list on page load
            loadPatientList();
            
            // Update stats on page load
            updateStats();
        });
        
        function loadPatientList() {
            $('#tableTitle').html('<i class="fas fa-users me-2"></i>Patient List');
            
            // Show loading
            dataTable.clear();
            dataTable.draw();
            
            // Fetch patient data
            $.ajax({
                url: 'GetPatientListServlet', // You'll need to create this servlet
                type: 'GET',
                data: { hospital_id: <%= hospitalId %> },
                success: function(response) {
                    try {
                    	const json = JSON.parse(response);
                    	const patients = json.data || [];

                        dataTable.clear();
                        
                        if (patients.length === 0) {
                            dataTable.draw();
                            return;
                        }
                        
                        patients.forEach(patient => {
                            const statusBadge = patient.arrived === 1 
                                ? '<span class="status-badge status-arrived">Arrived</span>'
                                : '<span class="status-badge status-waiting">Waiting</span>';
                            
                            const actions = `
                                <button class="btn btn-primary btn-sm me-1" onclick="viewPrescription(${patient.appointment_id})">
                                    <i class="fas fa-file-prescription"></i>
                                </button>
                                <button class="btn btn-info btn-sm me-1" onclick="viewDetails(${patient.patient_id})">
                                    <i class="fas fa-eye"></i>
                                </button>
                                <button class="btn btn-success btn-sm" onclick="markAsArrived(${patient.appointment_id})">
                                    <i class="fas fa-check"></i>
                                </button>
                            `;
                            
                            dataTable.row.add([
                                patient.patient_id,
                                patient.patient_name,
                                patient.contact || 'N/A',
                                patient.gender || 'N/A',
                                statusBadge,
                                patient.appointment_date || 'N/A',
                                patient.doctor_name || 'N/A',
                                actions
                            ]);
                        });
                        
                        dataTable.draw();
                        updateStats();
                    } catch (e) {
                        console.error('Error parsing patient data:', e);
                        showError('Error loading patient data');
                    }
                },
                error: function(xhr, status, error) {
                    console.error('Error fetching patient list:', error);
                    showError('Error loading patient list');
                }
            });
        }
        
        function loadAppointments() {
            $('#tableTitle').html('<i class="fas fa-calendar-check me-2"></i>Today\'s Appointments');
            
            // Show loading
            dataTable.clear();
            dataTable.draw();
            
            // Fetch appointment data
            $.ajax({
                url: 'GetAppointmentsServlet', // You'll need to create this servlet
                type: 'GET',
                data: { 
                    hospital_id: <%= hospitalId %>,
                    date: new Date().toISOString().split('T')[0]
                },
                success: function(response) {
                    try {
                        const appointments = JSON.parse(response);
                        dataTable.clear();
                        
                        if (appointments.length === 0) {
                            dataTable.draw();
                            return;
                        }
                        
                        appointments.forEach(appointment => {
                            let statusClass = 'status-waiting';
                            let statusText = 'Pending';
                            
                            if (appointment.status === 'completed') {
                                statusClass = 'status-completed';
                                statusText = 'Completed';
                            } else if (appointment.status === 'confirmed') {
                                statusClass = 'status-confirmed';
                                statusText = 'Confirmed';
                            }
                            
                            const statusBadge = `<span class="status-badge ${statusClass}">${statusText}</span>`;
                            
                            const actions = `
                                <button class="btn btn-primary btn-sm me-1" onclick="viewPrescription(${appointment.appointment_id})">
                                    <i class="fas fa-file-prescription"></i>
                                </button>
                                <button class="btn btn-info btn-sm" onclick="viewAppointment(${appointment.appointment_id})">
                                    <i class="fas fa-eye"></i>
                                </button>
                            `;
                            
                            dataTable.row.add([
                                appointment.appointment_id,
                                appointment.patient_name,
                                appointment.contact || 'N/A',
                                appointment.gender || 'N/A',
                                statusBadge,
                                appointment.appointment_date,
                                appointment.doctor_name,
                                actions
                            ]);
                        });
                        
                        dataTable.draw();
                    } catch (e) {
                        console.error('Error parsing appointment data:', e);
                        showError('Error loading appointment data');
                    }
                },
                error: function(xhr, status, error) {
                    console.error('Error fetching appointments:', error);
                    showError('Error loading appointments');
                }
            });
        }
        
        function loadVitalSigns() {
            $('#tableTitle').html('<i class="fas fa-heartbeat me-2"></i>Vital Signs');
            // You can implement this function similarly
        }
        
        function viewPrescription(appointmentId) {
            // Fetch prescription data
            $.ajax({
                url: 'GetPrescriptionServlet',
                type: 'GET',
                data: { appointment_id: appointmentId },
                success: function(response) {
                    try {
                        const data = JSON.parse(response);
                        if (data.status === "success")
{
                            showPrescriptionModal(data);
                        } else {
                            alert('No prescription found for this appointment');
                        }
                    } catch (e) {
                        console.error('Error parsing prescription:', e);
                        alert('Error loading prescription');
                    }
                },
                error: function() {
                    alert('Error loading prescription data');
                }
            });
        }
        
        function showPrescriptionModal(data) {
            // Populate prescription modal with data
            $('#presPatientName').text(data.patient_name || 'N/A');
            $('#presPatientAge').text(data.age || 'N/A');
            $('#presPatientGender').text(data.gender || 'N/A');
            $('#presPatientContact').text(data.contact || 'N/A');
            $('#presDoctorName').text(data.doctor_name || 'N/A');
            $('#presDoctorSpecialty').text(data.specialization || 'N/A');
            $('#presAppointmentId').text('#' + data.appointment_id);
            
            // Populate vital signs
            $('#vitalAge').text(data.age || '-');
            $('#vitalWeight').text(data.weight ? data.weight + ' kg' : '-');
            $('#vitalHeight').text(data.height ? data.height + ' cm' : '-');
            $('#vitalBMI').text(data.bmi || '-');
            $('#vitalBP').text(data.blood_pressure || '-');
            $('#vitalSugar').text(data.sugar_level || '-');
            
            // Populate prescription text
            if (data.prescription) {
                $('#prescriptionText').text(data.prescription);
            } else {
                $('#prescriptionText').text('No prescription available for this appointment.');
            }
            
            // Set dates
            const today = new Date();
            $('#presDate').text(today.toLocaleDateString());
            
            const validUntil = new Date(today);
            validUntil.setDate(validUntil.getDate() + 30);
            $('#validUntil').text(validUntil.toLocaleDateString());
            
            // Show modal
            const modal = new bootstrap.Modal(document.getElementById('prescriptionModal'));
            modal.show();
        }
        
        function markAsArrived(appointmentId) {
            if (confirm('Mark patient as arrived?')) {
                $.ajax({
                    url: 'UpdateArrivalStatusServlet',
                    type: 'POST',
                    data: { 
                        appointment_id: appointmentId,
                        arrived: 1
                    },
                    success: function(response) {
                        alert('Patient marked as arrived');
                        loadPatientList();
                    },
                    error: function() {
                        alert('Error updating status');
                    }
                });
            }
        }
        
        function updateStats() {
            // Fetch and update stats
            $.ajax({
                url: 'GetDashboardStatsServlet',
                type: 'GET',
                data: { hospital_id: <%= hospitalId %> },
                success: function(response) {
                    try {
                        const stats = JSON.parse(response);
                        $('#totalPatients').text(stats.total_patients || 0);
                        $('#todayAppointments').text(stats.today_appointments || 0);
                        $('#waitingPatients').text(stats.waiting_patients || 0);
                        $('#arrivedPatients').text(stats.arrived_patients || 0);
                    } catch (e) {
                        console.error('Error parsing stats:', e);
                    }
                },
                error: function() {
                    console.error('Error fetching stats');
                }
            });
        }
        
        function viewDetails(patientId) {
            // You can implement patient details view
            alert('View patient details: ' + patientId);
        }
        
        function viewAppointment(appointmentId) {
            // You can implement appointment details view
            alert('View appointment: ' + appointmentId);
        }
        
        function printPrescription() {
            const printContents = document.getElementById('prescriptionTemplate').innerHTML;
            const originalContents = document.body.innerHTML;

            document.body.innerHTML = printContents;
            window.print();
            document.body.innerHTML = originalContents;
            location.reload();
        }
        
        function showError(message) {
            // Show error message
            alert(message);
        }
    </script>
</body>
</html>