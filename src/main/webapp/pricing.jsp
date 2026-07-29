<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>CareSuite - Pricing Plans</title>

    <!-- Bootstrap + Fonts + Icons -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800&family=Poppins:wght@400;500;600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/icon?family=Material+Icons+Outlined" rel="stylesheet">
    <link rel="icon" href="uploads/Caresuite-icon.png" type="image/x-icon">

    <style>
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

        * { 
            font-family: 'Inter', sans-serif; 
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        body {
            background-color: var(--background-color);
            color: var(--text-color);
            transition: background-color 0.5s ease, color 0.5s ease;
            min-height: 100vh;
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

        .logo {
            display: flex;
            align-items: center;
            text-decoration: none;
            transition: transform 0.3s ease;
        }

        .logo:hover {
            transform: translateY(-1px);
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
            color: var(--primary);
            margin-left: 2px;
        }

        .tagline {
            font-size: 0.75rem;
            color: var(--text-gray-color);
            font-weight: 500;
            padding-left: 12px;
            border-left: 1px solid var(--border-color);
            display: none;
        }

        @media (min-width: 768px) {
            .tagline {
                display: block;
            }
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

        .nav-link .material-icons-outlined {
            font-size: 1.25rem;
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

        .btn-login .material-icons-outlined {
            font-size: 1.125rem;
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

        .mobile-menu-btn:hover {
            background: var(--border-color);
        }

        @media (min-width: 1024px) {
            .mobile-menu-btn {
                display: none;
            }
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

        .mobile-menu-header {
            display: flex;
            align-items: center;
            justify-content: space-between;
            padding: 1rem;
            border-bottom: 1px solid var(--border-color);
        }

        .mobile-menu-close {
            display: flex;
            align-items: center;
            justify-content: center;
            width: 36px;
            height: 36px;
            background: var(--surface-color);
            border: 1px solid var(--border-color);
            border-radius: 8px;
            color: var(--text-color);
            cursor: pointer;
            transition: all 0.2s ease;
        }

        .mobile-menu-close:hover {
            background: var(--border-color);
        }

        .mobile-nav-links {
            padding: 1rem;
            display: flex;
            flex-direction: column;
            gap: 4px;
        }

        .mobile-nav-link {
            display: flex;
            align-items: center;
            gap: 12px;
            padding: 12px 16px;
            font-size: 0.875rem;
            font-weight: 500;
            color: var(--text-color);
            text-decoration: none;
            border-radius: 8px;
            transition: all 0.2s ease;
        }

        .mobile-nav-link:hover {
            background: var(--surface-color);
        }

        .mobile-nav-link.active {
            color: var(--primary);
            background: rgba(140, 179, 105, 0.1);
        }

        .mobile-nav-link .material-icons-outlined {
            font-size: 1.25rem;
            width: 24px;
        }

        .mobile-menu-divider {
            height: 1px;
            background: var(--border-color);
            margin: 1rem 0;
        }

        .btn-signup-mobile {
            background: var(--primary);
            color: white;
            padding: 12px 16px;
            border-radius: 8px;
            font-size: 0.875rem;
            font-weight: 600;
            text-decoration: none;
            text-align: center;
            margin-top: 8px;
            transition: all 0.3s ease;
        }

        .btn-signup-mobile:hover {
            background: var(--primary-hover);
        }

        .compact-nav.scrolled {
            padding: 8px 0;
            box-shadow: 0 4px 20px rgba(0, 0, 0, 0.1);
        }

        .dark-mode .compact-nav.scrolled {
            background: rgba(17, 24, 39, 0.98);
            backdrop-filter: blur(10px);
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
            max-width: 1280px;
            margin: 0 auto;
            padding: 0 1rem;
        }

        .footer-bottom-elite {
            max-width: 1280px;
            margin: 40px auto 0;
            padding: 30px 1rem 0;
            border-top: 1px solid rgba(255, 255, 255, 0.05);
            display: flex;
            justify-content: space-between;
            align-items: center;
            flex-wrap: wrap;
            gap: 20px;
        }

        .footer-links {
            list-style: none;
            padding: 0;
            margin: 0;
        }

        .footer-links li {
            margin-bottom: 10px;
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

        .footer-links li a i {
            color: var(--primary);
            font-size: 0.7rem;
            margin-right: 8px;
        }

        .social-icon {
            display: flex;
            align-items: center;
            justify-content: center;
            width: 40px;
            height: 40px;
            background: rgba(255, 255, 255, 0.05);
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

        @media (max-width: 768px) {
            .footer-grid-elite {
                grid-template-columns: 1fr;
                gap: 40px;
            }
            
            .footer-bottom-elite {
                flex-direction: column;
                text-align: center;
            }
        }

        /* Pricing Page Specific Styles */
        .main-container {
            max-width: 1300px;
            margin: 2.5rem auto;
            padding: 20px 25px;
        }

        h1 {
            text-align: center;
            font-weight: 800;
            font-size: 2.8rem;
            color: var(--text-color);
            margin-bottom: 0.2rem;
        }
        h1 span { color: var(--primary); }

        .subtitle {
            text-align: center;
            color: var(--text-gray-color);
            font-size: 1.2rem;
            max-width: 800px;
            margin: 0 auto 2.8rem auto;
            border-bottom: 2px dashed var(--border-color);
            padding-bottom: 1.3rem;
        }
        .subtitle strong {
            background: #e8f3e0;
            color: var(--primary-hover);
            padding: 0.2rem 1rem;
            border-radius: 30px;
            font-weight: 700;
        }

        .plans-grid {
            display: flex;
            flex-wrap: wrap;
            justify-content: center;
            gap: 30px;
            margin-bottom: 45px;
        }

        .plan-card {
            background: var(--background-color);
            border-radius: 28px;
            width: 340px;
            box-shadow: 0 20px 35px -8px var(--shadow-color);
            transition: all var(--transition-speed) var(--transition-bounce);
            display: flex;
            flex-direction: column;
            border: 1px solid var(--border-color);
            position: relative;
            overflow: hidden;
        }
        .plan-card:hover {
            transform: translateY(-8px);
            box-shadow: 0 28px 45px -8px var(--primary);
            border-color: var(--primary);
        }

        .card-badge {
            position: absolute;
            top: 20px;
            right: -38px;
            background: var(--primary);
            color: white;
            font-weight: 600;
            font-size: 0.85rem;
            padding: 8px 40px;
            transform: rotate(45deg);
            box-shadow: 0 5px 15px var(--primary);
            z-index: 10;
        }

        .plan-header {
            padding: 28px 20px 15px 20px;
            text-align: center;
            background: var(--surface-color);
            border-bottom: 1px solid var(--border-color);
        }
        .plan-header h2 {
            font-size: 2rem;
            font-weight: 700;
            color: var(--text-color);
        }
        .price {
            font-size: 2.8rem;
            font-weight: 800;
            color: var(--primary);
            line-height: 1.2;
        }
        .price small {
            font-size: 1rem;
            font-weight: 500;
            color: var(--text-gray-color);
        }
        .duration-pill {
            background: var(--surface-color);
            border: 1px solid var(--border-color);
            color: var(--primary-hover);
            padding: 5px 16px;
            border-radius: 40px;
            font-weight: 600;
            font-size: 0.95rem;
            display: inline-block;
            margin: 8px 0 5px;
        }

        .feature-section {
            padding: 25px 25px 15px 25px;
            flex-grow: 1;
        }
        .feature-section h3 {
            font-size: 1.1rem;
            text-transform: uppercase;
            letter-spacing: 1px;
            color: var(--primary);
            margin-bottom: 20px;
            border-left: 4px solid var(--primary);
            padding-left: 15px;
        }
        .feature-list {
            list-style: none;
            padding: 0;
            margin: 0;
        }
        .feature-list li {
            padding: 10px 0;
            border-bottom: 1px dashed var(--border-color);
            display: flex;
            align-items: center;
            gap: 12px;
            font-weight: 500;
            color: var(--text-color);
        }
        .feature-list li:last-child { border-bottom: none; }
        .feature-icon {
            width: 24px;
            color: var(--primary);
            font-size: 1.2rem;
        }

        .card-footer-btn {
            padding: 0 25px 25px 25px;
            text-align: center;
        }
        
        .paypal-button-container {
            margin: 10px 0;
            min-height: 45px;
        }

        .time-note {
            margin-top: 12px;
            color: var(--text-gray-color);
            font-size: 0.95rem;
            background: var(--surface-color);
            padding: 6px 12px;
            border-radius: 30px;
        }
        
        .guarantee-badge {
            display: inline-flex;
            align-items: center;
            gap: 5px;
            background: var(--surface-color);
            padding: 5px 10px;
            border-radius: 20px;
            font-size: 0.8rem;
            margin-top: 10px;
            color: var(--text-gray-color);
        }
        .guarantee-icon {
            color: var(--primary);
        }

        .trust-strip {
            background: var(--background-color);
            border-radius: 60px;
            padding: 0.8rem 2rem;
            display: flex;
            flex-wrap: wrap;
            align-items: center;
            justify-content: center;
            gap: 35px;
            margin: 30px 0 20px;
            border: 1px solid var(--border-color);
            box-shadow: 0 5px 15px var(--shadow-color);
            color: var(--text-gray-color);
            font-weight: 500;
        }

        .comparison-panel {
            background: var(--background-color);
            border-radius: 32px;
            padding: 30px;
            box-shadow: 0 20px 40px var(--shadow-color);
            margin-top: 45px;
            border: 1px solid var(--border-color);
        }
        .comparison-panel h3 {
            font-weight: 700;
            color: var(--text-color);
            margin-bottom: 25px;
            font-size: 2rem;
        }
        table {
            width: 100%;
            border-collapse: collapse;
            text-align: center;
        }
        th {
            background: var(--surface-color);
            padding: 16px 12px;
            font-size: 1.1rem;
            color: var(--text-color);
            border-bottom: 2px solid var(--border-color);
        }
        td {
            padding: 14px 8px;
            border-bottom: 1px solid var(--border-color);
        }
        .feature-row {
            text-align: left;
            font-weight: 600;
            color: var(--text-color);
        }
        .check {
            color: var(--primary);
            font-size: 1.5rem;
        }
        .duration-chip {
            background: var(--surface-color);
            font-weight: 600;
            padding: 5px 18px;
            border-radius: 40px;
            color: var(--primary-hover);
            border: 1px solid var(--border-color);
            font-size: 0.9rem;
        }

        .testimonials {
            margin-top: 50px;
            display: flex;
            gap: 20px;
            flex-wrap: wrap;
            justify-content: center;
        }
        .testi-card {
            background: var(--background-color);
            border-radius: 20px;
            padding: 20px 25px;
            max-width: 280px;
            border-left: 5px solid var(--primary);
            box-shadow: 0 5px 15px var(--shadow-color);
        }
        
        .security-note {
            text-align: center;
            margin-top: 30px;
            color: var(--text-gray-color);
            font-size: 0.9rem;
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 10px;
        }
        .security-icon {
            color: var(--primary);
            font-size: 1.2rem;
        }
        
        .payment-methods {
            display: flex;
            justify-content: center;
            gap: 15px;
            margin-top: 15px;
        }
        .payment-method {
            width: 50px;
            height: 30px;
            background: var(--surface-color);
            border-radius: 4px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-weight: bold;
            color: var(--text-gray-color);
            border: 1px solid var(--border-color);
        }

        /* Success Screen Styles */
        .success-overlay {
            position: fixed;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            background: rgba(0, 0, 0, 0.5);
            display: none;
            justify-content: center;
            align-items: center;
            z-index: 9999;
            backdrop-filter: blur(5px);
        }
        
        .success-modal {
            background: var(--background-color);
            border-radius: 32px;
            padding: 40px;
            max-width: 450px;
            text-align: center;
            box-shadow: 0 30px 60px rgba(0, 0, 0, 0.3);
            animation: slideIn 0.5s var(--transition-bounce);
        }
        
        @keyframes slideIn {
            from {
                transform: translateY(-50px);
                opacity: 0;
            }
            to {
                transform: translateY(0);
                opacity: 1;
            }
        }
        
        .success-icon {
            width: 100px;
            height: 100px;
            background: #4BB543;
            color: white;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 3rem;
            margin: 0 auto 25px;
            box-shadow: 0 10px 30px rgba(75, 181, 67, 0.3);
        }
        
        .success-modal h2 {
            font-size: 2rem;
            font-weight: 800;
            color: var(--text-color);
            margin-bottom: 15px;
        }
        
        .success-modal p {
            color: var(--text-gray-color);
            font-size: 1.1rem;
            margin-bottom: 25px;
        }
        
        .subscription-details {
            background: var(--surface-color);
            border-radius: 20px;
            padding: 20px;
            margin: 20px 0;
            border: 1px solid var(--border-color);
        }
        
        .detail-row {
            display: flex;
            justify-content: space-between;
            padding: 10px 0;
            border-bottom: 1px dashed var(--border-color);
        }
        
        .detail-row:last-child {
            border-bottom: none;
        }
        
        .detail-label {
            font-weight: 600;
            color: var(--text-gray-color);
        }
        
        .detail-value {
            font-weight: 700;
            color: var(--primary);
        }
        
        .btn-success {
            background: var(--primary);
            border: none;
            color: white;
            font-weight: 700;
            padding: 15px 30px;
            border-radius: 60px;
            font-size: 1.2rem;
            box-shadow: 0 10px 15px -5px var(--primary);
            transition: var(--transition-speed);
            display: inline-flex;
            align-items: center;
            gap: 10px;
            cursor: pointer;
            border: none;
            margin-top: 10px;
        }
        
        .btn-success:hover {
            background: var(--primary-hover);
            transform: scale(1.02);
        }

        /* Scroll Progress */
        .scroll-progress {
            position: fixed;
            top: 0;
            left: 0;
            width: 0%;
            height: 3px;
            background: var(--primary);
            z-index: 1000;
            transition: width 0.1s ease;
        }

        /* Back to Top Button */
        .back-to-top {
            position: fixed;
            bottom: 90px;
            right: 30px;
            width: 50px;
            height: 50px;
            background: var(--primary);
            color: white;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            cursor: pointer;
            opacity: 0;
            transform: translateY(20px);
            transition: all 0.3s ease;
            z-index: 99;
            box-shadow: 0 4px 15px rgba(140, 179, 105, 0.3);
        }

        .back-to-top.show {
            opacity: 1;
            transform: translateY(0);
        }

        .back-to-top:hover {
            background: var(--primary-hover);
            transform: translateY(-5px);
        }

        @media (max-width: 700px) {
            .plans-grid { flex-direction: column; align-items: center; }
        }
    </style>
</head>
<body class="light-mode">
    <!-- Dark Mode Toggle -->
    <div class="dark-mode-toggle" id="darkModeToggle">
        <span class="material-icons-outlined" id="darkModeIcon">dark_mode</span>
    </div>

    <!-- Scroll Progress Bar -->
    <div class="scroll-progress"></div>

    <!-- Back to Top Button -->
    <div class="back-to-top" id="backToTop">
        <i class="fas fa-chevron-up"></i>
    </div>

    <!-- Modern Header -->
    <header class="modern-header">
        <nav class="compact-nav">
            <div class="container">
                <div class="logo d-flex align-items-center">
                    <img src="<%= request.getContextPath() %>/uploads/caresuite_logo.png" alt="CareSuite Logo" class="logo-img">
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
                        <a href="pricing.jsp" class="nav-link active">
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
                        <img src="<%= request.getContextPath() %>/uploads/caresuite_logo.png" alt="CareSuite Logo" class="logo-img">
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
                    <a href="pricing.jsp" class="mobile-nav-link active">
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

    <!-- Pricing Content -->
    <div class="main-container">
        <h1><span>one</span> feature set · <span>three</span> time frames</h1>
        <div class="subtitle">
            <i class="fas fa-check-circle" style="color: var(--primary);"></i> 
            <strong>every Caresuite plan includes ALL professional tools</strong> — no limitations except duration.
            <i class="fas fa-hourglass-half" style="color: var(--primary-hover);"></i>
        </div>

        <!-- 3 CARDS -->
        <div class="plans-grid">
            <!-- FLEX PLAN (Monthly) -->
            <div class="plan-card">
                <div class="plan-header">
                    <h2>CareSuite Flex</h2>
                    <div class="price">£9.99 <small>/month</small></div>
                    <span class="duration-pill"><i class="far fa-calendar-alt"></i> 30 days access</span>
                </div>
                <div class="feature-section">
                    <h3><i class="fas fa-stethoscope"></i> complete suite</h3>
                    <ul class="feature-list">
                        <li><span class="feature-icon"><i class="fas fa-check-circle"></i></span> Patient records (unlimited)</li>
                        <li><span class="feature-icon"><i class="fas fa-check-circle"></i></span> e-Prescribing + pharmacy</li>
                        <li><span class="feature-icon"><i class="fas fa-check-circle"></i></span> AI symptom checker</li>
                        <li><span class="feature-icon"><i class="fas fa-check-circle"></i></span> Secure clinical chat</li>
                        <li><span class="feature-icon"><i class="fas fa-check-circle"></i></span> Video consultation (HD)</li>
                        <li><span class="feature-icon"><i class="fas fa-check-circle"></i></span> Multi‑provider access</li>
                        <li><span class="feature-icon"><i class="fas fa-check-circle"></i></span> FHIR / HL7 integration</li>
                    </ul>
                </div>
                <div class="card-footer-btn">
                    <div id="paypal-button-flex" class="paypal-button-container"></div>
                    <div class="time-note"><i class="far fa-clock"></i> active for 30 days</div>
                    <div class="guarantee-badge">
                        <span class="guarantee-icon"><i class="fas fa-shield-alt"></i></span> Secure PayPal payment
                    </div>
                </div>
            </div>

            <!-- CLINICAL PLAN (Quarterly) -->
            <div class="plan-card" style="border: 2px solid var(--primary);">
                <div class="card-badge"><i class="fas fa-leaf"></i> popular</div>
                <div class="plan-header">
                    <h2>CareSuite Clinical</h2>
                    <div class="price">£24.99 <small>/3 mo</small></div>
                    <span class="duration-pill"><i class="far fa-calendar-alt"></i> 90 days · save 15%</span>
                </div>
                <div class="feature-section">
                    <h3><i class="fas fa-stethoscope"></i> complete suite</h3>
                    <ul class="feature-list">
                        <li><span class="feature-icon"><i class="fas fa-check-circle"></i></span> Patient records (unlimited)</li>
                        <li><span class="feature-icon"><i class="fas fa-check-circle"></i></span> e-Prescribing + pharmacy</li>
                        <li><span class="feature-icon"><i class="fas fa-check-circle"></i></span> AI symptom checker</li>
                        <li><span class="feature-icon"><i class="fas fa-check-circle"></i></span> Secure clinical chat</li>
                        <li><span class="feature-icon"><i class="fas fa-check-circle"></i></span> Video consultation (HD)</li>
                        <li><span class="feature-icon"><i class="fas fa-check-circle"></i></span> Multi‑provider access</li>
                        <li><span class="feature-icon"><i class="fas fa-check-circle"></i></span> FHIR / HL7 integration</li>
                    </ul>
                </div>
                <div class="card-footer-btn">
                    <div id="paypal-button-clinical" class="paypal-button-container"></div>
                    <div class="time-note"><i class="far fa-clock"></i> valid 90 days</div>
                    <div class="guarantee-badge">
                        <span class="guarantee-icon"><i class="fas fa-shield-alt"></i></span> Secure PayPal payment
                    </div>
                </div>
            </div>

            <!-- INFINITE PLAN (Yearly) -->
            <div class="plan-card">
                <div class="plan-header">
                    <h2>CareSuite Infinite</h2>
                    <div class="price">£79.99 <small>/year</small></div>
                    <span class="duration-pill"><i class="far fa-calendar-alt"></i> 365 days · best value</span>
                </div>
                <div class="feature-section">
                    <h3><i class="fas fa-stethoscope"></i> complete suite</h3>
                    <ul class="feature-list">
                        <li><span class="feature-icon"><i class="fas fa-check-circle"></i></span> Patient records (unlimited)</li>
                        <li><span class="feature-icon"><i class="fas fa-check-circle"></i></span> e-Prescribing + pharmacy</li>
                        <li><span class="feature-icon"><i class="fas fa-check-circle"></i></span> AI symptom checker</li>
                        <li><span class="feature-icon"><i class="fas fa-check-circle"></i></span> Secure clinical chat</li>
                        <li><span class="feature-icon"><i class="fas fa-check-circle"></i></span> Video consultation (HD)</li>
                        <li><span class="feature-icon"><i class="fas fa-check-circle"></i></span> Multi‑provider access</li>
                        <li><span class="feature-icon"><i class="fas fa-check-circle"></i></span> FHIR / HL7 integration</li>
                    </ul>
                </div>
                <div class="card-footer-btn">
                    <div id="paypal-button-infinite" class="paypal-button-container"></div>
                    <div class="time-note"><i class="far fa-clock"></i> full year access</div>
                    <div class="guarantee-badge">
                        <span class="guarantee-icon"><i class="fas fa-shield-alt"></i></span> Secure PayPal payment
                    </div>
                </div>
            </div>
        </div>

        <div class="trust-strip">
            <span><i class="fas fa-shield-alt" style="color: var(--primary);"></i> NHS / HIPAA ready</span>
            <span><i class="fas fa-lock" style="color: var(--primary);"></i> encrypted payments</span>
            <span><i class="fas fa-undo-alt" style="color: var(--primary);"></i> 30‑day guarantee</span>
        </div>

        <div class="comparison-panel">
            <h3><i class="fas fa-table"></i> plan comparison</h3>
            <table>
                <thead>
                    <tr><th style="text-align:left;">feature</th><th>flex (month)</th><th>clinical (3mo)</th><th>infinite (year)</th></tr>
                </thead>
                <tbody>
                    <tr><td class="feature-row">unlimited patient records</td><td class="check">✓</td><td class="check">✓</td><td class="check">✓</td></tr>
                    <tr><td class="feature-row">e‑prescribing + pharmacy</td><td class="check">✓</td><td class="check">✓</td><td class="check">✓</td></tr>
                    <tr><td class="feature-row">AI symptom checker</td><td class="check">✓</td><td class="check">✓</td><td class="check">✓</td></tr>
                    <tr><td class="feature-row">secure clinical chat</td><td class="check">✓</td><td class="check">✓</td><td class="check">✓</td></tr>
                    <tr><td class="feature-row">HD video consultation</td><td class="check">✓</td><td class="check">✓</td><td class="check">✓</td></tr>
                    <tr><td class="feature-row">multi‑provider access</td><td class="check">✓</td><td class="check">✓</td><td class="check">✓</td></tr>
                    <tr><td class="feature-row">FHIR / HL7 integration</td><td class="check">✓</td><td class="check">✓</td><td class="check">✓</td></tr>
                    <tr><td class="feature-row"><strong>⏱️ subscription length</strong></td>
                        <td><span class="duration-chip">30 days</span></td>
                        <td><span class="duration-chip">90 days</span></td>
                        <td><span class="duration-chip">365 days</span></td>
                    </tr>
                </tbody>
            </table>
            <div class="mt-4 text-center" style="color: var(--text-gray-color);">
                <i class="fas fa-info-circle" style="color: var(--primary);"></i> All plans include exactly the same features. Choose your preferred duration.
            </div>
        </div>

        <div class="testimonials">
            <div class="testi-card">
                <i class="fas fa-quote-left" style="color: var(--primary);"></i>
                <p class="mt-2">"I needed a short subscription for a temporary clinic. The monthly plan gave me everything, no restrictions."</p>
                <p class="fw-bold mb-0">— Dr. Sarah Chen</p>
            </div>
            <div class="testi-card">
                <i class="fas fa-quote-left" style="color: var(--primary);"></i>
                <p>"Three months covered our pilot perfectly. Same tools as the yearly plan, just a shorter commit."</p>
                <p class="fw-bold mb-0">— James Okonkwo, practice mgr</p>
            </div>
            <div class="testi-card">
                <i class="fas fa-quote-left" style="color: var(--primary);"></i>
                <p>"Yearly is unbeatable value. All features unlocked, FHIR integration, video — everything."</p>
                <p class="fw-bold mb-0">— St. Luke's Medical</p>
            </div>
        </div>
        
        <div class="security-note">
            <span class="security-icon"><i class="fas fa-lock"></i></span>
            All payments are securely processed through PayPal. Your financial information is protected with industry-standard encryption.
        </div>
        
        <div class="payment-methods">
            <div class="payment-method">Visa</div>
            <div class="payment-method">MC</div>
            <div class="payment-method">AmEx</div>
            <div class="payment-method">PayPal</div>
        </div>

        <div class="text-center mt-4 pb-3" style="color: var(--text-gray-color);">
            <i class="fas fa-shield-heart" style="color: var(--primary);"></i> All subscriptions include 24/7 support, automatic updates, and full GDPR / HIPAA compliance.
        </div>
    </div>

    <!-- Success Screen Modal -->
    <div id="successScreen" class="success-overlay">
        <div class="success-modal">
            <div class="success-icon">
                <i class="fas fa-check"></i>
            </div>
            <h2>Payment Successful!</h2>
            <p>Your subscription has been activated successfully.</p>
            
            <div class="subscription-details" id="subscriptionDetails">
                <!-- Will be filled by JavaScript -->
            </div>
            
            <button class="btn-success" onclick="goToDashboard()">
                <i class="fas fa-arrow-right"></i> Go to Dashboard
            </button>
        </div>
    </div>

    <!-- Elite Footer -->
    <footer class="elite-footer">
        <div class="container">
            <div class="footer-grid-elite">
                <!-- Brand Section -->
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

                <!-- Quick Links -->
                <div>
                    <h4 class="text-white font-bold mb-6">Quick Links</h4>
                    <ul class="footer-links">
                        <li class="mb-3"><a href="index.jsp"><i class="fas fa-chevron-right"></i>Home</a></li>
                        <li class="mb-3"><a href="features.jsp"><i class="fas fa-chevron-right"></i>Features</a></li>
                        <li class="mb-3"><a href="pricing.jsp"><i class="fas fa-chevron-right"></i>Pricing</a></li>
                        <li class="mb-3"><a href="About_us.jsp"><i class="fas fa-chevron-right"></i>About Us</a></li>
                        <li class="mb-3"><a href="Contact_us.jsp"><i class="fas fa-chevron-right"></i>Contact</a></li>
                    </ul>
                </div>

                <!-- Platform -->
                <div>
                    <h4 class="text-white font-bold mb-6">Platform</h4>
                    <ul class="footer-links">
                        <li class="mb-3"><a href="EMR.jsp"><i class="fas fa-chevron-right"></i>EMR Engine</a></li>
                        <li class="mb-3"><a href="Lab.jsp"><i class="fas fa-chevron-right"></i>Lab Connect</a></li>
                        <li class="mb-3"><a href="Pharmacy.jsp"><i class="fas fa-chevron-right"></i>Pharmacy Management</a></li>
                        <li class="mb-3"><a href="Analytics.jsp"><i class="fas fa-chevron-right"></i>Analytics & Reports</a></li>
                    </ul>
                </div>

                <!-- Legal & Policies -->
                <div>
                    <h4 class="text-white font-bold mb-6">Legal & Policies</h4>
                    <ul class="footer-links">
                        <li class="mb-3"><a href="privacy-policy.jsp"><i class="fas fa-shield-alt"></i>Privacy Policy</a></li>
                        <li class="mb-3"><a href="terms-of-use.jsp"><i class="fas fa-file-contract"></i>Terms of Use</a></li>
                        <li class="mb-3"><a href="disclaimer.jsp"><i class="fas fa-exclamation-triangle"></i>Disclaimer</a></li>
                        <li class="mb-3"><a href="cookie-policy.jsp"><i class="fas fa-cookie-bite"></i>Cookie Policy</a></li>
                        <li class="mb-3"><a href="hipaa-compliance.jsp"><i class="fas fa-lock"></i>HIPAA Compliance</a></li>
                    </ul>
                </div>
            </div>

            <!-- Footer Bottom -->
            <div class="footer-bottom-elite">
                <div class="copyright-info">
                    <span class="text-muted">© 2023-2024 CareSuite Inc. All rights reserved.</span>
                    <span class="text-muted mx-3">|</span>
                    <span class="text-muted">HIPAA Compliant & HITRUST Certified</span>
                </div>
            </div>
        </div>
    </footer>

    <!-- Bootstrap JS -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>

    <script>
        // Modern Header JavaScript
        document.addEventListener('DOMContentLoaded', function() {
            // Mobile Menu Toggle
            const mobileMenuBtn = document.getElementById('mobileMenuBtn');
            const mobileMenuOverlay = document.getElementById('mobileMenuOverlay');
            const mobileMenuClose = document.getElementById('mobileMenuClose');
            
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
            
            // Close mobile menu when clicking outside
            mobileMenuOverlay.addEventListener('click', (e) => {
                if (e.target === mobileMenuOverlay) {
                    mobileMenuOverlay.classList.remove('active');
                    document.body.style.overflow = '';
                }
            });
            
            // Header scroll effect
            const compactNav = document.querySelector('.compact-nav');
            
            window.addEventListener('scroll', () => {
                if (window.scrollY > 20) {
                    compactNav.classList.add('scrolled');
                } else {
                    compactNav.classList.remove('scrolled');
                }
            });
            
            // Active link highlighting based on current page
            const currentPage = window.location.pathname.split('/').pop();
            const navLinks = document.querySelectorAll('.nav-link, .mobile-nav-link');
            
            navLinks.forEach(link => {
                // Remove active class from all links
                link.classList.remove('active');
                
                // Set active based on href
                if (link.getAttribute('href') === currentPage || 
                    (currentPage === '' && link.getAttribute('href') === 'index.jsp')) {
                    link.classList.add('active');
                }
            });
            
            // Add hover effects to desktop nav items
            const desktopNavLinks = document.querySelectorAll('.nav-link');
            
            desktopNavLinks.forEach(link => {
                link.addEventListener('mouseenter', () => {
                    link.style.transform = 'translateY(-1px)';
                });
                
                link.addEventListener('mouseleave', () => {
                    link.style.transform = 'translateY(0)';
                });
            });
        });

        // Dark Mode Toggle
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

        initTheme();

        // Scroll progress indicator
        window.addEventListener('scroll', () => {
            const winScroll = document.body.scrollTop || document.documentElement.scrollTop;
            const height = document.documentElement.scrollHeight - document.documentElement.clientHeight;
            const scrolled = (winScroll / height) * 100;
            document.querySelector('.scroll-progress').style.width = scrolled + '%';
            
            // Back to top button
            const backToTop = document.getElementById('backToTop');
            if (window.pageYOffset > 300) {
                backToTop.classList.add('show');
            } else {
                backToTop.classList.remove('show');
            }
        });

        // Back to top functionality
        document.getElementById('backToTop').addEventListener('click', () => {
            window.scrollTo({
                top: 0,
                behavior: 'smooth'
            });
        });

        // PayPal Button Integration (commented out until you add the SDK)
        /*
        // Load PayPal SDK
        const script = document.createElement('script');
        script.src = 'https://www.paypal.com/sdk/js?client-id=YOUR_CLIENT_ID&currency=GBP';
        script.onload = () => {
            // Render PayPal buttons for each plan
            paypal.Buttons({
                createOrder: function(data, actions) {
                    return actions.order.create({
                        purchase_units: [{
                            amount: {
                                value: '9.99'
                            },
                            description: 'CareSuite Flex - Monthly Subscription'
                        }]
                    });
                },
                onApprove: function(data, actions) {
                    return actions.order.capture().then(function(details) {
                        showSuccessScreen('Flex (Monthly)', '£9.99');
                    });
                }
            }).render('#paypal-button-flex');
            
            // Similar for clinical and infinite...
        };
        document.head.appendChild(script);
        */

        // Success Screen Functions
        function showSuccessScreen(plan, amount) {
            document.getElementById('subscriptionDetails').innerHTML = `
                <div class="detail-row">
                    <span class="detail-label">Plan:</span>
                    <span class="detail-value">CareSuite ${plan}</span>
                </div>
                <div class="detail-row">
                    <span class="detail-label">Amount:</span>
                    <span class="detail-value">${amount}</span>
                </div>
                <div class="detail-row">
                    <span class="detail-label">Status:</span>
                    <span class="detail-value" style="color: #4BB543;">Active</span>
                </div>
                <div class="detail-row">
                    <span class="detail-label">Valid Until:</span>
                    
                </div>
            `;
            document.getElementById('successScreen').style.display = 'flex';
        }

        function goToDashboard() {
            window.location.href = 'dashboard.jsp';
        }

        // Close success screen when clicking outside
        document.getElementById('successScreen').addEventListener('click', function(e) {
            if (e.target === this) {
                this.style.display = 'none';
            }
        });
    </script>
</body>
</html>