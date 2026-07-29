<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="utf-8"/>
    <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
    <title>CareSuite | Unified Hospital Operating Platform</title>
    
    <!-- Bootstrap CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    
    <!-- Google Fonts -->
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&display=swap" rel="stylesheet">
    
    <!-- Material Icons -->
    <link href="https://fonts.googleapis.com/css2?family=Material+Symbols+Outlined:opsz,wght,FILL,GRAD@20..48,100..700,0..1,-50..200" rel="stylesheet">
    
    <!-- Custom CSS -->
    
</head>
<style>
/* CSS Variables */
:root {
    --primary: #8CB369;
    --primary-light: rgba(50, 185, 95, 0.1);
    --primary-dark: rgba(50, 185, 95, 0.2);
    --background-light: #FFFFFF;
    --background-dark: #0F172A;
    --text-light: #1e293b;
    --text-dark: #e2e8f0;
    --border-light: #e2e8f0;
    --border-dark: #334155;
    --gray-100: #f8fafc;
    --gray-800: #1e293b;
    --shadow-sm: 0 1px 2px 0 rgba(0, 0, 0, 0.05);
    --shadow-md: 0 4px 6px -1px rgba(0, 0, 0, 0.1);
    --shadow-lg: 0 10px 15px -3px rgba(0, 0, 0, 0.1);
    --shadow-xl: 0 20px 25px -5px rgba(0, 0, 0, 0.1);
    --shadow-primary: 0 10px 15px -3px rgba(50, 185, 95, 0.2);
}

/* Global Styles */
body {
    font-family: 'Inter', sans-serif;
    color: var(--text-light);
    line-height: 1.6;
}

.text-primary {
    color: var(--primary) !important;
}

.bg-primary {
    background-color: var(--primary) !important;
}

/* Material Icons */
.material-symbols-outlined {
    font-variation-settings: 'FILL' 0, 'wght' 400, 'GRAD' 0, 'opsz' 24;
}

/* Navigation */
.navbar {
    background: rgba(255, 255, 255, 0.9);
    backdrop-filter: blur(10px);
    border-bottom: 1px solid var(--border-light);
    padding: 1rem 0;
    transition: all 0.3s ease;
}

.navbar.fixed-top {
    position: fixed;
    top: 0;
    width: 100%;
    z-index: 1030;
}

.logo-container {
    display: flex;
    align-items: center;
    gap: 0.5rem;
}

.logo-icon {
    width: 2.5rem;
    height: 2.5rem;
    background: var(--primary);
    border-radius: 0.75rem;
    display: flex;
    align-items: center;
    justify-content: center;
}

.logo-icon .material-symbols-outlined {
    color: white;
    font-size: 1.25rem;
}

.brand-name {
    font-size: 1.5rem;
    font-weight: 700;
    color: var(--text-light);
}

.brand-highlight {
    color: var(--primary);
}

.navbar-nav .nav-link {
    font-weight: 500;
    color: var(--text-light);
    margin: 0 0.5rem;
    transition: color 0.3s ease;
}

.navbar-nav .nav-link:hover {
    color: var(--primary);
}

.btn-login {
    border: 1px solid var(--border-light);
    border-radius: 2rem;
    padding: 0.625rem 1.5rem;
    font-weight: 600;
    transition: all 0.3s ease;
}

.btn-join {
    background: var(--primary);
    color: white;
    border-radius: 2rem;
    padding: 0.625rem 1.5rem;
    font-weight: 600;
    transition: all 0.3s ease;
    box-shadow: var(--shadow-primary);
}

.btn-join:hover {
    background: #2ca854;
    transform: translateY(-2px);
}

/* Hero Section */
.hero-section {
    padding: 8rem 0 6rem;
    background: radial-gradient(circle at 2px 2px, rgba(50, 185, 95, 0.05) 1px, transparent 0);
    background-size: 32px 32px;
    position: relative;
    overflow: hidden;
}

.badge-new {
    display: inline-block;
    background: rgba(50, 185, 95, 0.1);
    color: var(--primary);
    padding: 0.5rem 1rem;
    border-radius: 2rem;
    font-size: 0.875rem;
    font-weight: 600;
    margin-bottom: 1.5rem;
}

.hero-title {
    font-size: 3.5rem;
    font-weight: 800;
    line-height: 1.1;
    margin-bottom: 1.5rem;
    color: var(--text-light);
}

