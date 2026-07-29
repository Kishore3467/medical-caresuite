<%@ page language="java" contentType="text/html; charset=UTF-8" %>
<!DOCTYPE html>
<html lang="en">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>CareSuite - Electronic Medical Records (EMR)</title>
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
            --transition-bounce: cubic-bezier(0.175, 0.885, 0.32, 1.275);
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

        .display-font {
            font-family: 'Poppins', sans-serif;
        }

        h1,
        h2,
        h3,
        h4,
        h5,
        h6 {
            font-family: 'Poppins', sans-serif;
            font-weight: 700;
            color: var(--text-color);
        }

        a {
            text-decoration: none;
            color: inherit;
            transition: color var(--transition-speed) ease;
        }

        ul {
            list-style: none;
        }

        img {
            max-width: 100%;
            height: auto;
            display: block;
        }

        .container {
            width: 100%;
            max-width: 1280px;
            margin: 0 auto;
            padding: 0 1rem;
        }

        @media (min-width: 640px) {
            .container {
                padding: 0 1.5rem;
            }
        }

        @media (min-width: 1024px) {
            .container {
                padding: 0 2rem;
            }
        }

        /* Utility Classes */
        .text-center {
            text-align: center;
        }

        .text-left {
            text-align: left;
        }

        .text-right {
            text-align: right;
        }

        .d-flex {
            display: flex;
        }

        .align-items-center {
            align-items: center;
        }

        .justify-content-center {
            justify-content: center;
        }

        .justify-content-between {
            justify-content: space-between;
        }

        .flex-column {
            flex-direction: column;
        }

        .flex-wrap {
            flex-wrap: wrap;
        }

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
        .mt-10 { margin-top: 2.5rem; }

        .p-1 { padding: 0.25rem; }
        .p-2 { padding: 0.5rem; }
        .p-3 { padding: 0.75rem; }
        .p-4 { padding: 1rem; }
        .p-5 { padding: 1.25rem; }

        .text-primary {
            color: var(--primary) !important;
        }

        .text-muted {
            color: var(--text-gray-color) !important;
        }

        .bg-primary {
            background-color: var(--primary) !important;
        }

        .bg-surface {
            background-color: var(--surface-color) !important;
        }

        .font-bold {
            font-weight: 700 !important;
        }

        .font-semibold {
            font-weight: 600 !important;
        }

        .text-sm {
            font-size: 0.875rem !important;
        }
        .text-base {
            font-size: 1rem !important;
        }
        .text-lg {
            font-size: 1.125rem !important;
        }
        .text-xl {
            font-size: 1.25rem !important;
        }
        .text-2xl {
            font-size: 1.5rem !important;
        }
        .text-3xl {
            font-size: 1.875rem !important;
        }
        .text-4xl {
            font-size: 2.25rem !important;
        }

        .display-1 { font-size: 5rem !important; }
        .display-2 { font-size: 4rem !important; }
        .display-3 { font-size: 3.5rem !important; }
        .display-4 { font-size: 3rem !important; }

        .tracking-widest {
            letter-spacing: 0.1em;
        }

        .uppercase {
            text-transform: uppercase;
        }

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

        .logo-section {
            display: flex;
            align-items: center;
            gap: 12px;
        }

        .logo {
            display: flex;
            align-items: center;
            gap: 8px;
            text-decoration: none;
            transition: transform 0.3s ease;
        }

        .logo:hover {
            transform: translateY(-1px);
        }

        .logo-icon {
            font-size: 1.75rem;
            color: var(--primary);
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
            .desktop-nav {
                display: flex;
            }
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
            line-height: 1.5;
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
            transition: all 0.2s ease;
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
            transition: all 0.2s ease;
            flex-shrink: 0;
        }

        @media (min-width: 1024px) {
            .mobile-menu-btn {
                display: none;
            }
        }

        /* Mobile Menu Overlay */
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

        /* EMR Hero Section */
        .emr-hero-section {
            position: relative;
            padding: 100px 0;
            background: linear-gradient(135deg, #f8fafc 0%, #f1f5f9 100%);
            overflow: hidden;
        }

        .emr-hero-content {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 60px;
            align-items: center;
        }

        .emr-hero-text h1 {
            font-size: 3.5rem;
            font-weight: 800;
            line-height: 1.2;
            margin-bottom: 24px;
            background: linear-gradient(135deg, var(--primary) 0%, #2c5282 100%);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            background-clip: text;
        }

        .emr-hero-text p {
            font-size: 1.2rem;
            color: var(--text-gray-color);
            margin-bottom: 32px;
        }

        .emr-stats-grid {
            display: grid;
            grid-template-columns: repeat(3, 1fr);
            gap: 24px;
            margin: 40px 0;
        }

        .emr-stat-item {
            text-align: center;
        }

        .emr-stat-number {
            font-size: 2.5rem;
            font-weight: 800;
            color: var(--primary);
            margin-bottom: 8px;
        }

        .emr-stat-label {
            font-size: 0.9rem;
            color: var(--text-gray-color);
        }

        .emr-hero-image {
            position: relative;
            animation: float 6s ease-in-out infinite;
        }

        .emr-hero-image img {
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

        /* Features Section */
        .emr-features-section {
            padding: 100px 0;
            background: var(--background-color);
        }

        .section-title {
            text-align: center;
            margin-bottom: 60px;
        }

        .section-title h2 {
            font-size: 2.5rem;
            font-weight: 800;
            color: var(--text-color);
            margin-bottom: 16px;
        }

        .section-title p {
            font-size: 1.1rem;
            color: var(--text-gray-color);
            max-width: 600px;
            margin: 0 auto;
        }

        .features-grid {
            display: grid;
            grid-template-columns: repeat(3, 1fr);
            gap: 30px;
        }

        .feature-card {
            background: var(--surface-color);
            border: 1px solid var(--border-color);
            border-radius: 20px;
            padding: 40px 30px;
            transition: all 0.3s ease;
            position: relative;
            overflow: hidden;
        }

        .feature-card:hover {
            transform: translateY(-10px);
            border-color: var(--primary);
            box-shadow: 0 20px 40px rgba(140, 179, 105, 0.1);
        }

        .feature-icon {
            width: 70px;
            height: 70px;
            background: rgba(140, 179, 105, 0.1);
            border-radius: 16px;
            display: flex;
            align-items: center;
            justify-content: center;
            margin-bottom: 24px;
            font-size: 2rem;
            color: var(--primary);
            transition: all 0.3s ease;
        }

        .feature-card:hover .feature-icon {
            background: var(--primary);
            color: white;
            transform: scale(1.1) rotate(5deg);
        }

        .feature-card h3 {
            font-size: 1.3rem;
            margin-bottom: 16px;
            color: var(--text-color);
        }

        .feature-card p {
            color: var(--text-gray-color);
            line-height: 1.6;
        }

        /* EMR Dashboard Preview */
        .emr-dashboard-preview {
            padding: 80px 0;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            position: relative;
            overflow: hidden;
        }

        .emr-dashboard-container {
            background: white;
            border-radius: 20px;
            box-shadow: 0 30px 60px rgba(0, 0, 0, 0.2);
            overflow: hidden;
            position: relative;
            z-index: 2;
        }

        .emr-dashboard-header {
            background: #f8fafc;
            padding: 20px;
            border-bottom: 1px solid #e2e8f0;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }

        .emr-patient-info {
            display: flex;
            align-items: center;
            gap: 16px;
        }

        .emr-patient-avatar {
            width: 50px;
            height: 50px;
            border-radius: 50%;
            background: var(--primary);
            display: flex;
            align-items: center;
            justify-content: center;
            color: white;
            font-size: 1.5rem;
        }

        .emr-patient-details h4 {
            font-size: 1.1rem;
            margin-bottom: 4px;
        }

        .emr-patient-details p {
            font-size: 0.9rem;
            color: #64748b;
        }

        .emr-dashboard-tabs {
            display: flex;
            gap: 8px;
            background: #f1f5f9;
            padding: 8px;
            border-radius: 10px;
        }

        .emr-tab {
            padding: 8px 16px;
            border-radius: 8px;
            font-size: 0.9rem;
            cursor: pointer;
            transition: all 0.3s ease;
        }

        .emr-tab.active {
            background: var(--primary);
            color: white;
        }

        .emr-dashboard-body {
            display: grid;
            grid-template-columns: 2fr 1fr;
            gap: 20px;
            padding: 20px;
        }

        .emr-vitals-grid {
            display: grid;
            grid-template-columns: repeat(2, 1fr);
            gap: 16px;
            margin-bottom: 20px;
        }

        .emr-vital-card {
            background: #f8fafc;
            padding: 16px;
            border-radius: 12px;
            border: 1px solid #e2e8f0;
        }

        .emr-vital-label {
            font-size: 0.85rem;
            color: #64748b;
            margin-bottom: 4px;
        }

        .emr-vital-value {
            font-size: 1.5rem;
            font-weight: 700;
            color: var(--text-color);
        }

        .emr-vital-trend {
            font-size: 0.8rem;
            color: #10b981;
        }

        .emr-timeline {
            background: #f8fafc;
            border-radius: 12px;
            padding: 20px;
            border: 1px solid #e2e8f0;
        }

        .emr-timeline-item {
            display: flex;
            gap: 16px;
            padding: 12px 0;
            border-bottom: 1px solid #e2e8f0;
        }

        .emr-timeline-item:last-child {
            border-bottom: none;
        }

        .emr-timeline-time {
            font-size: 0.85rem;
            color: #64748b;
            min-width: 60px;
        }

        .emr-timeline-content h5 {
            font-size: 0.95rem;
            margin-bottom: 4px;
        }

        .emr-timeline-content p {
            font-size: 0.85rem;
            color: #64748b;
        }

        /* Benefits Section */
        .emr-benefits-section {
            padding: 100px 0;
            background: var(--surface-color);
        }

        .benefits-grid {
            display: grid;
            grid-template-columns: repeat(2, 1fr);
            gap: 40px;
        }

        .benefit-item {
            display: flex;
            gap: 20px;
            align-items: flex-start;
        }

        .benefit-icon {
            width: 50px;
            height: 50px;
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
            color: var(--text-color);
        }

        .benefit-content p {
            color: var(--text-gray-color);
            line-height: 1.6;
        }

        /* Integration Section */
        .emr-integration-section {
            padding: 100px 0;
            background: var(--background-color);
        }

        .integration-logos {
            display: flex;
            justify-content: center;
            align-items: center;
            gap: 60px;
            flex-wrap: wrap;
            margin: 60px 0;
            opacity: 0.7;
            filter: grayscale(100%);
            transition: all 0.3s ease;
        }

        .integration-logos:hover {
            filter: grayscale(0%);
            opacity: 1;
        }

        .integration-logo {
            font-size: 2.5rem;
            color: var(--text-gray-color);
        }

        /* CTA Section */
        .emr-cta-section {
            padding: 80px 0;
            background: linear-gradient(135deg, var(--primary) 0%, #2c5282 100%);
            color: white;
            text-align: center;
        }

        .emr-cta-content h2 {
            font-size: 2.5rem;
            margin-bottom: 20px;
        }

        .emr-cta-content p {
            font-size: 1.2rem;
            margin-bottom: 40px;
            opacity: 0.9;
        }

        .emr-cta-buttons {
            display: flex;
            gap: 20px;
            justify-content: center;
        }

        .emr-cta-btn {
            padding: 15px 40px;
            border-radius: 10px;
            font-weight: 600;
            font-size: 1.1rem;
            transition: all 0.3s ease;
        }

        .emr-cta-btn-primary {
            background: white;
            color: var(--primary);
        }

        .emr-cta-btn-primary:hover {
            transform: translateY(-5px);
            box-shadow: 0 10px 30px rgba(0, 0, 0, 0.2);
        }

        .emr-cta-btn-secondary {
            background: transparent;
            color: white;
            border: 2px solid white;
        }

        .emr-cta-btn-secondary:hover {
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

        .dark-mode-toggle:hover {
            transform: scale(1.1);
            box-shadow: 0 6px 16px rgba(0, 0, 0, 0.3);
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

        /* Elite Footer */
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

        /* Responsive Design */
        @media (max-width: 1024px) {
            .emr-hero-content {
                grid-template-columns: 1fr;
                text-align: center;
            }

            .emr-hero-text h1 {
                font-size: 2.8rem;
            }

            .features-grid {
                grid-template-columns: repeat(2, 1fr);
            }

            .footer-grid-elite {
                grid-template-columns: repeat(2, 1fr);
            }
        }

        @media (max-width: 768px) {
            .emr-hero-text h1 {
                font-size: 2.2rem;
            }

            .features-grid {
                grid-template-columns: 1fr;
            }

            .benefits-grid {
                grid-template-columns: 1fr;
            }

            .emr-dashboard-body {
                grid-template-columns: 1fr;
            }

            .footer-grid-elite {
                grid-template-columns: 1fr;
                gap: 40px;
            }

            .footer-bottom-elite {
                flex-direction: column;
                text-align: center;
                gap: 20px;
            }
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

    <!-- EMR Hero Section -->
    <section class="emr-hero-section">
        <div class="container">
            <div class="emr-hero-content">
                <div class="emr-hero-text">
                    <h1>Electronic Medical Records<br><span class="text-primary">Reimagined for Modern Healthcare</span></h1>
                    <p>Experience the future of patient data management with CareSuite's intelligent EMR system. Secure, accessible, and designed for clinical excellence.</p>
                    
                    <div class="emr-stats-grid">
                        <div class="emr-stat-item">
                            <div class="emr-stat-number">10M+</div>
                            <div class="emr-stat-label">Patient Records</div>
                        </div>
                        <div class="emr-stat-item">
                            <div class="emr-stat-number">99.9%</div>
                            <div class="emr-stat-label">Uptime</div>
                        </div>
                        <div class="emr-stat-item">
                            <div class="emr-stat-number">24/7</div>
                            <div class="emr-stat-label">Support</div>
                        </div>
                    </div>

                    <div class="care-suite-cta-buttons">
                        <button class="care-suite-btn care-suite-btn-primary" onclick="location.href='signup.jsp'">
                            <i class="fas fa-rocket"></i> Start Free Trial
                        </button>
                        <button class="care-suite-btn care-suite-btn-secondary" onclick="showDemoModal()">
                            <i class="fas fa-calendar-check"></i> Schedule Demo
                        </button>
                    </div>
                </div>

                <div class="emr-hero-image">
                    <img src="https://images.unsplash.com/photo-1576091160399-112ba8d25d1d?w=800&q=80" alt="EMR Dashboard">
                    
                    <div class="floating-card card-1">
                        <i class="fas fa-shield-alt" style="color: var(--primary); font-size: 1.5rem;"></i>
                        <div>
                            <strong>HIPAA Compliant</strong>
                            <p style="font-size: 0.8rem; color: #666;">End-to-end encryption</p>
                        </div>
                    </div>

                    <div class="floating-card card-2">
                        <i class="fas fa-cloud-upload-alt" style="color: var(--primary); font-size: 1.5rem;"></i>
                        <div>
                            <strong>Cloud Sync</strong>
                            <p style="font-size: 0.8rem; color: #666;">Real-time updates</p>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </section>

    <!-- Features Section -->
    <section class="emr-features-section">
        <div class="container">
            <div class="section-title">
                <h2>Comprehensive EMR Features</h2>
                <p>Everything you need to manage patient records efficiently and securely</p>
            </div>

            <div class="features-grid">
                <div class="feature-card">
                    <div class="feature-icon">
                        <i class="fas fa-file-medical"></i>
                    </div>
                    <h3>Digital Charting</h3>
                    <p>Create, update, and manage patient charts digitally with customizable templates and quick-entry options.</p>
                </div>

                <div class="feature-card">
                    <div class="feature-icon">
                        <i class="fas fa-prescription-bottle"></i>
                    </div>
                    <h3>e-Prescribing</h3>
                    <p>Send prescriptions directly to pharmacies with integrated drug interaction checking and dosage recommendations.</p>
                </div>

                <div class="feature-card">
                    <div class="feature-icon">
                        <i class="fas fa-microscope"></i>
                    </div>
                    <h3>Lab Integration</h3>
                    <p>Seamlessly receive and integrate lab results directly into patient records with automatic flagging of abnormal values.</p>
                </div>

                <div class="feature-card">
                    <div class="feature-icon">
                        <i class="fas fa-calendar-check"></i>
                    </div>
                    <h3>Appointment Management</h3>
                    <p>Schedule, reschedule, and track appointments with automated reminders and waitlist management.</p>
                </div>

                <div class="feature-card">
                    <div class="feature-icon">
                        <i class="fas fa-chart-line"></i>
                    </div>
                    <h3>Clinical Analytics</h3>
                    <p>Track patient outcomes, treatment efficacy, and population health trends with advanced analytics tools.</p>
                </div>

                <div class="feature-card">
                    <div class="feature-icon">
                        <i class="fas fa-shield-alt"></i>
                    </div>
                    <h3>Security & Compliance</h3>
                    <p>Enterprise-grade security with HIPAA compliance, audit trails, and role-based access control.</p>
                </div>
            </div>
        </div>
    </section>

    <!-- EMR Dashboard Preview -->
    <section class="emr-dashboard-preview">
        <div class="container">
            <div style="text-align: center; color: white; margin-bottom: 40px;">
                <h2 style="color: white; font-size: 2.5rem;">Experience the EMR Dashboard</h2>
                <p style="color: rgba(255,255,255,0.8); font-size: 1.1rem;">Interactive preview of our intelligent EMR system</p>
            </div>

            <div class="emr-dashboard-container">
                <div class="emr-dashboard-header">
                    <div class="emr-patient-info">
                        <div class="emr-patient-avatar">
                            <i class="fas fa-user"></i>
                        </div>
                        <div class="emr-patient-details">
                            <h4>Sarah Johnson</h4>
                            <p>DOB: 05/15/1985 • MRN: MR-2024-01234</p>
                        </div>
                    </div>
                    <div class="emr-dashboard-tabs">
                        <div class="emr-tab active">Overview</div>
                        <div class="emr-tab">Vitals</div>
                        <div class="emr-tab">Labs</div>
                        <div class="emr-tab">Medications</div>
                        <div class="emr-tab">Notes</div>
                    </div>
                </div>

                <div class="emr-dashboard-body">
                    <div>
                        <h4 style="margin-bottom: 16px;">Patient Vitals</h4>
                        <div class="emr-vitals-grid">
                            <div class="emr-vital-card">
                                <div class="emr-vital-label">Blood Pressure</div>
                                <div class="emr-vital-value">128/82</div>
                                <div class="emr-vital-trend"><i class="fas fa-arrow-up"></i> +2 from last visit</div>
                            </div>
                            <div class="emr-vital-card">
                                <div class="emr-vital-label">Heart Rate</div>
                                <div class="emr-vital-value">72 bpm</div>
                                <div class="emr-vital-trend"><i class="fas fa-check-circle" style="color: #10b981;"></i> Normal</div>
                            </div>
                            <div class="emr-vital-card">
                                <div class="emr-vital-label">Temperature</div>
                                <div class="emr-vital-value">98.6°F</div>
                                <div class="emr-vital-trend">Normal</div>
                            </div>
                            <div class="emr-vital-card">
                                <div class="emr-vital-label">O2 Saturation</div>
                                <div class="emr-vital-value">98%</div>
                                <div class="emr-vital-trend">Normal</div>
                            </div>
                            <div class="emr-vital-card">
                                <div class="emr-vital-label">Respiratory Rate</div>
                                <div class="emr-vital-value">16/min</div>
                                <div class="emr-vital-trend">Normal</div>
                            </div>
                            <div class="emr-vital-card">
                                <div class="emr-vital-label">Pain Level</div>
                                <div class="emr-vital-value">2/10</div>
                                <div class="emr-vital-trend">Mild</div>
                            </div>
                        </div>

                        <h4 style="margin: 24px 0 16px;">Recent Lab Results</h4>
                        <div style="background: #f8fafc; border-radius: 12px; padding: 16px;">
                            <div style="display: flex; justify-content: space-between; padding: 8px 0; border-bottom: 1px solid #e2e8f0;">
                                <span><strong>Test</strong></span>
                                <span><strong>Result</strong></span>
                                <span><strong>Range</strong></span>
                            </div>
                            <div style="display: flex; justify-content: space-between; padding: 8px 0; border-bottom: 1px solid #e2e8f0;">
                                <span>Complete Blood Count</span>
                                <span style="color: #10b981;">Normal</span>
                                <span>4.5-11.0</span>
                            </div>
                            <div style="display: flex; justify-content: space-between; padding: 8px 0; border-bottom: 1px solid #e2e8f0;">
                                <span>Hemoglobin A1c</span>
                                <span style="color: #f59e0b;">5.8%</span>
                                <span>&lt;5.7%</span>
                            </div>
                            <div style="display: flex; justify-content: space-between; padding: 8px 0;">
                                <span>Lipid Panel</span>
                                <span style="color: #10b981;">Normal</span>
                                <span>See details</span>
                            </div>
                        </div>
                    </div>

                    <div>
                        <h4 style="margin-bottom: 16px;">Recent Activity</h4>
                        <div class="emr-timeline">
                            <div class="emr-timeline-item">
                                <div class="emr-timeline-time">09:30 AM</div>
                                <div class="emr-timeline-content">
                                    <h5>Vitals Recorded</h5>
                                    <p>Blood pressure, heart rate, temperature updated</p>
                                </div>
                            </div>
                            <div class="emr-timeline-item">
                                <div class="emr-timeline-time">Yesterday</div>
                                <div class="emr-timeline-content">
                                    <h5>Lab Results Received</h5>
                                    <p>Complete blood count results available</p>
                                </div>
                            </div>
                            <div class="emr-timeline-item">
                                <div class="emr-timeline-time">2 days ago</div>
                                <div class="emr-timeline-content">
                                    <h5>Prescription Refilled</h5>
                                    <p>Metformin 500mg - 30 day supply</p>
                                </div>
                            </div>
                            <div class="emr-timeline-item">
                                <div class="emr-timeline-time">3 days ago</div>
                                <div class="emr-timeline-content">
                                    <h5>Appointment Completed</h5>
                                    <p>Follow-up with Dr. Williams</p>
                                </div>
                            </div>
                            <div class="emr-timeline-item">
                                <div class="emr-timeline-time">1 week ago</div>
                                <div class="emr-timeline-content">
                                    <h5>Imaging Report</h5>
                                    <p>Chest X-ray results: Normal</p>
                                </div>
                            </div>
                        </div>

                        <div style="margin-top: 24px;">
                            <h4 style="margin-bottom: 16px;">Current Medications</h4>
                            <div style="background: #f8fafc; border-radius: 12px; padding: 16px;">
                                <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 12px;">
                                    <div>
                                        <strong>Metformin</strong>
                                        <p style="font-size: 0.85rem; color: #64748b;">500mg twice daily</p>
                                    </div>
                                    <span style="background: #10b981; color: white; padding: 4px 8px; border-radius: 12px; font-size: 0.75rem;">Active</span>
                                </div>
                                <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 12px;">
                                    <div>
                                        <strong>Lisinopril</strong>
                                        <p style="font-size: 0.85rem; color: #64748b;">10mg once daily</p>
                                    </div>
                                    <span style="background: #10b981; color: white; padding: 4px 8px; border-radius: 12px; font-size: 0.75rem;">Active</span>
                                </div>
                                <div style="display: flex; justify-content: space-between; align-items: center;">
                                    <div>
                                        <strong>Atorvastatin</strong>
                                        <p style="font-size: 0.85rem; color: #64748b;">20mg once daily</p>
                                    </div>
                                    <span style="background: #f59e0b; color: white; padding: 4px 8px; border-radius: 12px; font-size: 0.75rem;">Pending</span>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </section>

    <!-- Benefits Section -->
    <section class="emr-benefits-section">
        <div class="container">
            <div class="section-title">
                <h2>Why Healthcare Providers Choose CareSuite EMR</h2>
                <p>Transform your practice with our intelligent electronic medical records system</p>
            </div>

            <div class="benefits-grid">
                <div class="benefit-item">
                    <div class="benefit-icon">
                        <i class="fas fa-clock"></i>
                    </div>
                    <div class="benefit-content">
                        <h4>Save 2+ Hours Daily</h4>
                        <p>Streamlined workflows and intelligent automation reduce documentation time by up to 40%.</p>
                    </div>
                </div>

                <div class="benefit-item">
                    <div class="benefit-icon">
                        <i class="fas fa-shield-alt"></i>
                    </div>
                    <div class="benefit-content">
                        <h4>HIPAA Compliant</h4>
                        <p>Enterprise-grade security with end-to-end encryption, audit trails, and access controls.</p>
                    </div>
                </div>

                <div class="benefit-item">
                    <div class="benefit-icon">
                        <i class="fas fa-sync-alt"></i>
                    </div>
                    <div class="benefit-content">
                        <h4>Real-Time Updates</h4>
                        <p>Instant synchronization across all devices ensures you always have the latest patient data.</p>
                    </div>
                </div>

                <div class="benefit-item">
                    <div class="benefit-icon">
                        <i class="fas fa-chart-pie"></i>
                    </div>
                    <div class="benefit-content">
                        <h4>Advanced Analytics</h4>
                        <p>Track outcomes, identify trends, and make data-driven decisions with powerful analytics.</p>
                    </div>
                </div>

                <div class="benefit-item">
                    <div class="benefit-icon">
                        <i class="fas fa-hand-holding-usd"></i>
                    </div>
                    <div class="benefit-content">
                        <h4>Increase Revenue</h4>
                        <p>Optimize billing, reduce claim denials, and improve coding accuracy for maximum reimbursement.</p>
                    </div>
                </div>

                <div class="benefit-item">
                    <div class="benefit-icon">
                        <i class="fas fa-heart"></i>
                    </div>
                    <div class="benefit-content">
                        <h4>Better Patient Care</h4>
                        <p>Spend less time on paperwork and more time with patients, improving outcomes and satisfaction.</p>
                    </div>
                </div>
            </div>
        </div>
    </section>

    <!-- Integration Section -->
    <section class="emr-integration-section">
        <div class="container">
            <div class="section-title">
                <h2>Seamlessly Integrates With Your Ecosystem</h2>
                <p>Connect with the tools you already use and love</p>
            </div>

            <div class="integration-logos">
                <i class="fas fa-flask integration-logo" title="Lab Systems"></i>
                <i class="fas fa-pills integration-logo" title="Pharmacy"></i>
                <i class="fas fa-credit-card integration-logo" title="Billing"></i>
                <i class="fas fa-microscope integration-logo" title="Imaging"></i>
                <i class="fas fa-file-invoice integration-logo" title="Insurance"></i>
                <i class="fas fa-chart-bar integration-logo" title="Analytics"></i>
            </div>

            <div style="text-align: center; margin-top: 40px;">
                <p class="text-muted">Compatible with leading HL7, FHIR, and API standards</p>
            </div>
        </div>
    </section>

    <!-- CTA Section -->
    <section class="emr-cta-section">
        <div class="container">
            <div class="emr-cta-content">
                <h2>Ready to Transform Your Practice?</h2>
                <p>Join thousands of healthcare providers who trust CareSuite for their EMR needs</p>
                <div class="emr-cta-buttons">
                    <a href="signup.jsp" class="emr-cta-btn emr-cta-btn-primary">Start Free Trial</a>
                    <a href="contact.jsp" class="emr-cta-btn emr-cta-btn-secondary">Contact Sales</a>
                </div>
                <p style="margin-top: 20px; font-size: 0.9rem; opacity: 0.8;">No credit card required • Free 30-day trial • Cancel anytime</p>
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

            const toggle = () => {
                if (body.classList.contains('light-mode')) {
                    body.classList.replace('light-mode', 'dark-mode');
                    darkModeIcon.textContent = 'light_mode';
                    localStorage.setItem('theme', 'dark');
                } else {
                    body.classList.replace('dark-mode', 'light-mode');
                    darkModeIcon.textContent = 'dark_mode';
                    localStorage.setItem('theme', 'light');
                }
            };

            darkModeToggle.addEventListener('click', toggle);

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

            if (mobileMenuBtn) {
                mobileMenuBtn.addEventListener('click', () => {
                    mobileMenuOverlay.classList.add('active');
                    document.body.style.overflow = 'hidden';
                });
            }

            if (mobileMenuClose) {
                mobileMenuClose.addEventListener('click', () => {
                    mobileMenuOverlay.classList.remove('active');
                    document.body.style.overflow = '';
                });
            }
        }

        // Show Demo Modal
        function showDemoModal() {
            alert('Demo scheduling form would open here. Please contact sales@caresuite.com for a personalized demo.');
        }

        // Scroll Progress
        function initScrollProgress() {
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

        // Tab functionality
        function initTabs() {
            const tabs = document.querySelectorAll('.emr-tab');
            tabs.forEach(tab => {
                tab.addEventListener('click', function() {
                    tabs.forEach(t => t.classList.remove('active'));
                    this.classList.add('active');
                    showNotification(`Switched to \${this.textContent} view`);
                });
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

        // Animate stats on scroll
        function animateStats() {
            const stats = document.querySelectorAll('.emr-stat-number');
            stats.forEach(stat => {
                const value = stat.textContent;
                const numValue = parseInt(value.replace(/[^0-9]/g, ''));
                
                if (!isNaN(numValue)) {
                    let current = 0;
                    const increment = numValue / 50;
                    const timer = setInterval(() => {
                        current += increment;
                        if (current >= numValue) {
                            stat.textContent = value;
                            clearInterval(timer);
                        } else {
                            if (value.includes('M')) {
                                stat.textContent = Math.floor(current) + 'M+';
                            } else {
                                stat.textContent = Math.floor(current) + '%';
                            }
                        }
                    }, 30);
                }
            });
        }

        // Initialize everything
        document.addEventListener('DOMContentLoaded', function() {
            initTheme();
            initHeader();
            initScrollProgress();
            initTabs();
            
            // Animate stats when they come into view
            const observer = new IntersectionObserver((entries) => {
                entries.forEach(entry => {
                    if (entry.isIntersecting) {
                        animateStats();
                        observer.unobserve(entry.target);
                    }
                });
            }, { threshold: 0.5 });

            document.querySelector('.emr-stats-grid').forEach(grid => {
                observer.observe(grid);
            });

            // Welcome message
            setTimeout(() => {
                showNotification('Welcome to CareSuite EMR. Explore the future of medical records!');
            }, 1000);
        });
    </script>
</body>
</html>