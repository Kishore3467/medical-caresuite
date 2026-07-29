<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>FindMyFlatUK - Modern HR-Style Platform for Property Management</title>
    <link href="https://cdnjs.cloudflare.com/ajax/libs/bootstrap/5.3.0/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">
    <style>
        :root {
            --primary: #E91E63;
            --primary-dark: #C2185B;
            --secondary: #FF6B9D;
            --accent: #FFA726;
            --purple: #9C27B0;
            --light-bg: #FFF5F8;
            --cream: #FFF9E6;
            --dark-text: #2C2C2C;
            --light-text: #ffffff;
            --gray-text: #666666;
            --shadow: 0 4px 20px rgba(233, 30, 99, 0.1);
            --hover-shadow: 0 8px 30px rgba(233, 30, 99, 0.2);
        }

        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        body {
            font-family: 'Inter', -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif;
            color: var(--dark-text);
            line-height: 1.6;
            overflow-x: hidden;
        }

        /* Navbar */
        .navbar {
            background: var(--light-text);
            padding: 1.2rem 0;
            box-shadow: 0 2px 10px rgba(0,0,0,0.05);
        }

        .navbar-brand {
            font-weight: 800;
            font-size: 1.5rem;
            color: var(--primary);
        }

        .nav-link {
            color: var(--dark-text);
            font-weight: 500;
            margin: 0 0.8rem;
            font-size: 0.95rem;
            transition: color 0.3s ease;
        }

        .nav-link:hover {
            color: var(--primary);
        }

        .btn-get-started {
            background: var(--primary);
            color: var(--light-text);
            border: none;
            padding: 0.7rem 2rem;
            border-radius: 25px;
            font-weight: 600;
            transition: all 0.3s ease;
            box-shadow: 0 4px 15px rgba(233, 30, 99, 0.3);
        }

        .btn-get-started:hover {
            background: var(--primary-dark);
            transform: translateY(-2px);
            box-shadow: 0 6px 20px rgba(233, 30, 99, 0.4);
        }

        /* Hero Section */
        .hero {
            background: linear-gradient(135deg, #FFF5F8 0%, #FFFFFF 50%, #FFF9E6 100%);
            padding: 5rem 0 4rem;
            position: relative;
            overflow: hidden;
        }

        .hero::before {
            content: '';
            position: absolute;
            width: 500px;
            height: 500px;
            background: rgba(233, 30, 99, 0.05);
            border-radius: 50%;
            top: -200px;
            right: -100px;
        }

        .hero::after {
            content: '';
            position: absolute;
            width: 400px;
            height: 400px;
            background: rgba(255, 167, 38, 0.05);
            border-radius: 50%;
            bottom: -150px;
            left: -100px;
        }

        .hero-content {
            position: relative;
            z-index: 2;
        }

        .hero h1 {
            font-size: 3.5rem;
            font-weight: 800;
            line-height: 1.2;
            color: var(--dark-text);
            margin-bottom: 1.5rem;
        }

        .hero h1 .highlight {
            color: var(--primary);
        }

        .hero p {
            font-size: 1.3rem;
            color: var(--gray-text);
            margin-bottom: 2.5rem;
            max-width: 550px;
        }

        .hero-image {
            position: relative;
            text-align: center;
        }

        .hero-image img {
            max-width: 100%;
            height: auto;
            border-radius: 20px;
            box-shadow: 0 20px 60px rgba(0,0,0,0.1);
        }

        .floating-card {
            position: absolute;
            background: white;
            padding: 1rem 1.5rem;
            border-radius: 15px;
            box-shadow: var(--shadow);
            animation: float 3s ease-in-out infinite;
        }

        .floating-card.card-1 {
            top: 10%;
            right: -50px;
        }

        .floating-card.card-2 {
            bottom: 15%;
            left: -30px;
        }

        @keyframes float {
            0%, 100% { transform: translateY(0px); }
            50% { transform: translateY(-20px); }
        }

        .trust-badges {
            margin-top: 3rem;
            display: flex;
            align-items: center;
            gap: 2rem;
            flex-wrap: wrap;
        }

        .trust-badges img {
            height: 30px;
            opacity: 0.6;
            filter: grayscale(100%);
            transition: all 0.3s ease;
        }

        .trust-badges img:hover {
            opacity: 1;
            filter: grayscale(0%);
        }

        /* Why Choose Section */
        .why-choose {
            padding: 5rem 0;
            background: white;
        }

        .section-title {
            text-align: center;
            font-size: 2.5rem;
            font-weight: 800;
            margin-bottom: 3rem;
            color: var(--dark-text);
        }

        .feature-card {
            text-align: center;
            padding: 2rem 1rem;
            transition: transform 0.3s ease;
        }

        .feature-card:hover {
            transform: translateY(-10px);
        }

        .feature-icon {
            width: 100px;
            height: 100px;
            margin: 0 auto 1.5rem;
            background: linear-gradient(135deg, var(--primary) 0%, var(--purple) 100%);
            border-radius: 20px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 2.5rem;
            color: white;
            box-shadow: 0 10px 30px rgba(233, 30, 99, 0.3);
        }

        .feature-card h4 {
            font-size: 1.3rem;
            font-weight: 700;
            margin-bottom: 1rem;
            color: var(--dark-text);
        }

        .feature-card p {
            color: var(--gray-text);
            font-size: 0.95rem;
        }

        /* Streamline Section */
        .streamline-section {
            background: var(--light-bg);
            padding: 5rem 0;
        }

        .content-block {
            display: flex;
            align-items: center;
            gap: 4rem;
            margin-bottom: 5rem;
        }

        .content-block.reverse {
            flex-direction: row-reverse;
        }

        .content-text h2 {
            font-size: 2.2rem;
            font-weight: 800;
            margin-bottom: 1.5rem;
            color: var(--dark-text);
        }

        .content-text p {
            color: var(--gray-text);
            margin-bottom: 1rem;
            font-size: 1.05rem;
            line-height: 1.8;
        }

        .content-text ul {
            list-style: none;
            padding: 0;
            margin: 1.5rem 0;
        }

        .content-text ul li {
            padding: 0.5rem 0;
            color: var(--gray-text);
            display: flex;
            align-items: center;
        }

        .content-text ul li::before {
            content: '✓';
            color: var(--primary);
            font-weight: bold;
            margin-right: 0.8rem;
            font-size: 1.2rem;
        }

        .btn-learn-more {
            background: var(--primary);
            color: white;
            border: none;
            padding: 0.8rem 2rem;
            border-radius: 25px;
            font-weight: 600;
            transition: all 0.3s ease;
            display: inline-block;
            margin-top: 1rem;
        }

        .btn-learn-more:hover {
            background: var(--primary-dark);
            transform: translateY(-2px);
            box-shadow: var(--hover-shadow);
        }

        .content-image {
            flex: 1;
            position: relative;
        }

        .content-image img {
            width: 100%;
            border-radius: 20px;
            box-shadow: var(--shadow);
        }

        /* Stats Section */
        .stats-section {
            background: white;
            padding: 5rem 0;
            text-align: center;
        }

        .stats-container {
            margin-top: 3rem;
        }

        .stat-card {
            padding: 2rem;
        }

        .stat-number {
            font-size: 3rem;
            font-weight: 800;
            color: var(--primary);
            margin-bottom: 0.5rem;
        }

        .stat-label {
            color: var(--gray-text);
            font-size: 1rem;
        }

        .stat-icon {
            width: 60px;
            height: 60px;
            margin: 0 auto 1rem;
            background: var(--light-bg);
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            color: var(--primary);
            font-size: 1.5rem;
        }

        /* Video Section */
        .video-section {
            background: var(--cream);
            padding: 5rem 0;
            text-align: center;
        }

        .video-container {
            max-width: 900px;
            margin: 3rem auto 0;
            position: relative;
            border-radius: 20px;
            overflow: hidden;
            box-shadow: 0 20px 60px rgba(0,0,0,0.15);
        }

        .video-placeholder {
            background: linear-gradient(135deg, var(--primary) 0%, var(--purple) 100%);
            padding: 8rem 2rem;
            color: white;
        }

        .play-button {
            width: 80px;
            height: 80px;
            background: white;
            border-radius: 50%;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            font-size: 2rem;
            color: var(--primary);
            cursor: pointer;
            transition: transform 0.3s ease;
        }

        .play-button:hover {
            transform: scale(1.1);
        }

        /* Recognition Section */
        .recognition-section {
            background: white;
            padding: 5rem 0;
            text-align: center;
        }

        .badge-container {
            display: flex;
            justify-content: center;
            gap: 2rem;
            flex-wrap: wrap;
            margin-top: 3rem;
        }

        .badge {
            width: 150px;
            height: 150px;
            background: white;
            border-radius: 50%;
            box-shadow: var(--shadow);
            display: flex;
            flex-direction: column;
            align-items: center;
            justify-content: center;
            padding: 1.5rem;
            transition: all 0.3s ease;
        }

        .badge:hover {
            transform: translateY(-10px);
            box-shadow: var(--hover-shadow);
        }

        .badge img {
            width: 50px;
            margin-bottom: 0.5rem;
        }

        /* Modules Section */
        .modules-section {
            background: var(--light-bg);
            padding: 5rem 0;
        }

        .module-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(300px, 1fr));
            gap: 2rem;
            margin-top: 3rem;
        }

        .module-card {
            background: white;
            padding: 2rem;
            border-radius: 20px;
            box-shadow: var(--shadow);
            transition: all 0.3s ease;
        }

        .module-card:hover {
            transform: translateY(-5px);
            box-shadow: var(--hover-shadow);
        }

        .module-card img {
            width: 100%;
            border-radius: 10px;
            margin-bottom: 1rem;
        }

        .module-card h4 {
            font-size: 1.2rem;
            font-weight: 700;
            margin-bottom: 0.8rem;
            color: var(--dark-text);
        }

        /* Integrations */
        .integrations-section {
            background: white;
            padding: 5rem 0;
            text-align: center;
        }

        .integration-icons {
            display: flex;
            justify-content: center;
            gap: 2rem;
            flex-wrap: wrap;
            margin-top: 3rem;
        }

        .integration-icon {
            width: 80px;
            height: 80px;
            background: var(--cream);
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 2rem;
            transition: all 0.3s ease;
        }

        .integration-icon:hover {
            background: var(--primary);
            color: white;
            transform: scale(1.1);
        }

        /* FAQ Section */
        .faq-section {
            background: var(--light-bg);
            padding: 5rem 0;
        }

        .accordion-item {
            border: none;
            margin-bottom: 1rem;
            border-radius: 10px;
            overflow: hidden;
            box-shadow: 0 2px 10px rgba(0,0,0,0.05);
        }

        .accordion-button {
            font-weight: 600;
            color: var(--dark-text);
            background: white;
        }

        .accordion-button:not(.collapsed) {
            background: var(--primary);
            color: white;
        }

        /* CTA Section */
        .cta-section {
            background: linear-gradient(135deg, var(--primary) 0%, var(--purple) 100%);
            padding: 5rem 0;
            text-align: center;
            color: white;
        }

        .cta-section h2 {
            font-size: 2.5rem;
            font-weight: 800;
            margin-bottom: 1rem;
        }

        .cta-section p {
            font-size: 1.2rem;
            margin-bottom: 2rem;
            opacity: 0.9;
        }

        .btn-cta {
            background: white;
            color: var(--primary);
            border: none;
            padding: 1rem 3rem;
            border-radius: 30px;
            font-weight: 700;
            font-size: 1.1rem;
            transition: all 0.3s ease;
        }

        .btn-cta:hover {
            transform: scale(1.05);
            box-shadow: 0 10px 30px rgba(0,0,0,0.2);
        }

        /* Footer */
        footer {
            background: #1a1a1a;
            color: rgba(255,255,255,0.7);
            padding: 4rem 0 2rem;
        }

        .footer-brand {
            font-size: 1.5rem;
            font-weight: 800;
            color: var(--primary);
            margin-bottom: 1rem;
        }

        .footer-links {
            list-style: none;
            padding: 0;
        }

        .footer-links li {
            margin-bottom: 0.8rem;
        }

        .footer-links a {
            color: rgba(255,255,255,0.7);
            text-decoration: none;
            transition: color 0.3s ease;
        }

        .footer-links a:hover {
            color: var(--primary);
        }

        .footer-title {
            color: white;
            font-weight: 700;
            margin-bottom: 1.5rem;
            font-size: 1.1rem;
        }

        .social-icons {
            display: flex;
            gap: 1rem;
            margin-top: 1.5rem;
        }

        .social-icon {
            width: 40px;
            height: 40px;
            background: rgba(255,255,255,0.1);
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            color: white;
            transition: all 0.3s ease;
        }

        .social-icon:hover {
            background: var(--primary);
            transform: translateY(-3px);
        }

        .copyright {
            text-align: center;
            margin-top: 3rem;
            padding-top: 2rem;
            border-top: 1px solid rgba(255,255,255,0.1);
        }

        /* App Badges */
        .app-badges {
            display: flex;
            gap: 1rem;
            margin-top: 1rem;
        }

        .app-badge {
            height: 40px;
        }

        /* Responsive */
        @media (max-width: 768px) {
            .hero h1 {
                font-size: 2.5rem;
            }

            .hero p {
                font-size: 1.1rem;
            }

            .content-block,
            .content-block.reverse {
                flex-direction: column;
                gap: 2rem;
            }

            .section-title {
                font-size: 2rem;
            }

            .floating-card {
                display: none;
            }
        }
    </style>
