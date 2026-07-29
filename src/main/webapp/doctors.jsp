<!DOCTYPE html>
<html lang="en">

<head>
    <meta charset="utf-8" />
    <meta content="width=device-width, initial-scale=1.0" name="viewport" />
    <title>CareSuite Elite - The Ultimate Digital Healthcare Ecosystem</title>

    <!-- Premium Fonts & Icons -->
    <link
        href="https://fonts.googleapis.com/css2?family=Outfit:wght@300;400;500;600;700;800;900&family=Plus+Jakarta+Sans:wght@300;400;500;600;700;800&display=swap"
        rel="stylesheet" />
    <link href="https://fonts.googleapis.com/icon?family=Material+Icons" rel="stylesheet" />

    <!-- Animation & Interaction Libraries -->
    <link href="https://unpkg.com/aos@2.3.1/dist/aos.css" rel="stylesheet">
    <script src="https://cdnjs.cloudflare.com/ajax/libs/gsap/3.12.2/gsap.min.js"></script>
    <script src="https://cdnjs.cloudflare.com/ajax/libs/gsap/3.12.2/ScrollTrigger.min.js"></script>
    <script src="https://cdnjs.cloudflare.com/ajax/libs/gsap/3.12.2/TextPlugin.min.js"></script>
    <script src="https://cdnjs.cloudflare.com/ajax/libs/gsap/3.12.2/EasePack.min.js"></script>

    <style>
        /* --- CORE DESIGN SYSTEM --- */
        :root {
            --primary: #558B2F;
            --primary-700: #33691E;
            --primary-100: #DCEDC8;
            --accent: #2196F3;
            --accent-dark: #1565C0;
            --dark: #0F172A;
            --dark-800: #1E293B;
            --dark-900: #020617;
            --light: #F8FAFC;
            --white: #FFFFFF;
            --glass: rgba(255, 255, 255, 0.75);
            --glass-dark: rgba(15, 23, 42, 0.8);
            --shadow-sm: 0 4px 6px -1px rgb(0 0 0 / 0.1);
            --shadow-md: 0 10px 15px -3px rgb(0 0 0 / 0.1);
            --shadow-lg: 0 20px 25px -5px rgb(0 0 0 / 0.1);
            --shadow-premium: 0 25px 50px -12px rgba(0, 0, 0, 0.15);
            --transition: all 0.5s cubic-bezier(0.16, 1, 0.3, 1);
            --gradient-primary: linear-gradient(135deg, #558B2F 0%, #33691E 100%);
            --gradient-surface: linear-gradient(180deg, #FFFFFF 0%, #F8FAFC 100%);
            --header-height: 90px;
        }

        /* --- GLOBAL RESET --- */
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
            cursor: none;
            /* Custom interaction system */
        }

        body {
            font-family: 'Plus Jakarta Sans', sans-serif;
            background-color: var(--white);
            color: var(--dark);
            overflow-x: hidden;
            line-height: 1.6;
            -webkit-font-smoothing: antialiased;
        }

        /* --- CUSTOM CURSOR SYSTEM --- */
        #cursor {
            width: 8px;
            height: 8px;
            background: var(--primary);
            border-radius: 50%;
            position: fixed;
            pointer-events: none;
            z-index: 99999;
            transition: transform 0.1s;
        }

        #cursor-ring {
            width: 40px;
            height: 40px;
            border: 1.5px solid var(--primary);
            border-radius: 50%;
            position: fixed;
            pointer-events: none;
            z-index: 99998;
            transition: transform 0.2s cubic-bezier(0.175, 0.885, 0.32, 1.275);
        }

        .cursor-active #cursor-ring {
            transform: scale(2);
            background: rgba(85, 139, 47, 0.1);
            border-color: var(--primary);
        }

        /* --- UTILITY CLASSES --- */
        .container {
            max-width: 1400px;
            margin: 0 auto;
            padding: 0 2rem;
        }

        .section-padding {
            padding: 120px 0;
        }

        .text-gradient {
            background: linear-gradient(90deg, var(--primary), var(--accent));
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
        }

        .btn {
            display: inline-flex;
            align-items: center;
            padding: 1rem 2.5rem;
            border-radius: 100px;
            font-weight: 700;
            text-decoration: none;
            transition: var(--transition);
            border: none;
            gap: 0.75rem;
            font-size: 1rem;
            letter-spacing: 0.5px;
        }

        .btn-primary {
            background: var(--gradient-primary);
            color: var(--white);
            box-shadow: 0 15px 30px rgba(85, 139, 47, 0.3);
        }

        .btn-primary:hover {
            transform: translateY(-5px) scale(1.02);
            box-shadow: 0 20px 40px rgba(85, 139, 47, 0.4);
        }

        .btn-outline {
            border: 2px solid var(--primary);
            color: var(--primary);
            background: transparent;
        }

        .btn-outline:hover {
            background: var(--primary);
            color: var(--white);
        }

        /* --- MOUSE TRACKING BACKGROUND --- */
        .glow-bg {
            position: fixed;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            pointer-events: none;
            z-index: -1;
            background: radial-gradient(circle at var(--mouse-x, 50%) var(--mouse-y, 50%), rgba(85, 139, 47, 0.08) 0%, transparent 40%);
        }

        /* --- NAVIGATION --- */
        nav {
            height: var(--header-height);
            width: 100%;
            position: fixed;
            top: 0;
            z-index: 1000;
            transition: var(--transition);
            display: flex;
            align-items: center;
        }

        nav.scrolled {
            height: 70px;
            background: var(--glass);
            backdrop-filter: blur(20px);
            box-shadow: var(--shadow-md);
        }

        .nav-content {
            display: flex;
            justify-content: space-between;
            align-items: center;
            width: 100%;
        }

        .logo {
            font-family: 'Outfit', sans-serif;
            font-size: 1.8rem;
            font-weight: 900;
            color: var(--dark);
            display: flex;
            align-items: center;
            gap: 12px;
        }

        .logo-symbol {
            width: 45px;
            height: 45px;
            background: var(--gradient-primary);
            border-radius: 14px;
            display: flex;
            align-items: center;
            justify-content: center;
            color: white;
            box-shadow: 0 8px 16px rgba(85, 139, 47, 0.3);
        }

        /* --- HERO SECTION --- */
        .hero {
            min-height: 100vh;
            padding-top: var(--header-height);
            display: flex;
            align-items: center;
            position: relative;
            background: var(--gradient-surface);
            overflow: hidden;
        }

        .hero-grid {
            display: grid;
            grid-template-columns: 1.2fr 1fr;
            gap: 4rem;
            align-items: center;
        }

        .hero-content h1 {
            font-family: 'Outfit', sans-serif;
            font-size: 5.5rem;
            line-height: 1;
            font-weight: 900;
            margin-bottom: 2rem;
            letter-spacing: -3px;
        }

        .hero-content p {
            font-size: 1.35rem;
            color: var(--dark-800);
            margin-bottom: 3.5rem;
            max-width: 600px;
            opacity: 0.8;
        }

        .hero-image-scene {
            position: relative;
            transform-style: preserve-3d;
            perspective: 1200px;
        }

        .hero-main-img {
            width: 100%;
            border-radius: 40px;
            box-shadow: var(--shadow-premium);
            transition: transform 0.2s cubic-bezier(0.2, 0, 0.2, 1);
        }

        .hero-floating-card {
            position: absolute;
            background: var(--glass);
            backdrop-filter: blur(12px);
            padding: 1.5rem;
            border-radius: 20px;
            box-shadow: var(--shadow-lg);
            z-index: 2;
            border: 1px solid rgba(255, 255, 255, 0.4);
        }

        /* --- TRUST MARQUEE --- */
        .marquee-section {
            background: var(--dark-900);
            padding: 40px 0;
            overflow: hidden;
        }

        .marquee-track {
            display: flex;
            gap: 100px;
            animation: marquee 30s linear infinite;
            width: max-content;
        }

        @keyframes marquee {
            0% {
                transform: translateX(0);
            }

            100% {
                transform: translateX(-50%);
            }
        }

        .marquee-item {
            color: var(--white);
            font-size: 1.8rem;
            font-weight: 800;
            opacity: 0.6;
            display: flex;
            align-items: center;
            gap: 10px;
        }

        /* --- BENTO STATISTICS --- */
        .stats {
            background: white;
        }

        .bento-grid {
            display: grid;
            grid-template-columns: repeat(4, 1fr);
            grid-auto-rows: 300px;
            gap: 2rem;
        }

        .bento-card {
            background: var(--light);
            border-radius: 32px;
            padding: 3rem;
            display: flex;
            flex-direction: column;
            justify-content: space-between;
            transition: var(--transition);
            border: 1px solid rgba(15, 23, 42, 0.05);
            position: relative;
            overflow: hidden;
        }

        .bento-card:hover {
            transform: translateY(-12px);
            background: white;
            box-shadow: var(--shadow-premium);
            border-color: var(--primary-100);
        }

        .bento-card h2 {
            font-size: 4rem;
            font-weight: 900;
            color: var(--primary);
        }

        .bento-card p {
            font-weight: 700;
            color: var(--dark-800);
        }

        .bento-card i {
            font-size: 4.5rem;
            color: var(--primary);
            opacity: 0.1;
            position: absolute;
            right: -10px;
            bottom: -10px;
        }

        .major-card {
            grid-column: span 2;
            background: var(--dark);
            color: white;
        }

        .major-card h2 {
            color: white;
        }

        .major-card p {
            color: rgba(255, 255, 255, 0.7);
        }

        /* --- HORIZONTAL FEATURES (GSAP) --- */
        .horizontal-section {
            height: 100vh;
            overflow: hidden;
            background: var(--dark-900);
        }

        .horizontal-track {
            display: flex;
            height: 100%;
            width: 400vw;
        }

        .horizontal-slide {
            width: 100vw;
            height: 100%;
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 8rem;
            color: white;
        }

        .slide-content {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 6rem;
            align-items: center;
            max-width: 1200px;
        }

        .slide-text h2 {
            font-size: 4.5rem;
            font-weight: 900;
            margin-bottom: 2rem;
        }

        .slide-img {
            width: 100%;
            border-radius: 40px;
            box-shadow: 0 40px 80px rgba(0, 0, 0, 0.5);
        }

        /* --- SERVICES GRID --- */
        .services {
            background: var(--light);
        }

        .services-grid {
            display: grid;
            grid-template-columns: repeat(3, 1fr);
            gap: 2.5rem;
        }

        .service-card {
            padding: 3.5rem;
            background: white;
            border-radius: 30px;
            transition: var(--transition);
            box-shadow: var(--shadow-sm);
        }

        .service-card:hover {
            box-shadow: var(--shadow-lg);
            transform: translateY(-10px);
        }

        .service-icon {
            width: 80px;
            height: 80px;
            background: var(--primary-100);
            border-radius: 20px;
            display: flex;
            align-items: center;
            justify-content: center;
            color: var(--primary);
            margin-bottom: 2rem;
        }

        .service-icon i {
            font-size: 2.5rem;
        }

        /* --- TESTIMONIALS SLIDER --- */
        .testimonials {
            background: white;
            position: relative;
        }

        .testi-track {
            display: flex;
            gap: 2rem;
            padding: 4rem 0;
            overflow: visible;
        }

        .testi-card {
            min-width: 450px;
            padding: 3rem;
            background: var(--light);
            border-radius: 30px;
            position: relative;
        }

        .testi-profile {
            display: flex;
            align-items: center;
            gap: 1rem;
            margin-bottom: 1.5rem;
        }

        .testi-avatar {
            width: 60px;
            height: 60px;
            background: var(--primary);
            border-radius: 50%;
        }

        /* --- PRICING --- */
        .pricing-grid {
            display: grid;
            grid-template-columns: repeat(3, 1fr);
            gap: 2.5rem;
            margin-top: 4rem;
        }

        .price-card {
            padding: 4rem 3rem;
            background: white;
            border-radius: 40px;
            border: 2px solid transparent;
            transition: var(--transition);
            text-align: center;
        }

        .price-card.featured {
            border-color: var(--primary);
            transform: scale(1.05);
            background: var(--dark);
            color: white;
        }

        .price h3 {
            font-size: 4rem;
            font-weight: 900;
            margin: 1.5rem 0;
        }

        /* --- FAQ ACCORDION --- */
        .faq {
            background: var(--light);
        }

        .accordion-item {
            background: white;
            border-radius: 20px;
            padding: 1.5rem 2rem;
            margin-bottom: 1rem;
            cursor: pointer;
            transition: var(--transition);
        }

        .faq-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
        }

        .faq-content {
            max-height: 0;
            overflow: hidden;
            transition: var(--transition);
            opacity: 0;
        }

        .accordion-item.active .faq-content {
            max-height: 200px;
            margin-top: 1rem;
            opacity: 1;
        }

        /* --- CONTACT FORM --- */
        .contact {
            background: white;
        }

        .contact-grid {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 6rem;
        }

        .form-group {
            margin-bottom: 2rem;
        }

        .form-control {
            width: 100%;
            padding: 1.25rem 2rem;
            background: var(--light);
            border: 2px solid transparent;
            border-radius: 20px;
            font-family: inherit;
            font-size: 1rem;
            transition: var(--transition);
        }

        .form-control:focus {
            outline: none;
            border-color: var(--primary);
            background: white;
        }

        /* --- FOOTER --- */
        footer {
            background: var(--dark-900);
            color: white;
            padding: 120px 0 60px;
        }

        .footer-grid {
            display: grid;
            grid-template-columns: 2fr repeat(3, 1fr);
            gap: 4rem;
            margin-bottom: 80px;
        }

        .footer-logo {
            font-size: 2.5rem;
            font-weight: 900;
            margin-bottom: 1.5rem;
        }

        .footer-links h4 {
            margin-bottom: 2rem;
            font-size: 1.25rem;
            font-weight: 800;
        }

        .footer-links ul {
            list-style: none;
        }

        .footer-links ul li {
            margin-bottom: 1rem;
            opacity: 0.6;
            transition: 0.3s;
        }

        .footer-links ul li:hover {
            opacity: 1;
            transform: translateX(5px);
        }

        /* --- RESPONSIVE --- */
        @media (max-width: 1200px) {
            .hero-content h1 {
                font-size: 4rem;
            }

            .bento-grid {
                grid-template-columns: repeat(2, 1fr);
            }

            .services-grid,
            .pricing-grid {
                grid-template-columns: repeat(2, 1fr);
            }
        }

        @media (max-width: 768px) {
            .hero-grid {
                grid-template-columns: 1fr;
                text-align: center;
            }

            .hero-content h1 {
                font-size: 3.5rem;
            }

            .hero-image-scene {
                display: none;
            }

            .bento-grid,
            .services-grid,
            .pricing-grid,
            .contact-grid {
                grid-template-columns: 1fr;
            }

            .footer-grid {
                grid-template-columns: 1fr;
            }
        }
    </style>
