<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Contact Us | CareSuite – Seamless Healthcare Management</title>

    <!-- Bootstrap 5 CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">

    <!-- Google Font -->
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800&family=Poppins:wght@400;500;600;700&display=swap" rel="stylesheet">
    <link href="https://fonts.googleapis.com/icon?family=Material+Icons+Outlined" rel="stylesheet">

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

        .dark-mode {
            --background-color: var(--background-dark);
            --surface-color: var(--surface-dark);
            --text-color: var(--text-dark);
            --text-gray-color: var(--text-gray-dark);
            --border-color: var(--border-dark);
        }

        .light-mode {
            --background-color: var(--background-light);
            --surface-color: var(--surface-light);
            --text-color: var(--text-light);
            --text-gray-color: var(--text-gray-light);
            --border-color: var(--border-light);
        }

        body {
            font-family: 'Inter', sans-serif;
            background-color: var(--background-color);
            color: var(--text-color);
            transition: background-color 0.5s ease, color 0.5s ease;
            line-height: 1.6;
            overflow-x: hidden;
        }

        /* Animation styles */
        .fade-in {
            opacity: 0;
            transform: translateY(20px);
            transition: opacity 0.6s ease, transform 0.6s ease;
        }
        .fade-in.visible { opacity: 1; transform: translateY(0); }
        .slide-in-left {
            opacity: 0;
            transform: translateX(-30px);
            transition: opacity 0.8s ease, transform 0.8s ease;
        }
        .slide-in-left.visible { opacity: 1; transform: translateX(0); }
        .slide-in-right {
            opacity: 0;
            transform: translateX(30px);
            transition: opacity 0.8s ease, transform 0.8s ease;
        }
        .slide-in-right.visible { opacity: 1; transform: translateX(0); }
        .scale-in {
            opacity: 0;
            transform: scale(0.9);
            transition: opacity 0.6s ease, transform 0.6s ease;
        }
        .scale-in.visible { opacity: 1; transform: scale(1); }
        .floating {
            animation: floating 3s ease-in-out infinite;
        }
        @keyframes floating {
            0%, 100% { transform: translateY(0); }
            50% { transform: translateY(-10px); }
        }
        .hover-lift {
            transition: transform 0.3s ease, box-shadow 0.3s ease;
        }
        .hover-lift:hover {
            transform: translateY(-5px);
            box-shadow: 0 10px 25px rgba(0, 0, 0, 0.1) !important;
        }

        /* Modern Header CSS - Exactly matching About page */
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
        .compact-nav { padding: 12px 0; }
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
        .logo:hover { transform: translateY(-1px); }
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
        .desktop-nav {
            display: none;
            align-items: center;
            justify-content: center;
            flex: 1;
            margin: 0 2rem;
        }
        @media (min-width: 1024px) { .desktop-nav { display: flex; } }
        .nav-links { display: flex; gap: 8px; }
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
        .nav-link .material-icons-outlined { font-size: 1.25rem; }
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
        .btn-login:hover { background: var(--surface-color); }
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
        .mobile-menu-btn:hover { background: var(--border-color); }
        @media (min-width: 1024px) { .mobile-menu-btn { display: none; } }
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
        .mobile-menu-overlay.active .mobile-menu-content { transform: translateX(0); }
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
        .mobile-nav-link:hover { background: var(--surface-color); }
        .mobile-nav-link.active {
            color: var(--primary);
            background: rgba(140, 179, 105, 0.1);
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
        @keyframes togglePulse {
            0%, 100% { box-shadow: 0 0 20px rgba(140, 179, 105, 0.5); }
            50% { box-shadow: 0 0 40px rgba(140, 179, 105, 0.8); }
        }
        .dark-mode-toggle:hover { transform: scale(1.1); }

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

        /* Contact Hero Section */
        .contact-hero {
            background: linear-gradient(135deg, #f8fbff 0%, #f0f7ff 100%);
            padding: 100px 0 60px;
            position: relative;
            overflow: hidden;
        }
        .dark-mode .contact-hero {
            background: linear-gradient(135deg, #1a1f2e 0%, #2d3748 100%);
        }
        .contact-hero::before {
            content: '';
            position: absolute;
            top: -50%;
            right: -10%;
            width: 500px;
            height: 500px;
            border-radius: 50%;
            background: rgba(140, 179, 105, 0.05);
            z-index: 0;
        }
        .hero-title {
            font-size: 3rem;
            font-weight: 800;
            line-height: 1.2;
            margin-bottom: 1.5rem;
            color: var(--text-color);
        }
        .hero-subtitle {
            font-size: 1.2rem;
            color: var(--text-gray-color);
            max-width: 600px;
            margin: 1rem auto 0;
        }

        /* Contact Cards */
        .contact-info-card {
            background: var(--surface-color);
            border-radius: 20px;
            padding: 2rem;
            border: 1px solid var(--border-color);
            transition: all 0.3s ease;
        }
        .contact-info-card:hover {
            transform: translateY(-5px);
            box-shadow: 0 20px 40px rgba(0, 0, 0, 0.08);
        }
        .contact-icon {
            width: 56px;
            height: 56px;
            background: var(--primary-light);
            border-radius: 60px;
            display: flex;
            align-items: center;
            justify-content: center;
            color: var(--primary);
            font-size: 1.8rem;
        }
        .contact-form-card {
            background: var(--surface-color);
            border-radius: 20px;
            padding: 2rem;
            border: 1px solid var(--border-color);
            transition: all 0.3s ease;
        }
        .contact-form-card:hover {
            transform: translateY(-5px);
            box-shadow: 0 20px 40px rgba(0, 0, 0, 0.08);
        }
        .form-control {
            background: var(--background-color);
            border: 1px solid var(--border-color);
            padding: 0.85rem 1rem;
            border-radius: 12px;
            transition: all 0.3s ease;
        }
        .form-control:focus {
            border-color: var(--primary);
            box-shadow: 0 0 0 3px var(--primary-light);
            outline: none;
        }
        .btn-send {
            background: var(--primary);
            border: none;
            padding: 0.9rem;
            border-radius: 40px;
            font-weight: 600;
            color: white;
            width: 100%;
            transition: all 0.3s ease;
        }
        .btn-send:hover {
            background: var(--primary-hover);
            transform: translateY(-2px);
        }

        /* FAQ Section */
        .faq-item {
            background: var(--surface-color);
            border: 1px solid var(--border-color);
            border-radius: 16px;
            padding: 1.2rem 1.5rem;
            margin-bottom: 1rem;
            cursor: pointer;
            transition: all 0.3s ease;
        }
        .faq-item:hover {
            background: var(--background-color);
            box-shadow: 0 10px 25px rgba(0, 0, 0, 0.05);
        }
        .quick-card {
            background: linear-gradient(145deg, #EEFBE4, #F8FFF3);
            border-radius: 24px;
            padding: 2rem;
            height: 100%;
            text-align: center;
        }
        .dark-mode .quick-card {
            background: linear-gradient(145deg, #1E293B, #172032);
        }

        /* Elite Footer - Exactly matching About page */
        .elite-footer {
            background: #0f172a;
            color: #94a3b8;
            padding: 100px 0 50px;
            border-top: 1px solid rgba(255, 255, 255, 0.05);
            margin-top: 60px;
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
        .footer-links li { margin-bottom: 10px; }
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
            .footer-grid-elite { grid-template-columns: 1fr; gap: 40px; }
            .footer-bottom-elite { flex-direction: column; text-align: center; }
            .hero-title { font-size: 2.2rem; }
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
        <i class="bi bi-chevron-up"></i>
    </div>

    <!-- Modern Header - Exactly matching About page -->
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
                            <span class="material-icons-outlined">home</span> Home
                        </a>
                        <a href="features.jsp" class="nav-link">
                            <span class="material-icons-outlined">featured_play_list</span> Features
                        </a>
                        <a href="pricing.jsp" class="nav-link">
                            <span class="material-icons-outlined">currency_pound</span> Pricing
                        </a>
                        <a href="About_us.jsp" class="nav-link">
                            <span class="material-icons-outlined">groups</span> About
                        </a>
                        <a href="Contact_us.jsp" class="nav-link active">
                            <span class="material-icons-outlined">contact_support</span> Contact
                        </a>
                    </div>
                </div>

                <div class="nav-actions">
                    <a href="login.jsp" class="btn-login">
                        <span class="material-icons-outlined">login</span> Login
                    </a>
                    <a href="signup.jsp" class="btn-signup">Get Started Free</a>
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
                            <span class="logo-primary">Care</span><span class="logo-secondary">Suite</span>
                        </div>
                    </div>
                    <button class="mobile-menu-close" id="mobileMenuClose">
                        <span class="material-icons-outlined">close</span>
                    </button>
                </div>

                <div class="mobile-nav-links">
                    <a href="index.jsp" class="mobile-nav-link">
                        <span class="material-icons-outlined">home</span> Home
                    </a>
                    <a href="features.jsp" class="mobile-nav-link">
                        <span class="material-icons-outlined">featured_play_list</span> Features
                    </a>
                    <a href="About_us.jsp" class="mobile-nav-link">
                        <span class="material-icons-outlined">groups</span> About
                    </a>
                    <a href="Contact_us.jsp" class="mobile-nav-link active">
                        <span class="material-icons-outlined">contact_support</span> Contact
                    </a>
                    <div class="mobile-menu-divider"></div>
                    <a href="login.jsp" class="mobile-nav-link">
                        <span class="material-icons-outlined">login</span> Login
                    </a>
                    <a href="signup.jsp" class="btn-signup-mobile">Get Started Free</a>
                </div>
            </div>
        </div>
    </header>

    <!-- Contact Hero Section -->
    <section class="contact-hero">
        <div class="container text-center">
            <div class="fade-in">
                <h1 class="hero-title">Contact CareSuite</h1>
                <p class="hero-subtitle">We're here to help you deliver better care without complexity. Our team is ready to assist you.</p>
            </div>
        </div>
    </section>

    <!-- Main Contact Section -->
    <section class="py-5">
        <div class="container">
            <div class="row g-5">
                <!-- Left: Contact Info -->
                <div class="col-lg-6">
                    <div class="mb-4 fade-in">
                        <h2 class="fw-bold display-6">Get in touch</h2>
                        <p class="text-muted fs-5">Our friendly team would love to hear from you</p>
                    </div>
                    <div class="contact-info-card mb-4 fade-in">
                        <div class="d-flex gap-4 align-items-start mb-4">
                            <div class="contact-icon"><i class="bi bi-envelope-fill"></i></div>
                            <div><h5 class="fw-semibold mb-1">Email</h5><p class="mb-0">support@caresuite.com</p></div>
                        </div>
                        <div class="d-flex gap-4 align-items-start mb-4">
                            <div class="contact-icon"><i class="bi bi-telephone-fill"></i></div>
                            <div><h5 class="fw-semibold mb-1">Phone</h5><p class="mb-0">+1 (555) 123-4567</p></div>
                        </div>
                        <div class="d-flex gap-4 align-items-start">
                            <div class="contact-icon"><i class="bi bi-chat-dots-fill"></i></div>
                            <div><h5 class="fw-semibold mb-1">Live chat</h5><p class="mb-0">Available 9AM–6PM EST</p></div>
                        </div>
                    </div>
                    <div class="fade-in">
                        <h4 class="fw-semibold mb-3">Connect on socials</h4>
                        <div class="d-flex gap-3">
                            <a href="#" class="text-decoration-none fs-2" style="color: #1877F2;"><i class="fab fa-facebook"></i></a>
                            <a href="#" class="text-decoration-none fs-2" style="color: #1DA1F2;"><i class="fab fa-twitter"></i></a>
                            <a href="#" class="text-decoration-none fs-2" style="color: #0A66C2;"><i class="fab fa-linkedin"></i></a>
                            <a href="#" class="text-decoration-none fs-2" style="color: #E4405F;"><i class="fab fa-instagram"></i></a>
                        </div>
                    </div>
                </div>

                <!-- Right: Contact Form with Web3Forms -->
                <div class="col-lg-6">
                    <div class="contact-form-card fade-in">
                        <h3 class="h4 fw-bold mb-4 text-center">Send us a message</h3>
                        <form action="https://api.web3forms.com/submit" method="POST" id="contactForm">
                            <input type="hidden" name="access_key" value="a3c01cc8-f34b-4f20-af64-09f62dcc01e5">
                            <input type="hidden" name="redirect" value="https://caresuite.com/contact-success">
                            <input type="checkbox" name="botcheck" style="display: none;">
                            
                            <div class="mb-3">
                                <label class="form-label fw-medium">Full name</label>
                                <input type="text" class="form-control" name="name" placeholder="John Doe" required>
                            </div>
                            <div class="mb-3">
                                <label class="form-label fw-medium">Email address</label>
                                <input type="email" class="form-control" name="email" placeholder="hello@caresuite.com" required>
                            </div>
                            <div class="mb-3">
                                <label class="form-label fw-medium">Subject</label>
                                <input type="text" class="form-control" name="subject" placeholder="What is this regarding?" required>
                            </div>
                            <div class="mb-3">
                                <label class="form-label fw-medium">Message</label>
                                <textarea class="form-control" name="message" rows="4" placeholder="Tell us how we can help..." required></textarea>
                            </div>
                            <div class="mb-4 form-check">
                                <input type="checkbox" class="form-check-input" id="privacyPolicy" required>
                                <label class="form-check-label text-muted">I agree to the <a href="#" class="text-primary">privacy policy</a></label>
                            </div>
                            <button type="submit" class="btn-send" id="submitBtn">Send Message <i class="bi bi-arrow-right ms-2"></i></button>
                        </form>
                        <div id="formSuccess" class="alert alert-success mt-4" style="display: none;">
                            <i class="bi bi-check-circle-fill me-2"></i> Thank you! We'll get back to you soon.
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </section>

    <!-- FAQ & Quick Question -->
    <section class="py-5">
        <div class="container">
            <div class="row g-5 align-items-stretch">
                <div class="col-lg-6">
                    <div class="mb-4 fade-in">
                        <span class="badge bg-primary bg-opacity-10 text-primary px-3 py-2 rounded-pill">FAQs</span>
                        <h2 class="fw-bold mt-3">Frequently asked questions</h2>
                    </div>
                    <div class="faq-list">
                        <div class="faq-item fade-in">
                            <div class="d-flex justify-content-between align-items-center">
                                <span class="fw-semibold">What is medical software, and how is it used?</span>
                                <i class="bi bi-plus-lg faq-icon"></i>
                            </div>
                        </div>
                        <div class="faq-item fade-in">
                            <div class="d-flex justify-content-between align-items-center">
                                <span class="fw-semibold">Is CareSuite HIPAA / GDPR compliant?</span>
                                <i class="bi bi-plus-lg faq-icon"></i>
                            </div>
                        </div>
                        <div class="faq-item fade-in">
                            <div class="d-flex justify-content-between align-items-center">
                                <span class="fw-semibold">Can it integrate with existing hospital systems?</span>
                                <i class="bi bi-plus-lg faq-icon"></i>
                            </div>
                        </div>
                        <div class="faq-item fade-in">
                            <div class="d-flex justify-content-between align-items-center">
                                <span class="fw-semibold">How secure is patient data in the platform?</span>
                                <i class="bi bi-plus-lg faq-icon"></i>
                            </div>
                        </div>
                    </div>
                </div>
                <div class="col-lg-6">
                    <div class="quick-card fade-in d-flex flex-column justify-content-center h-100">
                        <i class="bi bi-chat-right-quote-fill fs-1 text-primary mb-3"></i>
                        <h3 class="fw-bold">Any quick question?</h3>
                        <p class="mb-4 text-muted">You can ask anything you want to know — we reply fast.</p>
                        <div class="d-flex gap-2" style="max-width: 350px; margin: 0 auto;">
                            <input type="text" id="quickInput" class="form-control rounded-pill" placeholder="Ask something...">
                            <button class="btn btn-primary rounded-pill px-4" id="quickAskBtn">Ask →</button>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </section>

    <!-- Elite Footer - Exactly matching About page -->
    <footer class="elite-footer">
        <div class="container">
            <div class="footer-grid-elite">
                <div class="footer-col-main">
                    <div class="logo d-flex align-items-center mb-4">
                        <img src="data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 100 100'%3E%3Ccircle cx='50' cy='50' r='45' fill='%238CB369'/%3E%3Ctext x='50' y='67' font-size='44' text-anchor='middle' fill='white' font-weight='bold'%3ECS%3C/text%3E%3C/svg%3E" alt="CareSuite Logo" style="height: 45px; width: auto;">
                        <span class="ms-3 fs-3 fw-bold text-white">Care<span style="color:#8CB369">Suite</span></span>
                    </div>
                    <p style="max-width: 300px;">Redefining the digital heartbeat of modern medical institutions through unified intelligence.</p>
                    <div class="d-flex gap-3 mt-4">
                        <a href="#" class="social-icon"><i class="fab fa-twitter"></i></a>
                        <a href="#" class="social-icon"><i class="fab fa-linkedin-in"></i></a>
                        <a href="#" class="social-icon"><i class="fab fa-facebook-f"></i></a>
                        <a href="#" class="social-icon"><i class="fab fa-instagram"></i></a>
                    </div>
                </div>

                <div>
                    <h4 class="text-white fw-semibold mb-4">Quick Links</h4>
                    <ul class="footer-links">
                        <li><a href="index.jsp"><i class="fas fa-chevron-right"></i>Home</a></li>
                        <li><a href="features.jsp"><i class="fas fa-chevron-right"></i>Features</a></li>
                        <li><a href="pricing.jsp"><i class="fas fa-chevron-right"></i>Pricing</a></li>
                        <li><a href="About_us.jsp"><i class="fas fa-chevron-right"></i>About Us</a></li>
                        <li><a href="Contact_us.jsp"><i class="fas fa-chevron-right"></i>Contact</a></li>
                    </ul>
                </div>

                <div>
                    <h4 class="text-white fw-semibold mb-4">Platform</h4>
                    <ul class="footer-links">
                        <li><a href="EMR.jsp"><i class="fas fa-chevron-right"></i>EMR Engine</a></li>
                        <li><a href="Lab.jsp"><i class="fas fa-chevron-right"></i>Lab Connect</a></li>
                        <li><a href="Pharmacy.jsp"><i class="fas fa-chevron-right"></i>Pharmacy Management</a></li>
                        <li><a href="Analytics.jsp"><i class="fas fa-chevron-right"></i>Analytics & Reports</a></li>
                    </ul>
                </div>

                <div>
                    <h4 class="text-white fw-semibold mb-4">Legal & Policies</h4>
                    <ul class="footer-links">
                        <li><a href="privacy-policy.jsp"><i class="fas fa-shield-alt"></i>Privacy Policy</a></li>
                        <li><a href="terms-of-use.jsp"><i class="fas fa-file-contract"></i>Terms of Use</a></li>
                        <li><a href="disclaimer.jsp"><i class="fas fa-exclamation-triangle"></i>Disclaimer</a></li>
                        <li><a href="cookie-policy.jsp"><i class="fas fa-cookie-bite"></i>Cookie Policy</a></li>
                        <li><a href="hipaa-compliance.jsp"><i class="fas fa-lock"></i>HIPAA Compliance</a></li>
                    </ul>
                </div>
            </div>

            <div class="footer-bottom-elite">
                <div class="copyright-info">
                    <span>© 2023-2025 CareSuite Inc. All rights reserved.</span>
                    <span class="mx-2">|</span>
                    <span>HIPAA Compliant & HITRUST Certified</span>
                </div>
            </div>
        </div>
    </footer>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>

    <script>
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
        if (mobileMenuOverlay) {
            mobileMenuOverlay.addEventListener('click', (e) => {
                if (e.target === mobileMenuOverlay) {
                    mobileMenuOverlay.classList.remove('active');
                    document.body.style.overflow = '';
                }
            });
        }

        // Header scroll effect
        const compactNav = document.querySelector('.compact-nav');
        window.addEventListener('scroll', () => {
            if (window.scrollY > 20) {
                compactNav.classList.add('scrolled');
            } else {
                compactNav.classList.remove('scrolled');
            }
        });

        // Scroll progress indicator
        window.addEventListener('scroll', () => {
            const winScroll = document.body.scrollTop || document.documentElement.scrollTop;
            const height = document.documentElement.scrollHeight - document.documentElement.clientHeight;
            const scrolled = (winScroll / height) * 100;
            document.querySelector('.scroll-progress').style.width = scrolled + '%';
            
            const backToTop = document.getElementById('backToTop');
            if (window.pageYOffset > 300) {
                backToTop.classList.add('show');
            } else {
                backToTop.classList.remove('show');
            }
        });

        // Back to top functionality
        document.getElementById('backToTop').addEventListener('click', () => {
            window.scrollTo({ top: 0, behavior: 'smooth' });
        });

        // Intersection Observer for animations
        const observerOptions = { threshold: 0.1, rootMargin: '0px 0px -50px 0px' };
        const observer = new IntersectionObserver((entries) => {
            entries.forEach(entry => { if (entry.isIntersecting) entry.target.classList.add('visible'); });
        }, observerOptions);
        document.querySelectorAll('.fade-in, .slide-in-left, .slide-in-right, .scale-in').forEach(el => observer.observe(el));

        // FAQ Toggle with answers
        document.querySelectorAll('.faq-item').forEach(item => {
            item.addEventListener('click', () => {
                const icon = item.querySelector('.faq-icon');
                let answer = item.querySelector('.faq-answer');
                if (!answer) {
                    const qText = item.querySelector('.fw-semibold')?.innerText || '';
                    let ans = '';
                    if (qText.includes('medical software')) ans = 'Medical software digitizes patient records, appointments, billing, and clinical workflows, improving efficiency and accuracy.';
                    else if (qText.includes('HIPAA')) ans = 'Yes, CareSuite is fully HIPAA and GDPR certified with end-to-end encryption and audit logs.';
                    else if (qText.includes('integrate')) ans = 'Absolutely — we offer robust APIs and HL7/FHIR interfaces to connect with existing EHR/HIS.';
                    else ans = 'Patient data is protected with AES-256 encryption, RBAC, and regular third-party audits.';
                    answer = document.createElement('div');
                    answer.className = 'faq-answer mt-2 pt-2 text-muted';
                    answer.innerText = ans;
                    item.appendChild(answer);
                }
                if (answer.style.display === 'none' || !answer.style.display) {
                    answer.style.display = 'block';
                    icon.classList.remove('bi-plus-lg');
                    icon.classList.add('bi-dash-lg');
                } else {
                    answer.style.display = 'none';
                    icon.classList.remove('bi-dash-lg');
                    icon.classList.add('bi-plus-lg');
                }
            });
            const initDiv = document.createElement('div');
            initDiv.className = 'faq-answer mt-2 pt-2 text-muted';
            initDiv.style.display = 'none';
            item.appendChild(initDiv);
        });

        // Quick Question
        document.getElementById('quickAskBtn')?.addEventListener('click', () => {
            const val = document.getElementById('quickInput').value.trim();
            if (val) alert(`✅ Thanks! We'll answer: "${val}" within 24 hours.`);
            else alert('Please type your question.');
        });

        // Form submission with loading and success
        const form = document.getElementById('contactForm');
        const submitBtn = document.getElementById('submitBtn');
        const successDiv = document.getElementById('formSuccess');
        
        if (form) {
            form.addEventListener('submit', async (e) => {
                e.preventDefault();
                submitBtn.innerHTML = '<i class="bi bi-hourglass-split me-2"></i>Sending...';
                submitBtn.disabled = true;
                
                const formData = new FormData(form);
                try {
                    const response = await fetch('https://api.web3forms.com/submit', { method: 'POST', body: formData });
                    const result = await response.json();
                    if (result.success) {
                        successDiv.style.display = 'block';
                        form.reset();
                        setTimeout(() => { successDiv.style.display = 'none'; }, 5000);
                    } else {
                        alert('Something went wrong. Please try again.');
                    }
                } catch (error) {
                    alert('Network error. Please check your connection.');
                } finally {
                    submitBtn.innerHTML = 'Send Message <i class="bi bi-arrow-right ms-2"></i>';
                    submitBtn.disabled = false;
                }
            });
        }
    </script>
</body>
</html>