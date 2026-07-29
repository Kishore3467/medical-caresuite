<%@ page import="java.sql.*, java.util.*, java.text.*, java.io.*" %>
<%@ page import="com.hospital.util.DBConnection" %>
<%@ page import="javax.servlet.http.*" %>

<%
    String role = (String) session.getAttribute("role");
    if (role == null || !role.equalsIgnoreCase("admin")) {
        response.sendRedirect("login.jsp?error=unauthorized");
        return;
    }
    
    String username = (String) session.getAttribute("username");
    
    // Get filter parameters
    String reportType = request.getParameter("reportType") != null ? request.getParameter("reportType") : "";
    String startDate = request.getParameter("startDate") != null ? request.getParameter("startDate") : "";
    String endDate = request.getParameter("endDate") != null ? request.getParameter("endDate") : "";
    String status = request.getParameter("status") != null ? request.getParameter("status") : "";
    String format = request.getParameter("format") != null ? request.getParameter("format") : "";
%>

<!DOCTYPE html>
<html>
<head>
    <title>Export Reports - CareSuite</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    
    <style>
        :root {
            --primary-green: #2e7d32;
            --primary-green-light: #4caf50;
            --primary-green-dark: #1b5e20;
            --secondary-teal: #26a69a;
            --accent-blue: #29b6f6;
            --accent-orange: #ff9800;
            --danger-red: #f44336;
            --warning-yellow: #ffc107;
            --light-gray: #f8f9fa;
            --medium-gray: #e9ecef;
            --dark-gray: #495057;
            --text-dark: #212529;
            --text-light: #6c757d;
            --white: #ffffff;
            --card-radius: 12px;
            --btn-radius: 8px;
            --shadow-light: 0 2px 10px rgba(46, 125, 50, 0.08);
            --shadow-medium: 0 4px 20px rgba(46, 125, 50, 0.12);
        }

        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
            font-family: 'Segoe UI', 'Roboto', 'Helvetica Neue', Arial, sans-serif;
        }

        body {
            background-color: #f5f9f5;
            color: var(--text-dark);
        }

        .main-header {
            background: linear-gradient(135deg, var(--primary-green), var(--primary-green-dark));
            color: white;
            box-shadow: var(--shadow-medium);
            position: fixed;
            top: 0;
            width: 100%;
            z-index: 1000;
        }

        .header-content {
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding: 1rem 2rem;
        }

        .logo-container {
            display: flex;
            align-items: center;
            gap: 1rem;
        }

        .logo {
            font-size: 2.2rem;
            background: rgba(255, 255, 255, 0.15);
            width: 50px;
            height: 50px;
            border-radius: 12px;
            display: flex;
            align-items: center;
            justify-content: center;
        }

        .hospital-info h1 {
            font-size: 1.5rem;
            font-weight: 700;
            margin-bottom: 0.2rem;
        }

        .hospital-info p {
            font-size: 0.9rem;
            opacity: 0.9;
        }

        .user-controls {
            display: flex;
            align-items: center;
            gap: 1.5rem;
        }

        .header-user-profile {
            display: flex;
            align-items: center;
            gap: 0.8rem;
            background: rgba(255, 255, 255, 0.1);
            padding: 0.6rem 1.2rem;
            border-radius: 50px;
            cursor: pointer;
        }

        .header-avatar {
            width: 40px;
            height: 40px;
            border-radius: 50%;
            background: var(--secondary-teal);
            display: flex;
            align-items: center;
            justify-content: center;
            font-weight: bold;
            color: white;
        }

        .sidebar {
            background: linear-gradient(180deg, #2d7c31 0%, #1c5f21 100%);
            color: white;
            width: 280px;
            height: 100vh;
            position: fixed;
            left: 0;
            top: 0;
            overflow-y: auto;
            box-shadow: 2px 0 10px rgba(0, 0, 0, 0.1);
            z-index: 999;
        }

        .sidebar-header {
            padding: 1.5rem 1.5rem 1rem;
            border-bottom: 1px solid rgba(255, 255, 255, 0.1);
        }

        .brand {
            display: flex;
            align-items: center;
            gap: 12px;
        }

        .brand-icon {
            width: 40px;
            height: 40px;
            background: rgba(255, 255, 255, 0.1);
            border-radius: 10px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1.5rem;
        }

        .brand-text {
            font-size: 1.5rem;
            font-weight: 700;
            letter-spacing: 0.5px;
        }

        .nav-menu {
            list-style: none;
            padding: 1rem 0;
            margin: 0;
        }

        .nav-item {
            margin: 0.25rem 0;
        }

        .nav-link {
            display: flex;
            align-items: center;
            padding: 0.85rem 1.5rem;
            color: rgba(255, 255, 255, 0.8);
            text-decoration: none;
            transition: all 0.3s ease;
            gap: 12px;
        }

        .nav-link:hover {
            background: rgba(255, 255, 255, 0.1);
            color: white;
            padding-left: 2rem;
        }

        .nav-link.active {
            background: rgba(255, 255, 255, 0.15);
            color: white;
            border-left: 4px solid #4dabf7;
        }

        .nav-icon {
            width: 20px;
            font-size: 1.1rem;
            text-align: center;
        }

        .main-content {
            margin-left: 280px;
            margin-top: 80px;
            padding: 2rem;
            min-height: calc(100vh - 80px);
        }

        .form-card {
            background: var(--white);
            border-radius: var(--card-radius);
            padding: 2rem;
            box-shadow: var(--shadow-light);
            margin-bottom: 2rem;
        }

        .form-title {
            color: var(--primary-green);
            margin-bottom: 1.5rem;
            padding-bottom: 1rem;
            border-bottom: 2px solid var(--medium-gray);
            display: flex;
            align-items: center;
            gap: 0.8rem;
        }

        .form-group {
            margin-bottom: 1.5rem;
        }

        .form-label {
            font-weight: 600;
            color: var(--dark-gray);
            margin-bottom: 0.5rem;
            display: block;
        }

        .form-control, .form-select {
            border: 1px solid #d1e7dd;
            border-radius: var(--btn-radius);
            padding: 0.8rem 1rem;
            font-size: 1rem;
            transition: all 0.3s;
            width: 100%;
        }

        .form-control:focus, .form-select:focus {
            border-color: var(--primary-green);
            box-shadow: 0 0 0 0.25rem rgba(46, 125, 50, 0.25);
            outline: none;
        }

        .btn-CareSuite {
            background: linear-gradient(135deg, var(--primary-green), var(--primary-green-light));
            color: white;
            border: none;
            border-radius: var(--btn-radius);
            padding: 0.8rem 1.8rem;
            font-weight: 600;
            transition: all 0.3s;
            display: inline-flex;
            align-items: center;
            gap: 0.5rem;
            cursor: pointer;
            text-decoration: none;
        }

        .btn-CareSuite:hover {
            background: linear-gradient(135deg, var(--primary-green-dark), var(--primary-green));
            transform: translateY(-2px);
            box-shadow: var(--shadow-medium);
            color: white;
        }

        .btn-outline-CareSuite {
            background: transparent;
            color: var(--primary-green);
            border: 2px solid var(--primary-green);
            border-radius: var(--btn-radius);
            padding: 0.8rem 1.8rem;
            font-weight: 600;
            transition: all 0.3s;
            display: inline-flex;
            align-items: center;
            gap: 0.5rem;
            cursor: pointer;
            text-decoration: none;
        }

        .btn-outline-CareSuite:hover {
            background: var(--primary-green);
            color: white;
        }

        .section-header {
            margin-bottom: 2rem;
        }

        .section-header h2 {
            color: var(--primary-green);
            font-weight: 700;
            display: flex;
            align-items: center;
            gap: 0.8rem;
            margin-bottom: 0.5rem;
        }

        .text-muted {
            color: var(--text-light);
            font-size: 0.95rem;
        }

        .report-preview {
            background: var(--white);
            border-radius: var(--card-radius);
            padding: 2rem;
            box-shadow: var(--shadow-light);
            margin-top: 2rem;
        }

        .data-table {
            width: 100%;
            border-collapse: collapse;
            margin-top: 1rem;
        }

        .data-table thead {
            background: rgba(46, 125, 50, 0.08);
        }

        .data-table th {
            padding: 1rem;
            text-align: left;
            font-weight: 600;
            color: var(--primary-green);
            border-bottom: 2px solid #d1e7dd;
        }

        .data-table td {
            padding: 1rem;
            border-bottom: 1px solid var(--medium-gray);
        }

        .data-table tbody tr:hover {
            background: rgba(46, 125, 50, 0.05);
        }

        .filter-section {
            background: rgba(46, 125, 50, 0.05);
            padding: 1.5rem;
            border-radius: var(--card-radius);
            margin-bottom: 1.5rem;
        }

        .filter-row {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 1rem;
            margin-bottom: 1rem;
        }

        .format-options {
            display: flex;
            gap: 1rem;
            margin-top: 1.5rem;
            flex-wrap: wrap;
        }

        .format-btn {
            padding: 0.8rem 1.5rem;
            border: 2px solid var(--medium-gray);
            border-radius: var(--btn-radius);
            background: white;
            cursor: pointer;
            transition: all 0.3s;
            display: flex;
            align-items: center;
            gap: 0.5rem;
        }

        .format-btn:hover {
            border-color: var(--primary-green);
            color: var(--primary-green);
        }

        .format-btn.active {
            border-color: var(--primary-green);
            background: var(--primary-green);
            color: white;
        }

        @media (max-width: 768px) {
            .sidebar {
                width: 240px;
            }
            .main-content {
                margin-left: 240px;
                padding: 1rem;
            }
            .header-content {
                padding: 1rem;
            }
            .hospital-info h1 {
                font-size: 1.2rem;
            }
            .filter-row {
                grid-template-columns: 1fr;
            }
        }
    </style>
</head>
<body>
    <!-- Header -->
    <header class="main-header">
        <div class="header-content">
            <div class="logo-container">
                <div class="logo">
                    <i class="fas fa-hospital"></i>
                </div>
                <div class="hospital-info">
                    <h1>Export Reports - CareSuite</h1>
                    <p>Generate and Export System Reports</p>
                </div>
            </div>
            
            <div class="user-controls">
                <div class="header-user-profile">
                    <div class="header-avatar">
                        <%= username != null ? username.substring(0, 1).toUpperCase() : "A" %>
                    </div>
                    <div>
                        <div style="font-weight: 600;"><%= username != null ? username : "Admin" %></div>
                        <div style="font-size: 0.85rem; opacity: 0.9;">System Administrator</div>
                    </div>
                </div>
            </div>
        </div>
    </header>

    <!-- Sidebar -->
    <nav class="sidebar">
        <div class="sidebar-header">
            <div class="brand">
                <div class="brand-icon">
                    <i class="fas fa-heartbeat"></i>
                </div>
                <span class="brand-text">CareSuite</span>
            </div>
        </div>
        
        <ul class="nav-menu">
            <li class="nav-item">
                <a class="nav-link" href="admin_dashboard.jsp">
                    <i class="fas fa-tachometer-alt nav-icon"></i>
                    <span class="nav-text">Dashboard</span>
                </a>
            </li>
            <li class="nav-item">
                <a class="nav-link" href="caresuite_hospitals.jsp">
                    <i class="fas fa-hospital nav-icon"></i>
                    <span class="nav-text">Manage Hospitals</span>
                </a>
            </li>
            <li class="nav-item">
                <a class="nav-link" href="caresuite_doctors.jsp">
                    <i class="fas fa-user-md nav-icon"></i>
                    <span class="nav-text">Manage Doctors</span>
                </a>
            </li>
            <li class="nav-item">
                <a class="nav-link active">
                    <i class="fas fa-file-export nav-icon"></i>
                    <span class="nav-text">Export Reports</span>
                </a>
            </li>
            <li class="nav-item">
                <a class="nav-link" href="system_settings.jsp">
                    <i class="fas fa-cog nav-icon"></i>
                    <span class="nav-text">System Settings</span>
                </a>
            </li>
            <li class="nav-item mt-4">
                <a href="logout.jsp" class="nav-link">
                    <i class="fas fa-sign-out-alt nav-icon"></i>
                    <span class="nav-text">Logout</span>
                </a>
            </li>
        </ul>
    </nav>

    <!-- Main Content -->
    <main class="main-content">
        <div class="section-header">
            <h2><i class="fas fa-file-export"></i> Export Reports</h2>
            <div class="text-muted">Generate and export system reports in various formats</div>
        </div>

        <!-- Filter Form -->
        <div class="form-card">
            <h3 class="form-title"><i class="fas fa-filter"></i> Filter Reports</h3>
            <form method="post" action="ExportReportServlet">
                <div class="filter-section">
                    <div class="filter-row">
                        <div class="form-group">
                            <label class="form-label">Report Type</label>
                            <select class="form-select" name="reportType" id="reportType" required>
                                <option value="">Select Report Type</option>
                                <option value="hospitals" <%= "hospitals".equals(reportType) ? "selected" : "" %>>Hospitals Report</option>
                                <option value="doctors" <%= "doctors".equals(reportType) ? "selected" : "" %>>Doctors Report</option>
                                <option value="patients" <%= "patients".equals(reportType) ? "selected" : "" %>>Patients Report</option>
                                <option value="appointments" <%= "appointments".equals(reportType) ? "selected" : "" %>>Appointments Report</option>
                                <option value="financial" <%= "financial".equals(reportType) ? "selected" : "" %>>Financial Report</option>
                                <option value="user_activity" <%= "user_activity".equals(reportType) ? "selected" : "" %>>User Activity Report</option>
                            </select>
                        </div>
                        
                        <div class="form-group">
                            <label class="form-label">Start Date</label>
                            <input type="date" class="form-control" name="startDate" id="startDate" value="<%= startDate %>">
                        </div>
                        
                        <div class="form-group">
                            <label class="form-label">End Date</label>
                            <input type="date" class="form-control" name="endDate" id="endDate" value="<%= endDate %>">
                        </div>
                    </div>
                    
                    <div class="filter-row">
                        <div class="form-group">
                            <label class="form-label">Status</label>
                            <select class="form-select" name="status" id="status">
                                <option value="">All Status</option>
                                <option value="active" <%= "active".equals(status) ? "selected" : "" %>>Active</option>
                                <option value="pending" <%= "pending".equals(status) ? "selected" : "" %>>Pending</option>
                                <option value="verified" <%= "verified".equals(status) ? "selected" : "" %>>Verified</option>
                                <option value="rejected" <%= "rejected".equals(status) ? "selected" : "" %>>Rejected</option>
                                <option value="completed" <%= "completed".equals(status) ? "selected" : "" %>>Completed</option>
                                <option value="cancelled" <%= "cancelled".equals(status) ? "selected" : "" %>>Cancelled</option>
                            </select>
                        </div>
                        
                        <div class="form-group">
                            <label class="form-label">Sort By</label>
                            <select class="form-select" name="sortBy">
                                <option value="date">Date</option>
                                <option value="name">Name</option>
                                <option value="status">Status</option>
                            </select>
                        </div>
                        
                        <div class="form-group">
                            <label class="form-label">Order</label>
                            <select class="form-select" name="order">
                                <option value="desc">Descending</option>
                                <option value="asc">Ascending</option>
                            </select>
                        </div>
                    </div>
                </div>
                
                <h4 class="form-title mt-4"><i class="fas fa-download"></i> Export Format</h4>
                <div class="format-options">
                    <label class="format-btn <%= "pdf".equals(format) ? "active" : "" %>">
                        <input type="radio" name="format" value="pdf" <%= "pdf".equals(format) ? "checked" : "" %> hidden>
                        <i class="fas fa-file-pdf"></i> PDF
                    </label>
                    
                    <label class="format-btn <%= "excel".equals(format) ? "active" : "" %>">
                        <input type="radio" name="format" value="excel" <%= "excel".equals(format) ? "checked" : "" %> hidden>
                        <i class="fas fa-file-excel"></i> Excel
                    </label>
                    
                    <label class="format-btn <%= "csv".equals(format) ? "active" : "" %>">
                        <input type="radio" name="format" value="csv" <%= "csv".equals(format) ? "checked" : "" %> hidden>
                        <i class="fas fa-file-csv"></i> CSV
                    </label>
                    
                    <label class="format-btn <%= "print".equals(format) ? "active" : "" %>">
                        <input type="radio" name="format" value="print" <%= "print".equals(format) ? "checked" : "" %> hidden>
                        <i class="fas fa-print"></i> Print
                    </label>
                </div>
                
                <div class="d-flex justify-content-between mt-4">
                    <button type="submit" name="action" value="preview" class="btn-outline-CareSuite">
                        <i class="fas fa-eye me-2"></i> Preview Report
                    </button>
                    
                    <button type="submit" name="action" value="export" class="btn-CareSuite">
                        <i class="fas fa-download me-2"></i> Export Report
                    </button>
                </div>
            </form>
        </div>

        <!-- Report Preview Section -->
        <%
            if ("GET".equals(request.getMethod())) {
                String action = request.getParameter("action");
                if ("preview".equals(action)) {
        %>
        <div class="report-preview">
            <h3 class="form-title"><i class="fas fa-eye"></i> Report Preview</h3>
            
            <%
                Connection conn = null;
                PreparedStatement pstmt = null;
                ResultSet rs = null;
                
                try {
                    conn = DBConnection.getConnection();
                    
                    StringBuilder query = new StringBuilder();
                    String reportTitle = "";
                    
                    switch(reportType) {
                        case "hospitals":
                            reportTitle = "Hospitals Report";
                            query.append("SELECT h.id, h.name, h.location, h.organisation_type, ");
                            query.append("h.verification_status, h.created_at, u.email as admin_email ");
                            query.append("FROM hospitals h LEFT JOIN users u ON h.admin_id = u.id ");
                            query.append("WHERE 1=1 ");
                            
                            if (!startDate.isEmpty()) {
                                query.append("AND h.created_at >= ? ");
                            }
                            if (!endDate.isEmpty()) {
                                query.append("AND h.created_at <= ? ");
                            }
                            if (!status.isEmpty()) {
                                query.append("AND h.verification_status = ? ");
                            }
                            query.append("ORDER BY h.created_at DESC");
                            break;
                            
                        case "doctors":
                            reportTitle = "Doctors Report";
                            query.append("SELECT d.id, d.name, d.specialization, d.qualification,");
                            query.append("d.experience_years, d.consultation_fee, d.profile_status,");
                            query.append("h.name AS hospital_name, d.created_at");
                            query.append("FROM doctors d LEFT JOIN hospitals h ON d.hospital_id = h.id ");
                            query.append("WHERE 1=1 ");
                            
                            if (!startDate.isEmpty()) {
                                query.append("AND d.created_at >= ? ");
                            }
                            if (!endDate.isEmpty()) {
                                query.append("AND d.created_at <= ? ");
                            }
                            if (!status.isEmpty()) {
                                query.append("AND d.profile_status = ? ");
                            }
                            query.append("ORDER BY d.created_at DESC");
                            break;
                            
                        case "appointments":
                            reportTitle = "Appointments Report";
                            query.append("SELECT a.id, a.appointment_date, a.status, ");
                            query.append("d.full_name as doctor_name, p.full_name as patient_name, ");
                            query.append("h.name as hospital_name, d.consultation_fee ");
                            query.append("FROM appointments a ");
                            query.append("JOIN doctors d ON a.doctor_id = d.id ");
                            query.append("JOIN patients p ON a.patient_id = p.id ");
                            query.append("LEFT JOIN hospitals h ON d.hospital_id = h.id ");
                            query.append("WHERE 1=1 ");
                            
                            if (!startDate.isEmpty()) {
                                query.append("AND a.appointment_date >= ? ");
                            }
                            if (!endDate.isEmpty()) {
                                query.append("AND a.appointment_date <= ? ");
                            }
                            if (!status.isEmpty()) {
                                query.append("AND a.status = ? ");
                            }
                            query.append("ORDER BY a.appointment_date DESC");
                            break;
                    }
                    
                    pstmt = conn.prepareStatement(query.toString());
                    int paramIndex = 1;
                    
                    if (!startDate.isEmpty()) {
                        pstmt.setString(paramIndex++, startDate);
                    }
                    if (!endDate.isEmpty()) {
                        pstmt.setString(paramIndex++, endDate);
                    }
                    if (!status.isEmpty()) {
                        pstmt.setString(paramIndex++, status);
                    }
                    
                    rs = pstmt.executeQuery();
                    
                    if (rs.next()) {
            %>
            
            <div class="table-responsive">
                <h5 class="mb-3"><%= reportTitle %> - Preview (<%= new SimpleDateFormat("dd MMM yyyy").format(new java.util.Date()) %>)</h5>
                <table class="data-table">
                    <thead>
                        <tr>
                            <%
                                ResultSetMetaData metaData = rs.getMetaData();
                                int columnCount = metaData.getColumnCount();
                                
                                for (int i = 1; i <= columnCount; i++) {
                                    String columnName = metaData.getColumnName(i);
                                    String displayName = columnName.replace("_", " ").toUpperCase();
                            %>
                            <th><%= displayName %></th>
                            <%
                                }
                            %>
                        </tr>
                    </thead>
                    <tbody>
                        <%
                            do {
                        %>
                        <tr>
                            <%
                                for (int i = 1; i <= columnCount; i++) {
                                    Object value = rs.getObject(i);
                                    String displayValue = (value != null) ? value.toString() : "N/A";
                                    
                                    // Format dates
                                    if (value instanceof Timestamp) {
                                        displayValue = new SimpleDateFormat("dd/MM/yyyy HH:mm").format((Timestamp) value);
                                    } else if (value instanceof java.util.Date) {
                                        displayValue = new SimpleDateFormat("dd/MM/yyyy").format((java.util.Date) value);
                                    }
                            %>
                            <td><%= displayValue %></td>
                            <%
                                }
                            %>
                        </tr>
                        <%
                            } while (rs.next());
                        %>
                    </tbody>
                </table>
                <div class="mt-3 text-muted">
                    <small><i class="fas fa-info-circle"></i> Showing preview of first 50 records</small>
                </div>
            </div>
            
            <%
                    } else {
                        out.println("<div class='alert alert-info'>No data found for the selected filters.</div>");
                    }
                    
                } catch (Exception e) {
                    out.println("<div class='alert alert-danger'>Error: " + e.getMessage() + "</div>");
                } finally {
                    if (rs != null) try { rs.close(); } catch (Exception e) {}
                    if (pstmt != null) try { pstmt.close(); } catch (Exception e) {}
                    if (conn != null) try { conn.close(); } catch (Exception e) {}
                }
            %>
        </div>
        <%
                }
            }
        %>
    </main>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        // Set default dates
        document.addEventListener('DOMContentLoaded', function() {
            // Set end date to today
            const today = new Date().toISOString().split('T')[0];
            document.getElementById('endDate').value = today;
            
            // Set start date to 30 days ago
            const thirtyDaysAgo = new Date();
            thirtyDaysAgo.setDate(thirtyDaysAgo.getDate() - 30);
            const thirtyDaysAgoStr = thirtyDaysAgo.toISOString().split('T')[0];
            document.getElementById('startDate').value = thirtyDaysAgoStr;
            
            // Format button active state
            document.querySelectorAll('.format-btn').forEach(btn => {
                btn.addEventListener('click', function() {
                    document.querySelectorAll('.format-btn').forEach(b => b.classList.remove('active'));
                    this.classList.add('active');
                    this.querySelector('input').checked = true;
                });
            });
            
            // Report type change
            document.getElementById('reportType').addEventListener('change', function() {
                const statusSelect = document.getElementById('status');
                const selectedReport = this.value;
                
                // Update status options based on report type
                switch(selectedReport) {
                    case 'hospitals':
                        updateStatusOptions(['verified', 'pending', 'rejected']);
                        break;
                    case 'doctors':
                        updateStatusOptions(['approved', 'pending', 'rejected']);
                        break;
                    case 'appointments':
                        updateStatusOptions(['completed', 'confirmed', 'pending', 'cancelled']);
                        break;
                    default:
                        updateStatusOptions(['active', 'inactive']);
                }
            });
            
            function updateStatusOptions(options) {
                const statusSelect = document.getElementById('status');
                statusSelect.innerHTML = '<option value="">All Status</option>';
                
                options.forEach(option => {
                    const opt = document.createElement('option');
                    opt.value = option;
                    opt.textContent = option.charAt(0).toUpperCase() + option.slice(1);
                    statusSelect.appendChild(opt);
                });
            }
        });
        
        function printReport() {
            window.print();
        }
    </script>
</body>
</html>