.hero-description {
    font-size: 1.125rem;
    color: #64748b;
    margin-bottom: 2rem;
    max-width: 36rem;
}

.btn-hero {
    background: var(--primary);
    border: none;
    border-radius: 0.75rem;
    padding: 1rem 2rem;
    font-weight: 700;
    display: inline-flex;
    align-items: center;
    transition: all 0.3s ease;
    box-shadow: var(--shadow-primary);
}

.btn-hero:hover {
    transform: translateY(-2px);
    background: #2ca854;
}

.hero-image-container {
    position: relative;
    z-index: 1;
}

.hero-blob {
    position: absolute;
    top: -3rem;
    left: -3rem;
    width: 16rem;
    height: 16rem;
    background: rgba(50, 185, 95, 0.1);
    border-radius: 50%;
    filter: blur(3rem);
    z-index: 0;
}

.hero-image {
    width: 100%;
    border-radius: 1.5rem;
    box-shadow: var(--shadow-xl);
    border: 8px solid white;
    position: relative;
    z-index: 1;
}

.compliance-badge {
    position: absolute;
    bottom: -2rem;
    right: -2rem;
    background: white;
    padding: 1.5rem;
    border-radius: 1rem;
    box-shadow: var(--shadow-xl);
    display: flex;
    align-items: center;
    gap: 1rem;
    z-index: 2;
}

.compliance-icon {
    width: 3rem;
    height: 3rem;
    background: #dcfce7;
    border-radius: 50%;
    display: flex;
    align-items: center;
    justify-content: center;
}

.compliance-title {
    font-weight: 700;
    margin: 0;
    color: var(--text-light);
}

.compliance-subtitle {
    font-size: 0.75rem;
    color: #64748b;
    margin: 0;
}

/* Appointment Section */
.appointment-section {
    position: relative;
    z-index: 10;
    margin-top: -4rem;
    margin-bottom: 4rem;
}

.appointment-card {
    background: white;
    border-radius: 1.5rem;
    padding: 2rem;
    box-shadow: var(--shadow-xl);
    border: 1px solid var(--border-light);
}

.appointment-title {
    font-size: 1.5rem;
    font-weight: 700;
    margin-bottom: 2rem;
    display: flex;
    align-items: center;
    gap: 0.75rem;
}

.title-bar {
    width: 0.25rem;
    height: 2rem;
    background: var(--primary);
    border-radius: 1rem;
}

.form-group {
    margin-bottom: 0;
}

.form-label {
    font-size: 0.875rem;
    font-weight: 600;
    color: #64748b;
    display: flex;
    align-items: center;
    gap: 0.5rem;
    margin-bottom: 0.5rem;
}

.form-control {
    background: var(--gray-100);
    border: none;
    border-radius: 0.75rem;
    padding: 0.875rem 1rem;
    transition: all 0.3s ease;
}

.form-control:focus {
    box-shadow: 0 0 0 2px rgba(50, 185, 95, 0.2);
    border-color: transparent;
}

.btn-book {
    background: var(--primary);
    border: none;
    border-radius: 0.75rem;
    padding: 0.875rem;
    font-weight: 700;
    display: flex;
    align-items: center;
    justify-content: center;
    transition: all 0.3s ease;
}

.btn-book:hover {
    opacity: 0.9;
}

/* Services Section */
.services-section {
    padding: 6rem 0;
    background: var(--gray-100);
}

.section-title {
    font-size: 2.5rem;
    font-weight: 700;
    margin-bottom: 1rem;
    color: var(--text-light);
}

.section-subtitle {
    font-size: 1rem;
    color: #64748b;
    max-width: 36rem;
    margin: 0 auto;
}

.service-card {
    background: white;
    border: 1px solid var(--border-light);
    border-radius: 1.5rem;
    padding: 2rem;
    height: 100%;
    transition: all 0.3s ease;
}

.service-card:hover {
    border-color: rgba(50, 185, 95, 0.5);
    transform: translateY(-4px);
}

.service-card.large {
    padding: 2rem;
}

.service-icon {
    width: 3.5rem;
    height: 3.5rem;
    background: rgba(50, 185, 95, 0.1);
    border-radius: 1rem;
    display: flex;
    align-items: center;
    justify-content: center;
    margin-bottom: 1.5rem;
    transition: transform 0.3s ease;
}

.service-card:hover .service-icon {
    transform: scale(1.1);
}