</head>
<body>
    <!-- Navbar -->
    <nav class="navbar navbar-expand-lg sticky-top">
        <div class="container">
            <a class="navbar-brand" href="#">FindMyFlatUK</a>
            <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#navbarNav">
                <span class="navbar-toggler-icon"></span>
            </button>
            <div class="collapse navbar-collapse" id="navbarNav">
                <ul class="navbar-nav mx-auto">
                    <li class="nav-item"><a class="nav-link" href="#features">Features</a></li>
                    <li class="nav-item"><a class="nav-link" href="#properties">Properties</a></li>
                    <li class="nav-item"><a class="nav-link" href="#agents">Agents</a></li>
                    <li class="nav-item"><a class="nav-link" href="#pricing">Pricing</a></li>
                    <li class="nav-item"><a class="nav-link" href="#contact">Contact</a></li>
                </ul>
                <div class="d-flex">
                    <button class="btn btn-get-started">Get Started</button>
                </div>
            </div>
        </div>
    </nav>

    <!-- Hero Section -->
    <section class="hero">
        <div class="container">
            <div class="row align-items-center">
                <div class="col-lg-6 hero-content">
                    <h1>Property <span class="highlight">management</span> platform for the new world of real estate</h1>
                    <p>Find, rent, and manage flats across the UK with verified listings and digital property tools.</p>
                    <button class="btn btn-get-started btn-lg">Get Started Free</button>
                    
                    <div class="trust-badges">
                        <span style="color: var(--gray-text); font-weight: 600;">Trusted by:</span>
                        <span style="font-weight: 600;">Rightmove</span>
                        <span style="font-weight: 600;">Zoopla</span>
                        <span style="font-weight: 600;">OnTheMarket</span>
                        <span style="font-weight: 600;">SpareRoom</span>
                    </div>
                </div>
                <div class="col-lg-6 hero-image">
                    <div style="position: relative;">
                        <img src="uploads/dashBoard1.jpg" alt="Property Management Dashboard">
                        
                        <div class="floating-card card-1">
                            <div style="display: flex; align-items: center; gap: 0.8rem;">
                                <div style="width: 40px; height: 40px; background: var(--light-bg); border-radius: 50%; display: flex; align-items: center; justify-content: center; color: var(--primary); font-size: 1.2rem;">
                                    <i class="fas fa-home"></i>
                                </div>
                                <div>
                                    <div style="font-weight: 700; color: var(--dark-text);">125 New</div>
                                    <div style="font-size: 0.85rem; color: var(--gray-text);">Properties Today</div>
                                </div>
                            </div>
                        </div>
                        
                        <div class="floating-card card-2">
                            <div style="text-align: center;">
                                <div style="font-size: 1.8rem; font-weight: 800; color: var(--primary);">98%</div>
                                <div style="font-size: 0.85rem; color: var(--gray-text);">Tenant Satisfaction</div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </section>

    <!-- Why Choose Section -->
    <section class="why-choose" id="features">
        <div class="container">
            <h2 class="section-title">Why choose FindMyFlatUK's property platform?</h2>
            <div class="row">
                <div class="col-md-4">
                    <div class="feature-card">
                        <div class="feature-icon">
                            <i class="fas fa-shield-check"></i>
                        </div>
                        <h4>Verified Listings</h4>
                        <p>Every property is verified and inspected to ensure quality and authenticity for your peace of mind.</p>
                    </div>
                </div>
                <div class="col-md-4">
                    <div class="feature-card">
                        <div class="feature-icon">
                            <i class="fas fa-users"></i>
                        </div>
                        <h4>Trusted Agents</h4>
                        <p>Connect with certified landlords and agents who have excellent ratings and verified credentials.</p>
                    </div>
                </div>
                <div class="col-md-4">
                    <div class="feature-card">
                        <div class="feature-icon">
                            <i class="fas fa-search-location"></i>
                        </div>
                        <h4>Smart Property Search</h4>
                        <p>AI-powered search helps you find your perfect flat with advanced filters and personalized recommendations.</p>
                    </div>
                </div>
            </div>
        </div>
    </section>

    <!-- Streamline Section -->
    <section class="streamline-section" id="properties">
        <div class="container">
            <div class="content-block">
                <div class="content-text col-lg-6">
                    <h2>Streamline and automate property management</h2>
                    <p>FindMyFlatUK centralizes all your property management tasks in one powerful platform. From listing properties to managing tenants and tracking payments.</p>
                    <ul>
                        <li>Automated rent collection and payment tracking</li>
                        <li>Digital lease agreements and contracts</li>
                        <li>Maintenance request management system</li>
                        <li>Real-time property analytics and insights</li>
                    </ul>
                    <button class="btn btn-learn-more">Learn More</button>
                </div>
                <div class="content-image col-lg-6">
                    <img src="https://images.unsplash.com/photo-1560518883-ce09059eeffa?w=600&h=400&fit=crop" alt="Property Dashboard">
                </div>
            </div>

            <div class="content-block reverse">
                <div class="content-text col-lg-6">
                    <h2>Find tenants and create a seamless experience</h2>
                    <p>Our platform makes it easy to find quality tenants and provide them with an exceptional rental experience from day one.</p>
                    <ul>
                        <li>Tenant screening and background checks</li>
                        <li>Online viewing scheduling and virtual tours</li>
                        <li>Digital move-in and move-out inspections</li>
                        <li>Tenant portal for 24/7 access</li>
                    </ul>
                    <button class="btn btn-learn-more">Get Started</button>
                </div>
                <div class="content-image col-lg-6">
                    <img src="https://images.unsplash.com/photo-1560518883-ce09059eeffa?w=600&h=400&fit=crop" alt="Tenant Management">
                </div>
            </div>

            <div class="content-block">
                <div class="content-text col-lg-6">
                    <h2>Drive property decisions with powerful analytics</h2>
                    <p>Make informed decisions with comprehensive analytics and reporting tools that give you insights into your property portfolio.</p>
                    <ul>
                        <li>Market trend analysis and pricing insights</li>
                        <li>Occupancy rate tracking and forecasting</li>
                        <li>Revenue and expense reporting</li>
                        <li>Property performance comparisons</li>
                    </ul>
                    <button class="btn btn-learn-more">View Analytics</button>
                </div>
                <div class="content-image col-lg-6">
                    <img src="https://images.unsplash.com/photo-1460925895917-afdab827c52f?w=600&h=400&fit=crop" alt="Analytics Dashboard">
                </div>
            </div>
        </div>
    </section>

    <!-- Stats Section -->
    <section class="stats-section">
        <div class="container">
            <h2 class="section-title">The business impact of modern property management</h2>
            <div class="row stats-container">
                <div class="col-md-4">
                    <div class="stat-card">
                        <div class="stat-icon">
                            <i class="fas fa-chart-line"></i>
                        </div>
                        <div class="stat-number">$54k</div>
                        <div class="stat-label">Average annual savings per landlord</div>
                    </div>
                </div>
                <div class="col-md-4">
                    <div class="stat-card">
                        <div class="stat-icon">
                            <i class="fas fa-clock"></i>
                        </div>
                        <div class="stat-number">-18%</div>
                        <div class="stat-label">Reduction in property vacancy time</div>
                    </div>
                </div>
                <div class="col-md-4">
                    <div class="stat-card">
                        <div class="stat-icon">
                            <i class="fas fa-users-cog"></i>
                        </div>
                        <div class="stat-number">+18%</div>
                        <div class="stat-label">Increase in tenant retention rate</div>
                    </div>
                </div>
            </div>
            <div class="row stats-container">
                <div class="col-md-4">
                    <div class="stat-card">
                        <div class="stat-icon">
                            <i class="fas fa-pound-sign"></i>
                        </div>
                        <div class="stat-number">$433</div>
                        <div class="stat-label">Average monthly revenue increase</div>
                    </div>
                </div>
                <div class="col-md-4">
                    <div class="stat-card">
                        <div class="stat-icon">
                            <i class="fas fa-thumbs-up"></i>
                        </div>
                        <div class="stat-number">+89%</div>
                        <div class="stat-label">Improvement in response time</div>
                    </div>
                </div>
                <div class="col-md-4">
                    <div class="stat-card">
                        <div class="stat-icon">
                            <i class="fas fa-star"></i>
                        </div>
                        <div class="stat-number">27%</div>
                        <div class="stat-label">Increase in positive reviews</div>
                    </div>
                </div>
            </div>
        </div>
    </section>

    <!-- Video Demo Section -->
    <section class="video-section">
        <div class="container">
            <h2 class="section-title">See how people globally choose FindMyFlatUK</h2>
            <p style="color: var(--gray-text); max-width: 700px; margin: 0 auto;">Join over 4,300 landlords and agents who use our platform to manage their properties efficiently every single day.</p>
            
            <div class="video-container">
                <div class="video-placeholder">
                    <div class="play-button">
                        <i class="fas fa-play"></i>
                    </div>
                    <h3 style="margin-top: 1.5rem;">Watch 2 Min Demo</h3>
                </div>
            </div>
        </div>
    </section>

    <!-- Recognition Section -->
    <section class="recognition-section">
        <div class="container">
            <h2 class="section-title">FindMyFlatUK is recognized as one of the best property platforms</h2>
            
            <div class="badge-container">
                <div class="badge">
                    <i class="fas fa-trophy" style="font-size: 2rem; color: var(--accent); margin-bottom: 0.5rem;"></i>
                    <div style="font-weight: 700; color: var(--dark-text); font-size: 0.9rem;">Best in UK</div>
                    <div style="font-size: 0.75rem; color: var(--gray-text);">Property Tech</div>
                </div>
                <div class="badge">
                    <i class="fas fa-award" style="font-size: 2rem; color: var(--primary); margin-bottom: 0.5rem;"></i>
                    <div style="font-weight: 700; color: var(--dark-text); font-size: 0.9rem;">Top Rated</div>
                    <div style="font-size: 0.75rem; color: var(--gray-text);">Trustpilot</div>
                </div>
                <div class="badge">
                    <i class="fas fa-star" style="font-size: 2rem; color: var(--accent); margin-bottom: 0.5rem;"></i>
                    <div style="font-weight: 700; color: var(--dark-text); font-size: 0.9rem;">Leader 2024</div>
                    <div style="font-size: 0.75rem; color: var(--gray-text);">G2 Reviews</div>
                </div>
                <div class="badge">
                    <i class="fas fa-medal" style="font-size: 2rem; color: var(--primary); margin-bottom: 0.5rem;"></i>
                    <div style="font-weight: 700; color: var(--dark-text); font-size: 0.9rem;">Best Value</div>
                    <div style="font-size: 0.75rem; color: var(--gray-text);">Capterra</div>
                </div>
                <div class="badge">
                    <i class="fas fa-certificate" style="font-size: 2rem; color: var(--accent); margin-bottom: 0.5rem;"></i>
                    <div style="font-weight: 700; color: var(--dark-text); font-size: 0.9rem;">PropTech</div>
                    <div style="font-size: 0.75rem; color: var(--gray-text);">UK Awards</div>
                </div>
            </div>
        </div>
    </section>

    <!-- Modules Section -->
    <section class="modules-section">
        <div class="container">
            <h2 class="section-title">Check out all these modular features</h2>
            
            <div class="module-grid">
                <div class="module-card">
                    <div style="height: 150px; background: linear-gradient(135deg, #E91E63 0%, #9C27B0 100%); border-radius: 10px; display: flex; align-items: center; justify-content: center; margin-bottom: 1rem;">
                        <i class="fas fa-home" style="font-size: 3rem; color: white;"></i>
                    </div>
                    <h4>Property Listings</h4>
                    <p style="color: var(--gray-text); font-size: 0.95rem;">Create and manage unlimited property listings with photos, videos, and virtual tours.</p>
                </div>
                
                <div class="module-card">
                    <div style="height: 150px; background: linear-gradient(135deg, #FF6B9D 0%, #FFA726 100%); border-radius: 10px; display: flex; align-items: center; justify-content: center; margin-bottom: 1rem;">
                        <i class="fas fa-file-contract" style="font-size: 3rem; color: white;"></i>
                    </div>
                    <h4>Lease Management</h4>
                    <p style="color: var(--gray-text); font-size: 0.95rem;">Digital contracts, e-signatures, and automated lease renewals.</p>
                </div>
                
                <div class="module-card">
                    <div style="height: 150px; background: linear-gradient(135deg, #9C27B0 0%, #E91E63 100%); border-radius: 10px; display: flex; align-items: center; justify-content: center; margin-bottom: 1rem;">
                        <i class="fas fa-credit-card" style="font-size: 3rem; color: white;"></i>
                    </div>
                    <h4>Payment Processing</h4>
                    <p style="color: var(--gray-text); font-size: 0.95rem;">Automated rent collection, payment tracking, and financial reporting.</p>
                </div>
            </div>
        </div>
    </section>

    <!-- Integrations Section -->
    <section class="integrations-section">
        <div class="container">
            <h2 class="section-title">Integrate with your favorite tools</h2>
            <p style="color: var(--gray-text); max-width: 700px; margin: 0 auto 3rem;">Connect FindMyFlatUK with the tools you already use for seamless property management.</p>
            
            <div class="integration-icons">
                <div class="integration-icon" style="background: #FF5A60;">
                    <i class="fab fa-google" style="color: white;"></i>
                </div>
                <div class="integration-icon" style="background: #00C6AE;">
                    <i class="fab fa-slack" style="color: white;"></i>
                </div>
                <div class="integration-icon" style="background: #FFA726;">
                    <i class="fab fa-stripe" style="color: white;"></i>
                </div>
                <div class="integration-icon" style="background: #E91E63;">
                    <i class="fab fa-mailchimp" style="color: white;"></i>
                </div>
                <div class="integration-icon" style="background: #9C27B0;">
                    <i class="fab fa-dropbox" style="color: white;"></i>
                </div>
                <div class="integration-icon" style="background: #FF6B9D;">
                    <i class="fab fa-microsoft" style="color: white;"></i>
                </div>
                <div class="integration-icon" style="background: #FFA726;">
                    <i class="fab fa-whatsapp" style="color: white;"></i>
                </div>
                <div class="integration-icon" style="background: #00C6AE;">
                    <i class="fas fa-calendar" style="color: white;"></i>
                </div>
            </div>
        </div>
    </section>

    <!-- FAQ Section -->
    <section class="faq-section">
        <div class="container">
            <h2 class="section-title">Frequently Asked Questions</h2>
            
            <div class="accordion" id="faqAccordion" style="max-width: 900px; margin: 0 auto;">
                <div class="accordion-item">
                    <h2 class="accordion-header">
                        <button class="accordion-button" type="button" data-bs-toggle="collapse" data-bs-target="#faq1">
                            How can I manage a multi-unit workforce in property management while providing a centralized experience?
                        </button>
                    </h2>
                    <div id="faq1" class="accordion-collapse collapse show" data-bs-parent="#faqAccordion">
                        <div class="accordion-body">
                            FindMyFlatUK provides a centralized dashboard where you can manage all your properties, tenants, and maintenance staff from one place. Our platform includes team collaboration tools, task assignments, and real-time notifications to keep everyone synchronized.
                        </div>
                    </div>
                </div>
                
                <div class="accordion-item">
                    <h2 class="accordion-header">
                        <button class="accordion-button collapsed" type="button" data-bs-toggle="collapse" data-bs-target="#faq2">
                            Can I manage local and global property portfolios with FindMyFlatUK?
                        </button>
                    </h2>
                    <div id="faq2" class="accordion-collapse collapse" data-bs-parent="#faqAccordion">
                        <div class="accordion-body">
                            Yes! Our platform supports multi-location property management across the UK and internationally. You can manage properties in different cities with region-specific settings, currencies, and compliance requirements.
                        </div>
                    </div>
                </div>
                
                <div class="accordion-item">
                    <h2 class="accordion-header">
                        <button class="accordion-button collapsed" type="button" data-bs-toggle="collapse" data-bs-target="#faq3">
                            Does FindMyFlatUK support custom payment and billing workflows?
                        </button>
                    </h2>
                    <div id="faq3" class="accordion-collapse collapse" data-bs-parent="#faqAccordion">
                        <div class="accordion-body">
                            Absolutely. Our platform offers flexible payment processing with support for various payment methods, custom billing cycles, automatic invoicing, late fee calculations, and integration with major payment gateways.
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </section>

    <!-- CTA Section -->
    <section class="cta-section">
        <div class="container">
            <h2>Ready to transform your property management?</h2>
            <p>Join thousands of landlords and agents who trust FindMyFlatUK</p>
            <button class="btn btn-cta">Get Started Free</button>
        </div>
    </section>

    <!-- Footer -->
    <footer id="contact">
        <div class="container">
            <div class="row">
                <div class="col-lg-4 mb-4">
                    <div class="footer-brand">FindMyFlatUK</div>
                    <p style="color: rgba(255,255,255,0.7); margin-bottom: 1.5rem;">Modern property management platform connecting tenants, landlords, and agents across the UK.</p>
                    
                    <div class="app-badges">
                        <img src="https://upload.wikimedia.org/wikipedia/commons/3/3c/Download_on_the_App_Store_Badge.svg" alt="App Store" class="app-badge">
                        <img src="https://upload.wikimedia.org/wikipedia/commons/7/78/Google_Play_Store_badge_EN.svg" alt="Google Play" class="app-badge">
                    </div>
                    
                    <div class="social-icons">
                        <a href="#" class="social-icon"><i class="fab fa-facebook-f"></i></a>
                        <a href="#" class="social-icon"><i class="fab fa-twitter"></i></a>
                        <a href="#" class="social-icon"><i class="fab fa-instagram"></i></a>
                        <a href="#" class="social-icon"><i class="fab fa-linkedin-in"></i></a>
                        <a href="#" class="social-icon"><i class="fab fa-youtube"></i></a>
                    </div>
                </div>
                
                <div class="col-lg-2 col-md-6 mb-4">
                    <div class="footer-title">Platform</div>
                    <ul class="footer-links">
                        <li><a href="#">Features</a></li>
                        <li><a href="#">Pricing</a></li>
                        <li><a href="#">Integrations</a></li>
                        <li><a href="#">API</a></li>
                        <li><a href="#">Mobile App</a></li>
                    </ul>
                </div>
                
                <div class="col-lg-2 col-md-6 mb-4">
                    <div class="footer-title">Company</div>
                    <ul class="footer-links">
                        <li><a href="#">About Us</a></li>
                        <li><a href="#">Careers</a></li>
                        <li><a href="#">Press</a></li>
                        <li><a href="#">Blog</a></li>
                        <li><a href="#">Contact</a></li>
                    </ul>
                </div>
                
                <div class="col-lg-2 col-md-6 mb-4">
                    <div class="footer-title">Resources</div>
                    <ul class="footer-links">
                        <li><a href="#">Help Center</a></li>
                        <li><a href="#">Documentation</a></li>
                        <li><a href="#">Community</a></li>
                        <li><a href="#">Webinars</a></li>
                        <li><a href="#">Case Studies</a></li>
                    </ul>
                </div>
                
                <div class="col-lg-2 col-md-6 mb-4">
                    <div class="footer-title">Legal</div>
                    <ul class="footer-links">
                        <li><a href="#">Privacy Policy</a></li>
                        <li><a href="#">Terms of Service</a></li>
                        <li><a href="#">Cookie Policy</a></li>
                        <li><a href="#">GDPR</a></li>
                        <li><a href="#">Security</a></li>
                    </ul>
                </div>
            </div>
            
            <div class="copyright">
                <p>&copy; 2025 FindMyFlatUK. All rights reserved. Made with <i class="fas fa-heart" style="color: var(--primary);"></i> in the UK</p>
            </div>
        </div>
    </footer>

    <script src="https://cdnjs.cloudflare.com/ajax/libs/bootstrap/5.3.0/js/bootstrap.bundle.min.js"></script>
</body>
</html>



