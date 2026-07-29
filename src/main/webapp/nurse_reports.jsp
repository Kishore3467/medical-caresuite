<%@ page import="java.sql.*, java.util.*, java.text.*, java.io.*, javax.servlet.*" %>
<%@ page import="java.util.Base64" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Patient Documents - CareSuite</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/viewerjs/1.11.6/viewer.min.css">
    <style>
        :root {
            --primary: #2e7d32;
            --primary-light: #e8f5e9;
            --primary-dark: #1b5e20;
            --secondary: #4caf50;
            --accent: #8bc34a;
            --danger: #f44336;
            --warning: #ff9800;
            --light: #f8f9fa;
            --dark: #212529;
            --text: #333333;
            --text-muted: #6c757d;
            --border: #c8e6c9;
            --shadow: 0 4px 6px rgba(46, 125, 50, 0.07);
            --shadow-lg: 0 10px 15px rgba(46, 125, 50, 0.1);
            --radius: 12px;
            --transition: all 0.3s ease;
        }

        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        body {
            font-family: 'Segoe UI', system-ui, -apple-system, sans-serif;
            background: #f8fafc;
            color: var(--text);
            overflow-x: hidden;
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
            box-shadow: 3px 0 20px rgba(0, 0, 0, 0.1);
        }

        .sidebar-header {
            padding: 1.5rem;
            border-bottom: 1px solid rgba(255, 255, 255, 0.1);
            text-align: center;
        }

        .sidebar-brand {
            display: flex;
            align-items: center;
            gap: 10px;
            color: white;
            text-decoration: none;
            font-size: 1.5rem;
            font-weight: 700;
        }

        .sidebar-brand i {
            font-size: 2rem;
            color: #ff9800;
        }

        .nav-label {
            font-size: 0.75rem;
            text-transform: uppercase;
            letter-spacing: 1px;
            color: rgba(255, 255, 255, 0.6);
            padding: 1rem 1.5rem 0.5rem;
            font-weight: 600;
        }

        .nav-item {
            margin: 0.25rem 1rem;
        }

        .nav-link {
            color: rgba(255, 255, 255, 0.8);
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
            background: rgba(255, 255, 255, 0.1);
            color: white;
            transform: translateX(5px);
        }

        .nav-link i {
            width: 20px;
            text-align: center;
            font-size: 1.1rem;
        }

        /* Main Content */
        .main-content {
            margin-left: 250px;
            min-height: 100vh;
            transition: all 0.3s;
        }

        /* Top Navbar */
        .top-navbar {
            background: white;
            padding: 1rem 2rem;
            border-bottom: 1px solid var(--border);
            box-shadow: var(--shadow);
            position: sticky;
            top: 0;
            z-index: 999;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }

        .user-info {
            display: flex;
            align-items: center;
            gap: 15px;
        }

        .user-avatar {
            width: 40px;
            height: 40px;
            border-radius: 50%;
            background: linear-gradient(135deg, var(--primary), var(--primary-dark));
            color: white;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1.2rem;
        }

        /* Content Wrapper */
        .content-wrapper {
            padding: 2rem;
        }

        /* Header */
        .page-header {
            margin-bottom: 2rem;
        }

        .page-header h1 {
            font-size: 2.5rem;
            font-weight: 700;
            color: var(--primary-dark);
            margin-bottom: 0.5rem;
        }

        .page-header p {
            color: var(--text-muted);
            font-size: 1.1rem;
        }

        /* Stats Cards */
        .stats-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(240px, 1fr));
            gap: 1.5rem;
            margin-bottom: 2rem;
        }

        .stat-card {
            background: white;
            border-radius: var(--radius);
            padding: 1.5rem;
            box-shadow: var(--shadow);
            border-left: 4px solid var(--primary);
            transition: var(--transition);
            position: relative;
            overflow: hidden;
        }

        .stat-card:hover {
            transform: translateY(-5px);
            box-shadow: var(--shadow-lg);
        }

        .stat-card.total { border-left-color: #1a76d2; }
        .stat-card.today { border-left-color: #4caf50; }
        .stat-card.images { border-left-color: #ff9800; }
        .stat-card.prescriptions { border-left-color: #9c27b0; }

        .stat-icon {
            width: 50px;
            height: 50px;
            border-radius: 12px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1.5rem;
            margin-bottom: 1rem;
            background: rgba(26, 118, 210, 0.1);
            color: var(--primary);
        }

        .stat-card.total .stat-icon { background: rgba(26, 118, 210, 0.1); color: #1a76d2; }
        .stat-card.today .stat-icon { background: rgba(76, 175, 80, 0.1); color: #4caf50; }
        .stat-card.images .stat-icon { background: rgba(255, 152, 0, 0.1); color: #ff9800; }
        .stat-card.prescriptions .stat-icon { background: rgba(156, 39, 176, 0.1); color: #9c27b0; }

        .stat-number {
            font-size: 2rem;
            font-weight: 700;
            color: var(--dark);
            margin-bottom: 0.25rem;
        }

        .stat-label {
            font-size: 0.9rem;
            color: var(--text-muted);
            font-weight: 500;
        }

        /* Document Cards */
        .document-card {
            background: white;
            border-radius: var(--radius);
            padding: 1.5rem;
            margin-bottom: 1.5rem;
            box-shadow: var(--shadow);
            border: 1px solid var(--border);
            transition: var(--transition);
        }

        .document-card:hover {
            transform: translateY(-3px);
            box-shadow: var(--shadow-lg);
        }

        .patient-avatar {
            width: 60px;
            height: 60px;
            border-radius: 50%;
            background: linear-gradient(135deg, var(--primary), var(--primary-dark));
            color: white;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1.5rem;
            font-weight: bold;
        }

        /* File Preview */
        .file-preview {
            width: 100%;
            height: 180px;
            border-radius: 8px;
            overflow: hidden;
            background: var(--light);
            display: flex;
            align-items: center;
            justify-content: center;
            margin-bottom: 1rem;
            cursor: pointer;
            transition: var(--transition);
            border: 2px solid transparent;
        }

        .file-preview:hover {
            border-color: var(--primary);
            transform: scale(1.02);
        }

        .file-preview img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }

        .file-icon {
            font-size: 3rem;
            color: var(--primary);
        }

        .file-type-icon {
            position: absolute;
            top: 10px;
            right: 10px;
            background: white;
            border-radius: 50%;
            width: 30px;
            height: 30px;
            display: flex;
            align-items: center;
            justify-content: center;
            box-shadow: var(--shadow);
        }

        /* File Badges */
        .file-badge {
            padding: 0.25rem 0.75rem;
            border-radius: 20px;
            font-size: 0.75rem;
            font-weight: 600;
            margin-right: 0.5rem;
        }

        .badge-image { background: rgba(33, 150, 243, 0.15); color: #1a76d2; }
        .badge-pdf { background: rgba(244, 67, 54, 0.15); color: #d32f2f; }
        .badge-doc { background: rgba(76, 175, 80, 0.15); color: #2e7d32; }
        .badge-other { background: rgba(158, 158, 158, 0.15); color: #616161; }

        /* Action Buttons */
        .action-btns {
            display: flex;
            gap: 5px;
            flex-wrap: wrap;
        }

        .btn-action {
            padding: 0.5rem 1rem;
            border-radius: 6px;
            display: flex;
            align-items: center;
            gap: 5px;
            border: none;
            transition: all 0.2s;
            font-size: 0.85rem;
            font-weight: 500;
        }

        .btn-action:hover {
            transform: translateY(-2px);
        }

        .btn-view { background: rgba(26, 118, 210, 0.1); color: var(--primary); }
        .btn-view:hover { background: rgba(26, 118, 210, 0.2); }
        
        .btn-download { background: rgba(102, 187, 106, 0.1); color: var(--secondary); }
        .btn-download:hover { background: rgba(102, 187, 106, 0.2); }
        
        .btn-delete { background: rgba(244, 67, 54, 0.1); color: var(--danger); }
        .btn-delete:hover { background: rgba(244, 67, 54, 0.2); }

        /* Table */
        .data-table {
            background: white;
            border-radius: var(--radius);
            overflow: hidden;
            box-shadow: var(--shadow);
            margin-bottom: 2rem;
        }

        .data-table thead {
            background: linear-gradient(135deg, var(--primary), var(--primary-dark));
            color: white;
        }

        .data-table th {
            border: none;
            padding: 1rem 1.5rem;
            font-weight: 600;
            font-size: 0.9rem;
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }

        .data-table td {
            padding: 1rem 1.5rem;
            vertical-align: middle;
            border-color: var(--border);
        }

        .data-table tr:hover {
            background-color: rgba(26, 115, 232, 0.02);
        }

        /* Empty State */
        .empty-state {
            text-align: center;
            padding: 3rem 1rem;
            color: var(--text-muted);
        }

        .empty-state i {
            font-size: 4rem;
            margin-bottom: 1.5rem;
            opacity: 0.3;
        }

        .empty-state h4 {
            font-size: 1.5rem;
            margin-bottom: 0.5rem;
            color: var(--dark);
        }

        /* Modal */
        .modal-header-custom {
            background: linear-gradient(135deg, var(--primary), var(--primary-dark));
            color: white;
            border-radius: var(--radius) var(--radius) 0 0;
        }

        /* Image Viewer */
        .image-viewer-container {
            max-height: 70vh;
            overflow-y: auto;
        }

        .image-viewer-container img {
            max-width: 100%;
            height: auto;
            border-radius: 8px;
            box-shadow: var(--shadow-lg);
        }

        /* Upload Area */
        .upload-area {
            border: 2px dashed var(--primary);
            border-radius: var(--radius);
            padding: 2rem;
            text-align: center;
            background: var(--primary-light);
            cursor: pointer;
            transition: var(--transition);
            margin-bottom: 2rem;
        }

        .upload-area:hover {
            background: rgba(26, 118, 210, 0.1);
            border-color: var(--primary-dark);
        }

        .upload-area i {
            font-size: 3rem;
            color: var(--primary);
            margin-bottom: 1rem;
        }

        /* Responsive */
        @media (max-width: 768px) {
            .sidebar {
                transform: translateX(-100%);
                width: 280px;
            }
            
            .sidebar.active {
                transform: translateX(0);
            }
            
            .main-content {
                margin-left: 0;
            }
            
            .top-navbar {
                padding: 1rem;
            }
            
            .content-wrapper {
                padding: 1rem;
            }
            
            .stats-grid {
                grid-template-columns: 1fr;
            }
        }

        /* Custom Scrollbar */
        ::-webkit-scrollbar {
            width: 6px;
        }

        ::-webkit-scrollbar-track {
            background: #f1f1f1;
        }

        ::-webkit-scrollbar-thumb {
            background: var(--primary);
            border-radius: 3px;
        }

        ::-webkit-scrollbar-thumb:hover {
            background: var(--primary-dark);
        }

        /* Animation */
        @keyframes fadeIn {
            from { opacity: 0; transform: translateY(10px); }
            to { opacity: 1; transform: translateY(0); }
        }

        .fade-in {
            animation: fadeIn 0.5s ease-out;
        }

        /* Search and Filter */
        .search-filter {
            background: white;
            border-radius: var(--radius);
            padding: 1.5rem;
            margin-bottom: 2rem;
            box-shadow: var(--shadow);
        }
        
        .sidebar-brand i {
            color: #e63946;
        }
        
        /* File Types */
        .file-type-indicator {
            width: 24px;
            height: 24px;
            border-radius: 4px;
            display: flex;
            align-items: center;
            justify-content: center;
            margin-right: 8px;
        }
        
        .file-type-image { background: #2196f3; color: white; }
        .file-type-pdf { background: #f44336; color: white; }
        .file-type-doc { background: #4caf50; color: white; }
        .file-type-other { background: #9e9e9e; color: white; }

        /* Date range styling */
        .date-range-container {
            display: flex;
            gap: 1rem;
            align-items: center;
            flex-wrap: wrap;
        }
        .date-input-group {
            flex: 1;
            min-width: 150px;
        }
        .date-input-group label {
            font-size: 0.8rem;
            font-weight: 500;
            color: var(--text-muted);
            margin-bottom: 0.25rem;
            display: block;
        }
        .filter-actions {
            display: flex;
            gap: 0.5rem;
            align-items: flex-end;
        }
    </style>
</head>
<body>
<%
    // Validate nurse login
    if (session == null || session.getAttribute("user_id") == null || !"nurse".equals(session.getAttribute("role"))) {
        response.sendRedirect("login.jsp");
        return;
    }

    int userId = (int) session.getAttribute("user_id");
    Integer hospitalId = null;
    String nurseName = "";
    String hospitalName = "";
    String errorMessage = null;

    // Document stats
    int totalDocuments = 0;
    int todayDocuments = 0;
    int totalImages = 0;
    int totalPrescriptions = 0;

    Connection conn = null;
    PreparedStatement psNurse = null;
    PreparedStatement ps = null;
    ResultSet rsNurse = null;
    ResultSet rs = null;

    List<Map<String, Object>> documents = new ArrayList<>();
    SimpleDateFormat dateFormat = new SimpleDateFormat("yyyy-MM-dd");
    SimpleDateFormat displayFormat = new SimpleDateFormat("MMM dd, yyyy hh:mm a");

    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        conn = DriverManager.getConnection(
            "jdbc:mysql://findmyflat-db-poc.mysql.database.azure.com:3306/mediconnect" +
            "?useSSL=true&requireSSL=true&verifyServerCertificate=false&allowPublicKeyRetrieval=true",
            "fmfadmin",
            "@Azure#2025Db!"
        );

        // Get nurse info with hospital details
        psNurse = conn.prepareStatement(
            "SELECT n.id, n.name, n.hospital_id, h.name AS hospital_name " +
            "FROM nurses n " +
            "JOIN hospitals h ON n.hospital_id = h.id " +
            "WHERE n.user_id = ?"
        );
        psNurse.setInt(1, userId);
        rsNurse = psNurse.executeQuery();

        if (rsNurse.next()) {
            nurseName = rsNurse.getString("name");
            hospitalId = rsNurse.getInt("hospital_id");
            hospitalName = rsNurse.getString("hospital_name");
        }

        if (hospitalId != null) {
            // Get document statistics
            String today = dateFormat.format(new java.util.Date());
            
            // Count prescription images
            String imageStatsSql = 
                "SELECT " +
                "COUNT(*) AS total, " +
                "COUNT(CASE WHEN DATE(uploaded_at) = ? THEN 1 END) AS today_count " +
                "FROM prescription_images pi " +
                "JOIN appointments a ON pi.appointment_id = a.id " +
                "WHERE a.hospital_id = ?";
            
            ps = conn.prepareStatement(imageStatsSql);
            ps.setString(1, today);
            ps.setInt(2, hospitalId);
            rs = ps.executeQuery();

            if (rs.next()) {
                totalImages = rs.getInt("total");
                todayDocuments = rs.getInt("today_count");
            }
            rs.close();
            ps.close();

            // Count prescriptions
            String prescriptionStatsSql = 
                "SELECT COUNT(*) AS total FROM prescriptions WHERE hospital_id = ?";
            ps = conn.prepareStatement(prescriptionStatsSql);
            ps.setInt(1, hospitalId);
            rs = ps.executeQuery();
            if (rs.next()) {
                totalPrescriptions = rs.getInt("total");
            }
            rs.close();
            ps.close();

            totalDocuments = totalImages + totalPrescriptions;

            // Fetch document details with patient information
            // First get prescription images
            String imageSql = 
                "SELECT pi.id, pi.appointment_id, pi.image_name, pi.uploaded_at, " +
                "pt.name AS patient_name, pt.gender AS patient_gender, pt.age AS patient_age, " +
                "pt.contact AS patient_contact, pt.email AS patient_email, " +
                "d.name AS doctor_name, d.specialization, " +
                "a.appointment_date, a.appointment_time, " +
                "'image' AS document_type, pi.image_data AS image_data " +
                "FROM prescription_images pi " +
                "JOIN appointments a ON pi.appointment_id = a.id " +
                "JOIN patients pt ON a.patient_id = pt.id " +
                "JOIN doctors d ON a.doctor_id = d.id " +
                "WHERE a.hospital_id = ? " +
                "ORDER BY pi.uploaded_at DESC";

            ps = conn.prepareStatement(imageSql);
            ps.setInt(1, hospitalId);
            rs = ps.executeQuery();

            while (rs.next()) {
                Map<String, Object> document = new HashMap<>();
                document.put("id", rs.getInt("id"));
                document.put("appointment_id", rs.getInt("appointment_id"));
                document.put("document_name", rs.getString("image_name"));
                document.put("uploaded_at", rs.getTimestamp("uploaded_at"));
                document.put("document_type", "image");
                document.put("file_data", rs.getBytes("image_data"));
                
                // Get file extension
                String fileName = rs.getString("image_name");
                String fileExtension = "";
                if (fileName != null && fileName.contains(".")) {
                    fileExtension = fileName.substring(fileName.lastIndexOf(".") + 1).toLowerCase();
                }
                document.put("file_extension", fileExtension);
                
                
                document.put("patient_name", rs.getString("patient_name"));
                document.put("patient_gender", rs.getString("patient_gender"));
                document.put("patient_age", rs.getInt("patient_age"));
                document.put("patient_contact", rs.getString("patient_contact"));
                document.put("patient_email", rs.getString("patient_email"));
                
                document.put("doctor_name", rs.getString("doctor_name"));
                document.put("specialization", rs.getString("specialization"));
                document.put("appointment_date", rs.getDate("appointment_date"));
                document.put("appointment_time", rs.getTime("appointment_time"));
                
                documents.add(document);
            }
            rs.close();
            ps.close();

            // Also get prescriptions as documents
            String prescriptionSql =
                "SELECT p.id, p.appointment_id, p.created_at, " +
                "CONCAT('Prescription_', p.id, '.txt') AS document_name, " +
                "pt.name AS patient_name, pt.gender AS patient_gender, pt.age AS patient_age, " +
                "pt.contact AS patient_contact, pt.email AS patient_email, " +
                "d.name AS doctor_name, d.specialization, " +
                "a.appointment_date, a.appointment_time " +
                "FROM prescriptions p " +
                "JOIN appointments a ON p.appointment_id = a.id " +
                "JOIN patients pt ON a.patient_id = pt.id " +
                "JOIN doctors d ON a.doctor_id = d.id " +
                "WHERE a.hospital_id = ? " +
                "ORDER BY p.created_at DESC";

            ps = conn.prepareStatement(prescriptionSql);
            ps.setInt(1, hospitalId);
            rs = ps.executeQuery();

            while (rs.next()) {
                Map<String, Object> document = new HashMap<>();
                document.put("id", rs.getInt("id"));
                document.put("appointment_id", rs.getInt("appointment_id"));
                document.put("document_name", rs.getString("document_name"));
                document.put("uploaded_at", rs.getTimestamp("created_at"));
                document.put("document_type", "prescription");
                
                document.put("file_extension", "txt");
                
                
                document.put("patient_name", rs.getString("patient_name"));
                document.put("patient_gender", rs.getString("patient_gender"));
                document.put("patient_age", rs.getInt("patient_age"));
                document.put("patient_contact", rs.getString("patient_contact"));
                document.put("patient_email", rs.getString("patient_email"));
                
                document.put("doctor_name", rs.getString("doctor_name"));
                document.put("specialization", rs.getString("specialization"));
                document.put("appointment_date", rs.getDate("appointment_date"));
                document.put("appointment_time", rs.getTime("appointment_time"));
                
                documents.add(document);
            }
        }

    } catch (Exception e) {
        errorMessage = "Database Error: " + e.getMessage();
        e.printStackTrace();
    } finally {
        if (rsNurse != null) try { rsNurse.close(); } catch (Exception ignored) {}
        if (rs != null) try { rs.close(); } catch (Exception ignored) {}
        if (psNurse != null) try { psNurse.close(); } catch (Exception ignored) {}
        if (ps != null) try { ps.close(); } catch (Exception ignored) {}
        if (conn != null) try { conn.close(); } catch (Exception ignored) {}
    }
%>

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
                <a href="NurseDashboard.jsp" class="nav-link">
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
                <a href="nurse_reports.jsp" class="nav-link active">
                    <i class="fas fa-chart-line"></i>
                    <span>Reports</span>
                </a>
            </div>
            <div class="nav-item">
                <a href="nurse_profile.jsp" class="nav-link">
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
        <!-- Top Navbar -->
        <div class="top-navbar">
            <div class="d-flex align-items-center">
                <button class="btn btn-primary d-lg-none me-3" id="sidebarToggle">
                    <i class="fas fa-bars"></i>
                </button>
                <h5 class="mb-0">Patient Documents Management</h5>
            </div>
            
            <div class="user-info">
                <div class="d-flex flex-column text-end">
                    <span class="fw-bold"><%= nurseName %></span>
                    <span class="small text-muted"><%= hospitalName %></span>
                </div>
                <div class="user-avatar">
                    <i class="fas fa-user-tie"></i>
                </div>
            </div>
        </div>

        <!-- Content Wrapper -->
        <div class="content-wrapper fade-in">
            <!-- Page Header -->
            <div class="page-header">
                <h1>Patient Documents</h1>
                <p>View and manage all patient uploaded documents and medical records</p>
            </div>

            <!-- Error Message -->
            <% if (errorMessage != null) { %>
                <div class="alert alert-danger alert-dismissible fade show" role="alert">
                    <i class="fas fa-exclamation-triangle me-2"></i>
                    <%= errorMessage %>
                    <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                </div>
            <% } %>

            <!-- Enhanced Search and Filter with Date Range -->
            <div class="search-filter">
                <div class="row g-3">
                    <div class="col-md-4">
                        <label class="form-label fw-semibold">
                            <i class="fas fa-search me-1"></i> Search
                        </label>
                        <div class="input-group">
                            <span class="input-group-text bg-light border-end-0">
                                <i class="fas fa-search"></i>
                            </span>
                            <input type="text" class="form-control border-start-0" id="searchInput" 
                                   placeholder="Patient name, doctor, document name...">
                        </div>
                    </div>
                    <div class="col-md-3">
                        <label class="form-label fw-semibold">
                            <i class="fas fa-file-alt me-1"></i> Document Type
                        </label>
                        <select class="form-select" id="documentTypeFilter">
                            <option value="">All Types</option>
                            <option value="image">Medical Images</option>
                            <option value="prescription">Prescriptions</option>
                        </select>
                    </div>
                    <div class="col-md-5">
                        <label class="form-label fw-semibold">
                            <i class="fas fa-calendar-range me-1"></i> Date Range
                        </label>
                        <div class="date-range-group">
                            <input type="date" class="form-control" id="startDateFilter" placeholder="Start Date">
                            <span class="text-muted">to</span>
                            <input type="date" class="form-control" id="endDateFilter" placeholder="End Date">
                        </div>
                    </div>
                </div>
                
                <!-- Quick Filter Buttons -->
                <div class="row mt-3">
                    <div class="col-12">
                        <div class="d-flex flex-wrap gap-2 align-items-center">
                            <span class="text-muted small">Quick filters:</span>
                            <button class="btn btn-sm btn-outline-secondary quick-filter" data-days="1">
                                <i class="fas fa-calendar-day me-1"></i> Today
                            </button>
                            <button class="btn btn-sm btn-outline-secondary quick-filter" data-days="7">
                                <i class="fas fa-calendar-week me-1"></i> Last 7 days
                            </button>
                            <button class="btn btn-sm btn-outline-secondary quick-filter" data-days="30">
                                <i class="fas fa-calendar-alt me-1"></i> Last 30 days
                            </button>
                            <button class="btn btn-sm btn-outline-secondary quick-filter" data-days="90">
                                <i class="fas fa-chart-line me-1"></i> Last 90 days
                            </button>
                            <button class="btn btn-sm btn-outline-secondary" id="clearFiltersBtn">
                                <i class="fas fa-eraser me-1"></i> Clear All
                            </button>
                        </div>
                    </div>
                </div>
                
                <!-- Active Filters Display -->
                <div class="active-filters" id="activeFiltersContainer"></div>
            </div>

            <!-- Stats Cards -->
            <div class="stats-grid">
                <div class="stat-card total">
                    <div class="stat-icon">
                        <i class="fas fa-folder-open"></i>
                    </div>
                    <div class="stat-number"><%= totalDocuments %></div>
                    <div class="stat-label">Total Documents</div>
                </div>
                
                <div class="stat-card today">
                    <div class="stat-icon">
                        <i class="fas fa-calendar-day"></i>
                    </div>
                    <div class="stat-number"><%= todayDocuments %></div>
                    <div class="stat-label">Uploaded Today</div>
                </div>
                
                <div class="stat-card images">
                    <div class="stat-icon">
                        <i class="fas fa-images"></i>
                    </div>
                    <div class="stat-number"><%= totalImages %></div>
                    <div class="stat-label">Medical Images</div>
                </div>
                
                <div class="stat-card prescriptions">
                    <div class="stat-icon">
                        <i class="fas fa-prescription-bottle-alt"></i>
                    </div>
                    <div class="stat-number"><%= totalPrescriptions %></div>
                    <div class="stat-label">Prescriptions</div>
                </div>
            </div>

            <!-- View Toggle -->
            <div class="d-flex justify-content-between align-items-center mb-3">
                <div id="resultsCount" class="text-muted small"></div>
                <div class="btn-group" role="group">
                    <button type="button" class="btn btn-outline-primary active" id="tableViewBtn">
                        <i class="fas fa-table"></i> Table View
                    </button>
                    <button type="button" class="btn btn-outline-primary" id="gridViewBtn">
                        <i class="fas fa-th-large"></i> Grid View
                    </button>
                </div>
            </div>

            <!-- Documents Table -->
            <div class="data-table" id="tableView">
                <div class="table-responsive">
                    <table class="table table-hover">
                        <thead>
                            <tr>
                                <th>Document</th>
                                <th>Patient</th>
                                <th>Appointment</th>
                                <th>Type</th>
                                <th>Upload Date</th>
                                <th>Actions</th>
                            </tr>
                        </thead>
                        <tbody id="documentsTableBody">
                            <% if (documents.isEmpty()) { %>
                                <tr>
                                    <td colspan="6" class="text-center py-4">
                                        <div class="empty-state">
                                            <i class="fas fa-file-medical-alt"></i>
                                            <h4>No Documents Found</h4>
                                            <p>There are no patient documents in your hospital.</p>
                                        </div>
                                    </td>
                                </tr>
                            <% } else { 
                                for (Map<String, Object> document : documents) { 
                                    java.util.Date uploadedAt = (java.util.Date) document.get("uploaded_at");
                                    String formattedDate = displayFormat.format(uploadedAt);
                                    
                                    String patientName = (String) document.get("patient_name");
                                    String initials = patientName.substring(0, Math.min(2, patientName.length())).toUpperCase();
                                    
                                    String documentType = (String) document.get("document_type");
                                    String documentName = (String) document.get("document_name");
                                    String fileExtension = (String) document.get("file_extension");
                                    
                                    // Determine icon and badge based on file type
                                    String fileIcon = "fas fa-file";
                                    String badgeClass = "badge-other";
                                    String typeIcon = "fas fa-question-circle";
                                    String fileTypeClass = "file-type-other";
                                    
                                    if ("image".equals(documentType)) {
                                        fileIcon = "fas fa-image";
                                        badgeClass = "badge-image";
                                        typeIcon = "fas fa-camera";
                                        fileTypeClass = "file-type-image";
                                    } else if ("prescription".equals(documentType)) {
                                        fileIcon = "fas fa-prescription";
                                        badgeClass = "badge-pdf";
                                        typeIcon = "fas fa-file-medical";
                                        fileTypeClass = "file-type-pdf";
                                    }
                                    
                                    // Get file size or content length
                                    String fileSize = "N/A";
                                    if ("image".equals(documentType)) {
                                        byte[] fileData = (byte[]) document.get("file_data");
                                        if (fileData != null) {
                                            double sizeInKB = fileData.length / 1024.0;
                                            fileSize = String.format("%.1f KB", sizeInKB);
                                        }
                                    }
                                %>
                                <tr class="document-row" 
                                    data-patient="<%= patientName.toLowerCase() %>"
                                    data-doctor="<%= ((String)document.get("doctor_name")).toLowerCase() %>"
                                    data-docname="<%= documentName.toLowerCase() %>"
                                    data-doctype="<%= documentType %>"
                                    data-date="<%= dateFormat.format(uploadedAt) %>"
                                    data-id="<%= document.get("id") %>">
                                    <td>
                                        <div class="d-flex align-items-center gap-2">
                                            <div class="file-type-indicator <%= fileTypeClass %>">
                                                <i class="<%= typeIcon %> fa-sm"></i>
                                            </div>
                                            <div>
                                                <div class="fw-bold"><%= documentName %></div>
                                                <div class="small text-muted">
                                                    <span class="<%= badgeClass %> file-badge">
                                                        <%= documentType.toUpperCase() %>
                                                    </span>
                                                    <% if (fileSize != null && !"N/A".equals(fileSize)) { %>
                                                    <span class="text-muted"><%= fileSize %></span>
                                                    <% } %>
                                                </div>
                                            </div>
                                        </div>
                                    </td>
                                    <td>
                                        <div class="d-flex align-items-center gap-2">
                                            <div class="patient-avatar">
                                                <%= initials %>
                                            </div>
                                            <div>
                                                <div class="fw-bold"><%= patientName %></div>
                                                <div class="small text-muted">
                                                    <%= document.get("patient_age") %> yrs • 
                                                    <%= document.get("patient_gender") %>
                                                </div>
                                            </div>
                                        </div>
                                    </td>
                                    <td>
                                        <div class="fw-bold">Appt #<%= document.get("appointment_id") %></div>
                                        <div class="small text-muted">
                                            <%= document.get("appointment_date") %>
                                            <% if (document.get("appointment_time") != null) { %>
                                            at <%= document.get("appointment_time") %>
                                            <% } %>
                                        </div>
                                        <div class="small text-muted">Dr. <%= document.get("doctor_name") %></div>
                                    </td>
                                    <td>
                                        <span class="<%= badgeClass %> file-badge">
                                            <i class="<%= fileIcon %> me-1"></i>
                                            <%= documentType.toUpperCase() %>
                                        </span>
                                        <div class="small text-muted mt-1"><%= fileExtension %></div>
                                    </td>
                                    <td>
                                        <div><%= formattedDate %></div>
                                        <div class="small text-muted">
                                            <%= new SimpleDateFormat("hh:mm a").format(uploadedAt) %>
                                        </div>
                                    </td>
                                    <td>
                                        <div class="action-btns">
                                            <button class="btn-action btn-view" 
                                                    onclick="viewDocument(<%= document.get("id") %>, '<%= documentType %>')">
                                                <i class="fas fa-eye"></i> View
                                            </button>
                                            <button class="btn-action btn-download" 
                                                    onclick="downloadDocument(<%= document.get("id") %>, '<%= documentType %>', '<%= documentName %>')">
                                                <i class="fas fa-download"></i> Download
                                            </button>
                                        </div>
                                    </td>
                                </tr>
                                <% } 
                            } %>
                        </tbody>
                    </table>
                </div>
            </div>

            <!-- Documents Grid View -->
            <div class="row g-4" id="documentsGridView" style="display: none;">
                <% for (Map<String, Object> document : documents) { 
                    java.util.Date uploadedAt = (java.util.Date) document.get("uploaded_at");
                    String formattedDate = displayFormat.format(uploadedAt);
                    
                    String patientName = (String) document.get("patient_name");
                    String initials = patientName.substring(0, Math.min(2, patientName.length())).toUpperCase();
                    
                    String documentType = (String) document.get("document_type");
                    String documentName = (String) document.get("document_name");
                    String fileExtension = (String) document.get("file_extension");
                    
                    // Determine icon and badge based on file type
                    String fileIcon = "fas fa-file";
                    String badgeClass = "badge-other";
                    String fileTypeClass = "file-type-other";
                    String previewContent = "";
                    
                    if ("image".equals(documentType)) {
                        fileIcon = "fas fa-image";
                        badgeClass = "badge-image";
                        fileTypeClass = "file-type-image";
                        // Create a data URL for the image preview
                        byte[] fileData = (byte[]) document.get("file_data");
                        if (fileData != null && fileData.length > 0) {
                            String base64Image = Base64.getEncoder().encodeToString(fileData);
                            previewContent = "data:image/jpeg;base64," + base64Image;
                        }
                    } else if ("prescription".equals(documentType)) {
                        fileIcon = "fas fa-prescription";
                        badgeClass = "badge-pdf";
                        fileTypeClass = "file-type-pdf";
                    }
                %>
                <div class="col-xl-3 col-lg-4 col-md-6 document-card-item" 
                     data-patient="<%= patientName.toLowerCase() %>"
                     data-doctor="<%= ((String)document.get("doctor_name")).toLowerCase() %>"
                     data-docname="<%= documentName.toLowerCase() %>"
                     data-doctype="<%= documentType %>"
                     data-date="<%= dateFormat.format(uploadedAt) %>"
                     data-id="<%= document.get("id") %>">
                    <div class="document-card">
                        <!-- Document Preview -->
                        <div class="file-preview" onclick="viewDocument(<%= document.get("id") %>, '<%= documentType %>')">
                            <% if ("image".equals(documentType) && previewContent.length() > 0) { %>
                                <img src="<%= previewContent %>" alt="<%= documentName %>" 
                                     class="document-image" data-id="<%= document.get("id") %>">
                            <% } else { %>
                                <div class="text-center">
                                    <i class="<%= fileIcon %> file-icon"></i>
                                    <div class="mt-2">
                                        <span class="<%= badgeClass %> file-badge">
                                            <%= fileExtension.toUpperCase() %>
                                        </span>
                                    </div>
                                </div>
                            <% } %>
                            <div class="file-type-icon <%= fileTypeClass %>">
                                <i class="<%= fileIcon %> fa-sm"></i>
                            </div>
                        </div>
                        
                        <!-- Document Info -->
                        <h6 class="mb-2 text-truncate" title="<%= documentName %>">
                            <i class="<%= fileIcon %> me-2"></i><%= documentName %>
                        </h6>
                        
                        <div class="mb-3">
                            <div class="small text-muted mb-1">Patient:</div>
                            <div class="fw-bold"><%= patientName %></div>
                            <div class="small text-muted">
                                <%= document.get("patient_age") %> yrs • <%= document.get("patient_gender") %>
                            </div>
                        </div>
                        
                        <div class="mb-3">
                            <div class="small text-muted mb-1">Appointment:</div>
                            <div class="fw-bold">#<%= document.get("appointment_id") %></div>
                            <div class="small text-muted">
                                <%= document.get("appointment_date") %>
                                <% if (document.get("appointment_time") != null) { %>
                                • <%= document.get("appointment_time") %>
                                <% } %>
                            </div>
                            <div class="small text-muted">Dr. <%= document.get("doctor_name") %></div>
                        </div>
                        
                        <div class="d-flex justify-content-between align-items-center mb-3">
                            <span class="<%= badgeClass %> file-badge">
                                <%= documentType.toUpperCase() %>
                            </span>
                            <div class="small text-muted">
                                <i class="fas fa-calendar me-1"></i>
                                <%= new SimpleDateFormat("MMM dd, yyyy").format(uploadedAt) %>
                            </div>
                        </div>
                        
                        <!-- Action Buttons -->
                        <div class="action-btns">
                            <button class="btn-action btn-view" 
                                    onclick="viewDocument(<%= document.get("id") %>, '<%= documentType %>')">
                                <i class="fas fa-eye"></i> View
                            </button>
                            <button class="btn-action btn-download" 
                                    onclick="downloadDocument(<%= document.get("id") %>, '<%= documentType %>', '<%= documentName %>')">
                                <i class="fas fa-download"></i> Download
                            </button>
                        </div>
                    </div>
                </div>
                <% } %>
            </div>
        </div>
    </div>

    <!-- Document View Modal -->
    <div class="modal fade" id="documentViewModal" tabindex="-1">
        <div class="modal-dialog modal-xl">
            <div class="modal-content">
                <div class="modal-header modal-header-custom">
                    <h5 class="modal-title">
                        <i class="fas fa-file-medical-alt me-2"></i>Document Viewer
                    </h5>
                    <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
                </div>
                <div class="modal-body" id="documentModalContent">
                    <!-- Content will be loaded here -->
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">
                        <i class="fas fa-times me-1"></i> Close
                    </button>
                    <button type="button" class="btn btn-primary" id="downloadModalBtn">
                        <i class="fas fa-download me-1"></i> Download
                    </button>
                </div>
            </div>
        </div>
    </div>

    <!-- Add ViewerJS for image viewing -->
    <script src="https://cdnjs.cloudflare.com/ajax/libs/viewerjs/1.11.6/viewer.min.js"></script>
    <script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/js/bootstrap.bundle.min.js"></script>
    
    <script>
        // Sidebar toggle for mobile
        document.getElementById('sidebarToggle').addEventListener('click', function() {
            document.querySelector('.sidebar').classList.toggle('active');
        });

        // View toggle between table and grid view
        document.getElementById('tableViewBtn').addEventListener('click', function() {
            this.classList.add('active');
            document.getElementById('gridViewBtn').classList.remove('active');
            document.getElementById('tableView').style.display = 'block';
            document.getElementById('documentsGridView').style.display = 'none';
        });

        document.getElementById('gridViewBtn').addEventListener('click', function() {
            this.classList.add('active');
            document.getElementById('tableViewBtn').classList.remove('active');
            document.getElementById('tableView').style.display = 'none';
            document.getElementById('documentsGridView').style.display = 'flex';
        });

        // Show toast notification
        function showToast(message, type) {
            // Default type to 'info' if not provided
            if (!type) type = 'info';
            
            const existingToast = document.querySelector('.toast-notification');
            if (existingToast) existingToast.remove();
            
            // Determine icon based on type
            let iconClass = 'fa-info-circle';
            if (type === 'success') iconClass = 'fa-check-circle';
            else if (type === 'error') iconClass = 'fa-exclamation-circle';
            
            const toast = document.createElement('div');
            toast.className = 'toast-notification ' + type;
            toast.innerHTML = `
                <div class="toast-body">
                    <i class="fas ` + iconClass + ` me-2"></i>
                    <span>` + message + `</span>
                    <button class="btn-close ms-auto" onclick="this.closest('.toast-notification').remove()"></button>
                </div>
            `;
            document.body.appendChild(toast);
            setTimeout(function() { if(toast) toast.remove(); }, 4000);
        }

        // Enhanced filtering logic with date range
        let currentFilters = {
            searchTerm: '',
            docType: '',
            startDate: '',
            endDate: ''
        };
        
        function updateActiveFiltersDisplay() {
            const container = document.getElementById('activeFiltersContainer');
            container.innerHTML = '';
            
            if (currentFilters.searchTerm) {
                addFilterBadge('Search: ' + currentFilters.searchTerm, 'search');
            }
            if (currentFilters.docType) {
                let typeLabel = currentFilters.docType === 'image' ? 'Medical Images' : 'Prescriptions';
                addFilterBadge('Type: ' + typeLabel, 'docType');
            }
            if (currentFilters.startDate) {
                addFilterBadge('From: ' + currentFilters.startDate, 'startDate');
            }
            if (currentFilters.endDate) {
                addFilterBadge('To: ' + currentFilters.endDate, 'endDate');
            }
            
            if (container.innerHTML === '') {
                container.innerHTML = '<span class="text-muted small">No active filters</span>';
            }
        }
        
        function addFilterBadge(text, filterKey) {
            const container = document.getElementById('activeFiltersContainer');
            const badge = document.createElement('div');
            badge.className = 'filter-badge';
            badge.innerHTML = `
                <i class="fas fa-filter"></i>
                <span>` + text + `</span>
                <i class="fas fa-times remove-filter" data-filter="` + filterKey + `"></i>
            `;
            container.appendChild(badge);
        }
        
        function removeFilter(filterKey) {
            switch(filterKey) {
                case 'search':
                    currentFilters.searchTerm = '';
                    document.getElementById('searchInput').value = '';
                    break;
                case 'docType':
                    currentFilters.docType = '';
                    document.getElementById('documentTypeFilter').value = '';
                    break;
                case 'startDate':
                    currentFilters.startDate = '';
                    document.getElementById('startDateFilter').value = '';
                    break;
                case 'endDate':
                    currentFilters.endDate = '';
                    document.getElementById('endDateFilter').value = '';
                    break;
            }
            filterDocuments();
        }
        
        // Event delegation for remove filter clicks
        document.getElementById('activeFiltersContainer').addEventListener('click', function(e) {
            const removeBtn = e.target.closest('.remove-filter');
            if (removeBtn) {
                const filterKey = removeBtn.getAttribute('data-filter');
                removeFilter(filterKey);
            }
        });
        
        function filterDocuments() {
            // Update current filters from input values
            currentFilters.searchTerm = document.getElementById('searchInput').value.toLowerCase();
            currentFilters.docType = document.getElementById('documentTypeFilter').value;
            currentFilters.startDate = document.getElementById('startDateFilter').value;
            currentFilters.endDate = document.getElementById('endDateFilter').value;
            
            updateActiveFiltersDisplay();
            
            let visibleCount = 0;
            
            // Filter table rows
            const rows = document.querySelectorAll('.document-row');
            rows.forEach(row => {
                const patient = row.getAttribute('data-patient') || '';
                const doctor = row.getAttribute('data-doctor') || '';
                const docName = row.getAttribute('data-docname') || '';
                const docType = row.getAttribute('data-doctype') || '';
                const date = row.getAttribute('data-date') || '';
                
                // Search matching (patient, doctor, or document name)
                let searchMatch = !currentFilters.searchTerm || 
                    patient.indexOf(currentFilters.searchTerm) !== -1 ||
                    doctor.indexOf(currentFilters.searchTerm) !== -1 ||
                    docName.indexOf(currentFilters.searchTerm) !== -1;
                
                // Document type matching
                let typeMatch = !currentFilters.docType || docType === currentFilters.docType;
                
                // Date range matching
                let dateMatch = true;
                if (currentFilters.startDate && date < currentFilters.startDate) {
                    dateMatch = false;
                }
                if (currentFilters.endDate && date > currentFilters.endDate) {
                    dateMatch = false;
                }
                
                const isVisible = dateMatch && typeMatch && searchMatch;
                row.style.display = isVisible ? '' : 'none';
                if (isVisible) visibleCount++;
            });
            
            // Filter grid items
            const cards = document.querySelectorAll('.document-card-item');
            cards.forEach(card => {
                const patient = card.getAttribute('data-patient') || '';
                const doctor = card.getAttribute('data-doctor') || '';
                const docName = card.getAttribute('data-docname') || '';
                const docType = card.getAttribute('data-doctype') || '';
                const date = card.getAttribute('data-date') || '';
                
                let searchMatch = !currentFilters.searchTerm || 
                    patient.indexOf(currentFilters.searchTerm) !== -1 ||
                    doctor.indexOf(currentFilters.searchTerm) !== -1 ||
                    docName.indexOf(currentFilters.searchTerm) !== -1;
                
                let typeMatch = !currentFilters.docType || docType === currentFilters.docType;
                
                let dateMatch = true;
                if (currentFilters.startDate && date < currentFilters.startDate) {
                    dateMatch = false;
                }
                if (currentFilters.endDate && date > currentFilters.endDate) {
                    dateMatch = false;
                }
                
                card.style.display = dateMatch && typeMatch && searchMatch ? '' : 'none';
            });
            
            // Update results count
            const resultsCountSpan = document.getElementById('resultsCount');
            if (resultsCountSpan) {
                const totalItems = rows.length;
                resultsCountSpan.innerHTML = '<i class="fas fa-file-alt me-1"></i>Showing ' + visibleCount + ' of ' + totalItems + ' documents';
            }
            
            // Show/hide empty state
            const tableViewBody = document.getElementById('documentsTableBody');
            
            if (visibleCount === 0 && rows.length > 0) {
                if (!tableViewBody.querySelector('.empty-state-row')) {
                    const emptyRow = document.createElement('tr');
                    emptyRow.className = 'empty-state-row';
                    emptyRow.innerHTML = `
                        <td colspan="6" class="text-center py-4">
                            <div class="empty-state">
                                <i class="fas fa-filter"></i>
                                <h4>No Matching Documents</h4>
                                <p>Try adjusting your search or filter criteria</p>
                                <button class="btn btn-primary btn-sm" id="clearAllFiltersBtn">
                                    <i class="fas fa-eraser me-1"></i> Clear Filters
                                </button>
                            </div>
                          </td>
                    `;
                    tableViewBody.appendChild(emptyRow);
                    const clearBtn = document.getElementById('clearAllFiltersBtn');
                    if (clearBtn) clearBtn.addEventListener('click', clearAllFilters);
                }
            } else {
                const emptyRow = tableViewBody.querySelector('.empty-state-row');
                if (emptyRow) emptyRow.remove();
            }
        }
        
        function clearAllFilters() {
            currentFilters = {
                searchTerm: '',
                docType: '',
                startDate: '',
                endDate: ''
            };
            document.getElementById('searchInput').value = '';
            document.getElementById('documentTypeFilter').value = '';
            document.getElementById('startDateFilter').value = '';
            document.getElementById('endDateFilter').value = '';
            filterDocuments();
        }
        
        // Quick filter functionality
        function setDateRangeFromDays(days) {
            const endDate = new Date();
            const startDate = new Date();
            startDate.setDate(endDate.getDate() - days + 1);
            
            document.getElementById('startDateFilter').value = startDate.toISOString().split('T')[0];
            document.getElementById('endDateFilter').value = endDate.toISOString().split('T')[0];
            
            currentFilters.startDate = document.getElementById('startDateFilter').value;
            currentFilters.endDate = document.getElementById('endDateFilter').value;
            filterDocuments();
        }
        
        // Attach quick filter event listeners
        document.querySelectorAll('.quick-filter').forEach(btn => {
            btn.addEventListener('click', function() {
                const days = parseInt(this.getAttribute('data-days'));
                if (days === 1) {
                    const today = new Date().toISOString().split('T')[0];
                    document.getElementById('startDateFilter').value = today;
                    document.getElementById('endDateFilter').value = today;
                    currentFilters.startDate = today;
                    currentFilters.endDate = today;
                    filterDocuments();
                } else {
                    setDateRangeFromDays(days);
                }
            });
        });
        
        document.getElementById('clearFiltersBtn').addEventListener('click', clearAllFilters);
        
        // Attach filter event listeners
        document.getElementById('searchInput').addEventListener('input', filterDocuments);
        document.getElementById('documentTypeFilter').addEventListener('change', filterDocuments);
        document.getElementById('startDateFilter').addEventListener('change', filterDocuments);
        document.getElementById('endDateFilter').addEventListener('change', filterDocuments);
        
        // View Document
        function viewDocument(id, type) {
            var modalContent = document.getElementById('documentModalContent');
            modalContent.innerHTML = `
                <div class="text-center py-5">
                    <div class="spinner-border text-primary" role="status">
                        <span class="visually-hidden">Loading...</span>
                    </div>
                    <p class="mt-3">Loading document...</p>
                </div>
            `;
            
            const modal = new bootstrap.Modal(document.getElementById('documentViewModal'));
            modal.show();
            
            // Set download button onclick
            document.getElementById('downloadModalBtn').onclick = function() {
                downloadDocument(id, type, 'document');
            };
            
            // AJAX call to get document
            $.ajax({
                url: 'viewDocument.jsp',
                type: 'POST',
                data: { 
                    document_id: id,
                    document_type: type
                },
                success: function(response) {
                    document.getElementById('documentModalContent').innerHTML = response;
                    
                    if (type === 'image') {
                        const viewerElement = document.getElementById('imageViewer');
                        if (viewerElement) {
                            new Viewer(viewerElement, {
                                inline: false,
                                toolbar: {
                                    zoomIn: 1,
                                    zoomOut: 1,
                                    oneToOne: 1,
                                    reset: 1,
                                    prev: 1,
                                    play: 0,
                                    next: 1,
                                    rotateLeft: 1,
                                    rotateRight: 1,
                                    flipHorizontal: 1,
                                    flipVertical: 1,
                                },
                            });
                        }
                    }
                },
                error: function() {
                    document.getElementById('documentModalContent').innerHTML = `
                        <div class="alert alert-danger">
                            <i class="fas fa-exclamation-triangle me-2"></i>
                            Failed to load document. Please try again.
                        </div>
                    `;
                }
            });
        }

        // Download Document - AJAX based download without redirect
        // Download Document - Direct form submission approach (no servlet required)
function downloadDocument(id, type, filename) {
    // Create a form and submit it to download.jsp
    const form = document.createElement('form');
    form.method = 'POST';
    form.action = 'download_document.jsp';  // We'll create this JSP file
    form.style.display = 'none';
    
    const inputId = document.createElement('input');
    inputId.type = 'hidden';
    inputId.name = 'document_id';
    inputId.value = id;
    form.appendChild(inputId);
    
    const inputType = document.createElement('input');
    inputType.type = 'hidden';
    inputType.name = 'document_type';
    inputType.value = type;
    form.appendChild(inputType);
    
    const inputName = document.createElement('input');
    inputName.type = 'hidden';
    inputName.name = 'filename';
    inputName.value = filename;
    form.appendChild(inputName);
    
    document.body.appendChild(form);
    form.submit();
    document.body.removeChild(form);
    
    showToast('Download started: ' + filename, 'success');
}

        // Initialize image viewer for grid view images
        document.addEventListener('DOMContentLoaded', function() {
            const gridContainer = document.getElementById('documentsGridView');
            if (gridContainer) {
                const viewer = new Viewer(gridContainer, {
                    url: 'src',
                    title: false,
                    toolbar: {
                        zoomIn: 1,
                        zoomOut: 1,
                        oneToOne: 1,
                        reset: 1,
                        prev: 1,
                        play: 0,
                        next: 1,
                        rotateLeft: 1,
                        rotateRight: 1,
                        flipHorizontal: 1,
                        flipVertical: 1,
                    },
                });
            }
            
            // Initial filter call to set up results count and active filters
            filterDocuments();
        });
    </script>
</body>
</html>