.service-icon .material-symbols-outlined {
    font-size: 1.75rem;
    color: var(--primary);
}

.service-title {
    font-size: 1.25rem;
    font-weight: 700;
    margin-bottom: 0.75rem;
    color: var(--text-light);
}

.service-description {
    font-size: 0.875rem;
    color: #64748b;
    line-height: 1.6;
}

/* How It Works Section */
.works-section {
    padding: 6rem 0;
}

.steps-container {
    position: relative;
    padding-left: 1.5rem;
}

.step-line {
    position: absolute;
    left: 2.75rem;
    top: 1.5rem;
    bottom: 1.5rem;
    width: 2px;
    background: linear-gradient(to bottom, transparent, var(--primary), transparent);
    border-left: 2px dashed rgba(50, 185, 95, 0.3);
}

.step-item {
    display: flex;
    gap: 1.5rem;
    margin-bottom: 3rem;
    position: relative;
}

.step-number {
    width: 3rem;
    height: 3rem;
    background: var(--primary);
    color: white;
    border-radius: 50%;
    display: flex;
    align-items: center;
    justify-content: center;
    font-weight: 700;
    font-size: 1.125rem;
    flex-shrink: 0;
    z-index: 1;
}

.step-content {
    padding-top: 0.5rem;
}

.step-title {
    font-size: 1.25rem;
    font-weight: 700;
    margin-bottom: 0.5rem;
    color: var(--text-light);
}

.step-description {
    color: #64748b;
    margin: 0;
}

.works-image-container {
    position: relative;
}

.works-image {
    width: 100%;
    border-radius: 1.5rem;
    box-shadow: var(--shadow-xl);
    position: relative;
    z-index: 1;
}

.image-border {
    position: absolute;
    inset: -1rem;
    border: 2px solid rgba(50, 185, 95, 0.2);
    border-radius: 2rem;
    transform: translate(0.5rem, 0.5rem);
    z-index: 0;
}

/* Patient Experience Section */
.patient-section {
    padding: 6rem 0;
    background: var(--background-dark);
    color: white;
}

.patient-image-container {
    position: relative;
}

.patient-image {
    width: 100%;
    border-radius: 1.5rem;
    box-shadow: var(--shadow-xl);
}

.patient-badge {
    position: absolute;
    top: 1rem;
    right: 1rem;
    background: var(--primary);
    padding: 1rem;
    border-radius: 0.75rem;
    animation: bounce 2s infinite;
}

@keyframes bounce {
    0%, 100% { transform: translateY(0); }
    50% { transform: translateY(-10px); }
}

.feature-list {
    list-style: none;
    padding: 0;
}

.feature-item {
    display: flex;
    align-items: center;
    gap: 1rem;
    margin-bottom: 1.5rem;
    font-weight: 500;
}

.feature-icon {
    width: 1.5rem;
    height: 1.5rem;
    background: rgba(50, 185, 95, 0.2);
    border-radius: 50%;
    display: flex;
    align-items: center;
    justify-content: center;
    font-size: 0.875rem;
    color: var(--primary);
}

/* Why Choose Section */
.choose-section {
    padding: 6rem 0;
}

.benefits-list {
    display: flex;
    flex-direction: column;
    gap: 2rem;
}

.benefit-item {
    display: flex;
    gap: 1.5rem;
    align-items: flex-start;
    transition: all 0.3s ease;
}

.benefit-item:hover {
    transform: translateX(4px);
}

.benefit-icon {
    width: 3rem;
    height: 3rem;
    background: rgba(50, 185, 95, 0.1);
    border-radius: 0.75rem;
    display: flex;
    align-items: center;
    justify-content: center;
    flex-shrink: 0;
    transition: all 0.3s ease;
}

.benefit-item:hover .benefit-icon {
    background: var(--primary);
}

.benefit-icon .material-symbols-outlined {
    color: var(--primary);
    transition: color 0.3s ease;
}

.benefit-item:hover .benefit-icon .material-symbols-outlined {
    color: white;
}

.benefit-content {
    flex: 1;
}

.benefit-title {
    font-size: 1.125rem;
    font-weight: 700;
    margin-bottom: 0.25rem;
    color: var(--text-light);
}

.benefit-description {
    color: #64748b;
    margin: 0;
}

.profile-container {
    position: relative;
    display: flex;
    justify-content: center;
}

