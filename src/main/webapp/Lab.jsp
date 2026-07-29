<%@ page language="java" contentType="text/html; charset=UTF-8" %>
<!DOCTYPE html>
<html lang="en">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>CareSuite - Lab Connect: Seamless Laboratory Integration</title>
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

        /* Lab Connect Hero Section */
        .lab-hero-section {
            position: relative;
            padding: 100px 0;
            background: linear-gradient(135deg, #f8fafc 0%, #f1f5f9 100%);
            overflow: hidden;
        }

        .lab-hero-content {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 60px;
            align-items: center;
        }

        .lab-hero-text h1 {
            font-size: 3.5rem;
            font-weight: 800;
            line-height: 1.2;
            margin-bottom: 24px;
            background: linear-gradient(135deg, var(--primary) 0%, #2563eb 100%);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            background-clip: text;
        }

        .lab-hero-text p {
            font-size: 1.2rem;
            color: var(--text-gray-color);
            margin-bottom: 32px;
        }

        .lab-stats-grid {
            display: grid;
            grid-template-columns: repeat(3, 1fr);
            gap: 24px;
            margin: 40px 0;
        }

        .lab-stat-item {
            text-align: center;
        }

        .lab-stat-number {
            font-size: 2.5rem;
            font-weight: 800;
            color: var(--primary);
            margin-bottom: 8px;
        }

        .lab-stat-label {
            font-size: 0.9rem;
            color: var(--text-gray-color);
        }

        .lab-hero-image {
            position: relative;
            animation: float 6s ease-in-out infinite;
        }

        .lab-hero-image img {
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

        /* Interactive Demo Section */
        .demo-section {
            padding: 100px 0;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
        }

        .demo-container {
            background: white;
            border-radius: 20px;
            box-shadow: 0 30px 60px rgba(0, 0, 0, 0.2);
            overflow: hidden;
        }

        .demo-header {
            background: #f8fafc;
            padding: 20px;
            border-bottom: 1px solid #e2e8f0;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }

        .demo-tabs {
            display: flex;
            gap: 8px;
        }

        .demo-tab {
            padding: 10px 20px;
            border-radius: 8px;
            cursor: pointer;
            transition: all 0.3s ease;
        }

        .demo-tab.active {
            background: var(--primary);
            color: white;
        }

        .demo-body {
            display: grid;
            grid-template-columns: 2fr 1fr;
            gap: 20px;
            padding: 20px;
        }

        /* Lab Request Cards */
        .lab-request-card {
            background: #f8fafc;
            border: 1px solid #e2e8f0;
            border-radius: 12px;
            padding: 20px;
            margin-bottom: 16px;
            transition: all 0.3s ease;
        }

        .lab-request-card:hover {
            transform: translateX(5px);
            border-color: var(--primary);
        }

        .lab-request-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 12px;
        }

        .lab-request-status {
            padding: 4px 12px;
            border-radius: 20px;
            font-size: 0.8rem;
            font-weight: 600;
        }

        .status-pending {
            background: #fef3c7;
            color: #d97706;
        }

        .status-completed {
            background: #d1fae5;
            color: #059669;
        }

        .status-processing {
            background: #dbeafe;
            color: #2563eb;
        }

        /* Document Attachment Section */
        .document-section {
            background: #f8fafc;
            border: 1px solid #e2e8f0;
            border-radius: 12px;
            padding: 20px;
            margin-top: 20px;
        }

        .document-item {
            display: flex;
            align-items: center;
            gap: 12px;
            padding: 12px;
            background: white;
            border: 1px solid #e2e8f0;
            border-radius: 8px;
            margin-bottom: 8px;
            transition: all 0.3s ease;
        }

        .document-item:hover {
            border-color: var(--primary);
            transform: translateX(5px);
        }

        .document-icon {
            width: 40px;
            height: 40px;
            background: rgba(140, 179, 105, 0.1);
            border-radius: 8px;
            display: flex;
            align-items: center;
            justify-content: center;
            color: var(--primary);
            font-size: 1.2rem;
        }

        .document-info {
            flex: 1;
        }

        .document-info h4 {
            font-size: 0.95rem;
            margin-bottom: 4px;
        }

        .document-info p {
            font-size: 0.8rem;
            color: #64748b;
        }

        .document-actions {
            display: flex;
            gap: 8px;
        }

        .document-btn {
            padding: 6px 12px;
            border-radius: 6px;
            font-size: 0.8rem;
            cursor: pointer;
            transition: all 0.3s ease;
            border: none;
        }

        .document-btn-view {
            background: #e2e8f0;
            color: #334155;
        }

        .document-btn-download {
            background: var(--primary);
            color: white;
        }

        .document-btn-attach {
            background: #2563eb;
            color: white;
        }

        /* Appointment Preview */
        .appointment-preview {
            background: #f8fafc;
            border: 1px solid #e2e8f0;
            border-radius: 12px;
            padding: 20px;
        }

        .appointment-item {
            display: flex;
            align-items: center;
            gap: 12px;
            padding: 12px;
            background: white;
            border: 1px solid #e2e8f0;
            border-radius: 8px;
            margin-bottom: 8px;
        }

        .appointment-date {
            text-align: center;
            min-width: 60px;
        }

        .appointment-date .day {
            font-size: 1.5rem;
            font-weight: 700;
            color: var(--primary);
        }

        .appointment-date .month {
            font-size: 0.8rem;
            color: #64748b;
        }

        .attached-docs {
            display: flex;
            gap: 4px;
            margin-top: 4px;
        }

        .attached-doc-badge {
            background: rgba(140, 179, 105, 0.1);
            color: var(--primary);
            padding: 2px 6px;
            border-radius: 12px;
            font-size: 0.7rem;
        }

        /* Features Grid */
        .features-section {
            padding: 100px 0;
            background: var(--surface-color);
        }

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

        .feature-card h3 {
            font-size: 1.3rem;
            margin-bottom: 16px;
        }

        .feature-card p {
            color: var(--text-gray-color);
            line-height: 1.6;
        }

        /* Benefits Section */
        .benefits-section {
            padding: 100px 0;
            background: var(--background-color);
        }

        .benefits-grid {
            display: grid;
            grid-template-columns: repeat(2, 1fr);
            gap: 30px;
            margin-top: 50px;
        }

        .benefit-item {
            display: flex;
            gap: 20px;
            align-items: flex-start;
            padding: 30px;
            background: var(--surface-color);
            border: 1px solid var(--border-color);
            border-radius: 16px;
            transition: all 0.3s ease;
        }

        .benefit-item:hover {
            transform: translateY(-5px);
            border-color: var(--primary);
        }

        .benefit-icon {
            width: 60px;
            height: 60px;
            background: rgba(140, 179, 105, 0.1);
            border-radius: 12px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1.5rem;
            color: var(--primary);
            flex-shrink: 0;
        }

        .benefit-content h4 {
            font-size: 1.2rem;
            margin-bottom: 8px;
        }

        .benefit-content p {
            color: var(--text-gray-color);
            line-height: 1.6;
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
            .lab-hero-content {
                grid-template-columns: 1fr;
                text-align: center;
            }

            .lab-hero-text h1 {
                font-size: 2.8rem;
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

            .features-grid {
                grid-template-columns: repeat(2, 1fr);
            }

            .footer-grid-elite {
                grid-template-columns: repeat(2, 1fr);
            }
        }

        @media (max-width: 768px) {
            .lab-hero-text h1 {
                font-size: 2.2rem;
            }

            .features-grid {
                grid-template-columns: 1fr;
            }

            .benefits-grid {
                grid-template-columns: 1fr;
            }

            .demo-body {
                grid-template-columns: 1fr;
            }

            .footer-grid-elite {
                grid-template-columns: 1fr;
            }

            .footer-bottom-elite {
                flex-direction: column;
                text-align: center;
            }

            .cta-buttons {
                flex-direction: column;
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

    <!-- Lab Connect Hero Section -->
    <section class="lab-hero-section">
        <div class="container">
            <div class="lab-hero-content">
                <div class="lab-hero-text">
                    <h1>Lab Connect<br><span class="text-primary">Seamless Lab Test Management</span></h1>
                    <p>From doctor's request to digital report - track your lab tests in real-time and attach results to future appointments automatically.</p>
                    
                    <div class="lab-stats-grid">
                        <div class="lab-stat-item">
                            <div class="lab-stat-number">500K+</div>
                            <div class="lab-stat-label">Tests Processed</div>
                        </div>
                        <div class="lab-stat-item">
                            <div class="lab-stat-number">2hrs</div>
                            <div class="lab-stat-label">Avg. Report Time</div>
                        </div>
                        <div class="lab-stat-item">
                            <div class="lab-stat-number">100%</div>
                            <div class="lab-stat-label">Digital Delivery</div>
                        </div>
                    </div>

                    <div class="d-flex gap-4">
                        <button class="btn-signup" style="padding: 15px 30px;" onclick="location.href='signup.jsp'">
                            <i class="fas fa-flask me-2"></i>Connect Lab
                        </button>
                        <button class="btn-login" style="padding: 15px 30px; border: 2px solid var(--primary);" onclick="showDemo()">
                            <i class="fas fa-play-circle me-2"></i>See How It Works
                        </button>
                    </div>
                </div>

                <div class="lab-hero-image">
                    <img src="https://images.unsplash.com/photo-1579154204601-01588f351e67?w=800&q=80" alt="Lab Testing">
                    
                    <div class="floating-card card-1">
                        <i class="fas fa-flask" style="color: var(--primary); font-size: 1.5rem;"></i>
                        <div>
                            <strong>Test Requested</strong>
                            <p style="font-size: 0.8rem; color: #666;">Complete Blood Count</p>
                        </div>
                    </div>

                    <div class="floating-card card-2">
                        <i class="fas fa-file-pdf" style="color: var(--primary); font-size: 1.5rem;"></i>
                        <div>
                            <strong>Report Ready</strong>
                            <p style="font-size: 0.8rem; color: #666;">Download Now</p>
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
                <h2 class="display-4 font-bold mb-4">The Complete Lab Journey</h2>
                <p class="text-muted text-xl max-w-2xl mx-auto">From doctor's request to digital report - track every step of your lab tests</p>
            </div>

            <div class="workflow-timeline">
                <!-- Step 1: Doctor Requests -->
                <div class="timeline-item">
                    <div class="timeline-icon">
                        <i class="fas fa-user-md"></i>
                    </div>
                    <div class="timeline-content">
                        <span class="timeline-step">Step 1</span>
                        <h3>Doctor Requests Lab Test</h3>
                        <p>During your appointment, your doctor identifies the need for lab tests and creates a digital lab request directly in CareSuite. The request includes specific tests, instructions, and any special preparations needed.</p>
                        <div class="mt-4 p-3" style="background: rgba(140, 179, 105, 0.1); border-radius: 8px;">
                            <i class="fas fa-prescription-bottle text-primary me-2"></i>
                            <span class="text-sm">Dr. Sarah Wilson requested: Complete Blood Count, Lipid Panel, Vitamin D</span>
                        </div>
                    </div>
                </div>

                <!-- Step 2: Patient Notification -->
                <div class="timeline-item">
                    <div class="timeline-icon">
                        <i class="fas fa-bell"></i>
                    </div>
                    <div class="timeline-content">
                        <span class="timeline-step">Step 2</span>
                        <h3>Instant Notification</h3>
                        <p>You receive an immediate notification via SMS, email, and app push notification with your lab request details. No more paper slips or lost requisition forms.</p>
                        <div class="mt-4 d-flex gap-3">
                            <div class="p-2" style="background: #f1f5f9; border-radius: 8px;">
                                <i class="fas fa-envelope text-primary"></i>
                            </div>
                            <div class="p-2" style="background: #f1f5f9; border-radius: 8px;">
                                <i class="fas fa-sms text-primary"></i>
                            </div>
                            <div class="p-2" style="background: #f1f5f9; border-radius: 8px;">
                                <i class="fas fa-bell text-primary"></i>
                            </div>
                        </div>
                    </div>
                </div>

                <!-- Step 3: Schedule & Visit Lab -->
                <div class="timeline-item">
                    <div class="timeline-icon">
                        <i class="fas fa-calendar-check"></i>
                    </div>
                    <div class="timeline-content">
                        <span class="timeline-step">Step 3</span>
                        <h3>Schedule & Visit Lab</h3>
                        <p>Book your lab appointment directly through the app. Choose from partner labs near you, see wait times, and schedule a convenient time. Show the digital QR code at the lab for quick check-in.</p>
                        <div class="mt-4 d-flex align-items-center gap-3">
                            <div style="background: white; padding: 8px; border-radius: 8px;">
                                <i class="fas fa-qrcode text-2xl text-primary"></i>
                            </div>
                            <span class="text-sm">Digital QR Code for contactless check-in</span>
                        </div>
                    </div>
                </div>

                <!-- Step 4: Sample Collection -->
                <div class="timeline-item">
                    <div class="timeline-icon">
                        <i class="fas fa-syringe"></i>
                    </div>
                    <div class="timeline-content">
                        <span class="timeline-step">Step 4</span>
                        <h3>Sample Collection</h3>
                        <p>At the lab, your sample is collected and the status updates in real-time. You can track when your sample is received, processed, and when results are being analyzed.</p>
                        <div class="mt-4">
                            <div class="d-flex justify-content-between mb-2">
                                <span>Sample Collected</span>
                                <span class="text-primary">✓</span>
                            </div>
                            <div class="d-flex justify-content-between mb-2">
                                <span>Processing</span>
                                <span class="text-primary">⟳</span>
                            </div>
                            <div class="d-flex justify-content-between">
                                <span>Quality Check</span>
                                <span class="text-muted">○</span>
                            </div>
                        </div>
                    </div>
                </div>

                <!-- Step 5: Results Processing -->
                <div class="timeline-item">
                    <div class="timeline-icon">
                        <i class="fas fa-microscope"></i>
                    </div>
                    <div class="timeline-content">
                        <span class="timeline-step">Step 5</span>
                        <h3>Results Processing</h3>
                        <p>Your samples are analyzed by automated systems and reviewed by lab professionals. You can see real-time progress as each test is completed.</p>
                        <div class="mt-4" style="background: #f1f5f9; padding: 12px; border-radius: 8px;">
                            <div class="d-flex justify-content-between mb-2">
                                <span>CBC</span>
                                <span class="text-success">Completed</span>
                            </div>
                            <div class="d-flex justify-content-between mb-2">
                                <span>Lipid Panel</span>
                                <span class="text-primary">In Progress</span>
                            </div>
                            <div class="d-flex justify-content-between">
                                <span>Vitamin D</span>
                                <span class="text-muted">Pending</span>
                            </div>
                        </div>
                    </div>
                </div>

                <!-- Step 6: Digital Report Generated -->
                <div class="timeline-item">
                    <div class="timeline-icon">
                        <i class="fas fa-file-pdf"></i>
                    </div>
                    <div class="timeline-content">
                        <span class="timeline-step">Step 6</span>
                        <h3>Digital Report Generated</h3>
                        <p>Once all results are verified, a comprehensive digital report is generated. You receive another notification that your report is ready.</p>
                        <div class="mt-4 document-item" style="border: 1px solid var(--primary);">
                            <div class="document-icon">
                                <i class="fas fa-file-pdf"></i>
                            </div>
                            <div class="document-info">
                                <h4>Lab_Report_2024_03_15.pdf</h4>
                                <p>Generated: Today at 2:30 PM • 2.4 MB</p>
                            </div>
                            <button class="document-btn document-btn-download">
                                <i class="fas fa-download"></i>
                            </button>
                        </div>
                    </div>
                </div>

                <!-- Step 7: Report in Dashboard -->
                <div class="timeline-item">
                    <div class="timeline-icon">
                        <i class="fas fa-tachometer-alt"></i>
                    </div>
                    <div class="timeline-content">
                        <span class="timeline-step">Step 7</span>
                        <h3>Report Available in Dashboard</h3>
                        <p>The report is automatically saved to your secure health dashboard. You can view it online, download as PDF, or share it with family members.</p>
                        <div class="mt-4 p-3" style="background: #f1f5f9; border-radius: 8px;">
                            <i class="fas fa-check-circle text-primary me-2"></i>
                            <span>Report stored securely in your medical records</span>
                        </div>
                    </div>
                </div>

                <!-- Step 8: Attach to Next Appointment -->
                <div class="timeline-item">
                    <div class="timeline-icon">
                        <i class="fas fa-paperclip"></i>
                    </div>
                    <div class="timeline-content">
                        <span class="timeline-step">Step 8</span>
                        <h3>Attach to Future Appointments</h3>
                        <p>When booking your next appointment or during check-in, you can attach relevant lab reports. Your doctor will have immediate access to all historical results.</p>
                        <div class="mt-4">
                            <div class="appointment-item">
                                <div class="appointment-date">
                                    <div class="day">15</div>
                                    <div class="month">APR</div>
                                </div>
                                <div style="flex: 1;">
                                    <strong>Follow-up with Dr. Wilson</strong>
                                    <div class="attached-docs">
                                        <span class="attached-doc-badge">
                                            <i class="fas fa-paperclip"></i> CBC Report
                                        </span>
                                        <span class="attached-doc-badge">
                                            <i class="fas fa-paperclip"></i> Lipid Panel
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

    <!-- Interactive Demo Section -->
    <section class="demo-section">
        <div class="container">
            <div style="text-align: center; color: white; margin-bottom: 40px;">
                <h2 style="color: white; font-size: 2.5rem;">See It In Action</h2>
                <p style="color: rgba(255,255,255,0.8); font-size: 1.1rem;">Interactive demo of the lab test workflow</p>
            </div>

            <div class="demo-container">
                <div class="demo-header">
                    <div class="demo-tabs">
                        <div class="demo-tab active" onclick="switchDemoTab('patient')">Patient View</div>
                        <div class="demo-tab" onclick="switchDemoTab('doctor')">Doctor View</div>
                        <div class="demo-tab" onclick="switchDemoTab('lab')">Lab View</div>
                    </div>
                    <div>
                        <span class="text-sm text-muted">Live Demo • Patient ID: P-12345</span>
                    </div>
                </div>

                <div class="demo-body" id="patientView">
                    <!-- Left Column - Lab Requests -->
                    <div>
                        <h4 class="mb-4">Active Lab Requests</h4>
                        
                        <div class="lab-request-card">
                            <div class="lab-request-header">
                                <h5>Complete Blood Count (CBC)</h5>
                                <span class="lab-request-status status-processing">Processing</span>
                            </div>
                            <p class="text-sm text-muted mb-2">Requested by: Dr. Sarah Wilson • Mar 15, 2024</p>
                            <div class="progress-bar" style="height: 6px; background: #e2e8f0; border-radius: 3px;">
                                <div class="bg-primary" style="width: 60%; height: 100%; border-radius: 3px;"></div>
                            </div>
                            <p class="text-sm mt-2">Sample collected • Processing in lab</p>
                        </div>

                        <div class="lab-request-card">
                            <div class="lab-request-header">
                                <h5>Lipid Panel</h5>
                                <span class="lab-request-status status-pending">Pending</span>
                            </div>
                            <p class="text-sm text-muted mb-2">Requested by: Dr. Sarah Wilson • Mar 15, 2024</p>
                            <p class="text-sm">Fasting required • Schedule your lab visit</p>
                            <button class="btn-signup mt-3" style="padding: 8px 16px; font-size: 0.9rem;">
                                <i class="fas fa-calendar me-2"></i>Schedule Appointment
                            </button>
                        </div>

                        <div class="lab-request-card">
                            <div class="lab-request-header">
                                <h5>Vitamin D Test</h5>
                                <span class="lab-request-status status-completed">Report Ready</span>
                            </div>
                            <p class="text-sm text-muted mb-2">Completed: Mar 14, 2024</p>
                            <div class="document-item" style="margin: 0; padding: 8px;">
                                <div class="document-icon" style="width: 30px; height: 30px;">
                                    <i class="fas fa-file-pdf"></i>
                                </div>
                                <div class="document-info">
                                    <h4 style="font-size: 0.9rem;">Vitamin_D_Report.pdf</h4>
                                </div>
                                <div class="document-actions">
                                    <button class="document-btn document-btn-view">
                                        <i class="fas fa-eye"></i>
                                    </button>
                                    <button class="document-btn document-btn-download">
                                        <i class="fas fa-download"></i>
                                    </button>
                                </div>
                            </div>
                        </div>
                    </div>

                    <!-- Right Column - Reports & Appointments -->
                    <div>
                        <h4 class="mb-4">Your Lab Reports</h4>
                        
                        <div class="document-section">
                            <h5 class="mb-3">Recent Reports</h5>
                            
                            <div class="document-item">
                                <div class="document-icon">
                                    <i class="fas fa-file-pdf"></i>
                                </div>
                                <div class="document-info">
                                    <h4>Complete_Blood_Count_Mar24.pdf</h4>
                                    <p>Uploaded: Mar 14, 2024 • 1.2 MB</p>
                                </div>
                                <div class="document-actions">
                                    <button class="document-btn document-btn-view">View</button>
                                    <button class="document-btn document-btn-download">
                                        <i class="fas fa-download"></i>
                                    </button>
                                </div>
                            </div>

                            <div class="document-item">
                                <div class="document-icon">
                                    <i class="fas fa-file-pdf"></i>
                                </div>
                                <div class="document-info">
                                    <h4>Lipid_Panel_Feb24.pdf</h4>
                                    <p>Uploaded: Feb 28, 2024 • 0.8 MB</p>
                                </div>
                                <div class="document-actions">
                                    <button class="document-btn document-btn-view">View</button>
                                    <button class="document-btn document-btn-download">
                                        <i class="fas fa-download"></i>
                                    </button>
                                </div>
                            </div>

                            <div class="document-item">
                                <div class="document-icon">
                                    <i class="fas fa-file-pdf"></i>
                                </div>
                                <div class="document-info">
                                    <h4>Thyroid_Panel_Feb24.pdf</h4>
                                    <p>Uploaded: Feb 15, 2024 • 1.1 MB</p>
                                </div>
                                <div class="document-actions">
                                    <button class="document-btn document-btn-view">View</button>
                                    <button class="document-btn document-btn-download">
                                        <i class="fas fa-download"></i>
                                    </button>
                                </div>
                            </div>
                        </div>

                        <h4 class="mb-3 mt-5">Upcoming Appointments</h4>
                        <div class="appointment-preview">
                            <div class="appointment-item">
                                <div class="appointment-date">
                                    <div class="day">20</div>
                                    <div class="month">MAR</div>
                                </div>
                                <div style="flex: 1;">
                                    <strong>Follow-up with Dr. Wilson</strong>
                                    <p class="text-sm text-muted">10:30 AM • Room 204</p>
                                    <div class="attached-docs">
                                        <span class="attached-doc-badge">
                                            <i class="fas fa-paperclip"></i> CBC Report
                                        </span>
                                        <span class="attached-doc-badge">
                                            <i class="fas fa-paperclip"></i> Lipid Panel
                                        </span>
                                    </div>
                                </div>
                                <button class="document-btn document-btn-attach">
                                    <i class="fas fa-paperclip"></i>
                                </button>
                            </div>

                            <div class="appointment-item">
                                <div class="appointment-date">
                                    <div class="day">05</div>
                                    <div class="month">APR</div>
                                </div>
                                <div style="flex: 1;">
                                    <strong>Annual Physical</strong>
                                    <p class="text-sm text-muted">2:00 PM • Dr. Chen</p>
                                </div>
                                <button class="document-btn document-btn-attach">
                                    <i class="fas fa-paperclip"></i> Attach
                                </button>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </section>

    <!-- Features Section -->
    <section class="features-section">
        <div class="container">
            <div class="text-center mb-8">
                <h2 class="display-4 font-bold mb-4">Why Choose Lab Connect?</h2>
                <p class="text-muted text-xl max-w-2xl mx-auto">Powerful features that streamline the entire lab testing process</p>
            </div>

            <div class="features-grid">
                <div class="feature-card">
                    <div class="feature-icon">
                        <i class="fas fa-bell"></i>
                    </div>
                    <h3>Real-Time Notifications</h3>
                    <p>Get instant alerts when tests are requested, samples collected, and reports ready. Never wonder about your lab status again.</p>
                </div>

                <div class="feature-card">
                    <div class="feature-icon">
                        <i class="fas fa-qrcode"></i>
                    </div>
                    <h3>Digital QR Check-in</h3>
                    <p>Skip the paperwork with QR code-based check-in at partner labs. Contactless, fast, and error-free.</p>
                </div>

                <div class="feature-card">
                    <div class="feature-icon">
                        <i class="fas fa-chart-line"></i>
                    </div>
                    <h3>Trend Tracking</h3>
                    <p>View your lab results over time with interactive charts. Track improvements and identify patterns in your health data.</p>
                </div>

                <div class="feature-card">
                    <div class="feature-icon">
                        <i class="fas fa-file-pdf"></i>
                    </div>
                    <h3>Secure Digital Reports</h3>
                    <p>All reports are encrypted and stored securely. Access them anytime, anywhere, and share with healthcare providers instantly.</p>
                </div>

                <div class="feature-card">
                    <div class="feature-icon">
                        <i class="fas fa-paperclip"></i>
                    </div>
                    <h3>Smart Attachments</h3>
                    <p>Automatically attach relevant lab reports to upcoming appointments. Your doctor will have all context before you walk in.</p>
                </div>

                <div class="feature-card">
                    <div class="feature-icon">
                        <i class="fas fa-shield-alt"></i>
                    </div>
                    <h3>HIPAA Compliant</h3>
                    <p>Your lab data is protected with enterprise-grade security and full HIPAA compliance. You control who sees your results.</p>
                </div>
            </div>
        </div>
    </section>

    <!-- Benefits Section -->
    <section class="benefits-section">
        <div class="container">
            <div class="text-center mb-8">
                <h2 class="display-4 font-bold mb-4">Benefits For Everyone</h2>
                <p class="text-muted text-xl max-w-2xl mx-auto">Lab Connect improves the experience for patients, doctors, and lab staff</p>
            </div>

            <div class="benefits-grid">
                <div class="benefit-item">
                    <div class="benefit-icon">
                        <i class="fas fa-user"></i>
                    </div>
                    <div class="benefit-content">
                        <h4>For Patients</h4>
                        <p>No more paper reports to carry or lose. All your lab results are in one place, accessible from any device. Attach them to appointments with one click.</p>
                    </div>
                </div>

                <div class="benefit-item">
                    <div class="benefit-icon">
                        <i class="fas fa-user-md"></i>
                    </div>
                    <div class="benefit-content">
                        <h4>For Doctors</h4>
                        <p>View complete lab history instantly during appointments. See trends over time and make more informed decisions with all data at your fingertips.</p>
                    </div>
                </div>

                <div class="benefit-item">
                    <div class="benefit-icon">
                        <i class="fas fa-flask"></i>
                    </div>
                    <div class="benefit-content">
                        <h4>For Labs</h4>
                        <p>Reduce paperwork and manual data entry. Digital requests and results mean fewer errors and faster turnaround times.</p>
                    </div>
                </div>

                <div class="benefit-item">
                    <div class="benefit-icon">
                        <i class="fas fa-hospital"></i>
                    </div>
                    <div class="benefit-content">
                        <h4>For Healthcare Systems</h4>
                        <p>Complete integration with existing EMR systems. Standardized data format and improved care coordination across the network.</p>
                    </div>
                </div>
            </div>
        </div>
    </section>

    <!-- Partner Labs Section -->
    <section class="features-section" style="background: var(--background-color);">
        <div class="container">
            <div class="text-center mb-8">
                <h2 class="display-4 font-bold mb-4">Trusted Partner Labs</h2>
                <p class="text-muted text-xl max-w-2xl mx-auto">Connect with leading laboratories in your area</p>
            </div>

            <div class="d-flex  gap-5 flex-wrap mb-8" style="justify-content: center;">
                <div style="text-align: center;">
                    <div style="width: 100px; height: 100px; background: #f1f5f9; border-radius: 50%; display: flex; align-items: center; justify-content: center; margin: 0 auto 15px;">
                        <i class="fas fa-flask text-3xl text-primary"></i>
                    </div>
                    <h4>Quest Diagnostics</h4>
                </div>
                <div style="text-align: center;">
                    <div style="width: 100px; height: 100px; background: #f1f5f9; border-radius: 50%; display: flex; align-items: center; justify-content: center; margin: 0 auto 15px;">
                        <i class="fas fa-microscope text-3xl text-primary"></i>
                    </div>
                    <h4>LabCorp</h4>
                </div>
                <div style="text-align: center;">
                    <div style="width: 100px; height: 100px; background: #f1f5f9; border-radius: 50%; display: flex; align-items: center; justify-content: center; margin: 0 auto 15px;">
                        <i class="fas fa-dna text-3xl text-primary"></i>
                    </div>
                    <h4>BioReference</h4>
                </div>
                <div style="text-align: center;">
                    <div style="width: 100px; height: 100px; background: #f1f5f9; border-radius: 50%; display: flex; align-items: center; justify-content: center; margin: 0 auto 15px;">
                        <i class="fas fa-vial text-3xl text-primary"></i>
                    </div>
                    <h4>Sonora Quest</h4>
                </div>
            </div>

            <p class="text-center text-muted">+ 200 more regional and hospital-based laboratories</p>
        </div>
    </section>

    <!-- CTA Section -->
    <section class="cta-section">
        <div class="container">
            <div class="cta-content">
                <h2>Ready to Transform Your Lab Experience?</h2>
                <p>Join thousands of patients and healthcare providers using Lab Connect for seamless test management</p>
                <div class="cta-buttons">
                    <a href="signup.jsp" class="cta-btn cta-btn-primary">Start Free Trial</a>
                    <a href="contact.jsp" class="cta-btn cta-btn-secondary">Contact Sales</a>
                </div>
                <p style="margin-top: 20px; font-size: 0.9rem; opacity: 0.8;">No credit card required • Free for patients • Integrated with major labs</p>
            </div>
        </div>
    </section>

    <!-- Elite Footer -->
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

        // Switch Demo Tab
        function switchDemoTab(view) {
            const tabs = document.querySelectorAll('.demo-tab');
            tabs.forEach(tab => tab.classList.remove('active'));
            event.target.classList.add('active');
            
            showNotification(`Switched to ${view} view`);
        }

        // Show Demo
        function showDemo() {
            document.querySelector('.demo-section').scrollIntoView({ behavior: 'smooth' });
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

        // Initialize everything
        document.addEventListener('DOMContentLoaded', function() {
            initTheme();
            initHeader();
            initScrollProgress();
            
            setTimeout(() => {
                showNotification('Welcome to Lab Connect! Track your tests in real-time.');
            }, 1000);
        });
    </script>
</body>
</html>