<%@ page language="java" contentType="text/html; charset=UTF-8" %>
<!DOCTYPE html>
<html lang="en">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>CareSuite - Privacy Policy</title>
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

        /* Privacy Policy Hero */
        .privacy-hero {
            background: #8cb369 ;
            color: white;
            padding: 60px 0 40px;
            text-align: center;
        }

        .privacy-hero h1 {
            color: white;
            font-size: 3rem;
            margin-bottom: 1rem;
        }

        .privacy-hero p {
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

        /* Privacy Content */
        .privacy-content {
            background: var(--background-color);
            padding: 60px 0;
        }

        .policy-section {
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

        .contact-info {
            background: rgba(140, 179, 105, 0.1);
            border-left: 4px solid var(--primary);
            padding: 20px;
            border-radius: 8px;
            margin: 30px 0;
        }

        .contact-info p {
            margin-bottom: 5px;
        }

        .contact-info i {
            color: var(--primary);
            width: 24px;
            margin-right: 10px;
        }

        .highlight-box {
            background: var(--background-color);
            border: 1px solid var(--border-color);
            border-radius: 8px;
            padding: 20px;
            margin: 20px 0;
        }

        .highlight-box strong {
            color: var(--primary);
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
            .privacy-hero {
                display: none;
            }
            
            body {
                background: white;
                color: black;
            }
            
            .privacy-content {
                padding: 20px 0;
            }
            
            .policy-section {
                border: none;
                padding: 20px 0;
            }
        }

        /* Responsive */
        @media (max-width: 768px) {
            .privacy-hero h1 {
                font-size: 2.2rem;
            }
            
            .policy-section {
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

    <!-- Modern Header (minimal) -->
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

    <!-- Privacy Policy Hero -->
    <section class="privacy-hero">
        <div class="container">
            <h1>Privacy Policy</h1>
            <p>Your privacy is critically important to us. This policy describes how we collect, use, and protect your information.</p>
            <div class="last-updated">
                <i class="fas fa-calendar-alt me-2"></i>Last Updated: March 1, 2026
            </div>
        </div>
    </section>

    <!-- Privacy Content -->
    <section class="privacy-content">
        <div class="container">
            <div class="policy-section">
                <div class="effective-date">
                    <i class="fas fa-check-circle me-2" style="color: var(--primary);"></i>
                    Effective Date: March 15, 2024
                </div>

                <!-- Table of Contents -->
                <div class="table-of-contents">
                    <h3>Table of Contents</h3>
                    <ul>
                        <li><a href="#introduction">1. Introduction</a></li>
                        <li><a href="#information-collection">2. Information We Collect</a></li>
                        <li><a href="#information-use">3. How We Use Your Information</a></li>
                        <li><a href="#information-sharing">4. Information Sharing and Disclosure</a></li>
                        <li><a href="#data-security">5. Data Security</a></li>
                        <li><a href="#hipaa-compliance">6. HIPAA Compliance</a></li>
                        <li><a href="#your-rights">7. Your Rights and Choices</a></li>
                        <li><a href="#cookies">8. Cookies and Tracking Technologies</a></li>
                        <li><a href="#children-privacy">9. Children's Privacy</a></li>
                        <li><a href="#international-transfers">10. International Data Transfers</a></li>
                        <li><a href="#data-retention">11. Data Retention</a></li>
                        <li><a href="#policy-changes">12. Changes to This Privacy Policy</a></li>
                        <li><a href="#contact">13. Contact Information</a></li>
                    </ul>
                </div>

                <!-- 1. Introduction -->
                <h2 id="introduction">1. Introduction</h2>
                <p>CareSuite Inc. ("CareSuite," "we," "us," or "our") is committed to protecting the privacy and security of your personal information. This Privacy Policy describes how we collect, use, disclose, and safeguard your information when you use our healthcare platform, website, mobile applications, and related services (collectively, the "Services").</p>
                
                <p>We are a healthcare technology company that provides electronic medical records (EMR), laboratory integration, pharmacy management, and practice management solutions to healthcare providers and their patients. Our Services are designed to facilitate the secure exchange of health information between patients, healthcare providers, laboratories, pharmacies, and other healthcare entities.</p>
                
                <p>Please read this Privacy Policy carefully. By accessing or using our Services, you acknowledge that you have read, understood, and agree to be bound by all terms of this Privacy Policy. If you do not agree to these terms, please do not access or use our Services.</p>

                <div class="highlight-box">
                    <strong><i class="fas fa-shield-alt me-2"></i>Our Commitment:</strong> We take your privacy seriously. We comply with applicable privacy laws and regulations, including the Health Insurance Portability and Accountability Act (HIPAA) when handling protected health information (PHI).
                </div>

                <!-- 2. Information We Collect -->
                <h2 id="information-collection">2. Information We Collect</h2>
                <p>We collect several types of information from and about users of our Services, including:</p>

                <h3>2.1 Personal Information</h3>
                <p>Personal information is information that identifies, relates to, describes, or can be associated with an individual. The personal information we collect includes:</p>
                <ul>
                    <li><strong>Contact Information:</strong> Name, email address, telephone number, and mailing address.</li>
                    <li><strong>Demographic Information:</strong> Date of birth, age, gender, race, ethnicity, and marital status.</li>
                    <li><strong>Identification Information:</strong> Government-issued identification numbers (such as driver's license number, passport number, or social security number) when necessary for treatment, payment, or healthcare operations.</li>
                    <li><strong>Insurance Information:</strong> Health insurance policy numbers, subscriber information, and coverage details.</li>
                    <li><strong>Account Credentials:</strong> Username, password, and security questions for your account.</li>
                </ul>

                <h3>2.2 Protected Health Information (PHI)</h3>
                <p>As a healthcare platform, we collect and process protected health information as defined by HIPAA. This may include:</p>
                <ul>
                    <li><strong>Medical Records:</strong> Medical history, diagnoses, treatment plans, progress notes, and clinical documentation.</li>
                    <li><strong>Laboratory Results:</strong> Test orders, results, and interpretations from clinical laboratories.</li>
                    <li><strong>Prescription Information:</strong> Medication history, prescriptions, dosages, and pharmacy records.</li>
                    <li><strong>Appointment Information:</strong> Scheduled appointments, visit history, and appointment reminders.</li>
                    <li><strong>Billing Information:</strong> Medical billing codes, claims data, and payment information related to healthcare services.</li>
                    <li><strong>Imaging and Reports:</strong> Radiology images, pathology slides, and other diagnostic reports.</li>
                </ul>

                <h3>2.3 Usage Information</h3>
                <p>When you access our Services, we automatically collect certain information about your device and how you interact with our Services:</p>
                <ul>
                    <li><strong>Device Information:</strong> IP address, browser type, operating system, device identifiers, and mobile network information.</li>
                    <li><strong>Log Data:</strong> Pages visited, time and date of access, time spent on pages, clicks, and other usage statistics.</li>
                    <li><strong>Location Information:</strong> General location information based on IP address. With your consent, precise location information from your mobile device.</li>
                    <li><strong>Cookies and Similar Technologies:</strong> Information collected through cookies, web beacons, and other tracking technologies. See Section 8 for more details.</li>
                </ul>

                <h3>2.4 Information from Third Parties</h3>
                <p>We may receive information about you from third parties, including:</p>
                <ul>
                    <li><strong>Healthcare Providers:</strong> Doctors, hospitals, clinics, and other healthcare entities that use our Services.</li>
                    <li><strong>Laboratories and Imaging Centers:</strong> Test results and diagnostic reports.</li>
                    <li><strong>Pharmacies:</strong> Prescription fulfillment and medication history.</li>
                    <li><strong>Health Information Exchanges (HIEs):</strong> Shared health information through authorized exchanges.</li>
                    <li><strong>Insurance Companies:</strong> Eligibility, coverage, and claims information.</li>
                    <li><strong>Business Associates:</strong> Third-party service providers who perform services on our behalf.</li>
                </ul>

                <!-- 3. How We Use Your Information -->
                <h2 id="information-use">3. How We Use Your Information</h2>
                <p>We use the information we collect for various purposes, including:</p>

                <h3>3.1 Provision of Services</h3>
                <ul>
                    <li>To provide, maintain, and improve our Services.</li>
                    <li>To facilitate communication between patients and healthcare providers.</li>
                    <li>To process and manage electronic medical records.</li>
                    <li>To transmit laboratory orders and results.</li>
                    <li>To process prescriptions and manage pharmacy operations.</li>
                    <li>To schedule and manage appointments.</li>
                    <li>To process billing and insurance claims.</li>
                </ul>

                <h3>3.2 Treatment, Payment, and Healthcare Operations</h3>
                <p>We use protected health information for treatment, payment, and healthcare operations as permitted by HIPAA:</p>
                <ul>
                    <li><strong>Treatment:</strong> To coordinate and manage healthcare services provided by your healthcare providers.</li>
                    <li><strong>Payment:</strong> To bill and collect payment for healthcare services, process insurance claims, and manage accounts receivable.</li>
                    <li><strong>Healthcare Operations:</strong> To support quality assessment, improvement activities, and business management.</li>
                </ul>

                <h3>3.3 Communication</h3>
                <ul>
                    <li>To send appointment reminders, test results notifications, and prescription updates.</li>
                    <li>To respond to your inquiries and provide customer support.</li>
                    <li>To send administrative information, such as changes to our terms or policies.</li>
                    <li>To send newsletters, marketing communications, and information about our Services (you may opt-out at any time).</li>
                </ul>

                <h3>3.4 Improvement and Development</h3>
                <ul>
                    <li>To analyze usage patterns and trends to improve user experience.</li>
                    <li>To develop new features, products, and services.</li>
                    <li>To conduct research and analytics (using de-identified data when possible).</li>
                    <li>To monitor and evaluate the effectiveness of our Services.</li>
                </ul>

                <h3>3.5 Security and Compliance</h3>
                <ul>
                    <li>To protect the security and integrity of our Services.</li>
                    <li>To detect, prevent, and respond to fraud, security incidents, and unauthorized access.</li>
                    <li>To comply with legal obligations and enforce our terms of service.</li>
                    <li>To maintain audit trails and access logs as required by HIPAA and other regulations.</li>
                </ul>

                <!-- 4. Information Sharing and Disclosure -->
                <h2 id="information-sharing">4. Information Sharing and Disclosure</h2>
                <p>We may share your information in the following circumstances:</p>

                <h3>4.1 With Your Consent</h3>
                <p>We will share your information with third parties when you have provided explicit consent. For example, if you choose to share your medical records with another healthcare provider not already on our platform, we will facilitate that transfer with your authorization.</p>

                <h3>4.2 With Healthcare Providers and Entities</h3>
                <p>To facilitate healthcare services, we share information with:</p>
                <ul>
                    <li><strong>Healthcare Providers:</strong> Doctors, nurses, and other healthcare professionals involved in your care.</li>
                    <li><strong>Laboratories:</strong> To process test orders and receive results.</li>
                    <li><strong>Pharmacies:</strong> To fulfill prescriptions and provide medication management.</li>
                    <li><strong>Insurance Companies:</strong> For eligibility verification, claims processing, and payment.</li>
                    <li><strong>Health Information Exchanges:</strong> To facilitate comprehensive health information sharing with your authorization.</li>
                </ul>

                <h3>4.3 With Business Associates</h3>
                <p>We engage third-party service providers who perform functions on our behalf, such as:</p>
                <ul>
                    <li>Cloud hosting and data storage providers.</li>
                    <li>Analytics and performance monitoring services.</li>
                    <li>Customer support and communication platforms.</li>
                    <li>Billing and payment processing services.</li>
                    <li>Security and fraud prevention services.</li>
                </ul>
                <p>All business associates are contractually obligated to protect your information and comply with HIPAA requirements.</p>

                <h3>4.4 As Required by Law</h3>
                <p>We may disclose your information when required by law, such as:</p>
                <ul>
                    <li>In response to a court order, subpoena, or other legal process.</li>
                    <li>To comply with government reporting requirements.</li>
                    <li>To law enforcement or regulatory authorities when necessary to protect our rights or the safety of others.</li>
                    <li>To report information as required by public health authorities.</li>
                </ul>

                <h3>4.5 In Case of Business Transfers</h3>
                <p>If we are involved in a merger, acquisition, financing, or sale of assets, your information may be transferred as part of that transaction. We will notify you via email and/or prominent notice of any change in ownership or use of your information.</p>

                <h3>4.6 With De-Identified Information</h3>
                <p>We may de-identify your information so that it can no longer be reasonably associated with you and use or disclose it for research, analytics, and other purposes.</p>

                <h3>4.7 We Do Not Sell Your Information</h3>
                <p>CareSuite does not sell, rent, or trade your personal information or protected health information to third parties for their marketing purposes.</p>

                <!-- 5. Data Security -->
                <h2 id="data-security">5. Data Security</h2>
                <p>We implement comprehensive security measures to protect your information:</p>

                <h3>5.1 Technical Safeguards</h3>
                <ul>
                    <li><strong>Encryption:</strong> All data is encrypted in transit using TLS 1.3 protocol and at rest using AES-256 encryption.</li>
                    <li><strong>Access Controls:</strong> Role-based access controls ensure that only authorized personnel can access your information.</li>
                    <li><strong>Authentication:</strong> Multi-factor authentication (MFA) required for all healthcare provider accounts.</li>
                    <li><strong>Audit Logs:</strong> Comprehensive logging of all access and activities within the system.</li>
                    <li><strong>Firewalls and Intrusion Detection:</strong> Advanced network security measures to prevent unauthorized access.</li>
                </ul>

                <h3>5.2 Administrative Safeguards</h3>
                <ul>
                    <li><strong>HIPAA Training:</strong> All employees complete regular HIPAA and security awareness training.</li>
                    <li><strong>Background Checks:</strong> We conduct background checks on all employees with access to PHI.</li>
                    <li><strong>Business Associate Agreements:</strong> We maintain agreements with all vendors who handle PHI.</li>
                    <li><strong>Security Policies:</strong> We maintain comprehensive security policies and procedures.</li>
                </ul>

                <h3>5.3 Physical Safeguards</h3>
                <ul>
                    <li><strong>Data Centers:</strong> Our data centers feature 24/7 security, biometric access controls, and video surveillance.</li>
                    <li><strong>Redundancy:</strong> Geographic redundancy ensures data availability even in case of disaster.</li>
                    <li><strong>Backup and Recovery:</strong> Regular backups and tested disaster recovery procedures.</li>
                </ul>

                <h3>5.4 Breach Notification</h3>
                <p>In the unlikely event of a data breach affecting your information, we will notify you and relevant authorities as required by law. We maintain cyber liability insurance and incident response procedures to respond promptly to any security incidents.</p>

                <!-- 6. HIPAA Compliance -->
                <h2 id="hipaa-compliance">6. HIPAA Compliance</h2>
                <p>CareSuite is committed to full compliance with the Health Insurance Portability and Accountability Act (HIPAA) and the Health Information Technology for Economic and Clinical Health (HITECH) Act.</p>

                <h3>6.1 Our Role</h3>
                <p>CareSuite acts as a Business Associate to covered entities (healthcare providers, hospitals, clinics) and as a Covered Entity when providing certain services directly. We comply with applicable HIPAA Privacy, Security, and Breach Notification Rules.</p>

                <h3>6.2 Permitted Uses and Disclosures</h3>
                <p>We only use and disclose protected health information as permitted by HIPAA for treatment, payment, healthcare operations, and as otherwise authorized by you.</p>

                <h3>6.3 Minimum Necessary Standard</h3>
                <p>We adhere to the minimum necessary standard, limiting access to PHI to only what is necessary to accomplish the intended purpose.</p>

                <h3>6.4 Individual Rights</h3>
                <p>We support your HIPAA rights, including the right to:</p>
                <ul>
                    <li>Access, inspect, and obtain copies of your PHI.</li>
                    <li>Request amendments to your PHI.</li>
                    <li>Receive an accounting of disclosures of your PHI.</li>
                    <li>Request restrictions on uses and disclosures of your PHI.</li>
                    <li>Request confidential communications.</li>
                    <li>Receive notice of privacy practices.</li>
                </ul>

                <!-- 7. Your Rights and Choices -->
                <h2 id="your-rights">7. Your Rights and Choices</h2>
                <p>Depending on your jurisdiction, you may have certain rights regarding your personal information:</p>

                <h3>7.1 Access and Portability</h3>
                <p>You have the right to request access to the personal information we maintain about you and to receive it in a portable format. To request access, please contact us using the information in Section 13.</p>

                <h3>7.2 Correction</h3>
                <p>You have the right to request correction of inaccurate or incomplete personal information. Healthcare providers may have additional obligations under HIPAA to maintain accurate medical records.</p>

                <h3>7.3 Deletion</h3>
                <p>You have the right to request deletion of your personal information. However, we may retain certain information as required or permitted by law, including for healthcare records retention requirements.</p>

                <h3>7.4 Opt-Out of Marketing</h3>
                <p>You may opt out of receiving marketing communications from us by following the unsubscribe instructions in those communications or contacting us directly.</p>

                <h3>7.5 Cookies and Tracking</h3>
                <p>You can manage cookie preferences through your browser settings. See Section 8 for more information.</p>

                <h3>7.6 California Privacy Rights</h3>
                <p>If you are a California resident, you have additional rights under the California Consumer Privacy Act (CCPA). These include the right to know what personal information we collect, the right to delete personal information, and the right to opt out of the sale of personal information (we do not sell personal information).</p>

                <h3>7.7 How to Exercise Your Rights</h3>
                <p>To exercise any of these rights, please submit a request to:</p>
                <ul>
                    <li>Email: privacy@caresuite.com</li>
                    <li>Phone: 1-800-555-0123</li>
                    <li>Mail: CareSuite Privacy Officer, 123 Healthcare Blvd, Suite 100, San Francisco, CA 94105</li>
                </ul>
                <p>We will verify your identity before processing your request. We will respond within the timeframe required by applicable law.</p>

                <!-- 8. Cookies and Tracking Technologies -->
                <h2 id="cookies">8. Cookies and Tracking Technologies</h2>
                <p>We use cookies and similar technologies to enhance your experience and collect usage information.</p>

                <h3>8.1 What Are Cookies</h3>
                <p>Cookies are small text files stored on your device when you visit a website. They help us remember your preferences and understand how you use our Services.</p>

                <h3>8.2 Types of Cookies We Use</h3>
                <ul>
                    <li><strong>Essential Cookies:</strong> Required for the operation of our Services. They enable core functionality such as security, authentication, and network management.</li>
                    <li><strong>Functional Cookies:</strong> Remember your preferences and choices to provide enhanced, personalized features.</li>
                    <li><strong>Analytics Cookies:</strong> Help us understand how visitors interact with our Services by collecting and reporting information anonymously.</li>
                    <li><strong>Session Cookies:</strong> Temporary cookies that expire when you close your browser.</li>
                    <li><strong>Persistent Cookies:</strong> Remain on your device until they expire or you delete them.</li>
                </ul>

                <h3>8.3 Third-Party Analytics</h3>
                <p>We use analytics services such as Google Analytics to help analyze how users use our Services. These providers may use cookies and similar technologies to collect information about your use of our Services.</p>

                <h3>8.4 Your Cookie Choices</h3>
                <p>You can manage cookies through your browser settings. Most browsers allow you to refuse or accept cookies. However, please note that disabling essential cookies may affect the functionality of our Services.</p>

                <!-- 9. Children's Privacy -->
                <h2 id="children-privacy">9. Children's Privacy</h2>
                <p>Our Services are not directed to children under 13. We do not knowingly collect personal information from children under 13. If you are a parent or guardian and believe your child has provided us with personal information, please contact us.</p>
                
                <p>For children's health information that is part of a medical record, we comply with applicable laws regarding parental access and consent. Parents or legal guardians may exercise rights on behalf of their minor children as permitted by law.</p>

                <!-- 10. International Data Transfers -->
                <h2 id="international-transfers">10. International Data Transfers</h2>
                <p>CareSuite is based in the United States. Your information may be transferred to, stored, and processed in the United States and other countries where we operate.</p>
                
                <p>If you are accessing our Services from outside the United States, please be aware that your information may be transferred to and maintained on computers located outside of your jurisdiction where privacy laws may differ. By using our Services, you consent to the transfer of your information to the United States.</p>
                
                <p>For transfers from the European Economic Area (EEA) to the United States, we rely on Standard Contractual Clauses approved by the European Commission and other appropriate transfer mechanisms.</p>

                <!-- 11. Data Retention -->
                <h2 id="data-retention">11. Data Retention</h2>
                <p>We retain your information for as long as necessary to fulfill the purposes outlined in this Privacy Policy, unless a longer retention period is required or permitted by law.</p>
                
                <h3>11.1 Medical Records</h3>
                <p>We retain medical records in accordance with applicable state and federal laws. Typically, medical records must be retained for a minimum of 6-10 years depending on jurisdiction and type of record.</p>
                
                <h3>11.2 Account Information</h3>
                <p>We retain account information until you close your account or request deletion, subject to legal retention requirements.</p>
                
                <h3>11.3 Backup and Archival</h3>
                <p>Even after account closure, some information may remain in backup systems for a limited period and be retained as required by law.</p>

                <!-- 12. Changes to This Privacy Policy -->
                <h2 id="policy-changes">12. Changes to This Privacy Policy</h2>
                <p>We may update this Privacy Policy from time to time to reflect changes in our practices, technologies, legal requirements, and other factors. We will notify you of material changes by posting the updated policy on our website with an updated effective date.</p>
                
                <p>We encourage you to review this Privacy Policy periodically. Your continued use of our Services after any changes indicates your acceptance of the updated policy.</p>

                <!-- 13. Contact Information -->
                <h2 id="contact">13. Contact Information</h2>
                <p>If you have questions, concerns, or requests regarding this Privacy Policy or our privacy practices, please contact us:</p>

                <div class="contact-info">
                    <p><i class="fas fa-envelope"></i> <strong>Email:</strong> privacy@caresuite.com</p>
                    <p><i class="fas fa-phone"></i> <strong>Phone:</strong> 1-800-555-0123</p>
                    <p><i class="fas fa-fax"></i> <strong>Fax:</strong> 1-888-555-0123</p>
                    <p><i class="fas fa-map-marker-alt"></i> <strong>Mail:</strong> CareSuite Privacy Officer<br>123 Healthcare Boulevard, Suite 100<br>San Francisco, CA 94105<br>United States</p>
                </div>

                <h3>HIPAA Privacy Officer</h3>
                <p>For HIPAA-related concerns, you may contact our HIPAA Privacy Officer directly:</p>
                <p><i class="fas fa-user-shield"></i> Jane Doe, JD, CIPP/US<br>HIPAA Privacy Officer<br>Email: hipaa@caresuite.com<br>Phone: 1-800-555-0124</p>

                <h3>Complaints</h3>
                <p>If you believe we have violated your privacy rights, you have the right to file a complaint with us or with the appropriate supervisory authority. We will not retaliate against you for filing a complaint.</p>
                
                <p>To file a complaint with the U.S. Department of Health and Human Services Office for Civil Rights, visit <a href="#" style="color: var(--primary);">www.hhs.gov/ocr</a> or call 1-800-368-1019.</p>

                <div class="highlight-box" style="margin-top: 40px;">
                    <p style="margin-bottom: 0; font-size: 0.9rem;">
                        <i class="fas fa-balance-scale me-2"></i>
                        <strong>Governing Law:</strong> This Privacy Policy shall be governed by and construed in accordance with the laws of the State of California and applicable U.S. federal law, without regard to its conflict of law provisions.
                    </p>
                </div>
            </div>
        </div>
    </section>

    <!-- Footer (minimal) -->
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
                body.classList.replace('light-mode', 'dark-mode');
                darkModeIcon.textContent = 'light_mode';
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