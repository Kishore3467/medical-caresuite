<%@ page language="java" contentType="text/html; charset=UTF-8" %>
<!DOCTYPE html>
<html lang="en">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>CareSuite - Terms of Use</title>
    <!-- Google Fonts -->
    <link
        href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800&amp;family=Poppins:wght@400;500;600;700&amp;display=swap"
        rel="stylesheet">
    <link href="https://fonts.googleapis.com/icon?family=Material+Icons+Outlined" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">

    <style>
        /* CSS Variables for Theme */
        :root {
            --primary: #8CB369;
            --primary-hover: #5B8C5A;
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

        .container {
            width: 100%;
            max-width: 900px;
            margin: 0 auto;
            padding: 0 1.5rem;
        }

        /* Typography */
        h1 {
            font-family: 'Poppins', sans-serif;
            font-size: 2.5rem;
            font-weight: 700;
            margin-bottom: 1rem;
            color: var(--text-color);
        }

        h2 {
            font-family: 'Poppins', sans-serif;
            font-size: 1.5rem;
            font-weight: 600;
            margin: 2rem 0 1rem;
            color: var(--text-color);
            padding-bottom: 0.5rem;
            border-bottom: 2px solid var(--border-color);
        }

        h3 {
            font-family: 'Poppins', sans-serif;
            font-size: 1.25rem;
            font-weight: 600;
            margin: 1.5rem 0 0.75rem;
            color: var(--text-color);
        }

        p {
            margin-bottom: 1rem;
            color: var(--text-gray-color);
            font-size: 1rem;
            line-height: 1.7;
        }

        ul, ol {
            margin: 1rem 0 1.5rem 2rem;
            color: var(--text-gray-color);
        }

        li {
            margin-bottom: 0.5rem;
            line-height: 1.7;
        }

        /* Header */
        .modern-header {
            position: sticky;
            top: 0;
            z-index: 1000;
            background: #f4f7fa;
            transition: all 0.3s ease;
            border-bottom: 1px solid var(--border-color);
        }

        .dark-mode .modern-header {
            background: rgba(17, 24, 39, 0.95);
            backdrop-filter: blur(10px);
        }

        .compact-nav {
            padding: 12px 0;
        }

        .compact-nav .container {
            max-width: 1280px;
            margin: 0 auto;
            display: flex;
            align-items: center;
            justify-content: space-between;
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

        /* Desktop Navigation */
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
        }

        .mobile-nav-link:hover {
            background: var(--surface-color);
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
        }

        /* Terms Hero */
        .terms-hero {
            background: #8cb369 ;
            color: white;
            padding: 60px 0 40px;
            text-align: center;
        }

        .terms-hero h1 {
            color: white;
            font-size: 3rem;
            margin-bottom: 1rem;
        }

        .terms-hero p {
            color: rgba(255, 255, 255, 0.9);
            font-size: 1.1rem;
            max-width: 600px;
            margin: 0 auto;
        }

        .last-updated {
            margin-top: 20px;
            font-size: 0.9rem;
            opacity: 0.8;
        }

        /* Terms Content */
        .terms-content {
            background: var(--background-color);
            padding: 60px 0;
        }

        .terms-section {
            background: var(--surface-color);
            border: 1px solid var(--border-color);
            border-radius: 12px;
            padding: 40px;
            margin-bottom: 30px;
        }

        .effective-date {
            font-size: 1.1rem;
            font-weight: 600;
            color: var(--primary);
            margin-bottom: 2rem;
            padding-bottom: 1rem;
            border-bottom: 2px solid var(--border-color);
        }

        .table-of-contents {
            background: var(--background-color);
            border: 1px solid var(--border-color);
            border-radius: 8px;
            padding: 20px 30px;
            margin: 30px 0;
        }

        .table-of-contents h3 {
            margin-top: 0;
            color: var(--primary);
        }

        .table-of-contents ul {
            list-style: none;
            margin-left: 0;
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
            gap: 10px;
        }

        .table-of-contents li {
            margin-bottom: 5px;
        }

        .table-of-contents a {
            color: var(--text-gray-color);
            text-decoration: none;
            font-size: 0.95rem;
            transition: color 0.3s ease;
        }

        .table-of-contents a:hover {
            color: var(--primary);
        }

        .highlight-box {
            background: rgba(140, 179, 105, 0.1);
            border-left: 4px solid var(--primary);
            padding: 20px;
            border-radius: 8px;
            margin: 30px 0;
        }

        .highlight-box strong {
            color: var(--primary);
        }

        .legal-list {
            list-style-type: decimal;
            padding-left: 1.5rem;
        }

        .legal-list li {
            margin-bottom: 0.75rem;
        }

        .sub-list {
            list-style-type: lower-alpha;
            margin-left: 2rem;
            margin-top: 0.5rem;
        }

        .contact-info {
            background: var(--background-color);
            border: 1px solid var(--border-color);
            border-radius: 8px;
            padding: 20px;
            margin: 20px 0;
        }

        .contact-info p {
            margin-bottom: 10px;
        }

        .contact-info i {
            color: var(--primary);
            width: 24px;
            margin-right: 10px;
        }

        .definition-term {
            font-weight: 600;
            color: var(--primary);
        }

        .risk-warning {
            background: rgba(245, 158, 11, 0.1);
            border-left: 4px solid #f59e0b;
            padding: 20px;
            border-radius: 8px;
            margin: 20px 0;
        }

        /* Footer */
        .elite-footer {
            background: #0f172a;
            color: #94a3b8;
            padding: 60px 0 30px;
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
            font-size: 0.9rem;
        }

        .footer-links {
            list-style: none;
            padding: 0;
        }

        .footer-links li {
            margin-bottom: 10px;
        }

        .footer-links a {
            color: #94a3b8;
            text-decoration: none;
            transition: color 0.3s ease;
        }

        .footer-links a:hover {
            color: var(--primary);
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
            transition: all 0.3s ease;
        }

        .dark-mode-toggle:hover {
            transform: scale(1.1);
        }

        /* Print Styles */
        @media print {
            .modern-header,
            .dark-mode-toggle,
            .mobile-menu-btn,
            .nav-actions,
            .elite-footer,
            .terms-hero {
                display: none;
            }
            
            body {
                background: white;
                color: black;
            }
            
            .terms-content {
                padding: 20px 0;
            }
            
            .terms-section {
                border: none;
                padding: 20px 0;
            }
        }

        /* Responsive */
        @media (max-width: 768px) {
            .terms-hero h1 {
                font-size: 2.2rem;
            }
            
            .terms-section {
                padding: 25px;
            }
            
            .table-of-contents ul {
                grid-template-columns: 1fr;
            }
            
            .footer-grid-elite {
                grid-template-columns: 1fr;
                gap: 30px;
            }
            
            .footer-bottom-elite {
                flex-direction: column;
                text-align: center;
                gap: 20px;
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
            <div class="container" style="max-width: 1280px;">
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

    <!-- Terms Hero -->
    <section class="terms-hero">
        <div class="container">
            <h1>Terms of Use</h1>
            <p>Please read these terms carefully before using the CareSuite platform</p>
            <div class="last-updated">
                <i class="fas fa-calendar-alt me-2"></i>Last Updated: March 1, 2026
            </div>
        </div>
    </section>

    <!-- Terms Content -->
    <section class="terms-content">
        <div class="container">
            <div class="terms-section">
                <div class="effective-date">
                    <i class="fas fa-check-circle me-2" style="color: var(--primary);"></i>
                    Effective Date: March 15, 2024 | Version 2.1
                </div>

                <!-- Table of Contents -->
                <div class="table-of-contents">
                    <h3>Table of Contents</h3>
                    <ul>
                        <li><a href="#acceptance">1. Acceptance of Terms</a></li>
                        <li><a href="#definitions">2. Definitions</a></li>
                        <li><a href="#eligibility">3. Eligibility and Registration</a></li>
                        <li><a href="#accounts">4. User Accounts</a></li>
                        <li><a href="#services">5. Description of Services</a></li>
                        <li><a href="#fees">6. Fees and Payments</a></li>
                        <li><a href="#hipaa">7. HIPAA and Health Information</a></li>
                        <li><a href="#user-obligations">8. User Obligations</a></li>
                        <li><a href="#prohibited">9. Prohibited Activities</a></li>
                        <li><a href="#content">10. User Content</a></li>
                        <li><a href="#intellectual-property">11. Intellectual Property Rights</a></li>
                        <li><a href="#privacy">12. Privacy and Data Protection</a></li>
                        <li><a href="#third-party">13. Third-Party Services</a></li>
                        <li><a href="#disclaimers">14. Disclaimers</a></li>
                        <li><a href="#limitation">15. Limitation of Liability</a></li>
                        <li><a href="#indemnification">16. Indemnification</a></li>
                        <li><a href="#termination">17. Termination</a></li>
                        <li><a href="#governing-law">18. Governing Law</a></li>
                        <li><a href="#disputes">19. Dispute Resolution</a></li>
                        <li><a href="#modifications">20. Modifications to Terms</a></li>
                        <li><a href="#contact">21. Contact Information</a></li>
                    </ul>
                </div>

                <!-- 1. Acceptance of Terms -->
                <h2 id="acceptance">1. Acceptance of Terms</h2>
                <p>Welcome to CareSuite. By accessing or using our website, mobile applications, software, and services (collectively, the "Services"), you agree to be bound by these Terms of Use ("Terms"). If you do not agree to these Terms, you may not access or use the Services.</p>
                
                <p>These Terms constitute a legally binding agreement between you and CareSuite Inc. ("CareSuite," "we," "us," or "our"). Please read them carefully. We may modify these Terms from time to time, and your continued use of the Services constitutes acceptance of any modifications.</p>

                <div class="highlight-box">
                    <strong><i class="fas fa-exclamation-triangle me-2"></i>IMPORTANT:</strong> These Terms contain important information about your rights and obligations, including limitations of liability and dispute resolution provisions. If you are using our Services on behalf of a healthcare provider, organization, or entity, you represent and warrant that you have authority to bind that entity to these Terms.
                </div>

                <!-- 2. Definitions -->
                <h2 id="definitions">2. Definitions</h2>
                <p>Throughout these Terms, the following definitions apply:</p>
                <ul>
                    <li><span class="definition-term">"Services"</span> means all software, applications, websites, platforms, and services provided by CareSuite, including but not limited to electronic medical records (EMR), laboratory integration, pharmacy management, practice management, patient portal, and analytics tools.</li>
                    
                    <li><span class="definition-term">"User"</span> means any individual or entity that accesses or uses the Services, including patients, healthcare providers, laboratory personnel, pharmacy staff, and administrative users.</li>
                    
                    <li><span class="definition-term">"Patient"</span> means an individual who receives healthcare services and whose health information may be stored or processed through the Services.</li>
                    
                    <li><span class="definition-term">"Healthcare Provider"</span> means licensed healthcare professionals, clinics, hospitals, and other healthcare organizations that use the Services to provide care, manage patient information, or conduct healthcare operations.</li>
                    
                    <li><span class="definition-term">"Business Associate"</span> has the meaning given in HIPAA and refers to third parties that perform functions or activities on behalf of Covered Entities involving protected health information.</li>
                    
                    <li><span class="definition-term">"Protected Health Information"</span> or <span class="definition-term">"PHI"</span> means individually identifiable health information as defined by HIPAA.</li>
                    
                    <li><span class="definition-term">"User Content"</span> means any information, data, text, files, images, or other materials that you upload, submit, store, or transmit through the Services.</li>
                    
                    <li><span class="definition-term">"Account"</span> means the registered account used to access the Services.</li>
                </ul>

                <!-- 3. Eligibility and Registration -->
                <h2 id="eligibility">3. Eligibility and Registration</h2>
                <h3>3.1 Age Requirement</h3>
                <p>You must be at least 18 years old to register for an Account or use the Services. By registering, you represent and warrant that you are at least 18 years old.</p>

                <h3>3.2 Healthcare Provider Eligibility</h3>
                <p>If you are registering as a healthcare provider, you represent and warrant that:</p>
                <ul>
                    <li>You hold and maintain all required licenses, certifications, and credentials to practice your profession in all jurisdictions where you provide services.</li>
                    <li>You will use the Services only for lawful healthcare purposes and in compliance with all applicable laws, including HIPAA, HITECH, and state medical privacy laws.</li>
                    <li>You are responsible for verifying the identity and authority of all individuals who access the Services through your account.</li>
                </ul>

                <h3>3.3 Accuracy of Information</h3>
                <p>You agree to provide accurate, current, and complete information during registration and to update such information to keep it accurate, current, and complete. We reserve the right to suspend or terminate accounts if we suspect information is inaccurate or incomplete.</p>

                <!-- 4. User Accounts -->
                <h2 id="accounts">4. User Accounts</h2>
                <h3>4.1 Account Security</h3>
                <p>You are responsible for maintaining the confidentiality of your account credentials, including your username and password. You are solely responsible for all activities that occur under your account. You agree to:</p>
                <ul>
                    <li>Use strong passwords and not share them with unauthorized individuals.</li>
                    <li>Enable multi-factor authentication when available.</li>
                    <li>Notify us immediately of any unauthorized access or use of your account.</li>
                    <li>Ensure that you log out of your account at the end of each session.</li>
                </ul>

                <h3>4.2 Account Types</h3>
                <p>CareSuite offers different account types with varying permissions and access levels:</p>
                <ul>
                    <li><strong>Patient Accounts:</strong> For individuals to access their health information, communicate with providers, and manage appointments.</li>
                    <li><strong>Provider Accounts:</strong> For healthcare professionals to document care, manage patient records, and conduct clinical operations.</li>
                    <li><strong>Staff Accounts:</strong> For administrative, billing, and support staff with limited access based on role.</li>
                    <li><strong>Organization Accounts:</strong> For healthcare organizations with multiple users and administrative controls.</li>
                </ul>

                <h3>4.3 Account Administrator Responsibilities</h3>
                <p>For organization accounts, the account administrator is responsible for:</p>
                <ul>
                    <li>Managing user access and permissions.</li>
                    <li>Ensuring compliance with applicable laws and regulations.</li>
                    <li>Maintaining accurate user rosters and promptly deactivating accounts for terminated employees.</li>
                    <li>Responding to security incidents and breaches.</li>
                </ul>

                <!-- 5. Description of Services -->
                <h2 id="services">5. Description of Services</h2>
                <p>CareSuite provides a comprehensive healthcare technology platform that includes the following services:</p>

                <h3>5.1 Electronic Medical Records (EMR)</h3>
                <ul>
                    <li>Digital creation, storage, and management of patient medical records.</li>
                    <li>Clinical documentation tools including progress notes, history and physical, and treatment plans.</li>
                    <li>e-Prescribing with drug interaction checking and formulary compliance.</li>
                    <li>Lab order entry and result management.</li>
                    <li>Immunization tracking and management.</li>
                </ul>

                <h3>5.2 Patient Portal</h3>
                <ul>
                    <li>Secure access to personal health information.</li>
                    <li>Appointment scheduling and reminders.</li>
                    <li>Secure messaging with healthcare providers.</li>
                    <li>View and download lab results and medical reports.</li>
                    <li>Bill payment and insurance management.</li>
                </ul>

                <h3>5.3 Practice Management</h3>
                <ul>
                    <li>Scheduling and calendar management.</li>
                    <li>Insurance eligibility verification.</li>
                    <li>Claims processing and billing.</li>
                    <li>Reporting and analytics.</li>
                </ul>

                <h3>5.4 Lab Integration</h3>
                <ul>
                    <li>Electronic lab orders and requisitions.</li>
                    <li>Result delivery and integration into patient records.</li>
                    <li>Critical value alerts and notifications.</li>
                </ul>

                <h3>5.5 Pharmacy Management</h3>
                <ul>
                    <li>Prescription processing and fulfillment.</li>
                    <li>Inventory management and low stock alerts.</li>
                    <li>Insurance claim processing.</li>
                    <li>Patient medication history.</li>
                </ul>

                <h3>5.6 Analytics and Reporting</h3>
                <ul>
                    <li>Clinical quality measures and reporting.</li>
                    <li>Operational analytics and dashboards.</li>
                    <li>Population health management tools.</li>
                </ul>

                <p>We may modify, suspend, or discontinue any aspect of the Services at any time, with or without notice. We are not liable to you or any third party for any modification, suspension, or discontinuation.</p>

                <!-- 6. Fees and Payments -->
                <h2 id="fees">6. Fees and Payments</h2>
                <h3>6.1 Subscription Fees</h3>
                <p>Certain aspects of the Services require payment of subscription fees. By subscribing to paid services, you agree to pay all applicable fees as described on our pricing page or in your subscription agreement. Fees are non-refundable except as expressly provided in your agreement or required by law.</p>

                <h3>6.2 Fee Changes</h3>
                <p>We may change our fees upon 30 days' notice. Your continued use of the Services after the fee change constitutes your agreement to pay the changed fees.</p>

                <h3>6.3 Billing and Payment</h3>
                <p>You agree to provide accurate billing information, including valid payment method information. You authorize us to charge your payment method for all fees incurred. If we are unable to process payment, we may suspend or terminate your access to paid services.</p>

                <h3>6.4 Taxes</h3>
                <p>You are responsible for all taxes associated with your use of the Services, excluding taxes based on our net income.</p>

                <!-- 7. HIPAA and Health Information -->
                <h2 id="hipaa">7. HIPAA and Health Information</h2>
                <h3>7.1 Covered Entities and Business Associates</h3>
                <p>CareSuite acts as a Business Associate to Covered Entities under HIPAA. Our Business Associate Agreement (BAA) is incorporated into these Terms for users who are Covered Entities. The BAA governs our handling of Protected Health Information (PHI).</p>

                <h3>7.2 Permitted Uses of PHI</h3>
                <p>We may use and disclose PHI as permitted by our BAA, these Terms, and as required by law. This includes uses for treatment, payment, healthcare operations, and as authorized by the individual.</p>

                <h3>7.3 Patient Rights</h3>
                <p>Through our Services, patients may exercise their HIPAA rights, including:</p>
                <ul>
                    <li>Accessing and obtaining copies of their health information.</li>
                    <li>Requesting amendments to their records.</li>
                    <li>Receiving an accounting of disclosures.</li>
                    <li>Requesting restrictions on uses and disclosures.</li>
                </ul>

                <h3>7.4 Security of PHI</h3>
                <p>We implement administrative, physical, and technical safeguards to protect PHI as required by HIPAA. However, no system is completely secure, and we cannot guarantee absolute security.</p>

                <h3>7.5 Breach Notification</h3>
                <p>In the event of a breach of unsecured PHI, we will notify affected individuals and the Secretary of HHS as required by HIPAA and applicable state laws.</p>

                <div class="highlight-box">
                    <strong><i class="fas fa-shield-alt me-2"></i>HIPAA Compliance:</strong> CareSuite is fully committed to HIPAA compliance. Our platform is designed to help Covered Entities meet their regulatory obligations. However, you are responsible for your own compliance with HIPAA and other applicable laws.
                </div>

                <!-- 8. User Obligations -->
                <h2 id="user-obligations">8. User Obligations</h2>
                <p>As a user of the Services, you agree to:</p>
                <ul>
                    <li>Comply with all applicable laws, regulations, and professional standards.</li>
                    <li>Maintain the confidentiality and security of all PHI accessed through the Services.</li>
                    <li>Obtain all necessary consents and authorizations before uploading or sharing PHI.</li>
                    <li>Use the Services only for their intended purposes and in accordance with these Terms.</li>
                    <li>Provide accurate and complete information.</li>
                    <li>Promptly report any security incidents or suspected breaches.</li>
                    <li>Cooperate with us in investigating and resolving any issues.</li>
                </ul>

                <!-- 9. Prohibited Activities -->
                <h2 id="prohibited">9. Prohibited Activities</h2>
                <p>You may not use the Services to:</p>
                <ul>
                    <li>Violate any law, regulation, or professional standard.</li>
                    <li>Access or attempt to access unauthorized accounts or information.</li>
                    <li>Interfere with or disrupt the integrity or performance of the Services.</li>
                    <li>Introduce malware, viruses, or other harmful code.</li>
                    <li>Reverse engineer, decompile, or disassemble any portion of the Services.</li>
                    <li>Use the Services to send spam or harass others.</li>
                    <li>Impersonate any person or entity.</li>
                    <li>Use the Services for any illegal purpose.</li>
                    <li>Attempt to bypass any security measures.</li>
                    <li>Share PHI without proper authorization.</li>
                    <li>Use the Services in a way that could harm minors.</li>
                </ul>

                <div class="risk-warning">
                    <strong><i class="fas fa-exclamation-circle me-2" style="color: #f59e0b;"></i>Warning:</strong> Violation of these prohibited activities may result in immediate termination of your account, civil liability, and criminal prosecution. We actively monitor for suspicious activity and cooperate with law enforcement.
                </div>

                <!-- 10. User Content -->
                <h2 id="content">10. User Content</h2>
                <h3>10.1 Ownership</h3>
                <p>You retain all ownership rights to your User Content. We do not claim ownership over your content.</p>

                <h3>10.2 License to CareSuite</h3>
                <p>By submitting User Content through the Services, you grant us a worldwide, royalty-free, non-exclusive license to host, store, transmit, and display your content solely for the purpose of providing the Services to you. This license terminates when you delete your content or close your account, subject to legal retention requirements.</p>

                <h3>10.3 Responsibility for Content</h3>
                <p>You are solely responsible for all User Content you submit. You represent and warrant that:</p>
                <ul>
                    <li>You own or have all necessary rights to your content.</li>
                    <li>Your content does not infringe any third-party rights.</li>
                    <li>Your content complies with all applicable laws and these Terms.</li>
                    <li>You have obtained all necessary consents and authorizations for any PHI contained in your content.</li>
                </ul>

                <h3>10.4 No Obligation to Monitor</h3>
                <p>We have no obligation to monitor User Content but may do so to ensure compliance with these Terms and applicable laws.</p>

                <!-- 11. Intellectual Property Rights -->
                <h2 id="intellectual-property">11. Intellectual Property Rights</h2>
                <h3>11.1 CareSuite IP</h3>
                <p>The Services, including all software, code, algorithms, interfaces, designs, logos, and content (excluding User Content), are owned by CareSuite or our licensors and are protected by copyright, trademark, patent, and other intellectual property laws.</p>

                <h3>11.2 Limited License</h3>
                <p>Subject to your compliance with these Terms, we grant you a limited, non-exclusive, non-transferable, revocable license to access and use the Services for your internal business purposes or personal use, as applicable.</p>

                <h3>11.3 Restrictions</h3>
                <p>You may not:</p>
                <ul>
                    <li>Copy, modify, or create derivative works of the Services.</li>
                    <li>Sell, rent, lease, or distribute the Services.</li>
                    <li>Remove any copyright or proprietary notices.</li>
                    <li>Use the Services to develop a competing product.</li>
                </ul>

                <!-- 12. Privacy and Data Protection -->
                <h2 id="privacy">12. Privacy and Data Protection</h2>
                <p>Our collection and use of personal information is governed by our <a href="privacy-policy.jsp" style="color: var(--primary);">Privacy Policy</a>, which is incorporated into these Terms by reference. Please review the Privacy Policy to understand our practices.</p>
                
                <p>For healthcare providers, additional privacy obligations are set forth in our Business Associate Agreement.</p>

                <!-- 13. Third-Party Services -->
                <h2 id="third-party">13. Third-Party Services</h2>
                <p>The Services may integrate with or link to third-party services, websites, or applications. We do not control and are not responsible for these third-party services. Your use of third-party services is subject to their terms and privacy policies.</p>
                
                <p>Third-party integrations may include:</p>
                <ul>
                    <li>Laboratory information systems.</li>
                    <li>Pharmacy management systems.</li>
                    <li>Insurance eligibility and claims processors.</li>
                    <li>Payment processors.</li>
                    <li>Health information exchanges.</li>
                </ul>

                <!-- 14. Disclaimers -->
                <h2 id="disclaimers">14. Disclaimers</h2>
                <div class="highlight-box" style="border-left-color: #ef4444;">
                    <strong><i class="fas fa-exclamation-triangle me-2" style="color: #ef4444;"></i>THE SERVICES ARE PROVIDED "AS IS" AND "AS AVAILABLE" WITHOUT WARRANTIES OF ANY KIND.</strong>
                </div>

                <p>TO THE MAXIMUM EXTENT PERMITTED BY LAW, WE DISCLAIM ALL WARRANTIES, EXPRESS OR IMPLIED, INCLUDING:</p>
                <ul>
                    <li>IMPLIED WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE, AND NON-INFRINGEMENT.</li>
                    <li>WARRANTIES THAT THE SERVICES WILL BE UNINTERRUPTED, ERROR-FREE, SECURE, OR FREE FROM VIRUSES.</li>
                    <li>WARRANTIES REGARDING THE ACCURACY, RELIABILITY, OR COMPLETENESS OF ANY INFORMATION PROVIDED.</li>
                </ul>

                <h3>14.1 No Medical Advice</h3>
                <p>CareSuite provides technology tools for healthcare management but does not provide medical advice, diagnosis, or treatment. Always consult qualified healthcare professionals for medical advice. You acknowledge that:</p>
                <ul>
                    <li>Our Services are not a substitute for professional medical judgment.</li>
                    <li>Healthcare providers are solely responsible for their clinical decisions.</li>
                    <li>We do not endorse or verify the qualifications of any healthcare provider using our platform.</li>
                </ul>

                <h3>14.2 No Guarantee of Results</h3>
                <p>We do not guarantee any specific results from using the Services, including clinical outcomes, financial performance, or regulatory compliance.</p>

                <!-- 15. Limitation of Liability -->
                <h2 id="limitation">15. Limitation of Liability</h2>
                <div class="highlight-box" style="border-left-color: #ef4444;">
                    <strong><i class="fas fa-gavel me-2" style="color: #ef4444;"></i>TO THE MAXIMUM EXTENT PERMITTED BY LAW, NEITHER CARESUITE NOR OUR AFFILIATES, LICENSORS, OR SERVICE PROVIDERS WILL BE LIABLE FOR:</strong>
                </div>

                <ul>
                    <li><strong>INDIRECT DAMAGES:</strong> Any indirect, incidental, special, consequential, or punitive damages.</li>
                    <li><strong>LOST PROFITS:</strong> Loss of profits, revenue, data, goodwill, or business opportunities.</li>
                    <li><strong>PERSONAL INJURY:</strong> Personal injury or property damage arising from your use of the Services.</li>
                    <li><strong>UNAUTHORIZED ACCESS:</strong> Any unauthorized access to or use of our servers or any personal information stored therein.</li>
                    <li><strong>THIRD-PARTY CONDUCT:</strong> Any conduct or content of any third party.</li>
                </ul>

                <p>OUR TOTAL LIABILITY TO YOU FOR ALL CLAIMS ARISING FROM OR RELATING TO THESE TERMS OR THE SERVICES SHALL NOT EXCEED THE GREATER OF:</p>
                <ul>
                    <li>THE AMOUNT YOU PAID US FOR THE SERVICES DURING THE TWELVE MONTHS PRIOR TO THE EVENT GIVING RISE TO LIABILITY, OR</li>
                    <li>ONE HUNDRED DOLLARS ($100).</li>
                </ul>

                <p>These limitations apply regardless of the legal theory (contract, tort, negligence, strict liability, or otherwise) and even if we were advised of the possibility of such damages. Some jurisdictions do not allow these limitations, so they may not apply to you.</p>

                <!-- 16. Indemnification -->
                <h2 id="indemnification">16. Indemnification</h2>
                <p>You agree to indemnify, defend, and hold harmless CareSuite, our affiliates, officers, directors, employees, and agents from and against any claims, liabilities, damages, losses, and expenses (including reasonable attorneys' fees) arising out of or relating to:</p>
                <ul>
                    <li>Your use of the Services.</li>
                    <li>Your violation of these Terms.</li>
                    <li>Your User Content.</li>
                    <li>Your violation of any rights of another person or entity.</li>
                    <li>Your violation of applicable laws or regulations, including HIPAA.</li>
                </ul>

                <p>We reserve the right to assume the exclusive defense and control of any matter subject to indemnification, in which case you will cooperate with us in asserting any available defenses.</p>

                <!-- 17. Termination -->
                <h2 id="termination">17. Termination</h2>
                <h3>17.1 Termination by You</h3>
                <p>You may terminate your account at any time through your account settings or by contacting us. Upon termination, you will lose access to your account and any content stored within.</p>

                <h3>17.2 Termination by Us</h3>
                <p>We may terminate or suspend your account immediately, without prior notice or liability, for any reason, including if you breach these Terms. Grounds for termination include:</p>
                <ul>
                    <li>Violation of these Terms or applicable laws.</li>
                    <li>Non-payment of fees.</li>
                    <li>Fraudulent, harassing, or abusive behavior.</li>
                    <li>Extended periods of inactivity.</li>
                    <li>To protect the security or integrity of the Services.</li>
                </ul>

                <h3>17.3 Effect of Termination</h3>
                <p>Upon termination:</p>
                <ul>
                    <li>Your right to access the Services ceases immediately.</li>
                    <li>We may delete your account and User Content, subject to legal retention requirements.</li>
                    <li>Sections that by their nature should survive termination will survive, including intellectual property, limitation of liability, and indemnification.</li>
                </ul>

                <h3>17.4 Data Export</h3>
                <p>Prior to termination, we encourage you to export your data. Upon termination of a paid subscription, we will provide data exports upon request for a reasonable period.</p>

                <!-- 18. Governing Law -->
                <h2 id="governing-law">18. Governing Law</h2>
                <p>These Terms shall be governed by and construed in accordance with the laws of the State of California, without regard to its conflict of laws principles. The application of the United Nations Convention on Contracts for the International Sale of Goods is expressly excluded.</p>

                <!-- 19. Dispute Resolution -->
                <h2 id="disputes">19. Dispute Resolution</h2>
                <h3>19.1 Informal Resolution</h3>
                <p>Before filing any legal proceeding, you agree to attempt to resolve any dispute informally by contacting us at disputes@caresuite.com. We will attempt to resolve the dispute internally. If we cannot resolve the dispute within 60 days, either party may pursue formal proceedings.</p>

                <h3>19.2 Arbitration</h3>
                <p>Any dispute arising out of or relating to these Terms or the Services that cannot be resolved informally shall be resolved by binding arbitration administered by the American Arbitration Association under its Commercial Arbitration Rules. The arbitration shall be held in San Francisco, California, before a single arbitrator. Judgment on the arbitration award may be entered in any court having jurisdiction.</p>

                <h3>19.3 Class Action Waiver</h3>
                <p>YOU AND CARESUITE AGREE THAT ANY PROCEEDINGS TO RESOLVE DISPUTES WILL BE CONDUCTED ON AN INDIVIDUAL BASIS AND NOT AS A CLASS ACTION, CONSOLIDATED ACTION, OR REPRESENTATIVE ACTION. YOU WAIVE THE RIGHT TO PARTICIPATE IN A CLASS ACTION AGAINST CARESUITE.</p>

                <h3>19.4 Injunctive Relief</h3>
                <p>Notwithstanding the foregoing, either party may seek injunctive or other equitable relief in any court of competent jurisdiction to protect its intellectual property rights or to address a breach of security or confidentiality obligations.</p>

                <!-- 20. Modifications to Terms -->
                <h2 id="modifications">20. Modifications to Terms</h2>
                <p>We may modify these Terms at any time by posting the revised terms on our website and updating the "Last Updated" date. Material changes will be communicated via email or through the Services. Your continued use of the Services after the effective date of the revised Terms constitutes acceptance of the changes.</p>

                <p>If you do not agree to the modified Terms, you must stop using the Services and terminate your account.</p>

                <!-- 21. Contact Information -->
                <h2 id="contact">21. Contact Information</h2>
                <p>If you have questions about these Terms, please contact us:</p>

                <div class="contact-info">
                    <p><i class="fas fa-envelope"></i> <strong>Email:</strong> legal@caresuite.com</p>
                    <p><i class="fas fa-phone"></i> <strong>Phone:</strong> 1-800-555-0123</p>
                    <p><i class="fas fa-fax"></i> <strong>Fax:</strong> 1-888-555-0123</p>
                    <p><i class="fas fa-map-marker-alt"></i> <strong>Mail:</strong> CareSuite Legal Department<br>123 Healthcare Boulevard, Suite 100<br>San Francisco, CA 94105<br>United States</p>
                </div>

                <h3>Notice for California Residents</h3>
                <p>If you are a California resident, you may contact the Complaint Assistance Unit of the Division of Consumer Services of the California Department of Consumer Affairs at (800) 952-5210.</p>

                <h3>Notice for European Union Users</h3>
                <p>If you are located in the European Union, you may also have the right to lodge a complaint with your local data protection authority.</p>

                <div class="highlight-box" style="margin-top: 40px; text-align: center;">
                    <p style="margin-bottom: 0;"><strong>BY USING THE SERVICES, YOU ACKNOWLEDGE THAT YOU HAVE READ THESE TERMS OF USE, UNDERSTAND THEM, AND AGREE TO BE BOUND BY THEM.</strong></p>
                </div>
            </div>
        </div>
    </section>

    <!-- Footer -->
    <footer class="elite-footer">
        <div class="footer-grid-elite">
            <div>
                <div class="logo d-flex align-items-center mb-4">
                    <img src="<%= request.getContextPath() %>/uploads/caresuite_logo.png" alt="CareSuite Logo" style="height: 40px; width: auto;">
                    <span class="ms-3 text-xl font-bold text-white">Care<span class="text-primary">Suite</span></span>
                </div>
                <p class="text-muted" style="max-width: 300px;">Redefining the digital heartbeat of modern medical institutions through unified intelligence.</p>
            </div>

            <div>
                <h4 class="text-white font-bold mb-4">Quick Links</h4>
                <ul class="footer-links">
                    <li><a href="index.jsp">Home</a></li>
                    <li><a href="features.jsp">Features</a></li>
                    <li><a href="pricing.jsp">Pricing</a></li>
                    <li><a href="About_us.jsp">About Us</a></li>
                </ul>
            </div>

            <div>
                <h4 class="text-white font-bold mb-4">Legal</h4>
                <ul class="footer-links">
                    <li><a href="privacy-policy.jsp">Privacy Policy</a></li>
                    <li><a href="terms-of-use.jsp">Terms of Use</a></li>
                    <li><a href="hipaa-compliance.jsp">HIPAA Compliance</a></li>
                </ul>
            </div>

            <div>
                <h4 class="text-white font-bold mb-4">Contact</h4>
                <ul class="footer-links">
                    <li><i class="fas fa-envelope me-2"></i> info@caresuite.com</li>
                    <li><i class="fas fa-phone me-2"></i> 1-800-555-0123</li>
                </ul>
                <div class="d-flex gap-3 mt-4">
                    <a href="#" class="social-icon"><i class="fab fa-twitter"></i></a>
                    <a href="#" class="social-icon"><i class="fab fa-linkedin-in"></i></a>
                </div>
            </div>
        </div>

        <div class="footer-bottom-elite">
            <div>
                <span class="text-muted">© 2024 CareSuite Inc. All rights reserved.</span>
            </div>
            <div>
                <span class="text-muted">HIPAA Compliant & HITRUST Certified</span>
            </div>
        </div>
    </footer>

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
                body.classList.replace('dark-mode', 'light-mode');
                darkModeIcon.textContent = 'dark_mode';
            }
        }

        // Mobile Menu
        function initMobileMenu() {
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
        }

        // Smooth scrolling for table of contents
        function initSmoothScroll() {
            document.querySelectorAll('.table-of-contents a').forEach(anchor => {
                anchor.addEventListener('click', function(e) {
                    e.preventDefault();
                    const targetId = this.getAttribute('href');
                    const targetElement = document.querySelector(targetId);
                    if (targetElement) {
                        targetElement.scrollIntoView({ behavior: 'smooth' });
                    }
                });
            });
        }

        // Initialize
        document.addEventListener('DOMContentLoaded', () => {
            initTheme();
            initMobileMenu();
            initSmoothScroll();
        });
    </script>
</body>
</html>