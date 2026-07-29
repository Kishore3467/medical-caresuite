<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, java.util.*, java.text.SimpleDateFormat" %>
<%@ page import="java.util.Base64" %>

<%
    Integer labStaffId = (Integer) session.getAttribute("user_id");
    Integer labId = (Integer) session.getAttribute("lab_id");
    String role = (String) session.getAttribute("role");
    String name = (String) session.getAttribute("name");
    String labName = (String) session.getAttribute("lab_name");
    Integer hospitalId = (Integer) session.getAttribute("hospital_id");
    
    if (labStaffId == null || role == null || !"laboratory".equals(role)) {
        response.sendRedirect("login.jsp?error=unauthorized");
        return;
    }
    
    Connection conn = null;
    PreparedStatement pstmt = null;
    ResultSet rs = null;
    
    List<Map<String, Object>> allReportImages = new ArrayList<>();
    int totalReports = 0;
    int totalPatients = 0;
    int todayReports = 0;
    
    int currentPage = 1;
    int limit = 20;
   

    
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        conn = DriverManager.getConnection(
            "jdbc:mysql://findmyflat-db-poc.mysql.database.azure.com:3306/mediconnect?useSSL=true&requireSSL=true&verifyServerCertificate=false&allowPublicKeyRetrieval=true", 
            "fmfadmin", 
            "@Azure#2025Db!"
        );
        
        // Get lab info
        String labQuery = "SELECT l.id AS lab_id, l.name AS lab_name, h.name AS hospital_name " +
                         "FROM laboratories l " +
                         "JOIN hospitals h ON l.hospital_id = h.id " +
                         "WHERE l.hospital_id = ? AND l.id = ?";
        pstmt = conn.prepareStatement(labQuery);
        pstmt.setInt(1, hospitalId);
        pstmt.setInt(2, labId);
        rs = pstmt.executeQuery();
        
        if (rs.next()) {
            labId = rs.getInt("lab_id");
            labName = rs.getString("lab_name");
            session.setAttribute("lab_name", labName);
            session.setAttribute("hospital_name", rs.getString("hospital_name"));
        }
        rs.close();
        pstmt.close();
        
        if (labId != null) {
            // Get statistics
            String statsQuery = "SELECT " +
                               "(SELECT COUNT(DISTINCT lri.id) FROM lab_report_images lri " +
                               "JOIN lab_requests lr ON lri.lab_request_id = lr.id " +
                               "WHERE lr.lab_id = ?) as total_reports, " +
                               "(SELECT COUNT(DISTINCT lr.patient_id) FROM lab_report_images lri " +
                               "JOIN lab_requests lr ON lri.lab_request_id = lr.id " +
                               "WHERE lr.lab_id = ?) as total_patients, " +
                               "(SELECT COUNT(DISTINCT lri.id) FROM lab_report_images lri " +
                               "JOIN lab_requests lr ON lri.lab_request_id = lr.id " +
                               "WHERE lr.lab_id = ? AND DATE(lri.uploaded_at) = CURDATE()) as today_reports";
            
            pstmt = conn.prepareStatement(statsQuery);
            pstmt.setInt(1, labId);
            pstmt.setInt(2, labId);
            pstmt.setInt(3, labId);
            rs = pstmt.executeQuery();
            
            if (rs.next()) {
                totalReports = rs.getInt("total_reports");
                totalPatients = rs.getInt("total_patients");
                todayReports = rs.getInt("today_reports");
            }
            rs.close();
            pstmt.close();
            
            // Get all report images for this lab with pagination
            

String pageParam = request.getParameter("page");
if (pageParam != null && !pageParam.isEmpty()) {
    try {
        currentPage = Integer.parseInt(pageParam);
        if (currentPage < 1) currentPage = 1;
    } catch (NumberFormatException e) {
        currentPage = 1;
    }
}

int offset = (currentPage - 1) * limit;


            
				String imageQuery =
			"SELECT " +
			"    lri.id, " +
			"    lri.image_name, " +
			"    lri.uploaded_at, " +
			"    DATE_FORMAT(lri.uploaded_at, '%b %d, %Y %h:%i %p') AS formatted_date, " +
			"    ls.name AS uploaded_by_name, " +
			"    lr.request_id, " +
			"    lr.id AS lab_request_id, " +
			"    p.name AS patient_name, " +
			"    p.id AS patient_id, " +
			"    lr.status AS request_status " +
			"FROM lab_report_images lri " +
			"JOIN lab_requests lr ON lri.lab_request_id = lr.id " +
			"LEFT JOIN lab_staff ls ON lri.uploaded_by = ls.user_id " +
			"JOIN patients p ON lr.patient_id = p.id " +
			"WHERE lr.lab_id = ? " +
			"ORDER BY lri.uploaded_at DESC " +
			"LIMIT ? OFFSET ?";

            
            pstmt = conn.prepareStatement(imageQuery);
            pstmt.setInt(1, labId);
            pstmt.setInt(2, limit);
            pstmt.setInt(3, offset);
            rs = pstmt.executeQuery();
            
            while (rs.next()) {
                Map<String, Object> image = new HashMap<>();
                image.put("id", rs.getInt("id"));
                image.put("image_name", rs.getString("image_name"));
                image.put("uploaded_by", rs.getString("uploaded_by_name"));
                image.put("uploaded_at", rs.getString("formatted_date"));
                image.put("request_id", rs.getString("request_id"));
                image.put("lab_request_id", rs.getInt("lab_request_id"));
                image.put("patient_name", rs.getString("patient_name"));
                image.put("patient_id", rs.getInt("patient_id"));
                image.put("request_status", rs.getString("request_status"));
                
                
                // Get image data for thumbnail
                String imageDataQuery = "SELECT image_data FROM lab_report_images WHERE id = ?";
                PreparedStatement imgStmt = conn.prepareStatement(imageDataQuery);
                imgStmt.setInt(1, rs.getInt("id"));
                ResultSet imgRs = imgStmt.executeQuery();
                
                if (imgRs.next()) {
                	String fileName = rs.getString("image_name");
                	

                	if (fileName != null && !fileName.toLowerCase().endsWith(".pdf")) {
                	    byte[] imageBytes = imgRs.getBytes("image_data");
                	    if (imageBytes != null && imageBytes.length > 0) {
                	        String base64Image = Base64.getEncoder().encodeToString(imageBytes);
                	        image.put("thumbnail", base64Image);
                	    }
                	} else {
                	    image.put("thumbnail", null); // PDF → no base64 thumbnail
                	}

                }
                imgRs.close();
                imgStmt.close();
                
                allReportImages.add(image);
            }
        }
        
    } catch (Exception e) {
        e.printStackTrace();
        request.setAttribute("error", "Database error: " + e.getMessage());
    } finally {
        try { if (rs != null) rs.close(); } catch (Exception e) {}
        try { if (pstmt != null) pstmt.close(); } catch (Exception e) {}
        try { if (conn != null) conn.close(); } catch (Exception e) {}
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Lab Reports Gallery | CareSuite</title>
    
    <!-- Bootstrap CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/css/bootstrap.min.css" rel="stylesheet">
    <!-- Font Awesome -->
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <!-- Lightbox CSS -->
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/lightbox2/2.11.3/css/lightbox.min.css">
    
    <style>
        :root {
    /* Primary Medical Green */
    --primary-color: #2e7d32;
    --primary-light: #4caf50;
    --primary-dark: #1b5e20;

    /* Secondary & Accent */
    --secondary-color: #26a69a;   /* Teal */
    --accent: #29b6f6;            /* Accent blue */

    /* Status Colors */
    --success: #4caf50;
    --warning: #ffc107;
    --danger: #f44336;
    --info: #29b6f6;

    /* Neutrals */
    --light: #f8f9fa;
    --dark-gray: #495057;
    --medium-gray: #e9ecef;
    --text-dark: #212529;
    --text-muted: #6c757d;
    --border: #e9ecef;

    /* Elevation (medical, green-tinted) */
    --shadow: 0 2px 10px rgba(46, 125, 50, 0.08);
    --shadow-lg: 0 4px 20px rgba(46, 125, 50, 0.12);

    /* UI Shape & Motion */
    --card-radius: 12px;
    --transition: all 0.3s ease;
}

        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        body {
            font-family: 'Inter', -apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif;
            background: linear-gradient(135deg, #f5f7fa 0%, #e4f2ff 100%);
            color: var(--text-dark);
            line-height: 1.6;
            min-height: 100vh;
        }

        /* Dashboard Layout */
        .dashboard-container {
            display: flex;
            min-height: 100vh;
        }

        /* Sidebar */
        .sidebar {
            width: 280px;
            background: linear-gradient(180deg, var(--primary-dark) 0%, var(--primary-color) 100%);
            color: white;
            padding: 2rem 0;
            position: fixed;
            height: 100vh;
            z-index: 1000;
            box-shadow: var(--shadow-lg);
            transition: var(--transition);
        }

        .sidebar-header {
            padding: 0 2rem 2rem;
            border-bottom: 1px solid rgba(255, 255, 255, 0.15);
        }

        .brand {
            display: flex;
            align-items: center;
            gap: 12px;
            font-weight: 700;
            font-size: 1.5rem;
        }

        .brand-icon {
            background: rgba(255, 255, 255, 0.25);
            width: 48px;
            height: 48px;
            border-radius: 12px;
            display: flex;
            align-items: center;
            justify-content: center;
            backdrop-filter: blur(10px);
        }

        .staff-profile {
            padding: 2rem;
            text-align: center;
            border-bottom: 1px solid rgba(255, 255, 255, 0.15);
        }

        .staff-avatar {
            width: 100px;
            height: 100px;
            border-radius: 50%;
            background: linear-gradient(135deg, rgba(255, 255, 255, 0.25), rgba(255, 255, 255, 0.15));
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 2.5rem;
            margin: 0 auto 1.5rem;
            border: 4px solid rgba(255, 255, 255, 0.3);
            backdrop-filter: blur(10px);
            box-shadow: 0 8px 32px rgba(0, 0, 0, 0.1);
        }

        .nav-menu {
            list-style: none;
            padding: 1rem 0;
        }

        .nav-item {
            margin-bottom: 0.5rem;
        }

        .nav-link {
            display: flex;
            align-items: center;
            gap: 15px;
            padding: 1rem 2rem;
            color: rgba(255, 255, 255, 0.9);
            text-decoration: none;
            border-radius: 12px;
            margin: 0 1rem;
            transition: var(--transition);
            position: relative;
            overflow: hidden;
        }

        .nav-link:hover {
            background: rgba(255, 255, 255, 0.15);
            color: white;
            transform: translateX(5px);
        }

        .nav-link.active {
            background: rgba(255, 255, 255, 0.2);
            color: white;
            box-shadow: 0 4px 12px rgba(0, 0, 0, 0.1);
        }

        .nav-link.active::before {
            content: '';
            position: absolute;
            left: 0;
            top: 0;
            height: 100%;
            width: 4px;
            background: white;
            border-radius: 0 4px 4px 0;
        }

        .nav-icon {
            width: 24px;
            text-align: center;
            font-size: 1.1rem;
        }

        /* Main Content */
        .main-content {
            flex: 1;
            margin-left: 280px;
            padding: 2rem;
            min-height: 100vh;
        }

        /* Top Header */
        .top-header {
            background: white;
            border-radius: var(--card-radius);
            padding: 1.5rem 2rem;
            margin-bottom: 2rem;
            box-shadow: var(--shadow-lg);
            display: flex;
            justify-content: space-between;
            align-items: center;
            flex-wrap: wrap;
            gap: 1rem;
            border-left: 6px solid var(--primary-color);
        }

        .welcome-section h1 {
            font-size: 1.875rem;
            font-weight: 700;
            color: var(--primary-dark);
            margin-bottom: 0.5rem;
        }

        .welcome-section p {
            color: var(--dark-gray);
            margin-bottom: 0;
            font-size: 1.1rem;
        }

        .header-actions {
            display: flex;
            gap: 1rem;
            align-items: center;
        }

        /* Stats Grid */
        .stats-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(240px, 1fr));
            gap: 1.5rem;
            margin-bottom: 2.5rem;
        }

        .stat-card {
            background: white;
            border-radius: var(--card-radius);
            padding: 1.75rem;
            box-shadow: var(--shadow);
            border-top: 6px solid;
            transition: var(--transition);
            height: 100%;
            position: relative;
            overflow: hidden;
        }

        .stat-card::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            height: 4px;
            background: linear-gradient(90deg, var(--primary-color), transparent);
        }

        .stat-card:hover {
            transform: translateY(-8px);
            box-shadow: var(--shadow-lg);
        }

        .stat-card.total { border-top-color: var(--primary-color); }
        .stat-card.patients { border-top-color: var(--secondary-color); }
        .stat-card.today { border-top-color: var(--warning); }

        .stat-icon {
            width: 56px;
            height: 56px;
            border-radius: 14px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1.5rem;
            margin-bottom: 1.25rem;
            transition: var(--transition);
        }

        .stat-card:hover .stat-icon {
            transform: scale(1.1);
        }

        .stat-card.total .stat-icon { background: var(--primary-light); color: var(--primary-color); }
        .stat-card.patients .stat-icon { background: #D1FAE5; color: var(--secondary-color); }
        .stat-card.today .stat-icon { background: #FEF3C7; color: var(--warning); }

        .stat-number {
            font-size: 2.25rem;
            font-weight: 800;
            margin-bottom: 0.5rem;
            color: var(--text-dark);
            font-family: 'Segoe UI', system-ui, -apple-system;
        }

        .stat-label {
            font-size: 0.875rem;
            color: var(--dark-gray);
            text-transform: uppercase;
            letter-spacing: 1px;
            font-weight: 600;
        }

        /* Gallery Container */
        .gallery-container {
            background: white;
            border-radius: var(--card-radius);
            padding: 2rem;
            box-shadow: var(--shadow-lg);
            margin-bottom: 2rem;
            min-height: 60vh;
        }

        /* Gallery Controls */
        .gallery-controls {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 2rem;
            flex-wrap: wrap;
            gap: 1rem;
        }

        .search-box {
            position: relative;
            max-width: 300px;
        }

        .search-box input {
            width: 100%;
            padding: 0.75rem 1rem 0.75rem 3rem;
            border: 2px solid var(--border);
            border-radius: 12px;
            font-size: 0.95rem;
            transition: var(--transition);
        }

        .search-box input:focus {
            outline: none;
            border-color: var(--primary-color);
            box-shadow: 0 0 0 3px rgba(16, 185, 129, 0.1);
        }

        .search-box i {
            position: absolute;
            left: 1rem;
            top: 50%;
            transform: translateY(-50%);
            color: var(--medium-gray);
        }

        .filter-buttons {
            display: flex;
            gap: 0.5rem;
        }

        .filter-btn {
            padding: 0.5rem 1rem;
            border: 2px solid var(--border);
            background: white;
            border-radius: 8px;
            font-size: 0.875rem;
            font-weight: 600;
            color: var(--text-muted);
            cursor: pointer;
            transition: var(--transition);
        }

        .filter-btn:hover, .filter-btn.active {
            background: var(--primary-color);
            color: white;
            border-color: var(--primary-color);
        }

        /* Image Grid */
        .image-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(280px, 1fr));
            gap: 1.5rem;
            margin-top: 2rem;
        }

        .image-card {
            background: var(--light);
            border-radius: var(--card-radius);
            overflow: hidden;
            box-shadow: var(--shadow);
            transition: var(--transition);
            border: 1px solid var(--border);
            height: 100%;
            display: flex;
            flex-direction: column;
        }

        .image-card:hover {
            transform: translateY(-5px);
            box-shadow: var(--shadow-lg);
        }

        .image-preview {
            height: 200px;
            background: #f8f9fa;
            display: flex;
            align-items: center;
            justify-content: center;
            overflow: hidden;
            position: relative;
        }

        .image-preview img {
            width: 100%;
            height: 100%;
            object-fit: cover;
            transition: transform 0.3s ease;
        }

        .image-preview:hover img {
            transform: scale(1.05);
        }

        .image-overlay {
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            bottom: 0;
            background: rgba(0, 0, 0, 0.7);
            display: flex;
            align-items: center;
            justify-content: center;
            opacity: 0;
            transition: opacity 0.3s ease;
            gap: 1rem;
        }

        .image-card:hover .image-overlay {
            opacity: 1;
        }

        .overlay-btn {
            background: white;
            border: none;
            width: 40px;
            height: 40px;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            color: var(--primary-color);
            text-decoration: none;
            transition: all 0.3s ease;
        }

        .overlay-btn:hover {
            background: var(--primary-color);
            color: white;
            transform: scale(1.1);
        }

        .image-info {
            padding: 1.25rem;
            flex-grow: 1;
            display: flex;
            flex-direction: column;
        }

        .image-name {
            font-weight: 600;
            color: var(--text-dark);
            margin-bottom: 0.5rem;
            word-break: break-word;
            font-size: 0.95rem;
        }

        .patient-info {
            display: flex;
            align-items: center;
            gap: 8px;
            margin-bottom: 0.75rem;
        }

        .patient-avatar {
            width: 32px;
            height: 32px;
            border-radius: 50%;
            background: var(--primary-light);
            display: flex;
            align-items: center;
            justify-content: center;
            color: var(--primary-color);
            font-weight: 600;
            font-size: 0.85rem;
        }

        .patient-details h6 {
            margin: 0;
            font-weight: 600;
            color: var(--text-dark);
            font-size: 0.9rem;
        }

        .patient-details small {
            color: var(--dark-gray);
            font-size: 0.8rem;
        }

        .request-info {
            background: #f8f9fa;
            padding: 0.5rem;
            border-radius: 6px;
            margin-bottom: 0.75rem;
            font-size: 0.8rem;
        }

        .image-meta {
            font-size: 0.75rem;
            color: #6c757d;
            margin-top: auto;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }

        .uploader-info {
            display: flex;
            align-items: center;
            gap: 6px;
        }

        .uploader-avatar {
            width: 24px;
            height: 24px;
            border-radius: 50%;
            background: var(--primary-light);
            display: flex;
            align-items: center;
            justify-content: center;
            color: var(--primary-color);
            font-weight: 600;
            font-size: 0.7rem;
        }

        /* Status Badge */
        .status-badge {
            display: inline-block;
            padding: 0.25rem 0.5rem;
            border-radius: 12px;
            font-size: 0.7rem;
            font-weight: 700;
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }
        
        .status-completed { background: #D1FAE5; color: #065F46; }
        .status-processing { background: #EDE9FE; color: #5B21B6; }
        .status-pending { background: #FEF3C7; color: #92400E; }

        /* Empty State */
        .empty-state {
            text-align: center;
            padding: 4rem 2rem;
            color: #6c757d;
        }

        .empty-state-icon {
            font-size: 4rem;
            color: #dee2e6;
            margin-bottom: 1.5rem;
        }

        /* Pagination */
        .pagination-container {
            display: flex;
            justify-content: center;
            margin-top: 2rem;
        }

        .page-btn {
            padding: 0.5rem 1rem;
            margin: 0 0.25rem;
            border: 1px solid var(--border);
            background: white;
            border-radius: 6px;
            color: var(--text-dark);
            cursor: pointer;
            transition: var(--transition);
        }

        .page-btn:hover {
            background: var(--primary-light);
            border-color: var(--primary-color);
        }

        .page-btn.active {
            background: var(--primary-color);
            color: white;
            border-color: var(--primary-color);
        }

        .page-btn:disabled {
            opacity: 0.5;
            cursor: not-allowed;
        }

        /* Modal Styles */
        .modal-lg {
            max-width: 90%;
        }

        .modal-image {
            max-width: 100%;
            max-height: 80vh;
            margin: 0 auto;
            display: block;
        }

        /* Button Styles */
        .btn {
            padding: 0.75rem 1.5rem;
            border-radius: 12px;
            font-weight: 600;
            border: none;
            transition: var(--transition);
            display: inline-flex;
            align-items: center;
            gap: 10px;
            font-size: 0.95rem;
        }

        .btn:hover {
            transform: translateY(-2px);
            box-shadow: 0 8px 15px rgba(0, 0, 0, 0.1);
        }

        .btn-primary {
            background: linear-gradient(135deg, var(--primary-color), var(--primary-dark));
            color: white;
            border: none;
        }

        .btn-primary:hover {
            background: linear-gradient(135deg, var(--primary-dark), #004080);
            color: white;
        }

        .btn-outline-secondary {
            border: 2px solid var(--border);
            color: var(--dark-gray);
            background: transparent;
        }

        .btn-outline-secondary:hover {
            background: var(--border);
            color: var(--text-dark);
            border-color: var(--border);
        }

        /* Responsive Design */
        @media (max-width: 768px) {
            .sidebar {
                width: 80px;
                padding: 1rem 0;
            }
            
            .sidebar .brand-text,
            .sidebar .nav-text,
            .sidebar .staff-profile {
                display: none;
            }
            
            .sidebar .brand-icon {
                width: 40px;
                height: 40px;
            }
            
            .main-content {
                margin-left: 80px;
                padding: 1rem;
            }
            
            .top-header {
                padding: 1.25rem 1.5rem;
            }
            
            .stats-grid {
                grid-template-columns: 1fr;
            }
            
            .image-grid {
                grid-template-columns: repeat(auto-fill, minmax(250px, 1fr));
            }
            
            .gallery-controls {
                flex-direction: column;
                align-items: stretch;
            }
            
            .search-box {
                max-width: 100%;
            }
        }

        @media (max-width: 576px) {
            .image-grid {
                grid-template-columns: 1fr;
            }
            
            .filter-buttons {
                flex-wrap: wrap;
            }
        }

        /* Custom Scrollbar */
        ::-webkit-scrollbar {
            width: 8px;
            height: 8px;
        }

        ::-webkit-scrollbar-track {
            background: #f1f1f1;
            border-radius: 4px;
        }

        ::-webkit-scrollbar-thumb {
            background: var(--primary-color);
            border-radius: 4px;
        }

        ::-webkit-scrollbar-thumb:hover {
            background: var(--primary-dark);
        }
    </style>
</head>
<body>
    <div class="dashboard-container">
        <!-- Sidebar -->
        <div class="sidebar">
            <div class="sidebar-header">
                <div class="brand">
                    <div class="brand-icon">
                        <i class="fas fa-flask"></i>
                    </div>
                    <span class="brand-text">CareSuite Lab</span>
                </div>
            </div>
            
            <div class="staff-profile">
                <div class="staff-avatar">
                    <i class="fas fa-user-md"></i>
                </div>
                <h6 class="mb-2 fw-bold"><%= name %></h6>
                <p class="small mb-0 opacity-90"><i class="fas fa-user-tag me-1"></i> Lab Technician</p>
                <p class="small mt-2 mb-0 opacity-75">
                    <i class="fas fa-flask me-1"></i> <%= labName != null ? labName : "Laboratory" %>
                </p>
            </div>
            
            <ul class="nav-menu">
                <li class="nav-item">
                    <a href="lab_dashboard.jsp" class="nav-link">
                        <i class="fas fa-tachometer-alt nav-icon"></i>
                        <span class="nav-text">Dashboard</span>
                    </a>
                </li>
                <li class="nav-item">
                    <a href="lab_testlist.jsp" class="nav-link">
                        <i class="fas fa-vial nav-icon"></i>
                        <span class="nav-text">Lab Tests</span>
                    </a>
                </li>
                <li class="nav-item">
                    <a href="lab_requests.jsp" class="nav-link">
                        <i class="fas fa-clipboard-list nav-icon"></i>
                        <span class="nav-text">Lab Requests</span>
                    </a>
                </li>
                
                <li class="nav-item">
                    <a href="lab_reports.jsp" class="nav-link active">
                        <i class="fas fa-chart-bar nav-icon"></i>
                        <span class="nav-text">Reports</span>
                    </a>
                </li>
                <li class="nav-item">
                    <a href="labstaff_profile.jsp" class="nav-link">
                        <i class="fas fa-user-circle nav-icon"></i>
                        <span class="nav-text">Profile</span>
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
            <!-- Top Header -->
            <div class="top-header">
                <div class="welcome-section">
                    <h1><i class="fas fa-images me-2 text-primary"></i>Lab Reports Gallery</h1>
                    <p><i class="fas fa-flask me-1"></i> All uploaded reports from <%= labName != null ? labName : "Laboratory" %></p>
                </div>
                <div class="header-actions">
                    <button class="btn btn-primary" onclick="refreshGallery()">
                        <i class="fas fa-sync-alt me-1"></i> Refresh
                    </button>
                    <a href="lab_dashboard.jsp" class="btn btn-outline-secondary">
                        <i class="fas fa-arrow-left me-1"></i> Back to Dashboard
                    </a>
                </div>
            </div>

            <!-- Error Alert -->
            <% if (request.getAttribute("error") != null) { %>
                <div class="alert alert-danger alert-dismissible fade show" role="alert">
                    <i class="fas fa-exclamation-triangle me-2"></i>
                    <%= request.getAttribute("error") %>
                    <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                </div>
            <% } %>

            <!-- Statistics Grid -->
            <div class="stats-grid">
                <div class="stat-card total">
                    <div class="stat-icon">
                        <i class="fas fa-file-medical-alt"></i>
                    </div>
                    <div class="stat-number"><%= totalReports %></div>
                    <div class="stat-label">Total Reports</div>
                    <small class="text-muted">All uploaded reports</small>
                </div>
                
                <div class="stat-card patients">
                    <div class="stat-icon">
                        <i class="fas fa-users"></i>
                    </div>
                    <div class="stat-number"><%= totalPatients %></div>
                    <div class="stat-label">Unique Patients</div>
                    <small class="text-muted">Patients with reports</small>
                </div>
                
                <div class="stat-card today">
                    <div class="stat-icon">
                        <i class="fas fa-calendar-day"></i>
                    </div>
                    <div class="stat-number"><%= todayReports %></div>
                    <div class="stat-label">Today's Reports</div>
                    <small class="text-muted">Uploaded today</small>
                </div>
            </div>

            <!-- Gallery Container -->
            <div class="gallery-container">
                <div class="gallery-controls">
                    <div class="search-box">
                        <i class="fas fa-search"></i>
                        <input type="text" id="searchInput" placeholder="Search reports by patient or report name...">
                    </div>
                    
                    <div class="filter-buttons">
                        <button class="filter-btn active" data-filter="all">All Reports</button>
                        <button class="filter-btn" data-filter="today">Today</button>
                        <button class="filter-btn" data-filter="week">This Week</button>
                        <button class="filter-btn" data-filter="month">This Month</button>
                    </div>
                </div>

                <!-- Gallery Content -->
                <% if (allReportImages.isEmpty()) { %>
                    <div class="empty-state">
                        <div class="empty-state-icon">
                            <i class="fas fa-file-image"></i>
                        </div>
                        <h4 class="mb-3">No Report Images Found</h4>
                        <p class="text-muted mb-4">No lab reports have been uploaded yet.</p>
                        <a href="lab_results.jsp" class="btn btn-primary">
                            <i class="fas fa-arrow-left me-1"></i> Back to Results
                        </a>
                    </div>
                <% } else { %>
                    <div class="image-grid" id="reportGrid">
                        <% for (Map<String, Object> image : allReportImages) { 
                            String thumbnail = (String) image.get("thumbnail");
                            String imageName = (String) image.get("image_name");
                            String uploadedBy = (String) image.get("uploaded_by");
                            String uploadedAt = (String) image.get("uploaded_at");
                            Integer imageId = (Integer) image.get("id");
                            String requestId = (String) image.get("request_id");
                            String patientName = (String) image.get("patient_name");
                            Integer patientId = (Integer) image.get("patient_id");
                            String requestStatus = (String) image.get("request_status");
                            Integer labRequestId = (Integer) image.get("lab_request_id");
                            boolean isPdf = imageName != null && imageName.toLowerCase().endsWith(".pdf");

                        %>
						<div class="image-card"
     data-patient="<%= patientName.toLowerCase() %>"
     data-report="<%= imageName.toLowerCase() %>"
     data-date="<%= uploadedAt %>">

    <div class="image-preview">

        <% if (!isPdf && thumbnail != null && !thumbnail.isEmpty()) { %>
            <!-- IMAGE PREVIEW -->
            <img src="data:image/jpeg;base64,<%= thumbnail %>"
                 alt="<%= imageName %>"
                 class="img-fluid"
                 data-bs-toggle="modal"
                 data-bs-target="#imageModal<%= imageId %>">

        <% } else if (isPdf) { %>
            <!-- PDF PREVIEW -->
            <div class="d-flex flex-column align-items-center justify-content-center h-100">
                <i class="fas fa-file-pdf fa-4x text-danger mb-2"></i>
                <small class="text-muted">PDF Report</small>
            </div>

        <% } else { %>
            <!-- NO PREVIEW -->
            <div class="d-flex flex-column align-items-center justify-content-center h-100">
                <i class="fas fa-file-image fa-3x text-muted mb-3"></i>
                <span class="text-muted">No preview available</span>
            </div>
        <% } %>

        <!-- Overlay -->
        <div class="image-overlay">

            <% if (!isPdf && thumbnail != null) { %>
                <!-- Image zoom -->
                <a href="data:image/jpeg;base64,<%= thumbnail %>"
                   data-lightbox="all-reports"
                   data-title="<%= imageName %> - <%= patientName %>"
                   class="overlay-btn">
                    <i class="fas fa-expand"></i>
                </a>
            <% } %>

            <% if (isPdf) { %>
                <!-- PDF view -->
                <a href="ViewLabReportImageServlet?id=<%= imageId %>"
                   target="_blank"
                   class="overlay-btn"
                   title="View PDF">
                    <i class="fas fa-eye"></i>
                </a>
            <% } %>

            <!-- Download -->
            <a href="download_report.jsp?image_id=<%= imageId %>"
               class="overlay-btn"
               title="Download Report">
                <i class="fas fa-download"></i>
            </a>

        </div>
    </div>

    <!-- Info -->
    <div class="image-info">

        <div class="image-name">
            <i class="fas <%= isPdf ? "fa-file-pdf text-danger" : "fa-file-image text-primary" %> me-2"></i>
            <%= imageName != null ? imageName : "Untitled Report" %>
        </div>

        <div class="patient-info">
            <div class="patient-avatar">
                <%= patientName != null ? patientName.charAt(0) : "P" %>
            </div>
            <div class="patient-details">
                <h6><%= patientName %></h6>
                <small>Patient ID: <%= patientId %></small>
            </div>
        </div>

        <div class="request-info">
            <div class="d-flex justify-content-between">
                <span>Request: <strong>#<%= requestId %></strong></span>
                <span class="status-badge status-<%= requestStatus %>">
                    <%= requestStatus %>
                </span>
            </div>
        </div>

        <div class="image-meta">
            <div class="uploader-info">
                <div class="uploader-avatar">
                    <%= uploadedBy != null ? uploadedBy.charAt(0) : "U" %>
                </div>
                <small><%= uploadedBy != null ? uploadedBy : "Unknown" %></small>
            </div>
            <small>
                <i class="far fa-clock me-1"></i> <%= uploadedAt %>
            </small>
        </div>

    </div>
</div>
						

                        <!-- Full Image Modal -->
                        <div class="modal fade" id="imageModal<%= imageId %>" tabindex="-1" aria-hidden="true">
                            <div class="modal-dialog modal-lg modal-dialog-centered">
                                <div class="modal-content">
                                    <div class="modal-header">
                                        <h5 class="modal-title">
                                            <i class="fas fa-file-medical-alt me-2"></i>
                                            <%= imageName %>
                                        </h5>
                                        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                                    </div>
                                    <div class="modal-body text-center">
                                        <% if (thumbnail != null && !thumbnail.isEmpty()) { %>
                                            <img src="data:image/jpeg;base64,<%= thumbnail %>" 
                                                 alt="<%= imageName %>" 
                                                 class="modal-image">
                                        <% } else { %>
                                            <div class="py-5">
                                                <i class="fas fa-file-image fa-4x text-muted mb-3"></i>
                                                <p class="text-muted">No image available</p>
                                            </div>
                                        <% } %>
                                    </div>
                                    <div class="modal-footer">
                                        <div class="d-flex justify-content-between w-100 align-items-center">
                                            <div>
                                                <small class="text-muted">
                                                    <strong>Patient:</strong> <%= patientName %> | 
                                                    <strong>Request:</strong> #<%= requestId %> | 
                                                    <strong>Uploaded:</strong> <%= uploadedAt %>
                                                </small>
                                            </div>
                                            <div>
                                                <a href="download_report.jsp?image_id=<%= imageId %>" 
                                                   class="btn btn-primary btn-sm">
                                                    <i class="fas fa-download me-1"></i> Download
                                                </a>
                                                <button type="button" class="btn btn-secondary btn-sm" data-bs-dismiss="modal">
                                                    Close
                                                </button>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </div>
                        <% } %>
                    </div>
                    
                    <!-- Pagination -->
                    <% if (allReportImages.size() >= 20) { %>
                    <div class="pagination-container">
                        <%
    int prevPage = currentPage - 1;
    int nextPage = currentPage + 1;
%>

<button class="page-btn"
        onclick="changePage(<%= prevPage %>)"
        <%= currentPage <= 1 ? "disabled" : "" %>>
    <i class="fas fa-chevron-left"></i> Previous
</button>

<%
    int startPage = Math.max(1, currentPage - 2);
    int endPage = currentPage + 2;
    for (int i = startPage; i <= endPage; i++) {
%>
    <% if (i == currentPage) { %>
        <button class="page-btn active"><%= i %></button>
    <% } else { %>
        <button class="page-btn" onclick="changePage(<%= i %>)"><%= i %></button>
    <% } %>
<%
    }
%>

<button class="page-btn"
        onclick="changePage(<%= nextPage %>)"
        <%= allReportImages.size() < limit ? "disabled" : "" %>>
    Next <i class="fas fa-chevron-right"></i>
</button>
                        
                    </div>
                    <% } %>
                <% } %>
            </div>
        </div>
    </div>

    <!-- Scripts -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/js/bootstrap.bundle.min.js"></script>
    <script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
    <script src="https://cdnjs.cloudflare.com/ajax/libs/lightbox2/2.11.3/js/lightbox.min.js"></script>
    
    <script>
        // Initialize Lightbox
        lightbox.option({
            'resizeDuration': 200,
            'wrapAround': true,
            'albumLabel': 'Report %1 of %2',
            'alwaysShowNavOnTouchDevices': true
        });

        // Search functionality
        document.getElementById('searchInput').addEventListener('keyup', function() {
            const searchTerm = this.value.toLowerCase();
            const reportCards = document.querySelectorAll('.image-card');
            
            reportCards.forEach(card => {
                const patientName = card.getAttribute('data-patient');
                const reportName = card.getAttribute('data-report');
                
                if (patientName.includes(searchTerm) || reportName.includes(searchTerm)) {
                    card.style.display = 'flex';
                } else {
                    card.style.display = 'none';
                }
            });
        });

        // Filter functionality
        document.querySelectorAll('.filter-btn').forEach(btn => {
            btn.addEventListener('click', function() {
                // Update active button
                document.querySelectorAll('.filter-btn').forEach(b => b.classList.remove('active'));
                this.classList.add('active');
                
                const filter = this.getAttribute('data-filter');
                filterReports(filter);
            });
        });

        function filterReports(filter) {
            const reportCards = document.querySelectorAll('.image-card');
            const now = new Date();
            
            reportCards.forEach(card => {
                const dateStr = card.getAttribute('data-date');
                const date = parseDate(dateStr);
                
                let show = true;
                
                switch(filter) {
                    case 'today':
                        show = isSameDay(date, now);
                        break;
                    case 'week':
                        show = isSameWeek(date, now);
                        break;
                    case 'month':
                        show = isSameMonth(date, now);
                        break;
                    // 'all' shows everything
                }
                
                card.style.display = show ? 'flex' : 'none';
            });
        }

        function parseDate(dateStr) {
            // Parse date string like "Nov 15, 2023 02:30 PM"
            const months = {
                'Jan': 0, 'Feb': 1, 'Mar': 2, 'Apr': 3, 'May': 4, 'Jun': 5,
                'Jul': 6, 'Aug': 7, 'Sep': 8, 'Oct': 9, 'Nov': 10, 'Dec': 11
            };
            
            const parts = dateStr.split(' ');
            if (parts.length >= 3) {
                const month = months[parts[0]];
                const day = parseInt(parts[1].replace(',', ''));
                const year = parseInt(parts[2]);
                return new Date(year, month, day);
            }
            return new Date();
        }

        function isSameDay(date1, date2) {
            return date1.getDate() === date2.getDate() &&
                   date1.getMonth() === date2.getMonth() &&
                   date1.getFullYear() === date2.getFullYear();
        }

        function isSameWeek(date1, date2) {
            const oneDay = 24 * 60 * 60 * 1000;
            const diffDays = Math.round(Math.abs((date1 - date2) / oneDay));
            return diffDays <= 7;
        }

        function isSameMonth(date1, date2) {
            return date1.getMonth() === date2.getMonth() &&
                   date1.getFullYear() === date2.getFullYear();
        }

        function changePage(page) {
            window.location.href = 'lab_reports_gallery.jsp?page=' + page;
        }

        function refreshGallery() {
            window.location.reload();
        }

        // Add animations
        document.addEventListener('DOMContentLoaded', function() {
            const imageCards = document.querySelectorAll('.image-card');
            imageCards.forEach((card, index) => {
                card.style.animationDelay = `${index * 0.05}s`;
            });
            
            // Add CSS animations
            const style = document.createElement('style');
            style.textContent = `
                @keyframes fadeInUp {
                    from { opacity: 0; transform: translateY(20px); }
                    to { opacity: 1; transform: translateY(0); }
                }
                
                .image-card {
                    animation: fadeInUp 0.4s ease-out;
                    animation-fill-mode: both;
                }
            `;
            document.head.appendChild(style);
        });

        // Auto-refresh every 5 minutes
        setTimeout(function() {
            refreshGallery();
        }, 300000);
    </script>
</body>
</html>