</head>

<body>

    <!-- Custom Interaction System -->
    <div id="cursor"></div>
    <div id="cursor-ring"></div>
    <div class="glow-bg"></div>

    <!-- Navigation -->
    <nav id="navbar">
        <div class="container nav-content">
            <div class="logo">
                <div class="">
                     <img src="uploads/logo.png" alt="CareSuite Logo" style="width: 40px; height: 40px; object-fit: contain;border-radius: 50%;">
                </div>
                CareSuite<span style="color: var(--primary);">Elite</span>
            </div>
            <div class="nav-links">
                <a href="doctorDashboard.jsp" class="btn btn-primary">
                    <span class="material-icons">calendar_month</span> My Dashboard
                </a>
            </div>
        </div>
    </nav>

    <!-- Hero Section -->
    <section class="hero" id="home">
        <div class="container">
            <div class="hero-grid">
                <div class="hero-content" data-aos="fade-right">
                    <span
                        style="font-weight: 900; color: var(--primary); letter-spacing: 5px; text-transform: uppercase;">Next-Gen
                        Physician Hub</span>
                    <h1>Perfecting the <br><span class="text-gradient">Clinical Pulse.</span></h1>
                    <p>Experience a clinical operating system where data moves as fast as you do. Minimalist design,
                        maximum diagnostic output.</p>
                    <div class="hero-actions">
                        <a href="doctorDashboard.jsp" class="btn btn-primary">Enter Dashboard</a>
                        
                    </div>
                </div>
                <div class="hero-image-scene" data-aos="zoom-in" data-aos-delay="300">
                    <div class="hero-floating-card" style="top: 10%; right: -5%;" data-depth="0.2">
                        <div style="display: flex; align-items: center; gap: 15px;">
                            <span class="material-icons" style="color: var(--primary);">emergency</span>
                            <div>
                                <p style="font-weight: 800; font-size: 0.9rem;">Urgent Patient</p>
                                <p style="font-size: 0.7rem; opacity: 0.6;">Room 302 - Stable</p>
                            </div>
                        </div>
                    </div>
                    <div class="hero-floating-card" style="bottom: 15%; left: -10%;" data-depth="0.4">
                        <p style="font-weight: 800; color: var(--accent);">99.2% Accuracy</p>
                        <p style="font-size: 0.7rem;">Diagnosis Engine v4.0</p>
                    </div>
                    <img src="uploads/d11.png" class="hero-main-img" id="heroImg" alt="Main Interface">
                </div>
            </div>
        </div>
    </section>

    <!-- Marquee Partners -->
    <section class="marquee-section">
        <div class="marquee-track">
            <div class="marquee-item"><span class="material-icons">change_history</span> NCPL HEALTH</div>
            <div class="marquee-item"><span class="material-icons">architecture</span> VD CAPITAL</div>
            <div class="marquee-item"><span class="material-icons">bolt</span> STARTUP FUEL</div>
            <div class="marquee-item">GODADDY PRO</div>
            <div class="marquee-item"><span class="material-icons">school</span> QUEEN'S UNIVERSITY</div>
            <div class="marquee-item"><span class="material-icons">language</span> GLOBAL MED</div>
            <!-- Duplicate for infinite effect -->
            <div class="marquee-item"><span class="material-icons">change_history</span> NCPL HEALTH</div>
            <div class="marquee-item"><span class="material-icons">architecture</span> VD CAPITAL</div>
            <div class="marquee-item"><span class="material-icons">bolt</span> STARTUP FUEL</div>
            <div class="marquee-item">GODADDY PRO</div>
        </div>
    </section>

    <!-- Stats Section -->
    <section class="stats section-padding">
        <div class="container">
            <div class="bento-grid">
                <div class="bento-card major-card" data-aos="fade-up">
                    <div>
                        <p>NETWORK CAPACITY</p>
                        <h2>50M+</h2>
                        <p>Daily patient transactions processed securely across 4 continents.</p>
                    </div>
                    <i class="material-icons">public</i>
                </div>
                <div class="bento-card" data-aos="fade-up" data-aos-delay="100">
                    <div>
                        <p>ACCURACY</p>
                        <h2>4.9X</h2>
                    </div>
                    <p>Faster diagnosis with Smart Assist.</p>
                </div>
                <div class="bento-card" data-aos="fade-up" data-aos-delay="200">
                    <div>
                        <p>PHYSICIAN RATING</p>
                        <h2>4.95</h2>
                    </div>
                    <p>Average satisfaction score.</p>
                </div>
                <div class="bento-card" data-aos="fade-up" data-aos-delay="300">
                    <div>
                        <p>WAIT TIME</p>
                        <h2>-62%</h2>
                    </div>
                    <p>Reduction in clinic friction.</p>
                </div>
                <div class="bento-card major-card" style="background: var(--primary);" data-aos="fade-up"
                    data-aos-delay="400">
                    <div>
                        <p>SECURITY LEVEL</p>
                        <h2>QS-0</h2>
                        <p>Quantum-secure encryption standard applied to all patient archives.</p>
                    </div>
                    <i class="material-icons" style="opacity: 0.2;">security</i>
                </div>
            </div>
        </div>
    </section>

    <!-- Horizontal Features Section -->
    <div class="scroll-wrap">
        <div class="horizontal-section">
            <div class="horizontal-track">
                <!-- Slide 1 -->
                <div class="horizontal-slide">
                    <div class="slide-content">
                        <div class="slide-text">
                            <h2>Smart<br>Diagnostics</h2>
                            <p>Integrated AI modules analyze symptoms in real-time, cross-referencing global medical
                                databases for precision matching.</p>
                        </div>
                        <img src="uploads/d2.png" class="slide-img" alt="">
                    </div>
                </div>
                <!-- Slide 2 -->
                <div class="horizontal-slide" style="background-color: #0c0e12;">
                    <div class="slide-content">
                        <img src="uploads/d3.png" class="slide-img" alt="">
                        <div class="slide-text">
                            <h2>Zero-Knowledge<br>Vault</h2>
                            <p>End-to-end clinical encryption. We build the architecture, but you hold the only keys to
                                patient data.</p>
                        </div>
                    </div>
                </div>
                <!-- Slide 3 -->
                <div class="horizontal-slide" style="background-color: var(--primary-700);">
                    <div class="slide-content">
                        <div class="slide-text">
                            <h2>Seamless<br>Tele-Flow</h2>
                            <p>Toggle between in-patient care and remote consultations without breaking your workflow
                                chain.</p>
                        </div>
                        <img src="uploads/d11.png" class="slide-img" alt="">
                    </div>
                </div>
            </div>
        </div>
    </div>

    <!-- Services Section -->
    <section class="services section-padding" id="services">
        <div class="container">
            <div class="section-header" style="text-align: center; margin-bottom: 6rem;">
                <h2 style="font-size: 3.5rem; font-weight: 900;">Elite Feature Stack</h2>
            </div>
            <div class="services-grid">
                <div class="service-card" data-aos="fade-up">
                    <div class="service-icon"><span class="material-icons">history_edu</span></div>
                    <h3>E-Record Mastering</h3>
                    <p>Automated history ingestion from legacy systems with intelligent OCR conversion.</p>
                </div>
                <div class="service-card" data-aos="fade-up" data-aos-delay="100">
                    <div class="service-icon"><span class="material-icons">medication</span></div>
                    <h3>Smart Rx</h3>
                    <p>Automatic interaction checking for prescriptions against patient history.</p>
                </div>
                <div class="service-card" data-aos="fade-up" data-aos-delay="200">
                    <div class="service-icon"><span class="material-icons">insights</span></div>
                    <h3>Predictive Analytics</h3>
                    <p>Identify patient health trends before they become critical issues.</p>
                </div>
                <div class="service-card" data-aos="fade-up" data-aos-delay="300">
                    <div class="service-icon"><span class="material-icons">biotech</span></div>
                    <h3>Lab Integration</h3>
                    <p>Direct lab results routing into patient charts with auto-threshold alerts.</p>
                </div>
                <div class="service-card" data-aos="fade-up" data-aos-delay="400">
                    <div class="service-icon"><span class="material-icons">hub</span></div>
                    <h3>Workflow Hub</h3>
                    <p>Collaborate with specialists across organizations in a unified virtual room.</p>
                </div>
                <div class="service-card" data-aos="fade-up" data-aos-delay="500">
                    <div class="service-icon"><span class="material-icons">payments</span></div>
                    <h3>Smart Billing</h3>
                    <p>Zero-documentation billing that syncs directly from consultation minutes.</p>
                </div>
            </div>
        </div>
    </section>

    <!-- Pricing Section -->
    <section class="pricing section-padding">
        <div class="container">
            <div class="section-header" style="text-align: center;">
                <h2 style="font-size: 4rem; font-weight: 900;">Enterprise Access</h2>
            </div>
            <div class="pricing-grid">
                <div class="price-card" data-aos="fade-right">
                    <p>SOLO PHYSICIAN</p>
                    <div class="price">
                        <h3>$149</h3><span>/month</span>
                    </div>
                    <ul style="list-style: none; margin: 2rem 0; text-align: left;">
                        <li><span class="material-icons"
                                style="color: var(--primary); vertical-align: middle;">check_circle</span> All Core
                            Features</li>
                        <li><span class="material-icons"
                                style="color: var(--primary); vertical-align: middle;">check_circle</span> HIPAA-Cloud
                            Storage</li>
                        <li><span class="material-icons"
                                style="color: var(--primary); vertical-align: middle;">check_circle</span> Telehealth
                            Basic</li>
                    </ul>
                    <a href="#" class="btn btn-outline" style="width: 100%; justify-content: center;">Choose Plan</a>
                </div>
                <div class="price-card featured" data-aos="fade-up">
                    <p>ELITE CLINIC</p>
                    <div class="price">
                        <h3>Custom</h3>
                    </div>
                    <ul style="list-style: none; margin: 2rem 0; text-align: left;">
                        <li><span class="material-icons"
                                style="color: var(--primary-100); vertical-align: middle;">check_circle</span> Advanced
                            AI Modules</li>
                        <li><span class="material-icons"
                                style="color: var(--primary-100); vertical-align: middle;">check_circle</span>
                            Multi-Clinic Sync</li>
                        <li><span class="material-icons"
                                style="color: var(--primary-100); vertical-align: middle;">check_circle</span> Quantum
                            Encryption</li>
                    </ul>
                    <a href="#" class="btn btn-primary" style="width: 100%; justify-content: center;">Contact Sales</a>
                </div>
                <div class="price-card" data-aos="fade-left">
                    <p>ACADEMIC</p>
                    <div class="price">
                        <h3>Free</h3>
                    </div>
                    <ul style="list-style: none; margin: 2rem 0; text-align: left;">
                        <li><span class="material-icons"
                                style="color: var(--primary); vertical-align: middle;">check_circle</span> For
                            Students/Researchers</li>
                        <li><span class="material-icons"
                                style="color: var(--primary); vertical-align: middle;">check_circle</span> Sandbox
                            Environment</li>
                        <li><span class="material-icons"
                                style="color: var(--primary); vertical-align: middle;">check_circle</span> Open API
                            Access</li>
                    </ul>
                    <a href="#" class="btn btn-outline" style="width: 100%; justify-content: center;">Register</a>
                </div>
            </div>
        </div>
    </section>

    <!-- FAQ Section -->
    <section class="faq section-padding">
        <div class="container">
            <div class="contact-grid">
                <div>
                    <h2 style="font-size: 3.5rem; font-weight: 900; margin-bottom: 3rem;">Frequently<br>Queried.</h2>
                    <div class="accordion">
                        <div class="accordion-item active">
                            <div class="faq-header">
                                <h3>How secure is the patient data storage?</h3>
                                <span class="material-icons">expand_more</span>
                            </div>
                            <div class="faq-content">
                                <p>We use military-grade AES-256 encryption at rest and TLS 1.3 in transit. Our
                                    architecture is SOC2 and HIPAA compliant by default.</p>
                            </div>
                        </div>
                        <div class="accordion-item">
                            <div class="faq-header">
                                <h3>Can I migrate from my current EMR?</h3>
                                <span class="material-icons">expand_more</span>
                            </div>
                            <div class="faq-content">
                                <p>Yes, our specialized migration team handles FHIR-standard imports from most major
                                    existing Electronic Medical Record systems.</p>
                            </div>
                        </div>
                    </div>
                </div>
                <!-- Contact Form -->
                <div id="appointment">
                    <div class="service-card" style="padding: 4rem;">
                        <h2 style="margin-bottom: 2.5rem;">Request Demo</h2>
                        <form id="contactForm">
                            <div class="form-group">
                                <input type="text" class="form-control" placeholder="Physician Name" required>
                            </div>
                            <div class="form-group">
                                <input type="email" class="form-control" placeholder="Work Email" required>
                            </div>
                            <div class="form-group">
                                <select class="form-control">
                                    <option>Clinic Size</option>
                                    <option>Solo practice</option>
                                    <option>Group clinic (5-20)</option>
                                    <option>Hospital Enterprise</option>
                                </select>
                            </div>
                            <button type="submit" class="btn btn-primary" style="width: 100%; justify-content: center;">
                                Submit Request
                            </button>
                        </form>
                    </div>
                </div>
            </div>
        </div>
    </section>

    <!-- Footer -->
    <footer>
        <div class="container">
            <div class="footer-grid">
                <div class="footer-brand">
                    <div class="footer-logo">CareSuite<span style="color: var(--primary);">Elite</span></div>
                    <p style="opacity: 0.5; max-width: 300px;">Engineering the future of precision medical management
                        since 2025.</p>
                    <div style="margin-top: 2rem; display: flex; gap: 1rem;">
                        <div class="btn btn-outline" style="padding: 0.5rem; border-radius: 12px;"><span
                                class="material-icons">facebook</span></div>
                        <div class="btn btn-outline" style="padding: 0.5rem; border-radius: 12px;"><span
                                class="material-icons">alternate_email</span></div>
                        <div class="btn btn-outline" style="padding: 0.5rem; border-radius: 12px;"><span
                                class="material-icons">podcasts</span></div>
                    </div>
                </div>
                <div class="footer-links">
                    <h4>Platform</h4>
                    <ul>
                        <li><a href="#" style="color: inherit; text-decoration: none;">Diagnostic Engine</a></li>
                        <li><a href="#" style="color: inherit; text-decoration: none;">Security Vault</a></li>
                        <li><a href="#" style="color: inherit; text-decoration: none;">Sync Hub</a></li>
                    </ul>
                </div>
                <div class="footer-links">
                    <h4>Resources</h4>
                    <ul>
                        <li><a href="#" style="color: inherit; text-decoration: none;">Documentation</a></li>
                        <li><a href="#" style="color: inherit; text-decoration: none;">Compliance Reports</a></li>
                        <li><a href="#" style="color: inherit; text-decoration: none;">API Access</a></li>
                    </ul>
                </div>
                <div class="footer-links">
                    <h4>Legal</h4>
                    <ul>
                        <li><a href="#" style="color: inherit; text-decoration: none;">Privacy Policy</a></li>
                        <li><a href="#" style="color: inherit; text-decoration: none;">Terms of Service</a></li>
                        <li><a href="#" style="color: inherit; text-decoration: none;">HIPAA Compliance</a></li>
                    </ul>
                </div>
            </div>
            <div
                style="border-top: 1px solid rgba(255,255,255,0.05); padding-top: 3rem; display: flex; justify-content: space-between; font-size: 0.9rem; opacity: 0.4;">
                <p>&copy; 2025 CareSuite Elite Systems. All rights reserved.</p>
                <p>Designed for Physicians, by Engineers.</p>
            </div>
        </div>
    </footer>

    <!-- Scripts -->
    <script src="https://unpkg.com/aos@2.3.1/dist/aos.js"></script>
    <script>
        // --- AOS INITIALIZATION ---
        AOS.init({
            duration: 1000,
            once: true,
            offset: 100,
            easing: 'ease-out-expo'
        });

        // --- GSAP HORIZONTAL SCROLL ---
        gsap.registerPlugin(ScrollTrigger);

        const sections = gsap.utils.toArray(".horizontal-slide");
        gsap.to(sections, {
            xPercent: -100 * (sections.length - 1),
            ease: "none",
            scrollTrigger: {
                trigger: ".horizontal-section",
                pin: true,
                scrub: 1,
                end: () => "+=" + document.querySelector(".horizontal-track").offsetWidth,
                invalidateOnRefresh: true,
            }
        });

        // --- CUSTOM CURSOR & MOUSE EFFECTS ---
        const cursor = document.getElementById("cursor");
        const cursorRing = document.getElementById("cursor-ring");
        const root = document.documentElement;

        window.addEventListener("mousemove", (e) => {
            // Update custom cursor
            gsap.to(cursor, { x: e.clientX, y: e.clientY, duration: 0, ease: "none" });
            gsap.to(cursorRing, { x: e.clientX - 20, y: e.clientY - 20, duration: 0.15, ease: "power2.out" });

            // Background glow positioning
            root.style.setProperty('--mouse-x', `${e.clientX}px`);
            root.style.setProperty('--mouse-y', `${e.clientY}px`);
        });

        // Interaction effects on hover
        document.querySelectorAll("a, button, .bento-card, .accordion-item").forEach(el => {
            el.addEventListener("mouseenter", () => document.body.classList.add("cursor-active"));
            el.addEventListener("mouseleave", () => document.body.classList.remove("cursor-active"));
        });

        // --- 3D HERO TILT ---
        const heroImg = document.getElementById("heroImg");
        const heroScene = document.querySelector(".hero-image-scene");

        heroScene.addEventListener("mousemove", (e) => {
            const rect = heroScene.getBoundingClientRect();
            const x = (e.clientX - rect.left - rect.width / 2) / 25;
            const y = (e.clientY - rect.top - rect.height / 2) / 25;

            gsap.to(heroImg, {
                rotationY: x,
                rotationX: -y,
                scale: 1.05,
                duration: 0.5,
                ease: "power2.out"
            });

            // Tilt floating cards too
            document.querySelectorAll(".hero-floating-card").forEach(card => {
                const depth = card.dataset.depth || 0.2;
                gsap.to(card, {
                    x: x * depth * 50,
                    y: y * depth * 50,
                    duration: 0.8
                });
            });
        });

        heroScene.addEventListener("mouseleave", () => {
            gsap.to(heroImg, { rotationX: 0, rotationY: 0, scale: 1, duration: 1.5 });
            document.querySelectorAll(".hero-floating-card").forEach(card => {
                gsap.to(card, { x: 0, y: 0, duration: 1.5 });
            });
        });

        // --- ACCORDION LOGIC ---
        document.querySelectorAll(".accordion-item").forEach(item => {
            item.addEventListener("click", () => {
                const isActive = item.classList.contains("active");
                document.querySelectorAll(".accordion-item").forEach(i => i.classList.remove("active"));
                if (!isActive) item.classList.add("active");
            });
        });

        // --- NAVBAR SCROLL EFFECT ---
        window.addEventListener("scroll", () => {
            const nav = document.getElementById("navbar");
            if (window.scrollY > 50) {
                nav.classList.add("scrolled");
            } else {
                nav.classList.remove("scrolled");
            }
        });

        // --- FORM HANDLING ---
        document.getElementById("contactForm").addEventListener("submit", (e) => {
            e.preventDefault();
            const btn = e.target.querySelector("button");
            const originalText = btn.innerHTML;
            btn.innerHTML = "<span class='material-icons rotate'>sync</span> Processing...";
            btn.style.opacity = "0.7";

            setTimeout(() => {
                btn.innerHTML = "Success! Demo Scheduled";
                btn.style.background = "var(--primary)";
                btn.style.opacity = "1";
            }, 2000);
        });
    </script>
</body>

</html>