.profile-image-wrapper {
    width: 22.5rem;
    height: 22.5rem;
    border-radius: 50%;
    overflow: hidden;
    border: 0.5rem solid rgba(50, 185, 95, 0.2);
    box-shadow: var(--shadow-xl);
}

.profile-image {
    width: 100%;
    height: 100%;
    object-fit: cover;
}

.testimonial-card {
    position: absolute;
    bottom: 2.5rem;
    left: 0;
    background: white;
    padding: 1.5rem;
    border-radius: 1rem;
    box-shadow: var(--shadow-xl);
    display: flex;
    align-items: center;
    gap: 1rem;
    max-width: 18rem;
}

.testimonial-icon {
    width: 3rem;
    height: 3rem;
    background: #fef3c7;
    border-radius: 50%;
    display: flex;
    align-items: center;
    justify-content: center;
    flex-shrink: 0;
}

.testimonial-icon .material-symbols-outlined {
    color: #d97706;
}

.testimonial-text {
    font-size: 0.875rem;
    font-weight: 500;
    font-style: italic;
    color: var(--text-light);
    margin: 0;
}

/* CTA Section */
.cta-section {
    padding: 6rem 0;
}

.cta-card {
    background: linear-gradient(135deg, rgba(50, 185, 95, 0.1) 0%, rgba(255, 255, 255, 0.05) 50%, rgba(50, 185, 95, 0.05) 100%);
    border-radius: 3rem;
    padding: 4rem 3rem;
    text-align: center;
    position: relative;
    overflow: hidden;
}

.cta-blob {
    position: absolute;
    top: 0;
    right: 0;
    width: 16rem;
    height: 16rem;
    background: rgba(50, 185, 95, 0.1);
    border-radius: 50%;
    filter: blur(3rem);
    transform: translate(50%, -50%);
}

.cta-title {
    font-size: 3rem;
    font-weight: 800;
    margin-bottom: 1.5rem;
    color: var(--text-light);
    position: relative;
    z-index: 1;
}

.cta-description {
    font-size: 1.25rem;
    color: #64748b;
    max-width: 42rem;
    margin: 0 auto 2.5rem;
    position: relative;
    z-index: 1;
}

.btn-cta {
    background: var(--primary);
    border: none;
    border-radius: 1rem;
    padding: 1rem 2.5rem;
    font-weight: 700;
    display: inline-flex;
    align-items: center;
    transition: all 0.3s ease;
    box-shadow: var(--shadow-primary);
    position: relative;
    z-index: 1;
}

.btn-cta:hover {
    transform: translateY(-2px);
    background: #2ca854;
}

.btn-cta-outline {
    border: 2px solid var(--primary);
    color: var(--primary);
    border-radius: 1rem;
    padding: 1rem 2.5rem;
    font-weight: 700;
    transition: all 0.3s ease;
    position: relative;
    z-index: 1;
}

.btn-cta-outline:hover {
    background: var(--primary);
    color: white;
}

/* Footer */
.footer {
    background: var(--background-dark);
    color: #cbd5e1;
    padding: 5rem 0 2rem;
}

.footer-brand {
    display: flex;
    align-items: center;
    gap: 0.5rem;
}

.footer .logo-icon {
    width: 2rem;
    height: 2rem;
}

.footer .brand-name {
    font-size: 1.25rem;
    color: white;
}

.footer-description {
    font-size: 0.875rem;
    max-width: 20rem;
    line-height: 1.6;
}

.social-links {
    display: flex;
    gap: 1rem;
}

.social-link {
    width: 2.5rem;
    height: 2.5rem;
    background: #1e293b;
    border-radius: 50%;
    display: flex;
    align-items: center;
    justify-content: center;
    transition: all 0.3s ease;
}

.social-link:hover {
    background: var(--primary);
    transform: translateY(-2px);
}

.social-link .material-symbols-outlined {
    font-size: 1rem;
    color: #cbd5e1;
}

.footer-heading {
    color: white;
    font-weight: 700;
    margin-bottom: 1.5rem;
    font-size: 1rem;
}

.footer-links {
    list-style: none;
    padding: 0;
    margin: 0;
}

.footer-links li {
    margin-bottom: 0.75rem;
}

.footer-links a {
    color: #94a3b8;
    text-decoration: none;
    font-size: 0.875rem;
    transition: color 0.3s ease;
}

