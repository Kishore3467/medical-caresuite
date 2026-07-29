<%@ page language="java" contentType="text/html; charset=UTF-8" %>
    <!DOCTYPE html>
    <html lang="en">

    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>CareSuite Elite - The Future of Digital Healthcare</title>

        <!-- Premium Fonts -->
        <link
            href="https://fonts.googleapis.com/css2?family=Outfit:wght@300;400;500;600;700;800;900&family=Plus+Jakarta+Sans:wght@300;400;500;600;700;800&family=Poppins:wght@400;500;600;700&display=swap"
            rel="stylesheet">

        <!-- Icons -->
        <link href="https://fonts.googleapis.com/icon?family=Material+Icons+Outlined" rel="stylesheet">
        <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">

        <!-- Animation Libs -->
        <link href="https://unpkg.com/aos@2.3.1/dist/aos.css" rel="stylesheet">
        <script src="https://cdnjs.cloudflare.com/ajax/libs/gsap/3.12.2/gsap.min.js"></script>
        <script src="https://cdnjs.cloudflare.com/ajax/libs/gsap/3.12.2/ScrollTrigger.min.js"></script>
        <script src="https://cdnjs.cloudflare.com/ajax/libs/gsap/3.12.2/TextPlugin.min.js"></script>

        <style>
            :root {
                --primary: #8CB369;
                --primary-dark: #5B8C5A;
                --primary-glow: rgba(140, 179, 105, 0.4);
                --accent: #2196F3;
                --dark: #0F172A;
                --dark-800: #1E293B;
                --light: #F8FAFC;
                --white: #FFFFFF;
                --glass: rgba(255, 255, 255, 0.75);
                --transition: all 0.6s cubic-bezier(0.16, 1, 0.3, 1);
                --header-h: 90px;
            }

            .dark-mode {
                --light: #0F172A;
                --white: #1E293B;
                --dark: #F8FAFC;
                --dark-800: #CBD5E1;
                --glass: rgba(30, 41, 59, 0.7);
            }

            * {
                margin: 0;
                padding: 0;
                box-sizing: border-box;
                cursor: none !important;
            }

            body {
                font-family: 'Plus Jakarta Sans', sans-serif;
                background-color: var(--light);
                color: var(--dark);
                overflow-x: hidden;
                line-height: 1.6;
                transition: background 0.5s ease;
            }

            /* --- CUSTOM CURSOR --- */
            #cursor {
                width: 8px;
                height: 8px;
                background: var(--primary);
                border-radius: 50%;
                position: fixed;
                pointer-events: none;
                z-index: 100000;
            }

            #cursor-ring {
                width: 40px;
                height: 40px;
                border: 1.5px solid var(--primary);
                border-radius: 50%;
                position: fixed;
                pointer-events: none;
                z-index: 99999;
                transition: transform 0.2s cubic-bezier(0.1, 0.5, 0.5, 1);
            }

            /* --- BACKGROUND GLOW --- */
            .mouse-glow {
                position: fixed;
                top: 0;
                left: 0;
                width: 100%;
                height: 100%;
                pointer-events: none;
                z-index: -1;
                background: radial-gradient(circle at var(--mx, 50%) var(--my, 50%), var(--primary-glow) 0%, transparent 60%);
            }

            /* --- NAVIGATION --- */
            nav {
                height: var(--header-h);
                width: 100%;
                position: fixed;
                top: 0;
                z-index: 2000;
                transition: var(--transition);
                display: flex;
                align-items: center;
            }

            nav.scrolled {
                height: 70px;
                background: var(--glass);
                backdrop-filter: blur(20px);
                box-shadow: 0 10px 30px rgba(0, 0, 0, 0.05);
            }

            .container {
                max-width: 1400px;
                margin: 0 auto;
                padding: 0 2rem;
                width: 100%;
            }

            .nav-content {
                display: flex;
                justify-content: space-between;
                align-items: center;
            }

            .logo {
                display: flex;
                align-items: center;
                gap: 10px;
                text-decoration: none;
                font-family: 'Outfit', sans-serif;
                font-weight: 800;
                font-size: 1.8rem;
            }

            .logo-box {
                width: 45px;
                height: 45px;
                background: var(--primary);
                border-radius: 12px;
                display: flex;
                align-items: center;
                justify-content: center;
                color: white;
                box-shadow: 0 8px 20px var(--primary-glow);
            }

            /* --- HERO --- */
            .hero {
                min-height: 100vh;
                padding-top: var(--header-h);
                display: flex;
                align-items: center;
                position: relative;
                background: linear-gradient(135deg, rgba(140, 179, 105, 0.05) 0%, transparent 100%);
                overflow: hidden;
            }

            .hero-grid {
                display: grid;
                grid-template-columns: 1fr 1fr;
                gap: 4rem;
                align-items: center;
            }

            .hero h1 {
                font-family: 'Outfit', sans-serif;
                font-size: 5rem;
                line-height: 1.1;
                font-weight: 900;
                margin-bottom: 2rem;
            }

            .text-primary {
                color: var(--primary);
            }

            .rotating-box {
                height: 1.2em;
                overflow: hidden;
                display: inline-block;
                vertical-align: bottom;
            }

            .rotating-text {
                display: block;
                height: 1.2em;
                color: var(--primary);
                transition: transform 0.5s ease;
            }

            .btn-elite {
                padding: 1.2rem 3rem;
                background: var(--primary);
                color: white;
                border: none;
                border-radius: 100px;
                font-weight: 800;
                font-size: 1rem;
                text-transform: uppercase;
                letter-spacing: 2px;
                box-shadow: 0 20px 40px var(--primary-glow);
                transition: var(--transition);
                cursor: pointer;
                text-decoration: none;
                display: inline-flex;
                align-items: center;
                gap: 10px;
            }

            .btn-elite:hover {
                transform: translateY(-5px) scale(1.05);
                box-shadow: 0 30px 60px var(--primary-glow);
            }

            .hero-scene {
                position: relative;
                perspective: 1500px;
            }

            .main-img {
                width: 100%;
                border-radius: 40px;
                box-shadow: 0 50px 100px -20px rgba(0, 0, 0, 0.2);
                transition: transform 0.2s ease-out;
            }

            .float-card {
                position: absolute;
                background: var(--glass);
                backdrop-filter: blur(15px);
                padding: 1.5rem;
                border-radius: 24px;
                box-shadow: 0 20px 40px rgba(0, 0, 0, 0.1);
                border: 1px solid rgba(255, 255, 255, 0.4);
                z-index: 10;
            }

            /* --- BENTO GRID --- */
            .section-padding {
                padding: 120px 0;
            }

            .bento-grid {
                display: grid;
                grid-template-columns: repeat(4, 1fr);
                grid-auto-rows: 300px;
                gap: 2rem;
            }

            .bento-item {
                background: var(--white);
                border-radius: 35px;
                padding: 3rem;
                position: relative;
                overflow: hidden;
                transition: var(--transition);
                border: 1px solid rgba(0, 0, 0, 0.05);
            }

            .bento-item:hover {
                transform: translateY(-15px) rotate(1deg);
                box-shadow: 0 40px 80px -20px rgba(0, 0, 0, 0.1);
            }

            .bento-1 {
                grid-column: span 2;
                background: var(--dark);
                color: var(--light);
            }

            .bento-4 {
                grid-column: span 2;
            }

            .bento-item h2 {
                font-size: 4rem;
                font-weight: 900;
                margin-bottom: 0.5rem;
            }

            .bento-item i {
                font-size: 5rem;
                position: absolute;
                right: -20px;
                bottom: -20px;
                opacity: 0.1;
            }

            /* --- HORIZONTAL SCROLL --- */
            .scroll-wrap {
                background: var(--dark);
                overflow: hidden;
            }

            .horizontal-container {
                display: flex;
                width: 400vw;
                height: 100vh;
            }

            .horizontal-slide {
                width: 100vw;
                height: 100vh;
                display: flex;
                align-items: center;
                justify-content: center;
                padding: 5rem;
                color: white;
            }

            .slide-inner {
                display: grid;
                grid-template-columns: 1fr 1fr;
                gap: 8rem;
                align-items: center;
                max-width: 1200px;
            }

            .slide-inner h3 {
                font-size: 4.5rem;
                font-weight: 900;
                margin-bottom: 2rem;
                line-height: 1.1;
            }

            .slide-img {
                width: 100%;
                border-radius: 50px;
                box-shadow: 0 40px 80px rgba(0, 0, 0, 0.4);
            }

            /* --- INTERACTIVE DASHBOARD SECTION --- */
            .dashboard-ui {
                background: var(--light);
                position: relative;
                z-index: 1;
            }

            .ui-mockup {
                background: var(--white);
                border-radius: 30px;
                box-shadow: 0 50px 100px rgba(0, 0, 0, 0.05);
                padding: 2rem;
                border: 8px solid var(--white);
                display: grid;
                grid-template-columns: 240px 1fr;
                gap: 2rem;
                min-height: 600px;
            }

            .ui-sidebar {
                background: #F1F5F9;
                border-radius: 20px;
                padding: 2rem;
            }

            .ui-nav-item {
                padding: 12px;
                margin-bottom: 10px;
                border-radius: 12px;
                display: flex;
                align-items: center;
                gap: 12px;
                font-weight: 600;
                color: #64748B;
            }

            .ui-nav-item.active {
                background: var(--primary);
                color: white;
            }

            /* --- AI CHAT SECTION --- */
            .ai-section {
                background: var(--white);
            }

            .chat-container {
                max-width: 800px;
                margin: 0 auto;
                background: #F1F5F9;
                border-radius: 30px;
                padding: 2rem;
                display: flex;
                flex-direction: column;
                gap: 1.5rem;
            }

            .chat-bubble {
                padding: 1.5rem 2rem;
                border-radius: 20px;
                max-width: 80%;
                font-weight: 500;
            }

            .ai-bubble {
                background: var(--primary);
                color: white;
                align-self: flex-start;
                border-bottom-left-radius: 0;
            }

            .user-bubble {
                background: white;
                color: var(--dark);
                align-self: flex-end;
                border-bottom-right-radius: 0;
                box-shadow: 0 10px 20px rgba(0, 0, 0, 0.03);
            }

            /* --- PRICING --- */
            .price-card {
                background: var(--white);
                padding: 4rem 3rem;
                border-radius: 40px;
                text-align: center;
                border: 2px solid transparent;
                transition: var(--transition);
            }

            .price-card.featured {
                background: var(--dark);
                color: white;
                border-color: var(--primary);
                transform: scale(1.05);
            }

            .price-card h3 {
                font-size: 4rem;
                font-weight: 900;
                margin: 2rem 0;
            }

            .price-card ul {
                list-style: none;
                margin: 2rem 0;
                text-align: left;
            }

            .price-card li {
                margin-bottom: 1rem;
                display: flex;
                align-items: center;
                gap: 10px;
                opacity: 0.8;
            }

            /* --- TEAM SECTION --- */
            .team-grid {
                display: grid;
                grid-template-columns: repeat(4, 1fr);
                gap: 2rem;
            }

            .team-card {
                text-align: center;
            }

            .team-img {
                width: 100%;
                aspect-ratio: 1;
                border-radius: 30px;
                margin-bottom: 1.5rem;
                object-fit: cover;
                filter: grayscale(1);
                transition: 0.5s;
            }

            .team-card:hover .team-img {
                filter: grayscale(0);
                transform: translateY(-10px);
            }

            /* --- FOOTER --- */
            footer {
                background: var(--dark);
                color: white;
                padding: 120px 0 60px;
                clip-path: polygon(0 15%, 100% 0, 100% 100%, 0 100%);
            }

            .footer-grid {
                display: grid;
                grid-template-columns: 2fr 1fr 1fr 1fr;
                gap: 4rem;
                margin-bottom: 80px;
            }

            .footer-logo {
                font-size: 2.5rem;
                font-weight: 900;
                margin-bottom: 1.5rem;
            }

            /* --- ANIMATIONS --- */
            @keyframes rotate-text {
                from {
                    transform: translateY(0);
                }

                to {
                    transform: translateY(-100%);
                }
            }

            .rotate-anim {
                animation: rotate-text 10s infinite alternate cubic-bezier(0.16, 1, 0.3, 1);
            }

            @media (max-width: 1024px) {
                .hero h1 {
                    font-size: 3.5rem;
                }

                .hero-grid {
                    grid-template-columns: 1fr;
                    text-align: center;
                }

                .bento-grid {
                    grid-template-columns: repeat(2, 1fr);
                }

                .footer-grid {
                    grid-template-columns: 1fr 1fr;
                }
            }
        </style>
    </head>

    <body>

        <!-- CUSTOM ELEMENTS -->
        <div id="cursor"></div>
        <div id="cursor-ring"></div>
        <div class="mouse-glow"></div>

        <!-- NAVBAR -->
        <nav id="navbar">
            <div class="container nav-content">
                <a href="#" class="logo">
                    <div class="logo-box">
                        <span class="material-icons-outlined">medical_services</span>
                    </div>
                    CareSuite<span class="text-primary">Elite</span>
                </a>
                <div style="display: flex; gap: 40px; align-items: center;">
                    <a href="#features" style="text-decoration: none; color: inherit; font-weight: 700;">Features</a>
                    <a href="#pricing" style="text-decoration: none; color: inherit; font-weight: 700;">Pricing</a>
                    <button class="btn-elite" style="padding: 10px 25px; font-size: 0.8rem;">Doctor Portal</button>
                    <div id="themeToggle" style="cursor: pointer;"><span
                            class="material-icons-outlined">dark_mode</span></div>
                </div>
            </div>
        </nav>

        <!-- HERO SECTION -->
        <section class="hero" id="home">
            <div class="container hero-grid">
                <div class="hero-text" data-aos="fade-right">
                    <p
                        style="font-weight: 900; color: var(--primary); letter-spacing: 4px; text-transform: uppercase; margin-bottom: 1rem;">
                        Clinical Intelligence v4.2</p>
                    <h1>Precision Care <br>for <span class="text-primary">Modern</span> <br>
                        <div class="rotating-box">
                            <div class="rotating-text-list" id="rotatingList">
                                <span class="rotating-text" style="color: #2196F3;">Hospitals</span>
                                <span class="rotating-text" style="color: #FF9800;">Clinics</span>
                                <span class="rotating-text" style="color: #E91E63;">Physicians</span>
                                <span class="rotating-text" style="color: #9C27B0;">Patients</span>
                            </div>
                        </div>
                    </h1>
                    <p style="font-size: 1.3rem; margin-bottom: 3rem; opacity: 0.7;">The only operating system that
                        unifies diagnostics, records, and billing into a single, kinetic workflow.</p>
                    <div style="display: flex; gap: 20px;">
                        <button class="btn-elite">Start Free Session</button>
                        <button class="btn-elite"
                            style="background: transparent; color: var(--dark); border: 2px solid var(--primary); box-shadow: none;">Watch
                            Reel</button>
                    </div>
                </div>
                <div class="hero-scene" data-aos="zoom-in" data-aos-delay="300">
                    <div class="float-card" style="top: 10%; right: -5%;" data-depth="0.2">
                        <div style="display: flex; align-items: center; gap: 15px;">
                            <span class="material-icons-outlined"
                                style="color: var(--primary); font-size: 2.5rem;">pulse</span>
                            <div>
                                <p style="font-weight: 900;">Live Vitals</p>
                                <p style="font-size: 0.8rem; opacity: 0.6;">Patient #882: STABLE</p>
                            </div>
                        </div>
                    </div>
                    <div class="float-card" style="bottom: 10%; left: -5%;" data-depth="0.4">
                        <div style="text-align: center;">
                            <h4 style="font-size: 1.8rem; font-weight: 900;">99.4%</h4>
                            <p style="font-size: 0.7rem; text-transform: uppercase; letter-spacing: 1px;">AI Diagnosis
                                Accuracy</p>
                        </div>
                    </div>
                    <img src="uploads/doctos11.png" class="main-img" id="mainHeroImg" alt="Medical Team">
                </div>
            </div>
        </section>

        <!-- BENTO STATS -->
        <section class="section-padding" style="background: white;">
            <div class="container">
                <div style="margin-bottom: 5rem; text-align: center;">
                    <h2 style="font-size: 3.5rem; font-weight: 900;">Global Metrics</h2>
                </div>
                <div class="bento-grid">
                    <div class="bento-item bento-1" data-aos="fade-up">
                        <div>
                            <p style="text-transform: uppercase; letter-spacing: 2px; font-weight: 700; opacity: 0.6;">
                                Network Capacity</p>
                            <h2>120M+</h2>
                            <p>Real-time clinical transactions processed daily by our neural engine.</p>
                        </div>
                        <i class="material-icons-outlined">public</i>
                    </div>
                    <div class="bento-item" data-aos="fade-up" data-aos-delay="100">
                        <p>SYSTEM UPTIME</p>
                        <h2>99.99%</h2>
                        <p>Battle-tested reliability.</p>
                    </div>
                    <div class="bento-item" data-aos="fade-up" data-aos-delay="200">
                        <p>DATA SECURITY</p>
                        <h2>AES-256</h2>
                        <p>QS Encryption Standard.</p>
                    </div>
                    <div class="bento-item bento-4" data-aos="fade-up" data-aos-delay="300">
                        <div style="display: flex; justify-content: space-between; align-items: flex-end;">
                            <div>
                                <p>WAIT TIME REDUCTION</p>
                                <h2>-64%</h2>
                                <p>Eliminate front-desk friction with auto-check-in.</p>
                            </div>
                            <img src="uploads/d2.png"
                                style="width: 250px; border-radius: 20px; box-shadow: 0 20px 40px rgba(0,0,0,0.1);"
                                alt="">
                        </div>
                    </div>
                </div>
            </div>
        </section>

        <!-- HORIZONTAL FEATURE JOURNEY -->
        <div class="scroll-wrap">
            <div class="horizontal-container">
                <section class="horizontal-slide">
                    <div class="slide-inner">
                        <div data-aos="fade-right">
                            <span style="color: var(--primary); font-weight: 800; letter-spacing: 3px;">PHASE 01</span>
                            <h3>Intelligent <br>Intake</h3>
                            <p style="font-size: 1.2rem; opacity: 0.6;">Patients complete dynamic forms that
                                pre-calculate potential diagnoses using clinical NLP algorithms before they even see the
                                doctor.</p>
                        </div>
                        <img src="uploads/d2.png" class="slide-img" alt="">
                    </div>
                </section>
                <section class="horizontal-slide" style="background: #111;">
                    <div class="slide-inner">
                        <img src="uploads/d3.png" class="slide-img" alt="">
                        <div data-aos="fade-left">
                            <span style="color: var(--accent); font-weight: 800; letter-spacing: 3px;">PHASE 02</span>
                            <h3>Neural <br>Diagnostics</h3>
                            <p style="font-size: 1.2rem; opacity: 0.6;">Our AI monitors consultation speech in real-time
                                to suggest relevant ICD-10 codes and laboratory tests automatically.</p>
                        </div>
                    </div>
                </section>
                <section class="horizontal-slide" style="background: #000;">
                    <div class="slide-inner">
                        <div data-aos="fade-right">
                            <span style="color: #E91E63; font-weight: 800; letter-spacing: 3px;">PHASE 03</span>
                            <h3>Verified <br>Outcomes</h3>
                            <p style="font-size: 1.2rem; opacity: 0.6;">Full e-prescription and billing reconciliation
                                happens the moment the session ends. No manual entry needed.</p>
                        </div>
                        <img src="uploads/doctos11.png" class="slide-img" alt="">
                    </div>
                </section>
                <section class="horizontal-slide" style="background: var(--primary-dark);">
                    <div class="slide-inner">
                        <div style="text-align: center; grid-column: span 2;">
                            <h3 style="font-size: 6rem;">Ready to Evolve?</h3>
                            <button class="btn-elite" style="background: white; color: var(--primary-dark);">Join the
                                Network</button>
                        </div>
                    </div>
                </section>
            </div>
        </div>

        <!-- LIVE DASHBOARD PREVIEW -->
        <section class="section-padding dashboard-ui">
            <div class="container">
                <div style="text-align: center; margin-bottom: 6rem;" data-aos="fade-up">
                    <h2 style="font-size: 4rem; font-weight: 900;">The Control Center</h2>
                    <p>Minimalist interface. Maximum clinical power.</p>
                </div>
                <div class="ui-mockup" data-aos="flip-up">
                    <div class="ui-sidebar">
                        <div
                            style="width: 40px; height: 40px; background: var(--primary); border-radius: 8px; margin-bottom: 3rem;">
                        </div>
                        <div class="ui-nav-item active"><i class="material-icons-outlined">dashboard</i> Dashboard</div>
                        <div class="ui-nav-item"><i class="material-icons-outlined">people</i> Patients</div>
                        <div class="ui-nav-item"><i class="material-icons-outlined">science</i> Lab Results</div>
                        <div class="ui-nav-item"><i class="material-icons-outlined">medication</i> Pharmacy</div>
                        <div class="ui-nav-item"><i class="material-icons-outlined">insights</i> Analytics</div>
                    </div>
                    <div class="ui-main">
                        <div style="display: flex; justify-content: space-between; margin-bottom: 3rem;">
                            <h3>Patient Overview</h3>
                            <div style="display: flex; gap: 10px;">
                                <div style="width: 40px; height: 40px; background: #EEE; border-radius: 50%;"></div>
                                <div style="width: 40px; height: 40px; background: #EEE; border-radius: 50%;"></div>
                            </div>
                        </div>
                        <div
                            style="display: grid; grid-template-columns: repeat(3, 1fr); gap: 1.5rem; margin-bottom: 3rem;">
                            <div style="height: 120px; background: #F8FAFC; border-radius: 20px; padding: 1.5rem;">
                                <p style="font-size: 0.8rem; font-weight: 800; opacity: 0.5;">TODAY</p>
                                <h4>18 Sessions</h4>
                            </div>
                            <div style="height: 120px; background: #F8FAFC; border-radius: 20px; padding: 1.5rem;">
                                <p style="font-size: 0.8rem; font-weight: 800; opacity: 0.5;">URGENT</p>
                                <h4 style="color: #EF4444;">3 Alerts</h4>
                            </div>
                            <div
                                style="height: 120px; background: #F1F5F9; border-radius: 20px; padding: 1.5rem; border: 2px dashed #CBD5E1;">
                                <p style="font-size: 0.8rem; font-weight: 800; opacity: 0.5;">NEW ADMISSION</p>
                                <h4 style="color: var(--primary);">+ Invite</h4>
                            </div>
                        </div>
                        <div style="height: 300px; background: #F8FAFC; border-radius: 24px; padding: 2rem;">
                            <div
                                style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 2rem;">
                                <p style="font-weight: 800;">Recent Consultations</p>
                                <p style="color: var(--primary); font-weight: 700;">View All</p>
                            </div>
                            <div style="display: flex; flex-direction: column; gap: 15px;">
                                <div
                                    style="padding: 15px; background: white; border-radius: 12px; display: flex; justify-content: space-between;">
                                    <span>Sarah Jenkins - General Checkup</span>
                                    <span style="color: #10B981;">Complete</span>
                                </div>
                                <div
                                    style="padding: 15px; background: white; border-radius: 12px; display: flex; justify-content: space-between;">
                                    <span>Robert Fox - Lab Results Review</span>
                                    <span style="color: #F59E0B;">Pending</span>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </section>

        <!-- AI CHAT ASSISTANT PREVIEW -->
        <section class="section-padding ai-section">
            <div class="container">
                <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 6rem; align-items: center;">
                    <div data-aos="fade-right">
                        <h2 style="font-size: 4rem; font-weight: 900; margin-bottom: 2rem;">Your 24/7 <br><span
                                class="text-primary">Clinical Ally</span></h2>
                        <p style="font-size: 1.25rem; margin-bottom: 3rem;">CareSuite’s AI identifies drug interactions
                            and medical history anomalies in milliseconds, acting as a second pair of expert eyes.</p>
                        <button class="btn-elite">Learn About CareGPT</button>
                    </div>
                    <div class="chat-container" data-aos="fade-left">
                        <div class="chat-bubble user-bubble">Prepare patient history for room 402.</div>
                        <div class="chat-bubble ai-bubble">History retrieved. Note: Patient has a recorded allergy to
                            penicillin (2018) and a recent heart rate spike of 105bpm. Suggesting alternative antibiotic
                            path.</div>
                        <div class="chat-bubble user-bubble">Thanks. Schedule a follow-up test.</div>
                        <div class="chat-bubble ai-bubble">Scheduled for Tuesday at 10:00 AM. Appointment synced to both
                            calendars.</div>
                    </div>
                </div>
            </div>
        </section>

        <!-- PRICING SECTION -->
        <section class="section-padding" id="pricing" style="background: var(--light);">
            <div class="container">
                <div style="text-align: center; margin-bottom: 6rem;">
                    <h2 style="font-size: 4rem; font-weight: 900;">Scalable Access</h2>
                </div>
                <div style="display: grid; grid-template-columns: repeat(3, 1fr); gap: 2.5rem;">
                    <div class="price-card" data-aos="fade-up">
                        <p style="font-weight: 800; color: var(--primary);">CLINIC</p>
                        <h3>$199</h3>
                        <p>per physician / month</p>
                        <ul>
                            <li><span class="material-icons-outlined">check_circle</span> 500 Patient Records</li>
                            <li><span class="material-icons-outlined">check_circle</span> AI Scribe Basic</li>
                            <li><span class="material-icons-outlined">check_circle</span> Secure Cloud Storage</li>
                        </ul>
                        <button class="btn-elite" style="width: 100%; justify-content: center;">Choose Plan</button>
                    </div>
                    <div class="price-card featured" data-aos="fade-up" data-aos-delay="100">
                        <p style="font-weight: 800; color: var(--primary);">PLATINUM</p>
                        <h3>$499</h3>
                        <p>Global Healthcare Standard</p>
                        <ul>
                            <li><span class="material-icons-outlined">check_circle</span> Unlimited Patients</li>
                            <li><span class="material-icons-outlined">check_circle</span> Neural Diagnosis Engine</li>
                            <li><span class="material-icons-outlined">check_circle</span> Global Sync Network</li>
                            <li><span class="material-icons-outlined">check_circle</span> 24/7 Dedicated Support</li>
                        </ul>
                        <button class="btn-elite" style="width: 100%; justify-content: center;">Go Elite</button>
                    </div>
                    <div class="price-card" data-aos="fade-up" data-aos-delay="200">
                        <p style="font-weight: 800; color: var(--primary);">ENTERPRISE</p>
                        <h3 style="font-size: 2.5rem;">Custom</h3>
                        <p>Hospital Systems</p>
                        <ul>
                            <li><span class="material-icons-outlined">check_circle</span> On-premise Options</li>
                            <li><span class="material-icons-outlined">check_circle</span> Custom API Integration</li>
                            <li><span class="material-icons-outlined">check_circle</span> Quantum Security Vault</li>
                        </ul>
                        <button class="btn-elite" style="width: 100%; justify-content: center;">Contact Sales</button>
                    </div>
                </div>
            </div>
        </section>

        <!-- TEAM SECTION -->
        <section class="section-padding" style="background: white;">
            <div class="container">
                <div style="text-align: center; margin-bottom: 6rem;">
                    <h2 style="font-size: 4rem; font-weight: 900;">Led by Visionaries</h2>
                </div>
                <div class="team-grid">
                    <div class="team-card" data-aos="fade-up">
                        <img src="uploads/d2.png" class="team-img" alt="">
                        <h4>Dr. Elena Vance</h4>
                        <p style="opacity: 0.6;">Chief Medical Officer</p>
                    </div>
                    <div class="team-card" data-aos="fade-up" data-aos-delay="100">
                        <img src="uploads/d3.png" class="team-img" alt="">
                        <h4>Marcus Holloway</h4>
                        <p style="opacity: 0.6;">Architecture Lead</p>
                    </div>
                    <div class="team-card" data-aos="fade-up" data-aos-delay="200">
                        <img src="uploads/doctos11.png" class="team-img" alt="">
                        <h4>Sarah Connor</h4>
                        <p style="opacity: 0.6;">Head of Security</p>
                    </div>
                    <div class="team-card" data-aos="fade-up" data-aos-delay="300">
                        <img src="uploads/d2.png" class="team-img" alt="">
                        <h4>Julian Bashir</h4>
                        <p style="opacity: 0.6;">AI Neural Lead</p>
                    </div>
                </div>
            </div>
        </section>

        <!-- FINAL CTA -->
        <section class="section-padding" style="background: var(--primary); color: white; text-align: center;">
            <div class="container" data-aos="zoom-in">
                <h2 style="font-size: 5rem; font-weight: 900; margin-bottom: 2rem;">Integrate Perfection.</h2>
                <p style="font-size: 1.5rem; margin-bottom: 4rem; opacity: 0.9;">Join 15,000+ top-tier institutions
                    worldwide.</p>
                <button class="btn-elite" style="background: white; color: var(--primary); padding: 1.5rem 5rem;">Get
                    Started Today</button>
            </div>
        </section>

        <!-- FOOTER -->
        <footer>
            <div class="container">
                <div class="footer-grid">
                    <div>
                        <h3 class="footer-logo">CareSuite<span style="color: var(--primary);">Elite</span></h3>
                        <p style="opacity: 0.5; max-width: 300px; margin-top: 2rem;">Pioneering the next era of clinical
                            management systems with AI-first architecture.</p>
                    </div>
                    <div>
                        <h4>Platform</h4>
                        <p style="margin-top: 2rem; opacity: 0.5;">Diagnostics<br>Records<br>Billing<br>Analytics</p>
                    </div>
                    <div>
                        <h4>Company</h4>
                        <p style="margin-top: 2rem; opacity: 0.5;">About Us<br>Careers<br>Case Studies<br>Security</p>
                    </div>
                    <div>
                        <h4>Legal</h4>
                        <p style="margin-top: 2rem; opacity: 0.5;">Privacy Policy<br>Terms of Service<br>HIPAA
                            Compliance<br>SOC2 Report</p>
                    </div>
                </div>
                <div
                    style="border-top: 1px solid rgba(255,255,255,0.05); padding-top: 3rem; display: flex; justify-content: space-between; font-size: 0.9rem; opacity: 0.4;">
                    <p>&copy; 2025 CareSuite Elite Systems. All rights reserved.</p>
                    <div style="display: flex; gap: 20px;">
                        <i class="fa-brands fa-twitter"></i>
                        <i class="fa-brands fa-linkedin"></i>
                        <i class="fa-brands fa-github"></i>
                    </div>
                </div>
            </div>
        </footer>

        <!-- SCRIPTS -->
        <script src="https://unpkg.com/aos@2.3.1/dist/aos.js"></script>
        <script>
            // Init AOS
            AOS.init({ duration: 1000, once: true, offset: 100 });

            // --- CUSTOM CURSOR ---
            const cursor = document.getElementById("cursor");
            const ring = document.getElementById("cursor-ring");
            const root = document.documentElement;

            window.addEventListener("mousemove", (e) => {
                gsap.to(cursor, { x: e.clientX, y: e.clientY, duration: 0 });
                gsap.to(ring, { x: e.clientX - 20, y: e.clientY - 20, duration: 0.15 });

                // Background Glow
                root.style.setProperty('--mx', e.clientX + 'px');
                root.style.setProperty('--my', e.clientY + 'px');
            });

            // Magnetic Effect on Buttons
            document.querySelectorAll("button, a").forEach(el => {
                el.addEventListener("mouseenter", () => gsap.to(ring, { scale: 2, background: 'rgba(140, 179, 105, 0.1)', duration: 0.3 }));
                el.addEventListener("mouseleave", () => gsap.to(ring, { scale: 1, background: 'transparent', duration: 0.3 }));
            });

            // --- 3D HERO TILT ---
            const heroScene = document.querySelector(".hero-scene");
            const heroImg = document.getElementById("mainHeroImg");
            const floatCards = document.querySelectorAll(".float-card");

            heroScene.addEventListener("mousemove", (e) => {
                const rect = heroScene.getBoundingClientRect();
                const x = (e.clientX - rect.left - rect.width / 2) / 25;
                const y = (e.clientY - rect.top - rect.height / 2) / 25;

                gsap.to(heroImg, { rotationY: x, rotationX: -y, scale: 1.05, duration: 0.5 });

                floatCards.forEach(card => {
                    const depth = card.getAttribute("data-depth");
                    gsap.to(card, { x: x * depth * 40, y: y * depth * 40, duration: 0.8 });
                });
            });

            heroScene.addEventListener("mouseleave", () => {
                gsap.to(heroImg, { rotationX: 0, rotationY: 0, scale: 1, duration: 1.5 });
                floatCards.forEach(card => gsap.to(card, { x: 0, y: 0, duration: 1.5 }));
            });

            // --- GSAP HORIZONTAL SCROLL ---
            gsap.registerPlugin(ScrollTrigger);
            const container = document.querySelector(".horizontal-container");
            gsap.to(container, {
                x: () => -(container.scrollWidth - window.innerWidth),
                ease: "none",
                scrollTrigger: {
                    trigger: ".scroll-wrap",
                    pin: true,
                    scrub: 1,
                    end: () => "+=" + container.scrollWidth,
                    invalidateOnRefresh: true
                }
            });

            // --- ROTATING TEXT ENGINE ---
            const rotatingList = document.getElementById("rotatingList");
            let rotateIdx = 0;
            setInterval(() => {
                rotateIdx = (rotateIdx + 1) % 4;
                gsap.to(rotatingList, { y: -rotateIdx * 1.2 + "em", duration: 0.8, ease: "power4.out" });
            }, 3000);

            // --- NAVBAR SCROLL ---
            window.addEventListener("scroll", () => {
                const nav = document.getElementById("navbar");
                if (window.scrollY > 50) nav.classList.add("scrolled");
                else nav.classList.remove("scrolled");
            });

            // --- THEME TOGGLE ---
            const themeBtn = document.getElementById("themeToggle");
            themeBtn.addEventListener("click", () => {
                document.body.classList.toggle("dark-mode");
                const icon = themeBtn.querySelector("span");
                icon.textContent = document.body.classList.contains("dark-mode") ? "light_mode" : "dark_mode";
            });
        </script>
    </body>

    </html>