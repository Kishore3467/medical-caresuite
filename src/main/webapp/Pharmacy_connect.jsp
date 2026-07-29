<%@ page language="java" contentType="text/html; charset=UTF-8" %>
<!DOCTYPE html>
<html lang="en">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>CareSuite - Pharmacy Management System</title>
    <!-- Google Fonts -->
    <link
        href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800&amp;family=Poppins:wght@400;500;600;700&amp;display=swap"
        rel="stylesheet">
    <link href="https://fonts.googleapis.com/icon?family=Material+Icons+Outlined" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">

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
            max-width: 1280px;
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

        /* Modern Header CSS (same as before) */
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

        /* Pharmacy Hero Section */
        .pharmacy-hero-section {
            position: relative;
            padding: 100px 0;
            background: linear-gradient(135deg, #f8fafc 0%, #f1f5f9 100%);
            overflow: hidden;
        }

        .pharmacy-hero-content {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 60px;
            align-items: center;
        }

        .pharmacy-hero-text h1 {
            font-size: 3.5rem;
            font-weight: 800;
            line-height: 1.2;
            margin-bottom: 24px;
            background: linear-gradient(135deg, var(--primary) 0%, #2563eb 100%);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            background-clip: text;
        }

        .pharmacy-hero-text p {
            font-size: 1.2rem;
            color: var(--text-gray-color);
            margin-bottom: 32px;
        }

        .pharmacy-stats-grid {
            display: grid;
            grid-template-columns: repeat(3, 1fr);
            gap: 24px;
            margin: 40px 0;
        }

        .pharmacy-stat-item {
            text-align: center;
        }

        .pharmacy-stat-number {
            font-size: 2.5rem;
            font-weight: 800;
            color: var(--primary);
            margin-bottom: 8px;
        }

        .pharmacy-stat-label {
            font-size: 0.9rem;
            color: var(--text-gray-color);
        }

        .pharmacy-hero-image {
            position: relative;
            animation: float 6s ease-in-out infinite;
        }

        .pharmacy-hero-image img {
            border-radius: 20px;
            box-shadow: 0 20px 40px rgba(0, 0, 0, 0.1);
        }

        /* Floating Elements */
        .floating-card {
            position: absolute;
            background: white;
            padding: 16px;
            border-radius: 12px;
            box-shadow: 0 10px 30px rgba(0, 0, 0, 0.1);
            display: flex;
            align-items: center;
            gap: 12px;
            animation: enhancedFloat 5s ease-in-out infinite;
        }

        .card-1 {
            top: 20%;
            left: -30px;
            animation-delay: 0s;
        }

        .card-2 {
            bottom: 20%;
            right: -30px;
            animation-delay: 1s;
        }

        /* Workflow Timeline */
        .workflow-section {
            padding: 100px 0;
            background: var(--background-color);
        }

        .workflow-timeline {
            position: relative;
            max-width: 1000px;
            margin: 60px auto;
        }

        .workflow-timeline::before {
            content: '';
            position: absolute;
            top: 0;
            left: 50%;
            transform: translateX(-50%);
            width: 4px;
            height: 100%;
            background: linear-gradient(to bottom, var(--primary), var(--primary-hover));
            border-radius: 2px;
        }

        .timeline-item {
            position: relative;
            margin-bottom: 60px;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }

        .timeline-item:nth-child(even) {
            flex-direction: row-reverse;
        }

        .timeline-content {
            width: 45%;
            background: var(--surface-color);
            border: 1px solid var(--border-color);
            border-radius: 16px;
            padding: 30px;
            box-shadow: 0 10px 30px rgba(0, 0, 0, 0.05);
            transition: all 0.3s ease;
        }

        .timeline-content:hover {
            transform: translateY(-5px);
            border-color: var(--primary);
            box-shadow: 0 15px 40px rgba(140, 179, 105, 0.1);
        }

        .timeline-icon {
            width: 60px;
            height: 60px;
            background: var(--primary);
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            color: white;
            font-size: 1.5rem;
            position: absolute;
            top: 50%;
            left: 50%;
            transform: translate(-50%, -50%);
            z-index: 2;
            box-shadow: 0 0 0 4px var(--background-color), 0 0 0 6px var(--primary-light);
        }

        .timeline-step {
            display: inline-block;
            padding: 4px 12px;
            background: var(--primary-light);
            color: var(--primary);
            border-radius: 20px;
            font-size: 0.8rem;
            font-weight: 600;
            margin-bottom: 12px;
        }

        .timeline-content h3 {
            font-size: 1.3rem;
            margin-bottom: 12px;
            color: var(--text-color);
        }

        .timeline-content p {
            color: var(--text-gray-color);
            line-height: 1.6;
        }

        /* Dashboard Sections */
        .dashboard-section {
            padding: 80px 0;
            background: var(--surface-color);
        }

        .pharmacy-dashboard {
            background: white;
            border-radius: 20px;
            box-shadow: 0 20px 40px rgba(0, 0, 0, 0.1);
            overflow: hidden;
            margin-top: 40px;
        }

        .dashboard-header {
            background: #f8fafc;
            padding: 20px;
            border-bottom: 1px solid #e2e8f0;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }

        .role-tabs {
            display: flex;
            gap: 10px;
            background: #f1f5f9;
            padding: 5px;
            border-radius: 10px;
        }

        .role-tab {
            padding: 10px 20px;
            border-radius: 8px;
            cursor: pointer;
            transition: all 0.3s ease;
            font-weight: 500;
        }

        .role-tab.active {
            background: var(--primary);
            color: white;
        }

        .dashboard-body {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 20px;
            padding: 20px;
        }

        /* Prescription Card */
        .prescription-card {
            background: #f8fafc;
            border: 1px solid #e2e8f0;
            border-radius: 12px;
            padding: 20px;
            margin-bottom: 16px;
            transition: all 0.3s ease;
        }

        .prescription-card:hover {
            transform: translateX(5px);
            border-color: var(--primary);
            box-shadow: 0 5px 15px rgba(140, 179, 105, 0.1);
        }

        .prescription-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 12px;
        }

        .prescription-id {
            font-family: monospace;
            font-size: 1.1rem;
            font-weight: 600;
            color: var(--primary);
            background: rgba(140, 179, 105, 0.1);
            padding: 4px 10px;
            border-radius: 6px;
        }

        .prescription-status {
            padding: 4px 12px;
            border-radius: 20px;
            font-size: 0.8rem;
            font-weight: 600;
        }

        .status-new {
            background: #dbeafe;
            color: #2563eb;
        }

        .status-processing {
            background: #fef3c7;
            color: #d97706;
        }

        .status-ready {
            background: #d1f5d3;
            color: #059669;
        }

        .status-dispensed {
            background: #e2e8f0;
            color: #475569;
        }

        /* Medicine Item */
        .medicine-item {
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding: 10px;
            background: white;
            border: 1px solid #e2e8f0;
            border-radius: 8px;
            margin-bottom: 8px;
        }

        .medicine-info h4 {
            font-size: 1rem;
            margin-bottom: 2px;
        }

        .medicine-info p {
            font-size: 0.8rem;
            color: #64748b;
        }

        .medicine-price {
            font-weight: 600;
            color: var(--primary);
        }

        /* Search Section */
        .search-section {
            background: #f8fafc;
            border: 1px solid #e2e8f0;
            border-radius: 12px;
            padding: 20px;
            margin-bottom: 20px;
        }

        .search-box {
            display: flex;
            gap: 10px;
            margin-bottom: 20px;
        }

        .search-input {
            flex: 1;
            padding: 12px 16px;
            border: 2px solid #e2e8f0;
            border-radius: 8px;
            font-size: 1rem;
            transition: all 0.3s ease;
        }

        .search-input:focus {
            border-color: var(--primary);
            outline: none;
            box-shadow: 0 0 0 3px rgba(140, 179, 105, 0.1);
        }

        .search-btn {
            padding: 12px 24px;
            background: var(--primary);
            color: white;
            border: none;
            border-radius: 8px;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.3s ease;
        }

        .search-btn:hover {
            background: var(--primary-hover);
            transform: translateY(-2px);
        }

        .search-result {
            background: white;
            border: 1px solid #e2e8f0;
            border-radius: 8px;
            padding: 20px;
        }

        /* Manual Entry Section */
        .manual-entry {
            background: #f8fafc;
            border: 1px solid #e2e8f0;
            border-radius: 12px;
            padding: 20px;
        }

        .form-group {
            margin-bottom: 15px;
        }

        .form-group label {
            display: block;
            margin-bottom: 5px;
            font-weight: 500;
            font-size: 0.9rem;
        }

        .form-control {
            width: 100%;
            padding: 10px 12px;
            border: 2px solid #e2e8f0;
            border-radius: 8px;
            font-size: 0.95rem;
            transition: all 0.3s ease;
        }

        .form-control:focus {
            border-color: var(--primary);
            outline: none;
            box-shadow: 0 0 0 3px rgba(140, 179, 105, 0.1);
        }

        .medicine-row {
            display: grid;
            grid-template-columns: 2fr 1fr 1fr 0.5fr;
            gap: 10px;
            margin-bottom: 10px;
            align-items: center;
        }

        .add-more-btn {
            background: none;
            border: 2px dashed var(--primary);
            color: var(--primary);
            padding: 10px;
            border-radius: 8px;
            width: 100%;
            cursor: pointer;
            font-weight: 500;
            transition: all 0.3s ease;
        }

        .add-more-btn:hover {
            background: rgba(140, 179, 105, 0.1);
        }

        /* Stock Management */
        .stock-grid {
            display: grid;
            grid-template-columns: repeat(3, 1fr);
            gap: 20px;
            margin-top: 20px;
        }

        .stock-card {
            background: #f8fafc;
            border: 1px solid #e2e8f0;
            border-radius: 12px;
            padding: 20px;
            transition: all 0.3s ease;
        }

        .stock-card:hover {
            transform: translateY(-5px);
            border-color: var(--primary);
        }

        .stock-card h4 {
            font-size: 1.1rem;
            margin-bottom: 10px;
        }

        .stock-level {
            height: 8px;
            background: #e2e8f0;
            border-radius: 4px;
            margin: 15px 0;
            overflow: hidden;
        }

        .stock-level-fill {
            height: 100%;
            background: var(--primary);
            border-radius: 4px;
            transition: width 0.3s ease;
        }

        .stock-low {
            color: #ef4444;
            font-weight: 600;
            font-size: 0.9rem;
        }

        .stock-actions {
            display: flex;
            gap: 10px;
            margin-top: 15px;
        }

        .stock-btn {
            padding: 6px 12px;
            border-radius: 6px;
            font-size: 0.8rem;
            cursor: pointer;
            border: none;
            transition: all 0.3s ease;
        }

        .stock-btn-edit {
            background: #e2e8f0;
            color: #334155;
        }

        .stock-btn-reorder {
            background: var(--primary);
            color: white;
        }

        /* Sales Section */
        .sales-grid {
            display: grid;
            grid-template-columns: repeat(2, 1fr);
            gap: 20px;
        }

        .sales-card {
            background: #f8fafc;
            border: 1px solid #e2e8f0;
            border-radius: 12px;
            padding: 20px;
        }

        .sales-summary {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 15px;
        }

        .sales-amount {
            font-size: 1.8rem;
            font-weight: 700;
            color: var(--primary);
        }

        /* Features Grid */
        .features-grid {
            display: grid;
            grid-template-columns: repeat(3, 1fr);
            gap: 30px;
            margin-top: 50px;
        }

        .feature-card {
            background: var(--background-color);
            border: 1px solid var(--border-color);
            border-radius: 20px;
            padding: 40px 30px;
            text-align: center;
            transition: all 0.3s ease;
        }

        .feature-card:hover {
            transform: translateY(-10px);
            border-color: var(--primary);
            box-shadow: 0 20px 40px rgba(140, 179, 105, 0.1);
        }

        .feature-icon {
            width: 80px;
            height: 80px;
            background: rgba(140, 179, 105, 0.1);
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            margin: 0 auto 24px;
            font-size: 2rem;
            color: var(--primary);
            transition: all 0.3s ease;
        }

        .feature-card:hover .feature-icon {
            background: var(--primary);
            color: white;
            transform: scale(1.1) rotate(360deg);
        }

        /* CTA Section */
        .cta-section {
            padding: 100px 0;
            background: linear-gradient(135deg, var(--primary) 0%, #2c5282 100%);
            color: white;
            text-align: center;
        }

        .cta-content h2 {
            color: white;
            font-size: 2.5rem;
            margin-bottom: 20px;
        }

        .cta-content p {
            font-size: 1.2rem;
            margin-bottom: 40px;
            opacity: 0.9;
        }

        .cta-buttons {
            display: flex;
            gap: 20px;
            justify-content: center;
        }

        .cta-btn {
            padding: 15px 40px;
            border-radius: 10px;
            font-weight: 600;
            font-size: 1.1rem;
            transition: all 0.3s ease;
            text-decoration: none;
            display: inline-block;
        }

        .cta-btn-primary {
            background: white;
            color: var(--primary);
        }

        .cta-btn-primary:hover {
            transform: translateY(-5px);
            box-shadow: 0 10px 30px rgba(0, 0, 0, 0.2);
        }

        .cta-btn-secondary {
            background: transparent;
            color: white;
            border: 2px solid white;
        }

        .cta-btn-secondary:hover {
            background: white;
            color: var(--primary);
            transform: translateY(-5px);
        }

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

        @keyframes enhancedFloat {
            0% { transform: translateY(0px) rotate(0deg); }
            25% { transform: translateY(-10px) rotate(1deg); }
            50% { transform: translateY(-15px) rotate(0deg); }
            75% { transform: translateY(-10px) rotate(-1deg); }
            100% { transform: translateY(0px) rotate(0deg); }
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
            .pharmacy-hero-content {
                grid-template-columns: 1fr;
                text-align: center;
            }

            .workflow-timeline::before {
                left: 30px;
            }

            .timeline-item {
                flex-direction: column !important;
                align-items: flex-start;
                margin-left: 60px;
            }

            .timeline-content {
                width: 100%;
            }

            .timeline-icon {
                left: -30px;
                top: 50%;
                transform: translateY(-50%);
            }

            .dashboard-body {
                grid-template-columns: 1fr;
            }

            .features-grid {
                grid-template-columns: repeat(2, 1fr);
            }

            .stock-grid {
                grid-template-columns: repeat(2, 1fr);
            }
        }

        @media (max-width: 768px) {
            .features-grid {
                grid-template-columns: 1fr;
            }

            .stock-grid {
                grid-template-columns: 1fr;
            }

            .sales-grid {
                grid-template-columns: 1fr;
            }

            .footer-grid-elite {
                grid-template-columns: 1fr;
            }

            .cta-buttons {
                flex-direction: column;
            }

            .medicine-row {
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

    <!-- Pharmacy Hero Section -->
    <section class="pharmacy-hero-section">
        <div class="container">
            <div class="pharmacy-hero-content">
                <div class="pharmacy-hero-text">
                    <h1>Pharmacy Management<br><span class="text-primary">Integrated Prescription Workflow</span></h1>
                    <p>From doctor's prescription to patient pickup - seamless integration with appointments, instant notifications, and complete inventory management.</p>
                    
                    <div class="pharmacy-stats-grid">
                        <div class="pharmacy-stat-item">
                            <div class="pharmacy-stat-number">15K+</div>
                            <div class="pharmacy-stat-label">Prescriptions/Month</div>
                        </div>
                        <div class="pharmacy-stat-item">
                            <div class="pharmacy-stat-number">2min</div>
                            <div class="pharmacy-stat-label">Avg. Processing</div>
                        </div>
                        <div class="pharmacy-stat-item">
                            <div class="pharmacy-stat-number">5000+</div>
                            <div class="pharmacy-stat-label">Medicine SKUs</div>
                        </div>
                    </div>

                    <div class="d-flex gap-4">
                        <button class="btn-signup" style="padding: 15px 30px;" onclick="location.href='signup.jsp'">
                            <i class="fas fa-pills me-2"></i>Access Pharmacy
                        </button>
                        <button class="btn-login" style="padding: 15px 30px; border: 2px solid var(--primary);" onclick="showWorkflow()">
                            <i class="fas fa-play-circle me-2"></i>See How It Works
                        </button>
                    </div>
                </div>

                <div class="pharmacy-hero-image">
                    <img src="https://images.unsplash.com/photo-1603555501671-8f96b3fce8b5?w=800&q=80&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D" alt="Pharmacy">
                    
                    <div class="floating-card card-1">
                        <i class="fas fa-prescription" style="color: var(--primary); font-size: 1.5rem;"></i>
                        <div>
                            <strong>New Prescription</strong>
                            <p style="font-size: 0.8rem; color: #666;">ID: RX-2024-1234</p>
                        </div>
                    </div>

                    <div class="floating-card card-2">
                        <i class="fas fa-envelope" style="color: var(--primary); font-size: 1.5rem;"></i>
                        <div>
                            <strong>Email Sent</strong>
                            <p style="font-size: 0.8rem; color: #666;">Prescription details</p>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </section>

    <!-- Workflow Timeline Section -->
    <section class="workflow-section">
        <div class="container">
            <div class="text-center mb-8">
                <h2 class="display-4 font-bold mb-4">The Complete Prescription Journey</h2>
                <p class="text-muted text-xl max-w-2xl mx-auto">From doctor's consultation to medicine in hand - every step automated and integrated</p>
            </div>

            <div class="workflow-timeline">
                <!-- Step 1: Appointment & Prescription -->
                <div class="timeline-item">
                    <div class="timeline-icon">
                        <i class="fas fa-calendar-check"></i>
                    </div>
                    <div class="timeline-content">
                        <span class="timeline-step">Step 1</span>
                        <h3>Doctor Prescribes During Appointment</h3>
                        <p>During your consultation, the doctor creates a digital prescription in the EMR system. Medicines, dosage, duration, and instructions are all recorded.</p>
                        <div class="mt-4 p-3" style="background: rgba(140, 179, 105, 0.1); border-radius: 8px;">
                            <i class="fas fa-prescription-bottle text-primary me-2"></i>
                            <span class="text-sm">Dr. Sarah Wilson prescribed: Amoxicillin 500mg - 3 times daily for 7 days</span>
                        </div>
                    </div>
                </div>

                <!-- Step 2: Instant Email to Patient -->
                <div class="timeline-item">
                    <div class="timeline-icon">
                        <i class="fas fa-envelope"></i>
                    </div>
                    <div class="timeline-content">
                        <span class="timeline-step">Step 2</span>
                        <h3>Prescription Sent to Patient's Email</h3>
                        <p>As soon as you leave the doctor's room, the prescription is automatically emailed to your registered email address. You also get an SMS with the prescription ID.</p>
                        <div class="mt-4" style="background: #f1f5f9; padding: 15px; border-radius: 8px;">
                            <div style="display: flex; align-items: center; gap: 10px;">
                                <i class="fas fa-envelope-open-text text-primary text-2xl"></i>
                                <div>
                                    <strong>Prescription RX-2024-1234</strong>
                                    <p class="text-sm">Delivered to john.doe@email.com • 2 minutes ago</p>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>

                <!-- Step 3: Pharmacy Receives Prescription -->
                <div class="timeline-item">
                    <div class="timeline-icon">
                        <i class="fas fa-hospital"></i>
                    </div>
                    <div class="timeline-content">
                        <span class="timeline-step">Step 3</span>
                        <h3>Pharmacy Biller Receives Prescription</h3>
                        <p>The prescription is instantly available in the pharmacy system. The biller can see all pending prescriptions and prepare them for pickup.</p>
                        <div class="mt-4">
                            <div class="d-flex align-items-center gap-2">
                                <span class="prescription-id">RX-2024-1234</span>
                                <span class="prescription-status status-new">New</span>
                            </div>
                        </div>
                    </div>
                </div>

                <!-- Step 4: Patient Visits Pharmacy -->
                <div class="timeline-item">
                    <div class="timeline-icon">
                        <i class="fas fa-user"></i>
                    </div>
                    <div class="timeline-content">
                        <span class="timeline-step">Step 4</span>
                        <h3>Patient Provides Prescription ID</h3>
                        <p>At the pharmacy counter, you simply provide your prescription ID (from email/SMS). The pharmacist pulls up your prescription instantly.</p>
                        <div class="mt-4 search-box" style="max-width: 300px;">
                            <input type="text" class="search-input" placeholder="Enter Prescription ID" value="RX-2024-1234" readonly style="background: #f1f5f9;">
                            <button class="search-btn" style="padding: 8px 16px;">Search</button>
                        </div>
                    </div>
                </div>

                <!-- Step 5: Medicine Dispensed -->
                <div class="timeline-item">
                    <div class="timeline-icon">
                        <i class="fas fa-pills"></i>
                    </div>
                    <div class="timeline-content">
                        <span class="timeline-step">Step 5</span>
                        <h3>Pharmacist Dispenses Medicines</h3>
                        <p>The pharmacist verifies the prescription, checks inventory, and prepares the medicines. Stock is automatically updated in real-time.</p>
                        <div class="mt-4">
                            <div class="medicine-item">
                                <div class="medicine-info">
                                    <h4>Amoxicillin 500mg</h4>
                                    <p>3 times daily • 21 capsules</p>
                                </div>
                                <div class="medicine-price">$12.50</div>
                            </div>
                            <div class="medicine-item">
                                <div class="medicine-info">
                                    <h4>Ibuprofen 400mg</h4>
                                    <p>As needed for pain • 10 tablets</p>
                                </div>
                                <div class="medicine-price">$8.75</div>
                            </div>
                        </div>
                    </div>
                </div>

                <!-- Step 6: Bill Generation -->
                <div class="timeline-item">
                    <div class="timeline-icon">
                        <i class="fas fa-file-invoice"></i>
                    </div>
                    <div class="timeline-content">
                        <span class="timeline-step">Step 6</span>
                        <h3>Bill Generated & Payment</h3>
                        <p>The biller generates the invoice, applies any insurance coverage, and processes payment. Receipt is sent via email/SMS.</p>
                        <div class="mt-4 p-3" style="background: white; border-radius: 8px;">
                            <div class="d-flex justify-content-between mb-2">
                                <span>Subtotal:</span>
                                <span>$21.25</span>
                            </div>
                            <div class="d-flex justify-content-between mb-2">
                                <span>Insurance:</span>
                                <span class="text-success">-$15.00</span>
                            </div>
                            <div class="d-flex justify-content-between font-bold">
                                <span>Total:</span>
                                <span class="text-primary">$6.25</span>
                            </div>
                        </div>
                    </div>
                </div>

                <!-- Step 7: Stock Update -->
                <div class="timeline-item">
                    <div class="timeline-icon">
                        <i class="fas fa-boxes"></i>
                    </div>
                    <div class="timeline-content">
                        <span class="timeline-step">Step 7</span>
                        <h3>Automatic Stock Update</h3>
                        <p>Inventory is automatically reduced. Pharmacist gets alerts when stock is low and can generate purchase orders.</p>
                        <div class="mt-4 stock-level">
                            <div class="stock-level-fill" style="width: 35%;"></div>
                        </div>
                        <p class="text-sm text-muted">Amoxicillin stock: 35% remaining • Reorder when below 20%</p>
                    </div>
                </div>

                <!-- Step 8: Prescription Linked to Next Appointment -->
                <div class="timeline-item">
                    <div class="timeline-icon">
                        <i class="fas fa-calendar-alt"></i>
                    </div>
                    <div class="timeline-content">
                        <span class="timeline-step">Step 8</span>
                        <h3>Prescription Available for Next Appointment</h3>
                        <p>The prescription is saved to your medical history and will be visible to your doctor during your next follow-up appointment.</p>
                        <div class="mt-4">
                            <div class="appointment-item" style="background: white; padding: 10px; border-radius: 8px;">
                                <div>
                                    <strong>Follow-up on Apr 20, 2024</strong>
                                    <div class="attached-docs mt-2">
                                        <span class="attached-doc-badge">
                                            <i class="fas fa-paperclip"></i> Prescription RX-2024-1234
                                        </span>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </section>

    <!-- Pharmacy Dashboard Section -->
    <section class="dashboard-section">
        <div class="container">
            <div class="text-center mb-8">
                <h2 class="display-4 font-bold mb-4">Pharmacy Management Dashboard</h2>
                <p class="text-muted text-xl max-w-2xl mx-auto">Three integrated views for different pharmacy roles</p>
            </div>

            <div class="pharmacy-dashboard">
                <div class="dashboard-header">
                    <h4>Pharmacy Control Center</h4>
                    <div class="role-tabs">
                        <div class="role-tab active" onclick="switchRole('patient')">Patient View</div>
                        <div class="role-tab" onclick="switchRole('biller')">Biller View</div>
                        <div class="role-tab" onclick="switchRole('pharmacist')">Pharmacist View</div>
                    </div>
                </div>

                <!-- Patient View -->
                <div class="dashboard-body" id="patientView">
                    <!-- Left: My Prescriptions -->
                    <div>
                        <h5 class="mb-4">My Prescriptions</h5>
                        
                        <div class="prescription-card">
                            <div class="prescription-header">
                                <span class="prescription-id">RX-2024-1234</span>
                                <span class="prescription-status status-ready">Ready for Pickup</span>
                            </div>
                            <p class="text-sm text-muted mb-3">Prescribed by: Dr. Sarah Wilson • Mar 15, 2024</p>
                            <div class="medicine-item">
                                <div class="medicine-info">
                                    <h4>Amoxicillin 500mg</h4>
                                    <p>3 times daily • 7 days</p>
                                </div>
                                <div class="medicine-price">$12.50</div>
                            </div>
                            <div class="medicine-item">
                                <div class="medicine-info">
                                    <h4>Ibuprofen 400mg</h4>
                                    <p>As needed • 10 tablets</p>
                                </div>
                                <div class="medicine-price">$8.75</div>
                            </div>
                            <div class="d-flex justify-content-between mt-3">
                                <span class="text-muted">Total with insurance: <strong class="text-primary">$6.25</strong></span>
                                <button class="btn-signup" style="padding: 8px 16px;">View Details</button>
                            </div>
                        </div>

                        <div class="prescription-card">
                            <div class="prescription-header">
                                <span class="prescription-id">RX-2024-0987</span>
                                <span class="prescription-status status-dispensed">Dispensed</span>
                            </div>
                            <p class="text-sm text-muted mb-3">Prescribed by: Dr. Michael Chen • Mar 10, 2024</p>
                            <div class="medicine-item">
                                <div class="medicine-info">
                                    <h4>Lisinopril 10mg</h4>
                                    <p>Once daily • 30 days</p>
                                </div>
                                <div class="medicine-price">$18.30</div>
                            </div>
                        </div>
                    </div>

                    <!-- Right: Prescription by ID Search -->
                    <div>
                        <div class="search-section">
                            <h5 class="mb-3">Pick Up Prescription</h5>
                            <p class="text-sm text-muted mb-3">Enter the prescription ID you received via email/SMS</p>
                            
                            <div class="search-box">
                                <input type="text" class="search-input" placeholder="e.g., RX-2024-1234" id="prescriptionSearch">
                                <button class="search-btn" onclick="searchPrescription()">
                                    <i class="fas fa-search"></i> Find
                                </button>
                            </div>

                            <div class="search-result" id="searchResult" style="display: none;">
                                <div class="d-flex justify-content-between align-items-center mb-3">
                                    <span class="prescription-id">RX-2024-1234</span>
                                    <span class="prescription-status status-ready">Ready</span>
                                </div>
                                <p class="text-sm">Patient: John Doe • 3 items</p>
                                <p class="text-sm text-muted">Total: $21.25 • Insurance applied: $15.00</p>
                                <button class="btn-signup mt-3" style="width: 100%;">Proceed to Payment</button>
                            </div>
                        </div>

                        <div class="manual-entry mt-4">
                            <h5 class="mb-3">Counter Sale (Manual Entry)</h5>
                            <p class="text-sm text-muted mb-3">For walk-in customers without prescription</p>
                            
                            <div class="form-group">
                                <label>Patient Name</label>
                                <input type="text" class="form-control" placeholder="Full name">
                            </div>
                            
                            <div class="form-group">
                                <label>Medicines</label>
                                <div class="medicine-row">
                                    <select class="form-control">
                                        <option>Select Medicine</option>
                                        <option>Amoxicillin 500mg</option>
                                        <option>Ibuprofen 400mg</option>
                                        <option>Paracetamol 500mg</option>
                                    </select>
                                    <input type="number" class="form-control" placeholder="Qty" value="1">
                                    <input type="text" class="form-control" placeholder="Price" value="$12.50" readonly>
                                    <button class="btn-signup" style="padding: 8px;"><i class="fas fa-plus"></i></button>
                                </div>
                            </div>
                            
                            <button class="add-more-btn mt-2">
                                <i class="fas fa-plus-circle"></i> Add Another Medicine
                            </button>
                            
                            <button class="btn-signup mt-4" style="width: 100%; padding: 12px;">Generate Bill</button>
                        </div>
                    </div>
                </div>

                <!-- Biller View (Hidden by default) -->
                <div class="dashboard-body" id="billerView" style="display: none;">
                    <!-- Left: Pending Prescriptions -->
                    <div>
                        <h5 class="mb-4">Pending Prescriptions</h5>
                        
                        <div class="prescription-card">
                            <div class="prescription-header">
                                <span class="prescription-id">RX-2024-1234</span>
                                <span class="prescription-status status-new">New</span>
                            </div>
                            <p class="text-sm">Patient: John Doe • Dr. Sarah Wilson</p>
                            <p class="text-sm text-muted">3 items • Total: $21.25</p>
                            <div class="d-flex gap-2 mt-3">
                                <button class="btn-signup" style="padding: 6px 12px; font-size: 0.9rem;">Process</button>
                                <button class="btn-login" style="padding: 6px 12px; font-size: 0.9rem;">View</button>
                            </div>
                        </div>

                        <div class="prescription-card">
                            <div class="prescription-header">
                                <span class="prescription-id">RX-2024-1235</span>
                                <span class="prescription-status status-new">New</span>
                            </div>
                            <p class="text-sm">Patient: Jane Smith • Dr. Michael Chen</p>
                            <p class="text-sm text-muted">2 items • Total: $18.50</p>
                            <div class="d-flex gap-2 mt-3">
                                <button class="btn-signup" style="padding: 6px 12px; font-size: 0.9rem;">Process</button>
                                <button class="btn-login" style="padding: 6px 12px; font-size: 0.9rem;">View</button>
                            </div>
                        </div>

                        <div class="prescription-card">
                            <div class="prescription-header">
                                <span class="prescription-id">RX-2024-1236</span>
                                <span class="prescription-status status-processing">Processing</span>
                            </div>
                            <p class="text-sm">Patient: Robert Johnson • Dr. Emily Brown</p>
                            <p class="text-sm text-muted">4 items • Total: $45.80</p>
                        </div>
                    </div>

                    <!-- Right: Today's Sales & Quick Actions -->
                    <div>
                        <div class="sales-grid">
                            <div class="sales-card">
                                <h5>Today's Sales</h5>
                                <div class="sales-summary">
                                    <span>Total:</span>
                                    <span class="sales-amount">$1,847</span>
                                </div>
                                <p class="text-sm text-muted">23 transactions • Avg. $80.30</p>
                            </div>

                            <div class="sales-card">
                                <h5>Insurance Claims</h5>
                                <div class="sales-summary">
                                    <span>Pending:</span>
                                    <span class="sales-amount">$523</span>
                                </div>
                                <p class="text-sm text-muted">8 claims awaiting processing</p>
                            </div>
                        </div>

                        <div class="search-section mt-4">
                            <h5 class="mb-3">Quick Bill by Prescription ID</h5>
                            <div class="search-box">
                                <input type="text" class="search-input" placeholder="Enter RX ID">
                                <button class="search-btn">Find & Bill</button>
                            </div>
                        </div>

                        <div class="manual-entry mt-4">
                            <h5 class="mb-3">Recent Transactions</h5>
                            <div class="medicine-item">
                                <div>
                                    <strong>RX-2024-1230</strong>
                                    <p class="text-sm text-muted">John Doe • $12.50</p>
                                </div>
                                <span class="text-sm">10:30 AM</span>
                            </div>
                            <div class="medicine-item">
                                <div>
                                    <strong>RX-2024-1229</strong>
                                    <p class="text-sm text-muted">Mary Wilson • $34.20</p>
                                </div>
                                <span class="text-sm">9:45 AM</span>
                            </div>
                            <div class="medicine-item">
                                <div>
                                    <strong>RX-2024-1228</strong>
                                    <p class="text-sm text-muted">James Brown • $8.75</p>
                                </div>
                                <span class="text-sm">9:15 AM</span>
                            </div>
                        </div>
                    </div>
                </div>

                <!-- Pharmacist View (Hidden by default) -->
                <div class="dashboard-body" id="pharmacistView" style="display: none;">
                    <!-- Left: Stock Management -->
                    <div>
                        <h5 class="mb-4">Inventory Management</h5>
                        
                        <div class="stock-grid">
                            <div class="stock-card">
                                <h4>Amoxicillin 500mg</h4>
                                <p class="text-sm text-muted">SKU: MED-001</p>
                                <div class="stock-level">
                                    <div class="stock-level-fill" style="width: 75%;"></div>
                                </div>
                                <div class="d-flex justify-content-between">
                                    <span>750 units</span>
                                    <span class="text-success">In Stock</span>
                                </div>
                                <div class="stock-actions">
                                    <button class="stock-btn stock-btn-edit">Edit</button>
                                    <button class="stock-btn stock-btn-reorder">Reorder</button>
                                </div>
                            </div>

                            <div class="stock-card">
                                <h4>Ibuprofen 400mg</h4>
                                <p class="text-sm text-muted">SKU: MED-002</p>
                                <div class="stock-level">
                                    <div class="stock-level-fill" style="width: 25%;"></div>
                                </div>
                                <div class="d-flex justify-content-between">
                                    <span>125 units</span>
                                    <span class="stock-low">Low Stock</span>
                                </div>
                                <div class="stock-actions">
                                    <button class="stock-btn stock-btn-edit">Edit</button>
                                    <button class="stock-btn stock-btn-reorder">Reorder</button>
                                </div>
                            </div>

                            <div class="stock-card">
                                <h4>Lisinopril 10mg</h4>
                                <p class="text-sm text-muted">SKU: MED-003</p>
                                <div class="stock-level">
                                    <div class="stock-level-fill" style="width: 60%;"></div>
                                </div>
                                <div class="d-flex justify-content-between">
                                    <span>300 units</span>
                                    <span class="text-success">In Stock</span>
                                </div>
                                <div class="stock-actions">
                                    <button class="stock-btn stock-btn-edit">Edit</button>
                                    <button class="stock-btn stock-btn-reorder">Reorder</button>
                                </div>
                            </div>
                        </div>

                        <button class="add-more-btn mt-4">
                            <i class="fas fa-plus-circle"></i> Add New Medicine to Inventory
                        </button>
                    </div>

                    <!-- Right: Dispensing Queue & Alerts -->
                    <div>
                        <h5 class="mb-4">Dispensing Queue</h5>
                        
                        <div class="prescription-card">
                            <div class="prescription-header">
                                <span class="prescription-id">RX-2024-1234</span>
                                <span class="prescription-status status-processing">To Dispense</span>
                            </div>
                            <p class="text-sm">Patient: John Doe • 3 items</p>
                            <div class="medicine-item" style="margin: 10px 0; padding: 5px;">
                                <span>Amoxicillin 500mg</span>
                                <span>21 capsules</span>
                            </div>
                            <button class="btn-signup mt-2" style="width: 100%;">Mark as Dispensed</button>
                        </div>

                        <div class="prescription-card">
                            <div class="prescription-header">
                                <span class="prescription-id">RX-2024-1235</span>
                                <span class="prescription-status status-processing">To Dispense</span>
                            </div>
                            <p class="text-sm">Patient: Jane Smith • 2 items</p>
                            <button class="btn-signup mt-2" style="width: 100%;">Mark as Dispensed</button>
                        </div>

                        <div class="search-section mt-4" style="background: #fee2e2; border-color: #ef4444;">
                            <h5 class="mb-3" style="color: #ef4444;">Low Stock Alerts</h5>
                            <div class="d-flex justify-content-between align-items-center">
                                <span>Ibuprofen 400mg</span>
                                <span class="stock-low">25 units left</span>
                            </div>
                            <div class="d-flex justify-content-between align-items-center mt-2">
                                <span>Metformin 500mg</span>
                                <span class="stock-low">18 units left</span>
                            </div>
                            <button class="btn-signup mt-3" style="background: #ef4444;">Generate Purchase Order</button>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </section>

    <!-- Features Grid -->
    <section class="features-section" style="background: var(--background-color);">
        <div class="container">
            <div class="text-center mb-8">
                <h2 class="display-4 font-bold mb-4">Complete Pharmacy Management Features</h2>
                <p class="text-muted text-xl max-w-2xl mx-auto">Everything you need to run an efficient pharmacy</p>
            </div>

            <div class="features-grid">
                <div class="feature-card">
                    <div class="feature-icon">
                        <i class="fas fa-prescription"></i>
                    </div>
                    <h3>E-Prescriptions</h3>
                    <p>Digital prescriptions directly from doctors, instantly available in pharmacy system. No more handwritten notes or misread medications.</p>
                </div>

                <div class="feature-card">
                    <div class="feature-icon">
                        <i class="fas fa-envelope"></i>
                    </div>
                    <h3>Instant Notifications</h3>
                    <p>Patients receive prescription details via email/SMS immediately after appointment. Includes prescription ID for quick pharmacy lookup.</p>
                </div>

                <div class="feature-card">
                    <div class="feature-icon">
                        <i class="fas fa-search"></i>
                    </div>
                    <h3>Prescription ID Lookup</h3>
                    <p>Quick access to prescriptions by entering the unique ID. No need to search by patient name or date.</p>
                </div>

                <div class="feature-card">
                    <div class="feature-icon">
                        <i class="fas fa-cash-register"></i>
                    </div>
                    <h3>Counter Sale Management</h3>
                    <p>Manual entry for walk-in customers without prescriptions. Perfect for OTC medicine sales.</p>
                </div>

                <div class="feature-card">
                    <div class="feature-icon">
                        <i class="fas fa-boxes"></i>
                    </div>
                    <h3>Inventory Management</h3>
                    <p>Real-time stock tracking, low stock alerts, and automatic inventory updates when medicines are dispensed.</p>
                </div>

                <div class="feature-card">
                    <div class="feature-icon">
                        <i class="fas fa-file-invoice-dollar"></i>
                    </div>
                    <h3>Insurance Integration</h3>
                    <p>Automatic insurance eligibility check and claim processing. Real-time co-pay calculation.</p>
                </div>

                <div class="feature-card">
                    <div class="feature-icon">
                        <i class="fas fa-chart-line"></i>
                    </div>
                    <h3>Sales Analytics</h3>
                    <p>Track daily sales, popular medicines, and revenue trends. Make data-driven inventory decisions.</p>
                </div>

                <div class="feature-card">
                    <div class="feature-icon">
                        <i class="fas fa-history"></i>
                    </div>
                    <h3>Prescription History</h3>
                    <p>Complete medication history for each patient, visible to doctors during follow-up appointments.</p>
                </div>

                <div class="feature-card">
                    <div class="feature-icon">
                        <i class="fas fa-shield-alt"></i>
                    </div>
                    <h3>Compliance & Security</h3>
                    <p>HIPAA compliant, audit trails for all dispensed medications, and role-based access control.</p>
                </div>
            </div>
        </div>
    </section>

    <!-- CTA Section -->
    <section class="cta-section">
        <div class="container">
            <div class="cta-content">
                <h2>Ready to Transform Your Pharmacy Operations?</h2>
                <p>Join 500+ pharmacies already using CareSuite for integrated prescription management</p>
                <div class="cta-buttons">
                    <a href="signup.jsp" class="cta-btn cta-btn-primary">Start Free Trial</a>
                    <a href="contact.jsp" class="cta-btn cta-btn-secondary">Contact Sales</a>
                </div>
                <p style="margin-top: 20px; font-size: 0.9rem; opacity: 0.8;">No credit card required • Free for patients • Integrated with major EMR systems</p>
            </div>
        </div>
    </section>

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
                        <li class="mb-3"><a href="Pharmacy.jsp" class="text-reset"><i class="fas fa-chevron-right me-2" style="font-size: 0.7rem;"></i>Pharmacy Management</a></li>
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

        // Switch Role Views
        function switchRole(role) {
            const tabs = document.querySelectorAll('.role-tab');
            tabs.forEach(tab => tab.classList.remove('active'));
            event.target.classList.add('active');

            // Hide all views
            document.getElementById('patientView').style.display = 'none';
            document.getElementById('billerView').style.display = 'none';
            document.getElementById('pharmacistView').style.display = 'none';

            // Show selected view
            if (role === 'patient') {
                document.getElementById('patientView').style.display = 'grid';
            } else if (role === 'biller') {
                document.getElementById('billerView').style.display = 'grid';
            } else if (role === 'pharmacist') {
                document.getElementById('pharmacistView').style.display = 'grid';
            }

            showNotification(`Switched to ${role} view`);
        }

        // Search Prescription
        function searchPrescription() {
            const searchInput = document.getElementById('prescriptionSearch');
            const searchResult = document.getElementById('searchResult');
            
            if (searchInput.value) {
                searchResult.style.display = 'block';
                showNotification(`Found prescription: ${searchInput.value}`);
            } else {
                alert('Please enter a prescription ID');
            }
        }

        // Show Workflow
        function showWorkflow() {
            document.querySelector('.workflow-section').scrollIntoView({ behavior: 'smooth' });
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

        // Add More Medicine (demo)
        document.querySelector('.add-more-btn')?.addEventListener('click', function() {
            showNotification('Add another medicine (demo feature)');
        });

        // Initialize everything
        document.addEventListener('DOMContentLoaded', function() {
            initTheme();
            initHeader();
            initScrollProgress();
            
            setTimeout(() => {
                showNotification('Welcome to Pharmacy Management! Your prescriptions are just an ID away.');
            }, 1000);
        });
    </script>
</body>
</html>