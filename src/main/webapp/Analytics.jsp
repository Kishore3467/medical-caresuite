<%@ page language="java" contentType="text/html; charset=UTF-8" %>
<!DOCTYPE html>
<html lang="en">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>CareSuite - Analytics & Insights Dashboard</title>
    <!-- Google Fonts -->
    <link
        href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800&amp;family=Poppins:wght@400;500;600;700&amp;display=swap"
        rel="stylesheet">
    <link href="https://fonts.googleapis.com/icon?family=Material+Icons+Outlined" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">

    <!-- Chart.js for analytics -->
    <script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.0/dist/chart.umd.min.js"></script>
    
    <!-- Animation Libraries -->
    <script src="https://cdnjs.cloudflare.com/ajax/libs/gsap/3.12.2/gsap.min.js"></script>
    <script src="https://cdnjs.cloudflare.com/ajax/libs/gsap/3.12.2/ScrollTrigger.min.js"></script>

    <style>
        /* CSS Variables for Theme */
        :root {
            --primary: #8CB369;
            --primary-hover: #5B8C5A;
            --primary-glow: rgba(140, 179, 105, 0.6);
            --primary-light: rgba(140, 179, 105, 0.2);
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
            --transition-speed: 0.3s;
            
            /* Role-specific colors */
            --patient-color: #8CB369;
            --doctor-color: #4299e1;
            --lab-color: #9f7aea;
            --pharmacy-color: #ed8936;
            --hospital-color: #f56565;
        }

        /* Dark Mode Variables */
        .dark-mode {
            --background-color: var(--background-dark);
            --surface-color: var(--surface-dark);
            --text-color: var(--text-dark);
            --text-gray-color: var(--text-gray-dark);
            --border-color: var(--border-dark);
        }

        /* Light Mode Variables */
        .light-mode {
            --background-color: var(--background-light);
            --surface-color: var(--surface-light);
            --text-color: var(--text-light);
            --text-gray-color: var(--text-gray-light);
            --border-color: var(--border-light);
        }

        /* Base Styles */
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        html {
            scroll-behavior: smooth;
        }

        body {
            font-family: 'Inter', sans-serif;
            background-color: var(--background-color);
            color: var(--text-color);
            transition: background-color 0.5s ease, color 0.5s ease;
            line-height: 1.6;
            overflow-x: hidden;
        }

        h1, h2, h3, h4, h5, h6 {
            font-family: 'Poppins', sans-serif;
            font-weight: 700;
            color: var(--text-color);
        }

        a {
            text-decoration: none;
            color: inherit;
        }

        .container {
            width: 100%;
            max-width: 1400px;
            margin: 0 auto;
            padding: 0 1rem;
        }

        @media (min-width: 640px) {
            .container { padding: 0 1.5rem; }
        }
        @media (min-width: 1024px) {
            .container { padding: 0 2rem; }
        }

        /* Utility Classes */
        .text-center { text-align: center; }
        .d-flex { display: flex; }
        .align-items-center { align-items: center; }
        .justify-content-between { justify-content: space-between; }
        .flex-column { flex-direction: column; }
        .flex-wrap { flex-wrap: wrap; }
        .gap-1 { gap: 0.25rem; }
        .gap-2 { gap: 0.5rem; }
        .gap-3 { gap: 0.75rem; }
        .gap-4 { gap: 1rem; }
        .gap-5 { gap: 1.25rem; }
        .gap-6 { gap: 1.5rem; }
        .mb-1 { margin-bottom: 0.25rem; }
        .mb-2 { margin-bottom: 0.5rem; }
        .mb-3 { margin-bottom: 0.75rem; }
        .mb-4 { margin-bottom: 1rem; }
        .mb-5 { margin-bottom: 1.25rem; }
        .mb-6 { margin-bottom: 1.5rem; }
        .mb-8 { margin-bottom: 2rem; }
        .mb-10 { margin-bottom: 2.5rem; }
        .mb-12 { margin-bottom: 3rem; }
        .mt-1 { margin-top: 0.25rem; }
        .mt-2 { margin-top: 0.5rem; }
        .mt-3 { margin-top: 0.75rem; }
        .mt-4 { margin-top: 1rem; }
        .mt-5 { margin-top: 1.25rem; }
        .mt-6 { margin-top: 1.5rem; }
        .mt-8 { margin-top: 2rem; }
        .p-1 { padding: 0.25rem; }
        .p-2 { padding: 0.5rem; }
        .p-3 { padding: 0.75rem; }
        .p-4 { padding: 1rem; }
        .p-5 { padding: 1.25rem; }
        .text-primary { color: var(--primary) !important; }
        .text-muted { color: var(--text-gray-color) !important; }
        .bg-primary { background-color: var(--primary) !important; }
        .font-bold { font-weight: 700 !important; }
        .text-sm { font-size: 0.875rem !important; }
        .text-base { font-size: 1rem !important; }
        .text-lg { font-size: 1.125rem !important; }
        .text-xl { font-size: 1.25rem !important; }
        .text-2xl { font-size: 1.5rem !important; }
        .text-3xl { font-size: 1.875rem !important; }
        .text-4xl { font-size: 2.25rem !important; }
        .display-3 { font-size: 3.5rem !important; }
        .display-4 { font-size: 3rem !important; }
        .tracking-widest { letter-spacing: 0.1em; }
        .uppercase { text-transform: uppercase; }

        /* Modern Header CSS */
        .modern-header {
            position: sticky;
            top: 0;
            z-index: 1000;
            background: #f4f7fa;
            transition: all 0.3s ease;
        }

        .dark-mode .modern-header {
            background: rgba(17, 24, 39, 0.95);
            backdrop-filter: blur(10px);
            box-shadow: 0 2px 20px rgba(0, 0, 0, 0.2);
        }

        .compact-nav {
            padding: 12px 0;
        }

        .compact-nav .container {
            display: flex;
            align-items: center;
            justify-content: space-between;
            max-width: 1280px;
            margin: 0 auto;
            padding: 0 1rem;
        }

        .logo {
            display: flex;
            align-items: center;
            gap: 8px;
            text-decoration: none;
        }

        .logo-img {
            height: 60px;
            width: auto;
            object-fit: contain;
        }

        .logo-text {
            display: inline-flex;
            align-items: center;
            white-space: nowrap;
        }

        .logo-primary {
            font-weight: 700;
            font-size: 1.2rem;
            color: #0d6efd;
        }

        .logo-secondary {
            font-weight: 700;
            font-size: 1.2rem;
            color: #198754;
            margin-left: 2px;
        }

        .desktop-nav {
            display: none;
            align-items: center;
            justify-content: center;
            flex: 1;
            margin: 0 2rem;
        }

        @media (min-width: 1024px) {
            .desktop-nav { display: flex; }
        }

        .nav-links {
            display: flex;
            gap: 8px;
        }

        .nav-link {
            display: flex;
            align-items: center;
            gap: 8px;
            padding: 8px 20px;
            font-size: 1rem;
            font-weight: 500;
            color: var(--text-gray-color);
            border-radius: 8px;
            transition: all 0.2s ease;
            text-decoration: none;
        }

        .nav-link:hover {
            color: var(--text-color);
            background: var(--surface-color);
        }

        .nav-link.active {
            color: var(--primary);
            background: rgba(140, 179, 105, 0.1);
        }

        .nav-actions {
            display: flex;
            align-items: center;
            gap: 12px;
            flex-shrink: 0;
        }

        .btn-login {
            display: flex;
            align-items: center;
            gap: 6px;
            padding: 8px 16px;
            font-size: 0.875rem;
            font-weight: 500;
            color: var(--text-color);
            text-decoration: none;
            border-radius: 8px;
        }

        .btn-login:hover {
            background: var(--surface-color);
        }

        .btn-signup {
            background: var(--primary);
            color: white;
            padding: 8px 20px;
            border-radius: 8px;
            font-size: 0.875rem;
            font-weight: 600;
            text-decoration: none;
            transition: all 0.3s ease;
            box-shadow: 0 2px 8px rgba(140, 179, 105, 0.3);
        }

        .btn-signup:hover {
            background: var(--primary-hover);
            transform: translateY(-2px);
            box-shadow: 0 4px 12px rgba(140, 179, 105, 0.4);
        }

        .mobile-menu-btn {
            display: flex;
            align-items: center;
            justify-content: center;
            width: 40px;
            height: 40px;
            background: var(--surface-color);
            border: 1px solid var(--border-color);
            border-radius: 8px;
            color: var(--text-color);
            cursor: pointer;
        }

        @media (min-width: 1024px) {
            .mobile-menu-btn { display: none; }
        }

        .mobile-menu-overlay {
            position: fixed;
            top: 0;
            left: 0;
            right: 0;
            bottom: 0;
            background: rgba(0, 0, 0, 0.5);
            backdrop-filter: blur(4px);
            z-index: 1001;
            opacity: 0;
            visibility: hidden;
            transition: all 0.3s ease;
        }

        .mobile-menu-overlay.active {
            opacity: 1;
            visibility: visible;
        }

        .mobile-menu-content {
            position: absolute;
            top: 0;
            right: 0;
            width: 320px;
            height: 100%;
            background: var(--background-color);
            transform: translateX(100%);
            transition: transform 0.3s ease;
            box-shadow: -2px 0 20px rgba(0, 0, 0, 0.1);
        }

        .mobile-menu-overlay.active .mobile-menu-content {
            transform: translateX(0);
        }

        /* Analytics Hero Section */
        .analytics-hero-section {
            position: relative;
            padding: 60px 0;
            background: #8cb369 ;
            color: white;
            overflow: hidden;
        }

        .analytics-hero-content {
            text-align: center;
            position: relative;
            z-index: 2;
        }

        .analytics-hero-content h1 {
            color: white;
            font-size: 3rem;
            margin-bottom: 20px;
        }

        .analytics-hero-content p {
            font-size: 1.2rem;
            opacity: 0.9;
            max-width: 700px;
            margin: 0 auto;
        }

        .integrated-badge {
            display: inline-block;
            background: rgba(255, 255, 255, 0.2);
            backdrop-filter: blur(10px);
            padding: 8px 20px;
            border-radius: 40px;
            font-size: 0.9rem;
            margin-bottom: 20px;
            border: 1px solid rgba(255, 255, 255, 0.3);
        }

        /* Role Selector */
        .role-selector {
            background: var(--surface-color);
            border-bottom: 1px solid var(--border-color);
            padding: 20px 0;
            position: sticky;
            top: 80px;
            z-index: 100;
            backdrop-filter: blur(10px);
        }

        .role-tabs {
            display: flex;
            justify-content: center;
            gap: 15px;
            flex-wrap: wrap;
        }

        .role-tab {
            padding: 12px 30px;
            border-radius: 40px;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.3s ease;
            border: 2px solid transparent;
            background: var(--background-color);
            color: var(--text-color);
            box-shadow: 0 2px 8px var(--shadow-color);
        }

        .role-tab:hover {
            transform: translateY(-2px);
        }

        .role-tab.active {
            border-color: var(--primary);
            background: var(--primary);
            color: white;
        }

        .role-tab[data-role="patient"]:hover { border-color: var(--patient-color); }
        .role-tab[data-role="doctor"]:hover { border-color: var(--doctor-color); }
        .role-tab[data-role="lab"]:hover { border-color: var(--lab-color); }
        .role-tab[data-role="pharmacy"]:hover { border-color: var(--pharmacy-color); }
        .role-tab[data-role="hospital"]:hover { border-color: var(--hospital-color); }

        .role-tab.active[data-role="patient"] { background: var(--patient-color); border-color: var(--patient-color); }
        .role-tab.active[data-role="doctor"] { background: var(--doctor-color); border-color: var(--doctor-color); }
        .role-tab.active[data-role="lab"] { background: var(--lab-color); border-color: var(--lab-color); }
        .role-tab.active[data-role="pharmacy"] { background: var(--pharmacy-color); border-color: var(--pharmacy-color); }
        .role-tab.active[data-role="hospital"] { background: var(--hospital-color); border-color: var(--hospital-color); }

        /* Dashboard Sections */
        .dashboard-section {
            padding: 40px 0;
        }

        .role-dashboard {
            display: none;
        }

        .role-dashboard.active {
            display: block;
        }

        /* Stats Grid */
        .stats-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
            gap: 20px;
            margin-bottom: 30px;
        }

        .stat-card {
            background: var(--surface-color);
            border: 1px solid var(--border-color);
            border-radius: 16px;
            padding: 25px;
            transition: all 0.3s ease;
            position: relative;
            overflow: hidden;
        }

        .stat-card:hover {
            transform: translateY(-5px);
            box-shadow: 0 10px 30px var(--shadow-color);
            border-color: var(--primary);
        }

        .stat-icon {
            width: 50px;
            height: 50px;
            border-radius: 12px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1.5rem;
            margin-bottom: 15px;
        }

        .stat-icon.patient { background: rgba(140, 179, 105, 0.1); color: var(--patient-color); }
        .stat-icon.doctor { background: rgba(66, 153, 225, 0.1); color: var(--doctor-color); }
        .stat-icon.lab { background: rgba(159, 122, 234, 0.1); color: var(--lab-color); }
        .stat-icon.pharmacy { background: rgba(237, 137, 54, 0.1); color: var(--pharmacy-color); }
        .stat-icon.hospital { background: rgba(245, 101, 101, 0.1); color: var(--hospital-color); }

        .stat-value {
            font-size: 2rem;
            font-weight: 700;
            margin-bottom: 5px;
        }

        .stat-label {
            color: var(--text-gray-color);
            font-size: 0.9rem;
        }

        .stat-trend {
            position: absolute;
            top: 20px;
            right: 20px;
            padding: 4px 10px;
            border-radius: 20px;
            font-size: 0.8rem;
            font-weight: 600;
        }

        .trend-up { background: rgba(16, 185, 129, 0.1); color: #10b981; }
        .trend-down { background: rgba(239, 68, 68, 0.1); color: #ef4444; }

        /* Charts Grid */
        .charts-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(400px, 1fr));
            gap: 20px;
            margin-bottom: 30px;
        }

        .chart-card {
            background: var(--surface-color);
            border: 1px solid var(--border-color);
            border-radius: 16px;
            padding: 20px;
            transition: all 0.3s ease;
        }

        .chart-card:hover {
            box-shadow: 0 10px 30px var(--shadow-color);
        }

        .chart-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 20px;
        }

        .chart-title {
            font-size: 1.1rem;
            font-weight: 600;
        }

        .chart-period {
            padding: 4px 12px;
            background: var(--background-color);
            border-radius: 20px;
            font-size: 0.8rem;
            color: var(--text-gray-color);
        }

        .chart-container {
            position: relative;
            height: 300px;
        }

        /* Data Tables */
        .data-table-section {
            background: var(--surface-color);
            border: 1px solid var(--border-color);
            border-radius: 16px;
            padding: 20px;
            margin-top: 30px;
        }

        .table-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 20px;
        }

        .table-title {
            font-size: 1.2rem;
            font-weight: 600;
        }

        .table-actions {
            display: flex;
            gap: 10px;
        }

        .table-btn {
            padding: 8px 16px;
            border-radius: 8px;
            border: 1px solid var(--border-color);
            background: var(--background-color);
            cursor: pointer;
            transition: all 0.3s ease;
        }

        .table-btn:hover {
            background: var(--primary);
            color: white;
            border-color: var(--primary);
        }

        .data-table {
            width: 100%;
            border-collapse: collapse;
        }

        .data-table th {
            text-align: left;
            padding: 12px;
            background: var(--background-color);
            color: var(--text-gray-color);
            font-weight: 600;
            font-size: 0.9rem;
            border-bottom: 2px solid var(--border-color);
        }

        .data-table td {
            padding: 12px;
            border-bottom: 1px solid var(--border-color);
        }

        .data-table tr:hover {
            background: var(--background-color);
        }

        .status-badge {
            padding: 4px 12px;
            border-radius: 20px;
            font-size: 0.8rem;
            font-weight: 600;
            display: inline-block;
        }

        .status-completed { background: rgba(16, 185, 129, 0.1); color: #10b981; }
        .status-pending { background: rgba(245, 158, 11, 0.1); color: #f59e0b; }
        .status-cancelled { background: rgba(239, 68, 68, 0.1); color: #ef4444; }
        .status-confirmed { background: rgba(66, 153, 225, 0.1); color: #4299e1; }

        /* My Health Overview (Patient Specific) */
        .health-overview {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 20px;
            margin-bottom: 30px;
        }

        .health-card {
            background: var(--surface-color);
            border: 1px solid var(--border-color);
            border-radius: 16px;
            padding: 20px;
        }

        .health-card-title {
            font-size: 1.1rem;
            font-weight: 600;
            margin-bottom: 15px;
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .vital-signs {
            display: grid;
            grid-template-columns: repeat(2, 1fr);
            gap: 15px;
        }

        .vital-item {
            text-align: center;
            padding: 15px;
            background: var(--background-color);
            border-radius: 12px;
        }

        .vital-value {
            font-size: 1.8rem;
            font-weight: 700;
            color: var(--primary);
            margin-bottom: 5px;
        }

        .vital-label {
            font-size: 0.9rem;
            color: var(--text-gray-color);
        }

        .recent-report-item {
            display: flex;
            align-items: center;
            justify-content: space-between;
            padding: 12px;
            background: var(--background-color);
            border-radius: 8px;
            margin-bottom: 10px;
        }

        .report-info {
            display: flex;
            align-items: center;
            gap: 12px;
        }

        .report-icon {
            width: 40px;
            height: 40px;
            background: rgba(140, 179, 105, 0.1);
            border-radius: 8px;
            display: flex;
            align-items: center;
            justify-content: center;
            color: var(--primary);
        }

        .report-details h4 {
            font-size: 1rem;
            margin-bottom: 2px;
        }

        .report-details p {
            font-size: 0.8rem;
            color: var(--text-gray-color);
        }

        .report-actions {
            display: flex;
            gap: 8px;
        }

        .report-btn {
            padding: 6px 12px;
            border-radius: 6px;
            border: none;
            cursor: pointer;
            font-size: 0.8rem;
            transition: all 0.3s ease;
        }

        .report-btn-view {
            background: var(--primary);
            color: white;
        }

        .report-btn-download {
            background: var(--background-color);
            color: var(--text-color);
            border: 1px solid var(--border-color);
        }

        /* Appointment List */
        .appointment-list {
            margin-top: 20px;
        }

        .appointment-item {
            display: flex;
            align-items: center;
            gap: 15px;
            padding: 15px;
            background: var(--background-color);
            border-radius: 12px;
            margin-bottom: 10px;
            transition: all 0.3s ease;
        }

        .appointment-item:hover {
            transform: translateX(5px);
            border-left: 4px solid var(--primary);
        }

        .appointment-date {
            text-align: center;
            min-width: 60px;
        }

        .appointment-date .day {
            font-size: 1.5rem;
            font-weight: 700;
            color: var(--primary);
            line-height: 1.2;
        }

        .appointment-date .month {
            font-size: 0.8rem;
            color: var(--text-gray-color);
        }

        .appointment-info {
            flex: 1;
        }

        .appointment-info h4 {
            font-size: 1rem;
            margin-bottom: 4px;
        }

        .appointment-info p {
            font-size: 0.9rem;
            color: var(--text-gray-color);
        }

        .appointment-attachments {
            display: flex;
            gap: 5px;
            margin-top: 5px;
        }

        .attachment-badge {
            background: rgba(140, 179, 105, 0.1);
            color: var(--primary);
            padding: 2px 8px;
            border-radius: 12px;
            font-size: 0.7rem;
        }

        /* Doctor's Schedule */
        .schedule-grid {
            display: grid;
            grid-template-columns: repeat(7, 1fr);
            gap: 10px;
            margin-top: 20px;
        }

        .schedule-day {
            background: var(--background-color);
            border-radius: 12px;
            padding: 15px;
            text-align: center;
        }

        .schedule-day-name {
            font-weight: 600;
            margin-bottom: 10px;
            color: var(--primary);
        }

        .schedule-appointments {
            font-size: 0.9rem;
        }

        .schedule-appointment {
            padding: 5px;
            background: var(--surface-color);
            border-radius: 6px;
            margin-bottom: 5px;
            font-size: 0.8rem;
        }

        /* Lab Performance */
        .lab-metrics {
            display: grid;
            grid-template-columns: repeat(3, 1fr);
            gap: 20px;
            margin-bottom: 30px;
        }

        .metric-card {
            background: var(--surface-color);
            border: 1px solid var(--border-color);
            border-radius: 12px;
            padding: 20px;
            text-align: center;
        }

        .metric-value {
            font-size: 2rem;
            font-weight: 700;
            color: var(--lab-color);
            margin-bottom: 5px;
        }

        .metric-label {
            color: var(--text-gray-color);
            font-size: 0.9rem;
        }

        .test-category {
            margin-bottom: 20px;
        }

        .test-category h4 {
            margin-bottom: 10px;
            font-size: 1rem;
        }

        .test-item {
            display: flex;
            justify-content: space-between;
            padding: 8px 0;
            border-bottom: 1px solid var(--border-color);
        }

        /* Pharmacy Metrics */
        .pharmacy-metrics {
            display: grid;
            grid-template-columns: repeat(4, 1fr);
            gap: 20px;
            margin-bottom: 30px;
        }

        .top-medicine-item {
            display: flex;
            align-items: center;
            justify-content: space-between;
            padding: 10px;
            background: var(--background-color);
            border-radius: 8px;
            margin-bottom: 8px;
        }

        .medicine-name {
            font-weight: 500;
        }

        .medicine-sales {
            color: var(--pharmacy-color);
            font-weight: 600;
        }

        /* Hospital Admin Metrics */
        .hospital-metrics {
            display: grid;
            grid-template-columns: repeat(4, 1fr);
            gap: 20px;
            margin-bottom: 30px;
        }

        .revenue-breakdown {
            display: grid;
            grid-template-columns: repeat(2, 1fr);
            gap: 15px;
            margin-top: 20px;
        }

        .revenue-item {
            background: var(--background-color);
            padding: 15px;
            border-radius: 12px;
            text-align: center;
        }

        .revenue-item .label {
            font-size: 0.9rem;
            color: var(--text-gray-color);
            margin-bottom: 5px;
        }

        .revenue-item .value {
            font-size: 1.3rem;
            font-weight: 700;
        }

        .revenue-item .value.patient { color: var(--patient-color); }
        .revenue-item .value.doctor { color: var(--doctor-color); }
        .revenue-item .value.lab { color: var(--lab-color); }
        .revenue-item .value.pharmacy { color: var(--pharmacy-color); }

        /* Dark Mode Toggle */
        .dark-mode-toggle {
            position: fixed;
            bottom: 2rem;
            right: 2rem;
            width: 50px;
            height: 50px;
            border-radius: 50%;
            background-color: var(--primary);
            color: white;
            display: flex;
            align-items: center;
            justify-content: center;
            cursor: pointer;
            box-shadow: 0 4px 12px rgba(0, 0, 0, 0.2);
            z-index: 100;
            transition: all var(--transition-speed) ease;
            animation: togglePulse 2s infinite;
        }

        /* Footer */
        .elite-footer {
            background: #0f172a;
            color: #94a3b8;
            padding: 100px 0 50px;
            border-top: 1px solid rgba(255, 255, 255, 0.05);
        }

        .footer-grid-elite {
            display: grid;
            grid-template-columns: 2fr 1fr 1fr 1.5fr;
            gap: 60px;
        }

        .footer-bottom-elite {
            margin-top: 80px;
            padding-top: 40px;
            border-top: 1px solid rgba(255, 255, 255, 0.05);
            display: flex;
            justify-content: space-between;
            align-items: center;
        }

        .footer-links {
            list-style: none;
            padding: 0;
            margin: 0;
        }

        .footer-links li a {
            color: #94a3b8;
            text-decoration: none;
            transition: all 0.3s ease;
            display: inline-block;
            font-size: 0.95rem;
        }

        .footer-links li a:hover {
            color: var(--primary);
            transform: translateX(5px);
        }

        .social-icon {
            display: flex;
            align-items: center;
            justify-content: center;
            width: 40px;
            height: 40px;
            background: rgba(255,255,255,0.05);
            border-radius: 50%;
            color: #94a3b8;
            transition: all 0.3s ease;
            text-decoration: none;
        }

        .social-icon:hover {
            background: var(--primary);
            color: white;
            transform: translateY(-3px);
        }

        /* Animations */
        @keyframes float {
            0%, 100% { transform: translateY(0); }
            50% { transform: translateY(-20px); }
        }

        @keyframes togglePulse {
            0%, 100% { box-shadow: 0 0 20px rgba(140, 179, 105, 0.5); }
            50% { box-shadow: 0 0 40px rgba(140, 179, 105, 0.8); }
        }

        /* Scroll Progress */
        .scroll-progress {
            position: fixed;
            top: 0;
            left: 0;
            width: 0%;
            height: 4px;
            background: var(--primary);
            z-index: 1000;
        }

        /* Responsive */
        @media (max-width: 1024px) {
            .charts-grid {
                grid-template-columns: 1fr;
            }
            
            .health-overview {
                grid-template-columns: 1fr;
            }
            
            .lab-metrics,
            .pharmacy-metrics,
            .hospital-metrics {
                grid-template-columns: repeat(2, 1fr);
            }
            
            .footer-grid-elite {
                grid-template-columns: repeat(2, 1fr);
            }
        }

        @media (max-width: 768px) {
            .stats-grid {
                grid-template-columns: 1fr;
            }
            
            .lab-metrics,
            .pharmacy-metrics,
            .hospital-metrics {
                grid-template-columns: 1fr;
            }
            
            .revenue-breakdown {
                grid-template-columns: 1fr;
            }
            
            .footer-grid-elite {
                grid-template-columns: 1fr;
            }
        }
    </style>
</head>

<body class="light-mode">
    <!-- Dark Mode Toggle -->
    <div class="dark-mode-toggle" id="darkModeToggle">
        <span class="material-icons-outlined" id="darkModeIcon">dark_mode</span>
    </div>

    <!-- Modern Header -->
    <header class="modern-header">
        <nav class="compact-nav">
            <div class="container">
                <div class="logo d-flex align-items-center">
                    <img src="<%= request.getContextPath() %>/uploads/caresuite_logo.png" alt="CareSuite Logo"
                        class="logo-img">
                    <span class="logo-text ms-2">
                        <span class="logo-primary">Care</span><span class="logo-secondary">Suite</span>
                    </span>
                </div>

                <div class="desktop-nav">
                    <div class="nav-links">
                        <a href="index.jsp" class="nav-link">
                            <span class="material-icons-outlined">home</span>
                            Home
                        </a>
                        <a href="features.jsp" class="nav-link">
                            <span class="material-icons-outlined">featured_play_list</span>
                            Features
                        </a>
                        <a href="pricing.jsp" class="nav-link">
                            <span class="material-icons-outlined">currency_pound</span>
                            Pricing
                        </a>
                        <a href="About_us.jsp" class="nav-link">
                            <span class="material-icons-outlined">groups</span>
                            About
                        </a>
                        <a href="Contact_us.jsp" class="nav-link">
                            <span class="material-icons-outlined">contact_support</span>
                            Contact
                        </a>
                    </div>
                </div>

                <div class="nav-actions">
                    <a href="login.jsp" class="btn-login">
                        <span class="material-icons-outlined">login</span>
                        Login
                    </a>
                    <a href="signup.jsp" class="btn-signup">
                        Get Started Free
                    </a>
                </div>

                <button class="mobile-menu-btn" id="mobileMenuBtn">
                    <span class="material-icons-outlined">menu</span>
                </button>
            </div>
        </nav>

        <div class="mobile-menu-overlay" id="mobileMenuOverlay">
            <div class="mobile-menu-content">
                <div class="mobile-menu-header">
                    <div class="logo d-flex align-items-center">
                        <img src="<%= request.getContextPath() %>/uploads/caresuite_logo.png" alt="CareSuite Logo"
                            class="logo-img">
                        <div class="logo-text ms-2">
                            <span class="logo-primary">Care</span>
                            <span class="logo-secondary">Suite</span>
                        </div>
                    </div>
                    <button class="mobile-menu-close" id="mobileMenuClose">
                        <span class="material-icons-outlined">close</span>
                    </button>
                </div>

                <div class="mobile-nav-links">
                    <a href="index.jsp" class="mobile-nav-link">
                        <span class="material-icons-outlined">home</span>
                        Home
                    </a>
                    <a href="features.jsp" class="mobile-nav-link">
                        <span class="material-icons-outlined">featured_play_list</span>
                        Features
                    </a>
                    <a href="pricing.jsp" class="mobile-nav-link">
                        <span class="material-icons-outlined">currency_pound</span>
                        Pricing
                    </a>
                    <a href="About_us.jsp" class="mobile-nav-link">
                        <span class="material-icons-outlined">groups</span>
                        About
                    </a>
                    <a href="Contact_us.jsp" class="mobile-nav-link">
                        <span class="material-icons-outlined">contact_support</span>
                        Contact
                    </a>

                    <div class="mobile-menu-divider"></div>

                    <a href="login.jsp" class="mobile-nav-link">
                        <span class="material-icons-outlined">login</span>
                        Login
                    </a>
                    <a href="signup.jsp" class="btn-signup-mobile">
                        Get Started Free
                    </a>
                </div>
            </div>
        </div>
    </header>

    <!-- Analytics Hero Section -->
    <section class="analytics-hero-section">
        <div class="container">
            <div class="analytics-hero-content">
                <span class="integrated-badge">
                    <i class="fas fa-database me-2"></i>
                    Integrated Data from All Sources
                </span>
                <h1>Unified Healthcare Analytics</h1>
                <p>Comprehensive insights across patients, doctors, labs, pharmacy, and hospital operations - all in one place</p>
            </div>
        </div>
    </section>

    <!-- Role Selector -->
    <div class="role-selector">
        <div class="container">
            <div class="role-tabs">
                <div class="role-tab active" data-role="patient" onclick="switchRole('patient')">
                    <i class="fas fa-user me-2"></i>Patient View
                </div>
                <div class="role-tab" data-role="doctor" onclick="switchRole('doctor')">
                    <i class="fas fa-user-md me-2"></i>Doctor View
                </div>
                <div class="role-tab" data-role="lab" onclick="switchRole('lab')">
                    <i class="fas fa-flask me-2"></i>Lab View
                </div>
                <div class="role-tab" data-role="pharmacy" onclick="switchRole('pharmacy')">
                    <i class="fas fa-pills me-2"></i>Pharmacy View
                </div>
                <div class="role-tab" data-role="hospital" onclick="switchRole('hospital')">
                    <i class="fas fa-hospital me-2"></i>Hospital Admin
                </div>
            </div>
        </div>
    </div>

    <!-- Patient Dashboard -->
    <div class="dashboard-section" id="patientDashboard">
        <div class="container">
            <!-- Quick Stats -->
            <div class="stats-grid">
                <div class="stat-card">
                    <div class="stat-icon patient">
                        <i class="fas fa-calendar-check"></i>
                    </div>
                    <div class="stat-value">6</div>
                    <div class="stat-label">Upcoming Appointments</div>
                    <div class="stat-trend trend-up">
                        <i class="fas fa-arrow-up me-1"></i>+2 next week
                    </div>
                </div>
                <div class="stat-card">
                    <div class="stat-icon patient">
                        <i class="fas fa-flask"></i>
                    </div>
                    <div class="stat-value">3</div>
                    <div class="stat-label">Pending Lab Results</div>
                    <div class="stat-trend">
                        <i class="fas fa-clock me-1"></i>2 in progress
                    </div>
                </div>
                <div class="stat-card">
                    <div class="stat-icon patient">
                        <i class="fas fa-pills"></i>
                    </div>
                    <div class="stat-value">4</div>
                    <div class="stat-label">Active Prescriptions</div>
                    <div class="stat-trend trend-down">
                        <i class="fas fa-arrow-down me-1"></i>1 expiring soon
                    </div>
                </div>
                <div class="stat-card">
                    <div class="stat-icon patient">
                        <i class="fas fa-file-medical"></i>
                    </div>
                    <div class="stat-value">12</div>
                    <div class="stat-label">Medical Reports</div>
                    <div class="stat-trend">
                        <i class="fas fa-file-pdf me-1"></i>3 new
                    </div>
                </div>
            </div>

            <!-- My Health Overview -->
            <div class="health-overview">
                <!-- Vital Signs -->
                <div class="health-card">
                    <div class="health-card-title">
                        <i class="fas fa-heartbeat text-primary"></i>
                        <span>Recent Vital Signs</span>
                    </div>
                    <div class="vital-signs">
                        <div class="vital-item">
                            <div class="vital-value">118/72</div>
                            <div class="vital-label">Blood Pressure</div>
                        </div>
                        <div class="vital-item">
                            <div class="vital-value">72</div>
                            <div class="vital-label">Heart Rate (bpm)</div>
                        </div>
                        <div class="vital-item">
                            <div class="vital-value">98.6</div>
                            <div class="vital-label">Temperature (°F)</div>
                        </div>
                        <div class="vital-item">
                            <div class="vital-value">98%</div>
                            <div class="vital-label">O2 Saturation</div>
                        </div>
                    </div>
                    <div class="mt-4">
                        <div class="d-flex justify-content-between align-items-center">
                            <span class="text-sm text-muted">Last updated: Today 9:30 AM</span>
                            <button class="btn-login" style="padding: 6px 12px;">View History</button>
                        </div>
                    </div>
                </div>

                <!-- Recent Reports -->
                <div class="health-card">
                    <div class="health-card-title">
                        <i class="fas fa-file-alt text-primary"></i>
                        <span>Recent Lab Reports</span>
                    </div>
                    <div class="recent-report-item">
                        <div class="report-info">
                            <div class="report-icon">
                                <i class="fas fa-file-pdf"></i>
                            </div>
                            <div class="report-details">
                                <h4>Complete Blood Count</h4>
                                <p>Mar 15, 2024 • Dr. Sarah Wilson</p>
                            </div>
                        </div>
                        <div class="report-actions">
                            <button class="report-btn report-btn-view">
                                <i class="fas fa-eye"></i>
                            </button>
                            <button class="report-btn report-btn-download">
                                <i class="fas fa-download"></i>
                            </button>
                        </div>
                    </div>
                    <div class="recent-report-item">
                        <div class="report-info">
                            <div class="report-icon">
                                <i class="fas fa-file-pdf"></i>
                            </div>
                            <div class="report-details">
                                <h4>Lipid Panel</h4>
                                <p>Mar 10, 2024 • Dr. Michael Chen</p>
                            </div>
                        </div>
                        <div class="report-actions">
                            <button class="report-btn report-btn-view">
                                <i class="fas fa-eye"></i>
                            </button>
                            <button class="report-btn report-btn-download">
                                <i class="fas fa-download"></i>
                            </button>
                        </div>
                    </div>
                    <div class="recent-report-item">
                        <div class="report-info">
                            <div class="report-icon">
                                <i class="fas fa-file-pdf"></i>
                            </div>
                            <div class="report-details">
                                <h4>Vitamin D Test</h4>
                                <p>Mar 5, 2024 • Dr. Emily Brown</p>
                            </div>
                        </div>
                        <div class="report-actions">
                            <button class="report-btn report-btn-view">
                                <i class="fas fa-eye"></i>
                            </button>
                            <button class="report-btn report-btn-download">
                                <i class="fas fa-download"></i>
                            </button>
                        </div>
                    </div>
                    <button class="btn-signup mt-3" style="width: 100%;">View All Reports</button>
                </div>
            </div>

            <!-- Charts -->
            <div class="charts-grid">
                <div class="chart-card">
                    <div class="chart-header">
                        <span class="chart-title">Health Trends - Last 6 Months</span>
                        <span class="chart-period">Blood Pressure</span>
                    </div>
                    <div class="chart-container">
                        <canvas id="patientHealthChart"></canvas>
                    </div>
                </div>
                <div class="chart-card">
                    <div class="chart-header">
                        <span class="chart-title">Appointment History</span>
                        <span class="chart-period">2024</span>
                    </div>
                    <div class="chart-container">
                        <canvas id="patientAppointmentsChart"></canvas>
                    </div>
                </div>
            </div>

            <!-- Upcoming Appointments -->
            <div class="data-table-section">
                <div class="table-header">
                    <div class="table-title">Upcoming Appointments</div>
                    <div class="table-actions">
                        <button class="table-btn" onclick="scheduleAppointment()">
                            <i class="fas fa-plus me-2"></i>Schedule New
                        </button>
                    </div>
                </div>
                <div class="appointment-list">
                    <div class="appointment-item">
                        <div class="appointment-date">
                            <div class="day">20</div>
                            <div class="month">MAR</div>
                        </div>
                        <div class="appointment-info">
                            <h4>Follow-up with Dr. Sarah Wilson</h4>
                            <p>10:30 AM • Room 204 • Cardiology</p>
                            <div class="appointment-attachments">
                                <span class="attachment-badge">
                                    <i class="fas fa-paperclip"></i> CBC Report
                                </span>
                                <span class="attachment-badge">
                                    <i class="fas fa-paperclip"></i> Lipid Panel
                                </span>
                            </div>
                        </div>
                        <div>
                            <span class="status-badge status-confirmed">Confirmed</span>
                        </div>
                    </div>
                    <div class="appointment-item">
                        <div class="appointment-date">
                            <div class="day">25</div>
                            <div class="month">MAR</div>
                        </div>
                        <div class="appointment-info">
                            <h4>Lab Tests with Dr. Michael Chen</h4>
                            <p>2:00 PM • Lab Center • Blood Work</p>
                        </div>
                        <div>
                            <span class="status-badge status-pending">Pending</span>
                        </div>
                    </div>
                    <div class="appointment-item">
                        <div class="appointment-date">
                            <div class="day">02</div>
                            <div class="month">APR</div>
                        </div>
                        <div class="appointment-info">
                            <h4>Annual Physical with Dr. Emily Brown</h4>
                            <p>9:00 AM • Room 105 • General Medicine</p>
                        </div>
                        <div>
                            <span class="status-badge status-confirmed">Confirmed</span>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Prescription History -->
            <div class="data-table-section mt-4">
                <div class="table-header">
                    <div class="table-title">Active Prescriptions</div>
                    <div class="table-actions">
                        <button class="table-btn" onclick="refillPrescription()">
                            <i class="fas fa-sync-alt me-2"></i>Request Refill
                        </button>
                    </div>
                </div>
                <table class="data-table">
                    <thead>
                        <tr>
                            <th>Medicine</th>
                            <th>Dosage</th>
                            <th>Prescribed By</th>
                            <th>Date</th>
                            <th>Refills Left</th>
                            <th>Status</th>
                            <th>Actions</th>
                        </tr>
                    </thead>
                    <tbody>
                        <tr>
                            <td>Amoxicillin 500mg</td>
                            <td>3 times daily</td>
                            <td>Dr. Sarah Wilson</td>
                            <td>Mar 15, 2024</td>
                            <td>1</td>
                            <td><span class="status-badge status-completed">Active</span></td>
                            <td>
                                <button class="btn-login" style="padding: 4px 8px; font-size: 0.8rem;">Refill</button>
                            </td>
                        </tr>
                        <tr>
                            <td>Lisinopril 10mg</td>
                            <td>Once daily</td>
                            <td>Dr. Michael Chen</td>
                            <td>Mar 10, 2024</td>
                            <td>2</td>
                            <td><span class="status-badge status-completed">Active</span></td>
                            <td>
                                <button class="btn-login" style="padding: 4px 8px; font-size: 0.8rem;">Refill</button>
                            </td>
                        </tr>
                        <tr>
                            <td>Ibuprofen 400mg</td>
                            <td>As needed</td>
                            <td>Dr. Emily Brown</td>
                            <td>Mar 5, 2024</td>
                            <td>0</td>
                            <td><span class="status-badge status-pending">Expiring</span></td>
                            <td>
                                <button class="btn-signup" style="padding: 4px 8px; font-size: 0.8rem;">Renew</button>
                            </td>
                        </tr>
                    </tbody>
                </table>
            </div>
        </div>
    </div>

    <!-- Doctor Dashboard -->
    <div class="dashboard-section" id="doctorDashboard" style="display: none;">
        <div class="container">
            <!-- Quick Stats -->
            <div class="stats-grid">
                <div class="stat-card">
                    <div class="stat-icon doctor">
                        <i class="fas fa-calendar-check"></i>
                    </div>
                    <div class="stat-value">12</div>
                    <div class="stat-label">Today's Appointments</div>
                    <div class="stat-trend">
                        <i class="fas fa-clock me-1"></i>8 remaining
                    </div>
                </div>
                <div class="stat-card">
                    <div class="stat-icon doctor">
                        <i class="fas fa-users"></i>
                    </div>
                    <div class="stat-value">847</div>
                    <div class="stat-label">Total Patients</div>
                    <div class="stat-trend trend-up">
                        <i class="fas fa-arrow-up me-1"></i>+23 this month
                    </div>
                </div>
                <div class="stat-card">
                    <div class="stat-icon doctor">
                        <i class="fas fa-flask"></i>
                    </div>
                    <div class="stat-value">15</div>
                    <div class="stat-label">Pending Lab Results</div>
                    <div class="stat-trend">
                        <i class="fas fa-hourglass me-1"></i>3 critical
                    </div>
                </div>
                <div class="stat-card">
                    <div class="stat-icon doctor">
                        <i class="fas fa-prescription"></i>
                    </div>
                    <div class="stat-value">23</div>
                    <div class="stat-label">Prescriptions Today</div>
                    <div class="stat-trend trend-up">
                        <i class="fas fa-arrow-up me-1"></i>+12% vs yesterday
                    </div>
                </div>
            </div>

            <!-- Charts -->
            <div class="charts-grid">
                <div class="chart-card">
                    <div class="chart-header">
                        <span class="chart-title">Patient Visits Trend</span>
                        <span class="chart-period">Last 30 Days</span>
                    </div>
                    <div class="chart-container">
                        <canvas id="doctorVisitsChart"></canvas>
                    </div>
                </div>
                <div class="chart-card">
                    <div class="chart-header">
                        <span class="chart-title">Diagnosis Distribution</span>
                        <span class="chart-period">Top Conditions</span>
                    </div>
                    <div class="chart-container">
                        <canvas id="doctorDiagnosisChart"></canvas>
                    </div>
                </div>
            </div>

            <!-- Today's Schedule -->
            <div class="data-table-section">
                <div class="table-header">
                    <div class="table-title">Today's Schedule</div>
                    <div class="table-actions">
                        <button class="table-btn" onclick="adjustSchedule()">
                            <i class="fas fa-clock me-2"></i>Adjust Schedule
                        </button>
                    </div>
                </div>
                <table class="data-table">
                    <thead>
                        <tr>
                            <th>Time</th>
                            <th>Patient</th>
                            <th>Type</th>
                            <th>Status</th>
                            <th>Wait Time</th>
                            <th>Attachments</th>
                            <th>Actions</th>
                        </tr>
                    </thead>
                    <tbody>
                        <tr>
                            <td>09:00 AM</td>
                            <td>John Doe</td>
                            <td>Follow-up</td>
                            <td><span class="status-badge status-completed">Completed</span></td>
                            <td>-</td>
                            <td><span class="attachment-badge">Lab Results</span></td>
                            <td><button class="btn-login" style="padding: 4px 8px;">View</button></td>
                        </tr>
                        <tr>
                            <td>09:30 AM</td>
                            <td>Jane Smith</td>
                            <td>New Patient</td>
                            <td><span class="status-badge status-confirmed">In Progress</span></td>
                            <td>5 min</td>
                            <td><span class="attachment-badge">Referral</span></td>
                            <td><button class="btn-login" style="padding: 4px 8px;">View</button></td>
                        </tr>
                        <tr>
                            <td>10:00 AM</td>
                            <td>Robert Johnson</td>
                            <td>Check-up</td>
                            <td><span class="status-badge status-pending">Waiting</span></td>
                            <td>15 min</td>
                            <td>-</td>
                            <td><button class="btn-login" style="padding: 4px 8px;">View</button></td>
                        </tr>
                        <tr>
                            <td>10:30 AM</td>
                            <td>Mary Wilson</td>
                            <td>Follow-up</td>
                            <td><span class="status-badge status-pending">Waiting</span></td>
                            <td>25 min</td>
                            <td><span class="attachment-badge">X-Ray</span></td>
                            <td><button class="btn-login" style="padding: 4px 8px;">View</button></td>
                        </tr>
                    </tbody>
                </table>
            </div>

            <!-- Pending Reviews -->
            <div class="data-table-section mt-4">
                <div class="table-header">
                    <div class="table-title">Pending Lab Results to Review</div>
                    <div class="table-actions">
                        <button class="table-btn" onclick="refreshPending()">
                            <i class="fas fa-sync-alt me-2"></i>Refresh
                        </button>
                    </div>
                </div>
                <table class="data-table">
                    <thead>
                        <tr>
                            <th>Patient</th>
                            <th>Test</th>
                            <th>Date</th>
                            <th>Status</th>
                            <th>Priority</th>
                            <th>Actions</th>
                        </tr>
                    </thead>
                    <tbody>
                        <tr>
                            <td>John Doe</td>
                            <td>Complete Blood Count</td>
                            <td>Today, 8:30 AM</td>
                            <td><span class="status-badge status-pending">Pending Review</span></td>
                            <td><span style="color: #ef4444;">High</span></td>
                            <td><button class="btn-signup" style="padding: 4px 8px;">Review</button></td>
                        </tr>
                        <tr>
                            <td>Jane Smith</td>
                            <td>Lipid Panel</td>
                            <td>Yesterday</td>
                            <td><span class="status-badge status-pending">Pending Review</span></td>
                            <td><span style="color: #f59e0b;">Medium</span></td>
                            <td><button class="btn-signup" style="padding: 4px 8px;">Review</button></td>
                        </tr>
                    </tbody>
                </table>
            </div>
        </div>
    </div>

    <!-- Lab Dashboard -->
    <div class="dashboard-section" id="labDashboard" style="display: none;">
        <div class="container">
            <!-- Lab Metrics -->
            <div class="lab-metrics">
                <div class="metric-card">
                    <div class="metric-value">156</div>
                    <div class="metric-label">Samples Today</div>
                </div>
                <div class="metric-card">
                    <div class="metric-value">42</div>
                    <div class="metric-label">In Progress</div>
                </div>
                <div class="metric-card">
                    <div class="metric-value">98</div>
                    <div class="metric-label">Completed Today</div>
                </div>
                <div class="metric-card">
                    <div class="metric-value">2.4hrs</div>
                    <div class="metric-label">Avg. Turnaround</div>
                </div>
                <div class="metric-card">
                    <div class="metric-value">8</div>
                    <div class="metric-label">Critical Results</div>
                </div>
                <div class="metric-card">
                    <div class="metric-value">99.8%</div>
                    <div class="metric-label">Accuracy Rate</div>
                </div>
            </div>

            <!-- Charts -->
            <div class="charts-grid">
                <div class="chart-card">
                    <div class="chart-header">
                        <span class="chart-title">Tests by Category</span>
                        <span class="chart-period">This Week</span>
                    </div>
                    <div class="chart-container">
                        <canvas id="labTestsChart"></canvas>
                    </div>
                </div>
                <div class="chart-card">
                    <div class="chart-header">
                        <span class="chart-title">Turnaround Time Trends</span>
                        <span class="chart-period">Last 7 Days</span>
                    </div>
                    <div class="chart-container">
                        <canvas id="labTurnaroundChart"></canvas>
                    </div>
                </div>
            </div>

            <!-- Test Categories -->
            <div class="data-table-section">
                <div class="table-header">
                    <div class="table-title">Tests by Category</div>
                    <div class="table-actions">
                        <button class="table-btn" onclick="exportLabData()">
                            <i class="fas fa-download me-2"></i>Export
                        </button>
                    </div>
                </div>
                <div class="test-category">
                    <h4>Hematology</h4>
                    <div class="test-item">
                        <span>Complete Blood Count</span>
                        <span>32 samples • 28 completed</span>
                    </div>
                    <div class="test-item">
                        <span>Hemoglobin A1c</span>
                        <span>18 samples • 15 completed</span>
                    </div>
                </div>
                <div class="test-category">
                    <h4>Chemistry</h4>
                    <div class="test-item">
                        <span>Lipid Panel</span>
                        <span>24 samples • 20 completed</span>
                    </div>
                    <div class="test-item">
                        <span>Comprehensive Metabolic Panel</span>
                        <span>15 samples • 12 completed</span>
                    </div>
                </div>
            </div>

            <!-- Critical Results -->
            <div class="data-table-section mt-4">
                <div class="table-header">
                    <div class="table-title">Critical Results - Immediate Attention</div>
                    <div class="table-actions">
                        <button class="table-btn" onclick="notifyDoctors()">
                            <i class="fas fa-bell me-2"></i>Notify All
                        </button>
                    </div>
                </div>
                <table class="data-table">
                    <thead>
                        <tr>
                            <th>Patient</th>
                            <th>Test</th>
                            <th>Result</th>
                            <th>Normal Range</th>
                            <th>Doctor</th>
                            <th>Time</th>
                            <th>Actions</th>
                        </tr>
                    </thead>
                    <tbody>
                        <tr style="background: rgba(239, 68, 68, 0.05);">
                            <td>Robert Johnson</td>
                            <td>Potassium</td>
                            <td style="color: #ef4444; font-weight: 600;">6.8 mEq/L</td>
                            <td>3.5-5.2</td>
                            <td>Dr. Sarah Wilson</td>
                            <td>10:15 AM</td>
                            <td><button class="btn-signup" style="padding: 4px 8px;">Notify</button></td>
                        </tr>
                        <tr style="background: rgba(239, 68, 68, 0.05);">
                            <td>Mary Brown</td>
                            <td>Glucose</td>
                            <td style="color: #ef4444; font-weight: 600;">245 mg/dL</td>
                            <td>70-140</td>
                            <td>Dr. Michael Chen</td>
                            <td>9:45 AM</td>
                            <td><button class="btn-signup" style="padding: 4px 8px;">Notify</button></td>
                        </tr>
                    </tbody>
                </table>
            </div>
        </div>
    </div>

    <!-- Pharmacy Dashboard -->
    <div class="dashboard-section" id="pharmacyDashboard" style="display: none;">
        <div class="container">
            <!-- Pharmacy Metrics -->
            <div class="pharmacy-metrics">
                <div class="metric-card">
                    <div class="metric-value">48</div>
                    <div class="metric-label">Prescriptions Today</div>
                </div>
                <div class="metric-card">
                    <div class="metric-value">$3,847</div>
                    <div class="metric-label">Today's Sales</div>
                </div>
                <div class="metric-card">
                    <div class="metric-value">12</div>
                    <div class="metric-label">Insurance Claims</div>
                </div>
                <div class="metric-card">
                    <div class="metric-value">23</div>
                    <div class="metric-label">Low Stock Items</div>
                </div>
            </div>

            <!-- Charts -->
            <div class="charts-grid">
                <div class="chart-card">
                    <div class="chart-header">
                        <span class="chart-title">Sales by Category</span>
                        <span class="chart-period">This Month</span>
                    </div>
                    <div class="chart-container">
                        <canvas id="pharmacySalesChart"></canvas>
                    </div>
                </div>
                <div class="chart-card">
                    <div class="chart-header">
                        <span class="chart-title">Top Selling Medicines</span>
                        <span class="chart-period">Last 30 Days</span>
                    </div>
                    <div class="chart-container">
                        <canvas id="pharmacyTopMedsChart"></canvas>
                    </div>
                </div>
            </div>

            <!-- Prescription Queue -->
            <div class="data-table-section">
                <div class="table-header">
                    <div class="table-title">Prescription Queue</div>
                    <div class="table-actions">
                        <button class="table-btn" onclick="processQueue()">
                            <i class="fas fa-play me-2"></i>Process Next
                        </button>
                    </div>
                </div>
                <table class="data-table">
                    <thead>
                        <tr>
                            <th>RX ID</th>
                            <th>Patient</th>
                            <th>Doctor</th>
                            <th>Medicines</th>
                            <th>Status</th>
                            <th>Insurance</th>
                            <th>Actions</th>
                        </tr>
                    </thead>
                    <tbody>
                        <tr>
                            <td><span class="prescription-id">RX-2024-1234</span></td>
                            <td>John Doe</td>
                            <td>Dr. Wilson</td>
                            <td>3 items</td>
                            <td><span class="status-badge status-pending">Pending</span></td>
                            <td>Blue Cross</td>
                            <td><button class="btn-signup" style="padding: 4px 8px;">Process</button></td>
                        </tr>
                        <tr>
                            <td><span class="prescription-id">RX-2024-1235</span></td>
                            <td>Jane Smith</td>
                            <td>Dr. Chen</td>
                            <td>2 items</td>
                            <td><span class="status-badge status-processing">Processing</span></td>
                            <td>Aetna</td>
                            <td><button class="btn-login" style="padding: 4px 8px;">View</button></td>
                        </tr>
                    </tbody>
                </table>
            </div>

            <!-- Low Stock Alert -->
            <div class="data-table-section mt-4">
                <div class="table-header">
                    <div class="table-title">Low Stock Alert - Reorder Needed</div>
                    <div class="table-actions">
                        <button class="table-btn" onclick="generatePO()">
                            <i class="fas fa-file-invoice me-2"></i>Generate PO
                        </button>
                    </div>
                </div>
                <div class="top-medicine-item">
                    <span class="medicine-name">Amoxicillin 500mg</span>
                    <span class="medicine-sales">35 units left</span>
                    <button class="stock-btn stock-btn-reorder">Reorder</button>
                </div>
                <div class="top-medicine-item">
                    <span class="medicine-name">Lisinopril 10mg</span>
                    <span class="medicine-sales">28 units left</span>
                    <button class="stock-btn stock-btn-reorder">Reorder</button>
                </div>
                <div class="top-medicine-item">
                    <span class="medicine-name">Ibuprofen 400mg</span>
                    <span class="medicine-sales">42 units left</span>
                    <button class="stock-btn stock-btn-reorder">Reorder</button>
                </div>
            </div>
        </div>
    </div>

    <!-- Hospital Admin Dashboard -->
    <div class="dashboard-section" id="hospitalDashboard" style="display: none;">
        <div class="container">
            <!-- Hospital Metrics -->
            <div class="hospital-metrics">
                <div class="metric-card">
                    <div class="metric-value">247</div>
                    <div class="metric-label">Patients Today</div>
                </div>
                <div class="metric-card">
                    <div class="metric-value">18</div>
                    <div class="metric-label">Active Doctors</div>
                </div>
                <div class="metric-card">
                    <div class="metric-value">94%</div>
                    <div class="metric-label">Bed Occupancy</div>
                </div>
                <div class="metric-card">
                    <div class="metric-value">3.2</div>
                    <div class="metric-label">Avg. Wait Time (hrs)</div>
                </div>
                <div class="metric-card">
                    <div class="metric-value">$124K</div>
                    <div class="metric-label">Daily Revenue</div>
                </div>
                <div class="metric-card">
                    <div class="metric-value">92%</div>
                    <div class="metric-label">Patient Satisfaction</div>
                </div>
                <div class="metric-card">
                    <div class="metric-value">45</div>
                    <div class="metric-label">Staff on Duty</div>
                </div>
                <div class="metric-card">
                    <div class="metric-value">8</div>
                    <div class="metric-label">Emergency Cases</div>
                </div>
            </div>

            <!-- Revenue Breakdown -->
            <div class="charts-grid">
                <div class="chart-card">
                    <div class="chart-header">
                        <span class="chart-title">Revenue by Department</span>
                        <span class="chart-period">This Month</span>
                    </div>
                    <div class="chart-container">
                        <canvas id="hospitalRevenueChart"></canvas>
                    </div>
                </div>
                <div class="chart-card">
                    <div class="chart-header">
                        <span class="chart-title">Patient Volume Trend</span>
                        <span class="chart-period">Last 30 Days</span>
                    </div>
                    <div class="chart-container">
                        <canvas id="hospitalVolumeChart"></canvas>
                    </div>
                </div>
            </div>

            <!-- Department Performance -->
            <div class="data-table-section">
                <div class="table-header">
                    <div class="table-title">Department Performance</div>
                    <div class="table-actions">
                        <button class="table-btn" onclick="exportReport()">
                            <i class="fas fa-download me-2"></i>Download Report
                        </button>
                    </div>
                </div>
                <table class="data-table">
                    <thead>
                        <tr>
                            <th>Department</th>
                            <th>Patients</th>
                            <th>Revenue</th>
                            <th>Avg. Wait Time</th>
                            <th>Satisfaction</th>
                            <th>Performance</th>
                        </tr>
                    </thead>
                    <tbody>
                        <tr>
                            <td>Emergency</td>
                            <td>124</td>
                            <td>$42,500</td>
                            <td>15 min</td>
                            <td>89%</td>
                            <td><span class="status-badge status-completed">Good</span></td>
                        </tr>
                        <tr>
                            <td>Cardiology</td>
                            <td>86</td>
                            <td>$38,200</td>
                            <td>45 min</td>
                            <td>94%</td>
                            <td><span class="status-badge status-completed">Excellent</span></td>
                        </tr>
                        <tr>
                            <td>Pediatrics</td>
                            <td>112</td>
                            <td>$31,800</td>
                            <td>30 min</td>
                            <td>96%</td>
                            <td><span class="status-badge status-completed">Excellent</span></td>
                        </tr>
                        <tr>
                            <td>Laboratory</td>
                            <td>245</td>
                            <td>$18,500</td>
                            <td>2.4 hrs</td>
                            <td>88%</td>
                            <td><span class="status-badge status-processing">Average</span></td>
                        </tr>
                        <tr>
                            <td>Pharmacy</td>
                            <td>187</td>
                            <td>$24,300</td>
                            <td>12 min</td>
                            <td>91%</td>
                            <td><span class="status-badge status-completed">Good</span></td>
                        </tr>
                    </tbody>
                </table>
            </div>

            <!-- Revenue Breakdown Cards -->
            <div class="revenue-breakdown">
                <div class="revenue-item">
                    <div class="label">Medical Services</div>
                    <div class="value patient">$78,450</div>
                </div>
                <div class="revenue-item">
                    <div class="label">Laboratory</div>
                    <div class="value lab">$18,500</div>
                </div>
                <div class="revenue-item">
                    <div class="label">Pharmacy</div>
                    <div class="value pharmacy">$24,300</div>
                </div>
                <div class="revenue-item">
                    <div class="label">Insurance</div>
                    <div class="value doctor">$32,750</div>
                </div>
            </div>

            <!-- Resource Allocation -->
            <div class="data-table-section mt-4">
                <div class="table-header">
                    <div class="table-title">Resource Allocation</div>
                    <div class="table-actions">
                        <button class="table-btn" onclick="optimizeResources()">
                            <i class="fas fa-chart-line me-2"></i>Optimize
                        </button>
                    </div>
                </div>
                <div class="stats-grid">
                    <div class="stat-card">
                        <div class="stat-icon hospital">
                            <i class="fas fa-procedures"></i>
                        </div>
                        <div class="stat-value">45/48</div>
                        <div class="stat-label">Beds Occupied</div>
                        <div class="stat-trend trend-up">94% capacity</div>
                    </div>
                    <div class="stat-card">
                        <div class="stat-icon hospital">
                            <i class="fas fa-user-md"></i>
                        </div>
                        <div class="stat-value">18/24</div>
                        <div class="stat-label">Doctors on Duty</div>
                        <div class="stat-trend">75% staffed</div>
                    </div>
                    <div class="stat-card">
                        <div class="stat-icon hospital">
                            <i class="fas fa-ambulance"></i>
                        </div>
                        <div class="stat-value">3/4</div>
                        <div class="stat-label">Ambulances Available</div>
                        <div class="stat-trend">1 en route</div>
                    </div>
                    <div class="stat-card">
                        <div class="stat-icon hospital">
                            <i class="fas fa-syringe"></i>
                        </div>
                        <div class="stat-value">92%</div>
                        <div class="stat-label">Vaccine Stock</div>
                        <div class="stat-trend">Adequate</div>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <!-- Footer -->
    <footer class="elite-footer">
        <div class="container">
            <div class="footer-grid-elite">
                <div class="footer-col-main">
                    <div class="logo d-flex align-items-center mb-8">
                        <img src="<%= request.getContextPath() %>/uploads/caresuite_logo.png" alt="CareSuite Logo" style="height: 45px; width: auto;">
                        <span class="ms-3 text-2xl font-bold text-white">Care<span class="text-primary">Suite</span></span>
                    </div>
                    <p class="text-muted text-lg mb-8" style="max-width: 300px;">Redefining the digital heartbeat of modern medical institutions through unified intelligence.</p>
                    <div class="footer-socials d-flex gap-4">
                        <a href="#" class="social-icon" aria-label="Twitter"><i class="fab fa-twitter"></i></a>
                        <a href="#" class="social-icon" aria-label="LinkedIn"><i class="fab fa-linkedin-in"></i></a>
                        <a href="#" class="social-icon" aria-label="Facebook"><i class="fab fa-facebook-f"></i></a>
                        <a href="#" class="social-icon" aria-label="Instagram"><i class="fab fa-instagram"></i></a>
                    </div>
                </div>

                <div>
                    <h4 class="text-white font-bold mb-6" style="color: #8cb369 ;">Quick Links</h4>
                    <ul class="footer-links">
                        <li class="mb-3"><a href="index.jsp" class="text-reset"><i class="fas fa-chevron-right me-2" style="font-size: 0.7rem;"></i>Home</a></li>
                        <li class="mb-3"><a href="features.jsp" class="text-reset"><i class="fas fa-chevron-right me-2" style="font-size: 0.7rem;"></i>Features</a></li>
                        <li class="mb-3"><a href="pricing.jsp" class="text-reset"><i class="fas fa-chevron-right me-2" style="font-size: 0.7rem;"></i>Pricing</a></li>
                        <li class="mb-3"><a href="About_us.jsp" class="text-reset"><i class="fas fa-chevron-right me-2" style="font-size: 0.7rem;"></i>About Us</a></li>
                        <li class="mb-3"><a href="Contact_us.jsp" class="text-reset"><i class="fas fa-chevron-right me-2" style="font-size: 0.7rem;"></i>Contact</a></li>
                    </ul>
                </div>

                <div>
                    <h4 class="text-white font-bold mb-6" style="color: #8cb369 ;">Platform</h4>
                    <ul class="footer-links">
                        <li class="mb-3"><a href="EMR.jsp" class="text-reset"><i class="fas fa-chevron-right me-2" style="font-size: 0.7rem;"></i>EMR Engine</a></li>
                        <li class="mb-3"><a href="Lab.jsp" class="text-reset"><i class="fas fa-chevron-right me-2" style="font-size: 0.7rem;"></i>Lab Connect</a></li>
                        <li class="mb-3"><a href="Pharmacy_connect.jsp" class="text-reset"><i class="fas fa-chevron-right me-2" style="font-size: 0.7rem;"></i>Pharmacy Management</a></li>
                        <li class="mb-3"><a href="Analytics.jsp" class="text-reset"><i class="fas fa-chevron-right me-2" style="font-size: 0.7rem;"></i>Analytics & Reports</a></li>
                    </ul>
                </div>

                <div>
                    <h4 class="text-white font-bold mb-6" style="color: #8cb369 ;">Legal & Policies</h4>
                    <ul class="footer-links">
                        <li class="mb-3"><a href="privacy-policy.jsp" class="text-reset"><i class="fas fa-shield-alt me-2"></i>Privacy Policy</a></li>
                        <li class="mb-3"><a href="terms-of-use.jsp" class="text-reset"><i class="fas fa-file-contract me-2"></i>Terms of Use</a></li>
                        <li class="mb-3"><a href="disclaimer.jsp" class="text-reset"><i class="fas fa-exclamation-triangle me-2"></i>Disclaimer</a></li>
                        <li class="mb-3"><a href="cookie-policy.jsp" class="text-reset"><i class="fas fa-cookie-bite me-2"></i>Cookie Policy</a></li>
                        <li class="mb-3"><a href="hipaa-compliance.jsp" class="text-reset"><i class="fas fa-lock me-2"></i>HIPAA Compliance</a></li>
                    </ul>
                </div>
            </div>

            <div class="footer-bottom-elite">
                <div class="copyright-info">
                    <span class="text-muted">© 2023-2024 CareSuite Inc. All rights reserved.</span>
                    <span class="text-muted mx-3">|</span>
                    <span class="text-muted">HIPAA Compliant & HITRUST Certified</span>
                </div>
            </div>
        </div>
    </footer>

    <!-- Scroll Progress -->
    <div class="scroll-progress"></div>

    <script>
        // Initialize Charts
        function initCharts() {
            // Patient Health Chart
            const healthCtx = document.getElementById('patientHealthChart')?.getContext('2d');
            if (healthCtx) {
                new Chart(healthCtx, {
                    type: 'line',
                    data: {
                        labels: ['Oct', 'Nov', 'Dec', 'Jan', 'Feb', 'Mar'],
                        datasets: [{
                            label: 'Systolic',
                            data: [118, 122, 120, 118, 116, 118],
                            borderColor: '#8CB369',
                            tension: 0.4
                        }, {
                            label: 'Diastolic',
                            data: [74, 76, 75, 72, 70, 72],
                            borderColor: '#4299e1',
                            tension: 0.4
                        }]
                    },
                    options: {
                        responsive: true,
                        maintainAspectRatio: false
                    }
                });
            }

            // Patient Appointments Chart
            const aptCtx = document.getElementById('patientAppointmentsChart')?.getContext('2d');
            if (aptCtx) {
                new Chart(aptCtx, {
                    type: 'bar',
                    data: {
                        labels: ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun'],
                        datasets: [{
                            label: 'Appointments',
                            data: [3, 4, 5, 2, 4, 6],
                            backgroundColor: '#8CB369'
                        }]
                    },
                    options: {
                        responsive: true,
                        maintainAspectRatio: false
                    }
                });
            }

            // Doctor Visits Chart
            const visitsCtx = document.getElementById('doctorVisitsChart')?.getContext('2d');
            if (visitsCtx) {
                new Chart(visitsCtx, {
                    type: 'line',
                    data: {
                        labels: ['Week 1', 'Week 2', 'Week 3', 'Week 4'],
                        datasets: [{
                            label: 'Patient Visits',
                            data: [42, 48, 45, 52],
                            borderColor: '#4299e1',
                            tension: 0.4,
                            fill: true,
                            backgroundColor: 'rgba(66, 153, 225, 0.1)'
                        }]
                    },
                    options: {
                        responsive: true,
                        maintainAspectRatio: false
                    }
                });
            }

            // Doctor Diagnosis Chart
            const diagCtx = document.getElementById('doctorDiagnosisChart')?.getContext('2d');
            if (diagCtx) {
                new Chart(diagCtx, {
                    type: 'doughnut',
                    data: {
                        labels: ['Hypertension', 'Diabetes', 'Respiratory', 'Other'],
                        datasets: [{
                            data: [45, 30, 15, 10],
                            backgroundColor: ['#4299e1', '#8CB369', '#9f7aea', '#ed8936']
                        }]
                    },
                    options: {
                        responsive: true,
                        maintainAspectRatio: false
                    }
                });
            }

            // Lab Tests Chart
            const testsCtx = document.getElementById('labTestsChart')?.getContext('2d');
            if (testsCtx) {
                new Chart(testsCtx, {
                    type: 'pie',
                    data: {
                        labels: ['Hematology', 'Chemistry', 'Immunology', 'Microbiology'],
                        datasets: [{
                            data: [45, 35, 12, 8],
                            backgroundColor: ['#9f7aea', '#8CB369', '#4299e1', '#ed8936']
                        }]
                    },
                    options: {
                        responsive: true,
                        maintainAspectRatio: false
                    }
                });
            }

            // Lab Turnaround Chart
            const turnCtx = document.getElementById('labTurnaroundChart')?.getContext('2d');
            if (turnCtx) {
                new Chart(turnCtx, {
                    type: 'line',
                    data: {
                        labels: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
                        datasets: [{
                            label: 'Hours',
                            data: [2.2, 2.4, 2.1, 2.5, 2.3, 2.8, 2.6],
                            borderColor: '#9f7aea',
                            tension: 0.4
                        }]
                    },
                    options: {
                        responsive: true,
                        maintainAspectRatio: false
                    }
                });
            }

            // Pharmacy Sales Chart
            const salesCtx = document.getElementById('pharmacySalesChart')?.getContext('2d');
            if (salesCtx) {
                new Chart(salesCtx, {
                    type: 'doughnut',
                    data: {
                        labels: ['Prescriptions', 'OTC', 'Medical Supplies', 'Other'],
                        datasets: [{
                            data: [58, 22, 15, 5],
                            backgroundColor: ['#ed8936', '#8CB369', '#4299e1', '#9f7aea']
                        }]
                    },
                    options: {
                        responsive: true,
                        maintainAspectRatio: false
                    }
                });
            }

            // Pharmacy Top Meds Chart
            const medsCtx = document.getElementById('pharmacyTopMedsChart')?.getContext('2d');
            if (medsCtx) {
                new Chart(medsCtx, {
                    type: 'bar',
                    data: {
                        labels: ['Amoxicillin', 'Lisinopril', 'Ibuprofen', 'Metformin', 'Atorvastatin'],
                        datasets: [{
                            label: 'Units Sold',
                            data: [145, 132, 98, 87, 76],
                            backgroundColor: '#ed8936'
                        }]
                    },
                    options: {
                        responsive: true,
                        maintainAspectRatio: false
                    }
                });
            }

            // Hospital Revenue Chart
            const revenueCtx = document.getElementById('hospitalRevenueChart')?.getContext('2d');
            if (revenueCtx) {
                new Chart(revenueCtx, {
                    type: 'bar',
                    data: {
                        labels: ['Emergency', 'Cardiology', 'Pediatrics', 'Laboratory', 'Pharmacy'],
                        datasets: [{
                            label: 'Revenue ($K)',
                            data: [42.5, 38.2, 31.8, 18.5, 24.3],
                            backgroundColor: ['#f56565', '#4299e1', '#8CB369', '#9f7aea', '#ed8936']
                        }]
                    },
                    options: {
                        responsive: true,
                        maintainAspectRatio: false
                    }
                });
            }

            // Hospital Volume Chart
            const volumeCtx = document.getElementById('hospitalVolumeChart')?.getContext('2d');
            if (volumeCtx) {
                new Chart(volumeCtx, {
                    type: 'line',
                    data: {
                        labels: ['Week 1', 'Week 2', 'Week 3', 'Week 4'],
                        datasets: [{
                            label: 'Patients',
                            data: [1120, 1180, 1150, 1240],
                            borderColor: '#f56565',
                            tension: 0.4,
                            fill: true,
                            backgroundColor: 'rgba(245, 101, 101, 0.1)'
                        }]
                    },
                    options: {
                        responsive: true,
                        maintainAspectRatio: false
                    }
                });
            }
        }

        // Switch Role View
        function switchRole(role) {
            // Update tabs
            document.querySelectorAll('.role-tab').forEach(tab => {
                tab.classList.remove('active');
            });
            event.target.closest('.role-tab').classList.add('active');

            // Hide all dashboards
            document.getElementById('patientDashboard').style.display = 'none';
            document.getElementById('doctorDashboard').style.display = 'none';
            document.getElementById('labDashboard').style.display = 'none';
            document.getElementById('pharmacyDashboard').style.display = 'none';
            document.getElementById('hospitalDashboard').style.display = 'none';

            // Show selected dashboard
            document.getElementById(role + 'Dashboard').style.display = 'block';

            // Reinitialize charts for the visible dashboard
            setTimeout(() => {
                initCharts();
            }, 100);

            showNotification(`Switched to ${role} view`);
        }

        // Initialize Theme
        function initTheme() {
            const darkModeToggle = document.getElementById('darkModeToggle');
            const darkModeIcon = document.getElementById('darkModeIcon');
            const body = document.body;

            darkModeToggle.addEventListener('click', () => {
                if (body.classList.contains('light-mode')) {
                    body.classList.replace('light-mode', 'dark-mode');
                    darkModeIcon.textContent = 'light_mode';
                    localStorage.setItem('theme', 'dark');
                } else {
                    body.classList.replace('dark-mode', 'light-mode');
                    darkModeIcon.textContent = 'dark_mode';
                    localStorage.setItem('theme', 'light');
                }
            });

            if (localStorage.getItem('theme') === 'dark') {
                body.classList.replace('light-mode', 'dark-mode');
                darkModeIcon.textContent = 'light_mode';
            }
        }

        // Initialize Header
        function initHeader() {
            const compactNav = document.querySelector('.compact-nav');
            const mobileMenuBtn = document.getElementById('mobileMenuBtn');
            const mobileMenuOverlay = document.getElementById('mobileMenuOverlay');
            const mobileMenuClose = document.getElementById('mobileMenuClose');

            window.addEventListener('scroll', () => {
                if (window.scrollY > 50) {
                    compactNav.classList.add('scrolled');
                } else {
                    compactNav.classList.remove('scrolled');
                }
            });

            mobileMenuBtn.addEventListener('click', () => {
                mobileMenuOverlay.classList.add('active');
                document.body.style.overflow = 'hidden';
            });

            mobileMenuClose.addEventListener('click', () => {
                mobileMenuOverlay.classList.remove('active');
                document.body.style.overflow = '';
            });
        }

        // Show Notification
        function showNotification(message) {
            const notification = document.createElement('div');
            notification.className = 'care-suite-notification';
            notification.textContent = message;
            notification.style.cssText = `
                position: fixed;
                top: 20px;
                right: 20px;
                background-color: var(--primary);
                color: white;
                padding: 12px 20px;
                border-radius: 8px;
                box-shadow: 0 4px 12px rgba(0, 0, 0, 0.15);
                z-index: 1000;
                font-weight: 500;
                animation: fadeInUp 0.3s ease;
                font-family: 'Inter', sans-serif;
            `;

            document.body.appendChild(notification);

            setTimeout(() => {
                notification.style.animation = 'fadeOut 0.3s ease';
                setTimeout(() => {
                    if (document.body.contains(notification)) {
                        document.body.removeChild(notification);
                    }
                }, 300);
            }, 3000);
        }

        // Scroll Progress
        function initScrollProgress() {
            if (typeof gsap !== 'undefined') {
                gsap.to(".scroll-progress", {
                    width: "100%",
                    ease: "none",
                    scrollTrigger: {
                        trigger: "body",
                        start: "top top",
                        end: "bottom bottom",
                        scrub: 0.3
                    }
                });
            }
        }

        // Demo Functions
        function scheduleAppointment() {
            showNotification('Opening appointment scheduler...');
        }

        function refillPrescription() {
            showNotification('Refill request sent to pharmacy');
        }

        function adjustSchedule() {
            showNotification('Opening schedule editor...');
        }

        function refreshPending() {
            showNotification('Refreshing pending results...');
        }

        function exportLabData() {
            showNotification('Exporting lab data...');
        }

        function notifyDoctors() {
            showNotification('Critical results notification sent to doctors');
        }

        function processQueue() {
            showNotification('Processing next prescription...');
        }

        function generatePO() {
            showNotification('Generating purchase order...');
        }

        function exportReport() {
            showNotification('Downloading hospital report...');
        }

        function optimizeResources() {
            showNotification('Running resource optimization...');
        }

        // Initialize everything
        document.addEventListener('DOMContentLoaded', function() {
            initTheme();
            initHeader();
            initScrollProgress();
            initCharts();
            
            setTimeout(() => {
                showNotification('Welcome to Analytics Dashboard! View insights for your role.');
            }, 1000);
        });
    </script>
</body>
</html>