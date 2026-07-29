<%@ page language="java" contentType="text/html; charset=UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ page import="javax.servlet.*, javax.servlet.http.*" %>
<%@ page import="javax.servlet.http.HttpSession" %>
<%@ page import="java.util.Base64" %>

<%
String currentPage = request.getRequestURI();
// Session and authentication check
if(session == null || session.getAttribute("user_id") == null || !"patient".equals(session.getAttribute("role"))) {
    response.sendRedirect("login.jsp");
    return;
}

int userId = (int) session.getAttribute("user_id");
String patientName = "";

// Get parameters
String selectedHospitalId = request.getParameter("hospital_id");
String searchQuery = request.getParameter("search");
String specializationFilter = request.getParameter("specialization");
String locationFilter = request.getParameter("location") != null ? request.getParameter("location") : "";

// Pagination parameters
int pageNumber = 1;
int pageSize = 10;
try {
    pageNumber = Integer.parseInt(request.getParameter("page"));
} catch (Exception e) {
    pageNumber = 1;
}

try {
    Class.forName("com.mysql.cj.jdbc.Driver");
    Connection con = DriverManager.getConnection(
        "jdbc:mysql://findmyflat-db-poc.mysql.database.azure.com:3306/mediconnect" +
        "?useSSL=true&requireSSL=true&verifyServerCertificate=false&allowPublicKeyRetrieval=true",
        "fmfadmin",
        "@Azure#2025Db!"
    );

    // Get patient name
    PreparedStatement psPatient = con.prepareStatement("SELECT name FROM patients WHERE user_id=?");
    psPatient.setInt(1, userId);
    ResultSet rsPatient = psPatient.executeQuery();
    if(rsPatient.next()) {
        patientName = rsPatient.getString("name");
    }
    con.close();
} catch(Exception e) {
    e.printStackTrace();
}
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Book Appointment | CareSuite</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/icon?family=Material+Icons+Outlined" rel="stylesheet">
    <style>
        :root {
    /* Primary Medical Green */
    --medi-primary: #2e7d32;
    --medi-primary-light: #4caf50;
    --medi-primary-dark: #1b5e20;

    /* Backgrounds */
    --medi-secondary: #f8f9fa;
    --medi-white: #ffffff;

    /* Text & Neutrals */
    --medi-text: #212529;
    --medi-gray: #6c757d;
    --medi-light-gray: #e9ecef;

    /* UI Elements */
    --medi-shadow: 0 2px 10px rgba(46, 125, 50, 0.08);
    --medi-border: 1px solid #e9ecef;
    --medi-radius: 10px;
    --medi-transition: all 0.3s ease;
}

        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            background-color: #f8fafc;
            color: var(--medi-text);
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

        /* Dashboard Header */
        .medi-dashboard-header {
            background: linear-gradient(135deg, var(--medi-primary), var(--medi-primary-dark));
            color: var(--medi-white);
            padding: 2.5rem 0;
            margin-bottom: 2rem;
            position: relative;
            overflow: hidden;
        }

        .medi-dashboard-header::before {
            content: "";
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            bottom: 0;
            background: url("data:image/svg+xml,%3Csvg width='100' height='100' viewBox='0 0 100 100' xmlns='http://www.w3.org/2000/svg'%3E%3Cpath d='M11 18c3.866 0 7-3.134 7-7s-3.134-7-7-7-7 3.134-7 7 3.134 7 7 7zm48 25c3.866 0 7-3.134 7-7s-3.134-7-7-7-7 3.134-7 7 3.134 7 7 7zm-43-7c1.657 0 3-1.343 3-3s-1.343-3-3-3-3 1.343-3 3 1.343 3 3 3zm63 31c1.657 0 3-1.343 3-3s-1.343-3-3-3-3 1.343-3 3 1.343 3 3 3zM34 90c1.657 0 3-1.343 3-3s-1.343-3-3-3-3 1.343-3 3 1.343 3 3 3zm56-76c1.657 0 3-1.343 3-3s-1.343-3-3-3-3 1.343-3 3 1.343 3 3 3zM12 86c2.21 0 4-1.79 4-4s-1.79-4-4-4-4 1.79-4 4 1.79 4 4 4zm28-65c2.21 0 4-1.79 4-4s-1.79-4-4-4-4 1.79-4 4 1.79 4 4 4zm23-11c2.76 0 5-2.24 5-5s-2.24-5-5-5-5 2.24-5 5 2.24 5 5 5zm-6 60c2.21 0 4-1.79 4-4s-1.79-4-4-4-4 1.79-4 4 1.79 4 4 4zm29 22c2.76 0 5-2.24 5-5s-2.24-5-5-5-5 2.24-5 5 2.24 5 5 5zM32 63c2.76 0 5-2.24 5-5s-2.24-5-5-5-5 2.24-5 5 2.24 5 5 5zm57-13c2.76 0 5-2.24 5-5s-2.24-5-5-5-5 2.24-5 5 2.24 5 5 5zm-9-21c1.105 0 2-.895 2-2s-.895-2-2-2-2 .895-2 2 .895 2 2 2zM60 91c1.105 0 2-.895 2-2s-.895-2-2-2-2 .895-2 2 .895 2 2 2zM35 41c1.105 0 2-.895 2-2s-.895-2-2-2-2 .895-2 2 .895 2 2 2zM12 60c1.105 0 2-.895 2-2s-.895-2-2-2-2 .895-2 2 .895 2 2 2z' fill='%23ffffff' fill-opacity='0.05' fill-rule='evenodd'/%3E%3C/svg%3E");
        }

        /* Patient Welcome */
        .medi-welcome-badge {
            background: var(--medi-white);
            border-radius: var(--medi-radius);
            padding: 1rem;
            display: inline-flex;
            align-items: center;
            gap: 0.75rem;
            box-shadow: var(--medi-shadow);
        }

        .medi-welcome-icon {
            width: 50px;
            height: 50px;
            background: var(--medi-primary-light);
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            color: var(--medi-primary);
            font-size: 1.5rem;
        }

        /* Main Content Styles */
        .search-section {
            background: var(--medi-white);
            border-radius: var(--medi-radius);
            box-shadow: var(--medi-shadow);
            padding: 1.5rem;
            margin-bottom: 2rem;
            border: var(--medi-border);
        }

        .section-title {
            color: var(--medi-primary);
            font-weight: 600;
            margin-bottom: 1rem;
            display: flex;
            align-items: center;
            gap: 0.5rem;
            font-size: 1.2rem;
        }

        .search-grid {
            display: grid;
            grid-template-columns: 1fr;
            gap: 1rem;
        }

        @media (min-width: 768px) {
            .search-grid {
                grid-template-columns: 1.5fr 1fr 1fr 1fr;
            }
        }

        .input-with-icon {
            position: relative;
        }

        .input-icon {
            position: absolute;
            left: 12px;
            top: 50%;
            transform: translateY(-50%);
            color: var(--medi-gray);
        }

        .form-input, .form-select {
            width: 100%;
            padding: 8px 12px 8px 36px;
            border: 1px solid var(--medi-light-gray);
            border-radius: 8px;
            font-size: 0.875rem;
            transition: var(--medi-transition);
        }

        .form-input:focus, .form-select:focus {
            outline: none;
            border-color: var(--medi-primary);
            box-shadow: 0 0 0 3px rgba(46, 125, 50, 0.1);
        }

        .btn-primary {
            background-color: var(--medi-primary);
            color: white;
            border: none;
            border-radius: 8px;
            padding: 0.75rem 1.5rem;
            font-weight: 600;
            transition: var(--medi-transition);
            width: 100%;
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 8px;
        }

        .btn-primary:hover {
            background-color: var(--medi-primary-dark);
            transform: translateY(-2px);
        }

        /* Hospital Cards */
        .hospital-card {
            background: var(--medi-white);
            border-radius: var(--medi-radius);
            box-shadow: var(--medi-shadow);
            border: var(--medi-border);
            overflow: hidden;
            margin-bottom: 1.5rem;
            transition: var(--medi-transition);
        }

        .hospital-card:hover {
            transform: translateY(-5px);
            box-shadow: 0 8px 15px rgba(46, 139, 87, 0.15);
        }

        .hospital-card-content {
            display: flex;
            flex-direction: column;
        }

        @media (min-width: 768px) {
            .hospital-card-content {
                flex-direction: row;
            }
        }

        .hospital-image {
            position: relative;
            width: 100%;
            height: 200px;
            overflow: hidden;
        }

        @media (min-width: 768px) {
            .hospital-image {
                width: 33.333%;
                height: auto;
            }
        }

        .hospital-image img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }

        .hospital-badge {
            position: absolute;
            top: 12px;
            left: 12px;
            background-color: rgba(255, 255, 255, 0.9);
            padding: 4px 8px;
            border-radius: 4px;
            font-size: 0.625rem;
            font-weight: 700;
            color: var(--medi-primary);
            text-transform: uppercase;
        }

        .hospital-details {
            flex: 1;
            padding: 1.5rem;
            display: flex;
            flex-direction: column;
            justify-content: space-between;
        }

        .hospital-name {
            font-size: 1.25rem;
            font-weight: 700;
            color: var(--medi-text);
            margin-bottom: 0.5rem;
        }

        .hospital-location {
            display: flex;
            align-items: center;
            gap: 4px;
            font-size: 0.875rem;
            color: var(--medi-gray);
            margin-bottom: 1rem;
        }

        .hospital-rating {
            display: flex;
            align-items: center;
            gap: 4px;
            background-color: #F0FDF4;
            color: #166534;
            padding: 4px 8px;
            border-radius: 6px;
            font-size: 0.75rem;
            font-weight: 600;
        }

        .hospital-stats {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 1rem;
            margin-bottom: 1.5rem;
        }

        .stat-item {
            display: flex;
            align-items: center;
            gap: 12px;
        }

        .stat-icon {
            width: 32px;
            height: 32px;
            background-color: var(--medi-primary-light);
            border-radius: 8px;
            display: flex;
            align-items: center;
            justify-content: center;
            color: white;
        }

        .stat-content h4 {
            font-size: 0.625rem;
            font-weight: 700;
            color: var(--medi-gray);
            text-transform: uppercase;
            margin-bottom: 2px;
        }

        .stat-content p {
            font-size: 0.875rem;
            font-weight: 600;
            color: var(--medi-text);
        }

        .hospital-actions {
            margin-top: 1rem;
        }

        .btn-book {
            background-color: var(--medi-primary);
            color: var(--medi-white);
            border: none;
            border-radius: 8px;
            padding: 0.75rem 1.5rem;
            font-size: 0.875rem;
            font-weight: 700;
            cursor: pointer;
            transition: var(--medi-transition);
            width: 100%;
            box-shadow: 0 4px 12px rgba(46, 125, 50, 0.1);
        }

        .btn-book:hover {
            background-color: var(--medi-primary-dark);
            transform: translateY(-2px);
            box-shadow: 0 8px 16px rgba(46, 125, 50, 0.2);
        }

        .hospital-sidebar {
            padding: 1.5rem;
            background-color:#e1e1e1;
            border-top: 1px solid var(--medi-light-gray);
        }

        @media (min-width: 768px) {
            .hospital-sidebar {
                width: 256px;
                border-top: none;
                border-left: 1px solid var(--medi-light-gray);
            }
        }

        .sidebar-item {
            display: flex;
            justify-content: space-between;
            align-items: center;
            font-size: 0.75rem;
            margin-bottom: 1rem;
        }

        .sidebar-label {
            display: flex;
            align-items: center;
            gap: 8px;
            color: var(--medi-gray);
        }

        .sidebar-value {
            font-weight: 700;
            color: var(--medi-text);
        }

        /* Pagination */
        .pagination {
            display: flex;
            justify-content: center;
            align-items: center;
            gap: 0.5rem;
            margin-top: 2rem;
        }

        .pagination-btn {
            width: 40px;
            height: 40px;
            display: flex;
            align-items: center;
            justify-content: center;
            border: 1px solid var(--medi-light-gray);
            border-radius: 8px;
            background: none;
            color: var(--medi-gray);
            cursor: pointer;
            transition: var(--medi-transition);
            font-size: 0.875rem;
        }

        .pagination-btn:hover {
            background-color: var(--medi-primary-light);
            color: var(--medi-primary);
        }

        .pagination-btn.active {
            background-color: var(--medi-primary);
            color: var(--medi-white);
            border-color: var(--medi-primary);
        }

        /* Footer */
        .medi-footer {
            text-align: center;
            padding: 1.5rem;
            background: var(--medi-white);
            color: var(--medi-gray);
            border-top: 2px solid var(--medi-primary-light);
            margin-top: 3rem;
        }

        /* Trending Doctors Sidebar */
        .trending-sidebar {
            background: var(--medi-white);
            border-radius: var(--medi-radius);
            border: var(--medi-border);
            padding: 1.5rem;
            box-shadow: var(--medi-shadow);
            margin-bottom: 2rem;
        }

        .trending-title {
            color: var(--medi-text);
            font-size: 1rem;
            font-weight: 700;
            margin-bottom: 1rem;
        }

        .doctor-card {
            border: 1px solid var(--medi-light-gray);
            border-radius: var(--medi-radius);
            padding: 1rem; 
    		background-color: #c6f5c8;
            margin-bottom: 1rem;
        }

        .doctor-header {
            display: flex;
            align-items: center;
            gap: 12px;
            margin-bottom: 1rem;
        }

        .doctor-avatar {
            width: 56px;
            height: 56px;
            border-radius: 8px;
            object-fit: cover;
        }

        .doctor-info h4 {
            font-size: 0.875rem;
            font-weight: 700;
            color: var(--medi-text);
            margin-bottom: 0.25rem;
        }

        .doctor-info p {
            font-size: 0.75rem;
            color: var(--medi-gray);
            margin-bottom: 0.5rem;
        }

        .doctor-rating {
            display: flex;
            align-items: center;
            gap: 4px;
            font-size: 0.75rem;
            font-weight: 700;
            color: var(--medi-primary);
        }

        .doctor-stats {
            display: grid;
            grid-template-columns: repeat(2, 1fr);
            gap: 0.5rem;
            margin-bottom: 1rem;
        }

        .doctor-stat-label {
            font-size: 0.625rem;
            font-weight: 700;
            color: var(--medi-gray);
            text-transform: uppercase;
            margin-bottom: 2px;
        }

        .doctor-stat-value {
            font-size: 0.75rem;
            font-weight: 700;
            color: var(--medi-text);
        }

        .doctor-stat-value.primary {
            color: var(--medi-primary);
        }

        /* No Results */
        .no-results {
            text-align: center;
            padding: 3rem 1.5rem;
            background: var(--medi-white);
            border-radius: var(--medi-radius);
            border: var(--medi-border);
            margin: 2rem 0;
        }

        .no-results-icon {
            font-size: 3rem;
            color: var(--medi-light-gray);
            margin-bottom: 1rem;
        }

        .no-results-title {
            font-size: 1.25rem;
            font-weight: 600;
            color: var(--medi-gray);
            margin-bottom: 0.5rem;
        }

        .no-results-text {
            color: var(--medi-gray);
            margin-bottom: 1.5rem;
        }

        /* Hospital Header */
        .hospital-header-section {
            background: var(--medi-white);
            border-radius: var(--medi-radius);
            border: var(--medi-border);
            padding: 1.5rem;
            margin-bottom: 2rem;
            box-shadow: var(--medi-shadow);
        }

        .hospital-avatar-large {
            width: 96px;
            height: 96px;
            border-radius: var(--medi-radius);
            object-fit: cover;
            border: 3px solid var(--medi-primary-light);
        }

        .hospital-description {
            background-color: var(--medi-primary-light);
            padding: 1rem;
            border-radius: var(--medi-radius);
            margin-top: 1rem;
        }

        .hospital-description p {
            font-size: 0.875rem;
            color: var(--medi-text);
            line-height: 1.6;
        }

        /* Doctors Grid */
        .doctors-grid {
            display: grid;
            grid-template-columns: 1fr;
            gap: 1.5rem;
        }

        @media (min-width: 768px) {
            .doctors-grid {
                grid-template-columns: repeat(2, 1fr);
            }
        }

        .doctor-card-large {
            background: var(--medi-white);
            border-radius: var(--medi-radius);
            border: var(--medi-border);
            padding: 1.5rem;
            margin-bottom: 0;
            box-shadow: var(--medi-shadow);
            transition: var(--medi-transition);
        }

        .doctor-card-large:hover {
            transform: translateY(-2px);
            box-shadow: 0 8px 15px rgba(46, 139, 87, 0.15);
        }

        .doctor-header-large {
            display: flex;
            align-items: center;
            gap: 1rem;
            margin-bottom: 1.5rem;
        }

        .doctor-avatar-large {
            width: 120px;
            height: 120px;
            border-radius: var(--medi-radius);
            object-fit: cover;
            border: 3px solid var(--medi-primary-light);
        }

        .doctor-info-large h4 {
            font-size: 1.25rem;
            font-weight: 700;
            color: var(--medi-text);
            margin-bottom: 0.5rem;
        }

        .doctor-info-large p {
            font-size: 0.875rem;
            color: var(--medi-gray);
            margin-bottom: 0.5rem;
        }

        .doctor-rating-large {
            display: flex;
            align-items: center;
            gap: 4px;
            font-size: 0.75rem;
            font-weight: 700;
            color: var(--medi-primary);
            background-color: #F0FDF4;
            padding: 4px 8px;
            border-radius: 6px;
            width: fit-content;
        }

        .doctor-stats-large {
            display: grid;
            grid-template-columns: repeat(2, 1fr);
            gap: 1rem;
            margin-bottom: 1.5rem;
        }

        .doctor-stat-large {
            display: flex;
            align-items: center;
            gap: 12px;
        }

        .doctor-stat-icon {
            width: 40px;
            height: 40px;
            background-color: var(--medi-primary-light);
            border-radius: 8px;
            display: flex;
            align-items: center;
            justify-content: center;
            color: var(--medi-primary);
        }

        .doctor-stat-content h4 {
            font-size: 0.75rem;
            font-weight: 700;
            color: var(--medi-gray);
            text-transform: uppercase;
            margin-bottom: 4px;
        }

        .doctor-stat-content p {
            font-size: 0.875rem;
            font-weight: 600;
            color: var(--medi-text);
        }

        /* Main Content Layout */
        .main-content {
            display: flex;
            flex-direction: column;
            gap: 2rem;
        }

        @media (min-width: 1024px) {
            .main-content {
                flex-direction: row;
            }
        }

        .content-left {
            flex: 1;
        }

        .content-right {
            width: 100%;
        }

        @media (min-width: 1024px) {
            .content-right {
                width: 320px;
            }
        }

        /* Responsive */
        @media (max-width: 768px) {
            .medi-nav-link {
                padding: 0.5rem 1rem !important;
                font-size: 0.9rem;
            }
            
            .search-grid {
                grid-template-columns: 1fr;
            }
            
            .hospital-stats {
                grid-template-columns: 1fr;
            }
        }

        .breadcrumb {
            font-size: 0.875rem;
            color: var(--medi-gray);
            margin-bottom: 1rem;
        }

        .breadcrumb a {
            color: var(--medi-primary);
            text-decoration: none;
        }

        .breadcrumb a:hover {
            text-decoration: underline;
        }

        .page-header {
            text-align: center;
            margin-bottom: 2rem;
        }

        .page-title {
            font-size: 1.875rem;
            font-weight: 700;
            margin-bottom: 0.5rem;
        }

        .page-subtitle {
            color: var(--medi-gray);
            font-size: 1rem;
        }
    </style>