.footer-links a:hover {
    color: var(--primary);
}

.footer-bottom {
    border-top: 1px solid #334155;
    padding-top: 2rem;
    margin-top: 2rem;
}

.copyright {
    font-size: 0.75rem;
    color: #94a3b8;
    margin: 0;
}

.footer-legal-links {
    display: flex;
    gap: 2rem;
    justify-content: flex-end;
}

.footer-legal-links a {
    color: #94a3b8;
    font-size: 0.75rem;
    text-decoration: none;
    transition: color 0.3s ease;
}

.footer-legal-links a:hover {
    color: white;
}

/* Responsive Design */
@media (max-width: 768px) {
    .hero-title {
        font-size: 2.5rem;
    }
    
    .section-title {
        font-size: 2rem;
    }
    
    .cta-title {
        font-size: 2rem;
    }
    
    .profile-image-wrapper {
        width: 16rem;
        height: 16rem;
    }
    
    .footer-legal-links {
        justify-content: flex-start;
        flex-wrap: wrap;
        gap: 1rem;
    }
}
</style>
<body>
    <!-- Navigation Bar -->
    <nav class="navbar navbar-expand-lg navbar-light fixed-top">
        <div class="container">
            <a class="navbar-brand" href="#">
                <div class="logo-container">
                    <div class="logo-icon">
                        <span class="material-symbols-outlined">medical_services</span>
                    </div>
                    <span class="brand-name">Care<span class="brand-highlight">Suite</span></span>
                </div>
            </a>
            <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#navbarNav">
                <span class="navbar-toggler-icon"></span>
            </button>
            <div class="collapse navbar-collapse" id="navbarNav">
                <ul class="navbar-nav mx-auto">
                    <li class="nav-item">
                        <a class="nav-link" href="#">Home</a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link" href="#">Features</a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link" href="#">Find Doctors</a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link" href="#">About Us</a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link" href="#">Contact Us</a>
                    </li>
                </ul>
                <div class="d-flex gap-3">
                    <button class="btn btn-outline-primary btn-login">Login</button>
                    <button class="btn btn-primary btn-join">Join Us</button>
                </div>
            </div>
        </div>
    </nav>

    <!-- Hero Section -->
    <section class="hero-section">
        <div class="container">
            <div class="row align-items-center">
                <div class="col-lg-6">
                    <span class="badge-new">New: Role-Based Access Control v2.0</span>
                    <h1 class="hero-title">A Unified Operating Platform for <span class="text-primary">Modern Hospitals</span></h1>
                    <p class="hero-description">
                        Unify clinical, administrative, and financial operations on a secure, scalable platform that drives efficiency, compliance, and better patient outcomes.
                    </p>
                    <button class="btn btn-primary btn-lg btn-hero">
                        Get Started
                        <span class="material-symbols-outlined ms-2">arrow_forward</span>
                    </button>
                </div>
                <div class="col-lg-6 position-relative">
                    <div class="hero-image-container">
                        <div class="hero-blob"></div>
                        <img src="uploads2/h1.png" 
                             alt="Medical team collaborating" class="hero-image">
                        <div class="compliance-badge">
                            <div class="compliance-icon">
                                <span class="material-symbols-outlined text-success">check_circle</span>
                            </div>
                            <div>
                                <p class="compliance-title">HIPAA Compliant</p>
                                <p class="compliance-subtitle">Secure Healthcare Standards</p>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </section>

    <!-- Appointment Booking -->
    <section class="appointment-section">
        <div class="container">
            <div class="appointment-card">
                <h3 class="appointment-title">
                    <span class="title-bar"></span>
                    Easily book an appointment in 3 simple steps.
                </h3>
                <div class="row g-4">
                    <div class="col-md-3">
                        <div class="form-group">
                            <label class="form-label">
                                <span class="material-symbols-outlined me-2">mail</span>
                                Email Address
                            </label>
                            <input type="email" class="form-control" placeholder="Enter Your Email Address">
                        </div>
                    </div>
                    <div class="col-md-3">
                        <div class="form-group">
                            <label class="form-label">
                                <span class="material-symbols-outlined me-2">call</span>
                                Contact Number
                            </label>
                            <input type="text" class="form-control" placeholder="Enter Your Contact Number">
                        </div>
                    </div>
                    <div class="col-md-3">
                        <div class="form-group">
                            <label class="form-label">
                                <span class="material-symbols-outlined me-2">calendar_month</span>
                                Date of Appointment
                            </label>
                            <input type="date" class="form-control">
                        </div>
                    </div>
                    <div class="col-md-3 d-flex align-items-end">
                        <button class="btn btn-primary btn-book w-100">
                            Book Now 
                            <span class="material-symbols-outlined ms-2">check_circle</span>
                        </button>
                    </div>
                </div>
            </div>
        </div>
    </section>

    <!-- Services Section -->
    <section class="services-section">
        <div class="container">
            <div class="text-center mb-5">
                <h2 class="section-title">Healthcare <span class="text-primary">Services</span> Built Around Care</h2>
                <p class="section-subtitle">
                    In today's fast-paced world, your health deserves the utmost attention and convenience. That's why HealNet offers a suite of integrated services designed to cater to your healthcare needs digitally.
                </p>
            </div>
            
            <div class="row g-4">
                <div class="col-md-4">
                    <div class="service-card">
                        <div class="service-icon">
                            <span class="material-symbols-outlined">person_search</span>
                        </div>
                        <h4 class="service-title">Patient Management</h4>
                        <p class="service-description">
                            Receive and renew prescriptions digitally after your consultation with our specialists.
                        </p>
                    </div>
                </div>
                <div class="col-md-4">
                    <div class="service-card">
                        <div class="service-icon">
                            <span class="material-symbols-outlined">medical_information</span>
                        </div>
                        <h4 class="service-title">Doctor Management</h4>
                        <p class="service-description">
                            Obtain necessary medical notes for work or school with only a few clicks of hassle.
                        </p>
                    </div>
                </div>
                <div class="col-md-4">
                    <div class="service-card">
                        <div class="service-icon">
                            <span class="material-symbols-outlined">clinical_notes</span>
                        </div>
                        <h4 class="service-title">Nurse Management</h4>
                        <p class="service-description">
                            Skip the pharmacy queues and save time + energy by ordering medicine refills online.
                        </p>
                    </div>
                </div>
                <div class="col-md-8">
                    <div class="service-card large">
                        <div class="d-flex flex-column flex-md-row gap-4">
                            <div class="service-icon">
                                <span class="material-symbols-outlined">biotech</span>
                            </div>
                            <div>
                                <h4 class="service-title">Pharmacies and Lab Integration</h4>
                                <p class="service-description">
                                    Consult with top doctors across various specialties via video or chat communication. It's totally secure, private, and convenient. Choose the best time for an in-person visit with our easy-to-use scheduling system, or proceed with our online consultation.
                                </p>
                            </div>
                        </div>
                    </div>
                </div>
                <div class="col-md-4">
                    <div class="service-card">
                        <div class="service-icon">
                            <span class="material-symbols-outlined">meeting_room</span>
                        </div>
                        <h4 class="service-title">Room Management</h4>
                        <p class="service-description">
                            Optimize patient flow and facility utilization with intelligent room assignment tools.
                        </p>
                    </div>
                </div>
                <div class="col-md-4">
                    <div class="service-card">
                        <div class="service-icon">
                            <span class="material-symbols-outlined">person_search</span>
                        </div>
                        <h4 class="service-title">Reports & Analytics</h4>
                        <p class="service-description">
                            Receive and renew prescriptions digitally after your consultation with our specialists .
                        </p>
                    </div>
                </div>
                <div class="col-md-4">
                    <div class="service-card">
                        <div class="service-icon">
                            <span class="material-symbols-outlined">medical_information</span>
                        </div>
                        <h4 class="service-title">Staff Management</h4>
                        <p class="service-description">
                            Obtain necessary medical notes for work or school with only a few clicks of hassle.
                        </p>
                    </div>
                </div>
                <div class="col-md-4">
                    <div class="service-card">
                        <div class="service-icon">
                            <span class="material-symbols-outlined">clinical_notes</span>
                        </div>
                        <h4 class="service-title">Billing Management</h4>
                        <p class="service-description">
                            Skip the pharmacy queues and save time + energy by ordering medicine refills online.
                        </p>
                    </div>
                </div>
            </div>
        </div>
    </section>

    <!-- How It Works Section -->
    <section class="works-section">
        <div class="container">
            <div class="row align-items-center">
                <div class="col-lg-6">
                    <h2 class="section-title mb-4">How Hospitals <span class="text-primary">Operate</span> More Efficiently With CareSuite</h2>
                    <div class="steps-container">
                        <div class="step-line"></div>
                        <div class="step-item">
                            <div class="step-number">1</div>
                            <div class="step-content">
                                <h4 class="step-title">Plan & Allocate</h4>
                                <p class="step-description">Organize staff, infrastructure, and resources efficiently across departments.</p>
                            </div>
                        </div>
                        <div class="step-item">
                            <div class="step-number">2</div>
                            <div class="step-content">
                                <h4 class="step-title">Deliver Care</h4>
                                <p class="step-description">Coordinate clinical workflows to provide timely, high-quality patient care.</p>
                            </div>
                        </div>
                        <div class="step-item">
                            <div class="step-number">3</div>
                            <div class="step-content">
                                <h4 class="step-title">Monitor & Optimize</h4>
                                <p class="step-description">Track outcomes, compliance, and operational performance to drive continuous improvement.</p>
                            </div>
                        </div>
                    </div>
                </div>
                <div class="col-lg-6">
                    <div class="works-image-container">
                        <img src="uploads2/h2.png" 
                             alt="Doctors analyzing data" class="works-image">
                        <div class="image-border"></div>
                    </div>
                </div>
            </div>
        </div>
    </section>

    <!-- Patient Experience Section -->
    <section class="patient-section">
        <div class="container">
            <div class="row align-items-center">
                <div class="col-lg-6">
                    <div class="patient-image-container">
                        <img src="uploads2/h3.png" 
                             alt="Patient experience illustration" class="patient-image">
                        <div class="patient-badge">
                            <span class="material-symbols-outlined">sentiment_satisfied</span>
                        </div>
                    </div>
                </div>
                <div class="col-lg-6">
                    <h2 class="section-title text-white mb-4">Digitally Enabled <span class="text-primary">Patient</span> Experience</h2>
                    <p class="section-subtitle text-white-50 mb-5">
                        While hospitals stay in control, patients benefit from simple and secure digital access.
                    </p>
                    <ul class="feature-list">
                        <li class="feature-item">
                            <span class="material-symbols-outlined feature-icon">check</span>
                            Electronic Medical Records (EMR)
                        </li>
                        <li class="feature-item">
                            <span class="material-symbols-outlined feature-icon">check</span>
                            Online Consultations
                        </li>
                        <li class="feature-item">
                            <span class="material-symbols-outlined feature-icon">check</span>
                            Appointment Booking
                        </li>
                        <li class="feature-item">
                            <span class="material-symbols-outlined feature-icon">check</span>
                            AI-Powered Smart Medicine Analysis
                        </li>
                        <li class="feature-item">
                            <span class="material-symbols-outlined feature-icon">check</span>
                            Voice-Based AI Assistant for Patient Support
                        </li>
                    </ul>
                </div>
            </div>
        </div>
    </section>

    <!-- Why Choose Section -->
    <section class="choose-section">
        <div class="container">
            <div class="row align-items-center">
                <div class="col-lg-6">
                    <h2 class="section-title mb-5">Why Hospitals Choose <span class="text-primary">CareSuite</span></h2>
                    <div class="benefits-list">
                        <div class="benefit-item">
                            <div class="benefit-icon">
                                <span class="material-symbols-outlined">hub</span>
                            </div>
                            <div class="benefit-content">
                                <h4 class="benefit-title">Unified platform for all hospital operations</h4>
                                <p class="benefit-description">Everything you need in one single ecosystem.</p>
                            </div>
                        </div>
                        <div class="benefit-item">
                            <div class="benefit-icon">
                                <span class="material-symbols-outlined">settings_input_component</span>
                            </div>
                            <div class="benefit-content">
                                <h4 class="benefit-title">Designed for real hospital workflows</h4>
                                <p class="benefit-description">Built by clinicians, for clinicians.</p>
                            </div>
                        </div>
                        <div class="benefit-item">
                            <div class="benefit-icon">
                                <span class="material-symbols-outlined">security</span>
                            </div>
                            <div class="benefit-content">
                                <h4 class="benefit-title">Scalable, secure, and reliable</h4>
                                <p class="benefit-description">Enterprise-grade security standards.</p>
                            </div>
                        </div>
                        <div class="benefit-item">
                            <div class="benefit-icon">
                                <span class="material-symbols-outlined">touch_app</span>
                            </div>
                            <div class="benefit-content">
                                <h4 class="benefit-title">Easy adoption for staff</h4>
                                <p class="benefit-description">Intuitive interface requiring minimal training.</p>
                            </div>
                        </div>
                    </div>
                </div>
                <div class="col-lg-6">
                    <div class="profile-container">
                        <div class="profile-image-wrapper">
                            <img src="uploads2/h4.png" 
                                 alt="Doctor profile" class="profile-image">
                        </div>
                        <div class="testimonial-card">
                            <div class="testimonial-icon">
                                <span class="material-symbols-outlined">star</span>
                            </div>
                            <p class="testimonial-text">"CareSuite has transformed our ICU efficiency by 40%."</p>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </section>
	
    <!-- CTA Section -->
    <section class="cta-section">
        <div class="container">
            <div class="cta-card">
                <div class="cta-blob"></div>
                <h2 class="cta-title"><span class="text-primary">Transform</span> the Way Your Hospital Operates</h2>
                <p class="cta-description">
                    Move beyond disconnected systems and manual processes. Experience a smarter, more connected approach to hospital management.
                </p>
                <div class="d-flex flex-wrap justify-content-center gap-4">
                    <button class="btn btn-primary btn-lg btn-cta">
                        Request a Demo 
                        <span class="material-symbols-outlined ms-2">arrow_forward</span>
                    </button>
                    <button class="btn btn-outline-primary btn-lg btn-cta-outline">
                        Schedule a Consultation
                    </button>
                </div>
            </div>
        </div>
    </section>

    <!-- Footer -->
    <footer class="footer">
        <div class="container">
            <div class="row">
                <div class="col-lg-5 col-md-6 mb-5">
                    <div class="footer-brand mb-4">
                        <div class="logo-container">
                            <div class="logo-icon">
                                <span class="material-symbols-outlined">medical_services</span>
                            </div>
                            <span class="brand-name">Care<span class="brand-highlight">Suite</span></span>
                        </div>
                    </div>
                    <p class="footer-description mb-4">
                        Seamless Healthcare Management, Simplified. Empowering healthcare providers with innovative technology solutions for better patient care and operational excellence.
                    </p>
                    <div class="social-links">
                        <a href="#" class="social-link">
                            <span class="material-symbols-outlined">share</span>
                        </a>
                        <a href="#" class="social-link">
                            <span class="material-symbols-outlined">public</span>
                        </a>
                        <a href="#" class="social-link">
                            <span class="material-symbols-outlined">link</span>
                        </a>
                    </div>
                </div>
                <div class="col-md-2 col-6 mb-5">
                    <h5 class="footer-heading">Product</h5>
                    <ul class="footer-links">
                        <li><a href="#">Features</a></li>
                        <li><a href="#">Core Functions</a></li>
                        <li><a href="#">Workflow</a></li>
                        <li><a href="#">Statistics</a></li>
                        <li><a href="#">Pricing</a></li>
                    </ul>
                </div>
                <div class="col-md-2 col-6 mb-5">
                    <h5 class="footer-heading">Company</h5>
                    <ul class="footer-links">
                        <li><a href="#">About Us</a></li>
                        <li><a href="#">Careers</a></li>
                        <li><a href="#">Testimonials</a></li>
                        <li><a href="#">Blog</a></li>
                        <li><a href="#">Contact</a></li>
                    </ul>
                </div>
                <div class="col-md-3 col-6 mb-5">
                    <h5 class="footer-heading">Resources</h5>
                    <ul class="footer-links">
                        <li><a href="#">Documentation</a></li>
                        <li><a href="#">API Reference</a></li>
                        <li><a href="#">Help Center</a></li>
                        <li><a href="#">Community</a></li>
                        <li><a href="#">Webinars</a></li>
                    </ul>
                </div>
            </div>
            <div class="footer-bottom">
                <div class="row align-items-center">
                    <div class="col-md-6">
                        <p class="copyright">© 2024 MediConnect. All rights reserved. | Made with Healthcare</p>
                    </div>
                    <div class="col-md-6">
                        <div class="footer-legal-links">
                            <a href="#">Privacy Policy</a>
                            <a href="#">Terms of Service</a>
                            <a href="#">HIPAA Compliance</a>
                            <a href="#">Security</a>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </footer>

    <!-- Bootstrap JS Bundle -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
    
    <!-- Custom JS -->
    <script src="js/script.js"></script>
</body>
</html>