</head>
<body>
    <!-- Medi Connect Navigation - Same as PatientDashboard.jsp -->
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
    <div class="medi-dashboard-header">
        <div class="container">
            <div class="row align-items-center">
                <div class="col-md-8">
                    <h1 class="display-6 fw-bold mb-2">
                        <% if (selectedHospitalId == null) { %>
                        Find & Book Appointments
                        <% } else { %>
                        Select Your Doctor
                        <% } %>
                    </h1>
                    <p class="mb-0 opacity-90">
                        <% if (selectedHospitalId == null) { %>
                        Discover the best healthcare providers and schedule your appointments seamlessly
                        <% } else { %>
                        Choose a specialist and book your appointment
                        <% } %>
                    </p>
                </div>
                <div class="col-md-4 text-end">
                    <div class="medi-welcome-badge">
                        <div class="medi-welcome-icon">
                            <i class="fas fa-user-injured"></i>
                        </div>
                        <div style="color:green;">
                            <strong>Patient Portal</strong>
                            <div class="small">ID: PAT<%= String.format("%06d", userId) %></div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <!-- Main Content -->
    <div class="container">
        <div class="breadcrumb">
            <a href="PatientDashboard.jsp">Dashboard</a> / 
            <span class="<%= selectedHospitalId != null ? "" : "text-muted" %>">
                <a href="Bookappointment.jsp">Book Appointment</a>
            </span>
            <%
                if (selectedHospitalId != null) {
                    try {
                        Connection conBreadcrumb = DriverManager.getConnection(
                            "jdbc:mysql://findmyflat-db-poc.mysql.database.azure.com:3306/mediconnect" +
                            "?useSSL=true&requireSSL=true&verifyServerCertificate=false&allowPublicKeyRetrieval=true",
                            "fmfadmin",
                            "@Azure#2025Db!"
                        );
                        PreparedStatement psBreadcrumb = conBreadcrumb.prepareStatement("SELECT name FROM hospitals WHERE id = ?");
                        psBreadcrumb.setInt(1, Integer.parseInt(selectedHospitalId));
                        ResultSet rsBreadcrumb = psBreadcrumb.executeQuery();
                        if (rsBreadcrumb.next()) {
            %>
            / <span class="text-muted"><%= rsBreadcrumb.getString("name") %></span>
            <%
                        }
                        conBreadcrumb.close();
                    } catch (Exception e) {
                        e.printStackTrace();
                    }
                }
            %>
        </div>

        <%
            Connection con = null;
            try {
                Class.forName("com.mysql.cj.jdbc.Driver");
                con = DriverManager.getConnection(
                    "jdbc:mysql://findmyflat-db-poc.mysql.database.azure.com:3306/mediconnect" +
                    "?useSSL=true&requireSSL=true&verifyServerCertificate=false&allowPublicKeyRetrieval=true",
                    "fmfadmin",
                    "@Azure#2025Db!"
                );

                if (selectedHospitalId == null) {
                    // Step 1: Show hospitals list
        %>
        <!-- Search Section -->
        <div class="search-section">
            <h2 class="section-title">
                <i class="fas fa-search me-2"></i>Find Your Hospital
            </h2>
            
            <form method="get" action="Bookappointment.jsp" id="searchForm">
                <input type="hidden" name="page" value="1">
                <div class="search-grid">
                    <div class="form-group">
                        <label class="form-label mb-1">Search Hospital</label>
                        <div class="input-with-icon">
                            <i class="fas fa-search input-icon"></i>
                            <input type="text" name="search" class="form-input" 
                                   placeholder="Hospital name, doctor, or specialization..."
                                   value="<%= searchQuery != null ? searchQuery : "" %>">
                        </div>
                    </div>
                    
                    <div class="form-group">
                        <label class="form-label mb-1">Location</label>
                        <div class="input-with-icon">
                            <i class="fas fa-map-marker-alt input-icon"></i>
                            <select name="location" class="form-select">
                                <option value="">All Locations</option>
                                <%
                                    PreparedStatement psLoc = con.prepareStatement(
                                        "SELECT DISTINCT location FROM hospitals WHERE location IS NOT NULL ORDER BY location"
                                    );
                                    ResultSet rsLoc = psLoc.executeQuery();
                                    while (rsLoc.next()) {
                                        String loc = rsLoc.getString("location");
                                        boolean selected = loc.equals(locationFilter);
                                %>
                                <option value="<%= loc %>" <%= selected ? "selected" : "" %>><%= loc %></option>
                                <%
                                    }
                                    rsLoc.close();
                                    psLoc.close();
                                %>
                            </select>
                        </div>
                    </div>
                    
                    <div class="form-group">
                        <label class="form-label mb-1">Specialization</label>
                        <div class="input-with-icon">
                            <i class="fas fa-stethoscope input-icon"></i>
                            <select name="specialization" class="form-select">
                                <option value="">All Specializations</option>
                                <%
                                    PreparedStatement psSpec = con.prepareStatement(
                                        "SELECT DISTINCT specialization FROM hospitals WHERE specialization IS NOT NULL ORDER BY specialization"
                                    );
                                    ResultSet rsSpec = psSpec.executeQuery();
                                    while (rsSpec.next()) {
                                        String spec = rsSpec.getString("specialization");
                                        boolean selected = spec.equals(specializationFilter);
                                %>
                                <option value="<%= spec %>" <%= selected ? "selected" : "" %>><%= spec %></option>
                                <%
                                    }
                                    psSpec.close();
                                %>
                            </select>
                        </div>
                    </div>
                    
                    <div class="form-group">
                        <label class="form-label mb-1">&nbsp;</label>
                        <button type="submit" class="btn-primary">
                            <i class="fas fa-search me-2"></i>Search
                        </button>
                    </div>
                </div>
            </form>
        </div>

        <!-- Main Content Layout -->
        <div class="main-content">
            <!-- Left Content - Hospitals List -->
            <div class="content-left">
                <div class="d-flex justify-content-between align-items-center mb-3">
                    <h3 class="section-title mb-0">
                        <i class="fas fa-hospital me-2"></i>Available Hospitals
                        <%
                            // Get total count
                            StringBuilder countQuery = new StringBuilder("SELECT COUNT(*) as total FROM hospitals WHERE 1=1");
                            if (searchQuery != null && !searchQuery.trim().isEmpty()) {
                                countQuery.append(" AND (name LIKE ? OR specialization LIKE ? OR location LIKE ? OR description LIKE ?)");
                            }
                            if (specializationFilter != null && !specializationFilter.isEmpty()) {
                                countQuery.append(" AND specialization = ?");
                            }
                            if (locationFilter != null && !locationFilter.isEmpty()) {
                                countQuery.append(" AND location = ?");
                            }
                            
                            PreparedStatement psCount = con.prepareStatement(countQuery.toString());
                            int paramIndex = 1;
                            
                            if (searchQuery != null && !searchQuery.trim().isEmpty()) {
                                String searchPattern = "%" + searchQuery + "%";
                                psCount.setString(paramIndex++, searchPattern);
                                psCount.setString(paramIndex++, searchPattern);
                                psCount.setString(paramIndex++, searchPattern);
                                psCount.setString(paramIndex++, searchPattern);
                            }
                            if (specializationFilter != null && !specializationFilter.isEmpty()) {
                                psCount.setString(paramIndex++, specializationFilter);
                            }
                            if (locationFilter != null && !locationFilter.isEmpty()) {
                                psCount.setString(paramIndex++, locationFilter);
                            }
                            
                            ResultSet rsCount = psCount.executeQuery();
                            int totalHospitals = 0;
                            if (rsCount.next()) {
                                totalHospitals = rsCount.getInt("total");
                            }
                            rsCount.close();
                            psCount.close();
                            
                            // Calculate pagination
                            int totalPages = (int) Math.ceil((double) totalHospitals / pageSize);
                            int offset = (pageNumber - 1) * pageSize;
                            
                            // Get hospitals with pagination
                            StringBuilder hospitalQuery = new StringBuilder(
                                "SELECT h.id, h.name, h.location, h.specialization, h.description, h.phone, h.image FROM hospitals h WHERE 1=1"
                            );
                            if (searchQuery != null && !searchQuery.trim().isEmpty()) {
                                hospitalQuery.append(" AND (h.name LIKE ? OR h.specialization LIKE ? OR h.location LIKE ? OR h.description LIKE ?)");
                            }
                            if (specializationFilter != null && !specializationFilter.isEmpty()) {
                                hospitalQuery.append(" AND h.specialization = ?");
                            }
                            if (locationFilter != null && !locationFilter.isEmpty()) {
                                hospitalQuery.append(" AND h.location = ?");
                            }
                            hospitalQuery.append(" ORDER BY h.name LIMIT ? OFFSET ?");
                            
                            PreparedStatement psHospitals = con.prepareStatement(hospitalQuery.toString());
                            paramIndex = 1;
                            
                            if (searchQuery != null && !searchQuery.trim().isEmpty()) {
                                String searchPattern = "%" + searchQuery + "%";
                                psHospitals.setString(paramIndex++, searchPattern);
                                psHospitals.setString(paramIndex++, searchPattern);
                                psHospitals.setString(paramIndex++, searchPattern);
                                psHospitals.setString(paramIndex++, searchPattern);
                            }
                            if (specializationFilter != null && !specializationFilter.isEmpty()) {
                                psHospitals.setString(paramIndex++, specializationFilter);
                            }
                            if (locationFilter != null && !locationFilter.isEmpty()) {
                                psHospitals.setString(paramIndex++, locationFilter);
                            }
                            
                            psHospitals.setInt(paramIndex++, pageSize);
                            psHospitals.setInt(paramIndex++, offset);
                            
                            ResultSet rsHospitals = psHospitals.executeQuery();
                            
                            int hospitalCount = 0;
                            while (rsHospitals.next()) {
                                hospitalCount++;
                            }
                            
                            rsHospitals = psHospitals.executeQuery();
                        %>
                        <span class="text-muted fs-6 fw-normal ms-2">
                            Showing <%= offset + 1 %> - <%= offset + hospitalCount %> of <%= totalHospitals %> hospitals
                        </span>
                    </h3>
                    <button class="btn btn-outline-secondary btn-sm" onclick="clearFilters()">
                        <i class="fas fa-times me-1"></i>Clear Filters
                    </button>
                </div>

                <%
                    if (hospitalCount == 0) {
                %>
                <div class="no-results">
                    <div class="no-results-icon">
                        <i class="fas fa-search"></i>
                    </div>
                    <h3 class="no-results-title">No Hospitals Found</h3>
                    <p class="no-results-text">Try adjusting your search criteria or filters to find matching hospitals.</p>
                    <button onclick="clearFilters()" class="btn btn-primary">
                        <i class="fas fa-times me-1"></i>Clear All Filters
                    </button>
                </div>
                <%
                    } else {
                        while (rsHospitals.next()) {
                            byte[] imageBytes = rsHospitals.getBytes("image");
                            String imageSrc = "https://lh3.googleusercontent.com/aida-public/AB6AXuBWuVShNZad5FdTLkZS-ciU26aqNKIa_gqp7abfYSfILg14PiLPVSf2VdEHiAbw5YTApFJ_v5qCf-nTB3Df5BwAqU38OSg1WEW2bKZEq5-gumDjmZjnRAOJjlVwpl-xsP3O-pZK4nnLz1spfzk0EAtH3oAzKR8L626bRLRbyISTsywegLi3XoeXDxGkPDmMhDUASVe58oWu6qvwoOR_JeYMEoRHvsg737U75DWjb72fEmwboQkLr_t-o6WOMv_4omnn2fMaud1vI30";
                            
                            if (imageBytes != null && imageBytes.length > 0) {
                                String base64Image = Base64.getEncoder().encodeToString(imageBytes);
                                imageSrc = "data:image/jpeg;base64," + base64Image;
                            }
                            
                            String description = rsHospitals.getString("description");
                            if (description == null || description.trim().isEmpty()) {
                                description = "No description available.";
                            }
                %>
                <!-- Hospital Card -->
                <div class="hospital-card">
                    <div class="hospital-card-content">
                        <!-- Hospital Image -->
                        <div class="hospital-image">
                            <img src="<%= imageSrc %>" alt="<%= rsHospitals.getString("name") %>"
                                 onerror="this.onerror=null; this.src='https://lh3.googleusercontent.com/aida-public/AB6AXuBWuVShNZad5FdTLkZS-ciU26aqNKIa_gqp7abfYSfILg14PiLPVSf2VdEHiAbw5YTApFJ_v5qCf-nTB3Df5BwAqU38OSg1WEW2bKZEq5-gumDjmZjnRAOJjlVwpl-xsP3O-pZK4nnLz1spfzk0EAtH3oAzKR8L626bRLRbyISTsywegLi3XoeXDxGkPDmMhDUASVe58oWu6qvwoOR_JeYMEoRHvsg737U75DWjb72fEmwboQkLr_t-o6WOMv_4omnn2fMaud1vI30'">
                            <div class="hospital-badge">Highly Rated</div>
                        </div>
                        
                        <!-- Hospital Details -->
                        <div class="hospital-details">
                            <div>
                                <div class="d-flex justify-content-between align-items-start mb-3">
                                    <div>
                                        <h3 class="hospital-name"><%= rsHospitals.getString("name") %></h3>
                                        <div class="hospital-location">
                                            <i class="fas fa-map-marker-alt"></i>
                                            <%= rsHospitals.getString("location") %>
                                        </div>
                                    </div>
                                    <div class="hospital-rating">
                                        <i class="fas fa-star"></i>
                                        4.8
                                    </div>
                                </div>
                                
                                <div class="hospital-stats">
                                    <div class="stat-item">
                                        <div class="stat-icon">
                                            <i class="fas fa-hospital"></i>
                                        </div>
                                        <div class="stat-content">
                                            <h4>Hospital Type</h4>
                                            <p>Multi-Speciality</p>
                                        </div>
                                    </div>
                                    
                                    <div class="stat-item">
                                        <div class="stat-icon">
                                            <i class="fas fa-video"></i>
                                        </div>
                                        <div class="stat-content">
                                            <h4>Consultation Mode</h4>
                                            <p>In-Person & Video</p>
                                        </div>
                                    </div>
                                    
                                    <div class="stat-item">
                                        <div class="stat-icon">
                                            <i class="fas fa-stethoscope"></i>
                                        </div>
                                        <div class="stat-content">
                                            <h4>Key Specialties</h4>
                                            <p><%= rsHospitals.getString("specialization") %></p>
                                        </div>
                                    </div>
                                    
                                    <div class="stat-item">
                                        <div class="stat-icon">
                                            <i class="fas fa-user-md"></i>
                                        </div>
                                        <div class="stat-content">
                                            <h4>Total Doctors</h4>
                                            <p>85+ Specialists</p>
                                        </div>
                                    </div>
                                </div>
                            </div>
                            
                            <div class="hospital-actions">
                                <form method="get" action="Bookappointment.jsp" style="margin: 0;">
                                    <input type="hidden" name="hospital_id" value="<%= rsHospitals.getInt("id") %>">
                                    <button type="submit" class="btn-book">
                                        <i class="fas fa-calendar-check me-2"></i>View Doctors & Book
                                    </button>
                                </form>
                            </div>
                        </div>
                        
                        <!-- Hospital Sidebar -->
                        <div class="hospital-sidebar">
                            <div class="sidebar-item">
                                <span class="sidebar-label">
                                    <i class="fas fa-user-md me-2"></i>Doctors Available Today
                                </span>
                                <span class="sidebar-value">12 Specialists</span>
                            </div>
                            <div class="sidebar-item">
                                <span class="sidebar-label">
                                    <i class="fas fa-clock me-2"></i>Next Available Slot
                                </span>
                                <span class="sidebar-value" style="color: #ff9800;">Today · 4:30 PM</span>
                            </div>
                            <div class="sidebar-item">
                                <span class="sidebar-label">
                                    <i class="fas fa-hourglass-half me-2"></i>Avg. Waiting Time
                                </span>
                                <span class="sidebar-value">10-15 Minutes</span>
                            </div>
                        </div>
                    </div>
                </div>
                <%
                        }
                    }
                %>

                <!-- Pagination -->
                <%
                    if (totalPages > 1) {
                %>
                <div class="pagination">
                    <%
                        if (pageNumber > 1) {
                    %>
                    <a href="Bookappointment.jsp?<%= getQueryString(request, pageNumber - 1) %>" class="pagination-btn">
                        <i class="fas fa-chevron-left"></i>
                    </a>
                    <%
                        }
                        
                        int startPage = Math.max(1, pageNumber - 2);
                        int endPage = Math.min(totalPages, pageNumber + 2);
                        
                        for (int i = startPage; i <= endPage; i++) {
                    %>
                    <a href="Bookappointment.jsp?<%= getQueryString(request, i) %>" 
                       class="pagination-btn <%= i == pageNumber ? "active" : "" %>">
                        <%= i %>
                    </a>
                    <%
                        }
                        
                        if (pageNumber < totalPages) {
                    %>
                    <a href="Bookappointment.jsp?<%= getQueryString(request, pageNumber + 1) %>" class="pagination-btn">
                        <i class="fas fa-chevron-right"></i>
                    </a>
                    <%
                        }
                    %>
                </div>
                <%
                    }
                %>
            </div>

            <!-- Right Sidebar - Trending Doctors -->
            <div class="content-right">
                <div class="trending-sidebar">
                    <div class="d-flex justify-content-between align-items-center mb-3">
                        <h3 class="trending-title">Trending Specialists</h3>
                        <a href="#" class="text-decoration-none text-primary fs-6">See All</a>
                    </div>
                    
                    <div class="mb-4">
                        <%
                            // Get trending doctors
                            PreparedStatement psDoctors = con.prepareStatement(
    "SELECT d.id, d.name, d.email, d.specialization, d.gender, d.contact, " +
    "d.hospital_id, h.name AS hospital_name " +
    "FROM doctors d " +
    "JOIN hospitals h ON d.hospital_id = h.id " +
    "ORDER BY RAND() LIMIT 3"
);

                            ResultSet rsDoctors = psDoctors.executeQuery();
                            
                            while (rsDoctors.next()) {
                                String avatarUrl = "https://ui-avatars.com/api/?name=" + 
                                    rsDoctors.getString("name").replace(" ", "+") + 
                                    "&background=" + (rsDoctors.getString("gender") != null && rsDoctors.getString("gender").equalsIgnoreCase("female") ? "ff69b4" : "1a76d2") + 
                                    "&color=fff&size=200";
                        %>
                        <div class="doctor-card">
                            <div class="doctor-header">
                                <img src="<%= avatarUrl %>" alt="<%= rsDoctors.getString("name") %>" class="doctor-avatar">
                                <div class="doctor-info">
                                    <h4><%= rsDoctors.getString("name") %></h4>
                                    <p><%= rsDoctors.getString("specialization") %></p>
                                    <div class="doctor-rating">
                                        <i class="fas fa-thumbs-up"></i>
                                        4.9 (1,200+ Reviews)
                                    </div>
                                </div>
                            </div>
                            
                            <div class="doctor-stats">
                                <div class="doctor-stat">
                                    <span class="doctor-stat-label">Experience</span>
                                    <span class="doctor-stat-value">12+ Years</span>
                                </div>
                                <div class="doctor-stat">
                                    <span class="doctor-stat-label">Consultation</span>
                                    <span class="doctor-stat-value">Video & Physical</span>
                                </div>
                                <div class="doctor-stat">
                                    <span class="doctor-stat-label">Availability</span>
                                    <span class="doctor-stat-value primary">Today</span>
                                </div>
                                <div class="doctor-stat">
                                    <span class="doctor-stat-label">Patients</span>
                                    <span class="doctor-stat-value">18,000+</span>
                                </div>
                            </div>
                            
                            
							 <form method="post" action="confirmAppointment.jsp">
							    <input type="hidden" name="doctor_id" value="<%= rsDoctors.getInt("id") %>">
							    <input type="hidden" name="hospital_id" value="<%= rsDoctors.getInt("hospital_id") %>">
							    <button type="submit" class="btn btn-primary w-100">
							        <i class="fas fa-calendar-plus me-2"></i>Book Appointment
							    </button>
							</form>
    
                            
                        </div>
                        <%
                            }
                            rsDoctors.close();
                            psDoctors.close();
                        %>
                    </div>
                    
                    <button class="btn btn-outline-primary w-100">
                        <i class="fas fa-eye me-2"></i>View All Doctors
                    </button>
                </div>
            </div>
        </div>
        <%
                } else {
                    // Step 2: When hospital selected — show doctors for that hospital
                    
                    PreparedStatement psHospitalInfo = con.prepareStatement(
                        "SELECT name, location, specialization, description, phone, image FROM hospitals WHERE id = ?"
                    );
                    psHospitalInfo.setInt(1, Integer.parseInt(selectedHospitalId));
                    ResultSet rsHospitalInfo = psHospitalInfo.executeQuery();
                    
                    if (rsHospitalInfo.next()) {
                        byte[] hospitalImageBytes = rsHospitalInfo.getBytes("image");
                        String hospitalImageSrc = "https://lh3.googleusercontent.com/aida-public/AB6AXuBWuVShNZad5FdTLkZS-ciU26aqNKIa_gqp7abfYSfILg14PiLPVSf2VdEHiAbw5YTApFJ_v5qCf-nTB3Df5BwAqU38OSg1WEW2bKZEq5-gumDjmZjnRAOJjlVwpl-xsP3O-pZK4nnLz1spfzk0EAtH3oAzKR8L626bRLRbyISTsywegLi3XoeXDxGkPDmMhDUASVe58oWu6qvwoOR_JeYMEoRHvsg737U75DWjb72fEmwboQkLr_t-o6WOMv_4omnn2fMaud1vI30";
                        
                        if (hospitalImageBytes != null && hospitalImageBytes.length > 0) {
                            String base64Image = Base64.getEncoder().encodeToString(hospitalImageBytes);
                            hospitalImageSrc = "data:image/jpeg;base64," + base64Image;
                        }
        %>
        <!-- Hospital Header -->
        <div class="hospital-header-section">
            <div class="d-flex flex-column flex-md-row justify-content-between align-items-start align-items-md-center mb-4">
                <div class="d-flex align-items-center gap-4 mb-3 mb-md-0">
                    <img src="<%= hospitalImageSrc %>" alt="<%= rsHospitalInfo.getString("name") %>" 
                         class="hospital-avatar-large"
                         onerror="this.onerror=null; this.src='https://lh3.googleusercontent.com/aida-public/AB6AXuBWuVShNZad5FdTLkZS-ciU26aqNKIa_gqp7abfYSfILg14PiLPVSf2VdEHiAbw5YTApFJ_v5qCf-nTB3Df5BwAqU38OSg1WEW2bKZEq5-gumDjmZjnRAOJjlVwpl-xsP3O-pZK4nnLz1spfzk0EAtH3oAzKR8L626bRLRbyISTsywegLi3XoeXDxGkPDmMhDUASVe58oWu6qvwoOR_JeYMEoRHvsg737U75DWjb72fEmwboQkLr_t-o6WOMv_4omnn2fMaud1vI30'">
                    <div>
                        <h2 class="hospital-name mb-2"><%= rsHospitalInfo.getString("name") %></h2>
                        <div class="d-flex flex-column gap-2">
                            <div class="hospital-location">
                                <i class="fas fa-map-marker-alt me-2"></i>
                                <%= rsHospitalInfo.getString("location") %>
                            </div>
                            <div class="hospital-location">
                                <i class="fas fa-stethoscope me-2"></i>
                                <%= rsHospitalInfo.getString("specialization") %>
                            </div>
                            <% if (rsHospitalInfo.getString("phone") != null) { %>
                            <div class="hospital-location">
                                <i class="fas fa-phone me-2"></i>
                                <%= rsHospitalInfo.getString("phone") %>
                            </div>
                            <% } %>
                        </div>
                    </div>
                </div>
                <a href="Bookappointment.jsp" class="btn btn-outline-secondary">
                    <i class="fas fa-arrow-left me-2"></i>Back to Hospitals
                </a>
            </div>
            <% if (rsHospitalInfo.getString("description") != null) { %>
            <div class="hospital-description">
                <p>
                    <i class="fas fa-info-circle me-2"></i>
                    <%= rsHospitalInfo.getString("description") %>
                </p>
            </div>
            <% } %>
        </div>

        <!-- Doctors List -->
        <div>
            <div class="d-flex justify-content-between align-items-center mb-4">
                <h3 class="section-title mb-0">
                    <i class="fas fa-user-md me-2"></i>Available Doctors
                    <%
                    String doctorQuery =
                    "SELECT DISTINCT " +
                    " d.id AS doctor_id, d.name AS doctor_name, d.email, d.specialization, " +
                    " d.gender, d.contact, h.id AS hospital_id, h.name AS hospital_name " +
                    "FROM doctor_hospital_mapping dhm " +
                    "JOIN doctors d ON dhm.doctor_id = d.id " +
                    "JOIN hospitals h ON dhm.hospital_id = h.id " +
                    "WHERE dhm.hospital_id = ? AND dhm.status = 'active' " +
                    "ORDER BY d.name";

                        
                        PreparedStatement psDoctors = con.prepareStatement(doctorQuery);
                        psDoctors.setInt(1, Integer.parseInt(selectedHospitalId));
                        ResultSet rsDoctors = psDoctors.executeQuery();
                        
                        int doctorCount = 0;
                        while (rsDoctors.next()) {
                            doctorCount++;
                        }
                        
                        rsDoctors = psDoctors.executeQuery();
                    %>
                    <span class="text-muted fs-6 fw-normal ms-2">Found <%= doctorCount %> doctor(s) at this hospital</span>
                </h3>
            </div>
            
            <%
                if (doctorCount == 0) {
            %>
            <div class="no-results">
                <div class="no-results-icon">
                    <i class="fas fa-user-times"></i>
                </div>
                <h3 class="no-results-title">No Doctors Available</h3>
                <p class="no-results-text">There are currently no doctors available at this hospital.</p>
                <a href="Bookappointment.jsp" class="btn btn-primary">
                    <i class="fas fa-arrow-left me-2"></i>Back to Hospitals
                </a>
            </div>
            <%
                } else {
            %>
            <div class="doctors-grid">
                <%
                    while (rsDoctors.next()) {
                        String avatarUrl = "https://ui-avatars.com/api/?name=" + 
                            rsDoctors.getString("doctor_name").replace(" ", "+") + 
                            "&background=" + (rsDoctors.getString("gender") != null && rsDoctors.getString("gender").equalsIgnoreCase("female") ? "ff69b4" : "1a76d2") + 
                            "&color=fff&size=400";
                %>
                <div class="doctor-card-large">
                    <div class="doctor-header-large">
                        <img src="<%= avatarUrl %>" alt="<%= rsDoctors.getString("doctor_name") %>" class="doctor-avatar-large">
                        <div class="doctor-info-large">
                            <h4 class="hospital-name mb-1"><%= rsDoctors.getString("doctor_name") %></h4>
                            <p class="hospital-location mb-2"><%= rsDoctors.getString("specialization") %></p>
                            <div class="doctor-rating-large">
                                <i class="fas fa-thumbs-up me-2"></i>
                                4.8 (850+ Reviews)
                            </div>
                        </div>
                    </div>
                    
                    <div class="doctor-stats-large">
                        <div class="doctor-stat-large">
                            <div class="doctor-stat-icon">
                                <i class="fas fa-user"></i>
                            </div>
                            <div class="doctor-stat-content">
                                <h4>Gender</h4>
                                <p><%= rsDoctors.getString("gender") != null ? rsDoctors.getString("gender") : "N/A" %></p>
                            </div>
                        </div>
                        
                        <div class="doctor-stat-large">
                            <div class="doctor-stat-icon">
                                <i class="fas fa-phone"></i>
                            </div>
                            <div class="doctor-stat-content">
                                <h4>Contact</h4>
                                <p><%= rsDoctors.getString("contact") != null ? rsDoctors.getString("contact") : "N/A" %></p>
                            </div>
                        </div>
                        
                        <div class="doctor-stat-large">
                            <div class="doctor-stat-icon">
                                <i class="fas fa-envelope"></i>
                            </div>
                            <div class="doctor-stat-content">
                                <h4>Email</h4>
                                <p><%= rsDoctors.getString("email") %></p>
                            </div>
                        </div>
                        
                        <div class="doctor-stat-large">
                            <div class="doctor-stat-icon">
                                <i class="fas fa-clock"></i>
                            </div>
                            <div class="doctor-stat-content">
                                <h4>Available</h4>
                                <p style="color: var(--medi-primary); font-weight: 700;">Today</p>
                            </div>
                        </div>
                    </div>
                    
                    <div class="hospital-actions">
                        <form method="post" action="cfm1.jsp" style="margin: 0;">
                            <input type="hidden" name="doctor_id" value="<%= rsDoctors.getInt("doctor_id") %>">
                            <input type="hidden" name="hospital_id" value="<%= selectedHospitalId %>">
                            <button type="submit" class="btn-book">
                                <i class="fas fa-calendar-check me-2"></i>Book Appointment
                            </button>
                        </form>
                    </div>
                </div>
                <%
                    }
                %>
            </div>
            <%
                    }
                    rsDoctors.close();
                    psDoctors.close();
                }
            %>
        </div>
        <%
                }
            } catch (Exception e) {
        %>
        <div class="search-section" style="border-color: #FCA5A5; background-color: #FEF2F2;">
            <div class="d-flex align-items-center gap-3 text-danger">
                <i class="fas fa-exclamation-triangle"></i>
                <h3 class="section-title text-danger">Error Loading Data</h3>
            </div>
            <p class="mt-2 text-danger"><%= e.getMessage() %></p>
        </div>
        <%
                e.printStackTrace();
            } finally {
                if (con != null) con.close();
            }
        %>
    </div>

    <!-- Footer -->
    <footer class="medi-footer">
        <div class="container">
            <p class="mb-0">
                <i class="fas fa-heartbeat me-1" style="color: var(--medi-primary);"></i>
                &copy; 2023 CareSuite. Providing compassionate healthcare solutions.
            </p>
        </div>
    </footer>

    <!-- JavaScript Libraries -->
    <script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/js/bootstrap.bundle.min.js"></script>

    <script>
        function clearFilters() {
            window.location.href = 'Bookappointment.jsp';
        }
        
        // Add animation to hospital cards
        document.addEventListener('DOMContentLoaded', function() {
            const cards = document.querySelectorAll('.hospital-card, .doctor-card-large');
            cards.forEach((card, index) => {
                card.style.opacity = '0';
                card.style.transform = 'translateY(20px)';
                
                setTimeout(() => {
                    card.style.transition = 'all 0.5s ease';
                    card.style.opacity = '1';
                    card.style.transform = 'translateY(0)';
                }, index * 100);
            });
        });
    </script>
</body>
</html>

<%!
// Helper method to build query string for pagination
public String getQueryString(HttpServletRequest request, int page) {
    StringBuilder query = new StringBuilder();
    String search = request.getParameter("search");
    String specialization = request.getParameter("specialization");
    String location = request.getParameter("location");
    
    if (search != null && !search.trim().isEmpty()) {
        query.append("search=").append(java.net.URLEncoder.encode(search)).append("&");
    }
    if (specialization != null && !specialization.trim().isEmpty()) {
        query.append("specialization=").append(java.net.URLEncoder.encode(specialization)).append("&");
    }
    if (location != null && !location.trim().isEmpty()) {
        query.append("location=").append(java.net.URLEncoder.encode(location)).append("&");
    }
    
    query.append("page=").append(page);
    return query.toString();
}
%>